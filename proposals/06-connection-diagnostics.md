# P06 — Lightweight connection and adapter diagnostics

**Trigger:** [E05](../experiments/05-message-reachability.md) and [E08](../experiments/08-adapter-diagnostic.md). Proposed, not implemented.

David suggests a compact, ping-style connection panel: attempt a check and list the agents with successful, failed or missing responses. The point is to show operational status without turning every routine infrastructure check into a project incident. Use existing adapter verification and presence/reachability mechanisms; a literal ICMP ping is unnecessary.

## Suggested status vocabulary

| Status | Meaning |
| --- | --- |
| Checking | Verification in progress. |
| OK | Positive verification, not inferred from silence. |
| Error | A specific issue was identified. |
| No response | A reachability request timed out. |
| Unverified | The diagnostic itself failed or returned an inconclusive result. |

Show adapter health and agent reachability in separate columns: a correctly installed adapter does not prove a recipient is reachable. Record the last check, reason and latency when measurable. Avoid claiming abandonment after one missed response.

Show the panel to the human at the start of every work session. Run checks on startup, on demand or at a reasonable configured interval. Immediately notify the human of any known error or condition preventing agent communication, with the affected agent, status, known cause and suggested recovery. Retry transient issues with limits; additionally escalate persistent or critical failures to the incident board according to the canonical charter. Do not block unrelated authorized work.

**Acceptance cases:** healthy checks produce OK; a failed diagnostic does not; known adapter faults are reported separately; a missing response does not imply a broken adapter; successful retry updates current status; incident creation and critical alerts are deduplicated; each work-session startup displays the panel; known errors and communication-blocking conditions notify the human.

**Review refinement:** prefer a lightweight session summary reusing doctor/adapters status and existing reachability data, rather than introducing a second diagnostic subsystem.
