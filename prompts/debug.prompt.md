---
description: Reproduce, diagnose, and fix a bug with root-cause and regression evidence.
agent: Spec & Hygiene Reviewer
---

Run `DEBUG:` as an evidence-first investigation. Do not patch until the root cause is supported.

## Reproduce

1. Record exact steps, input, environment, expected behavior, and actual behavior.
2. Reproduce on the approved demo/test target when possible; use explicit non-production credentials and never print sensitive values.
3. Capture exit status, focused logs, traces, metrics, screenshots, and the smallest minimal reproduction.
4. Identify the first known-good/bad state from current evidence; use `git bisect` only with a controlled, non-destructive target.

## Diagnose

1. Map affected components, state, data flow, APIs, users, and downstream behavior.
2. List ranked hypotheses, supporting evidence, and disconfirming evidence.
3. Choose the smallest safe experiment or instrumentation step for the top hypothesis.
4. Consult Product Architect when the cause involves architecture, API/data consistency, performance, concurrency, or competing explanations.
5. Confirm root cause before implementing a fix. Unsupported conclusions are `UNVERIFIED`.
6. **2-strike retry breaker:** if the same diagnostic command or hypothesis test fails twice with the same error signature, stop repeating it, mark it `UNVERIFIED`, and pivot to the next hypothesis or escalate.

## Fix

1. Add or run a regression test that fails before the fix when feasible.
2. Make the smallest code/config change that addresses the confirmed cause.
3. Re-run the regression test, targeted tests, and relevant smoke/demo benchmark.
4. Run the gauntlet; require Spec & Hygiene Reviewer to verify actual behavior and regression coverage.

## Report

```text
REPRODUCTION:
EXPECTED / ACTUAL:
EVIDENCE:
HYPOTHESES:
ROOT CAUSE:
FIX:
REGRESSION TEST:
VERIFICATION:
ROLLBACK / RESIDUAL RISK:
UNVERIFIED:
```

Do not report the bug fixed until the failing reproduction no longer occurs and the result is evidenced.
