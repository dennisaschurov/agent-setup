#!/usr/bin/env bash
#
# Prune stale local branches and their worktrees whose work has landed or whose
# PR was closed without merging.
#
# A branch is eligible for deletion when its last commit is older than the
# staleness window AND any signal holds:
#   1. Its PR is MERGED on GitHub. Squash and rebase merges rewrite commits, so
#      `git branch --merged` misses them; the merged-PR signal is authoritative.
#   2. Its PR is CLOSED without merge. Abandoned review work is safe to drop
#      once past the staleness window.
#   3. It has zero commits not already in the default branch (checked with
#      `git cherry`). This catches work that landed with no matching PR head
#      name (fast-forward, cherry-pick).
#
# Hard guard: a branch that heads an OPEN PR is never deleted, even if its
# commits are already in the default branch. Deleting it would break the PR.
#
# Branches with unmerged commits and no PR (local-only abandoned work) stay.
#
# Defaults to dry-run. Pass --apply to delete.

set -euo pipefail

DAYS=4
APPLY=0
FORCE_WORKTREE=0
FETCH=1

usage() {
  cat <<'EOF'
Usage: prune-branches.sh [--days N] [--apply] [--force-worktree] [--no-fetch]

  --days N           Only delete branches whose last commit is older than N days
                     (default: 4).
  --apply            Perform deletions. Without this flag the script only prints
                     what it would do (dry-run).
  --force-worktree   Remove worktrees even if they have uncommitted changes.
                     Off by default; dirty worktrees are reported and skipped.
  --no-fetch         Skip fetching the default branch. Faster, but the
                     "already in default branch" check may be stale.

A branch is deleted only when its last commit is older than --days AND its PR
is merged, its PR is closed without merge, or all its commits are already in
the default branch. A branch that heads an open PR, or has unmerged commits
with no PR, is kept. The default branch and the current HEAD are never touched.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --days) DAYS="${2:?--days needs a value}"; shift 2 ;;
    --days=*) DAYS="${1#*=}"; shift ;;
    --apply) APPLY=1; shift ;;
    --force-worktree) FORCE_WORKTREE=1; shift ;;
    --no-fetch) FETCH=0; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

command -v git >/dev/null || { echo "git not found" >&2; exit 1; }
command -v gh >/dev/null || { echo "gh (GitHub CLI) not found; needed for PR state" >&2; exit 1; }
gh api user -q .login >/dev/null 2>&1 || { echo "gh cannot reach the GitHub API. Run: gh auth login" >&2; exit 1; }

DEFAULT_BRANCH="$(gh repo view --json defaultBranchRef -q .defaultBranchRef.name 2>/dev/null || true)"
[[ -n "$DEFAULT_BRANCH" ]] || DEFAULT_BRANCH="$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##' || echo main)"
CURRENT_BRANCH="$(git rev-parse --abbrev-ref HEAD)"
NOW="$(date +%s)"
CUTOFF=$(( DAYS * 86400 ))

if [[ "$FETCH" -eq 1 ]]; then
  git fetch --quiet origin "$DEFAULT_BRANCH" 2>/dev/null || true
fi
# Compare against the freshest default ref available.
if git rev-parse --verify --quiet "refs/remotes/origin/$DEFAULT_BRANCH" >/dev/null; then
  COMPARE_REF="origin/$DEFAULT_BRANCH"
else
  COMPARE_REF="$DEFAULT_BRANCH"
fi

echo "Default branch: $DEFAULT_BRANCH (comparing against $COMPARE_REF)"
echo "Current branch: $CURRENT_BRANCH"
echo "Staleness window: $DAYS days"
[[ "$APPLY" -eq 1 ]] && echo "Mode: APPLY (deletions will happen)" || echo "Mode: dry-run (no changes)"
echo

MERGED_SET="$(mktemp)"
CLOSED_SET="$(mktemp)"
OPEN_SET="$(mktemp)"
WT_MAP="$(mktemp)"
trap 'rm -f "$MERGED_SET" "$CLOSED_SET" "$OPEN_SET" "$WT_MAP"' EXIT

gh pr list --state merged --limit 1000 --json headRefName -q '.[].headRefName' | sort -u > "$MERGED_SET"
# --state closed includes merged PRs and can crowd out older abandons; search
# for closed-without-merge only.
gh pr list --search 'is:pr is:unmerged is:closed' --limit 1000 --json headRefName -q '.[].headRefName' | sort -u > "$CLOSED_SET"
gh pr list --state open   --limit 1000 --json headRefName -q '.[].headRefName' | sort -u > "$OPEN_SET"

# Map branch -> worktree path from porcelain output.
git worktree list --porcelain | awk '
  /^worktree / { path=$2 }
  /^branch / { ref=$2; sub("refs/heads/","",ref); print ref"\t"path }
' > "$WT_MAP"

is_merged()   { grep -qxF "$1" "$MERGED_SET"; }
is_closed()   { grep -qxF "$1" "$CLOSED_SET"; }
has_open_pr() { grep -qxF "$1" "$OPEN_SET"; }
worktree_of() { awk -F'\t' -v b="$1" '$1==b {print $2}' "$WT_MAP"; }
# True when the branch has no commits missing from the default branch.
in_default()  { [[ -z "$(git cherry "$COMPARE_REF" "$1" 2>/dev/null | grep '^+' || true)" ]]; }

CANDIDATES=()   # "branch|ts|reason"
KEPT=0

while IFS='|' read -r branch ts; do
  [[ "$branch" == "$DEFAULT_BRANCH" || "$branch" == "$CURRENT_BRANCH" ]] && continue

  if has_open_pr "$branch"; then
    KEPT=$((KEPT + 1)); continue
  fi

  reason=""
  if is_merged "$branch"; then
    reason="merged PR"
  elif is_closed "$branch"; then
    reason="closed PR"
  elif in_default "$branch"; then
    reason="commits already in $DEFAULT_BRANCH"
  else
    KEPT=$((KEPT + 1)); continue
  fi

  age=$(( NOW - ts ))
  if (( age < CUTOFF )); then
    printf 'keep  %-45s %s but only %d days old\n' "$branch" "$reason" $(( age / 86400 ))
    continue
  fi
  CANDIDATES+=("$branch|$ts|$reason")
done < <(git for-each-ref --format='%(refname:short)|%(committerdate:unix)' refs/heads)

echo
echo "Kept $KEPT branch(es): open PR, or unmerged commits with no PR."
echo

if [[ ${#CANDIDATES[@]} -eq 0 ]]; then
  echo "No stale, landed or closed-PR branches to prune."
  exit 0
fi

echo "Deletion candidates (older than $DAYS days, landed or closed PR):"
printf '  %-45s %-8s %-32s %s\n' "BRANCH" "AGE(d)" "REASON" "WORKTREE"
for entry in "${CANDIDATES[@]}"; do
  IFS='|' read -r branch ts reason <<< "$entry"
  wt="$(worktree_of "$branch")"
  printf '  %-45s %-8s %-32s %s\n' "$branch" $(( (NOW - ts) / 86400 )) "$reason" "${wt:-<none>}"
done
echo

if [[ "$APPLY" -ne 1 ]]; then
  echo "Dry-run complete. Re-run with --apply to delete the branches above."
  exit 0
fi

for entry in "${CANDIDATES[@]}"; do
  IFS='|' read -r branch ts reason <<< "$entry"
  wt="$(worktree_of "$branch")"
  if [[ -n "$wt" ]]; then
    if [[ -n "$(git -C "$wt" status --porcelain 2>/dev/null)" && "$FORCE_WORKTREE" -ne 1 ]]; then
      echo "skip  $branch: worktree $wt has uncommitted changes (use --force-worktree to override)"
      continue
    fi
    if [[ "$FORCE_WORKTREE" -eq 1 ]]; then
      git worktree remove --force "$wt"
    else
      git worktree remove "$wt"
    fi
    echo "removed worktree $wt"
  fi
  git branch -D "$branch"
  echo "deleted branch $branch"
done

echo
echo "Done. Run 'git fetch --prune' to drop stale remote-tracking refs if needed."
