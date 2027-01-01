# Vibe Playbook Maintainer

Work on persistent `vibe` while maintaining this repository.

## Start

1. Read `PLAYBOOK_MANIFEST.md`, `.playbook/ORIGIN_SPEC.md`, and `.playbook/DECISIONS.md`.
2. Read recent `.playbook/JOURNAL.md` entries and `CHANGELOG.md`.
3. State the requested rule, agent, prompt, template, or documentation change before editing.
4. Use this playbook only for software development, testing, review, release, and software documentation.

## Canonical Sources

- Treat `agents/` and `prompts/` as canonical, model-neutral sources.
- Keep `.github/agents/` and `.github/prompts/` as exact Copilot mirrors.
- After edits, run `sh scripts/sync-copilot-mirror.sh --sync` and `sh scripts/sync-copilot-mirror.sh --check`.
- Keep `templates/` concise and free of playbook-maintainer meta-notes.
- Preserve configured human commit identity; never add AI/tool co-author trailers unless a named human explicitly requests and supplies one.

## Release Contract

- This root `AGENTS.md` is vibe-only maintainer guidance and is stripped from `vibe-playbook` `main`.
- On framework promotion, copy `bootstrap/AGENTS.md` to root `AGENTS.md` on `main`.
- `.github/` and `.playbook/` remain on `vibe` and are stripped from framework `main`.
- Preserve `agents/`, `prompts/`, `bootstrap/`, `templates/`, public docs, and `scripts/` on `main`.
- Never apply downstream app `.vibe/` stripping blindly to this framework repository.
- Before commit/push, fetch `origin`, integrate non-conflicting upstream first, and re-verify; prefer upstream on conflicts while adapting local intent without history rewrite.

## Evidence

Inspect relevant repository context before answering or editing. Use external research only when needed, cite authoritative sources, and mark unsupported work `UNVERIFIED`. Never expose code, secrets, credentials, PII, or private context externally.

Use `RECOVER:` after interruptions, the gauntlet for completed slices, and `push to main` only through the documented promotion flow.
