# App Vibe Constitution

## First Actions

1. Read `.vibe/PROJECT_MANIFEST.md`, then relevant entries in `.vibe/PROMPT_JOURNAL.md` and `.vibe/DECISIONS.md`.
2. Confirm the persistent branch is `vibe`. Do not create session branches.
3. State the slice, acceptance criteria, verification command, and whether Product Architect consultation is required before editing.
4. After a crash or interrupted loop, run `RECOVER:` before editing; preserve dirty work and never infer completion from chat history.
## Instruction Precedence

- Read project-owned and directory-local instructions before playbook guidance; they govern architecture, conventions, and business rules.
- Playbook evidence, security, Git-safety, and human-only boundaries remain mandatory.
- Never silently choose between conflicting instructions. Record options in `.vibe/DECISIONS.md` and ask the project owner.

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

- Inspect relevant repository context, neighboring implementations, tests, configuration, and existing conventions before answering or changing behavior.
- Use external research only for current facts, unfamiliar APIs/dependencies, or an explicit user request; prefer authoritative sources.
- Reconcile external guidance with repository evidence and cite exact files, commands, or sources.
- Mark unsupported or unperformed work `UNVERIFIED`.
- Never send repository code, secrets, credentials, PII, or private context to external services.

## Resource and UI Locks

- Wrap heavy builds, full test suites, compilers, Docker, and Playwright commands with `scripts/heavy-run.sh` or `scripts/heavy-run.ps1`; the shared `~/.vibe-heavy-lock` uses PID liveness and a 15-minute TTL so light work stays parallel.
- For frontend work, use `design.md` or `.vibe/DESIGN_SYSTEM.md` as an optional locked visual reference and keep `.vibe/captures/` gitignored.

## Build Loop

1. Translate the task into Given/When/Then criteria and likely failure cases.
2. Inspect enough implementation and adjacent tests to preserve invariants.
3. Make one end-to-end slice: interface, logic, storage, and observable behavior as required.
4. Run the smallest command that proves the changed behavior, then broader checks when targeted checks pass.
5. Attach real output, exit status, and command. If not run, mark `UNVERIFIED` with the reason.
6. Hand off to Critic, Housekeeping, Security, Prod-Readiness, and Gatekeeper.
7. If work is interrupted, keep an active checkpoint and enough journal evidence for `RECOVER:` to identify the last verified state.
8. Make user-visible slices reproducible in the demo instance and record exact smoke/workflow benchmark evidence.

## Gauntlet

- Reviews run independently and cite `file:line`.
- Verdicts are `PASS`, `PASS WITH NITS`, or `BLOCK`; only evidence-backed findings qualify.
- Maximum **2 remediation cycles**. After that, stop and escalate with unresolved findings.
- Gatekeeper verifies acceptance criteria and checks rollback notes for auth, secrets, or schema changes.
- Gatekeeper updates `.vibe/PROJECT_MANIFEST.md` and appends `.vibe/PROMPT_JOURNAL.md` after completion.
- Request Product Architect for blocking architecture ambiguity; it advises and never implements.

## Blast Radius

Before changes to auth, secrets, persistence, public APIs, or migrations:

1. Name the affected users, data, and environments.
2. Define compatibility and rollback behavior.
3. Use reversible or additive changes first.
4. Record rollback notes in the task result and manifest.
5. Never run destructive production migrations, force-pushes, or check-bypass flags such as `--no-verify`; hand them to the human owner.

## Definition of Done

- Given/When/Then criteria are verified with cited evidence.
- Required configuration and dependency changes are explicit.
- No blocking gauntlet findings remain.
- Manifest progress and invariant changes are current.
- Unverified checks are clearly labeled; no success-shaped fallback is allowed.
