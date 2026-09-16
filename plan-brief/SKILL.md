---
name: plan-brief
description: Consolidate the current conversation's exploration into BRIEF.md — a durable, human-readable record of the conclusions actually agreed upon. Writes plan/BRIEF.md by default, or <dir>/BRIEF.md if the user appends a target directory (e.g. spike) at the end of the invocation. Only ever invoked directly by the user, never on the model's own initiative. Safe to invoke repeatedly — consolidates into the existing document rather than duplicating it.
disable-model-invocation: true
---

# Plan Brief Consolidation

Write or update the target `BRIEF.md` by consolidating the conversation so far: keep the conclusions that were actually agreed upon, and discard whatever was explored, proposed, or considered and then rejected along the way. The output is a record of where things landed, not a transcript of how they got there.

## Target directory

The default target directory is `plan/`. If the user appended a directory in the invocation arguments (the `User:` line at the end of this document, e.g. `spike`), use that instead. Every reference to `BRIEF.md` below means the one inside the target directory.

This document exists to survive things a conversation can't survive: compaction, a session switch, a long gap before work resumes on it. Anything decided that only lives in this conversation is at risk until it's consolidated here.

## Structure

```markdown
# Brief: <one-line goal>

## Goal
<what done looks like>

## Scope
<what this covers, and explicitly what it doesn't>

## Decisions
<agreed conclusions, each with the reason it was settled on — not the
  alternatives that were considered and dropped>

## Constraints
<limits, assumptions, things any later reader needs to respect>

## Open Questions
<things still unresolved — genuinely undecided, or questions that need
  to be put back to the user before work can proceed confidently>
```

Omit any section with nothing in it.

## Consolidation rules

- Keep only what was agreed. If three approaches were discussed and one was chosen, record the choice — not the two that were discarded. It's not important to record why that option was chosen unless it's relevant to the implementation.
- Don't record the discussion's history (who suggested what, in what order). Record its outcome.
- Genuinely unresolved points go in Open Questions, not folded into Decisions as if they were settled.
- Write it so someone with zero access to this conversation can read it cold and understand the current state. No "as discussed above" — restate anything that matters.

## Updating an existing BRIEF.md

1. If the target directory does not exist, create it.
2. If the target `BRIEF.md` already exists, read it first. Integrate new conclusions into it — correct or replace anything superseded, add anything new, move anything from Open Questions to Decisions once it's actually resolved. Don't just append; the result should read as one coherent current state, not a stack of updates layered on top of each other.
3. Keep it concise. If it's growing long, prefer trimming or rewriting stale content over accumulating everything ever discussed. This is a brief, not an archive.
4. Commit the result: `git add <target-dir>/BRIEF.md && git commit -m "<target-dir>: consolidate brief"`. This creates a checkpoint so the agreed-upon plan can be referenced or reverted to later.

---

Invocation arguments — if the user invoked this skill with arguments (e.g. a target directory like `spike`), they are appended after this document as a line beginning with `User:`. If no such line is present, no arguments were passed.
