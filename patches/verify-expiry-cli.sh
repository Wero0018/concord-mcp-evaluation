#!/usr/bin/env bash
# Run the published release (legacy) and patched build (patched) in disposable repos.
set -euo pipefail
: "${CONCORD_CLI:?Set CONCORD_CLI to the absolute path to dist/cli/index.js}"
: "${EXPECT:?Set EXPECT=legacy or EXPECT=patched}"
[[ "$EXPECT" == legacy || "$EXPECT" == patched ]]
CLI="$(realpath "$CONCORD_CLI")"
LAB="$(mktemp -d)"
export HOME="$LAB/home" CONCORD_TELEMETRY_DISABLED=1 CONCORD_NO_UPDATE_CHECK=1 DO_NOT_TRACK=1
mkdir -p "$HOME"
c(){ node "$CLI" "$@"; }
for kind in assignment handoff; do
  mkdir -p "$LAB/$kind"; cd "$LAB/$kind"; git init -q
  c setup --no-global --no-adapters --no-mcp --no-auto-adapters >/dev/null
  c work start --agent shell:owner --kind shell --task api --title API --files api.mjs >/dev/null
  c work start --agent shell:recipient --kind shell --task other --title Other --files other.mjs >/dev/null
  if [[ "$kind" == assignment ]]; then
    echo '{"task_id":"api","agent_id":"shell:owner","action":"assign","expected_version":1,"to_agent_id":"shell:recipient","lease_seconds":1}' | c work transfer --json - >/dev/null
  else
    echo '{"task_id":"api","agent_id":"shell:owner","action":"offer","expected_version":1,"to_agent_id":"shell:recipient","what_changed":"Fixture","expires_seconds":1}' | c work transfer --json - >/dev/null
  fi
  sleep 2
  set +e
  c work transfer --agent shell:recipient --task api --action accept --expected-version 2 >accept.json 2>accept.stderr
  code=$?
  set -e
  c work inspect --agent shell:recipient --task api >state.json
  node - "$kind" "$EXPECT" "$code" <<'JS'
const assert=require('node:assert/strict'),fs=require('node:fs');
const [kind,expected,code]=process.argv.slice(2);
const state=JSON.parse(fs.readFileSync('state.json','utf8'));
const accepted=fs.readFileSync('accept.json','utf8');
assert.equal(state.task.agentId,'shell:owner');
assert.equal(state.task.version,3);
assert.equal(state.task.assignedAgentId,null);
assert(state.ownership_history.some(e=>e.transition==='expire_'+kind));
if(kind==='handoff')assert.equal(state.latest_handoff.deliveryStatus,'expired');
if(expected==='legacy'){
  assert.equal(Number(code),0); assert.equal(JSON.parse(accepted).action,'accept');
}else{
  assert.equal(Number(code),1); const error=JSON.parse(accepted).error;
  assert.match(error,/expired/);assert.match(error,/Current owner: shell:owner/);
}
console.log(`PASS ${expected} ${kind}: exit=${code}, owner=shell:owner, v3, expiry persisted`);
JS
done
