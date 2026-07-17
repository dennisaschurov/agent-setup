---
name: push-pr
description: Push the current branch to GitHub and create a pull request. Commits uncommitted changes first via the commit skill. Use when the user says push, /push-pr, wants to push changes, create a PR, or open a pull request.
---

# Push & PR

You know `git push` and `gh pr create`. This skill only carries what's non-obvious. When running inside a worktree, prefix git with `git -C "<worktree_path>"` and run `gh` with cwd = the worktree.

## Before pushing

- If the current branch is the detected default branch and there are changes to push, create a new descriptive branch from the changes before continuing. Never push directly to the default branch.
- If there are uncommitted changes, run the [commit](../commit/SKILL.md) skill first.
- If there are no commits beyond the detected remote default branch, there is nothing to push — stop.

## Create or update the PR

After pushing, check whether a PR already exists for the branch:

```bash
gh pr view --json number,title,url,isDraft
```

**No PR yet** → create one (`gh pr create`, add `--draft` if the caller wants a draft). Title and body per the style below.

**PR already exists** → do **not** open a second one. The push above already updated its commits; now refresh the PR to match the new commit set:

- **Title** — update it if the change's scope shifted (e.g. more than the original commit now).
- **Body** — regenerate the `## Summary` from the current commit range so it reflects everything on the branch, not just the first commit.

## PR body style

Keep it skimmable. A single `## Summary` with 1–4 tight bullets describing **only what changed**. No `## Test plan`, no checklists, no padding headings (`## Context`, `## Notes`). Title = conventional (`type(scope): description`) derived from the commits.

## Editing title/body of an existing PR

Try `gh pr edit <number> --title "<title>" --body "$BODY"` first. If it fails, fall back to REST:

```bash
gh api --method PATCH repos/<owner>/<repo>/pulls/<number> \
  -f title="<title>" -f body="$BODY"
```

## On failure

- `gh` not authenticated → tell the user to run `gh auth login`.
