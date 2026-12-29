# Vibe Coding Playbook

## Purpose

Reusable controls for AI-assisted implementation without turning `main` into an AI-workspace dump.

## Map

| Path | Use |
| --- | --- |
| `templates/` | Copy to an app's `.vibe/` directory on `vibe`. |
| `.github/agents/` | Builder and ordered review gauntlet. |
| `.github/prompts/` | Plan, build, push, and promote workflows. |
| `CHANGELOG.md` | Playbook version history. |

## Initialize an App

1. Use the persistent `vibe` branch; never create a per-session branch.
2. Copy `templates/` into the app's `.vibe/`.
3. Replace template placeholders, choose `niche`, `growth`, or `enterprise`, and pin setup commands.
4. Keep `AGENTS.md` under 80 lines and `.vibe/` untracked or removed from `main`.
5. Add `.env.example`, fail-loud startup environment validation, and pinned dependencies before building.
6. Read `.vibe/AGENTS.md` and `.vibe/PROJECT_MANIFEST.md` at the start of every task.

## Branch Contract

- `vibe`: all active coding, prompts, journal entries, decisions, and scratch context.
- `main`: pristine and deployable; no `.vibe/`, sandbox, scratch, or release-local clutter.
- `CHECKPOINT`: name an AI action and record its starting commit in `.vibe/CHECKPOINTS.md`.
- `BUILD`/`GAUNTLET`: close a finished action at its ending commit, grouping all micro-commits into one revertable range.
- `UNDO`: show the last 3-5 named actions, confirm one, and `git revert` its full range into a single `revert: <action-name>` commit.
- `PUSH`: commit ordinary work to `vibe`; `PROMOTE`: verify and squash selected work into `main`.

`.vibe/CHECKPOINTS.md` is append-only and remains on `vibe`; `PROMOTE` strips it with the rest of `.vibe/`.

## Update and Prune

1. Record changed behavior in `CHANGELOG.md`.
2. Put durable, irreversible choices in `DECISIONS.md`, not prose agents.
3. Remove duplicate, unused, or environment-specific rules quarterly or when they obstruct work.
4. Re-audit after framework, stack, security, or scale changes.
5. Keep always-on guidance short; move optional procedures into prompts.

## Definition of Done

A task has exact verification evidence, clear Given/When/Then outcomes, current `.vibe/` context, and no blocking review finding. Unrun checks are `UNVERIFIED`.
