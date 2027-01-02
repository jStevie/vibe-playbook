# Vibe Coding App Bootstrap

This file is a self-contained drop-in bootstrap for ordinary software-development work.

Canonical source: https://github.com/jStevie/vibe-playbook
Canonical branch: `main`
Portable adoption prompt: `prompts/adopt-existing.prompt.md`

## First Actions

1. Inspect this app's repository, branch, status, and active conflicts.
2. Fetch/read the canonical source above. Do not assume it is checked out locally. Load `prompts/adopt-existing.prompt.md` from `main` and follow it.
3. Create or switch to persistent `vibe`; never create a per-session branch.
4. Install source `templates/` into `.vibe/`.
5. Install canonical `agents/` and `prompts/` for the active tool. For Copilot, use `.github/agents/` and `.github/prompts/`.
6. Populate `.vibe/PROJECT_MANIFEST.md` from verified evidence; ask only for unclear `scale_tier`.
7. Verify copied paths and report `UNVERIFIED` items.
8. Replace this bootstrap with `.vibe/ROOT_AGENTS.md`, or append its VIBE-PLAYBOOK block when preserving a human root `AGENTS.md`.
9. Record `Playbook mode: on`, canonical source/branch, and the installed source revision.

## After Bootstrap

Read `.vibe/AGENTS.md`, `.vibe/PROJECT_MANIFEST.md`, recent `.vibe/PROMPT_JOURNAL.md`, and active `.vibe/CHECKPOINTS.md`. Treat `.vibe/AGENTS.md` as the always-on app constitution.
At the start of every later human prompt, when playbook mode is on, run `.vibe/playbook-update-check.sh` once. On `UPDATE_AVAILABLE`, follow `prompts/update-playbook.prompt.md`, reload, and re-evaluate the prompt; on `UNVERIFIED`, continue using the installed revision.

Accept ordinary human intent without requiring a separate prompt-improver step. Inspect the project, ask only missing questions, and convert the request into plan, build, verification, and gauntlet work; formal prompts remain optional for visibility or handoff.

Use `VIBE OFF` to suspend playbook behavior/checks, `VIBE ON` to verify freshness and resume, `VIBE STATUS` to report freshness/state, and `UNADOPT` only for confirmed removal.

## Safety

- Never invent commands, architecture, invariants, risks, or setup details.
- Mark missing or unperformed evidence `UNVERIFIED`.
- Preserve existing work. Unexpected/production/unexplained credentials halt; documented local test credentials may be created/used/refreshed/deleted for the stated non-production task without exposing values.
- Use gradual conformance: govern new or modified slices without mass-refactoring untouched legacy code.
- If pushing is denied, follow `prompts/git-push.prompt.md`: fall back directly to opening a PR against the target branch; never force-push. Stop for instruction only if the PR fallback also fails.
- Do not create `dev` during ordinary adoption or push. Only dev-specific routes create it; `push to main` uses `dev` only when it already exists.
- Use this playbook for software-development, verification, release, and software-documentation workflows only.

## Branch Rule

This root `AGENTS.md` is app-side vibe fluff. Keep it on persistent `vibe` and strip it from app `main` during promotion. Downstream `main` must remain clean and deployable.

Auto-loading is tool-dependent. If unavailable, give these same instructions explicitly to the AI tool. Never send secrets, credentials, private code, or PII externally; preserve project-owned instructions and ask only for missing adoption details.
