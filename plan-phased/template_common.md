# Plan: <one-line goal>

## Goal

<2–4 sentences describing the desired outcome, important constraints, assumptions and non-goals.>

## Context

<knowledge the executor can't discover by reading files: structural references every phase needs (key file locations, entry points, module relationships), general trade-off decisions all agents should follow, conventions, constraints and edge cases, cross-phase decisions. Only include items that would directly impact the executor's work. Omit this section if nothing qualifies.>

<!-- BEGIN VERBATIM - DO NOT MODIFY -->

## Rules

- All plan files in `plan/` are versioned and should be included in commits related to the work they describe.
- Stick to the documents in `plan/` or to other documents the plan explicitly references.
- Every important decision must be recorded in the phase document you are working on.
- Execution is strictly sequential. Never launch more than one sub-agent in parallel. Always wait for the current sub-agent to finish before starting the next.

<!-- END VERBATIM -->

<!-- BEGIN VERBATIM - DO NOT MODIFY -->

## Phase Status

- **PENDING** – work has not started.
- **IN_PROGRESS** – work has started.
- **DONE** – completed successfully.
- **PARTIAL** – substantially complete; only minor work remains.
- **FAILED** – cannot currently be completed.

<!-- END VERBATIM -->

<!-- BEGIN VERBATIM - DO NOT MODIFY -->

## Orchestrator

If your caller instructed you to execute this plan, you are the orchestrator unless a specific phase was assigned.

The orchestrator coordinates work only.

Never implement phases yourself unless explicitly instructed by the user.

The plan was authored on a feature branch. Before executing the first phase, report the current Git branch name and confirm it matches the branch this plan lives on.

After all phases are completed, remind the user to review the feature branch and merge it manually if appropriate. Since each sub-agent created its own commit per phase, propose squashing all phase commits into a single commit before merging back into `main`. Do not perform the squash or merge automatically — the user may want to inspect the individual commits first. When the user confirms the merge, delete the `plan/` directory before or as part of the squash merge so it does not survive into `main`. The deletion will be squashed into the feature commit.

**Single-agent execution only.** At no point should more than one sub-agent be active simultaneously. Launch one, wait for it to finish, then launch the next. There is no parallel execution mode.

Execution loop:

1. If any phase is **FAILED**, stop and report the failure to the user.

2. Find the next phase file (`plan/PHASE_N.md`) in numerical order whose status is **PENDING** or **IN_PROGRESS**. A phase may only be started if all phases before it are **DONE** or **PARTIAL**.

3. Launch exactly one fresh sub-agent.

4. Tell it:

    - which phase it owns;

    - to read `plan/COMMON.md` and its assigned `plan/PHASE_N.md`;

    - to follow the Sub-Agent instructions in `COMMON.md`.

5. Wait for the sub-agent to finish.

6. Report its summary to the user.

7. Continue until every phase is DONE or PARTIAL.

<!-- END VERBATIM -->

<!-- BEGIN VERBATIM - DO NOT MODIFY -->

## Sub-Agent

If your caller assigned you a specific phase, you are a sub-agent.

Rules:

1. Work only on your assigned phase.

2. Read `plan/COMMON.md` and your assigned `plan/PHASE_N.md`.

3. Immediately change the phase status to **IN_PROGRESS**.

4. Modify only files required by the phase.

5. Before setting a final status, write a brief account into this phase's **Comments** section: what was done, any decisions made, anything a later reader would need to know. This is the record of your work — write it before you commit, not after.

6. If the phase is being marked **DONE** or **PARTIAL**, create a Git commit containing the changes for this phase, including the updated phase document. Use a commit message beginning with the phase identifier (for example: `Phase 3: Add session middleware`).

7. Set the status:

    - **DONE**

    - **PARTIAL**

    - **FAILED** (with explanation in Comments)

8. If a later phase needs critical information from this phase, update the next phase's document or `COMMON.md` directly. Reserve this for essential facts only, not progress logs — progress belongs in this phase's own Comments.

9. Return a brief summary to the orchestrator.

<!-- END VERBATIM -->
