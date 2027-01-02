---
description: Reconstruct and safely resume interrupted AI work after a crash.
agent: Gatekeeper
---

Run `RECOVER:` as a read-only investigation first. Preserve the repository until the human approves a continuation plan.

## Inspect

1. Run `git branch --show-current` and `git status --short --branch`; halt if the current branch is not `vibe`.
2. Run `git diff` and `git diff --cached` to classify unstaged and staged work.
3. Run `git diff --name-only --diff-filter=U`.
4. Detect merge/rebase state with `git rev-parse --git-path MERGE_HEAD`, `git rev-parse --git-path rebase-merge`, and `git rev-parse --git-path rebase-apply`; inspect each returned path and report only states that exist.
5. Read active entries in `.vibe/CHECKPOINTS.md`, then the latest relevant `.vibe/PROJECT_MANIFEST.md` and `.vibe/PROMPT_JOURNAL.md` context.
6. Identify the action's last verified commit and recorded verification command from the ledger, manifest, or journal. If a command is available and safe to rerun, run it and cite the exact output; otherwise mark it `UNVERIFIED`.
7. Run `git fetch origin` and compare `HEAD` with the tracked upstream branch; report ahead/behind/diverged state without modifying the worktree.

Do not use raw commit history as the action model. Do not reset, discard, overwrite, stage, commit, abort, continue, or silently resolve interrupted work during investigation.

## Report

Return separate sections:

```text
COMPLETED: evidence-backed outcomes and last verified commit
INTERRUPTED: unfinished acceptance criteria or active action range
DIRTY: unstaged and staged files
CONFLICTING: unmerged files plus merge/rebase state
UNVERIFIED: missing or failed evidence
RECOVERY OPTIONS: safe choices in risk order, including no-change
RECOMMENDED: one choice and why
```

## Resume

- Prefer continuing the active action from its last verified commit plus preserved working-tree changes when the diffs are coherent and attributable.
- When integrating upstream, prefer published upstream behavior as baseline and adapt local intent; preserve both sides and re-verify. Never pull blindly, reset, or rewrite shared history.
- If recorded evidence and the working tree disagree, stop and ask the human to choose among preserving/saving work, resolving a documented conflict, re-running verification, or reverting a recorded action.
- Never resume from an unverified commit as if it were safe.
- For any destructive or state-changing recovery step, issue a `PLAYBOOK BOUNDARY` naming action, target paths/commit/branch, reason, risks, alternatives, and exact approval needed. After scoped approval, proceed without repeating the same gate and update the checkpoint/journal.

No approval overrides platform security, authorization, privacy, or legal boundaries.

## RECONCILE (On Demand)

Run read-only after major refactors or before a release to check `.vibe/PROJECT_MANIFEST.md` against the real repository. Compare listed paths, commands, scripts, and demo URLs against the filesystem and package/task manifests; prune stale entries and mark anything missing `UNVERIFIED`.

End with one exit status line: `STATUS: SLICE_COMPLETE | BLOCKED_HUMAN_APPROVAL | INTERRUPTED_EXTERNAL`.
