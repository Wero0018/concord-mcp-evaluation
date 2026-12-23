# Prototype acceptance plan

Plan established before implementing the independent reference model. All identities, time, connectivity and signatures are simulated; the model does not authenticate real agents or modify upstream Concord.

| ID | Scenario | Expected behavior |
| --- | --- | --- |
| A01 | Claim an exclusively reserved file | Reject; existing owner unchanged. |
| A02 | Collaborative reservation and explicit release | Collaborator may contribute only agreed scope; released file becomes available. |
| A03 | Missing audit / changed case / failed verification | Reject incomplete submission or final acceptance; planned tests retained, failed evidence not accepted. |
| A04 | Proper submission with independent evidence | Reviewer distinct from author verifies same revision; close only all required cases pass. |
| A05 | Bilateral handoff until both sign | No ownership change with one signature; both signatures on current version commit once. |
| A06 | Stale, declined or expired request | No owner change, explicit outcome, no confirmed event. |
| A07 | Charter amendment and regression | Both affected parties sign; version changes only then; observe; unresolved incident blocks closure. |
| A08 | Communication overdue | Acknowledgment and formal answer deadlines produce separate deduplicated incidents. |
| A09 | Abandonment and return | Critical incident and human notice; recovery assignee accepts; original owner returns only with bilateral consent and supervision. |
| A10 | Missed supervisory conformity; backup offers | Work continues; any number of peer offers cannot close the alert; supervisor evidence or explicit human decision required. |
| A11 | Diagnostic result undefined, known error, no response | Never infer health; panel shows distinct statuses and human notice on known error/communication block. |
| A12 | Project policy precedence | Human rules immutable to ordinary agent amendments; technical changes are constrained and versioned. |

The tests will use Node's built-in test runner. The delivery report will link the actual results and distinguish implemented behavior from proposed integrations.

**Independent review amendment:** A10 replaced autonomous witness certification with advisory backup offers and human escalation. The revised acceptance case follows the second audit; the previous witness behavior is not part of the final delivery.
