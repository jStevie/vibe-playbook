# Project Manifest

## Identity

- **Purpose:** <!-- One sentence. -->
- **Scale tier:** <!-- niche | growth | enterprise -->
- **Primary users:** <!-- Who depends on this? -->
- **Status:** <!-- Prototype | active | production -->
- **Playbook mode:** on
- **Playbook source:** https://github.com/jStevie/vibe-playbook
- **Playbook branch:** main
- **Installed playbook revision:** <!-- canonical main SHA after adoption/update -->
- **Last playbook update check:** <!-- ISO-8601 timestamp after successful adoption/update verification -->
- **Collaboration mode:** <!-- solo | team; default solo -->
- **Shared vibe branch:** <!-- vibe -->
- **Workstream branch:** <!-- solo: same as shared; team: vibe-<owner|workstream> -->
- **Context owner:** <!-- person/team responsible for volatile local files -->

## Commands

| Task | Command |
| --- | --- |
| Install | <!-- exact command --> |
| Configure | `cp .env.example .env` and replace placeholders |
| Validate | `.vibe/smoke.sh` |
| Demo | <!-- exact non-production launch command; e.g. APP_MODE=demo --> |
| Demo URL | <!-- exact URL --> |
| Seed demo | <!-- exact idempotent command --> |
| Reset demo | <!-- exact destructive-to-demo-only command --> |
| Benchmark | `.vibe/demo-benchmark.sh` |
| Lint | <!-- exact simple-argv command; required for GAUNTLET --> |
| Typecheck | <!-- exact simple-argv command; required for GAUNTLET --> |
| Unit | <!-- exact simple-argv command; required for GAUNTLET --> |
| Test | <!-- exact command --> |
| Build | <!-- exact command --> |
| Run | <!-- exact command --> |
| Troubleshoot | <!-- exact command and expected signal --> |

Gauntlet commands must be explicit simple argv (no shell syntax), approved for the project, and use allowlisted runtimes/package tools or repository-local `scripts/`.
If a command is unavailable, record `UNVERIFIED` and run adoption/configuration repair before spawning reviewers; do not treat missing tooling as a passing check.

## Environment

- Required keys are documented in `.env.example`.
- Startup fails loudly on missing or invalid required values.
- Secrets are local or managed externally; never committed.

## Demo and Verification

- **Mode flag:** <!-- required, explicit, non-production value -->
- **Demo users/content:** <!-- fictional roles/content, or N/A -->
- **Smoke threshold:** <!-- startup/health expectation and maximum time -->
- **Critical workflow threshold:** <!-- Given/When/Then outcome and maximum time -->
- **Performance threshold:** <!-- load/latency/error target, or N/A by tier -->
- Demo mode fails loudly outside approved test targets and never uses real PII, production secrets, or external side effects.

## Test Credentials and Session Data

- **Credential/session source:** <!-- approved local store or secret manager -->
- **Environment/target:** <!-- exact non-production target -->
- **Scope/role:** <!-- minimum required role -->
- **Expiry/lifetime:** <!-- session or credential lifetime -->
- **Reset/cleanup:** <!-- exact command or procedure -->
- Task-authorized setup may create, read/use, store locally, refresh, redact, and delete only required ephemeral test data. Never print values or use production credentials.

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

## Gotchas

<!-- Cap at ~20 one-line repo-specific traps uncovered by DEBUG: or GAUNTLET:; prune obsolete items. -->
- <!-- Example: command flag, circular import, or test quirk to avoid repeating. -->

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
