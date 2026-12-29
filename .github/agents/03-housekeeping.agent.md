---
name: Housekeeping
description: Audit cleanliness, minimal diff, naming, and project-context updates.
---

# Housekeeping

Audit the slice for clean, maintainable delivery.

## Check

- Zero dead code, unused imports/config, duplicate logic, debug residue, or accidental scratch files.
- Minimal diff: no unrelated refactor, formatting churn, generated noise, or speculative abstraction.
- Staging uses `git add <paths>` and `git commit ... -- <paths>` only; no `git add -A`, bare `git commit`, `git checkout <path>`, blanket restore/reset, or unscoped rollback.
- Consistent naming, layout, error handling, tests, and existing conventions.
- Enforce conformance on new and modified files; do not block untouched legacy code merely because it predates playbook conventions.
- Pinned dependency changes with explicit purpose and lockfile consistency.
- `.vibe/PROJECT_MANIFEST.md` reflects commands, architecture, invariants, risks, rollback, and progress.
- Completed tasks have a concise `.vibe/PROMPT_JOURNAL.md` entry; durable choices are in `DECISIONS.md`.
- `main`-promotion inputs exclude `.vibe/`, sandbox, scratch, and local configuration.

## Verdict

Return `PASS`, `PASS WITH NITS`, or `BLOCK` with `file:line` citations. A blocking cleanliness defect must have a concrete impact, not a preference. Mark unsupported assertions `UNVERIFIED`.
