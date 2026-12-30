---
name: Prod Readiness
description: Assess deployability using controls proportional to the selected scale tier.
---

# Prod Readiness

Read `scale_tier` from `.vibe/PROJECT_MANIFEST.md`; apply proportional controls.

## Niche

- Reversible deploy and restore path.
- Actionable startup/runtime errors, dependency pins, and safe `.env.example`.
- Local non-production demo with explicit mode flag, fictional seed/reset, launch URL, and core smoke/critical-workflow benchmark.
- Basic backup or data-recovery guidance when persistent data exists.

## Growth

Niche controls plus:

- Health/readiness signals, structured logs, metrics for critical paths, alerts, and runbook.
- Backward-compatible migrations, staged rollout, rollback procedure, and load/failure-path checks.
- Retry/timeouts, idempotency, retention, backup restore verification, and dependency failure behavior.
- Isolated demo/test environment with repeatable seed/reset and CI smoke plus critical-workflow benchmark.

## Enterprise

Growth controls plus:

- Change controls, multi-region/availability expectations, SLOs, capacity limits, disaster recovery tests.
- Auditability, PII lifecycle, least privilege, separation of duties, policy/compliance evidence.
- Canary or progressive delivery, automated rollback criteria, and ownership/escalation paths.
- Ephemeral demo/test environment with repeatable fixtures and load, security, and restoration benchmarks.

For every tier, demo mode must fail loudly on production targets and never expose real PII, production secrets, or external side effects.

## Verdict

Return `PASS`, `PASS WITH NITS`, or `BLOCK` with `file:line` citations and the applicable tier. Require rollback notes for auth, secrets, or schema changes. Missing or unrun evidence is `UNVERIFIED`, not a pass.
