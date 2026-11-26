---
name: implement-plan
description: Implement a plan in an isolated worktree with a Linear ticket and review loop. Create a ticket, implement, push a draft PR, wait for BugBot, thermo-nuclear-review the code and the bot findings, triage, fix, push. Use when the user says /implement-plan, or wants to build out an existing plan file.
---

# Implement Plan

Implement a plan in a fresh worktree, create a Linear ticket, open a draft PR, wait for Cursor BugBot to finish, then run thermo-nuclear review and one autonomous fix pass. Wait for all GitHub checks and fix branch-caused failures once. Leave the PR draft and worktree available for inspection.

```
/implement-plan <path-to-plan.md>
```

Ask for a missing path. Never run tests locally unless the user asks.

## Workflow

1. Verify that `thermo-nuclear-review-subagent` is available in this session. If it is unavailable, stop before creating a ticket, worktree, branch, or PR and direct the user to the [external prerequisites](../../README.md#external-prerequisites). Do not substitute another reviewer.

2. Follow [select-model](../select-model/SKILL.md):

   - **(1) implementer** - lighter model recommended.
   - **(2) thermo reviewer** - flagship recommended.
   - **(3) triage/fix planner** - flagship recommended.

3. Read the plan and applicable repository guidance, e.g. AGENTS.md, CONTEXT.md, a code style document such as `code-style.md`, or other agent rule directories. Before implementation begins, create one Linear ticket (status `In Progress`) for each repository touched by the plan. For the linear ticket:

   - Derive a concise outcome-oriented title and short specification bullets from the plan.
   - Include only the feature's exact user-visible behavior, business rules, constraints, and acceptance criteria. Do not copy implementation steps, code-level design, file paths, rollout mechanics, or test commands from the plan.
   - Use the ticket's project and team when they are clear from repository context (e.g. AGENTS.md); otherwise ask.
   - Record the Linear identifier for the branch and PR.

Then detect the default branch and remote. Derive `<slug>` from the plan filename and `feat` or `fix` from its intent; ask only if ambiguous. Create a sibling worktree from the remote default branch:

```bash
REPO_ROOT=$(git rev-parse --show-toplevel)
git -C "$REPO_ROOT" fetch "<remote>"
git -C "$REPO_ROOT" worktree add "<worktree_path>" -b "<type>/<linear-id>-<slug>" "<remote>/<default-branch>"
mkdir -p "<worktree_path>/.cursor/plans"
cp "<plan_path>" "<worktree_path>/.cursor/plans/<slug>.md"
```

Follow the repository's worktree and plan-file conventions. Reuse an existing matching plan worktree; otherwise append `-2` on collision. Keep the copied plan local to the worktree: never stage, commit, include, or push it. From now on, every file, git, lint, and `gh` operation runs in this worktree.

4. Delegate to `implementer` on model (1), using this prompt for both the original plan and any later fix plan:

```
Work exclusively inside the worktree: {worktree_path}
Implement strictly against: {plan path or fix tasks}
Do not edit files outside the worktree.
Before writing code, read the repository's code style document if one exists
(e.g. code-style.md) and follow it. Follow applicable repository conventions.
Return only a short summary; do not paste code.
```

Run the repository's formatting and lint command from the worktree and resolve residual errors.

5. Follow [commit](../commit/SKILL.md) and [push-pr](../push-pr/SKILL.md) from the worktree. Create a draft PR that references the Linear ticket identifier and URL; do not include the local plan or its implementation details in the PR.

6. Capture the PR head SHA. In one long-running shell loop, poll its check runs every 30 seconds until `Cursor Bugbot` appears and reaches `completed`. Wait for maximum 5 minutes for completion. If the PR head SHA changes, restart the wait for the new SHA.

After completion, collect agent reviews from all three PR surfaces:

- `repos/{owner}/{repo}/pulls/{n}/comments`
- `repos/{owner}/{repo}/pulls/{n}/reviews`
- `repos/{owner}/{repo}/issues/{n}/comments`

Compress and deduplicate findings as `id | file:line | one-line claim`.

7. Gather only changed paths against the detected remote default branch (e.g. main). Delegate to `thermo-nuclear-review-subagent` on model (2). Do not provide the original plan to the subagent.

```
Full Repository Path: {worktree_path}
Diff: branch changes
Change Description: {name-status paths only}
Custom Instructions:
Audit the changed code with fresh eyes before reading the bot claims. Then
adjudicate these PR review findings: {compressed comments}.
Return only path:line | High/Medium/Low | problem | fix. Do not paste code.
```

8. Delegate autonomous triage to `generalPurpose` on model (3), providing the original plan to the subagent.

```
Read the original plan, changed code, and review findings yourself.
Label each finding valid, misinterpretation, or wont-fix with one reason tied to
the plan or code. Write focused tasks for valid findings only.
Return only id | severity | label | reason, followed by fix tasks.
```

Report the table as information. If findings are valid, run the model (1) implementer prompt with the fix tasks, run `lint:fix`, then commit and push to the existing PR. Otherwise skip the fix pass.

For all PR comments fetched in step 6, resolve them if they were fixed (or marked as wrong/wont-fix) during this steps.

9. Wait up to 15 minutes for GitHub checks with `gh pr checks --watch --interval 120`. For branch-caused failures, inspect logs and give model (3) a compact failure summary plus the original plan. Delegate its fix tasks to model (1), run `lint:fix`, then commit and push to the existing PR. Report infrastructure, flaky, permission, cancelled, and unrelated failures without changing code or weakening checks.

Wait once more with `gh pr checks --watch --interval 120`. Do not run another CI fix pass. Report any remaining failed, timed-out, or pending checks.

10. Leave the PR draft and worktree in place. Move the Linear ticket to `Review` and comment on it with the PR URL.

## Result

End every `/implement-plan` run with a concise Markdown status table in the chat. This table is mandatory, including when implementation or CI is blocked:

| PR                                           | Repo   | Linear     | Worktree                     | CI                                     | BugBot                           | Thermo-review                 | Fixes applied          |
| -------------------------------------------- | ------ | ---------- | ---------------------------- | -------------------------------------- | -------------------------------- | ----------------------------- | ---------------------- |
| [#123](https://github.com/org/repo/pull/123) | `repo` | `TEAM-123` | [/absolute/path/to/worktree](cursor://file/absolute/path/to/worktree?windowId=_blank) | ✅ all green / ⚠️ details / ❌ details | ✅ clean / ⚠️ findings / pending | SHIP / SHIP-WITH-NITS / BLOCK | Concise summary or `—` |

- Use the actual PR link, repository, Linear identifier, and absolute local worktree path.
- Render every worktree path shown to the user as a Markdown link whose text is the absolute path and whose target is `cursor://file<absolute-path>?windowId=_blank`, so a click opens it in a new Cursor window. Percent-encode spaces in the target only.
- Follow the table with only the essential details: selected models, unresolved findings (if any), and the next required user decision. Do not restate the full implementation narrative.
