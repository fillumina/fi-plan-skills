### Phase <N>: <title>

**Status:** PENDING

**Depends on:** Phase <N-1> (or None for Phase 1)

**Completion Criteria:**

- ...
- ...

**Instructions:**

<Only what's unique to this phase. Shared context belongs in plan/COMMON.md. Describe the expected outcome, not the code. Use <include src="summaries/<file>.sum" /> tags to reference pre-parsed context for read-only files.>

**Keep this phase atomic:** it must be the smallest unit of work that cannot be split further. It is unsplittable only if the code it depends on must stay live in the working context (cannot be captured in a written note), or if the change spans code that must change together with no seam. If the research/exploration can be separated from the change via an intermediate document, split it into an analysis phase and apply phases. As a safety net, every committed phase must leave the project in a working, coherent state — nothing left half-done, no follow-up required to fix it. When in doubt, split.

**Comments:**

- None
