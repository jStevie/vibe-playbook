---
description: Update an installed app playbook without overwriting project-owned state.
agent: Builder
---

Update this app only from https://github.com/jStevie/vibe-playbook, branch `main`.

## Pre-flight

1. Stop if `Playbook mode: off`.
2. Run `.vibe/playbook-update-check.sh`; require `UPDATE_AVAILABLE old=<sha> new=<sha>`. Never fetch on `CURRENT`; report `UNVERIFIED` without updating when freshness is unavailable.
3. Record the previous revision, timestamp, current branch, status, and explicit changed-path inventory. Preserve that inventory as rollback evidence for the update action.
4. Fetch canonical `main` into a temporary/cache location. Never send app code, secrets, credentials, private context, or PII to the source.
5. Confirm the fetched canonical SHA still equals `new`; if it changed, stop, re-run the lightweight check, and restart from the current verified result.

## Ownership and Merge

1. Treat canonical `templates/`, `agents/`, `prompts/`, and `templates/playbook-update-check.sh` as playbook-owned inputs.
2. Merge framework-owned instructions into `.vibe/AGENTS.md`, `.vibe/ROOT_AGENTS.md`, and `.vibe/playbook-update-check.sh`; preserve project additions and stop on direct or uncertain conflict.
3. Reconcile `.vibe/PROJECT_MANIFEST.md` field-by-field. Preserve purpose, scale, commands, architecture, invariants, progress, decisions, team fields, environment, demo/test/session data, and project instruction inventory.
4. Preserve `.vibe/DECISIONS.md`, journals, checkpoints, owner/workstream lanes, and local state. Merge only new ledger structure or headings when needed.
5. Replace/update only corresponding playbook-owned agent and prompt files in the configured tool locations; preserve unrelated project files. For Copilot, keep `.github/agents/` and `.github/prompts/` aligned with canonical names.
6. Remove a formerly canonical file only when the current framework records that removal and the prior installed revision proves the local file was playbook-owned.
7. Record conflicts in `.vibe/DECISIONS.md`; ask the project owner only for unresolved ownership, instruction, or migration choices. Never infer project-owned intent.

## Verify and Finish

1. Verify helper syntax, installed paths, `.agent.md` naming, mirrored Copilot content, required invariant markers, and preservation of project-owned fields.
2. Run the app's smallest exact configured verification command. Mark missing/unrun checks `UNVERIFIED`.
3. After verification, set `Installed playbook revision` to the approved canonical SHA and `Last playbook update check` to the UTC timestamp. Keep the source URL and branch canonical.
4. Reload `.vibe/AGENTS.md`, the updated prompts, and the refreshed project manifest; re-evaluate the original human prompt against them before continuing.
5. Report old/new revision, changed paths, preserved state, exact evidence, conflicts, rollback paths, and `UNVERIFIED` items.

Use targeted rollback from the recorded paths and previous revision. Never reset, force-push, or rewrite shared history. Maximum two remediation cycles applies.
