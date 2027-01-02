---
description: Pre-filter deterministic checks, route risk-tiered reviews, and gate only when needed.
agent: Builder
---

Run this loop against the specified slice, diff, or pending promotion.

## Tier and Deterministic Pre-Filter

Classify the work before any reviewer subagent starts:

- `FAST_TRACK`: only changed documentation/copy, CSS-only presentation, or test-only paths that the deterministic path classifier accepts. Isolated refactors remain `FULL` unless a reviewed deterministic proof excludes public contracts, state, security, and dependency impact. For `< 15`-line single-file doc/CSS/test/typo fixes with no logic, schema, API, or auth impact, `FAST_TRACK` may skip `PLAN:` and go straight to prefilter + checkpoint.
- `FULL`: any refactor, auth/security/privacy, persistence/schema/API change, cross-cutting dependency, shared component/contract, or irreversible behavior. If risk is uncertain, use `FULL`.
- `PROMOTE`: every release/promotion. It always runs fresh consolidated reviewers plus Gatekeeper and never uses `FAST_TRACK` or cached state.

Read the exact lint, typecheck, and unit-test commands from `.vibe/PROJECT_MANIFEST.md`, then run them sequentially through:

On POSIX run `scripts/heavy-run.sh --prefilter ...`; on Windows run `scripts/heavy-run.cmd --prefilter ...`. The `.cmd` launcher invokes PowerShell with process-scoped `ExecutionPolicy Bypass`; it does not change machine/user policy. Pass the same three literal simple-argv commands.

Attach the command and output. Before spawning reviewers:

- Missing `Lint`, `Typecheck`, or `Unit` manifest values are a `PREFILTER CONFIGURATION` failure. Inspect verified task/package scripts, populate or request only the missing command, and rerun.
- A blocked/missing `.ps1` or `.cmd` launcher is also `PREFILTER CONFIGURATION`. Restore the canonical wrapper, then use the process-scoped `.cmd` launcher.
- Configuration and wrapper errors use exit `64`; actual lint/typecheck/unit failures preserve their command exit status (including `2`) and return to Builder.
- A configured command's lint/typecheck/test failure returns to `01-builder`; never bypass or classify it as tooling configuration.
- Do not modify application code for transient infra/environment failures (timeout, port collision, missing daemon); report them separately as `UNVERIFIED` rather than code regressions.
- If repair cannot proceed without changing persistent policy, admin setup, credentials, or ambiguous project commands, issue a `PLAYBOOK BOUNDARY`; report the exact blocker and `UNVERIFIED` evidence. Do not terminate silently.

Do not spawn reviewer subagents until all three configured checks pass. `FAST_TRACK` continues only with complete Builder evidence; high-risk and promotion work continues to the configured reviewer route.

## Evidence State

Before spawning reviewers, Builder writes one bounded evidence package containing the risk route, base/HEAD commit, changed paths, Given/When/Then matrix, exact command/output fingerprints, scale tier, and playbook revision, plus an environment descriptor. The descriptor must contain nonempty `target`, `platform`, `toolchain`, `scale_tier`, `playbook_revision`, `risk_scope` (`low | risk | release`), and `release` (`yes | no`) fields. State reuse requires low + FAST_TRACK + release=no and no changed dependency or non-classified risk path. `FULL` requires risk + release=no; `PROMOTE` requires release + release=yes. Do not include secrets or full repository/journal dumps. Feed reviewers only changed hunks, directly referenced symbols, required manifest fields, and up to two explicitly requested neighboring files.

Hash the evidence package plus explicit file contents and current diff using the active action route (`FAST_TRACK`, `FULL`, or `PROMOTE`) with:

`.vibe/review-state.sh hash "<route>" "<task-id>" "<cycle-id>" <environment-file> <evidence-file> <paths...>`

Windows equivalents:

```powershell
powershell -NoProfile -File .vibe/review-state.ps1 hash "<route>" "<task-id>" "<cycle-id>" <environment-file> <evidence-file> <paths...>
powershell -NoProfile -File .vibe/review-state.ps1 put <hash> <reviewer> <verdict-file> "<route>" "<task-id>" "<cycle-id>" "<scale_tier>" "<playbook-revision>"
powershell -NoProfile -File .vibe/review-state.ps1 get <hash> <reviewer> "<route>" "<task-id>" "<cycle-id>" "<scale_tier>" "<playbook-revision>"
```

Omit no changed path; hashing fails closed when task evidence is incomplete or missing. Do not route a non-doc/non-CSS/non-test path to `FAST_TRACK`.

Reuse a verdict only when the hash matches the same active task, branch, cycle, HEAD, changed files, dependency descriptors, normalized platform/toolchain, and target environment and the saved result came from the current installed playbook revision. If nothing changed, report the saved verdict and do not respawn. Any source, criteria, dependency, lockfile, check-output, scale-tier, platform/toolchain, target-environment, or playbook-revision change invalidates the hash.

Never reuse state for `promote`, release tags, auth/security/privacy, schema/data, public API/contracts, infrastructure, dependency/lockfile changes, or Gatekeeper closure. Those paths receive fresh risk and release review. Only clean pre-filter state may authorize `FAST_TRACK` reuse; `PASS WITH NITS`, `BLOCK`, architecture ambiguity, and `UNVERIFIED` are never reused as success.

## Review Round

After the pre-filter passes for `FULL` or `PROMOTE`, run Spec & Hygiene Reviewer and Risk & Reliability Reviewer freshly in parallel. `PROMOTE` always uses this path and then Gatekeeper; it never falls through `FAST_TRACK` or state reuse. If the harness cannot invoke subagents in parallel, run them sequentially in that order and document the manual fallback. Each returns:

```text
VERDICT: PASS | PASS WITH NITS | BLOCK
RISK_SCOPE: low | risk | release
NEXT_ACTION: COMPLETE | REMEDIATE | GATEKEEPER | ESCALATE
FILE[1]: file:line
FINDING[1]: <=160 characters
IMPACT[1]: <=160 characters
ACTION[1]: <=160 characters
FILE[2]: file:line or none
FINDING[2]: <=160 characters or none
IMPACT[2]: <=160 characters or none
ACTION[2]: <=160 characters or none
FILE[3]: file:line or none
FINDING[3]: <=160 characters or none
IMPACT[3]: <=160 characters or none
ACTION[3]: <=160 characters or none
```

Reviewers test different concerns but share these constraints:

- Cite `file:line`; cite the exact command/output or inspected symbol for success claims.
- Mark absent evidence `UNVERIFIED`.
- Do not elevate style preference to BLOCK.
- Include only actionable findings.
- Return at most 3 findings and no narrative restatement of the prompt or checks.
- A reviewer may request only a bounded neighboring file/symbol and must name why it is required.

For eligible `FAST_TRACK` runs (`risk_scope=low`, `release=no`, no changed dependency or non-classified risk path), persist each compact verdict with:

`.vibe/review-state.sh put <hash> <reviewer> <verdict-file> "<route>" "<task-id>" "<cycle-id>" "<scale_tier>" "<playbook-revision>"`

On Windows use `.vibe/review-state.ps1` with the same arguments. Resume lookups use the matching `get` command plus the same route/task/cycle/scale/revision values; missing or mismatched metadata, verdict digest, branch, or HEAD returns `STATE_BYPASS`. For `FULL` and `PROMOTE` runs, `put`/`get` intentionally return `STATE_BYPASS` so risk-bearing and release approvals are never cached or reused—record those verdicts in the active run output, manifest, or journal instead.

If a reviewer cannot reach a verdict because architecture is ambiguous, request an on-demand Product Architect consultation. The Architect advises only; it does not replace reviewer evidence.

Consult Product Architect before retrying the same architecture/design BLOCK and before entering cycle 2 on an architecture-related issue.

## Remediation

1. Consolidate deduplicated BLOCK findings.
2. Builder fixes the smallest sufficient change and reruns verification.
3. Remediate from the smallest finding set. Send each reviewer only the original BLOCK, the fix diff, changed verification output, and explicitly invalidated neighboring evidence; do not re-run clean scopes or replay full context.
4. Repeat the affected review only once, at most, with a new evidence hash.
5. After **2 remediation cycles**, escalate with a `PLAYBOOK BOUNDARY`; continue to cycle 3 only with exact scoped approval identifying remaining BLOCKs and accepted risk.
6. `Fix all issues` is standing approval to remediate every current BLOCK in that cycle without asking per finding. Beyond the normal cap, each new cycle still requires fresh explicit approval; another BLOCK halts release.

Do not respawn after an unchanged no-op cycle or after state is complete. Resume from the saved compact state. No approval overrides platform security, authorization, privacy, or legal boundaries.

## Gate

Skip Gatekeeper when the final consolidated reviewer verdicts are both clean `PASS`, except for any promotion/release or rollback-sensitive change. Run Gatekeeper for `PASS WITH NITS`, following remediation, unresolved evidence, rollback-sensitive changes, release/promotion, or any escalation. Gatekeeper verifies Given/When/Then criteria, verdicts, rollback notes, and final manifest/journal updates. The task passes only with no unresolved BLOCK and all success claims evidenced; all else is `UNVERIFIED` or escalated.

When Gatekeeper is skipped, Builder performs the same completion-record updates and verifies them before reporting success; two clean reviewer verdicts never waive evidence or durable context updates.

If a named action is active in `.vibe/CHECKPOINTS.md`, Builder captures the final content commit after successful verification, closes the ledger range, and commits the closure with `checkpoint: close <action-name>`. Do not close a blocked or escalated action as complete.

End with one exit status line: `STATUS: SLICE_COMPLETE | BLOCKED_HUMAN_APPROVAL | INTERRUPTED_EXTERNAL`. Once a slice completes and durable context is updated, start a **fresh context window** for the next slice instead of carrying prior diffs forward in chat.
