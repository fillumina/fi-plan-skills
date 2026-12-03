#!/usr/bin/env bash
set -euo pipefail

script=$(cd -- "$(dirname -- "$0")/../scripts" && pwd)/merge-squash.sh
scratch=$(mktemp -d "${TMPDIR:-$PWD}/merge-squash-tests.XXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }

new_repo() {
  mkdir "$scratch/$1"
  cd "$scratch/$1"
  git init -q -b main
  git config user.name Fixture
  git config user.email fixture@example.test
  printf 'plan/*.local\n/checkout.local\n' > .gitignore
  printf 'old\n' > app.txt
  git add .gitignore app.txt
  git commit -qm base
  git switch -qc feature
  mkdir plan
  printf 'brief\n' > plan/BRIEF.md
  printf 'new\n' > app.txt
  git add app.txt plan/BRIEF.md
  git commit -qm feature
}

expect_refusal() {
  local message="$1" before
  shift
  before=$(git rev-parse main)
  if bash "$script" -m 'feature squash' "$@" > "$scratch/output" 2>&1; then
    fail "expected refusal: $message"
  fi
  grep -Fq -- "$message" "$scratch/output" || fail "wrong reason for refusal: $message"
  [[ $(git branch --show-current) == feature ]] || fail 'changed branches on refusal'
  [[ $(git rev-parse main) == "$before" ]] || fail 'changed main on refusal'
}

new_repo ignored-note
printf 'keep this\n' > 'plan/my notes.local'
git check-ignore -q 'plan/my notes.local'
expect_refusal 'untracked files inside plan'
[[ $(< 'plan/my notes.local') == 'keep this' ]] || fail 'ignored note lost'

new_repo untracked-note
printf 'keep this\n' > plan/notes.md
expect_refusal 'untracked files inside plan'
[[ $(< plan/notes.md) == 'keep this' ]] || fail 'untracked note lost'

new_repo ignored-checkout
git switch -q main
printf 'tracked on main\n' > checkout.local
git add -f checkout.local
git commit -qm 'track a file on main'
git switch -q feature
printf 'keep this\n' > checkout.local
git check-ignore -q checkout.local
expect_refusal 'would be overwritten'
[[ $(< checkout.local) == 'keep this' ]] || fail 'ignored checkout file lost'

new_repo already-on-main
git switch -q main
mkdir -p plan
printf 'main notes\n' > plan/MAIN.md
git add plan/MAIN.md
git commit -qm 'track plan on main'
git switch -q feature
expect_refusal 'plan is already tracked on main'

new_repo conflict
git switch -q main
printf 'conflict\n' > app.txt
git commit -qam 'change app on main'
git switch -q feature
expect_refusal 'have conflicting changes'

new_repo explicit-directory
mkdir 'extra[1]'
printf 'private plan\n' > 'extra[1]/PLAN.md'
git add -- ':(literal)extra[1]'
git commit -qm 'add another plan directory'
bash "$script" plan 'extra[1]' -m 'feature squash' > "$scratch/output"
[[ -z $(git ls-tree --name-only main -- 'extra[1]' plan) ]] || fail 'explicit directory committed on main'
[[ $(< 'extra[1]/PLAN.md') == 'private plan' ]] || fail 'explicit directory lost on feature'
new_repo staged-review
bash "$script" > "$scratch/output"
[[ $(git branch --show-current) == main ]] || fail 'staged review did not stay on main'
[[ $(git diff --cached --name-only) == app.txt ]] || fail 'wrong staged changes'
[[ ! -e plan ]] || fail 'plan left on main'
[[ $(git show feature:plan/BRIEF.md) == brief ]] || fail 'plan lost on feature'

new_repo committed-squash
bash "$script" -m 'feature squash' > "$scratch/output"
[[ $(git branch --show-current) == feature ]] || fail 'did not return to feature'
[[ $(git show main:app.txt) == new ]] || fail 'feature not merged'
[[ -z $(git ls-tree --name-only main -- plan) ]] || fail 'plan committed on main'
[[ $(< plan/BRIEF.md) == brief ]] || fail 'plan lost on feature'
[[ -z $(git status --porcelain) ]] || fail 'feature worktree left dirty'

complete_plan() {
  printf '# Plan\n' > plan/COMMON.md
  printf '# Phase 1\n\n**Status:** %s\n\n## Comments\n\n- Ran the checks.\n' "${1:-DONE}" > plan/PHASE_1.md
  printf '# Review\n' > plan/REVIEW.md
  mkdir plan/summaries
  printf 'temporary summary\n' > plan/summaries/source.sum
  git add plan
  git commit -qm 'record plan results'
}

new_repo archive-commit
complete_plan
before=$(git rev-parse feature)
archive=docs/plans/example-change
bash "$script" --archive-plan example-change -m 'feature squash' > "$scratch/output"
[[ $(git branch --show-current) == feature ]] || fail 'archived merge did not return to feature'
[[ $(git rev-parse feature) == "$before" ]] || fail 'archiving changed the feature branch'
[[ $(git show main:app.txt) == new ]] || fail 'code not merged with archived plan'
[[ -z $(git ls-tree --name-only main -- plan) ]] || fail 'active plan committed on main'
for file in BRIEF.md COMMON.md PHASE_1.md REVIEW.md; do
  cmp -s <(git show "feature:plan/$file") <(git show "main:$archive/$file") ||
    fail "archive differs from source: $file"
done
[[ -z $(git ls-tree --name-only main -- "$archive/summaries") ]] || fail 'working summaries archived'

new_repo archive-staged
complete_plan
before=$(git rev-parse main)
bash "$script" --archive-plan example-change > "$scratch/output"
[[ $(git branch --show-current) == main ]] || fail 'archive staging did not stay on main'
[[ $(git rev-parse main) == "$before" ]] || fail 'staged archive advanced main'
git show ":$archive/PHASE_1.md" | grep -qF 'Ran the checks.' || fail 'verification notes not staged'
[[ ! -e plan ]] || fail 'active plan left on main during review'

new_repo archive-partial
complete_plan PARTIAL
expect_refusal 'plan/PHASE_1.md is not DONE' --archive-plan example-change

new_repo archive-existing
complete_plan
git switch -q main
mkdir -p "$archive"
printf 'existing record\n' > "$archive/BRIEF.md"
git add docs
git commit -qm 'archive an earlier plan'
git switch -q feature
expect_refusal 'archive already exists' --archive-plan example-change
[[ $(git show "main:$archive/BRIEF.md") == 'existing record' ]] || fail 'archive was overwritten'

new_repo archive-invalid-name
complete_plan
expect_refusal 'invalid archive name' --archive-plan ../elsewhere

new_repo archive-symlink
complete_plan
ln -s -- "$scratch" docs
expect_refusal 'docs must be a directory for plan archives' --archive-plan example-change
[[ -L docs && ! -e "$scratch/plans" ]] || fail 'archive followed or removed a local symlink'

new_repo archive-excluded
complete_plan
expect_refusal 'archive destination is inside excluded directory docs' --archive-plan example-change docs plan
printf 'Merge squash tests passed.\n'
