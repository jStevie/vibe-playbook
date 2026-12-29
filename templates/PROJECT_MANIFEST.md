# Project Manifest

## Identity

- **Purpose:** <!-- One sentence. -->
- **Scale tier:** <!-- niche | growth | enterprise -->
- **Primary users:** <!-- Who depends on this? -->
- **Status:** <!-- Prototype | active | production -->

## Commands

| Task | Command |
| --- | --- |
| Install | <!-- exact command --> |
| Configure | `cp .env.example .env` and replace placeholders |
| Validate | `.vibe/smoke.sh` |
| Test | <!-- exact command --> |
| Build | <!-- exact command --> |
| Run | <!-- exact command --> |
| Troubleshoot | <!-- exact command and expected signal --> |

## Environment

- Required keys are documented in `.env.example`.
- Startup fails loudly on missing or invalid required values.
- Secrets are local or managed externally; never committed.

## Architecture Map

| Area | Entry point | Responsibility | Dependencies |
| --- | --- | --- | --- |
| <!-- UI/API/job --> | <!-- path:symbol --> | <!-- concise --> | <!-- concise --> |

## Project Instruction Sources

| Path | Scope | Owner | Notes |
| --- | --- | --- | --- |
| <!-- AGENTS.md / CLAUDE.md / .cursorrules / CONTRIBUTING.md / tool config --> | <!-- repository or directory --> | <!-- project/team --> | <!-- rules or conflict reference --> |

## Invariants

- <!-- Data, authorization, API, or operational invariant. -->
- Direct dependencies remain pinned.
- Schema changes are backward compatible and expand-before-contract.

## Decisions and Risks

- Durable decisions: `.vibe/DECISIONS.md`
- Rollback notes:
  - <!-- Required for auth, secrets, or schema changes. -->
- Known risks:
  - <!-- Risk, scope, mitigation, owner. -->

## Progress

| Date | Slice | Status | Evidence |
| --- | --- | --- | --- |
| <!-- YYYY-MM-DD --> | <!-- outcome --> | <!-- done/blocked --> | <!-- command or file:line --> |
