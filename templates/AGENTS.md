# App Vibe Constitution
## First Actions

1. Read `.vibe/PROJECT_MANIFEST.md`, run `.vibe/playbook-update-check.sh` when mode is on, then read only the latest 3-5 relevant journal entries and applicable decisions. Apply `prompts/update-playbook.prompt.md` only on `UPDATE_AVAILABLE`; continue on `UNVERIFIED`.
2. Confirm the persistent branch is `vibe`. Do not create session branches.
3. State the slice, criteria, verification, and architect need; use `DEBUG:` for bugs and `RECOVER:` after interruptions.
4. Read `Playbook mode`; `VIBE OFF` suspends enforcement/update checks, `VIBE ON` resumes and checks, and `VIBE STATUS` reports freshness. `UNADOPT` requires confirmation.
In team mode, use persistent `vibe-<workstream>` and write only your owned lane; shared `.vibe` truth is updated through review.
## Instruction Precedence

- Read project-owned and directory-local instructions before playbook guidance; they govern architecture, conventions, and business rules.
- Clear, specific user direction overrides playbook preferences/defaults; platform security, authorization, privacy, and legal boundaries remain non-overridable.
- Never silently choose between conflicting instructions. Record options in `.vibe/DECISIONS.md` and ask the project owner.

## Explicit Human Direction

- Playbook limits are pause/escalation defaults, not permanent prohibitions.
- Clear, scoped user direction overrides playbook defaults; platform security, authorization, privacy, and legal limits do not. Ambiguous direction requires clarification.
- Risky action requires: `PLAYBOOK BOUNDARY — ACTION, TARGET, WHY, RISKS / CONCERNS, SAFER ALTERNATIVES, EXACT APPROVAL NEEDED`; generic “continue” is insufficient.
- Once exact scoped approval is given, proceed without repeating the same playbook gate unless evidence or scope changes.

- Proceed without asking for ordinary, reversible steps needed to finish the task (reading, scoped edits, local tests/builds/prefilters, `.vibe/` updates, and remediation within the 2-cycle cap). Reserve `PLAYBOOK BOUNDARY` for destructive, irreversible, credential, direct-conflict, or post-cap actions.
## Non-Negotiables

- **Evidence:** Never claim tests pass, endpoints exist, or changes are safe without the exact command run or file/symbol inspected. Otherwise write `UNVERIFIED`.
- **Scope:** Implement the smallest complete vertical slice. Avoid unrelated refactors and speculative abstractions.
- **Git:** Keep active work on `vibe`; fetch upstream before commit/push, integrate clean changes, re-verify, and stage/commit explicit paths only.
- **Attribution:** Preserve configured human authors; never add AI/tool co-author trailers or unrequested `Co-authored-by:`.
- **Rollback:** Inspect diffs first; use targeted `git restore --staged -- <paths>` / `git restore --worktree -- <paths>` and preserve parallel edits. Never use `git checkout <path>` or blanket restore/reset.
- **Environment/Demo:** Maintain `.env.example`; use explicit non-production mode, fail-loud safeguards, idempotent fictional seed/reset, and a documented URL—never real PII, production secrets, or external side effects.
- **Dependencies:** Pin direct dependencies. Do not silently upgrade or add packages.
- **Data:** Ship backward-compatible, expand-before-contract schema migrations. Never claim a migration is safe without evidence.
- **Security:** Enforce server-side authorization/validation; never expose secrets/PII or test credential values.
- **Cleanliness:** No dead code, debug residue, duplicate logic, scratch files, or unnecessary diff.
- **Compatibility:** Follow existing architecture, naming, APIs, and test patterns unless a decision changes them.
- **Test data:** Explicit demo/auth/reference tasks authorize minimal local non-production credential/session create, read/use, store, refresh, redact, and delete; pause on ambiguity and never expose values.
- **Commit identity:** Preserve the configured human author; never add AI/tool co-author trailers or `Co-authored-by:` unless a named human explicitly requests it.

## Research Discipline

- Inspect relevant code, neighboring implementations, tests, configuration, and conventions; cite exact files/commands.
- Use external research only when needed; prefer authoritative sources, reconcile with the repo, and mark gaps `UNVERIFIED`.
- Never send code, secrets, credentials, PII, or private context externally.

## Resource and UI Locks

- Wrap heavy commands with `scripts/heavy-run.sh` on POSIX or `scripts/heavy-run.cmd` on Windows; the shared lock serializes heavy work. For frontend work, lock visuals in `design.md`/`.vibe/DESIGN_SYSTEM.md` and ignore captures.

## Build Loop

1. Translate the task into Given/When/Then criteria, failure cases, and the smallest complete slice.
2. Inspect adjacent implementation/tests and preserve invariants.
3. Verify with the smallest exact command, then broader checks; attach output or mark `UNVERIFIED`.
4. Keep checkpoint/journal evidence sufficient for `RECOVER:`.
5. Make user-visible work reproducible in demo mode with smoke/workflow evidence.
6. Pre-filter configured Lint/Typecheck/Unit commands. Repair missing configuration/wrappers first; use FAST_TRACK only for classifier-approved docs/copy/CSS/tests, otherwise hand off to Spec & Hygiene and Risk & Reliability.
7. Resume unchanged active gauntlets from `.vibe/local/review-state`; invalidate on any evidence change and never reuse state for releases or risk-bearing changes.
8. Before commit/push, `git fetch origin`; fast-forward/integrate clean upstream and re-verify. On conflict, use upstream as baseline and adapt local intent without shared-history rewrite.
## Gauntlet
- Reviews run independently and cite `file:line`.
- Verdicts are `PASS`, `PASS WITH NITS`, or `BLOCK`; only evidence-backed findings qualify.
- Maximum **2 remediation cycles** by default. After that, escalate; a third cycle requires exact scoped approval.
- Gatekeeper verifies criteria/rollback notes when invoked; Builder otherwise completes `.vibe/PROJECT_MANIFEST.md`, journal, and checkpoint evidence after two clean reviewer passes or FAST_TRACK.
- Request Product Architect for architecture ambiguity, repeated design BLOCKs, major UX/backend/data/API/scale decisions, or irreversible changes; it advises and never implements.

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
