# Self-audit: reference model delivery

Date: 23 December 2026. Node v24.24.0.

**Change summary:** implemented the deterministic coordinator, single canonical initial charter, scenario demo, and regression suite. The model is independent of upstream Concord and does not claim real integration or durable transactions.

## Planned versus actual

| Case | Expected | Observed | Result |
| --- | --- | --- | --- |
| A01 | Reject conflict | Existing owner protected | PASS |
| A02 | Collaboration and release controlled | Explicit grant and scope release | PASS |
| A03 | Reject incomplete/contradictory audit; no false closure | Rejected invalid plan, report and verification | PASS |
| A04 | Verify exact revision and all cases before closure | Stale revision rejected; valid task closed | PASS |
| A05 | Require both parties and emit once | One signature pending; one confirmed event | PASS |
| A06 | No transfer after expiry, refusal or version drift | Distinct outcomes, unchanged owner | PASS |
| A07 | Signed charter amendment; observe regressions | Failed check prevented closure; corrected check allowed closure | PASS |
| A08 | Separate acknowledgment and response incidents | Both deadlines and closure, without duplicate alert | PASS |
| A09 | Recover and return through agreed procedure | Critical incident, new assignee acceptance, supervisor recorded | PASS |
| A10 | Nonblocking missed supervision; peer offers advisory only | Progress continues; two backup offers cannot close the alert; explicit human decision resolves it; a later abandonment retains backup candidates | PASS |
| A11 | Distinguish diagnostic states and alert human | Inconclusive and no-response distinct; startup panel emitted | PASS |
| A12 | Human rules protected | Ordinary amendment rejected; external copy cannot change internal policy | PASS |

Actual command: `node --test tests/coordinator.test.mjs`. Result: 12 tests passed; 0 failed, skipped or cancelled. The fixture demo ran successfully; missing audit rejected, old interface returned 400, aligned interface returned 200, and actual valid/missing cases returned 200/400 before simulated independent sign-off. See `prototype/demo.mjs`. Signers and connectivity are simulated; no external reviewer actually participated.

## Upstream experiment rerun

All nine experiment scripts were rerun against the installed Concord MCP 0.29.1 package, exit 0 for the scripts' assertions. E03 intentionally reproduces an upstream CLI command returning 0 on expired acceptance; the test asserts ownership did not change. E08 injects results into the actual adapter check function. E04's integration fixture ran locally. These experiments do not imply a live multi-model demo.

## Reference revision hashes

Revised model rerun: 12/12 PASS, including A10.

```text
b8aa20fd778c08edc3eda75f056e178946796da1e83160500c56a486571fe678  prototype/constitution.json
d5dc22c49cc85b7a65b044ef38901b0e4508ebbaa9a20766816f7a6609594239  prototype/coordinator.mjs
f43273c4f84d217f614863d29ad122cb468389cc8ce6d41344416d88228aace6  prototype/demo.mjs
4323a83e40a13e37b8cd6f3724a48523aa0dcf5b0b4612ce2e148e5fd253a6f9  tests/coordinator.test.mjs
```
