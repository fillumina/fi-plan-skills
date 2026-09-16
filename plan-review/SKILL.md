---
name: plan-review
description: Review all changes made during plan execution for quality, completeness, and fit with the original requirements. Run after plan-execute completes.
disable-model-invocation: true
---

# Plan Review

Review all changes made during plan execution and identify opportunities for improvement.

## Context

Read these to understand what was intended and what was done:

- `plan/BRIEF.md` — the original goal, constraints, decisions
- `plan/COMMON.md` — shared context and cross-phase decisions
- `plan/PHASE_*.md` — per-phase instructions and completion criteria
- `git log --oneline -20` — commits made during execution
- `git diff <first-plan-commit>..HEAD` — full diff of all changes

## What to look for

You have the advantage of seeing a working solution. Your job is to identify how its quality might improve. Consider the solution against the requirements, look for stronger approaches, and identify any fragile or unclear areas that would benefit from refinement.

## Scope

Be specific about *why* a change would help, not just what to change. If a different approach is clearly stronger, show it. The acting model will decide what to act on.

## Output

Write `plan/REVIEW.md`. This document is written for a model that will act on it — cite files and line numbers, and explain the impact of each suggestion.

Include a `## Summary` section at the end with a brief, direct assessment for the user: what works, what could be improved, what needs attention.

After writing the file, present the Summary to the user.
