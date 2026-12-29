import assert from 'node:assert/strict';
import fs from 'node:fs';
import test from 'node:test';
import vm from 'node:vm';

// Исполняем настоящую оркестрацию миров без запуска CLI, компилятора и DreamDaemon.
const source = fs.readFileSync(new URL('../build/build.js', import.meta.url), 'utf8');
const orchestration = source.slice(
  source.indexOf('const retryFailedTests ='),
  source.indexOf('const dmTestRunParameters ='),
);

const run = async ({ initial, retry, retryEnabled = false }) => {
  const written = new Map();
  const world = { name: 'shard1', directory: 'ci-hermetic-shard1', params: [] };
  let starts = 0;
  const context = {
    fs: {
      existsSync: () => false,
      readFileSync: () => '',
      writeFileSync: (file, value) => written.set(file, value),
    },
    Juke: { logger: { info() {} } },
    MERGED_SHARD_LOGS: [],
    RetryFailedParameter: 'retry',
    CiParameter: 'ci',
    UNIT_TEST_PASSED: 0,
    MAX_RETRIED_TESTS: 10,
    console: { log() {} },
    recordUnitTestDurations() {},
    isWorldClean: (entry) => (entry.name.endsWith('-retry') ? retry : initial).marker,
    failedTests: () => ['/datum/unit_test/example'],
    readJson: () => ({ '/datum/unit_test/example': { status: 0 } }),
    startWorlds: async () => {
      const outcome = starts++ === 0 ? initial : retry;
      assert.ok(outcome, 'Неожиданный повторный запуск мира');
      return [outcome];
    },
  };
  vm.createContext(context);
  vm.runInContext(orchestration + '\nthis.runWorlds = runWorlds;', context);
  const clean = await context.runWorlds(
    (parameter) => parameter === 'retry' && retryEnabled,
    'fixture', 'ci-hermetic', [world],
  );
  return { clean, starts, marker: written.has('data/logs/ci-hermetic/clean_run.lk') };
};

test('успешный мир с чистым завершением принимается', async () => {
  const result = await run({ initial: { code: 0, timedOut: false, marker: true } });
  assert.equal(result.clean, true);
  assert.equal(result.marker, true);
});

for (const [name, outcome] of [
  ['аварийный exit после clean_run.lk', { code: 139, timedOut: false }],
  ['завершение сигналом после clean_run.lk', { code: null, timedOut: false }],
  ['таймаут после clean_run.lk', { code: 0, timedOut: true }],
]) {
  test(name, async () => {
    const result = await run({ initial: { ...outcome, marker: true } });
    assert.equal(result.clean, false);
    assert.equal(result.marker, false);
  });
}

test('авария исходного мира не скрывается успешным повтором', async () => {
  const result = await run({
    initial: { code: 139, timedOut: false, marker: false },
    retry: { code: 0, timedOut: false, marker: true },
    retryEnabled: true,
  });
  assert.equal(result.clean, false);
  assert.equal(result.starts, 1);
});

test('авария повторного мира не считается восстановлением', async () => {
  const result = await run({
    initial: { code: 0, timedOut: false, marker: false },
    retry: { code: 139, timedOut: false, marker: true },
    retryEnabled: true,
  });
  assert.equal(result.clean, false);
  assert.equal(result.marker, false);
});

test('обычный отказ теста сохраняет поддержку чистого повтора', async () => {
  const result = await run({
    initial: { code: 0, timedOut: false, marker: false },
    retry: { code: 0, timedOut: false, marker: true },
    retryEnabled: true,
  });
  assert.equal(result.clean, true);
  assert.equal(result.starts, 2);
});
