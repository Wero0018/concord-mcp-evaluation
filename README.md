# Concord MCP — Technical evaluation

**Technical evaluation, candidate patch, and executable reference model.** An independent evaluation of [Concord MCP](https://github.com/Get-Concord-AI/concord-mcp), release 0.29.1, prepared for discussion with the Concord AI team.

The purpose is to connect findings from reproducible experiments with practical, testable improvements. The prototype is separate from the upstream project. The candidate patch applies to an isolated checkout; nothing has been merged or submitted to the upstream repository.

## Run the reference prototype

Requires Node.js 22+; no dependencies or real agent sessions required.

```bash
npm test
npm run demo
```

12 acceptance tests for the revised cooperative model passed. The real upstream candidate patch passed 44 focused tests and the CLI comparison; see the patch evidence. See [self-audit and actual results](tests/results.md), [implementation and limitations](prototype/README.md).

## Start here

- [Executive evaluation (English)](docs/executive-review.en.md)
- [Executive evaluation (Spanish)](docs/executive-review.es.md)
- [Candidate source patch for issue #545, actual upstream tests and CLI verification](patches/README.md)

- [Technical analysis (English summary, draft)](docs/technical-analysis.md)
- [Full technical analysis and future-work annex (Spanish)](docs/technical-analysis.es.md)
- [Design rationale](docs/design-rationale.md)
- [Experiment 01: scope and overlap](experiments/01-scope-and-overlap.md)
- [Experiment 02: ownership handoff and versioning](experiments/02-handoff-and-versioning.md)
- [Experiment 03: expired handoff](experiments/03-expired-handoff.md)
- [Experiment 04: integration mismatch without file overlap](experiments/04-interface-mismatch.md)
- [Experiment 05: message reachability and acknowledgment](experiments/05-message-reachability.md)
- [Experiment 06: decision history and authority](experiments/06-decision-history.md)
- [Experiment 07: recovery of abandoned work](experiments/07-abandoned-task.md)
- [Experiment 08: adapter diagnostic ambiguity](experiments/08-adapter-diagnostic.md)
- [Experiment 09: review evidence](experiments/09-review-evidence.md)
- [Proposal 01: file availability](proposals/01-file-availability.md)
- [Proposal 02: interface collaboration contracts](proposals/02-interface-contracts.md)

- [Proposal 03: expired-handoff response](proposals/03-expired-handoff-result.md)

- [Proposal 04: communication commitments](proposals/04-communication-commitments.md)
- [Proposal 05: bilateral change protocol](proposals/05-bilateral-change-protocol.md)
- [Proposal 06: connection diagnostics](proposals/06-connection-diagnostics.md)
- [Proposal 07: mandatory self-audit](proposals/07-mandatory-self-audit.md)
- [Prototype charter (illustrative)](prototype/constitution.json)

Each proposal follows: **experiment → finding → current behavior → proposed change → how it would work → acceptance criteria**.

E01–E07 and E09 use Concord's actual CLI with simulated agent identities; E08 exercises an exported function with a controlled diagnostic runner. None runs two live language-model sessions. This distinction matters when interpreting results.

## Reproducing the upstream experiments

In a disposable installation, install the version under evaluation with `npm install --prefix "$LAB" @concord-ai/concord-mcp@0.29.1`, set `CONCORD_BIN="$LAB/node_modules/.bin/concord"` and `CONCORD_PACKAGE="$LAB/node_modules/@concord-ai/concord-mcp"`, then run the scripts listed in the experiment pages. Use a dedicated absolute `LAB` directory; the scripts create isolated repositories and HOME directories.
