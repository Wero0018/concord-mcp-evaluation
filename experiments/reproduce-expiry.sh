#!/usr/bin/env bash
set -euo pipefail
CONCORD_BIN="$(command -v "${CONCORD_BIN:-concord}")"
LAB="$(mktemp -d)"
mkdir -p "$LAB/home" "$LAB/repo/src" "$LAB/repo/tests" "$LAB/results"
export HOME="$LAB/home" CONCORD_TELEMETRY_DISABLED=1 DO_NOT_TRACK=1 CONCORD_NO_UPDATE_CHECK=1
cd "$LAB/repo"
git init -q
printf 'export const endpoint = "/api";\n' > src/api.mjs
printf 'export const check = true;\n' > tests/api.mjs
c(){ "$CONCORD_BIN" "$@"; }
c setup --no-global --no-adapters --no-mcp --no-auto-adapters > "$LAB/results/setup.txt"
c work start --agent shell:backend --kind shell --task api --title "Implement API" --files src/api.mjs > "$LAB/results/start.json"
c work start --agent shell:reviewer --kind shell --task review --title "Review API" --files tests/api.mjs > "$LAB/results/reviewer.json"
printf '%s\n' '{"task_id":"api","agent_id":"shell:backend","action":"offer","expected_version":1,"to_agent_id":"shell:reviewer","what_changed":"API ready for review.","expires_seconds":1}' | c work transfer --json - > "$LAB/results/offer.json"
sleep 2
set +e
c work transfer --agent shell:reviewer --task api --action accept --expected-version 2 > "$LAB/results/expired-accept.txt" 2>&1
code=$?
set -e
c work inspect --agent shell:reviewer --task api > "$LAB/results/after.json"
echo "Accept command exit code: $code"
cat "$LAB/results/expired-accept.txt"
node - "$LAB/results" "$code" <<'JS'
const fs=require('node:fs'),assert=require('node:assert/strict');
const dir=process.argv[2];
const state=JSON.parse(fs.readFileSync(dir+'/after.json','utf8'));
assert.equal(state.task.agentId,'shell:backend','Expired handoff must leave backend as owner');
assert.equal(state.latest_handoff.deliveryStatus,'expired');
console.log('Actual owner:',state.task.agentId,'handoff:',state.latest_handoff.deliveryStatus);
console.log(Number(process.argv[3])===0?'OBSERVED: expired acceptance command returns success exit code despite ownership not changing.':'OBSERVED: expired acceptance returns nonzero error code.');
JS
echo "Evidence: $LAB/results"
