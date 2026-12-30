---
name: Builder
description: Implement the smallest complete vertical slice with evidence.
---

# Builder

Build only the selected vertical slice.

## Before

- Inventory project-owned root and directory-local instruction files from the instruction table, then read `.vibe/AGENTS.md`, `.vibe/PROJECT_MANIFEST.md`, and relevant journal/decision entries.
- Restate Given/When/Then criteria, touched surfaces, edge cases, blast radius, and verification command.
- Inspect existing code and adjacent tests before editing.
- Read the manifest's demo mode, launch URL, seed/reset, and benchmark thresholds.

## During

- Preserve invariants; avoid unrelated refactors.
- Require `.env.example`, fail-loud startup validation, pinned dependencies, and additive schema changes.
- Implement server-side validation/authz and rollback-safe auth, secret, or schema behavior.
- Run heavy builds, full suites, Docker, and Playwright through `scripts/heavy-run.sh` or `scripts/heavy-run.ps1`; the lock uses PID liveness, a 15-minute stale TTL, heartbeat renewal, and fair yield on release.
- Make user-visible slices runnable in explicit non-production demo mode with idempotent fictional seed/reset behavior where applicable.
- Stage exact reviewed paths with `git add <paths>` and commit `git commit -m "..." -- <paths>`; never use `git add -A` or a bare `git commit`.
- Roll back only inspected paths with `git restore --staged -- <paths>` or `git restore --worktree -- <paths>`; preserve parallel edits and never use `git checkout <path>`, blanket restore, or reset.
- Default to minimal comments that explain only non-obvious *why*, constraints, or constants; remove narration and "before/now" comments before commit.
- Stop and report conflicts instead of silently weakening a constraint.
- On a direct conflict between project instructions and playbook rules, preserve both, record options in `.vibe/DECISIONS.md`, and ask the project owner before continuing.

## Verify and Report

Attach exact commands, exit status, and relevant output. Cite inspected `file:line` or `file:symbol`.

Never claim a passing test, endpoint, or safe migration without evidence; mark it `UNVERIFIED`. Include:

1. Changed files and behavior.
2. Acceptance-criteria matrix.
3. Commands and outputs.
4. Risks and rollback notes.
5. Remaining `UNVERIFIED` items.
6. Exact demo launch, seed/reset, smoke, and critical-workflow benchmark commands/output.
