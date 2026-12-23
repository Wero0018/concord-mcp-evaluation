#!/usr/bin/env bash
set -euo pipefail
CONCORD_BIN="$(command -v "${CONCORD_BIN:-concord}")"
LAB="$(mktemp -d)"
mkdir -p "$LAB/home" "$LAB/repo/frontend" "$LAB/repo/backend" "$LAB/repo/shared" "$LAB/results"
export HOME="$LAB/home" CONCORD_TELEMETRY_DISABLED=1 DO_NOT_TRACK=1 CONCORD_NO_UPDATE_CHECK=1
cd "$LAB/repo"
git init -q
c(){ "$CONCORD_BIN" "$@"; }
c setup --no-global --no-adapters --no-mcp --no-auto-adapters > "$LAB/results/setup.txt"
c work start --agent shell:frontend --kind shell --task form --title "Registration UI" --files frontend/form.mjs > "$LAB/results/frontend.json"
c work start --agent shell:backend --kind shell --task api --title "Registration API" --files backend/api.mjs > "$LAB/results/backend.json"
c check --task form frontend/form.mjs > "$LAB/results/check.txt"
cat > frontend/form.mjs <<'JS'
export function buildRequest(value){ return {email:value}; }
JS
cat > backend/api.mjs <<'JS'
export function register(body){ return typeof body.correo==='string' ? 200 : 400; }
JS
cat > test.mjs <<'JS'
import assert from 'node:assert/strict';
import {buildRequest} from './frontend/form.mjs';
import {register} from './backend/api.mjs';
assert.equal(register(buildRequest('sample@example.test')),200);
JS
set +e
node test.mjs > "$LAB/results/integration-before.txt" 2>&1
bad=$?
set -e
test "$bad" -ne 0
cat > shared/contract.json <<'JSON'
{"version":1,"registration":{"requiredField":"email","type":"string","successfulStatus":200}}
JSON
c work update --agent shell:frontend --kind shell --task form --type decision --content 'Contract v1: registration uses email (string); success status 200.' > "$LAB/results/decision-frontend.json"
c work update --agent shell:backend --kind shell --task api --type decision --content 'Accept contract v1: registration uses email (string); success status 200.' > "$LAB/results/decision-backend.json"
cat > backend/api.mjs <<'JS'
export function register(body){ return typeof body.email==='string' ? 200 : 400; }
JS
cat > contract-test.mjs <<'JS'
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {buildRequest} from './frontend/form.mjs';
import {register} from './backend/api.mjs';
const contract=JSON.parse(readFileSync(new URL('./shared/contract.json',import.meta.url),'utf8')).registration;
const request=buildRequest('sample@example.test');
assert.equal(typeof request[contract.requiredField],contract.type);
assert.equal(register(request),contract.successfulStatus);
assert.notEqual(register({unrecognized:'sample@example.test'}),contract.successfulStatus);
console.log('PASS: request matches shared contract and API accepts it');
JS
node test.mjs
node contract-test.mjs > "$LAB/results/integration-after.txt"
c work inspect --agent shell:backend --task api > "$LAB/results/inspect.json"
node - "$LAB/results" <<'JS'
const fs=require('node:fs'),assert=require('node:assert/strict');
const d=process.argv[2];
const backend=JSON.parse(fs.readFileSync(d+'/backend.json','utf8'));
assert.equal(backend.overlaps.length,0);
const inspect=JSON.parse(fs.readFileSync(d+'/inspect.json','utf8'));
assert(JSON.stringify(inspect).includes('Accept contract v1'));
console.log('Concord reported zero overlaps; original integration failed; shared contract and corrected implementation passed. Agreement persisted as a decision.');
JS
cat "$LAB/results/integration-after.txt"
echo "Before: $(grep -m1 -oE '400 !== 200' "$LAB/results/integration-before.txt" || true)"
echo "Evidence: $LAB/results"
