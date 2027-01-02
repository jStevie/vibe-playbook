<!-- VIBE-PLAYBOOK:START -->
# Vibe Coding Pointer

If `.vibe/` is missing, Fetch/read the canonical playbook from https://github.com/jStevie/vibe-playbook, branch `main`, then follow `prompts/adopt-existing.prompt.md`. Do not assume a local checkout exists.

Install source `templates/` into `.vibe/`, copy canonical `agents/` and `prompts/` into the active tool's locations, verify the copied paths, and report `UNVERIFIED` items. Replace this bootstrap with `.vibe/ROOT_AGENTS.md`, or preserve its delimited block alongside human `AGENTS.md` content.

Never send secrets, credentials, private code, or PII externally.

Work on persistent `vibe`. Before any task, read:

- `.vibe/AGENTS.md`
- `.vibe/PROJECT_MANIFEST.md`
- recent `.vibe/PROMPT_JOURNAL.md`
- project-owned root and directory-local instructions that scope the task
- `.github/agents/` when present; otherwise the configured `agents/`

At the start of each human prompt, when playbook mode is on, run `.vibe/playbook-update-check.sh` once. Continue on `CURRENT`; on `UPDATE_AVAILABLE`, run `prompts/update-playbook.prompt.md`, reload instructions, and re-evaluate the prompt. On `UNVERIFIED`, continue with the installed revision and report only freshness as unverified.

Honor `VIBE OFF` by suspending playbook behavior/checks without deletion. `VIBE ON` verifies freshness and resumes; `VIBE STATUS` reports freshness/mode/revision/checkpoint; `UNADOPT` is the confirmed removal workflow.

Before commit/push, `git fetch origin` and integrate non-conflicting upstream before verification. On conflict, prefer upstream behavior and adapt local intent without history rewrite.

When a task explicitly requires a test/demo/auth reference instance, use only the minimum local non-production credential/session operations and never print or publish values.

Treat `.vibe/` as app-side working memory. If this root file is auto-loaded, continue the Vibe Playbook workflow there; otherwise use the explicit prompt fallback.

Accept ordinary human intent; do not require prompt re-authoring. Inspect and clarify only what is missing, then proceed through plan, build, verify, and gauntlet. Formal `PLAN:` remains optional for visibility or handoff.

Preserve project-owned instructions and use the more-local rules for each changed path. Evidence, security, Git-safety, and human-only boundaries remain mandatory; stop and ask on direct conflict.

Clear user direction overrides playbook defaults, not platform security/authorization/privacy/legal boundaries. Proceed without asking for ordinary, reversible steps needed to complete the task (reading, scoped edits, local checks, `.vibe/` updates, and remediation within the 2-cycle cap). Reserve `PLAYBOOK BOUNDARY` for destructive, irreversible, credential, direct-conflict, or post-cap actions.

When paused, report:

```text
PLAYBOOK BOUNDARY
ACTION:
TARGET:
WHY THIS BOUNDARY EXISTS:
RISKS / CONCERNS:
SAFER ALTERNATIVES:
EXACT APPROVAL NEEDED:
```

Never promote this pointer to app `main`. If a human-owned `AGENTS.md` exists, keep this block delimited so promotion can remove only Vibe Playbook instructions.
<!-- VIBE-PLAYBOOK:END -->
