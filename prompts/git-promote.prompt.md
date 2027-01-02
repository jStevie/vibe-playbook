---
description: Verify and squash vibe into a clean release on main, then return to vibe.
agent: Gatekeeper
---

Run the release `PROMOTE` workflow. Stop on any failed or `UNVERIFIED` required check. Promotion safety checks are not waived by a generic risk acceptance.

## Pre-flight on `vibe`

1. Run `git fetch origin`; confirm shared `origin/vibe`, the configured workstream branch, `origin/dev` when present, and `origin/main`. Team mode uses a persistent `vibe-<workstream>` branch, not a session branch.
   Capture `APPROVED_VIBE_SHA=$(git rev-parse origin/vibe)`; all review and release evidence must name this exact SHA.
   Require local `vibe` HEAD to equal the same SHA before review; divergent local work is saved/reviewed first and never substituted for the approved remote snapshot.
2. Inspect diff against `main`; identify release content versus `.vibe/`, sandbox, scratch, and local files. Run `gitleaks`/`trufflehog` if installed, or check release diffs for obvious secret patterns (`sk-`, `ghp_`, `AIza`, `PRIVATE KEY`). Stop and report hits without printing values.
3. Run the configured smoke, test, and build commands. Attach exact command/output.
4. Run the full gauntlet; no unresolved BLOCK or exceeded two-cycle cap.
5. Verify Given/When/Then criteria and rollback notes for auth, secrets, or schema.
6. Confirm `.env.example`, fail-loud env validation, pinned dependencies, and migration compatibility.

Integrate non-conflicting upstream first and re-run verification. On conflict, prefer published upstream behavior as the baseline and adapt local intent; never discard either side mechanically or rewrite shared history. Escalate behavior, API, schema, security, or acceptance changes.

## Clean Integration Branch Rules

- Shared `vibe` is the team source of project truth. Workstream branches integrate into it through reviewed updates; do not overwrite another owner's journal, checkpoint, decisions, or lane files.
- `dev` is optional and is never created by ordinary `push` or direct `push to main` when absent.
- Create/update `dev` only through the explicit dev promotion routes below, unless `dev` already exists and the main promotion must use it as the integration gate.
- `dev` is a clean, deployable/integration-testable branch with no `.vibe/`, app-root Vibe Playbook `AGENTS.md`, playbook-copied `.github/agents/` or `.github/prompts/`, sandbox, scratch, logs, or local state.
- Apply the same defluff rules to `dev` and `main`. Preserve real app `.github/workflows/` and app-owned configuration.
- Verify `scripts/` exists and contains the documented verification/helper entry points before publishing.
- Force-push or shared-history rewrite defaults to a `PLAYBOOK BOUNDARY`; proceed only after exact approval naming source SHA, target branch, destination SHA, and history loss risk.

## Promote

1. Choose the intended release version only after pre-flight.
2. Squash `vibe` changes into one deployable commit on `main`.
3. Ensure app `main` contains **zero** `.vibe/` files—including `CHECKPOINTS.md`—and excludes playbook-copied `.github/agents/` and `.github/prompts/`, sandbox, scratch, prompt-journal, secret, or local-state files. Remove a pointer-only root `AGENTS.md`; if the file also contains human instructions, remove only the `<!-- VIBE-PLAYBOOK:START/END -->` block. Never delete vibe-only source files from `vibe`, and preserve unrelated `.github/workflows/`.
4. Re-run verification on `main`.
5. Re-fetch `origin/vibe` and require local `vibe`, `origin/vibe`, and `APPROVED_VIBE_SHA` to be equal; if any moved, invalidate review evidence and restart. Create the release tag on the verified commit, run `git push origin main`, then push the tag if one was created.
6. After all required pushes succeed, always run `git switch vibe`. If dirty state prevents switching, halt the workflow, preserve and list the dirty/conflicting files plus required cleanup, and report that the final branch is still `main`; do not continue or report success.
7. Run `git branch --show-current` and require the exact output `vibe`.
8. Report commit, tag, commands, outputs, and final branch `vibe`.

Preserve configured human author identity and never add AI/tool/assistant co-author trailers or unrequested `Co-authored-by:`.

For `push to dev`:

1. Use the saved/pushed `origin/vibe` release for `push to dev`; `push vibe to dev` may promote the already-saved `vibe`.
2. Detect local or remote `dev`. Create it only now from the clean release baseline; otherwise update/preserve existing `dev` history without rewriting it.
3. Build the defluffed snapshot, run verification on `dev`, commit with an explicit path list, and push `origin/dev`.
4. Report `dev` SHA, stripped files, verification, and final `vibe`.

For `push to main`:

1. Detect local or remote `dev` before promotion.
2. If `dev` does not exist, keep the direct `vibe` -> `main` flow and do not create `dev`.
3. If `dev` exists, first defluff/promote the same approved `vibe` release into `dev`, verify and push `origin/dev`, confirm its tree matches the approved release, then promote that verified `dev` state into `main`.
4. Push `origin/main`, return to `vibe`, and report `vibe`, `dev`, and `main` SHAs.

In team mode, before release integrate the approved workstream into shared `vibe`, run the shared-context gauntlet, and verify shared `.vibe` decisions/manifest do not conflict with other active lanes. The release starts from that verified shared `vibe` snapshot.

If direct `origin/vibe` or `origin/main` push is denied, use the permission-safe fallback in `prompts/git-push.prompt.md`: preserve local work, never force-push or bypass protection, prefer a confirmed fork/writable-remote PR, and otherwise ask about fork + issue marked **informal contribution**, `git format-patch`/patch export, maintainer-ready summary, or stop without publishing.

When a PR is opened, report PR URL, base, head, commit SHA, and verification status. Require scoped confirmation before any fork, public publication, PR/issue, or sensitive/private attachment. Use the `PLAYBOOK BOUNDARY` format and record why the playbook pauses, concrete risks, alternatives, and exact approval needed. If no route is accepted, report `CONTRIBUTION UNAVAILABLE` with the exact error and keep local work intact.

Dirty-tree, branch-divergence, production-action, check-bypass, or non-default `dev` changes are overridable playbook defaults only after exact approval. Platform security, authorization, privacy, and legal boundaries remain non-overridable.

Prefer a throwaway index/worktree technique for constructing `main`; do not merge noisy `vibe` history or leak flavor-only files.

This `PROMOTE` workflow is for app repositories using the persistent `vibe`/clean `main` model. The `vibe-playbook` framework has its own canonical `agents/` and `prompts/` on `main`, with a Copilot-only `.github/` mirror retained on `vibe`.

For `vibe-playbook` itself, require `sh scripts/sync-copilot-mirror.sh --check`, strip `.github/` and `.playbook/` from `main`, exclude stray `.vibe/`, temporary test/scratch artifacts, and OS/editor noise (`.DS_Store`, `Thumbs.db`, swap/backup files). Replace root `AGENTS.md` on `main` with the exact content of `bootstrap/AGENTS.md`; retain the maintainer root `AGENTS.md` only on `vibe`. Preserve `agents/`, `prompts/`, `bootstrap/`, `templates/`, `scripts/`, `README.md`, `PLAYBOOK_MANIFEST.md`, and `CHANGELOG.md` on `main`. Verify `cmp -s AGENTS.md bootstrap/AGENTS.md` after constructing `main`.

Automated defluff may run only through explicitly configured `workflow_dispatch` or approved post-merge automation. Require a `source_sha` that matches an approved `origin/vibe` commit; reject arbitrary or workstream SHA inputs. It must create an automation-owned clean promotion branch, open/update a PR into the protected `dev` or `main` target, and include the source `vibe` SHA plus verification evidence. If `dev` exists, promotion to `main` is a separate protected PR from the verified `dev` result. Apply the same removal/preservation rules as manual promotion; never modify vibe, bypass checks/protection, create `dev` silently, or force-push, and publish nothing on failed verification.

## Natural-Language Routes

- `push to main`: in solo mode push `origin/vibe`; in team mode first complete `TEAM INTEGRATE` into shared `vibe`. If `dev` exists, promote/verify it and open the protected `dev` PR, then promote verified `dev` through a separate protected `main` PR; if `dev` is absent, open a protected PR directly to `main`.
- `push vibe to main`: defluff and promote the existing verified shared `vibe` work to `main` through its configured direct/PR path, then switch back to `vibe`.
- `push to dev`: save verified shared `vibe`, create `dev` only through the explicit route if absent, defluff/verify, and update `dev` through its configured direct/PR path.
- `push vibe to dev`: defluff the verified shared `vibe`, create `dev` only through the explicit route, verify, and update `dev` through its configured direct/PR path.
- `push`, `push it up`, or `push up`: after evaluating all promotion routes above, use the everyday `PUSH` workflow to `origin/vibe` in solo mode or the configured persistent workstream branch in team mode.
