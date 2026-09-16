# Why Plan

This is the reasoning behind the plan-* skills. It is documentation, not a directive. It exists so the intent doesn't have to be re-derived from scratch.

## The idea

Exploring a problem with an agent leaves the agent carrying the cognitive load of every tentative, exploration and dead end. Writing a plan distills that into the outcome — what was agreed, not how it was reached — and produces something that can be reviewed before any work starts.

A phased plan adds checkpoints on top: each phase has explicit completion criteria and its own commit. A finished phase is a verified, revertable point you can always return to. The plan keeps the model on its track, bounding how far it can drift into unknown territory.

## Pros

- **Focus.** Each sub-agent works a narrow, well-specified slice, free of the exploration's noise.
- **Verified checkpoints.** Per-phase commits with objective completion criteria; failures are caught at phase boundaries, not at the end.
- **Surgical revert.** A failed phase is undone in isolation and a corrected plan resumes from a known-good commit. A single session yields one giant, entangled diff.
- **Review points.** The plan and each phase can be reviewed and redirected — adaptation happens where you're looking at it.
- **Controlled adaptation.** The plan doesn't prevent change; it channels it into discrete, reviewable boundaries instead of silent mid-flight drift.
- **Resumable.** The plan lives on disk, committed. It survives crashes, session switches, model changes and long gaps.
- **Model-size neutral.** The wording is relative ("small phases", "complete comfortably") so any model sizes phases to its own abilities. No size references exist in the skills, so nothing needs tuning per model.

## Cons

- **Planning cost.** The plan must be well crafted; a bad plan fails late. Mitigated by the review gate and the revert loop.
- **Handoff loss.** Sub-agents know the plan, not the conversation. Worth it only when the plan is a faithful distillation.
- **Overhead.** Branch, plan files, dispatch, verification. Not worth it for small tasks.
- **Slower.** Strictly sequential, so wall-clock latency is higher than a single pass.

## When to use it

**Use the plan for any substantial work** — where failure is expensive, the task spans enough that drift would compound, the outcome is non-trivial, or work must survive interruption. This holds at every model size.

On a small, limited model it is more of a **necessity**: a long session degrades and can't hold the work. On a big model it is a **preference**: the model could do it in one session, but the checkpoints, revertability and drift control still win.

**Use a single session** for small fixes and tight feedback loops, where the ceremony outweighs the work and the discussion itself is the working material.
