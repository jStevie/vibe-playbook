---
description: Remove only installed Vibe Playbook files after a confirmed inventory.
agent: Gatekeeper
---

Run `UNADOPT:` only after explicit human request.

## Inventory

1. Confirm branch, status, active checkpoint, and unresolved conflicts.
2. Classify playbook-owned paths before deletion:
   - `.vibe/`
   - the `<!-- VIBE-PLAYBOOK:START/END -->` block in root `AGENTS.md`
   - copied `.github/agents/` and `.github/prompts/`
   - copied smoke, demo-benchmark, and heavy-run helpers
   - any documented playbook state or configuration
3. Compare candidates with project-owned instructions and local customizations. Preserve human root content, real workflows, app code/config, customized agents/prompts, and requested decisions/journal/history.

Present the complete removal, preservation, and archive lists. Do not delete anything during inventory.

## Choose

Ask the human to choose:

1. Remove and archive all `.vibe/`
2. Remove and archive only manifest/decisions/journal
3. Remove completely
4. Cancel

Use a `PLAYBOOK BOUNDARY` describing paths, risks, alternatives, and exact approval needed. Never recursively delete a directory before classifying and confirming its contents.

## Remove

After scoped approval:

- Delete only playbook-owned files.
- Remove only the delimited VIBE-PLAYBOOK block from root `AGENTS.md`; delete the file only when no human content remains.
- Preserve unrelated project instructions and workflows.
- Update `.gitignore` only by removing rules proven to be playbook-only.
- Verify the remaining project and report removed, preserved, archived, and unresolved paths.

Commit or push only when explicitly requested, with explicit paths and configured human identity. Platform security, authorization, privacy, and legal boundaries remain non-overridable.
