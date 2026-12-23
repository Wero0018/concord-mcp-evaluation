#!/usr/bin/env bash
set -euo pipefail
CONCORD_BIN="$(command -v "${CONCORD_BIN:-concord}")"
LAB="$(mktemp -d)"
mkdir -p "$LAB/home" "$LAB/repo" "$LAB/results"
export HOME="$LAB/home" CONCORD_TELEMETRY_DISABLED=1 DO_NOT_TRACK=1 CONCORD_NO_UPDATE_CHECK=1
cd "$LAB/repo"; git init -q
c(){ "$CONCORD_BIN" "$@"; }
c setup --no-global --no-adapters --no-mcp --no-auto-adapters > "$LAB/results/setup.txt"
c work start --agent shell:backend --kind shell --task api --title API --files backend/api.mjs > "$LAB/results/backend.json"
c work start --agent shell:frontend --kind shell --task form --title Form --files frontend/form.mjs > "$LAB/results/frontend.json"
c work update --agent shell:backend --kind shell --task api --type decision --content "Registration field EMAIL_V1" > "$LAB/results/decision-v1.json"
c work update --agent shell:frontend --kind shell --task api --type finding --content "Frontend suggests a different field name." > "$LAB/results/finding.json"
set +e
printf '%s\n' '{"task_id":"api","agent_id":"shell:frontend","kind":"decision","content":"Unauthorized replacement","supersedes":1,"supersede_reason":"Prefer another name"}' | c work update --json - > "$LAB/results/non-owner.txt" 2>&1
nonowner=$?
printf '%s\n' '{"task_id":"form","agent_id":"shell:frontend","kind":"decision","content":"Cross-task replacement","supersedes":1}' | c work update --json - > "$LAB/results/cross-task.txt" 2>&1
crosstask=$?
set -e
test "$nonowner" -ne 0; test "$crosstask" -ne 0
printf '%s\n' '{"task_id":"api","agent_id":"shell:backend","kind":"decision","content":"Registration field CORREO_V2","supersedes":1,"supersede_reason":"Revised interface agreement"}' | c work update --json - > "$LAB/results/decision-v2.json"
c work inspect --agent shell:frontend --task api > "$LAB/results/active.json"
printf '%s\n' '{"task_id":"api","agent_id":"shell:frontend","include_superseded":true}' | c work inspect --json - > "$LAB/results/history.json"
node - "$LAB/results" <<'JS'
const fs=require('node:fs'),assert=require('node:assert/strict');
const d=process.argv[2],active=JSON.parse(fs.readFileSync(d+'/active.json','utf8')),history=JSON.parse(fs.readFileSync(d+'/history.json','utf8'));
const a=JSON.stringify(active),h=JSON.stringify(history);
assert(a.includes('CORREO_V2'));
assert(!a.includes('EMAIL_V1'));
assert(h.includes('EMAIL_V1')&&h.includes('CORREO_V2'));
assert(a.includes('Frontend suggests'));
console.log('PASS: owner changed decision; current view excludes old decision, history retains both.');
console.log('Current decisions:', JSON.stringify(active.updates,null,2));
JS
echo "Non-owner change: $(cat "$LAB/results/non-owner.txt")"
echo "Cross-task change: $(cat "$LAB/results/cross-task.txt")"
echo "Evidence: $LAB/results"
