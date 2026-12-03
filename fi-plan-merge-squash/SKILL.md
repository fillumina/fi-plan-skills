---
name: fi-plan-merge-squash
description: Squash a feature branch into main and archive its finished phased plan.
disable-model-invocation: true
---

# Squash-merge and archive the plan

1. Verify the current branch is the one the user asked to squash. If the branch is wrong or tracked changes are uncommitted, stop and resolve that with the user before running the script.
2. Write the commit message. Use `git log main..HEAD --oneline` to account for the commits being squashed.
3. For a finished phased plan, run `$BASE/scripts/merge-squash.sh --archive-plan "<change>" -m "<message>"`. Use the change name the user supplied, or derive a short name from the feature branch using lowercase letters, digits, and single hyphens. The archive at `docs/plans/<change>/` contains `COMMON.md`, `PHASE_N.md` with their verification notes, and `BRIEF.md` and `REVIEW.md` if present. Working summaries are not archived. For work with no phased plan, omit `--archive-plan`.
4. Omit `-m` if the user wants to review the staged result on `main` before committing. The active `plan/` and `fix/` are excluded by default. Pass repository-relative directories only when the user has chosen different exclusions; keep `plan` excluded when archiving.
5. If the script refuses, report the reason. Do not retry without the archive flag to get around an unfinished plan or name collision. It also protects all untracked files inside excluded directories, including ignored ones. If the squash fails after switching branches, leave the state intact and inspect it before attempting another run. Do not force a checkout or delete files to get past a refusal.
6. Verify that `main` has the archive but not the active plan or other excluded directories, and that the original plan remains on the feature branch. If you stopped for review, verify the staged result instead and say nothing has been committed yet.
