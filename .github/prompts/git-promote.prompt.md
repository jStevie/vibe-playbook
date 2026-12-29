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
3. Ensure `main` contains **zero** `.vibe/` files—including `CHECKPOINTS.md`—plus no sandbox, scratch, prompt-journal, secret, or local-state files. Never delete those files from `vibe`.
4. Re-run verification on `main`.
5. Create the release tag on the verified commit and push `origin/main` and the tag.
6. Regardless of success or failure after switching away, immediately switch back to `vibe`; preserve and report cleanup blockers.
7. Verify the current branch is `vibe` and report commit, tag, commands, and outputs.

Prefer a throwaway index/worktree technique for constructing `main`; do not merge noisy `vibe` history or leak flavor-only files.
