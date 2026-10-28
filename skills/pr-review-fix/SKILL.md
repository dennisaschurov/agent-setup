---
name: pr-review-fix
description: Review and fix a PR in up to three rounds, waiting for Cursor Bugbot before each round and for GitHub checks afterwards. Use this when the user says "review and fix this PR".
---

# PR Review Fix

Run [review-loop](../review-loop/SKILL.md) on a PR, but wait for Cursor Bugbot before each round and for GitHub checks after the last round.

```
/pr-review-fix <pr-url-or-number>
```

Follow review-loop's preamble, budget, setup, and rounds, with these additions.

## Bugbot wait

At the start of each round, before collecting review signals: capture PR head SHA. In one long-running shell loop, poll its check runs every 30 seconds until `Cursor Bugbot` appears and reaches `completed`. Wait at most 5 minutes. If PR head SHA changes, restart wait for new SHA. On timeout, continue with existing signals and record BugBot as pending.

## CI

After the last round, wait up to 15 minutes for GitHub checks with `gh pr checks --watch --interval 120`. For branch-caused failures, inspect logs and give model (3) a compact failure summary plus current PR title and summary. Delegate its fix tasks to model (1), run repository's formatting and lint command, then commit and push to existing PR. Report infrastructure, flaky, permission, cancelled, and unrelated failures without changing code or weakening checks.

Wait once more with `gh pr checks --watch --interval 120`. Do not run another CI fix pass. Report remaining failed, timed-out, or pending checks.

## Result

End every `/pr-review-fix` run with review-loop's result table, including when blocked. CI reflects the final watched result.
