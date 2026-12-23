# E02 — Ownership handoff and versioning

**Status:** reproduced using Concord MCP 0.29.1 and two simulated CLI identities.

| Step | Observed |
| --- | --- |
| Backend claims API task | Backend owns it, version 1 |
| Backend offers handoff to reviewer | Version 2, status handoff_offered, Backend remains owner |
| Reviewer accepts with stale version 1 | Rejected; unchanged owner and version 2 |
| Reviewer accepts with current version 2 | Version 3, reviewer owns task, status active |
| Inspect accepted task | Handoff retains changed files, test command, next steps and two ownership events |

```bash
bash experiments/reproduce-handoff.sh
```

**Strength:** explicit acceptance, version checks and evidence preservation support accountability in a multi-agent team.
