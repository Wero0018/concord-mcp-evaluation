#!/usr/bin/env bash
set -euo pipefail
CONCORD_BIN="$(command -v "${CONCORD_BIN:-concord}")"
LAB="$(mktemp -d)"
mkdir -p "$LAB/home" "$LAB/repo/src" "$LAB/repo/server" "$LAB/results"
export HOME="$LAB/home"
export CONCORD_TELEMETRY_DISABLED=1 DO_NOT_TRACK=1 CONCORD_NO_UPDATE_CHECK=1
cd "$LAB/repo"
git init -q
printf 'export const page = "Demo";\n' > src/page.ts
printf 'export const endpoint = "/api";\n' > src/api.ts
cp src/api.ts server/api.ts
c(){ "$CONCORD_BIN" "$@"; }
c --version
c setup --no-global --no-adapters --no-mcp --no-auto-adapters
c work start --agent shell:frontend --kind shell --task frontend --title "Frontend" --files src/page.ts > "$LAB/results/frontend.json"
c work start --agent shell:backend --kind shell --task backend --title "Backend" --files src/page.ts > "$LAB/results/backend.json"
set +e
c check src/page.ts > "$LAB/results/initial-check.txt" 2>&1
collision_code=$?
set -e
test "$collision_code" -eq 1
c work start --agent shell:backend --kind shell --task backend --title "Backend" --files src/api.ts > "$LAB/results/updated.json"
c work inspect --agent shell:backend --task backend > "$LAB/results/inspect.json"
c work transfer --agent shell:backend --kind shell --task backend --action release --expected-version 2 > "$LAB/results/release.json"
c work start --agent shell:backend --kind shell --task api-only --title "API only" --files src/api.ts > "$LAB/results/same-directory.json"
c check --task api-only src/api.ts > "$LAB/results/distinct-file-check.txt" 2>&1
c work transfer --agent shell:backend --kind shell --task api-only --action release --expected-version 1 > "$LAB/results/release-api.json"
c work start --agent shell:backend --kind shell --task backend-api --title "API separate" --files server/api.ts > "$LAB/results/separate.json"
c status > "$LAB/results/status.txt"
node - "$LAB/results" <<'JS'
const fs=require('node:fs'), assert=require('node:assert/strict');
const dir=process.argv[2];
const read=name=>JSON.parse(fs.readFileSync(dir+'/'+name,'utf8'));
assert.equal(read('frontend.json').overlaps.length,0);
assert(read('backend.json').overlaps[0].reasons.some(x=>x.includes('same file')));
assert.deepEqual(read('inspect.json').task.expectedFiles,['src/page.ts','src/api.ts']);
assert(read('same-directory.json').overlaps[0].reasons.some(x=>x.includes('same directory')));
assert.equal(read('separate.json').overlaps.length,0);
console.log('PASS: E01 collision, additive scope, directory advisory, and separated scope');
JS
echo "Evidence: $LAB/results"
