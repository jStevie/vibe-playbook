<!-- VIBE-PLAYBOOK:START -->
# Vibe Coding Pointer

Work on persistent `vibe`. Before any task, read:

- `.vibe/AGENTS.md`
- `.vibe/PROJECT_MANIFEST.md`
- recent `.vibe/PROMPT_JOURNAL.md`
- project-owned root and directory-local instructions that scope the task
- `.github/agents/` when present; otherwise the configured `agents/`

Treat `.vibe/` as app-side working memory. If this root file is auto-loaded, continue the Vibe Playbook workflow there; otherwise use the explicit prompt fallback.

Preserve project-owned instructions and use the more-local rules for each changed path. Evidence, security, Git-safety, and human-only boundaries remain mandatory; stop and ask on direct conflict.

Clear user direction overrides playbook defaults, not platform security/authorization/privacy/legal boundaries. Risky actions use the `PLAYBOOK BOUNDARY` approval format with exact target, impact, alternatives, and required confirmation.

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
