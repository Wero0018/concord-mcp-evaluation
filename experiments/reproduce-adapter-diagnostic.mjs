// Test the actual Concord 0.29.1 background adapter check with an injected
// diagnostic runner. No adapter installation, model session, or external I/O.
import assert from 'node:assert/strict';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const packageRoot = process.env.CONCORD_PACKAGE;
assert(packageRoot, 'Set CONCORD_PACKAGE to the installed @concord-ai/concord-mcp directory');
const { startBackgroundAdapterCheck } = await import(pathToFileURL(resolve(packageRoot, 'dist/adapter-check.js')).href);
const identity = { kind: 'claude-code', agentId: 'claude-code:fixture' };
const check = (outcome, detail) => ({ harness: identity.kind, outcome, detail });
async function run(label, injectedRunner) {
  let receivedHarness;
  const background = startBackgroundAdapterCheck(identity, {}, async (harness, env) => {
    receivedHarness = harness;
    return injectedRunner(harness, env);
  });
  await background.done;
  assert.equal(receivedHarness, identity.kind);
  const notice = background.getNotice();
  console.log(label + ': ' + (notice?.check.outcome ?? 'NO_NOTICE'));
  return notice;
}

assert.equal(await run('healthy', () => check('healthy', 'installed')), undefined);
assert.equal(await run('inconclusive runner', () => undefined), undefined);
assert.equal(await run('runner rejected', () => { throw new Error('simulated diagnostic failure'); }), undefined);
assert.equal((await run('known missing adapter', () => check('needs_install', 'missing'))).check.outcome, 'needs_install');
assert.equal((await run('known repair failure', () => check('repair_failed', 'repair failed'))).check.outcome, 'repair_failed');
console.log('PASS: healthy and inconclusive diagnostics produce the same absent notice; known adapter problems are reported.');
