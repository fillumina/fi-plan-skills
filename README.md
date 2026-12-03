# Plan skills geared towards limited context models

Plan Skills help you plan and ship code changes when every token counts. They’re designed for models with 100K tokens of context or less, including local models.

- **Compressed shared context.** A short `COMMON.md` file captures the goals, decisions, and constraints that several phases need. Each worker gets that file and a focused assignment that outlines which parts of the code to work on and points to the relevant files and tests. It gets only the earlier results it needs, not the whole conversation.
- **Short skill instructions.** Spend more of the model's context on code, tool output, and tests.
- **A plan sized to the change.** Use the full phased workflow to split a complex change into phases that fit your model, or use the shortcut to plan and run a small change in one command.
- **One worker at a time.** There are no parallel edits to reconcile, and the workflow fits local setups that can run only one model job at a time.
- **Verified Git checkpoints.** The coordinator checks the commit for each completed or partial phase. If work gets derailed, you can resume from a checkpoint or revert an individual phase without discarding earlier verified work. Recheck any later phases that depended on it.
- **Finished plans stay on record.** When you land a phased change with `fi-plan-merge-squash`, it archives the plan in `docs/plans/<change>/` on `main`. You can look up what was decided, what each phase delivered, and what was checked.

## Choose a workflow

Start with [`/skill:fi-plan-help`](fi-plan-help/SKILL.md) if you are not sure which command to use. It gives advice without starting work.


| If you need to…                                               | Use…                                                                                                                                                                                                                                                                       |
| ------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Plan and run a small change without the full phased workflow. | Use `/skill:fi-plan-create` as a shortcut. It writes a temporary plan and runs the work in sequence on your current branch, all in one command. It skips branch setup, a separate brief, and a separate plan review. It keeps the plan until the whole change is verified. |
| Plan a more complex change that may need multiple phases.     | Use the full phased workflow below. It lets you review the plan before implementation and resume from saved checkpoints. Choose it for the size and risk of the change, not the size of the repository.                                                                    |


## Run a phased change

1. **Prepare the branch.** Run `/skill:fi-plan-branch` if you do not already have the right feature branch. None of the planning or execution commands creates a branch for you.
2. **Save the decisions.** Discuss a problem, a fix or a feature freely and when you feel the argument has been researched enough use `/skill:fi-plan-brief` to save those decisions and any open questions in `plan/BRIEF.md` (not to preserve the conversation). Rerun it when decisions change.
3. **Write and inspect the plan.** Use `/skill:fi-plan-phased` to write the shared instructions in `plan/COMMON.md` and one file per phase. A small change may fit in one phase. Split wider work, or work that would exceed the worker's context limit, into parts you can check separately. The phases run one at a time to keep execution simple. Each file says what the phase needs and how to check its result. The skill reviews the plan without starting implementation. Inspect it before running the next command.
4. **Start or resume work.** Run `/skill:fi-plan-execute`. It starts the plan executor orchestrator. It records the starting commit for review, sends one phase at a time to fresh workers, and checks their commits. A partial result can unlock other work only if that work's prerequisites are met. The skill can make one targeted recovery attempt per partial phase and reports what remains unfinished.
5. **Review the result.** A separate review gives you another chance to catch issues missed during implementation, even if you use the same model. Run `/skill:fi-plan-review` to check the branch changes against the agreed requirements from the recorded starting commit. It writes findings to `plan/REVIEW.md` without changing the implementation.
6. **Land the change when you choose.** Using branches for features helps making them separated by the main trunk so it's easier to experiment over them before merging with the main code. When you feel the code is ready run `/skill:fi-plan-merge-squash` to combine the branch changes into one commit on `main` and archive the finished plan in `docs/plans/<change>/`. The archive keeps the brief and review if present, the shared instructions, and the phase results and checks. The active `plan/`, its working summaries, and `fix/` stay off `main`. An unfinished plan, an existing archive with the same name, or untracked files (including ignored files) in an excluded directory can block the squash.

## How phases help, and where they fall short

Both the coordinating agent (the orchestrator) and the workers are designed to work with limited context, the amount of information a model can use at once. The orchestrator reads the plan, starts workers, and verifies their results without reading the whole implementation. Each worker starts fresh with its assignment, the shared constraints, and only the earlier results it needs. This leaves more of the worker's token budget for the relevant code and tests. When the worker's actual limit is unknown, the planner uses 100,000 tokens as an estimate.

Each completed or partial phase saves its changes, status, and checks in the same commit. If a later phase gets stuck, you keep the work already verified. You can resume from the recorded state in a new session or with a different model instead of repeating work that is already done.

## Install

Copy the `fi-plan-*` directories into `~/.agents/skills/`, or ask your coding agent to install the skills from this repository. Then run `/skill:fi-plan-help` to get started. The skills run only when you invoke them.

**Bash requirement:** `/skill:fi-plan-merge-squash` requires Bash to be installed and available on your `PATH`.

## Resume an older plan

Preserve its phase statuses and comments. Update `COMMON.md` and the phase files to match the current templates instead of regenerating the plan. If work has already started, use the verified commit immediately before the first phase as the review base.

## Tests

Run `bash fi-plan-merge-squash/tests/merge-squash.sh` from the repository root. The test creates and removes disposable Git repositories and does not change your branches. Set `TMPDIR` to choose where to place them.