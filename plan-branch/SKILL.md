---
name: plan-branch
description: Create a feature branch and an empty plan/ directory to prepare for a phased-plan workflow. Trivial setup step — no planning or judgment involved.
disable-model-invocation: true
---

# Plan Branch Setup

1. Ask the user for a feature branch name if one wasn't given. Suggest one based on whatever's being discussed.
2. `git checkout -b <branch-name>`
3. `mkdir -p plan/`
