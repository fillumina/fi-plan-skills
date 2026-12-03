---
name: fi-plan-review
description: Review the branch changes against the agreed plan and its checks.
disable-model-invocation: true
---

# Review a phased plan

1. Read `plan/COMMON.md`, `plan/BRIEF.md` if present, and the phase criteria and comments. Use the goal and constraints in `COMMON.md` when there is no brief.
2. Read **Review base** from `COMMON.md` and confirm it is a commit on this branch's history with `git merge-base --is-ancestor <review-base> HEAD`. If the base is missing, `UNSET`, or not an ancestor, report that instead of guessing. Use `git log --oneline <review-base>..HEAD` for the execution commits. Start with `git diff --stat <review-base>..HEAD` and read the actual changes in manageable parts. Distinguish uncommitted changes from this range.
3. Check the changed behavior against the requirements, including criteria left `PARTIAL` and phases that did not start. Distinguish missing behavior, regressions, and checks that were not run. Use the phase evidence but verify important claims against the actual code or tests. Do not make implementation changes.
4. Write `plan/REVIEW.md` with findings, locations, and practical impact. Put the items that need attention first. If the file changed, commit only that review on the feature branch. End the review with `## Summary` and present that summary to the user.
