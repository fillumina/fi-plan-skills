# Plan Skills

Agent skills for doing substantial work in a plan, instead of in one long session.

## The problem it solves

Exploring a problem with an agent leaves the agent carrying the cognitive load of every tentative, exploration and dead end. Long sessions also degrade: under compaction the early reasoning is summarised away, drift compounds invisibly, and a failure at the end puts all of it at risk at once.

Writing a plan distills the exploration into the outcome - what was agreed, not how it was reached - and produces something reviewable before any work starts. Phasing it adds checkpoints: each phase has explicit completion criteria and its own commit, so a finished phase is a verified, revertable point you can return to.

## The skills

| Skill | What it does |
|---|---|
| `plan-create` | Breaks a task into phases and executes them via sub-agents. The entry point for smaller problems: no branch setup, no briefing. |
| `plan-branch` | Trivial setup: a feature branch and an empty `plan/` directory. Call it deliberately if you want to choose the branch name. |
| `plan-brief` | Consolidates the conversation's agreed conclusions into `plan/BRIEF.md`, discarding what was considered and rejected. Safe to call repeatedly. |
| `plan-phased` | Authors the plan: reads `BRIEF.md`, writes `plan/COMMON.md` and per-phase `plan/PHASE_N.md`. Normally invoked by the workflow, not directly. |
| `plan-execute` | Executes the plan in `plan/COMMON.md` as the orchestrator. |
| `plan-review` | Reviews everything the execution changed: quality, completeness, fit with the original requirements. |
| `plan-merge-squash` | Squash-merges the branch into `main` while keeping the infra directories (`plan/`, `fix/`) out of main entirely. |

## The two workflows

**Smaller problems - `plan-create`.** Write a lightweight plan file, dispatch one sub-agent per phase sequentially, verify, clean up. Delegate and go.

**Larger problems - the full flow:**

1. `plan-branch` - create the feature branch (skipped and handled automatically if you go straight to the next step)
2. Explore the problem in conversation
3. *(optional, repeatable)* `plan-brief` - checkpoint what has been agreed so far
4. `plan-phased` - generate the phased plan from `BRIEF.md`
5. Review `plan/` if you want to, then `plan-execute`
6. `plan-review` - quality check on the result
7. `plan-merge-squash` - land it on `main`, minus the `plan/` directory

## Why it works, and what it costs

- **Focus.** Each sub-agent works a narrow, well-specified slice, free of the exploration's noise.
- **Verified checkpoints.** Per-phase commits with objective completion criteria, so failures surface at a phase boundary rather than at the end.
- **Surgical revert.** A failed phase is undone in isolation and a corrected plan resumes from a known-good commit.
- **Review points.** The plan and every phase can be reviewed and redirected, so adaptation happens where you are looking at it rather than silently mid-flight.
- **Resumable.** The plan lives on disk and is committed: it survives crashes, session switches, model changes and long gaps.
- **Model-size neutral.** The wording is relative ("small phases", "complete comfortably"), so any model sizes phases to its own ability.

Costs, honestly: a bad plan fails late (mitigated by the review gate and the revert loop); sub-agents know the plan but not the conversation; the ceremony is real (branch, plan files, dispatch, verification) and is not worth it for small tasks; and it is strictly sequential, so wall-clock time is higher than one pass.

## When to use it

Use a plan for any substantial work - where failure is expensive, the task is long enough for drift to compound, or the work has to survive interruption. On a small model this is closer to a necessity, since a long session degrades and cannot hold the work; on a large model it is a preference, because the checkpoints and revertability still win.

Use a single session for small fixes and tight feedback loops, where the ceremony outweighs the work and the discussion itself is the working material.

## Install

These skills are user-only (`disable-model-invocation: true`): they stay out of the model's prompt and are invoked deliberately, as `/skill:plan-create`. Arguments after the command are appended to the skill content as a `User: <args>` line.

```sh
for s in ~/Code/Skills/plan-skills/plan-*/; do
  ln -sfn "$s" ~/.agents/skills/"$(basename "$s")"
done
```

## Notes

`README-PLAN.md` is the original rationale, kept as written. `plan-help.md` is the original short guide to the skills.
