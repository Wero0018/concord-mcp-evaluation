# P01 — File availability and open collaboration

**Origin:** David's occupied/vacant door indicator analogy, extended with an occupied-but-open-to-help state.

**Evidence:** [E01](../experiments/01-scope-and-overlap.md) demonstrates that a claim detects a collision but does not enforce a universal edit lock.

**Proposal:** derive intuitive availability from the existing task ownership/scope model while adding the owner's explicit collaboration intent.

- Available: free for a new claim.
- Exclusive: one owner; others coordinate before editing.
- Open collaboration: the owner invites review, proposals or explicitly assigned subtasks.
- Collision warning: a separate exceptional condition, not consent to collaborate.

The first implementation should be a minimal prototype. Keep one accountable owner, preserve audit history, and do not permit simultaneous uncontrolled writes. Explore integration with existing exact-file checks rather than inventing a competing lock.

**Acceptance:** a viewer can identify owner, availability and permitted next action; collaboration does not imply unrestricted write access; existing overlap detection remains intact.

## Review refinement: collaboration conditions

The primary owner defines a bounded contribution (scope, expected output, deadline). The collaborator explicitly accepts. Materialize approved contributions as versioned subclaims or branch/patch-based collaboration; use serialized writes for the same scope. A visual state does not itself authorize arbitrary writes. Partial releases must advance the relevant version and preserve the remaining reservation and audit history.
