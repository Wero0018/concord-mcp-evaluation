# Independent reference model

Run from the repository root with Node.js 22 or newer:

```bash
npm test
npm run demo
```

No dependency installation is needed for the prototype. The actual Concord experiments have separate requirements.

## What is demonstrated

The single illustrative [constitution](constitution.json) separates human-owned rules, agent-authored agreements, and protocols. The deterministic [coordinator](coordinator.mjs) applies a bounded subset of those rules:

- exclusive/collaborative scope, scoped release and explicit collaborator authorization;
- fixed-version bilateral requests, distinct expiry/rejection/stale outcomes, technical interface amendment and observation;
- communication acknowledgment and response deadlines, deduplicated incident alerts;
- abandonment recovery, supervised reinstatement, nonblocking missing-signature alerts and advisory backup offers with supervisor/human resolution;
- startup diagnostic statuses and human notification events;
- mandatory preplanned self-audit and independent review of the same delivery revision.

The demo executes a small API fixture, reproduces the email/correo mismatch, changes the shared agreement after both affected parties sign, rejects an unaudited delivery and closes only after the expected results are checked. See [acceptance plan](../tests/acceptance-plan.md) and [actual results](../tests/results.md).

## Explicit limitations

This is a **single-process in-memory reference model**, not an upstream modification or production orchestrator. It uses a deterministic clock, simulated identities and attestations, injected diagnostic results and local notification events. It reads the initial constitution from a canonical JSON file; amendments update a single in-memory version, not a durable on-disk record. It does not implement authentication, actual network delivery, real provider adapters, an external CI trust chain, database transactions across concurrent processes, or a generalized rule editor. Scope checks use exact paths in this model, not Concord's more sophisticated overlap logic. The illustrative timings are not prescribed human-selected values. A real integration must use a suitable trust boundary where adversarial identities matter, durable versioned transactions, actual delivery receipts, verified evidence and real human-approved policy. Never treat test success for these simulated scenarios as proof of production resilience.

The governing principle is to isolate a problem, define the success case before work, correct and iterate on failed checks, and close only when the applicable outcome is verified.

**Independent-review refinement:** the model does not claim security against processes sharing an OS user. Two backup offers cannot authorize or close a signature incident: only supervisor evidence or an explicit simulated human decision can do so. Tests exercise the boundary as a cooperative model, not as authentication enforcement.
