---
name: pr-review-fix
description: Review an existing pull request with Cursor Bugbot and thermo-nuclear review, triage valid findings, apply one fix pass, and handle branch-caused CI failures. Use when the user asks to review, fix, or prepare an existing PR for merge, or invokes /pr-review-fix.
---

# PR Review Fix

Run the post-PR review, fix, and CI cycle in the current checkout. Do not create or use a Linear ticket or plan file.

```
/pr-review-fix <pr-url-or-number>
```

Ask for a missing PR. Verify current checkout is PR head branch before changing files; otherwise find correct worktree. Never run tests locally unless user asks.

## Workflow

1. Verify `thermo-nuclear-review-subagent` is available in this session. If unavailable, stop and direct user to [external prerequisites](../../README.md#external-prerequisites). Do not substitute another reviewer.

2. Follow [select-model](../select-model/SKILL.md):

   - **(1) fixer** — lighter model recommended.
   - **(2) thermo reviewer** — flagship recommended.
   - **(3) triage/fix planner** — flagship recommended.

3. Read applicable repository guidance, e.g. `AGENTS.md`, `CONTEXT.md`, or agent rule directories. Detect remote default branch.

4. Capture PR head SHA. In one long-running shell loop, poll its check runs every 30 seconds until `Cursor Bugbot` appears and reaches `completed`. Wait at most 5 minutes. If PR head SHA changes, restart wait for new SHA.

After completion, collect agent reviews from all three PR surfaces:

- `repos/{owner}/{repo}/pulls/{n}/comments`
- `repos/{owner}/{repo}/pulls/{n}/reviews`
- `repos/{owner}/{repo}/issues/{n}/comments`

Compress and deduplicate findings as `id | file:line | one-line claim`.

5. Gather only changed paths against detected remote default branch. Delegate to `thermo-nuclear-review-subagent` on model (2). Do not provide user request or PR description to this subagent.

```
Full Repository Path: {worktree_path}
Diff: branch changes
Change Description: {name-status paths only}
Custom Instructions:
Audit the changed code with fresh eyes before reading the bot claims. Then
adjudicate these PR review findings: {compressed comments}.
Return only path:line | High/Medium/Low | problem | fix. Do not paste code.
```

6. Delegate autonomous triage to `generalPurpose` on model (3):

```
Read changed code, current PR title and summary, and review findings yourself.
Label each finding valid, misinterpretation, or wont-fix with one reason tied to
the code or stated PR intent. Write a focused fix task for every finding,
except the discarded ones.
Return only id | severity | label | reason | proposed fix, for all findings.
```

Report the full table to the user, then confirm each finding in a single question form, one question per finding. Batch Low-severity findings into one question if there are more than ten. Options depend on the label:

- valid: a) apply the proposed fix (recommended) b) skip, record as wont-fix
- misinterpretation or wont-fix: a) agree, skip (recommended) b) disagree, apply a proposed fix

The free-text option covers a user-supplied approach; do not add it as a fixed choice. If there are no findings, skip this step and step 7.

7. Based on the user's answers, delegate the selected fix tasks to `implementer` on model (1):

```
Work exclusively inside worktree: {worktree_path}
Implement strictly against: {fix tasks}
Do not edit files outside worktree.
Follow applicable repository conventions.
Return only a short summary; do not paste code.
```

Run repository's formatting and lint command, resolve residual errors, then follow [commit](../commit/SKILL.md) and [push-pr](../push-pr/SKILL.md) to update existing PR. If the user selected no fixes, skip the fix pass.

For all PR comments fetched in step 4, resolve them if they were fixed (or marked as wrong/wont-fix) during these steps.

8. Wait up to 15 minutes for GitHub checks with `gh pr checks --watch --interval 120`. For branch-caused failures, inspect logs and give model (3) a compact failure summary plus current PR title and summary. Delegate its fix tasks to model (1), run repository's formatting and lint command, then commit and push to existing PR. Report infrastructure, flaky, permission, cancelled, and unrelated failures without changing code or weakening checks.

Wait once more with `gh pr checks --watch --interval 120`. Do not run another CI fix pass. Report remaining failed, timed-out, or pending checks.

## Result

End every `/pr-review-fix` run with this concise Markdown status table, including when blocked:

| PR                                           | Repo   | CI                                     | BugBot                           | Thermo-review                 | Fixes applied          |
| -------------------------------------------- | ------ | -------------------------------------- | -------------------------------- | ----------------------------- | ---------------------- |
| [#123](https://github.com/org/repo/pull/123) | `repo` | ✅ all green / ⚠️ details / ❌ details | ✅ clean / ⚠️ findings / pending | SHIP / SHIP-WITH-NITS / BLOCK | Concise summary or `—` |

- Use actual PR link and repository.
- Follow table only with selected models, unresolved findings, and next required user decision.
