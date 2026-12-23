# P03 — Explicit expired-handoff result

**Trigger:** [E03](../experiments/03-expired-handoff.md), reproduced upstream issue #545. A [candidate source patch](../patches/README.md) has been implemented and tested in an isolated v0.29.1 checkout; not submitted or merged upstream. The broader governance extension remains proposed.

**Existing behavior:** the system expires the offer and preserves the original owner. The public accept command can still exit successfully.

**Proposed change:** preserve the expiration and audit transaction, then report a clear failed-acceptance outcome at the MCP/CLI boundary. The response should identify that the offer expired and that the recipient did not become the owner. Avoid rolling back the correct expiry merely to return an error.

**Acceptance criteria:**
- Acceptance before expiry succeeds and transfers ownership.
- Acceptance after expiry does not transfer ownership and the caller receives an actionable failure.
- The expiry event is persisted exactly once with current version and owner.
- A stale version is still rejected, and the ordinary handoff flow remains unchanged.

## David's extension: bilateral agreement and verifiable confirmation

A handoff resembles a bilateral agreement: both the sender and recipient must consent to the same terms, version and deadline. The original owner remains accountable until confirmation; a refusal, withdrawal or expiration is a normal negotiation outcome, not necessarily a technical failure. A persistence failure is a different result.

Distinguish the negotiation outcome from the operation outcome. A valid offer or refusal may be recorded successfully without transferring responsibility. Only a persisted and verified ownership transition yields a confirmed transfer result. Return a distinct outcome such as `handoff_expired` for an expired acceptance attempt; make the unchanged owner clear.

Inspired by the shared-record principle of Bitcoin, David suggests publishing an ownership-change event to relevant participants only after the transaction commits. The existing append-only ownership history provides a foundation. Use a shared, versioned event record with old/new owner, task, confirmed version, and unique event identity; consumers can recover missed events and process them idempotently. No blockchain implementation is required.

**Acceptance extensions:** no unilateral transfer; changed terms invalidate obsolete consent; an expired, refused or withdrawn request emits no ownership-transfer confirmation; valid bilateral consent commits exactly once; relevant offline participants can catch up on recorded changes.

## Exception: recovering abandoned work (E07)

[Experiment E07](../experiments/07-abandoned-task.md) shows that Concord already distinguishes forced reassignment from recipient acceptance. Define an explicitly authorized recovery path in the shared charter for unavailable owners; never pretend an absent owner consented. Preserve the separate audit events, require the recipient to accept, notify the team, and require a returning agent to reconcile ownership before writing. Human authorization or a human-approved recovery rule should govern the exception.

### David's supervised reinstatement protocol

- The human sets the abandonment timeout in the canonical charter; agents may recommend a threshold based on urgency, complexity and dependencies. After the threshold is met under the communication policy, surface a **critical abandonment incident** on the common incident board, notify the project, and assign the recovery to an agent who explicitly accepts responsibility.
- If the original owner returns, they must request reinstatement; they cannot reclaim the task unilaterally. The original and recovering agents consent to the same terms and version. Once transferred, the recovering agent becomes a continuing supervisor of the reinstated work.
- Agree on check-in intervals, progress milestones and evidence. The supervisor signs conformity with each required milestone based on evidence. Record approvals, deviations and subsequent observations in the shared history.
- **Productivity-first escalation:** if a milestone approval is missing at its deadline, flag a linked incident on the board. Work within the authorized scope continues while the supervisor monitors progress and the team resolves the missing validation. Distinguish ongoing implementation from validated progress; do not treat a missing signature as approval, or close supervised reinstatement prematurely. Human and safety-critical blocking rules still apply.
- Define the end of supervision in the charter and reinstatement terms: close only after the agreed verified milestones and required conformities, with outstanding linked incidents resolved. Publish ownership and supervisory changes to the whole team.

**Proposed acceptance tests:** threshold configured by human triggers one critical incident; the recovery assignee accepts; original owner cannot seize recovered work; bilateral reinstatement activates the supervisor; a late or missing milestone signature triggers a nonblocking incident and ongoing monitoring; the advance remains unvalidated until signed; resolution and verified milestones allow supervised reinstatement to close. These behaviors are proposed, not upstream test results.

### Review refinement: advisory backups, not substitute authority

David's original idea was to have witnesses commit to continuity. After adversarial review, preserve the useful intent without claiming independent identities in a local shared-account environment. Other agents may offer evidence and volunteer as backup collaborators; no number of agent attestations automatically clears a critical missing-conformity or abandonment incident. If the supervisor cannot verify progress, escalate to the human, who can decide the recovery path based on actual evidence under the charter. Work within authorized scope continues and one primary owner remains accountable.

**Acceptance:** multiple offers do not close the alert; a supervisor's verified evidence or explicit human decision resolves it; candidate backups are recorded but do not acquire ownership without a versioned recovery or collaboration procedure. The reference model is cooperative and simulated, not an authentication boundary.

### Human escalation for critical alerts

Abandonment, repeated abandonment, missing required reinstatement approval and associated critical incidents must be reported to the human as well as the team incident board. Include the task, cause, current responsibility, evidence, recovery plan and status; send meaningful updates when responsibility changes, backup agents offer evidence, recurrence occurs or the incident resolves. Escalation informs the human without automatically stopping authorized work; request a human decision when the charter requires one. Deduplicate notices by durable incident/event ID and retain notification history.
