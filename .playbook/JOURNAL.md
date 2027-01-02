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
- Renamed Critic to Project Analyst and expanded it into whole-project intent, impact, regression, and acceptance-gap analysis.
- Added explicit human-direction precedence and structured `PLAYBOOK BOUNDARY` approvals for playbook defaults, with non-overridable platform safety boundaries.
- Added scoped non-production test credential/session handling, software-development-only scope, no AI co-author attribution, and upstream-first fetch/adapt/verify synchronization.
- Added optional clean `dev` promotion routes; `push to main` uses existing `dev` as an integration gate and never creates it silently.
- Added an on-demand Product Architect advisor for complex full-product design decisions without changing the default gauntlet.
- Strengthened Product Architect triggers for major UX/backend choices, SPIKE comparisons, repeated architecture BLOCKs, and irreversible changes; added relevant frontend and backend output sections.
- Added first-class demo/test instances, idempotent fictional seed/reset, smoke and critical-workflow benchmarks, thresholds, and scale-tier safeguards.
- Documented direct human-intent workflow and clarified that formal prompt re-authoring is optional, not a prerequisite.
- Added VIBE ON/OFF/STATUS, safe UNADOPT inventory/removal, automated defluff controls, direct-push-first policy, and owner-inclusive PR-only branch protection guidance.
- Added `DEBUG:` for evidence-first bug reproduction, root-cause confirmation, regression tests, smallest fix, and gauntlet validation.
- Made `bootstrap/AGENTS.md` and the root pointer self-contained for unrelated workspaces, with canonical source URL, main branch, remote adoption prompt, verification, and privacy preservation.
- Added optional team collaboration mode with shared vibe truth, persistent workstream lanes, owner-scoped journals/checkpoints, and a protected lane -> vibe -> dev/main automation path.
- Added one-shot per-prompt canonical SHA freshness checks and a change-only update workflow with project-owned-state preservation and rollback evidence.
- Added FAST_TRACK for deterministic low-risk slices, consolidated specification/hygiene and risk/reliability reviewers, pre-spawn lint/typecheck/unit checks, and Gatekeeper bypass for two clean passes.
- Added compact evidence-hash resume state, bounded review packages, incremental BLOCK rechecks, and mandatory fresh release/risk reviews.
- Corrected framework promotion so maintainer root guidance remains vibe-only and main publishes the exact bootstrap as root AGENTS.md.
- Added explicit lint/typecheck/unit manifest fields and a process-scoped Windows prefilter launcher so policy/configuration failures are repaired instead of silently terminating.
- Clarified in `prompts/gauntlet.prompt.md` that `STATE_BYPASS` from `review-state` `put`/`get` is expected for `FULL` and `PROMOTE` runs (reuse cache is `FAST_TRACK`-only).
- Added the recommended efficiency batch: `reasoning_tier:` frontmatter on agents, journal timestamps, manifest `## Gotchas`, `Accepted`-only ADRs, slice-size cap, 2-strike retry breaker, prompt-only infra-vs-code rule, `PARTIAL:` overflow note, fresh-context reset, `STATUS:` exit lines, and `scripts/verify-all.{sh,ps1}`.
- Finished remaining Change items: on-demand `RECONCILE:` in `recover.prompt.md`, 15-line verdict block (`RISK_SCOPE:`, `NEXT_ACTION:`) aligned across prompts/helpers/tests, `FAST_TRACK` `PLAN:` skip for `< 15`-line single-file edits, and lightweight secret checks before `push`/`promote`.
- Added explicit autonomous-execution rule for ordinary reversible task steps so autopilot stops over-triggering `PLAYBOOK BOUNDARY`; changed denied-push fallback to open a PR directly and pause only if the PR fails.
- Hardened gauntlet state for task/branch/cycle/HEAD/dependency/environment invalidation and added shell-free, allowlisted, path-contained POSIX/PowerShell prefilters.
