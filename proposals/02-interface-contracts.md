# P02 — Verifiable collaboration contracts

**Status:** motivation demonstrated in [E04](../experiments/04-interface-mismatch.md). Structured charter and its automated enforcement are proposed features, not implemented in Concord.

Two agents can work on different files while still producing incompatible results. For example, a frontend may submit an email field named `email` while a backend expects `correo`. There is no file overlap, but integration fails.

**Proposal:** agree on a small, versioned interface contract before parallel implementation: request/response schema, expected behavior and acceptance cases. Link it to the relevant tasks and use a contract test before marking shared work review-ready. Concord already records decisions and evidence; the proposed addition is structured, verifiable compatibility.

**Acceptance:** matching implementations pass the contract; a mismatch fails explicitly with an actionable message; both agents can refer to the agreed version; no trust in an agent's claim of test success alone.

## Extension from David — shared project governance

David proposes treating the set of agents as a small project organization with a common charter to which each agent must refer before beginning work.

1. **Human rules:** project objectives, constraints, security boundaries and explicit human decisions. Agents may not override these through their own agreements.
2. **Agent-authored technical agreements:** editable naming conventions, schemas, architecture decisions, acceptance criteria and interfaces. Agents propose and record them; the human may revise them, including choices as small as `email` versus `correo`.
3. **Execution responsibilities:** owners, scopes, availability, requests to collaborate and handoffs.

The charter is versioned; a change must clearly identify author, reason and affected tasks. Agents check the current version before starting and before handing off work. A human amendment takes precedence over agent-authored conventions and triggers review of affected tasks rather than silently rewriting completed history. The proposed contract checks provide a concrete way to validate technical agreements without permitting autonomous changes to human rules.

**Additional acceptance criteria:** a human-owned constraint cannot be overridden by an agent; an agreed technical convention is visible to all relevant agents; a human edit creates a new version and flags conflicting existing work; the owner and collaboration mode remain distinct from the charter.

### Methodologies and programming practices

The charter should support a deliberately selected delivery process (Scrum, Kanban or waterfall), architecture and design patterns, and human-defined engineering practices such as naming, linting, testing, security and review gates. Agents propose candidates, explain tradeoffs and execute the adopted process. Rules that can be automated should map to enforceable checks; others require an explicit review. Do not force a single methodology.

### Roles, planned collaboration and collective incident resolution

David proposes roles with focused responsibilities (e.g., frontend, backend, QA, coordination), while allowing planned collaboration and integration at explicit checkpoints. Agree on contracts before parallel work, integrate and test jointly, and retain ownership and evidence. The open-collaboration state in P01 must permit proactive joint work even without a problem.

An agent can separately raise an incident with evidence, impacted tasks, and participants. The affected agents propose and evaluate remedies; a responsible agent records the decision, follow-up owner and evidence of resolution. Escalate when human rules or important commitments would change. Avoid requiring unanimity for trivial choices. Concord already supports blockers, questions and decisions; the proposal is to make collective resolution an explicit workflow, distinct from planned collaboration.

## E05: receipt-aware coordination

For critical charter or integration decisions, distinguish persisted/queued, delivered and explicitly acknowledged latest version. The underlying reachability and receipt mechanisms are already present. Request acknowledgement only from affected participants at a planned gate, not unanimous acknowledgment for every ordinary update. Do not infer receipt from a successful queueing result.

### Canonical constitution: the golden rules in the town square

David clarified that the charter should be one unified, canonical project file at a stable location, visible to every authorized team member, and owned by the project rather than an individual agent. Like a shared constitution, each participant references the same current version: old copies are not authoritative. Only amendments following the agreed process take effect; human-owned rules retain priority and the human can review or modify agent conventions.

Concord's shared database can back version history, validation and task/event references without another independently editable charter copy. Preserve a single authoritative artifact, do not allow agents to arbitrarily move/delete or silently rewrite it. E06 confirms that Concord already has task-level decision supersession and boundaries for non-owner edits. The proposal extends that principle to a project-level file with common visibility and a distinct amendment process.

For bilateral amendments to a shared convention, see [P05: change management and follow-up](05-bilateral-change-protocol.md).

## Review refinement: proportional governance

Use a stable project charter as human-approved guidance, referencing verifiable code artifacts such as JSON schemas and integration tests. Local internal changes proceed under existing rules; shared interface changes require affected parties only; critical changes to objectives, security or permissions require human authorization. Avoid per-call or per-variable charter amendments. The local cooperative model cannot force a malicious process to honor a file; actual enforcement belongs in integration checks and trusted permissions.
