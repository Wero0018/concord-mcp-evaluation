# P04 — Communication commitments and escalation

**Trigger:** [E05](../experiments/05-message-reachability.md).

David proposes separate deadlines for meaningful requests:
1. Receipt acknowledgment: the intended participant explicitly accepts responsibility to review the message.
2. Formal response: the participant responds with a decision, solution, reasoned result, or blocker.

Transport delivery and reading are not themselves formal acceptance. A critical communication that exceeds an applicable deadline should create a single linked communication incident per unmet stage. The charter specifies reasonable deadlines based on urgency, complexity and whether a response was requested; receivers can request an extension or report blockers.

The existing Concord receipts and idempotency mechanisms are the foundation. A time-bounded acknowledgment is an additional project-level agreement, not a duplicate delivery system. The proposed incident is resolved only after an appropriate response or an explicit rescheduling decision.

**Acceptance:** queued messages are not counted as delivered; acknowledgment is not counted as an answer; missed deadlines raise the correct incident without duplicates; routine announcements need not require responses.

**Review refinement:** apply deadlines only to explicit commitments. Label incidents as resolved (green, evidence retained), pending noncritical (yellow, authorized work continues) or critical (red, notify the human). Aggregate repeat events; block only affected operations when justified.
