#!/usr/bin/env bash
set -euo pipefail
CONCORD_BIN="$(command -v "${CONCORD_BIN:-concord}")"
LAB="$(mktemp -d)"
mkdir -p "$LAB/home" "$LAB/repo/src" "$LAB/results"
export HOME="$LAB/home" CONCORD_TELEMETRY_DISABLED=1 DO_NOT_TRACK=1 CONCORD_NO_UPDATE_CHECK=1
cd "$LAB/repo"
git init -q
# Deliberate invalid fixture: its real syntax check must fail.
printf 'export const invalid = ;\n' > src/api.mjs
c(){ "$CONCORD_BIN" "$@"; }
c setup --no-global --no-adapters --no-mcp --no-auto-adapters > "$LAB/results/setup.txt"
c work start --agent shell:backend --kind shell --task api --title "Implement API" --files src/api.mjs > "$LAB/results/start.json"
set +e
node --check src/api.mjs > "$LAB/results/actual-test.txt" 2>&1
actual_code=$?
printf '%s\n' '{"agent_id":"shell:backend","task_id":"api","expected_version":1,"outcome":"review_ready","what_changed":"Controlled fixture","changed_files":["src/api.mjs"],"tests_run":["node --check src/api.mjs"],"reported_outcome":{"source":"agent","integration":"passed"}}' | c work finish --json - > "$LAB/results/missing-provenance.txt" 2>&1
missing_code=$?
set -e
test "$actual_code" -ne 0
test "$missing_code" -ne 0
printf '%s\n' '{"agent_id":"shell:backend","task_id":"api","expected_version":1,"outcome":"review_ready","what_changed":"Controlled fixture with intentionally contradictory self-report","changed_files":["src/api.mjs"],"tests_run":["node --check src/api.mjs"],"reported_outcome":{"source":"agent","integration":"passed"},"provenance":[{"field":"reported_outcome","source":"synthetic agent self-report (not a CI run)"}]}' | c work finish --json - > "$LAB/results/finish.json"
c work inspect --agent shell:backend --task api > "$LAB/results/review-state.json"
node - "$LAB/results" "$actual_code" "$missing_code" <<'JS'
const fs=require('node:fs'),assert=require('node:assert/strict');
const dir=process.argv[2],read=n=>JSON.parse(fs.readFileSync(dir+'/'+n,'utf8'));
const state=read('review-state.json'), finished=read('finish.json');
assert.equal(state.task.status,'review_ready');
assert.equal(state.task.version,2);
assert.equal(finished.review_ready,true);
assert(state.latest_handoff.testsRun.includes('node --check src/api.mjs'));
assert.equal(state.latest_handoff.reportedOutcome.integration,'passed');
assert.equal(state.latest_handoff.reportedOutcome.source,'agent');
assert(state.latest_review.provenance.some(p=>p.field==='reported_outcome' && p.source==='synthetic agent self-report (not a CI run)'));
console.log('PASS: real syntax check failed; missing provenance rejected; declared agent result with provenance recorded and task marked review_ready.');
console.log(JSON.stringify({actualTestExit:Number(process.argv[3]),missingProvenanceExit:Number(process.argv[4]),status:state.task.status,version:state.task.version,result:finished,reportedOutcome:state.latest_handoff.reportedOutcome,provenance:state.latest_review.provenance},null,2));
JS
echo "Evidence: $LAB/results"
