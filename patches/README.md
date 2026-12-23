# Candidate patch: make expired acceptance unambiguous (#545)

**Base:** upstream [v0.29.1](https://github.com/Get-Concord-AI/concord-mcp/tree/v0.29.1), commit 41a99c11d47d45ac08d83bb14386f745f3411c82. The community issue [#545](https://github.com/Get-Concord-AI/concord-mcp/issues/545) already describes both paths and its author reports having a fix ready. This is an independent candidate correction for the evaluation, not a claim of discovery, authorship of the upstream issue, or a submitted PR.

## Why this patch

The lifecycle code correctly resolves an expired assignment or handoff, records the expiry and preserves the existing owner (or returns unowned work to proposed). The workflow response previously used the requested action alone to render the result, so it looked like an acceptance. A caller could interpret the successful process exit as permission to begin editing.

The patch reads the **committed ownership transition** rather than inferring success from a requested action or an active task. For `expire_assignment` or `expire_handoff`, it sets the structured acceptance status to `expired`, explicitly states the current owner and returns an MCP tool failure because the requested acceptance did not happen. This is a *normal domain outcome*, not a database fault. No exception is thrown inside the transaction and no expiry record is rolled back. For successful acceptances it reports `acceptance_status: accepted`; other actions retain the previous response.

Scope: this patch changes only the `transfer_work` response on v0.29.1. It does not modify `start_work`, the lifecycle transaction, concurrency or the underlying ownership protocol. Before any upstream PR, rebase onto the current upstream revision and repeat the tests. It was tested in local, unlinked workspaces; Cloud-linked machines route write operations through the remote proxy (`src/cloud/proxy.ts`), so the remote service is outside scope. The existing `recordTaskTransition` still logs the requested `accept` action when telemetry is enabled; distinguishing attempts from outcome in metrics is future work.

The CLI's existing MCP error handling now returns nonzero with an explanatory message. It does not expose the full structured payload for errors; the structured field is available through MCP, and CLI callers can inspect the task after failure. This is a small correction rather than a new ownership protocol.

## Reproduction

Clone the official tag in a disposable location, install with pinned pnpm and built-in native packages as required by the project's documentation, then apply the patch. Nothing is pushed upstream.

```bash
git clone --branch v0.29.1 --depth 1 https://github.com/Get-Concord-AI/concord-mcp.git
cd concord-mcp
pnpm install --frozen-lockfile
pnpm build
CONCORD_CLI="$PWD/dist/cli/index.js" EXPECT=legacy bash /absolute/path/to/patches/verify-expiry-cli.sh
git apply /absolute/path/to/patches/545-expired-accept.patch
pnpm build
pnpm exec vitest run test/tools/workflow.test.ts test/tools/task-lifecycle.test.ts test/tools/handoff-lifecycle.test.ts test/tools/workflow-expired-assignment.test.ts
CONCORD_CLI="$PWD/dist/cli/index.js" EXPECT=patched bash /absolute/path/to/patches/verify-expiry-cli.sh
```

The same commands work with scripts delivered here; use the repository checkout's absolute paths. The verification script creates its own isolated HOME and disposable repositories and tests both expired assignment and handoff through the real CLI.

## Acceptance evidence

- T01: expired assigned task: explicit expiry, old owner still present, version advances, expiry event persisted.
- T02: expired handoff: same guarantees, including `delivery_status: expired`.
- T03: unowned expired assignment: remains unowned/proposed, explicit expiry.
- T04: valid acceptance: still transfers responsibility, now reports accepted.
- Regression: lifecycle and workflow test suite, TypeScript build and CLI comparison.

Before patch: all four targeted MCP assertions failed. After patch: **44/44 tests** across the four relevant test files passed; TypeScript build succeeded. The CLI comparison reproduced exit 0 on both expired paths before the correction, exit 1 and retained owner/version/expiry afterward. This is actual code and test output, not a simulation of the upstream patch.

The broader upstream suite has environment-related failures (e.g. Unix socket restrictions and pre-existing parent workspace state) in the unmodified and patched checkout; see [suite comparison](suite-comparison.md). Do not claim full-suite success.

License for upstream source/context: [MIT](UPSTREAM-LICENSE). The patch is offered for review only.
