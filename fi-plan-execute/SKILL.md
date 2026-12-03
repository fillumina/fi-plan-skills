---
name: fi-plan-execute
description: Execute the phased plan with one worker at a time.
disable-model-invocation: true
---

# Execute a phased plan

You are the orchestrator. Read `plan/COMMON.md` and scan the phase statuses and dependencies. Read comments only when they affect a checkpoint, dependency, or handoff. Keep source reads and implementation in the workers' sessions. If the plan is missing or the branch does not match `COMMON.md`, stop and report why.

## Start or resume

- If **Review base** is `UNSET` and no phase has started, require no staged or unstaged tracked changes. Record the current `git rev-parse HEAD` as the base and commit only `COMMON.md` before dispatching. Keep this value on resume. If a plan has already started but has no verified base, stop rather than setting a new one.
- Check the worktree and committed status. Resume a single interrupted phase first (`IN_PROGRESS`, or a final status that was written but not committed) only if you can account for any uncommitted work as part of that phase. Stop on unrelated or uncertain tracked changes, or a `FAILED` phase that still needs recovery. Do not reset or discard files. A `DONE` or `PARTIAL` entry only counts when its final status and evidence are in a checkpoint commit.

## Run phases

1. Pick the lowest-numbered `PENDING` phase whose dependencies are satisfied. A dependency on a whole phase requires `DONE`. A dependency on a specific result may be satisfied by a `PARTIAL` phase only if its comments and checks show that result was delivered.
2. Start one fresh worker. Give it `plan/COMMON.md`, its assigned phase file, and only the relevant results from earlier phases. If the planned phase exceeds this worker's actual context limit, split it at a verifiable boundary before dispatch rather than dropping requirements. Wait for the worker before dispatching another. Do not implement the phase yourself.
3. Verify that the reported commit is on the expected branch and contains the final phase status and check results. A claimed result that was not committed or checked does not unlock dependent work. After a verified `DONE` or `PARTIAL`, return to step 1. Do not ask the user to resolve a local blocker while safe work remains.
4. If step 1 finds no eligible phase, allow at most one recovery attempt per `PARTIAL` phase if a concrete approach could satisfy a missing criterion without changing the agreed scope. Record the attempt in that phase before dispatch and follow steps 2 and 3. Do not repeat a failed approach or ask a worker to bypass a blocker.

Finish when all phases are `DONE` or no safe work remains. Report the verified checkpoints, any unmet criteria, and which phases could not start. Do not call a partial run complete. Suggest `fi-plan-review`; do not merge.
