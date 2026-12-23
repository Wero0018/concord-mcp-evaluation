# E09 — Reported versus independently verified review evidence

**Status:** reproduced with Concord MCP 0.29.1 CLI and a simulated identity in a disposable Git repository.

```bash
bash experiments/reproduce-review-evidence.sh
```

A deliberately invalid JavaScript fixture failed a real `node --check src/api.mjs` command (exit code 1). The simulated owner then submitted a deliberately contradictory measured result, marked as an agent self-report (not a CI run).

| Check | Result |
| --- | --- |
| Independently run the syntax check | Exit 1; invalid fixture. |
| Submit a measured outcome without provenance | Rejected, exit 1. |
| Submit the same contradictory self-report with explicit source/provenance | Accepted; task becomes `review_ready`, version 2. |
| Inspect the task | The command, `source: agent`, `integration: passed` and self-report provenance are retained. |

**Strength:** structured reported outcomes specify their source, require provenance, and preserve review evidence. Ready for review does not mean the work is approved or verified, and this behavior is not necessarily a bug. Concord is a coordination layer, not a CI engine.

**Opportunity:** make the distinction between reported and independently verified evidence visible; apply the charter's acceptance rules to required proofs, e.g. an actual local or CI execution result linked to the exact code revision. Distinguish verification pending, failed and passed. Use an independent reviewer, tests or CI for acceptance rather than interpreting an agent's report as verification. A review submission can still be accepted while verification is pending, but a required acceptance gate must not be satisfied by self-attestation alone.
