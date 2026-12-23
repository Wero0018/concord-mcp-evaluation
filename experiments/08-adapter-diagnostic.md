# E08 — An inconclusive adapter check is indistinguishable from a healthy check

**Status:** reproduced at the function boundary in Concord MCP 0.29.1. The actual exported `startBackgroundAdapterCheck` function was invoked with a controlled injected runner. No live model, real adapter installation or actual child-process timeout was tested.

```bash
CONCORD_PACKAGE=/path/to/node_modules/@concord-ai/concord-mcp node experiments/reproduce-adapter-diagnostic.mjs
```

| Injected diagnostic outcome | Actual notice |
| --- | --- |
| healthy | No notice |
| undefined (inconclusive) | No notice |
| rejected diagnostic promise | No notice |
| needs_install | Explicit adapter warning |
| repair_failed | Explicit repair warning |

Source review of `dist/adapter-check.js` shows that `runEnsureCommand` returns undefined if the CLI file is missing, the child process fails (including timeout), or the output cannot be parsed/validated. The injected runner tests the consumer's handling of those result shapes, not the actual child process failure cases.

**Strength:** adapter verification is asynchronous and best-effort; a failure does not block the server, and known installation/repair problems already produce useful warnings.

**Opportunity:** preserve the nonblocking design but distinguish "verified healthy", "check pending", "check inconclusive" and known adapter problems. A failed check does not demonstrate that the adapter itself is broken or that messages cannot reach the agent. Record the diagnostic cause if known, schedule a bounded retry and raise an incident if the policy-defined threshold is reached. Escalate critical impact to the human without reporting a false diagnosis.
