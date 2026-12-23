# P07 — Mandatory self-audit for every code delivery

**Trigger:** [E09](../experiments/09-review-evidence.md). Design proposal, not yet an upstream feature.

David proposes a required self-audit section for **every code delivery, without exceptions**, even small changes. Create the test cases before implementation and complete the record with actual results at delivery. Concision is encouraged, omission is not. Define the success case before starting; failed required checks trigger diagnosis, correction and another verification, not a premature declaration of completion.

## Required record

- Task, exact code revision, author, and concise description of the implemented change.
- Planned cases: ID, scenario/input, expected output.
- At delivery: actual output, execution status (passed, failed, not run), and evidence/source for executed tests. If requirements or cases change, record the reason.
- Relevant outstanding issues, changed scope and any independent verification required by the charter.

Example for an email-field contract:

| Case | Input | Expected | Actual | Status | Evidence |
| --- | --- | --- | --- | --- | --- |
| T01 | Valid email string | 200 | 200 | Passed | Test run linked to revision |
| T02 | Missing email | 400 | 400 | Passed | Test run linked to revision |
| T03 | Invalid email format | 400 | Not run | Not run | Explicit pending check |

This is an illustrative template, not an executed test result. The submission may be examined but cannot be accepted as final while a required check remains unsatisfied. A failed or not-run check must not be recorded as passed. Concord already captures test commands and reported outcome provenance; the proposal standardizes the per-delivery record and makes required evidence checks explicit, rather than claiming that upstream lacks review evidence.

**Acceptance tests:** no delivery without a nonempty self-audit; plan recorded before implementation; actual results and evidence explicitly distinguish self-reported/independently verified; tests not run or failed are not accepted as passed; required acceptance gates remain unresolved until their evidence and required review are valid.
