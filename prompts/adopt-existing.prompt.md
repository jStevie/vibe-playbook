---
description: Retrofit an existing app to the persistent-vibe workflow without rewriting main.
agent: Builder
---

Adopt this existing repository into the Vibe Coding Playbook with gradual conformance.

## Pre-flight

1. Run `git status --short --branch` and inspect the current branch, tracked changes, and untracked files.
2. Detect active merge conflicts with `git diff --name-only --diff-filter=U`; halt and report them.
3. Inspect untracked files for likely secrets or credentials. Preserve suspected files and report them without values; halt for unexpected, production, unexplained, or publishable credentials. Documented non-production test credentials may be created/used/refreshed/deleted only for the stated task.
4. Preserve all existing tracked work. Do not reset, rebase, squash, or rewrite `main` history.
5. Inventory project instruction sources, including root/directory-local `AGENTS.md`, `CLAUDE.md`, `.cursorrules`, `CONTRIBUTING.md`, AI tool configs, and documented invariants. Preserve them and do not overwrite project-owned instructions.

## Adopt

1. Run `git switch vibe` if the branch exists; otherwise run `git switch -c vibe` from the current verified HEAD. Do not rewrite `main`; push with `git push -u origin vibe` only after confirming the baseline is safe.
2. Copy the playbook's `templates/` contents into `.vibe/`, merging with any existing `.vibe/` files and preserving project-specific content.
3. Move/copy `.vibe/smoke.sh` to `scripts/smoke.sh` only when absent. Copy `scripts/heavy-run.sh`, `scripts/heavy-run.ps1`, and `scripts/heavy-run.cmd` into the app's `scripts/` only when absent; never overwrite existing helpers silently.
   Copy `.vibe/demo-benchmark.sh` to `scripts/demo-benchmark.sh` only when absent.
   Keep `.vibe/playbook-update-check.sh`; verify it is executable in POSIX environments.
   Keep `.vibe/review-state.sh`; verify it is executable and `.vibe/local/` is ignored for compact gauntlet resume state.
4. Copy the playbook's canonical `agents/` and `prompts/` into the app's `.github/agents/` and `.github/prompts/` folders when Copilot auto-discovery is wanted. Copilot agent files must use `.agent.md`.
5. Install `.vibe/ROOT_AGENTS.md` at the app root: copy it if no root `AGENTS.md` exists; replace a root file that is only the `# Vibe Coding App Bootstrap`; otherwise append the exact `<!-- VIBE-PLAYBOOK:START/END -->` block. Never overwrite unrelated human instructions. This root pointer is vibe-only and must be stripped from app `main`.
6. Inspect verified repository files, package/task manifests, scripts, configuration, architecture, tests, and git state. Populate `.vibe/PROJECT_MANIFEST.md` from that evidence only, including discovered instruction paths/scopes/owners. Populate the required `Lint`, `Typecheck`, and `Unit` commands from verified scripts/tasks; if no command exists or inference is ambiguous, mark each field `UNVERIFIED` and repair/configure it before GAUNTLET rather than spawning reviewers.
7. Ask for `scale_tier` only if `niche | growth | enterprise` is genuinely unclear. Do not ask unrelated questions.
   Ask for `collaboration mode: solo | team`. Solo is default; in team mode, ask for the shared branch (`vibe` default), workstream branch, and context owner.
8. Add an initial `baseline-adopted` entry to `.vibe/CHECKPOINTS.md` containing the timestamp, current commit baseline, files/scope summary, and `active` status.
   In team mode, create `.vibe/people/<owner>/` or `.vibe/workstreams/<name>/` and write that lane's journal/checkpoint instead of another member's files.
9. If this app's canonical remote is read-only, follow the permission-safe `git-push` fallback: preserve work, prefer a confirmed writable fork/remote PR, or ask before an informal fork issue, patch export, maintainer summary, or stop.
10. For direct instruction conflicts, record both interpretations and options in `.vibe/DECISIONS.md`, then ask the project owner. Never silently select one.
11. Inspect existing test/demo infrastructure. Define a non-production mode flag, launch URL, fictional seed/reset behavior, and smoke/critical-workflow thresholds by `scale_tier`; mark unavailable details `UNVERIFIED`.
12. Do not create `dev` during adoption; it is created only by an explicit `push to dev` or `push vibe to dev` request.
13. Record test credential/session source, environment, scope, expiry, and reset/cleanup in `.vibe/PROJECT_MANIFEST.md`.
14. Record `Playbook mode: on`, canonical source/branch, the exact installed canonical `main` revision, and UTC check timestamp. Explain that each new prompt runs the lightweight freshness check, `VIBE OFF` suspends behavior/checks without deleting files, and `UNADOPT` is the confirmed removal workflow.

Verify `scripts/heavy-run.cmd` is present for Windows. It is the approved launcher: it starts PowerShell with process-scoped execution policy bypass and does not change machine/user policy.

When playbook mode is `off`, do not run mandatory playbook workflows unless the user invokes them; continue to honor platform safety, authorization, privacy, and legal boundaries.

## Gradual Conformance

- Do not mass-refactor untouched legacy code or clean historical debt as part of adoption.
- Apply `PLAN:` / `BUILD:` / `GAUNTLET:` to new slices and modified files.
- Record pre-existing risk in `.vibe/PROJECT_MANIFEST.md` as known debt; do not block adoption solely because untouched legacy code predates the playbook.
- Enforce server-side validation/authz, `.env.example`, fail-loud environment validation, pinned dependencies, and backward-compatible migrations on new or changed work.
- Report copied/merged files, verified manifest facts, `UNVERIFIED` fields, known debt, branch, and exact verification commands.
- For frontend apps, optionally lock `design.md` or `.vibe/DESIGN_SYSTEM.md`; keep `.vibe/captures/` gitignored.
- Demo fixtures must be idempotent, contain no real PII, and cause no external side effects.
- Use the playbook for software implementation, testing, review, release, and software documentation—not unrelated legal, medical, financial, or administrative work.

Never claim adoption is complete without evidence. Stop on conflicts, suspected untracked secrets, ambiguous overwrites, or an unavailable safe `vibe` baseline.

`AGENTS.md` auto-loading is tool-dependent. Keep the explicit adoption prompt as the fallback for tools that do not load it.
