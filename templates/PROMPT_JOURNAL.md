# Prompt Journal

Append-only, session-independent handoff log. Do not rewrite prior entries.

In team mode, keep shared truth in `.vibe/shared/` and write volatile handoffs to `.vibe/people/<owner>/JOURNAL.md` or `.vibe/workstreams/<name>/JOURNAL.md`.

## Entry: YYYY-MM-DD HH:MMZ -- Short Task Title

- **Intent:** What outcome was attempted.
- **Acceptance:** Given/When/Then criteria.
- **Changes:** Important files and behavior.
- **Verification:** Exact command and outcome, or `UNVERIFIED` with reason.
- **Open loops:** Blockers, risks, follow-ups.
- **Rollback:** Required notes for auth, secrets, or schema changes; otherwise `Not applicable`.
- **Debug:** Root cause, reproduction, regression test, and residual risk for bug work; otherwise `Not applicable`.

## Rotation Rule

At approximately 200 lines, move older entries to `PROMPT_JOURNAL_ARCHIVE-YYYYMM.md`, keep the newest relevant entries here, and add the archive filename below. Never delete history.

## Archives

- None yet.
