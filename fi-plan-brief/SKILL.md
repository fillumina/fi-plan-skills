---
name: fi-plan-brief
description: Record agreed decisions in a brief that survives a session switch.
disable-model-invocation: true
---

# Consolidate a plan brief

Write or update `plan/BRIEF.md`. If the user passed a directory as an invocation argument (the appended `User:` line), write `BRIEF.md` there instead.

Read an existing brief first. Integrate changes into it rather than appending a history. Keep what was agreed, including any reason that matters to future work. Record unresolved choices as open questions, not decisions. Restate any context a reader cannot recover from the repository alone.

Use these headings where they apply:

- **Goal:** What done looks like.
- **Scope:** What is included and deliberately excluded.
- **Decisions:** What was agreed and why it matters.
- **Constraints:** Limits and assumptions the plan must respect.
- **Open Questions:** Decisions still needed.

Create the directory if needed. If the brief changed, stage only that file and commit it with `git commit --only -m "plan: consolidate brief" -- <path-to-BRIEF.md>` so other staged work is not included.
