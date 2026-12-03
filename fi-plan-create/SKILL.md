---
name: fi-plan-create
description: Plan and run a small change with one worker per phase, without branch setup or a brief.
disable-model-invocation: true
---

# Plan and run a small change

1. Write `plan-<objective>.md` in the workspace. Keep it short: the goal, the agreed constraints, and for each phase its scope, prerequisites, and checkable completion criteria. Use the existing branch. Keep closely related work together, but size each phase for the worker's context, not the planner's. Assume a 100,000-token worker window unless told otherwise; leave room for code, tool output, and checks.
2. Start one fresh worker for the first eligible phase. Give it only its phase and the context it needs. Ask it to run the phase checks, commit only its changes, and report the commit, the checks run, and anything unfinished. Wait and verify its result before dispatching the next worker.
3. If a phase is incomplete, record its missing result and proceed with independent phases if the worktree is safe. Stop if none remain or the state is unsafe. Do not waive a requirement or start work that needs the missing result.
4. Check the combined result. If complete, report the verified work and delete the temporary plan file. Otherwise keep the plan with the outstanding work recorded and report what is blocked. Use `fi-plan-phased` and `fi-plan-execute` for a plan that needs durable recovery across runs.
