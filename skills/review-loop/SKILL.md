---
name: review-loop
description: Run up to three thermo-review, triage, and fix rounds on a PR without waiting for Cursor Bugbot or CI; uses their results only if they already exist. Use when the user says /review-loop or wants a fast review-fix loop on a PR.
---

# Review Loop

Run up to three review, triage, and fix rounds on a PR from the current checkout. Never wait for Bugbot or CI; consider their results only when they already exist.

Make the most minimal possible changes to appease the thermo reviewers. Be careful of scope creep and don't be scared to push back.

```
/review-loop <pr-url-or-number>
```

Ask for a missing PR. Verify current checkout is PR head branch before changing files; otherwise find correct worktree. Never run tests locally unless user asks.

## Budget

- Max 3 rounds. Round 1 reviews all changed code. Later rounds review only code changed in the previous round and open findings.
- Never fix nits. Stop early if a round returns only nits, no findings, or the user selects no fixes.
- Keep a ledger across rounds: id, round, severity, outcome, usage if returned. Include the declined nits.

## Setup

1. Verify `thermo-nuclear-review-subagent` is available in this session. If unavailable, stop and direct user to [external prerequisites](../../README.md#external-prerequisites). Do not substitute another reviewer.

2. Follow [select-model](../select-model/SKILL.md):

   - **(1) fixer** — lighter model recommended.
   - **(2) thermo reviewer** — flagship recommended.
   - **(3) triage/fix planner** — flagship recommended.

3. Read applicable repository guidance, e.g. `AGENTS.md`, `CONTEXT.md`, or agent rule directories. Detect remote default branch.

## Round

1. Collect existing review signals without waiting:

   - Open review comments from all three PR surfaces: `repos/{owner}/{repo}/pulls/{n}/comments`, `repos/{owner}/{repo}/pulls/{n}/reviews`, `repos/{owner}/{repo}/issues/{n}/comments`. Skip comments already in the ledger.
   - Current check state from one `gh pr checks` call without `--watch`. Add a compact log summary for each completed branch-caused failure. Ignore pending checks.

   Compress and deduplicate findings as `id | file:line | one-line claim`.

2. Gather changed paths against detected remote default branch; in later rounds, only paths changed in the previous round. Delegate to `thermo-nuclear-review-subagent` on model (2). Do not provide user request or PR description to this subagent.

   ```
   Full Repository Path: {worktree_path}
   Diff: branch changes
   Change Description: {name-status paths only}
   Custom Instructions:
   Audit the changed code with fresh eyes before reading the bot claims. Then adjudicate these PR review findings: {compressed comments and open ledger findings}.
   Return only path:line | High/Medium/Low | problem | fix. Do not paste code.
   ```

3. Delegate autonomous triage to `generalPurpose` on model (3):

   ```
   Read changed code, current PR title and summary, and review findings yourself.
   Label each finding valid, misinterpretation, or wont-fix with one reason tied to the code or stated PR intent. Write a focused fix task for every finding, except the discarded ones.
   Return only id | severity | label | reason | proposed fix, for all findings.
   ```

4. Report the full table to the user, then confirm each finding in a single question form, one question per finding. Batch Low-severity findings into one question if there are more than ten. Options depend on the label:

   - valid: a) apply the proposed fix (recommended) b) skip, record as wont-fix
   - misinterpretation or wont-fix: a) agree, skip (recommended) b) disagree, apply a proposed fix

   The free-text option covers a user-supplied approach; do not add it as a fixed choice. If there are no findings, end the loop.

5. Based on the user's answers, delegate the selected fix tasks to `implementer` on model (1):

   ```
   Work exclusively inside worktree: {worktree_path}
   Implement strictly against: {fix tasks}
   Do not edit files outside worktree.
   Follow applicable repository conventions.
   Return only a short summary; do not paste code.
   ```

   Run repository's formatting and lint command, resolve residual errors, then follow [commit](../commit/SKILL.md) and [push-pr](../push-pr/SKILL.md) to update existing PR. If the user selected no fixes, end the loop.

   Resolve PR comments collected this round if they were fixed or marked as misinterpretation or wont-fix.

## Result

End every `/review-loop` run with this concise Markdown status table, including when blocked:

| PR                                           | Repo   | Rounds | CI           | BugBot   | Thermo-review | Fixes applied          |
| -------------------------------------------- | ------ | ------ | ------------ | -------- | ------------- | ---------------------- |
| [#123](https://github.com/org/repo/pull/123) | `repo` | `2/3`  | ✅ all green | ✅ clean | SHIP          | Concise summary or `—` |

- Use actual PR link and repository.
- CI: ✅ all green, ⚠️ details, ❌ details, or pending. Reflects the last observed state, not a watched result.
- BugBot: ✅ clean, ⚠️ findings, or pending.
- Thermo-review: SHIP, SHIP-WITH-NITS, or BLOCK.
- Follow table only with selected models, unresolved findings, and next required user decision.
