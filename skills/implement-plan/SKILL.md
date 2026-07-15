---
name: implement-plan
description: Implement a plan in an isolated worktree with a review loop. Implement, push a draft PR, wait for BugBot, thermo-nuclear-review the code and the bot findings, triage, fix, push. Use when the user says /implement-plan, or wants to build out an existing plan file.
---

# Implement Plan

Implement a plan in a fresh worktree, open a draft PR, wait for Cursor BugBot to finish, then run thermo-nuclear review and one autonomous fix pass. Wait for all GitHub checks and fix branch-caused failures once. Leave the PR draft and worktree available for inspection.

```
/implement-plan <path-to-plan.md>
```

Ask for a missing path. Never run tests locally unless the user asks.

## Workflow

1. Follow [select-model](../select-model/SKILL.md):
   - **(1) implementer** - lighter model recommended.
   - **(2) thermo reviewer** - flagship recommended.
   - **(3) triage/fix planner** - flagship recommended.

2. Read [CONTEXT.md](../../../CONTEXT.md) and repo [conventions](https://energy-partner-integrations.vercel.app/docs/conventions). Derive `<slug>` from the plan filename and `feat` or `fix` from its intent; ask only if ambiguous. Create a sibling worktree from fresh `origin/main`:

```bash
REPO_ROOT=$(git rev-parse --show-toplevel)
git -C "$REPO_ROOT" fetch origin
git -C "$REPO_ROOT" worktree add "<worktree_path>" -b "<type>/<slug>" origin/main
mkdir -p "<worktree_path>/.cursor/plans"
cp "<plan_path>" "<worktree_path>/.cursor/plans/<slug>.md"
```

For ENPAI, use `.../energy-partner-integrations/<slug>`. Reuse an existing matching plan worktree; otherwise append `-2` on collision. From now on, every file, git, lint, and `gh` operation runs in this worktree.

Commit the copied plan through [commit](../commit/SKILL.md).

3. Delegate to `implementer` on model (1), using this prompt for both the original plan and any later fix plan:

```
Work exclusively inside the worktree: {worktree_path}
Implement strictly against: {plan path or fix tasks}
Do not edit files outside the worktree.
Follow repo conventions (no package-level env, DI-only config, Nx boundaries).
Return only a short summary; do not paste code.
```

Run `pnpm --dir "<worktree_path>" run lint:fix` and resolve residual errors.

4. Follow [commit](../commit/SKILL.md) and [push-pr](../push-pr/SKILL.md) from the worktree. Create a draft PR.

5. Capture the PR head SHA. In one long-running shell loop, poll its check runs every 30 seconds until `Cursor Bugbot` appears and reaches `completed`. Wait for maximum 5 minutes for completion. If the PR head SHA changes, restart the wait for the new SHA.

After completion, collect agent reviews from all three PR surfaces:
   - `repos/{owner}/{repo}/pulls/{n}/comments`
   - `repos/{owner}/{repo}/pulls/{n}/reviews`
   - `repos/{owner}/{repo}/issues/{n}/comments`

Compress and deduplicate findings as `id | file:line | one-line claim`.

6. Gather only changed paths with `git -C "<worktree_path>" diff --name-status origin/main...HEAD`. Delegate to `thermo-nuclear-review-subagent` on model (2). Do not provide the original plan to the subagent.

```
Full Repository Path: {worktree_path}
Diff: branch changes
Change Description: {name-status paths only}
Custom Instructions:
Audit the changed code with fresh eyes before reading the bot claims. Then
adjudicate these PR review findings: {compressed comments}.
Return only path:line | High/Medium/Low | problem | fix. Do not paste code.
```

7. Delegate autonomous triage to `generalPurpose` on model (3), providing the original plan to the subagent.

```
Read the original plan, changed code, and review findings yourself.
Label each finding valid, misinterpretation, or wont-fix with one reason tied to
the plan or code. Write focused tasks for valid findings only.
Return only id | severity | label | reason, followed by fix tasks.
```

Report the table as information. If findings are valid, run the model (1) implementer prompt with the fix tasks, run `lint:fix`, then commit and push to the existing PR. Otherwise skip the fix pass.

8. Wait up to 15 minutes for GitHub checks with `gh pr checks --watch --interval 120`. For branch-caused failures, inspect logs and give model (3) a compact failure summary plus the original plan. Delegate its fix tasks to model (1), run `lint:fix`, then commit and push to the existing PR. Report infrastructure, flaky, permission, cancelled, and unrelated failures without changing code or weakening checks.

Wait once more with `gh pr checks --watch --interval 120`. Do not run another CI fix pass. Report any remaining failed, timed-out, or pending checks.

9. Leave the PR draft and worktree in place. Report the PR URL, worktree path, models, fixes, and unresolved findings.
