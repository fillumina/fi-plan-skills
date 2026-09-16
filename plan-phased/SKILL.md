---
name: plan-phased
description: Author a self-contained execution plan of small, strictly sequential phases for later execution by a cold orchestrator session. Planning only — reports back, never executes, and never decides whether or when to execute; that is the caller's call. Usually run by a sub-agent dispatched via plan-create.
disable-model-invocation: true
---

# Phased Plan Authoring

Write documents a **cold session** will later execute. It cannot see this conversation or this skill, so the plan must pass forward the knowledge it needs — while leaving implementation decisions to the executor.

## Workflow

1. Read `plan/BRIEF.md` if it exists; otherwise use notes the caller passed with this skill, and ask the caller only if still unclear. Never invent the goal — a wrong goal poisons every downstream phase. This is your primary source of truth.
2. For files phases must **read but not modify**, launch sub-agents to create `plan/summaries/<path>.sum` containing only the contract surface: signatures, type definitions, key invariants, call sites, constraints. Never copy entire files.
3. Read `template_common.md`, fill it from `BRIEF.md`, save as `plan/COMMON.md`.
4. Read `template_phase.md`, fill in per phase, save as `plan/PHASE_1.md`, `plan/PHASE_2.md`, ... Use `<include src="summaries/<file>.sum" />` tags for read-only context.
5. Run `python3 build.py plan/` to inline the summaries. If Python is unavailable, skip — the tags are descriptive enough.
6. Commit the plan artifacts: `git add plan/ && git commit -m "plan: create phased plan"`.
7. Launch a fresh sub-agent to review all files in `plan/` for:
     - structural issues (missing dependencies, vague criteria, overlap)
     - clarity (expected outcome, target files)
     - missing context a cold executor would struggle with
     - no `.sum` covering a file a phase will modify
     - atomicity (see Phases below)
   Fix issues from its feedback.
8. Report the finished plan back with a brief summary. This skill's job ends here — do not begin executing any phase yourself.

## Guidance

### Brief vs summaries

- `plan/BRIEF.md` — the agreed goal, constraints, decisions from exploration. Human- and planner-facing; feeds `COMMON.md`.
- `plan/summaries/<file>.sum` — per-file contract extracts for read-only dependencies. Machine-facing; referenced only via `<include>` tags.

Do not write plan content into `summaries/`, and do not `<include>` `BRIEF.md` into a phase.

### Summaries

- Only summarize files **no phase will modify**; a file a phase touches is read live.
- Contain only what a phase will actually use: signatures, invariants, constraints, key call sites. Their purpose is to spare tokens — omit anything a phase won't need, never pad with general knowledge.
- Naming: `/` → `_`, e.g. `src/orders/handler.ts` → `summaries/src_orders_handler.ts.sum`.
- Use sub-agents to create them — saves planner tokens.

### Context

In `COMMON.md`, capture knowledge genuinely shared across phases: structural references, trade-off decisions, conventions, constraints/edge cases, cross-phase decisions. Discriminator: put an item here only if **several phases** need it — carrying it into every phase pays only when it would otherwise be re-read by multiple phases. If one phase alone needs an item, keep it in that phase's doc. Omit the section entirely if nothing is common across phases.

### Phases

- **Atomic, bias to split.** Each phase is the smallest unit that cannot be split further. When in doubt, split — a too-small phase costs one cheap context switch; an oversized one costs compactions, context rebuilds, and re-generation.
- **Separate exploration from change.** A research-heavy task is an analysis phase (reads + decides, no edits; writes a decision/reference document), then apply phases working from it. Choose the artifact to fit the content: a small decision goes as a short note in the next phase's doc; substantial or multi-phase context becomes a decision document that later phases update as understanding grows. This is how research-heavy units become splittable.
- **A unit cannot be split further when either holds:**
  - **Live reference.** The change depends on code whose nuance a written note would lose; the code must stay in the working context. If the understanding *can* be captured in a note (a `.sum` or decision note), it is splittable.
  - **Coherent coupling.** Parts must land together or the project breaks (e.g. frontend + backend of one feature); splittable only via a seam (feature flag, backward-compatible API, shim).
- **Safety net.** Every committed phase must leave the project working and coherent (builds/tests pass, no dangling refs, nothing half-done). This only rules out invalid splits — it never requires splitting.
- Do not create a phase for trivial work — fold it into the simplest adjacent phase, unless no such phase exists.
- Phases are **strictly sequential**, never parallel.
- Objective completion criteria; specify the **what** and **where**, leave the **how** to the executor.
- Shared context lives in `COMMON.md`, not repeated per phase.
- Keep each phase doc concise — every line costs executor context.
- The executor starts cold: only `plan/` and the repository.
- Minimize overlap; write so a phase can resume after interruption.
- End with a verification phase (tests, lint, build, or manual checks).
