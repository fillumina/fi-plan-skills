---
name: fi-plan-branch
description: Create a feature branch and prepare the plan directory.
disable-model-invocation: true
---

# Prepare a plan branch

1. Use the branch name the user gave. If none was given, suggest one and ask before creating it.
2. If `plan/` already contains files, tell the user and confirm whether to carry that plan onto the new branch. Do not delete it.
3. Run `git switch -c <branch-name>` and, only if it succeeds, `mkdir -p plan/`.
