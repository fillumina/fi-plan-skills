---
name: plan-create
description: Break a task into phases and execute them sequentially via sub-agents. For smaller problems — no branch setup, no briefing.
disable-model-invocation: true
---

# Plan Create

Break the current task into small phases, write a plan, then dispatch one sub-agent per phase sequentially.

## Workflow

1. **Write the plan.** Create `<workspace>/plan-<objective>.md`. Derive `<objective>` from the task (short, lower-case, hyphen-separated).
   ```markdown
   # Plan: <one-line goal>

   ## Phase 1: <title>
   - **What:** <brief description>
   - **Files:** <target files>
   - **Done when:** <objective criterion>

   ## Phase 2: <title>
   ...
   ```

   - Break the work into small phases a single sub-agent can complete comfortably
   - Each phase needs an objective completion criterion
   - End with a verification phase (tests, lint, build)

2. **Execute sequentially.** For each phase in order:
   - Launch one fresh sub-agent
   - Instruct it to read the plan file, execute the assigned phase, and commit its changes
   - Wait for it to finish before starting the next
   - Never run more than one sub-agent at a time

3. **Handle failures.** If a sub-agent reports it couldn't complete a phase, stop and surface the issue to the user.

4. **Check and report.** Verify the work across all phases, summarize the result for the user, then delete the plan file.
