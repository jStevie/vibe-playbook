---
description: Plan a slice, build it, or run a bounded spike.
agent: Builder
---

Choose one mode from the invocation.

## PLAN

Do not edit or generate production code. Return:

1. Objective and smallest vertical slice.
2. Files/symbols expected to change; no placeholders without a reason.
3. Data/schema and public-contract changes.
4. Edge, failure, race, auth, and migration cases.
5. Given/When/Then acceptance criteria.
6. Exact verification commands and manual checks.
7. Blast radius, rollback notes, and required manifest updates.

## BUILD

- Confirm branch is persistent `vibe`.
- Build only the approved slice and use Given/When/Then criteria.
- Preserve `.env.example`, fail-loud env validation, pins, and backward-compatible migrations.
- Run targeted verification, then report command, exit status, and relevant output.
- Mark any unrun or unsupported result `UNVERIFIED`.
- Hand results to the gauntlet.

## SPIKE

Use only to answer a stated technical uncertainty:

- Isolate throwaway work in an explicitly named sandbox under the working directory.
- Set a timebox and success question before starting.
- Never place sandbox output into production or `main`.
- Delete or identify the sandbox at the end.
- Return evidence, decision, limitations, and next production slice; anything not proven is `UNVERIFIED`.
