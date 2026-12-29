---
description: Save the current implementation and .vibe context on persistent vibe.
agent: Builder
---

Treat `push`, `push it up`, and `push up` as aliases for the everyday `PUSH` workflow. Evaluate `push to main` and `push vibe to main` first in any shared router so those promotion phrases are never shadowed.

Run the everyday `PUSH` workflow to `origin/vibe`.

1. Confirm the repository is on `vibe`; do not create or switch to a session branch.
2. Inspect status and diff, excluding no relevant `.vibe/` file.
3. Remove accidental sandbox, scratch, debug, secret, and large generated files; preserve intentional spike records.
4. Run the exact configured verification command. Report the command and output; failures block the push.
5. Ensure `.vibe/PROJECT_MANIFEST.md` and `.vibe/PROMPT_JOURNAL.md` reflect the completed slice.
6. Commit code plus required `.vibe/` context with a concise message.
7. Push `origin/vibe` with the persistent branch as upstream when needed.
8. Report commit, pushed ref, verification evidence, and `UNVERIFIED` items.

Never push this workflow directly to `main`.
