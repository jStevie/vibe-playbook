# Vibe Coding Playbook

Maintainers: read `.playbook/ORIGIN_SPEC.md` before evolving the framework.
Meta-memory rationale and decisions intentionally stay separate from app bootstrap templates.

## Purpose

Reusable controls for software implementation, architecture, testing, verification, demo/reference environments, Git/review/release, and software documentation without turning `main` into an AI-workspace dump. This is not a general-purpose legal, medical, financial, administrative, or unrelated operational workflow.

- **scale_tier:** `growth`

## Map

| Path | Use |
| --- | --- |
| `AGENTS.md` | Vibe-only maintainer guidance; replaced by `bootstrap/AGENTS.md` on framework `main`. |
| `bootstrap/AGENTS.md` | Intended drop-in app bootstrap; identifies canonical `jStevie/vibe-playbook` `main` and runs portable adoption. |
| `templates/` | Copy to an app's `.vibe/` directory on `vibe`. |
| `templates/ROOT_AGENTS.md` | Thin root pointer or delimited block installed on app `vibe`. |
| `agents/` | Canonical, model-neutral Builder and review agents. |
| `prompts/` | Canonical, model-neutral workflow prompts. |
| `.github/agents/` + `.github/prompts/` | Exact Copilot mirrors retained on `vibe` only. |
| `.playbook/` | Maintainer memory retained on `vibe` only. |
| `CHANGELOG.md` | Playbook version history. |

## Initialize an App

1. Use the persistent `vibe` branch; never create a per-session branch.
2. Copy `templates/` into the app's `.vibe/` and copy `agents/` plus `prompts/` into the app's `.github/` adapter folders when Copilot auto-discovery is wanted.
3. Replace template placeholders, choose `niche`, `growth`, or `enterprise`, and pin setup commands.
4. Drop `bootstrap/AGENTS.md` into the app root for self-contained adoption, then install `templates/ROOT_AGENTS.md` as the lean pointer. The bootstrap fetches/reads the canonical source and does not assume a local checkout; human instructions are preserved with the delimited block.
5. Add `.env.example`, fail-loud startup environment validation, and pinned dependencies before building.
6. Copy `scripts/heavy-run.sh`, `scripts/heavy-run.ps1`, and `scripts/heavy-run.cmd`; configure Lint/Typecheck/Unit and serialize heavy commands through the machine-wide lock.
7. Read `.vibe/AGENTS.md` and `.vibe/PROJECT_MANIFEST.md` at the start of every task.
8. Run `.vibe/playbook-update-check.sh` once per new human prompt when playbook mode is on. It performs only a SHA comparison; `prompts/update-playbook.prompt.md` runs only for `UPDATE_AVAILABLE`, preserves app-owned state, verifies, reloads, and re-evaluates the prompt. Freshness failure is `UNVERIFIED`, not an app-task blocker.

Apps expose an explicit non-production demo/test mode with idempotent fictional seed/reset, exact launch/benchmark commands and thresholds, and no real PII, production secrets, or external side effects. Niche requires local demo + smoke; growth adds isolated CI workflow verification; enterprise adds ephemeral load, security, and restoration benchmarks.

Users provide ordinary human intent; the agent inspects and converts it into clarification when necessary, plan, build, verification, and gauntlet work. A separate prompt-engineering/re-authoring step is not required; formal prompts remain optional for visibility or handoff.

Explicit demo/auth/reference tasks authorize only necessary local non-production credential/session operations; preserve values, avoid external transmission and unnecessary retention, and pause on ambiguous production provenance.

Project-owned root and directory-local instructions govern architecture and implementation conventions. Playbook evidence, security, Git-safety, and human-only boundaries remain mandatory; unresolved direct conflicts are recorded in `.vibe/DECISIONS.md` and escalated to the project owner.

## Branch Contract

- App repos default to solo `vibe`; team mode uses shared `vibe` for project truth and persistent `vibe-<workstream>` lanes for active work.
- App `main` is pristine and deployable; no root `AGENTS.md`, `.vibe/`, sandbox, scratch, or release-local clutter.
- `CHECKPOINT`: name an AI action and record its starting commit in `.vibe/CHECKPOINTS.md`.
- `RECOVER:`: after a crash or interrupted loop, investigate Git/checkpoint/journal state read-only, rerun safe recorded verification, and require confirmation before resuming or changing repository state.
- `DEBUG:`: reproduce on an approved target, rank hypotheses, confirm root cause, add regression evidence, apply the smallest fix, and run the gauntlet.
- `BUILD`/`GAUNTLET`: close a finished action at its ending commit, grouping all micro-commits into one revertable exclusive-baseline range.
- `UNDO`: show the last 3-5 named actions, confirm one, and `git revert` its full range into a single `revert: <action-name>` commit. Halt and list conflicts; never use `git reset --hard` without explicit approval.
- `PUSH`: commit ordinary work to `vibe`; app `PROMOTE` verifies and squashes into clean `dev` and/or `main`, then requires `git switch vibe` and a verified `vibe` branch. Dirty state halts and reports cleanup.
- `dev` is optional and created only by its explicit dev promotion routes. It is a clean integration branch with no `.vibe/` working memory or session fluff—not another vibe workspace.
- Shared `.vibe` truth is protected/curated: manifest, decisions, architecture, design, and integration status. Volatile journals/checkpoints belong to owner/workstream lanes.
- `vibe-playbook` keeps canonical `agents/`, `prompts/`, and `templates/` on `main`; `.github/` and `.playbook/` remain on `vibe` for Copilot discovery and maintainer memory.
- Playbook-repo promotion verifies the exact Copilot mirror, strips `.github/` and `.playbook/`, and replaces root `AGENTS.md` with `bootstrap/AGENTS.md`. The maintainer root file remains only on `vibe`. It preserves `agents/`, `prompts/`, `bootstrap/`, `templates/`, `scripts/`, public docs, and the changelog on `main`.

`AGENTS.md` auto-loading is tool-dependent. Keep explicit bootstrap prompts as the portable fallback.

Clear, specific user direction overrides playbook workflow defaults. Platform security, authorization, privacy, and legal boundaries are non-overridable. Risky playbook-gated actions require a structured `PLAYBOOK BOUNDARY` identifying action, target, reason, risks, alternatives, and exact scoped approval; exact approval satisfies the gate.

Stage/commit explicit paths only, never `git add -A` or bare `git commit`, and use targeted inspected restores for rollback. Destructive production migrations, force-pushes, and check bypass flags are human-only. For frontend projects, lock optional visual guidance in `design.md` or `.vibe/DESIGN_SYSTEM.md` and ignore `.vibe/captures/`.

Preserve configured human author identity; never add AI/tool co-author trailers or unrequested `Co-authored-by:`. Before commit/push, fetch and integrate non-conflicting `origin/<branch>` upstream, re-verify, and adapt local intent to upstream on conflict without shared-history rewrite.

`.vibe/CHECKPOINTS.md` is append-only and remains on `vibe`; `PROMOTE` strips it with the rest of `.vibe/`.

Claims without exact command/output or inspected `file:line` evidence are `UNVERIFIED`. Set `scale_tier` to `niche`, `growth`, or `enterprise`; use bounded `SPIKE:` work for uncertainty. The risk-tiered gauntlet has deterministic lint/typecheck/unit pre-filtering, two consolidated reviewers, a 2-remediation-cycle cap, and a documented sequential fallback.

Long-running gauntlets persist compact, ignored evidence-hash state through `.vibe/review-state.sh` so unchanged active work resumes without replay. Hash invalidation covers route, acceptance/check evidence, file contents, diff, playbook revision, scale, and environment; releases and risk-bearing scopes never reuse state. Reviewer inputs and outputs are bounded, and remediation rechecks only affected findings.

Product Architect is an on-demand planning/spike/review advisor for complex UX, frontend, backend, data, API, scale, cost, and competing-design choices. Consult it for major redesigns, backend/data/API/scale decisions, repeated architecture BLOCKs, and before irreversible architecture changes unless the reason is recorded. It does not implement or replace the consolidated reviewers or Gatekeeper.

Natural-language route order: `push to main`, `push vibe to main`, `push to dev`, and `push vibe to dev` are matched before `push` aliases. Team mode first integrates a lane into protected shared `vibe`; if `dev` exists, promotion verifies it and then targets `main`; if absent, it targets `main` directly without creating `dev`.

Never force-push `dev` or `main`. Report their SHAs, stripped files, verification, and final `vibe` branch. Defluff `dev` exactly like app `main`, preserving real workflows and configuration.

Direct push is on-demand, never completion-triggered. `VIBE OFF` suspends behavior without deletion; `VIBE STATUS` reports mode/revision/checkpoint; `UNADOPT` inventories and removes only confirmed playbook-owned files.

Installed playbook identity is recorded in `.vibe/PROJECT_MANIFEST.md` as source, branch, installed revision, and last verified check timestamp. Every active session checks canonical `main` cheaply once per human prompt; only a changed revision triggers a temporary fetch and reconciled update. `VIBE OFF` suppresses the check, while `VIBE ON` and `VIBE STATUS` check freshness. Canonical instructions, agents, prompts, and the helper are update-owned; project values, decisions, journals, checkpoints, lanes, and local configuration are not.

Team mode manifest fields are `collaboration mode`, `shared vibe branch`, `workstream branch`, and `context owner`. Persistent lane branches survive sessions; `TEAM INTEGRATE` preserves owner state, verifies the handoff, and uses a reviewed lane-to-shared `vibe` integration before dev/main promotion. The protected chain is `vibe-<workstream>` -> shared `vibe` -> optional `dev` -> `main`.

Automated defluff may be configured with `workflow_dispatch` or approved post-merge automation: require an approved SHA from `origin/vibe`, build a clean target snapshot, strip `.vibe/` and copied playbook content, run checks, and open/update a PR into `dev` or `main`. Record the source SHA and evidence; if `dev` exists, `dev` -> `main` remains a separate protected PR. Never modify `vibe`, bypass protection, or force-push.

For team PR-only governance, apply branch rulesets to `vibe`, governed `vibe-*` lanes, and `dev`/`main`. Require PRs, desired approvals/checks, up-to-date branches, and blocked force push/deletion. Solo mode may keep direct `vibe` pushes. To apply PR-only to owners/admins too, include them in the rules and avoid bypass exemptions.

If permissions or branch protection block a direct push, preserve local work and never force-push or bypass protection. Use a confirmed authorized fork/writable remote for a PR when possible; otherwise ask before fork + PR, fork + issue marked **informal contribution**, patch export, maintainer summary, or stop. Public fork/PR/issue and private attachment steps require explicit confirmation. No accepted route means `CONTRIBUTION UNAVAILABLE` plus exact error and manual next steps.

## Update and Prune

1. Record changed behavior in `CHANGELOG.md`.
2. Put app decisions in `.vibe/DECISIONS.md` and playbook-maintenance decisions in `.playbook/DECISIONS.md`.
3. Remove duplicate, unused, or environment-specific rules quarterly or when they obstruct work.
4. Re-audit after framework, stack, security, or scale changes.
5. Keep always-on guidance short; move optional procedures into prompts.

## Definition of Done

A task has exact verification evidence, clear Given/When/Then outcomes, current `.vibe/` context, and no blocking review finding. Unrun checks are `UNVERIFIED`.
