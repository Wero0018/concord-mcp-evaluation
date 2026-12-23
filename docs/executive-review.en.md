# Concord MCP — Technical evaluation and focused improvement

**David García García | Computer Systems Engineering | Concord MCP v0.29.1**

Concord already provides useful coordination primitives: file overlap warnings, versioned ownership, message receipts and review evidence. My evaluation asked a practical question: **can an agent distinguish a successful action from a successful result?** I isolated individual situations, defined the expected outcome and examined the persisted state, not merely the text returned to the agent.

## Three findings

| Finding | Observed behavior | Proposed action |
| --- | --- | --- |
| Expired assignment/handoff | Accepting an expired request retained the previous owner, but returned success. This reproduces community issue [#545](https://github.com/Get-Concord-AI/concord-mcp/issues/545). | Expose the actual acceptance outcome without undoing the expiry transaction. **Implemented candidate patch.** |
| Integration without file overlap | Separate frontend and backend scopes did not conflict, yet their independent `email`/`correo` contract failed. This fixture demonstrates a coordination need, not a Concord overlap defect. | Agree on a versioned interface contract in code and validate it before acceptance. |
| Reported versus verified evidence | Concord rejected a measured result without provenance but accepted a contradictory agent self-report as review-ready. Review-ready is not proof of correctness. | Require a concise self-audit for every code delivery and independently verify required checks against the exact code revision. |

## One correction, demonstrated

I proposed an explicit result for expiration: differentiating the legitimate negotiation outcome from an infrastructure failure. The candidate patch uses the recorded lifecycle transition to return `acceptance_status: expired`, a clear message identifying the current owner and a failed acceptance tool status. The expiry itself remains committed; a valid acceptance still reports success. The published CLI returned 0 before the patch and the rebuilt CLI returned 1 afterward for both expired paths, with the same original owner and audit event. **Four target assertions failed before the change; 44 relevant tests pass after it.** TypeScript build succeeded. The broader suite has the same 64 failing test names in both pristine and patched runs, including environment-related failures; not every failure was diagnosed. This is not a full-suite pass.

[Patch and commands](../patches/README.md) · [Reproducible experiments](../experiments/) · [Reference prototype and limitations](../prototype/README.md)

## My product perspective

A team of agents should operate like a small development company: explicit scopes, shared rules, accountability and purposeful collaboration. A traffic-light-style availability indicator makes ownership easy to understand; an authoritative project charter keeps agents aligned like a shared constitution, without asking everyone to approve every local edit. Local, shared and critical changes follow proportionate procedures. The same principle applies to incident priority, receipt versus response, abandoned work and evidence of completion. I would keep the rules lightweight, use existing Concord primitives, and make critical recovery a human-authorized decision where identity or evidence is uncertain.

The extended proposals and executable reference model are **future design exploration**, not a production integration or a security boundary. They use cooperative simulated agents; they do not guarantee resistance to malicious processes sharing the same operating-system account. Backup agents may offer evidence and assistance, but cannot independently certify an incident as resolved. The next step is to verify the benefits of these improvements before adding complexity.

**Method and attribution:** I developed the human analogies, goals and criteria and used AI assistance to implement, reproduce, document and critically review the evaluation. I welcome a technical discussion of the specific findings and candidate patch.
