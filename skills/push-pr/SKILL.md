---
name: push-pr
description: Push the current branch to GitHub and create a pull request in this repo. Commits uncommitted changes first via the repo commit skill. Use when the user says push, /push-pr, wants to push changes, create a PR, or open a pull request.
---

# Push & PR

You know `git push` and `gh pr create`. This skill only carries what's non-obvious in **this** repo. When running inside a worktree, prefix git with `git -C "<worktree_path>"` and run `gh` with cwd = the worktree.

## Before pushing

- Never push on `main`/`master` — stop and tell the user to branch first.
- If there are uncommitted changes, run the [commit](../commit/SKILL.md) skill first (it owns the security scan, commitlint, and GPG rules).
- If `git log origin/main..HEAD` is empty, there is nothing to push — stop.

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

Try `gh pr edit <number> --title "<title>" --body "$BODY"` first. On this repo it currently fails (gh v2.55.0) with a deprecated-classic-projects GraphQL error — verified — so fall back to REST, which sets title and body in one call and is the reliable path here:

```bash
gh api --method PATCH repos/<owner>/<repo>/pulls/<number> \
  -f title="<title>" -f body="$BODY"
```

A newer `gh` may fix `gh pr edit`; until then prefer REST for edits.

## On failure

- `gh` not authenticated → tell the user to run `gh auth login`.
