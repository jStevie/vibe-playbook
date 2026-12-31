---
description: Track named AI actions and safely undo their complete commit range.
agent: Gatekeeper
---

Run only the requested action: `CHECKPOINT: <action-name>` or `UNDO: <action-name>`.

## Guardrails

- Work on persistent `vibe`; never create a session branch.
- Read `.vibe/CHECKPOINTS.md` for named actions. Do not use raw `git log` as the action menu.
- Treat the recorded start hash as an exclusive baseline and the end hash as inclusive; an action range is `<start-hash>..<end-hash>`.
- Never use `git reset --hard` unless the human explicitly confirms that exact command after a failed revert plan.
- Keep `.vibe/CHECKPOINTS.md` on `vibe`; it is stripped with `.vibe/` during `PROMOTE`.

## `CHECKPOINT: <action-name>`

1. Confirm the worktree is clean and the branch is `vibe`; stop with evidence if not.
2. Run `git rev-parse HEAD` and store that clean baseline hash as the exclusive action start.
3. Append one row to `.vibe/CHECKPOINTS.md` with timestamp, human-readable action label, `active from <start-hash>`, expected scope summary, and `active`.
4. Commit the ledger update separately on `vibe` with `checkpoint: <action-name>`. That checkpoint commit is inside the eventual exclusive-baseline range.
   Preserve configured human author identity and add no AI/tool or unrequested `Co-authored-by:` trailer.
5. Report the checkpoint row and baseline hash.

When `BUILD:` or `GAUNTLET:` finishes the named action:

1. Capture the final content commit hash before editing the ledger as the action end.
2. Replace `active from <start-hash>` in that entry with `<start-hash>..<end-hash>`.
3. Summarize files touched by the range and keep status `active`.
4. Commit the closure with `checkpoint: close <action-name>`.
5. Do not close an action early if another workflow phase remains part of the same action.

## `UNDO:`

1. Read `.vibe/CHECKPOINTS.md`; never reconstruct actions from `git log`.
2. Present the last 3-5 named actions in plain English: what each did, scope, recorded range, and status.
3. Ask the human to choose one `active` action and confirm the exact range. Do not offer an already `reverted` action.
4. If named, refetch the ledger entry and verify the range exists, is contiguous on `vibe`, and has not already been reverted.
5. Require a clean worktree. Stop on conflicts or ambiguity; do not partially apply the revert.
6. Run `git revert --no-commit <start-hash>..<end-hash>` so the complete action is staged in reverse chronological order.
   - Hard stop on any merge conflict: run `git diff --name-only --diff-filter=U` to capture every conflicting file, run `git revert --abort`, preserve the action as `active`, and report the conflict list. If abort fails, leave the conflict clearly marked and unresolved; never resolve silently.
7. Restore the selected ledger entry if its checkpoint commit was reverted, then mark it `reverted` and include the revert timestamp/reason in its files summary.
8. Commit all staged revert changes as exactly one `revert: <action-name>` commit.
   Preserve configured human author identity and add no AI/tool or unrequested `Co-authored-by:` trailer.
9. If conflict-free verification succeeds, report the revert commit and affected range. If conflicts occur, abort the revert, leave the action `active`, and report `UNVERIFIED`.

Never claim a revert is clean or an action restored without exact command output and post-revert verification.
