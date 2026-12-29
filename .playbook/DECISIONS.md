# Playbook Decisions

| ID | Decision | Rationale | Trade-off |
| --- | --- | --- | --- |
| ADR-001 | `UNDO:` selects action ranges from `.vibe/CHECKPOINTS.md`, not the last five raw commits. | Micro-commits are implementation details; users remember outcomes and need one coherent rollback unit. | The action ledger must be opened and closed consistently. |
| ADR-002 | Keep `.playbook/` separate from `templates/`. | Maintainer rationale should persist here without being copied as app bootstrap pollution. | Some model history exists only in this repository; link it explicitly from the manifest. |
| ADR-003 | Require app `PROMOTE` to run `git switch vibe` plus branch verification. | Prevents follow-up app work from accidentally landing on clean `main`. | Promotion halts if dirty state blocks the switch; framework promotion instead uses its own `.github/` and `.playbook/` defluff rules. |
| ADR-004 | Use top-level `agents/` and `prompts/` as canonical sources, with exact `.github/` mirrors only on `vibe`. | Gives non-Copilot models tool-neutral Markdown while retaining Copilot discovery. | The mirror must pass `scripts/sync-copilot-mirror.sh --check`; `.github/` is stripped from `main`. |

## Status

All entries are `Accepted`. Supersede by appending a new ADR; do not rewrite historical choices.
