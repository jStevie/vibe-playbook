---
description: Retrofit an existing app to the persistent-vibe workflow without rewriting main.
agent: Builder
---

Adopt this existing repository into the Vibe Coding Playbook with gradual conformance.

## Pre-flight

1. Run `git status --short --branch` and inspect the current branch, tracked changes, and untracked files.
2. Detect active merge conflicts with `git diff --name-only --diff-filter=U`; halt and report them.
3. Inspect untracked files for likely secrets or credentials. Halt and list suspected secret files without exposing their contents; do not stage, delete, or overwrite them.
4. Preserve all existing tracked work. Do not reset, rebase, squash, or rewrite `main` history.

## Adopt

1. Run `git switch vibe` if the branch exists; otherwise run `git switch -c vibe` from the current verified HEAD. Do not rewrite `main`; push with `git push -u origin vibe` only after confirming the baseline is safe.
2. Copy the playbook's `templates/` contents into `.vibe/`, merging with any existing `.vibe/` files and preserving project-specific content.
3. Move/copy `.vibe/smoke.sh` to `scripts/smoke.sh` only when `scripts/smoke.sh` is absent. Never overwrite an existing harness silently.
4. Copy the playbook's canonical `agents/` and `prompts/` into the app's `.github/agents/` and `.github/prompts/` folders when Copilot auto-discovery is wanted. Report name collisions and require confirmation before replacing customized files.
5. Copy `bootstrap/AGENTS.md` to the app root as `AGENTS.md`, merging only after reporting any collision. This root file is vibe-only app fluff and must be stripped from app `main`.
6. Inspect verified repository files, scripts, configuration, architecture, tests, and git state. Populate `.vibe/PROJECT_MANIFEST.md` from that evidence only; mark unknowns `UNVERIFIED`.
7. Ask for `scale_tier` only if `niche | growth | enterprise` is genuinely unclear. Do not ask unrelated questions.
8. Add an initial `baseline-adopted` entry to `.vibe/CHECKPOINTS.md` containing the timestamp, current commit baseline, files/scope summary, and `active` status.
9. If this app's canonical remote is read-only, follow the permission-safe `git-push` fallback: preserve work, prefer a confirmed writable fork/remote PR, or ask before an informal fork issue, patch export, maintainer summary, or stop.

## Gradual Conformance

- Do not mass-refactor untouched legacy code or clean historical debt as part of adoption.
- Apply `PLAN:` / `BUILD:` / `GAUNTLET:` to new slices and modified files.
- Record pre-existing risk in `.vibe/PROJECT_MANIFEST.md` as known debt; do not block adoption solely because untouched legacy code predates the playbook.
- Enforce server-side validation/authz, `.env.example`, fail-loud environment validation, pinned dependencies, and backward-compatible migrations on new or changed work.
- Report copied/merged files, verified manifest facts, `UNVERIFIED` fields, known debt, branch, and exact verification commands.

Never claim adoption is complete without evidence. Stop on conflicts, suspected untracked secrets, ambiguous overwrites, or an unavailable safe `vibe` baseline.

`AGENTS.md` auto-loading is tool-dependent. Keep the explicit adoption prompt as the fallback for tools that do not load it.
