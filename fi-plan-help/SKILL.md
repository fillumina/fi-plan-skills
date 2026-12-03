---
name: fi-plan-help
description: Choose a planning workflow and find the next command.
disable-model-invocation: true
---

# Plan Skills quick guide

If the user describes their change or where they left off, recommend one next step and say why. Otherwise, show the choices below. Give advice only; leave running the command to the user.

## Pick a workflow

- **One session:** Use no planning skill if you can understand, implement, and check the change in one session.
- **Small change with multiple workers:** Use `/skill:fi-plan-create` to plan and run the change on the current branch. It keeps the temporary plan if any work is unfinished.
- **Work that needs checkpoints or must survive interruptions:** Use the phased workflow below.

## Phased workflow

1. `/skill:fi-plan-branch`: Prepare a feature branch if you are not already on the right one.
2. `/skill:fi-plan-brief`: Optionally save agreed decisions in `plan/BRIEF.md`. Repeat as decisions change.
3. `/skill:fi-plan-phased`: Write and review the plan. Inspect it before starting execution.
4. `/skill:fi-plan-execute`: Start or resume the plan. Workers handle one phase at a time; partial results don't block independent phases.
5. `/skill:fi-plan-review`: Review the result from the recorded execution base.
6. `/skill:fi-plan-merge-squash`: If you choose to land the work, squash it onto `main` and archive the finished plan in `docs/plans/<change>/`. The active `plan/` stays on the feature branch.

For the full sequence and worker context rules, see the [README](../README.md).
