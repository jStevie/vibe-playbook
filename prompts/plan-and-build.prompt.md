---
description: Plan a slice, build it, or run a bounded spike.
agent: Builder
---

Choose one mode from the invocation.

## PLAN

Do not edit or generate production code. (Eligible `< 15`-line single-file `FAST_TRACK` doc/CSS/test/typo fixes may skip `PLAN:` and go straight to prefilter + checkpoint.) Read only `Accepted` entries in `.vibe/DECISIONS.md` and mark replaced decisions `Superseded`. Return:

1. Objective and smallest vertical slice. Keep each slice to ~5–8 modified files or ~400 changed lines; if larger, split into numbered sequential slices before invoking `BUILD:`.
2. Files/symbols expected to change; no placeholders without a reason.
3. Risk route: `FAST_TRACK` only for classifier-approved copy/docs, CSS-only presentation, or tests; otherwise `FULL`, including refactors, auth/security, persistence/schema/API, cross-cutting dependencies, shared contracts, and every non-release slice. Promotions use `PROMOTE`, never `FULL`.
4. Data/schema and public-contract changes.
5. Edge, failure, race, auth, and migration cases.
6. Given/When/Then acceptance criteria.
7. Exact lint, typecheck, unit-test, broader verification, and manual-check commands.
8. Blast radius, rollback notes, and required manifest updates.

Consult Product Architect when the slice introduces a subsystem/service, frontend or design-system architecture, public API/schema/auth/data-boundary change, cross-cutting dependency, enterprise scale, performance/cost-sensitive design, multiple viable approaches, or unresolved architectural conflict. Record its advice in the plan; it does not implement.

For significant UX/visual redesign, include design references/captures and request the Architect's frontend output. For backend/data/API/scale work, require contract, consistency, failure, migration, observability, and capacity constraints.

## BUILD

- Confirm branch is persistent `vibe`.
- For bug work, follow `DEBUG:` first unless root cause, reproduction, and failing regression evidence already exist.
- Build only the approved slice and use Given/When/Then criteria.
- If a named action is active in `.vibe/CHECKPOINTS.md`, keep all micro-commits within it.
- Preserve `.env.example`, fail-loud env validation, pins, and backward-compatible migrations.
- Run targeted verification, then report command, exit status, and relevant output.
- Run configured lint, typecheck, and unit tests through `scripts/heavy-run.sh --prefilter` on POSIX or `scripts/heavy-run.cmd --prefilter` on Windows before any reviewer subagent. Missing configuration/wrappers are repaired first; actual failures return to Builder.
- Never alter application code for transient infra/environment failures (timeout, port collision, missing daemon); mark the check `UNVERIFIED` and report it separately from code regressions.
- **2-strike retry breaker:** if the exact same command, test, or edit fails twice with the same error signature, stop retrying, mark the hypothesis `UNVERIFIED`, and pivot or escalate to `DEBUG:` / human review.
- **Context overflow guard:** if context nears capacity or output truncates mid-edit, stop editing, leave a `PARTIAL:` note in `.vibe/CHECKPOINTS.md`, and hand off to `RECOVER:` in a fresh session.
- Mark any unrun or unsupported result `UNVERIFIED`.
- When this command completes the action, close its ledger entry at the final content commit before committing the closure update. If GAUNTLET is the remaining phase, leave it active for GAUNTLET to close.
- Hand results to `FAST_TRACK`, `FULL`, or `PROMOTE` gauntlet routing.
- End with one exit status line: `STATUS: SLICE_COMPLETE | BLOCKED_HUMAN_APPROVAL | INTERRUPTED_EXTERNAL`.

## SPIKE

Use only to answer a stated technical uncertainty:

- Isolate throwaway work in an explicitly named sandbox under the working directory.
- Set a timebox and success question before starting.
- Never place sandbox output into production or `main`.
- Delete or identify the sandbox at the end.
- Return evidence, decision, limitations, and next production slice; anything not proven is `UNVERIFIED`.
- Consult Product Architect when the spike compares materially different implementation approaches; use its tradeoff labels to select the production path.
