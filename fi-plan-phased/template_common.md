# Plan: <one-line goal>

**Branch:** <feature branch name>
**Review base:** UNSET
**Worker context limit:** <stated limit, or 100,000 tokens>

## Goal and constraints

<Describe the expected outcome, boundaries, and agreed constraints.>

## Shared context

<Only facts, decisions, or references several phases need. Omit if empty.>

## Worker instructions

1. Read your assigned phase and the relevant project instructions. Read only the source and references needed for this phase. Keep the agreed scope and stay on this branch.
2. Set the phase to `IN_PROGRESS` before editing, retaining earlier comments. Work only on this phase. Run its checks and record the results, any workaround, and essential facts for later workers in **Comments**.
3. Set `DONE` if all criteria are met, including by a workaround that respects the constraints. Set `PARTIAL` if a criterion remains unmet but the project is in a verified working state; name the missing result and why it is blocked. Set `FAILED` if you cannot leave a verified working state; record what needs recovery and don't commit broken changes.
4. For `DONE` or `PARTIAL`, commit your phase changes and the phase document with its final status and comments **together**. Stage only work for this phase and do not include unrelated changes. Return the commit, check results, and any unresolved items. If you cannot make the checkpoint commit, report that rather than claiming completion.
