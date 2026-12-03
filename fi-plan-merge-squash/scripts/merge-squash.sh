#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
usage: merge-squash.sh [infra-dir ...] [--archive-plan <change>] [-m <commit-message>]

Squash-merge the current branch into main, keeping the listed directories on
that branch only. By default, exclude fix and plan. Paths are relative to the
repository root. With -m, commit on main and return to the original branch.
Without -m, leave the result staged on main for review.
With --archive-plan, stage a finished plan under docs/plans/<change>/ as part
of the squash. Use a lowercase name with letters, digits, and hyphens.

The script refuses tracked worktree changes, branch conflicts, excluded paths
already tracked on main, and any untracked files (including ignored files)
inside an excluded directory. Branch switches also protect ignored files.
EOF
}

MSG=""
ARCHIVE_NAME=""
DIRS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --archive-plan)
      if [[ $# -lt 2 || ! "$2" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
        echo "invalid archive name: use lowercase letters, digits, and hyphens" >&2
        exit 2
      fi
      ARCHIVE_NAME="$2"; shift 2 ;;
    -m)
      [[ $# -ge 2 && -n "$2" ]] || { usage >&2; exit 2; }
      MSG="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "unknown flag: $1" >&2; usage >&2; exit 2 ;;
    *) DIRS+=("$1"); shift ;;
  esac
done

TARGET=main
ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "not a Git worktree" >&2; exit 1; }
cd -- "$ROOT"
git show-ref --verify --quiet "refs/heads/$TARGET" || { echo "target branch not found: $TARGET" >&2; exit 1; }

SRC="$(git branch --show-current)"
[[ -n "$SRC" ]] || { echo "detached HEAD; check out the branch to squash first" >&2; exit 1; }
[[ "$SRC" != "$TARGET" ]] || { echo "already on $TARGET — check out the branch to squash first" >&2; exit 1; }

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "worktree on $SRC is not clean (unstaged or staged changes); commit or stash first" >&2
  exit 1
fi

[[ ${#DIRS[@]} -gt 0 ]] || DIRS=(fix plan)
EXCLUDE=()
for d in "${DIRS[@]}"; do
  d="${d%/}"
  d="${d#./}"
  if [[ -n "$ARCHIVE_NAME" && ( "docs/plans/$ARCHIVE_NAME" == "$d" || "docs/plans/$ARCHIVE_NAME" == "$d/"* ) ]]; then
    echo "refusing: archive destination is inside excluded directory $d" >&2
    exit 1
  fi
  if git cat-file -e "refs/heads/$TARGET:$d" 2>/dev/null; then
    echo "refusing: $d is already tracked on $TARGET; it cannot be kept exclusive to $SRC" >&2
    exit 1
  fi
  # Deliberately omit --exclude-standard so this includes ignored files.
  untracked="$(git ls-files --others -- ":(top,literal)$d")"
  if [[ -n "$untracked" ]]; then
    printf 'refusing: untracked files inside %s (possibly ignored); move them out before retrying:\n%s\n' "$d" "$untracked" >&2
    exit 1
  fi
  kind="$(git cat-file -t "refs/heads/$SRC:$d" 2>/dev/null)" || continue
  if [[ "$kind" != tree ]]; then
    echo "refusing: $d is not a directory on $SRC" >&2
    exit 1
  fi
  EXCLUDE+=("$d")
done

SRC_REF="refs/heads/$SRC"
TARGET_REF="refs/heads/$TARGET"
if ! MERGED_TREE="$(git merge-tree --write-tree "$TARGET_REF" "$SRC_REF")"; then
  echo "refusing: $SRC and $TARGET have conflicting changes —" >&2
  echo "  resolve the conflicts on $SRC (merge/rebase $TARGET in) before squashing" >&2
  exit 1
fi

archive_error() { printf 'refusing: %s\n' "$1" >&2; exit 1; }

if [[ -n "$ARCHIVE_NAME" ]]; then
  ARCHIVE_DIR="docs/plans/$ARCHIVE_NAME"
  PLAN_EXCLUDED=false
  for d in "${EXCLUDE[@]:+${EXCLUDE[@]}}"; do
    if [[ "$d" == plan ]]; then PLAN_EXCLUDED=true; fi
  done
  "$PLAN_EXCLUDED" || archive_error "archiving requires a tracked plan/ directory excluded from the squash"

  for ref in "$TARGET_REF" "$MERGED_TREE"; do
    if git cat-file -e "$ref:$ARCHIVE_DIR" 2>/dev/null; then
      archive_error "archive already exists at $ARCHIVE_DIR"
    fi
    for d in docs docs/plans; do
      kind="$(git cat-file -t "$ref:$d" 2>/dev/null)" || continue
      [[ "$kind" == tree ]] || archive_error "$d must be a directory for plan archives"
    done
  done
  for d in docs docs/plans; do
    if [[ -L "$d" || ( -e "$d" && ! -d "$d" ) ]]; then archive_error "$d must be a directory for plan archives"; fi
  done
  if [[ -e "$ARCHIVE_DIR" || -L "$ARCHIVE_DIR" ]]; then archive_error "archive already exists at $ARCHIVE_DIR"; fi

  ARCHIVE_FILES=()
  HAS_COMMON=false
  HAS_PHASE=false
  while IFS=$'\t' read -r -d '' entry file; do
    case "$file" in
      plan/COMMON.md|plan/BRIEF.md|plan/REVIEW.md) ;;
      *) [[ "$file" =~ ^plan/PHASE_[0-9]+\.md$ ]] || continue ;;
    esac
    case "$entry" in
      '100644 blob '*|'100755 blob '*) ;;
      *) archive_error "$file must be a regular tracked file" ;;
    esac
    if [[ "$file" == plan/COMMON.md ]]; then HAS_COMMON=true; fi
    if [[ "$file" == plan/PHASE_* ]]; then
      HAS_PHASE=true
      status="$(git show "$SRC_REF:$file" | sed -n 's/^\*\*Status:\*\* //p')"
      [[ "$status" == DONE ]] || archive_error "$file is not DONE"
    fi
    ARCHIVE_FILES+=("$file")
  done < <(git ls-tree -rz "$SRC_REF" -- plan)
  if ! "$HAS_COMMON" || ! "$HAS_PHASE"; then archive_error "archive requires plan/COMMON.md and at least one completed phase"; fi
fi
echo "squashing $SRC into $TARGET (excluding: ${EXCLUDE[*]:-none})"
git checkout -q --no-overwrite-ignore "$TARGET"
if ! git merge --squash --no-overwrite-ignore "refs/heads/$SRC"; then
  echo "squash failed on $TARGET; leaving the worktree and index as-is for inspection" >&2
  exit 1
fi

for d in "${EXCLUDE[@]:+${EXCLUDE[@]}}"; do
  path=":(top,literal)$d"
  if ! git diff --cached --quiet -- "$path"; then
    # Remove the staged additions and their tracked worktree copies, not the directory recursively.
    git restore --source=HEAD --staged --worktree -- "$path"
    echo "excluded: $d"
  fi
done

if [[ -n "$ARCHIVE_NAME" ]]; then
  mkdir -p -- docs/plans
  mkdir -- "$ARCHIVE_DIR"
  staged=()
  for file in "${ARCHIVE_FILES[@]}"; do
    destination="$ARCHIVE_DIR/${file##*/}"
    git show "$SRC_REF:$file" > "$destination"
    staged+=("$destination")
  done
  git add -- "${staged[@]}"
  echo "archived completed plan in $ARCHIVE_DIR"
fi
if git diff --cached --quiet; then
  git checkout -q --no-overwrite-ignore "$SRC"
  echo "no changes to commit — back on $SRC"
  exit 0
fi

echo "--- staged for commit ---"
git diff --cached --stat

if [[ -n "$MSG" ]]; then
  git commit -q -m "$MSG"
  echo "committed on $TARGET"
  git checkout -q --no-overwrite-ignore "$SRC"
  echo "back on $SRC"
else
  printf 'staged on %s and ready — review, commit, then return with: git checkout --no-overwrite-ignore %q\n' "$TARGET" "$SRC"
fi
