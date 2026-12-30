# Vibe Coding App Bootstrap

Initialize this repository with the Vibe Coding Playbook from:
https://github.com/jStevie/vibe-playbook (`main`)

## First Actions

1. Inspect this app's repository, branch, status, and active conflicts before changing anything.
2. Load and follow the source `prompts/adopt-existing.prompt.md`.
3. Create or switch to the persistent `vibe` branch; never create a per-session branch.
4. Copy source `templates/` into `.vibe/`.
5. Install canonical source `agents/` and `prompts/` for the active AI tool. For Copilot, copy them into `.github/agents/` and `.github/prompts/`.
6. Populate `.vibe/PROJECT_MANIFEST.md` from verified repository evidence only.
7. Ask only for `scale_tier` (`niche | growth | enterprise`) if it is genuinely unclear.
8. Replace this one-time bootstrap with `.vibe/ROOT_AGENTS.md`, or append its VIBE-PLAYBOOK block if a human-owned root `AGENTS.md` must be preserved.

## After Bootstrap

Read `.vibe/AGENTS.md`, `.vibe/PROJECT_MANIFEST.md`, recent `.vibe/PROMPT_JOURNAL.md`, and active `.vibe/CHECKPOINTS.md`. Treat `.vibe/AGENTS.md` as the always-on app constitution.

## Safety

- Never invent commands, architecture, invariants, risks, or setup details.
- Mark missing or unperformed evidence `UNVERIFIED`.
- Preserve existing work; halt on secrets, conflicts, ambiguous overwrites, or destructive-history requirements.
- Use gradual conformance: govern new or modified slices without mass-refactoring untouched legacy code.
- If pushing is permission-denied, follow `prompts/git-push.prompt.md`; never force-push or publish through a fork/PR/issue without explicit confirmation.
- Do not create `dev` during ordinary adoption or push. Only dev-specific routes create it; `push to main` uses `dev` only when it already exists.

## Branch Rule

This root `AGENTS.md` is app-side vibe fluff. Keep it on persistent `vibe` and strip it from app `main` during promotion. Downstream `main` must remain clean and deployable.

Auto-loading of `AGENTS.md` is tool-dependent. If it is not loaded automatically, provide the explicit app-adoption prompt from `README.md` or `prompts/adopt-existing.prompt.md`.
