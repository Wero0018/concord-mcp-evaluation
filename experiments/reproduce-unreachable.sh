#!/usr/bin/env bash
set -euo pipefail
CONCORD_BIN="$(command -v "${CONCORD_BIN:-concord}")"
LAB="$(mktemp -d)"
mkdir -p "$LAB/home" "$LAB/repo/frontend" "$LAB/repo/backend" "$LAB/results"
export HOME="$LAB/home" CONCORD_TELEMETRY_DISABLED=1 DO_NOT_TRACK=1 CONCORD_NO_UPDATE_CHECK=1
cd "$LAB/repo"
git init -q
c(){ "$CONCORD_BIN" "$@"; }
c setup --no-global --no-adapters --no-mcp --no-auto-adapters > "$LAB/results/setup.txt"
c work start --agent shell:frontend --kind shell --task form --title "Registration UI" --files frontend/form.mjs > "$LAB/results/frontend.json"
c work start --agent shell:backend --kind shell --task api --title "Registration API" --files backend/api.mjs > "$LAB/results/backend.json"
c status > "$LAB/results/status.txt"
c work update --agent shell:frontend --kind shell --task form --type blocker --content 'Registration API contract conflict; request coordination.' > "$LAB/results/blocker.json"
set +e
printf '%s\n' '{"task_id":"form","agent_id":"shell:frontend","operation":"prompt","to_agent_id":"shell:backend","content":"Please coordinate the registration API contract.","idempotency_key":"incident-001"}' | c work update --json - > "$LAB/results/prompt.txt" 2>&1
code=$?
set -e
printf '%s\n' '{"task_id":"form","agent_id":"shell:frontend","operation":"prompt","to_agent_id":"shell:backend","content":"Please coordinate the registration API contract.","idempotency_key":"incident-001"}' | c work update --json - > "$LAB/results/retry.json"
c work inspect --agent shell:backend --task form > "$LAB/results/inspect.json"
printf '%s\n' '=== Presence and reachability ==='
grep -E 'shell:frontend|shell:backend' "$LAB/results/status.txt"
echo "Prompt exit code: $code"
cat "$LAB/results/prompt.txt"
node - "$LAB/results" <<'JS'
const fs=require('node:fs'),assert=require('node:assert/strict');
const d=process.argv[2],s=JSON.parse(fs.readFileSync(d+'/inspect.json','utf8'));
assert(JSON.stringify(s).includes('Registration API contract conflict'));
const message=JSON.parse(fs.readFileSync(d+'/prompt.txt','utf8'));
const retry=JSON.parse(fs.readFileSync(d+'/retry.json','utf8'));
assert.equal(message.delivery,'queued_pull');
assert.equal(message.receipt.delivered_at,null);
assert.equal(retry.message_id,message.message_id);
assert.equal(retry.idempotent_replay,true);
console.log('PASS: incident persisted; prompt queued (not delivered), repeated idempotency key replayed same message.');
JS
test "$code" -eq 0
echo "Evidence: $LAB/results"
