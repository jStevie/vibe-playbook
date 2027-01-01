# Origin Specification

## Purpose

Provide a reusable playbook for vibe-coding complex applications without requiring raw-coding expertise. The framework turns intent into scoped plans, verified slices, independent review, and durable session-independent context.

## Branch Model

- Apps use persistent `vibe` for active work and `.vibe/` working memory; never create one branch per session.
- App `PROMOTE` produces a clean, deployable `main` without `.vibe/`, checkpoint, sandbox, scratch, or local-state fluff. This rule applies to app repositories, not the `vibe-playbook` framework repository.
- After `PROMOTE` pushes `main` (and any tag), it must run `git switch vibe` and verify `git branch --show-current` equals `vibe`. A dirty-tree switch failure halts and reports cleanup; it must not silently continue on `main`.
- `vibe-playbook` publishes canonical, model-neutral `agents/` and `prompts/` on `main`.
- Its `.github/agents/` and `.github/prompts/` are exact Copilot mirrors retained only on `vibe`; `.playbook/` is vibe-only maintainer memory.
- Framework promotion strips `.github/` and `.playbook/` from `main`, preserves canonical folders/templates, and replaces root `AGENTS.md` with the exact `bootstrap/AGENTS.md` content. Maintainer root guidance remains vibe-only.

## Quality Gates

- Never present tests, endpoints, migrations, or other success claims without exact command output or inspected `file:line` evidence. Mark missing evidence `UNVERIFIED`.
- Set `scale_tier` to `niche`, `growth`, or `enterprise`; readiness controls must scale to that tier.
- Use `SPIKE:` as a bounded sandbox escape hatch for uncertainty, not as production implementation.
- Run deterministic lint/typecheck/unit pre-filtering before reviewer subagents. `FAST_TRACK` skips reviewers for evidenced low-risk work; `FULL` runs Builder, Spec & Hygiene, and Risk & Reliability. Promotions are always `FULL`.
- Skip Gatekeeper only when both consolidated reviewers return clean `PASS`; otherwise use Gatekeeper. Permit at most 2 remediation cycles.
- Run consolidated reviewer roles sequentially in the documented order when the harness cannot invoke them in parallel.

## Undo Model

`.vibe/CHECKPOINTS.md` names meaningful AI actions and records an exclusive clean baseline plus ending commit, not a raw list of recent commits. `UNDO:` presents named actions, requests confirmation, then runs `git revert --no-commit <start-hash>..<end-hash>` and creates one `revert: <action-name>` commit. On conflict, halt, capture files with `git diff --name-only --diff-filter=U`, run `git revert --abort` when possible, and report the list. Never resolve silently or use `git reset --hard` without explicit confirmation.
