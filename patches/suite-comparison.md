# Full-suite comparison (same isolated source checkout and environment)

Upstream v0.29.1 commit 41a99c11d47d45ac08d83bb14386f745f3411c82, Node v24.24.0, pnpm v10.33.0 with frozen lockfile. The baseline used unmodified tracked source and test files; the patched run restored the candidate source and tests and rebuilt. No upstream data or branches were modified.

| Run | Passed | Failed | Skipped | Total |
| --- | ---: | ---: | ---: | ---: |
| Unmodified | 1788 | 64 | 1 | 1853 |
| Candidate patch | 1791 | 64 | 1 | 1856 |

The failing test-name sets are identical (64 each; zero new failures). The three additional passing tests are the expired assignment, expired handoff and expired unowned assignment expectations; the existing valid acceptance test also gained an assertion. The full suite is **not green**. Environment limitations include prohibited Unix-domain socket listeners (EPERM) and ancestor workspace store state in the sandbox; not all individual unrelated failures were diagnosed. The four directly affected test files passed all 44 tests, the TypeScript build/typecheck succeeded, and the real CLI check passed both baseline and patched paths.

Command: pnpm exec vitest run (with telemetry and update checks disabled). The isolated verification script in this directory verifies the actual acceptance CLI behavior and persisted expiry.

## Identical failing test names (baseline and patch)

-  test/cli/cli-core.test.ts > CLI workspace selection > configures an explicit --repo from any launch directory
-  test/cli/cli-core.test.ts > CLI workspace selection > selects the MCP workspace id through --workspace
-  test/cli/cli-core.test.ts > CLI workspace selection > uses the same CONCORD_REPO_ROOT override as MCP resolution
-  test/cli/cline-hooks.test.ts > runClineHook end to end > derives the cline identity from task_id and resolves the payload workspace
-  test/cli/cline-hooks.test.ts > runClineHook end to end > honours CONCORD_AGENT_ID over the task-derived identity
-  test/cli/doctor-sessions.test.ts > doctor session health > does not create a workspace while inspecting an unused project
-  test/cli/gemini-monitor-hook.test.ts > Gemini BeforeAgent listener recovery > does not nudge outside a workspace or inside a subagent
-  test/cli/hermes-hooks.test.ts > runHermesHook > works in the session's recorded project, not the directory Hermes runs hooks from
-  test/cli/hook.test.ts > decidePreToolUse > checks edits in a linked worktree using the shared root claim
-  test/cli/hook.test.ts > decidePreToolUse > checks new files addressed through a symlink to the selected checkout
-  test/cli/inbox.test.ts > observeInboxHook > exits clean and silent with an empty payload outside a workspace
-  test/cli/inbox.test.ts > observeInboxHook > never fails the hook when the SessionEnd identity cannot resolve
-  test/cli/junie-hooks.test.ts > runJunieHook > pins the workspace to the payload project_path over an inherited CLAUDE_PROJECT_DIR
-  test/cli/kiro-hooks.test.ts > runKiroHook > uses the payload's workspace over an inherited CLAUDE_PROJECT_DIR
-  test/cli/opencode-adapter.test.ts > startOpencodeHost > hosts in the workspace of the directory it is given, not the launcher’s
-  test/cli/vibe-hooks.test.ts > runVibeHook > does nothing in a directory that has no Concord workspace
-  test/cli/vibe-hooks.test.ts > runVibeHook > gives subagent payloads no context and registers no agent
-  test/cli/work.test.ts > concord work > a hanging update check does not fail the command
-  test/cli/work.test.ts > concord work > acts as --agent over an agent_id in the JSON and registers only that agent
-  test/cli/work.test.ts > concord work > exits 1 with an error object for non-object JSON and a stale version
-  test/cli/work.test.ts > concord work > fails with the unresolved-identity message when no agent is named
-  test/cli/work.test.ts > concord work > lets flags replace JSON fields, including --expected-version
-  test/cli/work.test.ts > concord work > omits the update notice when CI is set
-  test/cli/work.test.ts > concord work > omits the update notice when CONCORD_NO_UPDATE_CHECK=1
-  test/cli/work.test.ts > concord work > omits the update notice when the cached release is not newer
-  test/cli/work.test.ts > concord work > prints update_available when the daily cache has a newer release
-  test/cli/work.test.ts > concord work > reads JSON from stdin and from a UTF-8 file with a byte-order mark
-  test/cli/work.test.ts > concord work > records a work telemetry event for a success and a failure without the request text
-  test/cli/work.test.ts > concord work > refuses a JSON agent_id that disagrees with the session whatever the JSON kind
-  test/cli/work.test.ts > concord work > refuses a JSON agent_id when --kind filters out the visible session
-  test/cli/work.test.ts > concord work > refuses an --agent that disagrees with the visible session
-  test/cli/work.test.ts > concord work > reports an overlapping claim on the same file
-  test/cli/work.test.ts > concord work > runs start, inspect, update, and finish against the store and writes artifacts
-  test/cli/work.test.ts > concord work > shares one store with an MCP server held open on the same repository
-  test/cli/work.test.ts > concord work > takes the agent from CONCORD_AGENT_ID and start kind from CONCORD_AGENT_KIND
-  test/cli/work.test.ts > concord work > uses one kind for the start arguments and the registered agent
-  test/relay/address.test.ts > relayAddress > falls back to /tmp when an inherited temp directory makes the socket path too long
-  test/relay/address.test.ts > relayAddress > keeps a socket path exactly at the platform limit where it is, and listens on it
-  test/relay/address.test.ts > relayAddress > uses a private directory under the temp directory
-  test/relay/relay.test.ts > local IPC relay > does not inject the same message twice when a delivery is retried
-  test/relay/relay.test.ts > local IPC relay > does not inject the same message twice when deliveries arrive concurrently
-  test/relay/relay.test.ts > local IPC relay > enforces the delivery cache limit without evicting pending deliveries
-  test/relay/relay.test.ts > local IPC relay > injects an idle recipient and records the provider receipt
-  test/relay/relay.test.ts > local IPC relay > injects the stored message and rejects a frame with no pending row
-  test/relay/relay.test.ts > local IPC relay > keeps a message queued when immediate delivery fails but pull is available
-  test/relay/relay.test.ts > local IPC relay > keeps push routing when a lifecycle hook refreshes the pull fallback
-  test/relay/relay.test.ts > local IPC relay > preserves multibyte relay responses split across socket chunks
-  test/relay/relay.test.ts > local IPC relay > preserves multibyte request content when a frame spans socket writes
-  test/relay/relay.test.ts > local IPC relay > refuses a duplicate host without unlinking the live relay
-  test/tools/get-work-state.test.ts > work-state MCP surface (end-to-end via in-memory transport) > returns an MCP tool error for an invalid workspace selector
-  test/tools/get-work-state.test.ts > work-state MCP surface (end-to-end via in-memory transport) > selects already-opened repositories without exposing a join tool
-  test/workspaces/client-roots.test.ts > joinClientRoot > joins the client's first folder when the server started elsewhere
-  test/workspaces/client-roots.test.ts > joinClientRoot > keeps a live delivery in the workspace it started in when the folder joins meanwhile
-  test/workspaces/client-roots.test.ts > joinClientRoot > keeps a workspace a tool named while the roots answer was on its way
-  test/workspaces/client-roots.test.ts > joinClientRoot > keeps the working directory for a client without roots
-  test/workspaces/manager.test.ts > WorkspaceManager > can start outside a repository and explicitly join one later
-  test/workspaces/manager.test.ts > WorkspaceManager > joins and switches between repositories in one process
-  test/workspaces/manager.test.ts > WorkspaceManager > opens a workspace only once when it is selected repeatedly
-  test/workspaces/manager.test.ts > WorkspaceManager > opens no further store once its machine is linked, keeping the ones it has
-  test/workspaces/manager.test.ts > WorkspaceManager > rejects malformed workspace ids
-  test/workspaces/manager.test.ts > WorkspaceManager > rejects roots outside an explicit allowlist
-  test/workspaces/manager.test.ts > WorkspaceManager > scopes root claim overlaps to the currently selected workspace
-  test/workspaces/store.test.ts > nested repository stores > uses an explicitly selected parent store for a nested checkout
-  test/workspaces/store.test.ts > resolveStore > keeps today's repository store while global mode is off
