#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
usage: merge-squash.sh [infra-dir ...] [-m <commit-message>]

Squash-merge the CURRENT branch into main, excluding the given infra dirs
(they stay tracked on the current branch only). With no dirs given,
auto-detects from the candidates: fix, plan.

Run from the branch to squash. The script switches to main, performs the
squash, and — when it commits — switches back to the branch.

Rules:
  - must not run from main (nothing to squash)
  - worktree must be clean (tracked changes)
  - untracked files that switching to main would overwrite => refusing
  - untracked files inside an excluded dir => refusing (cleanup would delete them)
  - conflicting changes between branch and main => refusing (checked before touching main)
  - infra dir not present on the branch: skipped with a note
  - infra dir tracked on main AND modified on the branch: refusing
EOF
  exit 2
}

MSG=""
DIRS=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    -m) MSG="${2:-}"; shift 2 ;;
    -h|--help) usage ;;
    -*) echo "unknown flag: $1" >&2; usage ;;
    *) DIRS+=("$1"); shift ;;
  esac
done

TARGET=main
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "not a git repo" >&2; exit 1; }
git rev-parse --verify "$TARGET" >/dev/null 2>&1 || { echo "target branch not found: $TARGET" >&2; exit 1; }

SRC="$(git branch --show-current)"
[[ -n "$SRC" ]] || { echo "detached HEAD; check out the branch to squash first" >&2; exit 1; }
[[ "$SRC" != "$TARGET" ]] || { echo "already on $TARGET — check out the branch to squash first" >&2; exit 1; }

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "worktree on $SRC is not clean (unstaged or staged changes); commit or stash first" >&2
  exit 1
fi

# Untracked (non-ignored) files that main tracks would be clobbered by the checkout.
mapfile -t UNTRACKED < <(git ls-files --others --exclude-standard)
if [[ ${#UNTRACKED[@]} -gt 0 ]]; then
  COLLIDE=()
  for f in "${UNTRACKED[@]}"; do
    git cat-file -e "$TARGET:$f" 2>/dev/null && COLLIDE+=("$f")
  done
  if [[ ${#COLLIDE[@]} -gt 0 ]]; then
    echo "refusing: untracked files would be overwritten when switching to $TARGET:" >&2
    printf '  %s\n' "${COLLIDE[@]}" >&2
    echo "commit, stash, or remove them first" >&2
    exit 1
  fi
fi

# Resolve candidates: explicit dirs, or auto-detect from fix/plan present on the branch.
if [[ ${#DIRS[@]} -eq 0 ]]; then
  for c in fix plan; do
    git ls-tree --name-only "$SRC" -- "$c" | grep -q . && DIRS+=("$c")
  done
fi

EXCLUDE=()
MB="$(git merge-base "$TARGET" "$SRC")"
for d in "${DIRS[@]:+${DIRS[@]}}"; do
  if ! git ls-tree --name-only "$SRC" -- "$d" | grep -q .; then
    echo "note: $d not present on $SRC — nothing to exclude"
    continue
  fi
  if git ls-files --others --exclude-standard -- "$d" | grep -q .; then
    echo "refusing: untracked files inside $d would be deleted by the cleanup:" >&2
    git ls-files --others --exclude-standard -- "$d" | sed 's/^/  /' >&2
    exit 1
  fi
  if git ls-tree --name-only "$TARGET" -- "$d" | grep -q .; then
    if git diff --name-only "$MB" "$SRC" -- "$d" | grep -q .; then
      echo "refusing: $d is tracked on $TARGET and modified on $SRC —" >&2
      echo "  excluding it would be a deletion, including it breaks the invariant;" >&2
      echo "  resolve it manually before squashing" >&2
      exit 1
    fi
    echo "note: $d is tracked on $TARGET but unchanged on $SRC — nothing to do"
    continue
  fi
  EXCLUDE+=("$d")
done

if ! git merge-tree --write-tree "$TARGET" "$SRC" >/dev/null; then
  echo "refusing: $SRC and $TARGET have conflicting changes —" >&2
  echo "  resolve the conflicts on $SRC (merge/rebase $TARGET in) before squashing" >&2
  exit 1
fi

echo "squashing $SRC into $TARGET (excluding: ${EXCLUDE[*]:-none})"
git checkout -q "$TARGET"
if ! git merge --squash "$SRC"; then
  # Defensive: a conflicted squash leaves no MERGE_HEAD, so restore main to
  # HEAD and drop the untracked files the merge brought in (worktree was clean).
  git reset -q
  git checkout -q -- .
  for f in $(git ls-files --others --exclude-standard); do
    case " ${UNTRACKED[*]:-} " in *" $f "*) ;; *) rm -f -- "$f" ;; esac
  done
  git checkout -q "$SRC"
  echo "squash failed unexpectedly — $TARGET restored, back on $SRC" >&2
  exit 1
fi

for d in "${EXCLUDE[@]:+${EXCLUDE[@]}}"; do
  if git diff --cached --name-only | grep -q "^$d/"; then
    git restore --staged -- "$d"
    rm -rf -- "$d"
    echo "excluded: $d"
  fi
done

if git diff --cached --quiet; then
  git checkout -q "$SRC"
  echo "no changes to commit — $SRC already reflected in $TARGET; back on $SRC"
  exit 0
fi

echo "--- staged for commit ---"
git diff --cached --stat

if [[ -n "$MSG" ]]; then
  git commit -q -m "$MSG"
  git checkout -q "$SRC"
  echo "committed on $TARGET; back on $SRC"
else
  echo "staged on $TARGET and ready — review, commit, then 'git checkout $SRC' to return"
fi
