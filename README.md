# Vibe Coding Playbook

## What This Repo Is

A modular operating model for strict AI-assisted coding: active work and `.vibe/` memory live on the persistent `vibe` branch, while `PROMOTE` produces a clean, deployable `main`. Builder and reviewer agents form a capped gauntlet, with `.vibe/PROMPT_JOURNAL.md` and `.vibe/PROJECT_MANIFEST.md` preserving session-independent context.

This playbook is currently for software-development workflows only: implementation, architecture, testing, verification, demo/reference environments, Git/review/release, and software documentation. It is not a general-purpose workflow for legal, medical, financial, administrative, or unrelated operational work.

The branch and `.vibe/` stripping model is for apps using this playbook. This `vibe-playbook` framework publishes model-neutral `agents/` and `prompts/` on `main`; `.github/` and `.playbook/` stay vibe-only, and framework promotion replaces the maintainer root `AGENTS.md` with the exact content of `bootstrap/AGENTS.md`.

Auto-loading of `AGENTS.md` is tool-dependent. The intended drop-in file is [`bootstrap/AGENTS.md`](./bootstrap/AGENTS.md), which identifies the canonical source and runs adoption without assuming a local checkout. That bootstrap is also the root `AGENTS.md` published on framework `main`; the maintainer root guidance exists only on `vibe`. Explicit prompts remain the portable fallback.

Clear user direction overrides playbook defaults. For risky actions, the playbook pauses with a `PLAYBOOK BOUNDARY` explaining the exact action, target, rationale, risks, safer alternatives, and scoped approval required. After exact approval, it proceeds without repeating the same gate. Platform security, authorization, privacy, and legal limits remain non-overridable.

## You Do Not Need Prompt Engineering

Start with ordinary human language and rough intent. The playbook converts it into inspection, `PLAN:`, acceptance criteria, `BUILD:`, verification, and gauntlet review. It should ask only missing questions required to proceed; a separate prompt improver or re-authoring step is not required.

Example:

```text
Improve the onboarding flow so first-time users know what to do next.
```

Formal `PLAN:` prompts remain optional tools for visible planning or cross-session handoff. The automatic progression is inspect → clarify only if necessary → plan → build → verify → gauntlet.

## Session Starters

### App Development / Adoption Opener

```text
Work in this app repository. The canonical playbook source is https://github.com/jStevie/vibe-playbook, branch `main`; its portable assets are `templates/`, `agents/`, and `prompts/`. Do not expect `.github/` or `.playbook/` at that source because those are vibe-only framework folders.

If this app has no `.vibe/` yet, load `prompts/adopt-existing.prompt.md` from that source and follow it to inventory and preserve project-owned instruction files, install `.vibe/`, and create persistent `vibe`; for Copilot, copy canonical `agents/` and `prompts/` into this app's `.github/agents/` and `.github/prompts/`; for other tools, read/load the canonical Markdown directly. If `.vibe/` already exists, read project-owned and directory-local instructions first, then `.vibe/AGENTS.md`, `.vibe/PROJECT_MANIFEST.md`, and recent `.vibe/PROMPT_JOURNAL.md`. Use gradual conformance and escalate direct rule conflicts through `.vibe/DECISIONS.md` instead of silently choosing.

Route promotions before aliases: `push to main`, `push vibe to main`, `push to dev`, and `push vibe to dev`; only then use `push`, `push it up`, or `push up` for the configured persistent branch. `dev` is optional and created only by a dev route. If `dev` exists, `push to main` flows verified `vibe` -> clean `dev` -> `main` (using protected PRs where configured); otherwise it flows verified `vibe` -> `main`.

Solo mode is default. In team mode, use shared `vibe` for project truth and a persistent `vibe-<workstream>` or `vibe-<owner>` branch for active work. Integrate that lane into shared `vibe` through reviewed updates; do not use per-session branches.
```

### Playbook Development / Maintainer Opener

```text
Work in a clone of https://github.com/jStevie/vibe-playbook. Fetch `origin`, switch to `vibe`, and then read `.playbook/ORIGIN_SPEC.md`, `.playbook/DECISIONS.md`, the latest entries in `.playbook/JOURNAL.md`, `PLAYBOOK_MANIFEST.md`, and `CHANGELOG.md`.

On `vibe`, summarize the current constraints and conventions. Keep `templates/` free of playbook-only meta-notes. Edit canonical `agents/` and `prompts/`, then run `sh scripts/sync-copilot-mirror.sh --sync` and `--check`. Promotion to `main` strips `.github/` and `.playbook/`; confirm which rule, agent, or prompt is in scope before editing.
```

## Repository Layout

```text
.
|-- AGENTS.md                     # framework maintainer bootstrap; main + vibe
|-- agents/                       # canonical; published
|   |-- 01-builder.agent.md
|   |-- 02-spec-hygiene.agent.md
|   |-- 03-risk-reliability.agent.md
|   |-- 06-gatekeeper.agent.md
|   `-- product-architect.agent.md
|-- prompts/                      # canonical; published
|   |-- adopt-existing.prompt.md
|   |-- gauntlet.prompt.md
|   |-- git-checkpoint-undo.prompt.md
|   |-- git-promote.prompt.md
|   |-- git-push.prompt.md
|   |-- plan-and-build.prompt.md
|   |-- update-playbook.prompt.md
|   `-- recover.prompt.md
|-- .github/                      # exact Copilot mirror; vibe only
|   |-- agents/
|   |   |-- 01-builder.agent.md
|   |   |-- 02-spec-hygiene.agent.md
|   |   |-- 03-risk-reliability.agent.md
|   |   |-- 06-gatekeeper.agent.md
|   |   `-- product-architect.agent.md
|   `-- prompts/
|       |-- adopt-existing.prompt.md
|       |-- gauntlet.prompt.md
|       |-- git-checkpoint-undo.prompt.md
|       |-- git-promote.prompt.md
|       |-- git-push.prompt.md
|       |-- plan-and-build.prompt.md
|       |-- update-playbook.prompt.md
|       `-- recover.prompt.md
|-- .playbook/                     # maintainer memory; vibe only
|   |-- DECISIONS.md
|   |-- JOURNAL.md
|   `-- ORIGIN_SPEC.md
|-- bootstrap/
|   `-- AGENTS.md                 # copy to downstream app root; app vibe only
|-- templates/
|   |-- AGENTS.md
|   |-- CHECKPOINTS.md
|   |-- DECISIONS.md
|   |-- demo-benchmark.sh
|   |-- ROOT_AGENTS.md
|   |-- .gitignore
|   |-- PROJECT_MANIFEST.md
|   |-- PROMPT_JOURNAL.md
|   |-- playbook-update-check.sh
|   |-- review-state.ps1
|   |-- review-state.sh
|   `-- smoke.sh
|-- scripts/
|   |-- heavy-run.ps1
|   |-- heavy-run.sh
|   |-- sync-copilot-mirror.sh
|   |-- verify-heavy-prefilter.ps1
|   |-- verify-heavy-prefilter.sh
|   |-- verify-playbook-update.sh
|   |-- verify-review-state.ps1
|   |-- verify-review-state.sh
|   `-- verify-recovery.sh
|-- CHANGELOG.md
|-- PLAYBOOK_MANIFEST.md
`-- README.md
```

## Bootstrap Prompt (Copy-Paste Into Any App)

```text
Bootstrap this repository with the Vibe Coding Playbook from:
https://github.com/jStevie/vibe-playbook

1. Use `bootstrap/AGENTS.md` only to auto-start adoption. The workflow copies `templates/ROOT_AGENTS.md` into `.vibe/` and installs it as the lean root pointer; if a human `AGENTS.md` exists, append only the `VIBE-PLAYBOOK` block.
2. Copy the source repo's `templates/` contents into this app's `.vibe/`.
   Move/copy `.vibe/smoke.sh` and `.vibe/demo-benchmark.sh` to `scripts/`.
3. Copy the source repo's canonical `agents/` and `prompts/` into the app's `.github/agents/` and `.github/prompts/` folders for Copilot. Other models can read the same Markdown directly from the canonical folders.
   Copy `scripts/heavy-run.sh` and `scripts/heavy-run.ps1` into the app's `scripts/` unless already present.
4. Inventory project instruction files and inspect this app's real files, configuration, scripts, and git state. Preserve project-owned guidance and record source paths/scopes in `.vibe/PROJECT_MANIFEST.md`; never invent facts, and mark anything unavailable `UNVERIFIED`.
5. Ask me for `scale_tier` only if `niche | growth | enterprise` is genuinely unclear. Do not ask unrelated setup questions.
6. Run `git switch vibe` or create/push it from the verified baseline. Do not create per-session branches.
7. Read `.vibe/AGENTS.md` after bootstrap, then report created files, unverified fields, current branch, and exact verification performed.
```

## Automatic Playbook Updates

An adopted app checks the canonical repository once at the start of every new human prompt when `Playbook mode: on`. The hot path is `.vibe/playbook-update-check.sh`: it reads four manifest fields and runs only `git ls-remote` against `https://github.com/jStevie/vibe-playbook`, branch `main`. It does not clone, fetch, checkout, or inspect framework content when the SHA is current.

- `CURRENT`: continue immediately.
- `UPDATE_AVAILABLE old=<sha> new=<sha>`: run `prompts/update-playbook.prompt.md`, fetch canonical `main`, preserve project-owned state, verify, record the new revision, reload instructions, and re-evaluate the original prompt.
- `UNVERIFIED reason=<short reason>`: continue on the installed revision and report only playbook freshness as unverified.
- `VIBE OFF`: skip the network check; `VIBE ON` and `VIBE STATUS` perform it.

The update path owns only canonical templates, agents, prompts, and the update-check helper. Manifest values, decisions, journals, checkpoints, owner lanes, local commands, architecture, and app-specific additions are preserved. Direct or uncertain conflicts are recorded rather than overwritten.

## Long-Running Gauntlet State

The gauntlet stores compact local state under `.vibe/local/review-state/` using an evidence hash over route, acceptance/check evidence, explicit file blobs, and current diff. Unchanged active tasks resume without respawning reviewers. Any source, criteria, dependency, check-output, scale/environment, or playbook change invalidates the hash.

Risk-bearing and promotion scopes are always reviewed fresh. State reuse is blocked for releases, auth/security/privacy, schema/data, public APIs/contracts, infrastructure, dependency/lockfile changes, `PASS WITH NITS`, `BLOCK`, ambiguity, and `UNVERIFIED` success. Reviewers receive bounded diff/evidence packages, return at most three compact findings, and remediation reviews receive only the unresolved finding, fix diff, and affected verification. Prefilter commands are explicit simple argv: shell operators/evaluation are blocked, executables are allowlisted, and manifest commands remain project-approved configuration. `.vibe/local/` remains untracked and contains no credentials or full private repository snapshots.

## Demo and Benchmark Contract

Apps should expose a repeatable, explicitly non-production experience:

- Demo/test mode flag and launch URL
- Idempotent fictional seed and reset commands
- Optional demo users and representative content
- Fast smoke benchmark plus a critical-workflow benchmark with explicit thresholds
- Production safeguards: fail loud, no real PII, no production secrets, and no external side effects

Scale it proportionally: `niche` uses local demo + seed/reset + smoke; `growth` adds an isolated environment and CI critical-workflow benchmark; `enterprise` adds ephemeral environments plus load, security, and restoration benchmarks. Record every exact command, URL, user, threshold, and limitation in `.vibe/PROJECT_MANIFEST.md`.

## Everyday Prompting Cheat Sheet

| Trigger | When to use | What it does |
| --- | --- | --- |
| `SPIKE:` | Technical uncertainty needs a bounded experiment | Creates throwaway evidence without entering production or `main`. |
| `PLAN:` | A slice needs scope and proof criteria before code | Outputs files, schema, edge cases, Given/When/Then, verification, and rollback scope. |
| `BUILD:` | Plan and acceptance criteria are clear | Builder implements one vertical slice and attaches real output or `UNVERIFIED`. |
| `GAUNTLET:` | A slice is ready for review | Pre-filters checks, routes FAST_TRACK or two consolidated reviewers, and runs Gatekeeper only when required; cap is 2 remediation cycles. |
| `DEBUG:` | A bug or unexpected behavior needs diagnosis | Reproduces, ranks hypotheses, confirms root cause, adds regression evidence, applies the smallest fix, then runs the gauntlet. |
| Product Architect | Planning, spike, or review has a complex product/architecture decision | Advises frontend visual/interaction quality plus backend, data, API, operations, cost, and scale without changing the default gauntlet. |
| `RECOVER:` | A crash, loop failure, or interrupted action occurs | Inspects Git/worktree/checkpoint state, reruns safe recorded verification, and recommends a non-destructive resume path. |
| `VIBE OFF` / `VIBE ON` / `VIBE STATUS` | Control playbook enforcement | Suspend without deletion, resume after verification, or report mode/revision/checkpoint. |
| `UNADOPT` | Leave the playbook | Inventories and confirms removal/archive of playbook-owned files only. |
| `CHECKPOINT:` | Starting a meaningful AI action | Records a human-readable action label and starting hash for all action micro-commits. |
| `UNDO:` | Reverting one completed named action | Shows recent actions, asks for confirmation, and reverts the full range in one commit; conflicts halt and are listed. |
| `push vibe to main` | Release the current verified shared/saved `vibe` state | Defluffs and publishes clean `main`, directly or through a protected PR, then switches back to `vibe`. |
| `push to main` | Save and then release | Solo pushes `vibe`; team mode integrates the lane into shared `vibe` first. Then publishes clean `main` directly or through configured protected PRs. |
| `push vibe to dev` | Release verified `vibe` state to optional integration | Creates `dev` only when invoked, then defluffs, verifies, and publishes directly or through a protected PR. |
| `push to dev` | Save and integrate | Solo saves `vibe`; team mode first integrates the lane into shared `vibe`. Then updates optional `dev` through its configured direct/PR path. |
| `push` / `push it up` / `push up` | Save completed work on the persistent branch | Pushes `origin/vibe` in solo mode or `origin/vibe-<workstream>` in team mode; protection denial uses the confirmed PR fallback. |
| `promote` | Release verified work | Runs pre-flight checks, squashes to clean `main`, strips `.vibe/` and scratch files, tags, then returns to `vibe`. |

Wrap heavy builds, full suites, compilers, Docker, and Playwright commands with `scripts/heavy-run.sh` or `scripts/heavy-run.ps1`. Light planning, edits, and reviews remain parallel. For frontend work, lock visuals with optional `design.md` or `.vibe/DESIGN_SYSTEM.md`; `.vibe/captures/` is gitignored.

## Permission-Safe Contribution Fallback

Direct push remains the first attempt. On permission or branch-protection failure, never force-push or bypass controls. Prefer a confirmed writable fork/remote PR and report its URL, base, head, commit SHA, and verification status. If no PR path exists, ask before choosing fork + PR, fork + issue marked **informal contribution**, `git format-patch`/patch export, maintainer-ready summary, or stop. Creating a fork, publishing publicly, opening an issue/PR, or attaching private files always requires confirmation. If no route is accepted, report `CONTRIBUTION UNAVAILABLE` with the exact error and preserve all local work.

Before commit/push, fetch `origin`, compare with the tracked branch, integrate non-conflicting upstream, and re-verify. On conflicts, use published upstream behavior as the baseline and adapt local intent without silently discarding either side or rewriting shared history. Preserve configured human commit identity and add no AI/tool co-author trailer.

## Team Mode

Solo mode keeps the current `vibe` model. Team mode separates shared truth from volatile work:

```text
vibe                    shared project truth
vibe-<workstream>       durable person/team work lane
dev                     clean integration target
main                    clean release target
```

Shared `.vibe/` content includes manifest, decisions, architecture/design references, command contracts, and integration status. Volatile handoffs live in owner/workstream lanes:

```text
.vibe/
├── shared/
├── people/<owner>/
│   ├── CHECKPOINTS.md
│   └── JOURNAL.md
└── workstreams/<name>/
    ├── CHECKPOINTS.md
    └── JOURNAL.md
```

Rules:

- Each owner writes only their own volatile files.
- Shared manifest/decisions changes are reviewed before merging into shared `vibe`.
- Workstream branches are durable, not per-session.
- Fetch shared `vibe` before pushing/integrating.
- Promote an approved workstream into shared `vibe`, then into clean `dev` and/or `main`.
- Use `TEAM INTEGRATE` to save the persistent lane, preserve owner/workstream state, run verification and the gauntlet, and update shared `vibe`.
- Protect shared `vibe` when multiple contributors are active; require PR review/status checks where appropriate.
- Archive or delete a workstream only after its code and shared context are integrated.

## On-Demand Controls

- `VIBE OFF` suspends playbook enforcement for later work without deleting installation files.
- `VIBE ON` verifies the installation, checks canonical freshness, and resumes.
- `VIBE STATUS` reports mode, `CURRENT`/`UPDATE_AVAILABLE`/`UNVERIFIED`, installed revision, checkpoint, branch, and missing files.
- `UNADOPT` inventories playbook-owned files, asks which archive/removal option to use, and preserves project-owned content.

Direct push is the default only when explicitly invoked by the user. Finishing a task never auto-pushes; PR flow starts when permission/protection rejects push or the user selects PR-only operation.

## Automated Defluff Promotion

An optional GitHub Action may publish a clean `dev` or `main` snapshot from an approved `vibe` SHA. Prefer `workflow_dispatch`; post-merge automation is opt-in and never modifies `vibe`.

Team path: `vibe-<workstream>` -> reviewed `vibe` -> automated clean snapshot -> PR to `dev` -> PR to `main`. If `dev` is absent, the path is reviewed `vibe` -> PR to `main`. Solo mode may push `vibe` directly when its rules permit, but automation still requires a verified `origin/vibe` SHA.

Required workflow behavior:

1. Require an approved `source_sha` that matches `origin/vibe`; reject arbitrary SHAs and workstream branches as release sources.
2. Run configured smoke, test, and benchmark checks.
3. Build a temporary clean snapshot.
4. Remove `.vibe/`, the VIBE-PLAYBOOK root block, copied `.github/agents/`/`.github/prompts/`, and scratch/log/local-state artifacts.
5. Preserve real `.github/workflows/` and app-owned configuration.
6. Commit the clean snapshot to an automation-owned promotion branch and open/update a PR into `dev` or `main`; include the source `vibe` SHA and verification evidence.
7. If `dev` exists, promote the verified `dev` result to `main` through a separate protected PR. Never silently create `dev`.
8. Publish only after checks pass and never force-push or bypass protection.

Minimal trigger:

```yaml
on:
  workflow_dispatch:
    inputs:
      target:
        required: true
        type: choice
        options: [dev, main]
      source_sha:
        required: true
        type: string
```

Repository-specific commands remain placeholders until verified in `.vibe/PROJECT_MANIFEST.md`.

## PR-Only Branch Protection

For team mode, protect the full promotion chain. Require PRs into shared `vibe` and protect durable `vibe-*` lanes where contributors must collaborate; then protect `dev` and/or `main`. Solo mode may leave direct `vibe` pushes enabled if explicit invocation is allowed.

Configure GitHub Branch Rulesets for each governed pattern (`vibe`, `vibe-*`, `dev`, `main`) as appropriate:

- Require a pull request before merging.
- Require desired approvals and required status checks.
- Require branches to be up to date.
- Block force pushes and restrict deletion.
- Apply rules to administrators/owners too when PR-only must be absolute.
- Avoid owner/admin bypass exemptions unless deliberately intended.
- Use CODEOWNERS only when ownership-based review is wanted.

UI path: repository **Settings -> Rules -> Rulesets -> New branch ruleset**. Target exact branches such as `vibe`, `dev`, or `main`, or a deliberate `vibe-*` pattern for workstream lanes; enable the options above, then save.

In team mode, `TEAM INTEGRATE` opens/reviews the lane-to-shared `vibe` PR. Automated promotion starts only after that PR is merged and the approved `vibe` SHA is available. When protection rejects a direct push, the playbook uses its PR fallback; it never bypasses the rule.

## Leaving the Playbook

Use `UNADOPT` to inspect and remove only playbook-owned files. Choose an archive option first, preserve human root AGENTS content and project customizations, and commit only with explicit approval. This is distinct from `VIBE OFF`, which suspends behavior without deleting anything.

## Copy-Paste Prompts for Using `.vibe/` During a Session

### Start a task

```text
PLAN: Read `.vibe/AGENTS.md`, `.vibe/PROJECT_MANIFEST.md`, and recent `.vibe/PROMPT_JOURNAL.md` entries. Inspect the app, then plan the smallest vertical slice for: <TASK>. Return files/schema, edge cases, Given/When/Then, blast radius, rollback notes, and exact verification commands. Do not write production code or invent unverified facts.

Consult Product Architect for new subsystems, design systems, API/schema/auth/data boundaries, cross-cutting dependencies, enterprise scale, performance/cost tradeoffs, multiple viable approaches, or unresolved architectural conflicts.
```

### Execute a slice

```text
BUILD: Use the Builder agent and the approved plan to implement one complete slice. Follow existing patterns, preserve documented invariants, and run the smallest exact verification command that proves it. Attach command output; otherwise mark the claim `UNVERIFIED`.
```

### Diagnose a bug

```text
DEBUG: Reproduce the issue on an approved test/demo target. Capture expected/actual behavior, evidence, ranked hypotheses, and the smallest controlled diagnostic. Confirm root cause before fixing; add a regression test, verify the fix and rollback risk, then run the gauntlet. Mark unsupported conclusions UNVERIFIED.
```

### Run the gauntlet

```text
GAUNTLET: Run configured lint, typecheck, and unit tests through `scripts/heavy-run.sh --prefilter` on POSIX or `scripts/heavy-run.ps1 --prefilter` on Windows. Use `FAST_TRACK` for deterministic low-risk slices; otherwise run Spec & Hygiene and Risk & Reliability in parallel (sequential fallback if needed). Require `PASS | PASS WITH NITS | BLOCK` with `file:line` evidence. Skip Gatekeeper only when both final verdicts are clean `PASS`; permit at most 2 remediation cycles and update `.vibe/PROJECT_MANIFEST.md` plus `.vibe/PROMPT_JOURNAL.md`.
```

### Recover interrupted work

```text
RECOVER: Investigate read-only after the interruption. Inspect branch/status, staged and unstaged diffs, unmerged/rebase state, the active `.vibe/CHECKPOINTS.md` action, and the latest manifest/journal context. Re-run safe recorded verification, separate completed/interrupted/dirty/conflicting/UNVERIFIED work, and propose the last-verified resume point without resetting, discarding, or resolving anything silently.
```

### Save work

```text
push: Verify the slice, commit code and `.vibe/` context to persistent `vibe`, and push `origin/vibe`. Never switch to or create a per-session branch; report exact verification output and any `UNVERIFIED` items.
```

### Release

```text
promote: Run verification and the gauntlet, then squash the approved work into clean `main`. Strip `.vibe/`, sandbox, and scratch files from `main` only; tag and push the verified release, then run `git switch vibe` and verify that `git branch --show-current` equals `vibe`. If dirty state blocks the switch, halt, list cleanup, and report that the final branch remains `main`.
```

`dev`, when present, is a clean integration branch—not another vibe workspace. `push to main` must update and verify it before promoting its approved snapshot to `main`; direct `push to main` is used only when `dev` does not exist.

## Keeping the Playbook Lean

- Remove stale, duplicate, stack-specific, or unused rules; put optional procedures in prompts instead of always-on instructions.
- Re-audit after stack, scale, security, or branch-workflow changes and preserve only evidence-backed invariants.
- Update `CHANGELOG.md` whenever a rule, agent, prompt, or branch contract changes.
