# Playbook Journal

## 2026-12-29 - v1.0.0 and Action Memory

- Scaffolded the reusable `templates/`, six-agent gauntlet, and plan/build, gauntlet, push, and promote prompts.
- Added action-based `CHECKPOINT:` and `UNDO:` ranges through `.vibe/CHECKPOINTS.md`, exclusive clean baselines, full-range `git revert`, and conflict-file hard stops.
- Added explicit app-only post-`PROMOTE` return to `vibe` with branch verification and dirty-tree halt behavior; retained direct-`main` maintenance for `vibe-playbook`.
- Documented sequential reviewer fallback, `UNVERIFIED`, `scale_tier`, `SPIKE:`, and the 2-cycle gauntlet cap.
- Captured this origin rationale, decisions, and edge-case rules in `.playbook/` so future maintenance does not depend on chat history.

## 2026-12-29 - Meta-Memory Reconciliation

- Found `.playbook/ORIGIN_SPEC.md` described undo as generic `git revert`, while the live prompt uses `git revert --no-commit <start-hash>..<end-hash>`, captures conflicts before aborting, and reports the file list.
- Updated the origin record to match the real command and conflict workflow. Verified the branch exception, sequential-review fallback, quality gates, ADRs, filenames, and manifest cross-reference already agree.

## 2026-12-29 - Push Trigger Aliases

- Added `push it up` and `push up` as aliases for the default `origin/vibe` push workflow, evaluated after `push to main` and `push vibe to main` to prevent promotion-shadowing.
- Defined `vibe-playbook` janitorial defluff: remove runtime/scratch/editor noise while preserving the framework files on `main`.
- Added distinct maintainer and app-development session starters in `README.md`, including adoption, gradual conformance, promotion routing, and final `vibe` return.
- Added canonical top-level `agents/` and `prompts/`; `.github/` is now an exact vibe-only Copilot mirror and `.playbook/` remains vibe-only maintainer memory.
- Fixed the README session starters so app sessions identify the public canonical source and do not assume source `.github/`; maintainer sessions switch to `vibe` before reading `.playbook/`.
- Added `RECOVER:` for crash-safe reconstruction from Git state, active checkpoints, and journal/manifest evidence without destructive or silent recovery.
- Added proportional repository/external research discipline to the always-on constitution, with evidence citations and privacy boundaries.
- Added a published framework maintainer `AGENTS.md` and copyable `bootstrap/AGENTS.md`; downstream app-root copies are stripped from app `main`, while framework root guidance remains on framework `main`.
- Documented that `AGENTS.md` auto-loading is tool-dependent and explicit bootstrap prompts remain the fallback.
- Added permission-safe contribution routing: preserve work on denied pushes, prefer confirmed PRs, then offer fork + informal issue, patch, message, or stop without publishing.
- Added thin root AGENTS pointer installation/stripping, heavy-command locks, explicit staging/rollback, comment hygiene, and human-only irreversible guards; agent mirrors now use `.agent.md`.
- Added project instruction discovery, scoped manifest inventory, implementation precedence, and explicit owner escalation for direct rule conflicts.
- Added explicit human-direction precedence and structured `PLAYBOOK BOUNDARY` approvals for playbook defaults, with non-overridable platform safety boundaries.
- Added optional clean `dev` promotion routes; `push to main` uses existing `dev` as an integration gate and never creates it silently.
- Added an on-demand Product Architect advisor for complex full-product design decisions without changing the default gauntlet.
- Added first-class demo/test instances, idempotent fictional seed/reset, smoke and critical-workflow benchmarks, thresholds, and scale-tier safeguards.
