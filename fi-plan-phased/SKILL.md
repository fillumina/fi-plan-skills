---
name: fi-plan-phased
description: Author a phased plan for execution in a fresh session. Does not execute it.
disable-model-invocation: true
---

# Author a phased plan

1. **Establish the goal.** Read `plan/BRIEF.md` if it exists; otherwise use the caller's notes. Resolve any missing decision about the goal, scope, or acceptance criteria before calling the plan ready. Verify the current branch is the feature branch for this work. If it is not, stop and ask the user to prepare one with `fi-plan-branch`.
2. **Write the plan.** Use `template_common.md` and `template_phase.md` beside this skill to create `plan/COMMON.md` and `plan/PHASE_N.md`. Record the current branch and leave the review base `UNSET`. Put a constraint in `COMMON.md` only if several phases need it. A fresh worker must be able to follow its phase with those two documents and the repository. Do not regenerate a plan with execution history; preserve its statuses and comments.
3. **Review before committing.** For a multi-phase plan, ask a fresh agent to check that each phase has testable criteria, names its prerequisites, fits the worker's context, and leaves the project working. Fix the findings, then commit only the plan files you wrote or changed. Report what is ready and stop; the user starts `fi-plan-execute` separately.

## Size phases for the worker

- Use the worker's stated context limit. If none is given, assume a **100,000-token window**. Leave room for code reads, tool output, implementation, and verification. The planner's or orchestrator's larger window is not the worker's budget.
- Split at a boundary you can verify and commit without leaving the project broken. Keep tightly coupled changes together. For research that won't fit alongside implementation, use a discovery phase that leaves a short decision note for the later worker.
- Name actual prerequisites rather than automatically depending on the previous phase. When only one result from an earlier phase is needed, name the required result. This lets unrelated work continue if a phase is incomplete.
- Point workers to relevant source and tests. For a large read-only dependency, link to a short summary in `plan/summaries/` only if it saves substantial reading. List the source paths and treat live source as authoritative. Read files a phase changes directly. Do not copy summaries into phase documents.
- Give each phase its own verification. Add a final integration check if the phases have to work together in a way their individual checks cannot cover.
