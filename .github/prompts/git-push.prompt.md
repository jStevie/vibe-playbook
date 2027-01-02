---
description: Save the current implementation and .vibe context on persistent vibe.
agent: Builder
---

Treat `push`, `push it up`, and `push up` as aliases for the everyday `PUSH` workflow. Evaluate `push to main`, `push vibe to main`, `push to dev`, and `push vibe to dev` first in any shared router so promotion phrases are never shadowed.

Run the everyday `PUSH` workflow to `origin/vibe` in solo mode, or to the configured `Workstream branch` in team mode.

Direct push on demand is the default. Do not auto-push merely because a task completes; PR-only behavior begins when configured branch protection or the user requires it.

1. Read `.vibe/PROJECT_MANIFEST.md`. Solo mode uses `vibe`; team mode uses the configured persistent `vibe-<workstream>` lane, never a per-session branch.
2. Run `git fetch origin`, compare `HEAD` with the configured tracking branch (`origin/vibe` solo, `origin/vibe-<workstream>` team), and also fetch shared `origin/vibe` in team mode. Never pull blindly over a dirty tree.
3. Remove accidental sandbox, scratch, debug, secret, and large generated files; preserve intentional spike records. Before committing, run `gitleaks`/`trufflehog` if installed, or check staged diffs for obvious secret patterns (`sk-`, `ghp_`, `AIza`, `PRIVATE KEY`). Stop and report hits without printing values.
4. Run the exact configured verification command. Report the command and output; failures block the push.
5. Ensure `.vibe/PROJECT_MANIFEST.md` and `.vibe/PROMPT_JOURNAL.md` reflect the completed slice.
6. Stage only explicit reviewed paths with `git add <paths>` and commit `git commit -m "<message>" -- <paths>`; never use `git add -A` or bare `git commit`.
   Preserve configured human author identity; never add AI/tool/assistant co-authors or `Co-authored-by:` unless a named human explicitly requests it.
7. Re-run targeted verification after upstream integration, then push the configured persistent branch with upstream when needed.
8. Report commit, pushed ref, verification evidence, and `UNVERIFIED` items. Recommend starting a **fresh context window** before the next slice.

If upstream conflicts, prefer published upstream behavior as the baseline, adapt local intent, and preserve both sides. Do not reset/force-push/rewrite shared history. If integration changes acceptance, behavior, security, schema, API, or architecture, use `PLAYBOOK BOUNDARY` or `.vibe/DECISIONS.md`.

Never push this workflow directly to `dev` or `main`. In team mode, integrate shared `.vibe` truth and intended code into shared `vibe` through reviewed, explicit updates rather than overwriting another owner's lane.

## Permission-Denied Fallback

If pushing the configured persistent branch is denied by permissions or branch protection (`vibe` in solo mode, `vibe-<workstream>` in team mode):

1. Preserve the local commit/worktree. Force-push, protection bypass, or destructive retry requires a `PLAYBOOK BOUNDARY` with exact branch/SHA, impact, alternatives, and scoped approval.
2. Detect an authorized fork or writable remote. With explicit human confirmation, push there and open a PR into the same protected base branch (`vibe` or the configured workstream branch); report PR URL, base, head, commit SHA, and verification status. For team release handoff, use `TEAM INTEGRATE` to target shared `vibe` rather than treating the workstream branch as the release source.
3. If no writable path exists, ask the human to choose: fork + PR, fork + issue marked **informal contribution**, `git format-patch`/patch export, maintainer-ready summary, or stop without publishing.
4. Require scoped confirmation before creating a fork, publishing repository content, opening a PR/issue, or attaching sensitive/private files; after approval, do not repeat the same gate.
5. If no option is accepted, report `CONTRIBUTION UNAVAILABLE`, cite the exact permission/error output and manual next steps, and keep all local work intact.

A fork + issue is review material, not a pull request.

No approval overrides platform security, authorization, privacy, or legal boundaries.
