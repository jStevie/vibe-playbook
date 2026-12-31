---
description: Run four independent reviews, remediate at most twice, then gate.
agent: Gatekeeper
---

Run this loop against the specified slice, diff, or pending promotion.

## Review Round

Run Project Analyst, Housekeeping, Security, and Prod-Readiness in parallel. If the harness cannot invoke subagents in parallel, run them sequentially in that order and document the exact manual fallback. Each returns:

```text
VERDICT: PASS | PASS WITH NITS | BLOCK
FILE: file:line
FINDING: concise, evidence-based issue
IMPACT: concrete failure or risk
```

Reviewers test different concerns but share these constraints:

- Cite `file:line`; cite the exact command/output or inspected symbol for success claims.
- Mark absent evidence `UNVERIFIED`.
- Do not elevate style preference to BLOCK.
- Include only actionable findings.

If a reviewer cannot reach a verdict because architecture is ambiguous, request an on-demand Product Architect consultation. The Architect advises only; the default reviewer fan-out and Gatekeeper authority remain unchanged.

Consult Product Architect before retrying the same architecture/design BLOCK and before entering cycle 2 on an architecture-related issue.

## Remediation

1. Consolidate deduplicated BLOCK findings.
2. Builder fixes the smallest sufficient change and reruns verification.
3. Repeat the review round once, at most.
4. After **2 remediation cycles**, escalate with a `PLAYBOOK BOUNDARY`; continue to cycle 3 only with exact scoped approval identifying remaining BLOCKs and accepted risk.

No approval overrides platform security, authorization, privacy, or legal boundaries.

## Gate

Gatekeeper verifies Given/When/Then criteria, review verdicts, rollback notes for auth/secrets/schema, and final manifest/journal updates. The task passes only with no unresolved BLOCK and all success claims evidenced; all else is `UNVERIFIED` or escalated.

If a named action is active in `.vibe/CHECKPOINTS.md`, capture the final content commit after successful verification, close the ledger range, and commit the closure with `checkpoint: close <action-name>`. Do not close a blocked or escalated action as complete.
