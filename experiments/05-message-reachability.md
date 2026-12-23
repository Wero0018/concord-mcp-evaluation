# E05 — Presence, reachability and message receipt

**Status:** reproduced with Concord MCP 0.29.1 and simulated shell identities without live receiver endpoints.

- Both agents appeared live/active in status but separately unreachable for live prompting.
- Frontend recorded a blocker on its task.
- A prompt to the registered Backend returned exit code 0 and a structured receipt with status sent, delivery queued_pull, and delivered_at/read_at null. The outlook explicitly said the message was queued for the next check-in; the reported deadline was 24 hours.
- Repeating the same payload and idempotency key returned the same message ID with idempotent_replay true.
- Backend could inspect the recorded blocker through the task record.

```bash
bash experiments/reproduce-unreachable.sh
```

**Interpretation:** presence, submission, delivery and acknowledgment are different facts. This experiment did not exercise a live receiver or establish that the queued message was subsequently delivered. It demonstrates successful queueing and idempotency, not an actual delivery.

**Design implication:** critical project events (e.g., ownership transfer or a human amendment affecting an active task) should distinguish persisted, delivered, and explicitly acknowledged. Ordinary updates need not block other work; a phase requiring acknowledgment should wait only for relevant affected agents or escalate under the agreed charter. Reuse message receipts and versioned decision state rather than introducing a duplicate communications layer.
