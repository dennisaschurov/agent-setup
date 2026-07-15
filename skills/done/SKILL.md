---
name: done
description: Cleans up a merged implementation by completing its associated Linear issues and removing its Git worktree. Use when the user invokes /done or asks to finish cleanup after a pull request is merged.
---

# Done

Use only after an implementation PR has merged. This workflow changes external issue state and deletes a worktree; stop at any failed precondition and report it without partial cleanup.

## Preflight

1. Read repository-local guidance. Detect the repository root, current worktree path, common Git directory, branch, default branch, remote, and PR; do not assume names.
2. Confirm all of the following:
   - The current path is a linked worktree, not the primary worktree.
   - The worktree has no staged, unstaged, or untracked changes.
   - The branch's PR exists and is merged (`mergedAt` is present).
   - The branch is merged into the detected default branch.
3. If any condition fails, stop. Do not close Linear issues or delete the worktree.

## Complete associated Linear issues

1. Use the Linear MCP tools. Discover their schema with `GetMcpTools` before calling them.
2. Treat an issue as associated only when Linear records the merged PR URL (or its canonical GitHub PR URL) as an attachment or external link. Do not infer association from a similarly named branch or plain-text issue key.
3. Find every associated issue, including issues from different teams. For each non-completed issue, obtain that team's workflow statuses and select its completion status named `Done`. If no such status exists, stop and report the affected issue and available completed statuses.
4. Update every eligible issue to `Done`. Verify each update by re-reading the issue. If an update fails, stop and report which issues were and were not updated; do not delete the worktree.

## Remove the worktree

Only after every associated issue is verified as Done:

1. Preserve the absolute current worktree path and common Git directory before changing directories.
2. Change to the repository containing the common Git directory, outside the worktree being removed.
3. Remove exactly the recorded linked worktree with `git worktree remove <absolute-worktree-path>`. Never use `--force`, `git clean`, or a broad directory deletion.
4. Verify the recorded path is absent from `git worktree list --porcelain`.

## Report

Report the merged PR URL, issue identifiers moved to Done, and removed worktree path. If no Linear issues are linked to the PR, state that explicitly and still remove the worktree after the Git preflight succeeds.
