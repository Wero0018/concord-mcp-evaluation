# Technical analysis — draft

## Governing principle

David isolates each problem from the broader operation, determines its cause and defines the expected outcome and measurable success criteria before implementing a solution. He iterates on failed checks rather than treating a first implementation as completion. Close only after all applicable acceptance criteria are verified; otherwise record the remaining blockers and next corrective action. Optimize for verified outcomes, not volume of work.

## Existing strengths

Concord provides a shared task and communication layer across coding-agent clients. It records ownership and work state, detects overlap before editing, and supports versioned transitions and explicit handoffs.

## Observed behavior

- E01: declaring the same file produces a conflict warning; both task claims remain active.
- E01: the exact-file check returns exit code 1 on collision, making an optional pre-edit hook or CI gate possible.
- E01: repeating a claim for the same task accumulates the declared files rather than replacing the earlier scope.
- E01: the status dashboard can warn about the same directory even when the exact-file check succeeds.

- E02: ownership remains with sender until acceptance; stale versions are rejected; evidence and history persist.
- E03: expired handoff retains ownership but the accepting CLI command returns 0 (known upstream issue #545, reproduced).

- E04: separate frontend and backend files had zero overlaps, but their email/correo mismatch failed integration. A shared contract, persisted decisions and aligned implementation passed a contract test. This is an independent fixture, not proof of a defect in Concord.

- E05: a registered agent may appear active yet unreachable. A prompt was queued, not delivered; replaying its idempotency key did not duplicate it. Incident context could be inspected.

- E06: task owner can replace a decision; old versions remain available in history and are excluded from the current view. Other agents can record findings but not directly replace an owned task decision.

- E07: forced reassignment was rejected while the original holder was present; after simulating inactivity, it created an assignment which transferred ownership only on recipient acceptance. Both transitions are audited.

- E08: healthy and inconclusive background adapter checks produced no notice; known adapter issues emitted a notice. Reproduced by injecting runner results into the actual exported function, not by timing out a live harness.

- E09: a real syntax check failed; the CLI rejected a measured result without provenance but recorded the contradictory agent-supplied report with provenance and marked the task review-ready. Review-ready does not certify correctness.

## Improvement map

- P01: expose availability and collaboration intent per scope, with explicit ownership.
- P02: capture and validate small interface agreements between agents working in separate scopes.
- P03: explicit failed-acceptance result on expiration. Candidate source patch implemented and verified on v0.29.1; see patches/README.md.
- P04: separate receipt acknowledgment from formal response, with time-bounded incident escalation.
- P05: bilateral charter amendments, verified publication to the team, and a post-change observation/incident-resolution window.
- P07: mandatory self-audit from task planning to every formal code delivery, with no exceptions; distinguish declared and verified evidence (E09).
- Candidate: explicit scope narrowing without discarding task history.
- P06: compact ping-style connection/adapter health panel with explicit unknown and timeout states; function-level reproduction in E08, child-process failure tests pending.

## Prototype verification and limits

The independent in-memory reference model passed all 12 planned acceptance tests. The demo exercised a real local miniature interface fixture and mandatory self-audit. This reference model is not an integrated upstream feature: production authorization, concurrency, persistence, real model sessions, real adapters, message delivery and CI provenance verification remain future work. The independent #545 source patch is separate. See [results](../tests/results.md) and [limitations](../prototype/README.md).
