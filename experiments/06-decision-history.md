# E06 — Decision history and task-scoped authority

**Status:** reproduced using Concord MCP 0.29.1 and simulated shell identities.

Backend records a decision on its API task, `EMAIL_V1`. Frontend records an allowed finding on that task. Frontend's attempt to replace the Backend decision is rejected because Frontend is not the owner; an attempt to supersede that decision from its own separate task is also rejected. Backend then records `CORREO_V2`, superseding the earlier decision with a reason. The ordinary inspection view presents the new decision and the finding; an inspection with `include_superseded: true` retains both old and new decisions.

```bash
bash experiments/reproduce-decision-history.sh
```

**Strength:** Concord already implements task-specific decision ownership, collaboration through findings/questions, replacement history and filtering of obsolete decisions. Our proposed charter should build on these principles, not claim they are absent.

**Opportunity:** project-wide canonical rules and shared technical agreements need a distinct scope and amendment procedure independent of one agent's task ownership. A common constitution document can be read and version-checked by all authorized project participants.
