# Plan Skills

## plan-create

Break a task into phases and execute them via sub-agents. The entry point for smaller problems.

1. Writes a lightweight plan file (`plan-<objective>.md`)
2. Dispatches one sub-agent per phase, sequentially
3. Verifies the work and reports back
4. Cleans up the plan file

No branch setup, no briefing needed. Just delegate and go.

---

## The Full Plan Workflow

For larger tasks, four skills replace a single long session (which degrades under compaction) with a structured plan-then-execute flow, kept resumable on disk.

### The Pieces

**plan-branch**  
Trivial setup: creates a feature branch and an empty `plan/` directory. Invoke via `plan-branch` early if you want to choose the branch name deliberately. If skipped, the full plan workflow handles it automatically.

**plan-brief**  
Consolidates the conversation's agreed conclusions into `plan/BRIEF.md`, discarding anything considered and rejected along the way. Safe to call repeatedly — it updates rather than duplicates.

**plan-phased**  
The actual plan-authoring logic: reads `BRIEF.md`, writes `plan/COMMON.md` and per-phase `plan/PHASE_N.md` files. Normally invoked by the full plan workflow, not directly.

**plan-execute**  
Executes the plan in `plan/COMMON.md` as the orchestrator.

**plan-review**  
Reviews all changes made during plan execution for quality, completeness, and fit with the original requirements. Run after plan-execute completes.

### Typical Flow

1. Create a new feature branch with `plan-branch` (even after some exploratory chat)
2. Explore a problem in conversation
3. *(optional)* Call `plan-brief` whenever something is worth locking in
4. Call `plan-phased` to generate the phased plan from `BRIEF.md`
5. If you chose to wait, review `plan/`, then run `plan-execute`
6. Once all phases are done, run `plan-review` for a quality check
7. Review the feature branch and merge or discard it

### When to Use plan-branch or plan-brief Directly

Use `plan-branch` yourself if you want to choose the branch name rather than accept a generated one.

Use `plan-brief` yourself if you want to checkpoint understanding mid-conversation, before a session might run long or get compacted.
