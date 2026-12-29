---
description: Verify and squash vibe into a clean release on main, then return to vibe.
agent: Gatekeeper
---

Run the release `PROMOTE` workflow. Stop on any failed or `UNVERIFIED` required check unless the human explicitly accepts the risk.

## Pre-flight on `vibe`

1. Confirm `origin/vibe` is saved, the worktree is clean, and no session branch was used.
2. Inspect diff against `main`; identify release content versus `.vibe/`, sandbox, scratch, and local files.
3. Run the configured smoke, test, and build commands. Attach exact command/output.
4. Run the full gauntlet; no unresolved BLOCK or exceeded two-cycle cap.
5. Verify Given/When/Then criteria and rollback notes for auth, secrets, or schema.
6. Confirm `.env.example`, fail-loud env validation, pinned dependencies, and migration compatibility.

## Promote

1. Choose the intended release version only after pre-flight.
2. Squash `vibe` changes into one deployable commit on `main`.
3. Ensure app `main` contains **zero** `.vibe/` files—including `CHECKPOINTS.md`—and excludes playbook-copied `.github/agents/` and `.github/prompts/`, sandbox, scratch, prompt-journal, secret, or local-state files. Remove a pointer-only root `AGENTS.md`; if the file also contains human instructions, remove only the `<!-- VIBE-PLAYBOOK:START/END -->` block. Never delete vibe-only source files from `vibe`, and preserve unrelated `.github/workflows/`.
4. Re-run verification on `main`.
5. Create the release tag on the verified commit, run `git push origin main`, then push the tag if one was created.
6. After all required pushes succeed, always run `git switch vibe`. If dirty state prevents switching, halt the workflow, preserve and list the dirty/conflicting files plus required cleanup, and report that the final branch is still `main`; do not continue or report success.
7. Run `git branch --show-current` and require the exact output `vibe`.
8. Report commit, tag, commands, outputs, and final branch `vibe`.

If direct `origin/vibe` or `origin/main` push is denied, use the permission-safe fallback in `prompts/git-push.prompt.md`: preserve local work, never force-push or bypass protection, prefer a confirmed fork/writable-remote PR, and otherwise ask about fork + issue marked **informal contribution**, `git format-patch`/patch export, maintainer-ready summary, or stop without publishing.

When a PR is opened, report PR URL, base, head, commit SHA, and verification status. Require explicit human confirmation before any fork, public publication, PR/issue, or sensitive/private attachment. If no route is accepted, report `CONTRIBUTION UNAVAILABLE` with the exact error and keep local work intact.

Prefer a throwaway index/worktree technique for constructing `main`; do not merge noisy `vibe` history or leak flavor-only files.

This `PROMOTE` workflow is for app repositories using the persistent `vibe`/clean `main` model. The `vibe-playbook` framework has its own canonical `agents/` and `prompts/` on `main`, with a Copilot-only `.github/` mirror retained on `vibe`.

For `vibe-playbook` itself, require `sh scripts/sync-copilot-mirror.sh --check`, strip `.github/` and `.playbook/` from `main`, exclude stray `.vibe/`, temporary test/scratch artifacts, and OS/editor noise (`.DS_Store`, `Thumbs.db`, swap/backup files), and preserve the framework root `AGENTS.md`, `agents/`, `prompts/`, `bootstrap/`, `templates/`, `README.md`, `PLAYBOOK_MANIFEST.md`, and `CHANGELOG.md` on `main`.

## Natural-Language Routes

- `push to main`: first run the everyday `PUSH` workflow and halt if `origin/vibe` is not updated; then defluff and promote to `origin/main`, and finally switch back to `vibe`.
- `push vibe to main`: defluff and promote the existing `vibe` work to `origin/main`, then switch back to `vibe`.
- `push`, `push it up`, or `push up`: after evaluating the two routes above, use the everyday `PUSH` workflow to `origin/vibe` only.
