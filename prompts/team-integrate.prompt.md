---
description: Integrate one approved team workstream into shared vibe truth.
agent: Builder
---

Treat `TEAM INTEGRATE` as the team-only handoff from a persistent workstream lane into shared `vibe`.

1. Read `.vibe/PROJECT_MANIFEST.md`; require `collaboration mode: team`, the shared branch, workstream branch, and context owner. Solo mode stops and uses ordinary `PUSH`.
2. Run `git fetch origin`. Save and push the verified workstream lane before integrating; never rewrite its shared history.
3. Switch to or update the configured shared branch, prepare the approved workstream's code and shared-context changes for integration, and keep other owner/workstream journals and checkpoints intact. If shared `vibe` is protected, use a review branch and open a PR into shared `vibe`; do not push it directly or bypass checks.
4. Resolve conflicts by preserving published shared behavior and adapting local intent. Never overwrite another lane; unresolved ownership or instruction conflicts go to the project owner.
5. Run the exact verification command and the gauntlet. The consolidated reviewers must cover the integration; Gatekeeper runs when required for nits, remediation, rollback-sensitive changes, or release handoff and confirms shared manifest, decisions, architecture, and integration status.
6. Stage explicit reviewed paths only and commit with the configured human identity. Publish shared `vibe` only through the configured direct or PR-only path, with the completed gauntlet attached.
7. Switch back to the persistent workstream branch and report commit, shared SHA, evidence, retained lane paths, and `UNVERIFIED` items.

Maximum two remediation cycles applies. Release promotion cannot start from the lane; it starts only from the merged, verified shared `vibe` snapshot. Report the approved shared `vibe` SHA used by any downstream automation.
