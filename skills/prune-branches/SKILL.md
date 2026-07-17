---
name: prune-branches
description: Detect and delete old local branches and their worktrees whose work has already landed or whose PR was closed, while keeping any branch with unmerged work and no PR, or an open PR. Use when the user asks to clean up, prune, or delete dead/stale/old branches or worktrees.
---

# Prune Branches and Worktrees

Delete a branch only when its last commit is older than a staleness window and a positive signal holds. Keep open PRs and local-only unmerged work.

The script lives next to this file: `prune-branches.sh`. Run it from the target git repo (or pass that repo as cwd). Resolve the script path from this skill directory.

## Positive signals

A branch is eligible if **any** holds. Each misses cases the others catch.

1. **Merged PR** — `gh pr list --state merged` names the branch. Catches squash and rebase merges, where commits are rewritten and `git branch --merged` fails to see them.
2. **Closed PR (not merged)** — `gh pr list --search 'is:pr is:unmerged is:closed'` names the branch. Catches abandoned review work past the staleness window.
3. **Commits already in the default branch** — `git cherry <default> <branch>` shows no `+` lines. Catches work that landed with no matching PR head name: a fast-forward or cherry-pick.

## Guard rails

- **Never delete a branch that heads an open PR**, even if its commits are already in the default branch. Deleting it breaks the PR.
- Keep branches with unmerged commits and no PR (local-only abandoned work stays).
- Never delete the default branch or the current `HEAD`.
- A branch held by a worktree needs the worktree removed first. Skip worktrees with uncommitted changes unless forced.
- Default to dry-run. Require explicit approval before deleting.

## Classification

| Branch state | Action |
|---|---|
| Open PR | Keep |
| Merged PR, past window | Delete |
| Closed PR (not merged), past window | Delete |
| Commits already in default branch, no open PR, past window | Delete |
| Merged, closed, or landed but within window | Keep (too recent) |
| Unmerged commits, no PR | Keep (local-only) |

## Workflow

1. Run the dry-run in the target repo and show the user the candidate table with reasons:

```bash
<path-to-this-skill>/prune-branches.sh --days 4
```

2. Review together. Confirm the candidate list. Flag any worktree with uncommitted changes (it will be skipped).
3. Only after approval, apply:

```bash
<path-to-this-skill>/prune-branches.sh --days 4 --apply
```

4. To remove worktrees that still have uncommitted changes, add `--force-worktree` (destructive; confirm first).

## Flags

- `--days N` staleness window in days (default 4).
- `--apply` perform deletions (omit for dry-run).
- `--force-worktree` remove worktrees even when dirty.
- `--no-fetch` skip fetching the default branch; faster, but the "already in default branch" check may be stale.

## Notes

- Requires `gh` reaching the GitHub API (`gh api user`). The script probes that rather than `gh auth status`, which fails when a second, inactive account has a stale token.
- Deletes local branches and worktrees only. Never deletes remote branches. Suggest `git fetch --prune` afterward to drop stale remote-tracking refs.
