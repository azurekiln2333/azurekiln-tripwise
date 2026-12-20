const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

const devecoRoot = process.env.TRIPWISE_DEVECO_HOME || 'D:/ProgramFiles/Huawei/DevEco Studio';
const ts = require(path.join(devecoRoot,
  'sdk/default/openharmony/ets/build-tools/ets-loader/node_modules/typescript'));

function startupProgress() {
  const sourcePath = path.resolve(__dirname,
    '../../ohos/entry/src/main/ets/startup/StartupProgress.ets');
  const source = fs.readFileSync(sourcePath, 'utf8');
  const compiled = ts.transpileModule(source, {
    fileName: 'StartupProgress.ts',
    compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2022 },
    reportDiagnostics: true,
  });
  assert.deepEqual((compiled.diagnostics || []).filter(
    diagnostic => diagnostic.category === ts.DiagnosticCategory.Error), []);
  const stored = new Map();
  const exports = {};
  vm.runInNewContext(compiled.outputText, {
    exports,
    AppStorage: {
      get: key => stored.get(key),
      setOrCreate: (key, value) => stored.set(key, value),
    },
  }, { filename: sourcePath });
  return { ...exports, stored };
}

test('early progress survives splash mounting and never moves backwards', () => {
  const progress = startupProgress();
  assert.equal(progress.updateStartupProgress(0.5), true);
  assert.equal(progress.stored.get(progress.STARTUP_PROGRESS_KEY), 0.5);
  progress.updateStartupProgress(0.1);
  assert.equal(progress.stored.get(progress.STARTUP_PROGRESS_KEY), 0.5);
  progress.updateStartupProgress(0.9);
  progress.updateStartupProgress(1);
  assert.equal(progress.stored.get(progress.STARTUP_PROGRESS_KEY), 1);
  progress.resetStartupProgress();
  assert.equal(progress.stored.get(progress.STARTUP_PROGRESS_KEY), 0);
});

test('invalid progress is rejected while finite progress is clamped', () => {
  const progress = startupProgress();
  progress.resetStartupProgress();
  for (const value of [undefined, null, '0.5', {}, NaN, Infinity, -Infinity]) {
    assert.equal(progress.updateStartupProgress(value), false);
    assert.equal(progress.stored.get(progress.STARTUP_PROGRESS_KEY), 0);
  }
  assert.equal(progress.updateStartupProgress(-2), true);
  assert.equal(progress.stored.get(progress.STARTUP_PROGRESS_KEY), 0);
  assert.equal(progress.updateStartupProgress(2), true);
  assert.equal(progress.stored.get(progress.STARTUP_PROGRESS_KEY), 1);
});
