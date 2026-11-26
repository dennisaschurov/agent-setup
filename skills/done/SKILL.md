---
name: done
description: Cleans up a merged GitHub PR by removing its local branch or worktree and moving its linked Linear ticket to Done. Use when the user invokes /done or asks to finish cleanup after a PR merges.
---

# Done

Input: a merged GitHub PR URL.

1. Verify the PR exists and is merged. Stop if it is not.
2. Delete the associated local branch and/or worktree. Do not delete uncommitted work.
3. Find the Linear ticket linked in the PR description and move it to `Done`. Use the Linear MCP tools; discover their schema before calling them.
4. Find the repo's affected by the merged PRs. Pull main for these repos.

Report the PR URL, removed branch/worktree, and updated ticket. If there is no linked ticket, say so.
