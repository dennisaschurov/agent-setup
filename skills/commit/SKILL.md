---
name: commit
description: Stage, branch, and commit changes safely. Use when the user says commit, /commit, wants to commit changes, create a commit, or push staged work. Handles security checks and repository commit conventions.
---

# Commit

You know git. This skill only carries what's non-obvious about committing in **this** repo. When running inside a worktree, prefix git with `git -C "<worktree_path>"`.

## Never commit on the default branch

Detect the default branch (usually `main`). If it is checked out, create `feat/{slug}` or `fix/{slug}` first (`fix/` for bug fixes). Never commit on the default branch.

## Security scan — BLOCK before committing

Inspect the staged diff. **Stop and warn — do not commit** — if it introduces:

- Secrets: `sk-`, `AKIA`, `-----BEGIN`, `password=`, `secret=`, `token=`.
- Credential files: `.env`, `.env.*`, `*.pem`, `*.key`, `credentials.json`.

**Warn** (let the user include or unstage) on likely-accidental files: `.DS_Store`, `.vscode/`, `.idea/`, or lockfile changes with no matching `package.json` change.

## Message: commitlint-conventional

Follow the repository's commit convention. If none is documented, use Conventional Commits: `type: description`, lowercase, no trailing period. Optional scope: `feat(auth): ...`.

If the repository uses release-please: use `feat` or `fix` for deployable PRs; docs-only PRs do not need a release, but dependency updates do.

## Signing and hooks

Commit normally: `git commit -m "type: description"`.

- **Never** bypass configured signing or hooks.
- **Signing fails:** stop and hand the user the exact `git commit -m "..."` command to run themselves. Do not work around it.
- **A pre-commit hook fails:** fix, re-stage, retry.
