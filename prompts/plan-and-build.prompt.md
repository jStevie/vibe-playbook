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

Consult Product Architect when the slice introduces a subsystem/service, frontend or design-system architecture, public API/schema/auth/data-boundary change, cross-cutting dependency, enterprise scale, performance/cost-sensitive design, multiple viable approaches, or unresolved architectural conflict. Record its advice in the plan; it does not implement.

For significant UX/visual redesign, include design references/captures and request the Architect's frontend output. For backend/data/API/scale work, require contract, consistency, failure, migration, observability, and capacity constraints.

## BUILD

- Confirm branch is persistent `vibe`.
- For bug work, follow `DEBUG:` first unless root cause, reproduction, and failing regression evidence already exist.
- Build only the approved slice and use Given/When/Then criteria.
- If a named action is active in `.vibe/CHECKPOINTS.md`, keep all micro-commits within it.
- Preserve `.env.example`, fail-loud env validation, pins, and backward-compatible migrations.
- Run targeted verification, then report command, exit status, and relevant output.
- Mark any unrun or unsupported result `UNVERIFIED`.
- When this command completes the action, close its ledger entry at the final content commit before committing the closure update. If GAUNTLET is the remaining phase, leave it active for GAUNTLET to close.
- Hand results to the gauntlet.

## SPIKE

Use only to answer a stated technical uncertainty:

- Isolate throwaway work in an explicitly named sandbox under the working directory.
- Set a timebox and success question before starting.
- Never place sandbox output into production or `main`.
- Delete or identify the sandbox at the end.
- Return evidence, decision, limitations, and next production slice; anything not proven is `UNVERIFIED`.
- Consult Product Architect when the spike compares materially different implementation approaches; use its tradeoff labels to select the production path.
