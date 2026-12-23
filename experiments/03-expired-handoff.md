# E03 — Expired handoff acceptance

**Status:** reproduced using Concord MCP 0.29.1. This is a previously reported issue ([upstream #545](https://github.com/Get-Concord-AI/concord-mcp/issues/545)), not a novel bug claim.

An agent offers a handoff with a one-second expiration. The reviewer waits two seconds and tries to accept using the correct expected task version.

**Observed excerpt:**

```text
Accept command exit code: 0
action: accept
status: active
agent_id: shell:backend
delivery_status: expired
```

The persisted owner remains the original Backend agent; the handoff is marked expired. The outer CLI command nonetheless returns exit code 0. The expiration logic preserves ownership correctly, but a client that interprets only command success may wrongly assume it now owns the task.

```bash
bash experiments/reproduce-expiry.sh
```

The reproduction retains the full output and asserts that an expired handoff does not transfer ownership; it reports the observed command exit code rather than assuming every later release has the same bug.
