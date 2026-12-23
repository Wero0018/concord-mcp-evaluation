# E07 — Recovery of abandoned work

**Status:** reproduced using Concord MCP 0.29.1, CLI and simulated shell identities. The test intentionally ages only the original agent's timestamps in a disposable database to simulate 31 minutes without activity. It does not wait 31 minutes or simulate a real model crash. No task fields are changed by the fixture.

```bash
bash experiments/reproduce-abandoned-task.sh
```

| Step | Actual result |
| --- | --- |
| Backup requests forced reassignment while Backend is present | Rejected; Backend, active, version 1. |
| Simulate 31 minutes without Backend activity; retry | Accepted as an assignment: Backend remains current owner; Backup is intended recipient, version 2. |
| Backup accepts version 2 | Backup becomes active owner, version 3. |
| Inspect history | Separate `force_reassign` and `accept` events; reason for recovery and versions retained. |

**Strength:** Concord supports recovery without consent from an unavailable original agent for unfinished claimed work that has no human owner. It does not immediately transfer ownership: the new assignee must accept the assignment. The source checks liveness and changes ownership state in an immediate transaction. The source also provides a distinct human-supervisor authority path; that path has not been exercised in this experiment.

**Design implication:** distinguish ordinary bilateral transfers from exceptional recovery. Do not represent a forced recovery as the old agent's signature. The charter should specify when the exceptional procedure is authorized, who can initiate it, what evidence of inactivity is required, escalation rules, and the recipient's acceptance. Publish the verified event and preserve the original owner's history. If the old agent returns, it must reconcile the current ownership/version before resuming writes. A disconnected agent is not necessarily abandoned; use a reasonable timeout and communication/incident workflow rather than assuming absence.

The proposed recovery process extends existing mechanics; it is not a claim that Concord has no protection or lacks an audit trail.
