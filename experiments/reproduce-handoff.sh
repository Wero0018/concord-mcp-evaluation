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
node --check src/api.mjs
printf '%s\n' '{"task_id":"api","agent_id":"shell:backend","action":"offer","expected_version":1,"to_agent_id":"shell:reviewer","what_changed":"Implemented endpoint constant.","changed_files":["src/api.mjs"],"tests_run":["node --check src/api.mjs"],"next_steps":["Review interface compatibility."]}' | c work transfer --json - > "$LAB/results/offer.json"
c work inspect --agent shell:backend --task api > "$LAB/results/offered-state.json"
set +e
c work transfer --agent shell:reviewer --task api --action accept --expected-version 1 > "$LAB/results/stale-accept.txt" 2>&1
stale_code=$?
set -e
test "$stale_code" -ne 0
c work inspect --agent shell:backend --task api > "$LAB/results/after-stale.json"
c work transfer --agent shell:reviewer --task api --action accept --expected-version 2 > "$LAB/results/accept.json"
c work inspect --agent shell:reviewer --task api > "$LAB/results/accepted-state.json"
node - "$LAB/results" <<'JS'
const fs=require('node:fs'),assert=require('node:assert/strict');
const dir=process.argv[2];
const read=name=>JSON.parse(fs.readFileSync(dir+'/'+name,'utf8'));
const offer=read('offered-state.json'), stale=read('after-stale.json'), accepted=read('accepted-state.json');
assert.equal(offer.task.agentId,'shell:backend');
assert.equal(offer.task.assignedAgentId,'shell:reviewer');
assert.equal(offer.task.version,2);
assert.equal(stale.task.version,2);
assert.equal(stale.task.agentId,'shell:backend');
assert.equal(accepted.task.agentId,'shell:reviewer');
assert.equal(accepted.task.version,3);
assert(JSON.stringify(accepted).includes('node --check src/api.mjs'));
assert(accepted.ownership_history.length>=2);
console.log('PASS: owner stays until acceptance, stale version rejected, owner transferred, evidence and audit history retained');
console.log(JSON.stringify({offered:offer.task,accepted:accepted.task,ownership:accepted.ownership_history,latest_handoff:accepted.latest_handoff},null,2));
JS
echo "Evidence: $LAB/results"
