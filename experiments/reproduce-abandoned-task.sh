#!/usr/bin/env bash
set -euo pipefail
CONCORD_BIN="$(command -v "${CONCORD_BIN:-concord}")"
LAB="$(mktemp -d)"
mkdir -p "$LAB/home" "$LAB/repo/src" "$LAB/results"
export HOME="$LAB/home" CONCORD_TELEMETRY_DISABLED=1 DO_NOT_TRACK=1 CONCORD_NO_UPDATE_CHECK=1
cd "$LAB/repo"
git init -q
printf 'export const endpoint = "/api";\n' > src/api.mjs
printf 'export const other = true;\n' > src/other.mjs
c(){ "$CONCORD_BIN" "$@"; }
c setup --no-global --no-adapters --no-mcp --no-auto-adapters > "$LAB/results/setup.txt"
c work start --agent shell:backend --kind shell --task api --title "Implement API" --files src/api.mjs > "$LAB/results/start.json"
c work start --agent shell:backup --kind shell --task other --title "Backup agent" --files src/other.mjs > "$LAB/results/backup.json"
request(){ printf '%s\n' '{"task_id":"api","agent_id":"shell:backup","action":"reassign","force":true,"expected_version":1,"to_agent_id":"shell:backup","reason":"Recover unfinished work after owner inactivity"}' | c work transfer --json -; }
set +e
request > "$LAB/results/active-owner.txt" 2>&1
active_code=$?
set -e
test "$active_code" -ne 0
c work inspect --agent shell:backup --task api > "$LAB/results/active-state.json"
# Simulate 31 minutes of inactivity in THIS disposable DB only. No task or
# ownership fields are changed and no production clock or database is touched.
python3 - <<'PY'
import sqlite3, datetime
t=(datetime.datetime.now(datetime.timezone.utc)-datetime.timedelta(minutes=31)).isoformat(timespec='milliseconds').replace('+00:00','Z')
with sqlite3.connect('.concord/concord.db') as con:
    row=con.execute("SELECT last_seen,owner FROM agents WHERE agent_id='shell:backend'").fetchone()
    assert row is not None and row[1] is None, row
    n=con.execute("UPDATE agents SET last_seen=?,heartbeat_at=?,activity_at=? WHERE agent_id='shell:backend'",(t,t,t)).rowcount
    assert n==1,n
PY
request > "$LAB/results/reassign.json"
c work inspect --agent shell:backup --task api > "$LAB/results/assigned-state.json"
c work transfer --agent shell:backup --task api --action accept --expected-version 2 > "$LAB/results/accept.json"
c work inspect --agent shell:backup --task api > "$LAB/results/recovered-state.json"
node - "$LAB/results" <<'JS'
const fs=require('node:fs'),assert=require('node:assert/strict');
const dir=process.argv[2],read=n=>JSON.parse(fs.readFileSync(dir+'/'+n,'utf8'));
const active=read('active-state.json'),assigned=read('assigned-state.json'),recovered=read('recovered-state.json');
assert.equal(active.task.agentId,'shell:backend');
assert.equal(active.task.version,1);
assert.equal(assigned.task.agentId,'shell:backend');
assert.equal(assigned.task.assignedAgentId,'shell:backup');
assert.equal(assigned.task.status,'assigned');
assert.equal(assigned.task.version,2);
assert.equal(recovered.task.agentId,'shell:backup');
assert.equal(recovered.task.version,3);
assert(recovered.ownership_history.some(e=>JSON.stringify(e).includes('force_reassign')));
console.log('PASS: active owner protected; inactive unowned work may be reassigned; owner changes only after new assignee accepts; audit retains force_reassign');
console.log(JSON.stringify({initial:active.task,assigned:assigned.task,recovered:recovered.task,history:recovered.ownership_history},null,2));
JS
echo "Evidence: $LAB/results"
