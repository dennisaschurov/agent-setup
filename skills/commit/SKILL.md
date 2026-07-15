---
name: commit
description: Stage, branch, and commit changes safely in this repo. Use when the user says commit, /commit, wants to commit changes, create a commit, or push staged work. Handles security checks, commitlint-conventional messages, and GPG signing.
---

# Commit

You know git. This skill only carries what's non-obvious about committing in **this** repo. When running inside a worktree, prefix git with `git -C "<worktree_path>"`.

## Never commit on main

If `git branch --show-current` is `main`/`master`, create `feat/{slug}` or `fix/{slug}` first (`fix/` for bug fixes). Never commit on the default branch.

## Security scan — BLOCK before committing

Inspect the staged diff. **Stop and warn — do not commit** — if it introduces:

- Secrets: `sk-`, `AKIA`, `-----BEGIN`, `password=`, `secret=`, `token=`.
- Credential files: `.env`, `.env.*`, `*.pem`, `*.key`, `credentials.json`.

**Warn** (let the user include or unstage) on likely-accidental files: `.DS_Store`, `.vscode/`, `.idea/`, or lockfile changes with no matching `package.json` change.

## Message: commitlint-conventional

Enforced by commitlint (`@commitlint/config-conventional`) — a bad subject fails the commit. Format `type: description`, lowercase, no trailing period. Types: `feat|fix|build|chore|ci|docs|style|refactor|perf|test`. Optional scope: `feat(auth): ...`.

## GPG signing is on

Commit normally: `git commit -m "type: description"`.

- **Never** use `--no-gpg-sign` or `--no-verify` — signing and hooks must run.
- **Signing fails** (passphrase not cached): stop and hand the user the exact `git commit -m "..."` command to run themselves. Do not work around it.
- **Pre-commit hook (lint-staged) fails:** fix, re-stage, retry.
