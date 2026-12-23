# P05 — Bilateral change management and follow-up

**Status:** design proposal, not implemented or tested against upstream. Motivated by [E04](../experiments/04-interface-mismatch.md) (integration mismatch), [E06](../experiments/06-decision-history.md) (task-scoped authority), and [E02](../experiments/02-handoff-and-versioning.md)/[E03](../experiments/03-expired-handoff.md) (versioned consent and expiry).

Concord already records task-scoped decisions and ownership handoffs with history. The proposed addition is a formal lifecycle for amendments to *shared technical agreements* in the project's canonical charter. For example, Frontend and Backend must agree before changing the common request field from `email` to `correo`. No agent owns the canonical charter, and human-owned rules cannot be overridden by agent consent.

## Request and state model

Each request records an immutable request ID and revision, the current charter version, proposed change and reason, affected roles and tasks, required approvers, consent deadline, observation period, and acceptance checks. A confirmation is an explicit approval by the actual actor, bound to the exact revision. The cooperative reference model uses simulated identifiers and must not be represented as authentication or protection against a malicious local process. Stronger identity guarantees remain future work and require a real trust boundary; uncertain authority escalates to the human.

| State | Meaning and permitted transition |
| --- | --- |
| `pending_consent` | Request registered; old charter still governs. Both affected parties must approve before the deadline. |
| `rejected`, `withdrawn`, `expired`, `superseded` | No change. Retain the record and reason; a revised request needs fresh consent. |
| `approved` | Affected parties approved the same revision; this alone does not change the charter. |
| `observing` | Apply and verify the change; in production, commit the new charter version and durable change event. The group can inspect the event even if offline at publication. Start the configured observation window. |
| `incident_open` | Record a specific issue linked to the change and assign affected agents to resolve it. |
| `closed` | Observation window elapsed, required checks passed, and all linked incidents resolved with evidence. |

Technical failures are separate from negotiation results: a failed write must not report a successful change. If the base charter version changed while consent was being collected, invalidate the stale request and obtain fresh consent. If the deadline has expired, do not apply. All authorized agents can read the same canonical document, and the project records old/new versions, both approvals, outcome and event ID.

## Implementation approach

- A project-level policy layer validates shared changes, affected participants, revision and deadline. Local changes under existing policy do not need this process; critical human-rule changes require the human. Unaffected observers receive the confirmed event; they do not have veto power over every bilateral agreement. If more than two parties must consent or a human rule is involved, the charter determines required approvals.
- Use a version-checked commit and recoverable journal to keep the canonical file and audit/event records consistent. Do not announce a new version until the commit is verified; retries must not create duplicate changes or events.
- Notify the entire project of the confirmed change, while requiring explicit acknowledgment only at relevant dependency gates (see P04). Participants missing the notification can catch up from the shared event record.
- An observation window starts after the change is committed. Run agreed contract/integration checks. Track linked incidents until resolved; a new amendment or rollback must follow the applicable approval procedure, not erase history. For security-critical failures, the charter may define a human-authorized emergency recovery path.

## Acceptance cases for the prototype

| Case | Expected result |
| --- | --- |
| Only Frontend signs | Pending; old contract in force; no confirmed event. |
| Backend rejects or deadline expires | No charter change; final negotiation outcome recorded. |
| Proposed terms or base charter version changes | Old approvals invalid; no stale change applied. |
| Both sign and commit succeeds | One new canonical version, one durable event, observation opens. |
| Persistence fails or same request is retried | No false success; recovery or idempotent replay; no duplicate events. |
| QA discovers a regression during observation | Linked incident opens; closure blocked until verified resolution. |
| Observation ends with all checks passing and no unresolved incidents | Change closes; approval/event/validation history remains available. |

**Scope boundary:** a first demonstration can use simulated identities, a single project charter and deterministic deadlines. It does not need a full workflow orchestration engine; tests should distinguish the proposed behavior from the observed upstream CLI behavior.
