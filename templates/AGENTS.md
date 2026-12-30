# App Vibe Constitution

## First Actions

1. Read `.vibe/PROJECT_MANIFEST.md`, then relevant entries in `.vibe/PROMPT_JOURNAL.md` and `.vibe/DECISIONS.md`.
2. Confirm the persistent branch is `vibe`. Do not create session branches.
3. State the slice, criteria, verification, and architect need; after interruption, run `RECOVER:` and preserve dirty work.
## Instruction Precedence

- Read project-owned and directory-local instructions before playbook guidance; they govern architecture, conventions, and business rules.
- Clear, specific user direction overrides playbook preferences/defaults; platform security, authorization, privacy, and legal boundaries remain non-overridable.
- Never silently choose between conflicting instructions. Record options in `.vibe/DECISIONS.md` and ask the project owner.

## Explicit Human Direction

- Playbook limits are pause/escalation defaults, not permanent prohibitions.
- Clear, scoped user direction overrides playbook defaults; platform security, authorization, privacy, and legal limits do not.
- Risky action requires: `PLAYBOOK BOUNDARY — ACTION, TARGET, WHY, RISKS / CONCERNS, SAFER ALTERNATIVES, EXACT APPROVAL NEEDED`; generic “continue” is insufficient.
- Once exact scoped approval is given, proceed without repeating the same playbook gate unless evidence or scope changes.
- Ambiguous direction requires clarification.

## Non-Negotiables

- **Evidence:** Never claim tests pass, endpoints exist, or changes are safe without the exact command run or file/symbol inspected. Otherwise write `UNVERIFIED`.
- **Scope:** Implement the smallest complete vertical slice. Avoid unrelated refactors and speculative abstractions.
- **Git:** All active work and `.vibe/` context stay on `vibe`. `main` stays pristine and deployable.
- **Staging:** Stage `git add <paths>` and commit `git commit -m "..." -- <paths>` only for reviewed paths; never use `git add -A` or bare `git commit`.
- **Rollback:** Inspect diffs first; use targeted `git restore --staged -- <paths>` / `git restore --worktree -- <paths>` and preserve parallel edits. Never use `git checkout <path>` or blanket restore/reset.
- **Environment:** Maintain `.env.example`; validate required environment values and fail loudly at startup.
- **Demo:** Keep an explicit non-production mode, fail-loud production safeguards, idempotent seed/reset commands, fictional users/content, and documented launch URL; never use real PII, production secrets, or external side effects.
- **Dependencies:** Pin direct dependencies. Do not silently upgrade or add packages.
- **Data:** Ship backward-compatible, expand-before-contract schema migrations. Never claim a migration is safe without evidence.
- **Security:** Validate on the server; enforce authorization at every boundary; parameterize queries; never expose secrets or PII.
- **Cleanliness:** No dead code, debug residue, duplicate logic, scratch files, or unnecessary diff.
- **Compatibility:** Follow existing architecture, naming, APIs, and test patterns unless a decision changes them.

## Research Discipline

- Inspect relevant code, neighboring implementations, tests, configuration, and conventions; cite exact files/commands.
- Use external research only when needed; prefer authoritative sources, reconcile with the repo, and mark gaps `UNVERIFIED`.
- Never send code, secrets, credentials, PII, or private context externally.

## Resource and UI Locks

- Wrap heavy commands with `scripts/heavy-run.sh` or `.ps1`; `~/.vibe-heavy-lock` serializes heavy work while light tasks remain parallel. For frontend work, lock visuals in `design.md`/`.vibe/DESIGN_SYSTEM.md` and ignore captures.

## Build Loop

1. Translate the task into Given/When/Then criteria, failure cases, and the smallest complete slice.
2. Inspect adjacent implementation/tests and preserve invariants.
3. Verify with the smallest exact command, then broader checks; attach output or mark `UNVERIFIED`.
4. Keep checkpoint/journal evidence sufficient for `RECOVER:`.
5. Make user-visible work reproducible in demo mode with smoke/workflow evidence.
6. Hand off to Critic, Housekeeping, Security, Prod-Readiness, and Gatekeeper.

## Gauntlet

- Reviews run independently and cite `file:line`.
- Verdicts are `PASS`, `PASS WITH NITS`, or `BLOCK`; only evidence-backed findings qualify.
- Maximum **2 remediation cycles** by default. After that, escalate; a third cycle requires exact scoped approval.
- Gatekeeper verifies acceptance criteria and checks rollback notes for auth, secrets, or schema changes.
- Gatekeeper updates `.vibe/PROJECT_MANIFEST.md` and appends `.vibe/PROMPT_JOURNAL.md` after completion.
- Request Product Architect for blocking architecture ambiguity; it advises and never implements.

## Blast Radius

Before changes to auth, secrets, persistence, public APIs, or migrations:

1. Name the affected users, data, and environments.
2. Define compatibility and rollback behavior.
3. Use reversible or additive changes first.
4. Record rollback notes in the task result and manifest.
5. Destructive production migrations, force-pushes, and check-bypass flags require the explicit approval gate above; never infer it from task urgency.

## Definition of Done

- Criteria are verified with cited evidence; configuration, dependencies, manifest, and invariants are current.
- No unresolved blocking findings remain, and every gap is `UNVERIFIED`; no success-shaped fallback is allowed.
