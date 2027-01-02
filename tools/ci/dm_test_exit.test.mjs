import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import test from 'node:test';
import vm from 'node:vm';
import { canRetry, cleanRun, failedTests, passedRetry } from './dm_test_results.mjs';

// Исполняем настоящую оркестрацию миров без запуска CLI, компилятора и DreamDaemon.
const source = fs.readFileSync(new URL('../build/build.js', import.meta.url), 'utf8');
const orchestration = source.slice(
  source.indexOf('const readWorldResults ='),
  source.indexOf('const dmTestRunParameters ='),
);

const run = async ({ initial, retry, retryEnabled = false,
  results = { '/datum/unit_test/example': { status: initial.marker ? 0 : 1 } },
  retryResults = { '/datum/unit_test/example': { status: 0 } },
}) => {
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
    canRetry, cleanRun, failedTests, passedRetry,
    console: { log() {} },
    recordUnitTestDurations() {},
    readJson: (file) => file.includes('-retry/') ? retryResults : results,
    startWorlds: async () => {
      const outcome = starts++ === 0 ? initial : retry;
      assert.ok(outcome, 'Неожиданный повторный запуск мира');
      return [{ exit: outcome.code, signal: outcome.signal, timed_out: outcome.timedOut, clean: outcome.marker }];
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
  ['завершение сигналом после clean_run.lk', { code: null, signal: 'SIGKILL', timedOut: false }],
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

const tempDirectory = (t) => {
  const tmp = fileURLToPath(new URL('../../tmp/', import.meta.url));
  fs.mkdirSync(tmp, { recursive: true });
  const root = fs.mkdtempSync(path.join(tmp, 'dm test '));
  t.after(() => fs.rmSync(root, { recursive: true, force: true }));
  return root;
};

const report = (t, worlds) => {
  const root = tempDirectory(t);
  for (const [name, { info, results }] of Object.entries(worlds)) {
    const directory = path.join(root, 'ci-hermetic-' + name);
    fs.mkdirSync(directory);
    if (info) fs.writeFileSync(path.join(directory, 'world.json'), JSON.stringify(info));
    if (results) fs.writeFileSync(path.join(directory, 'unit_tests.json'), JSON.stringify(results));
  }
  const script = fileURLToPath(new URL('unit_test_report.mjs', import.meta.url));
  return spawnSync(process.execPath, [script, root, 'durations.json', 'maps.json'], {
    cwd: root, encoding: 'utf8', env: { ...process.env, GITHUB_STEP_SUMMARY: '' },
  });
};

const cleanInfo = { exit: 0, timed_out: false, clean: true };
const uncleanInfo = { ...cleanInfo, clean: false };
const passed = { status: 0 };
const failed = { status: 1 };

// Настоящие цели Juke и их кэш работают в каталоге фикстуры. Вместо BYOND
// запускается маленький процесс с теми же входами и выходами компилятора.
const mapBuild = (t) => {
  const root = tempDirectory(t);
  const compiler = path.join(root, 'compiler.cjs');
  const station = path.join(root, '_maps/map_files/station/map.dmm');
  const output = path.join(root, 'compiled.jsonl');
  for (const file of [
    'tgstation.dme', '_maps/map_files/station/map.dmm', 'html/statbrowser.html',
    'data/nanomaps.stamp', 'code/modules/asset_cache/assets/nanomaps.dm',
  ]) {
    fs.mkdirSync(path.dirname(path.join(root, file)), { recursive: true });
    fs.writeFileSync(path.join(root, file), '');
  }
  fs.writeFileSync(compiler, String.raw`
    const fs = require('node:fs');
    const project = process.argv[2];
    const defines = fs.readFileSync(project, 'utf8').trim().split('\n').map(line => line.slice(8));
    const stem = project.replace(/\.m\.dme$/, '');
    fs.appendFileSync('compiled.jsonl', JSON.stringify({ stem, defines }) + '\n');
    if (defines.includes('ALL_MAPS_SECOND_HALF')) {
      if (process.env.FIXTURE_ERROR === 'exit') process.exit(13);
      if (process.env.FIXTURE_ERROR === 'warning') console.log(project + ' - 0 errors, 1 warning');
    }
    fs.writeFileSync(stem + '.m.dmb', 'fixture');
    fs.writeFileSync(stem + '.m.rsc', 'fixture');
  `);
  const runBuild = (error, flags = ['--warnings-as-errors']) => {
    const script = new URL('../build/build.js', import.meta.url);
    fs.writeFileSync(output, '');
    const result = spawnSync(process.execPath, ['--input-type=module', '-e', `
      import childProcess from 'node:child_process';
      import assert from 'node:assert/strict';
      const { spawn } = childProcess;
      process.chdir = () => {};
      childProcess.spawn = (exe, args) => {
        assert.equal(exe, process.env.DM_EXE);
        return spawn(process.execPath, [exe, ...args]);
      };
      await import(process.argv[1]);
    `, script.href, '--ci', 'dm-test-build', '-DCITESTING', '-DALL_MAPS', ...flags], {
      cwd: root, encoding: 'utf8', timeout: 15000,
      env: { ...process.env, DM_EXE: compiler, FIXTURE_ERROR: error || '', CBT_SKIP_RUST_G_DOWNLOAD: '1' },
    });
    const calls = fs.readFileSync(output, 'utf8').split('\n').filter(Boolean).map(line => JSON.parse(line));
    return { status: result.status, log: result.stdout + result.stderr, calls };
  };
  return { root, station, compiler, runBuild };
};

test('ALL_MAPS: обе группы обязательны, повтор кэшируется до потери выхода или изменения входа', (t) => {
  const { root, station, compiler, runBuild } = mapBuild(t);
  const build = runBuild();
  assert.equal(build.status, 0, build.log);
  assert.deepEqual(build.calls.map(call => call.defines), ['FIRST', 'SECOND'].map(half =>
    ['CBT', 'CIBUILDING', 'CITESTING', 'ALL_MAPS', 'ALL_MAPS_' + half + '_HALF']));
  const [first, second] = build.calls;
  assert.notEqual(first.stem, second.stem);
  const cached = runBuild();
  assert.equal(cached.status, 0, cached.log);
  assert.equal(cached.calls.length, 0);
  fs.unlinkSync(path.join(root, second.stem + '.rsc'));
  for (const changed of [null, station, compiler]) {
    if (changed) fs.appendFileSync(changed, '\n');
    const rebuild = runBuild();
    assert.equal(rebuild.status, 0, rebuild.log);
    assert.deepEqual(rebuild.calls, build.calls, rebuild.log);
  }
});

for (const error of ['exit', 'warning']) {
  test('ALL_MAPS: второй компилятор не прошёл проверку, повтор не берётся из кэша: ' + error, (t) => {
    const { root, runBuild } = mapBuild(t);
    for (let attempt = 0; attempt < 2; attempt++) {
      const failed = runBuild(error);
      assert.equal(failed.status, 1, failed.log);
      assert.equal(failed.calls.length, 2, failed.log);
      assert.equal(fs.existsSync(path.join(root, failed.calls[1].stem + '.dmb')), false);
    }
  });
}

test('ALL_MAPS: проверка предупреждений обязательна и после обычной сборки', (t) => {
  const { runBuild } = mapBuild(t);
  const first = runBuild('warning', []);
  assert.equal(first.status, 0, first.log);
  const strict = runBuild('warning');
  assert.equal(strict.status, 1, strict.log);
  assert.equal(strict.calls.length, 2, strict.log);
});

for (const [name, results] of [
  ['нет JSON', null],
  ['пустой список', {}],
  ['массив вместо объекта', [passed]],
  ['неизвестный статус', { first: { status: 3 } }],
  ['потеряна запись', { first: passed, second: null }],
  ['в списке есть отказ', { first: failed }],
]) {
  test('маркер не заменяет результаты: ' + name, async (t) => {
    const result = await run({ initial: { code: 0, timedOut: false, marker: true }, results });
    assert.equal(result.clean, false);
    assert.equal(result.marker, false);
    const summary = report(t, { shard1: { info: cleanInfo, results } });
    assert.equal(summary.status, 1, summary.stderr);
    assert.match(summary.stdout, /shard1/);
    assert.doesNotMatch(summary.stderr, /TypeError/);
  });
}

test('профильные пропуски в непустом мире допустимы', async (t) => {
  const results = { first: passed, second: { status: 2, message: 'Skipped by unit test profile' } };
  const result = await run({ initial: { code: 0, timedOut: false, marker: true }, results });
  assert.equal(result.clean, true);
  const summary = report(t, { shard1: { info: cleanInfo, results } });
  assert.equal(summary.status, 0, summary.stderr);
});

test('профильный пропуск не стирает дублирующие запуски в предыдущих шардах', (t) => {
  const result = report(t, {
    shard1: { info: cleanInfo, results: { first: passed } },
    shard2: { info: cleanInfo, results: { first: passed } },
    shard3: { info: cleanInfo, results: { first: { status: 2, message: 'Skipped by unit test profile' }, second: passed } },
  });
  assert.equal(result.status, 1, result.stderr);
  assert.match(result.stdout, /first прошёл в нескольких шардах/);
});

test('отказ вне исходного списка не даёт принять повтор', async (t) => {
  const orchestration = await run({
    initial: { code: 0, timedOut: false, marker: false },
    retry: { code: 0, timedOut: false, marker: true },
    retryEnabled: true,
    retryResults: { '/datum/unit_test/example': passed, other: failed },
  });
  assert.equal(orchestration.starts, 2);
  assert.equal(orchestration.clean, false);
  const result = report(t, {
    shard1: { info: uncleanInfo, results: { first: failed } },
    'shard1-retry': { info: cleanInfo, results: { first: passed, other: failed } },
  });
  assert.equal(result.status, 1, result.stderr);
  assert.match(result.stdout, /повтор не принят/);
});

test('DreamMaker выводит сигнал завершения и возвращает ошибку Juke', (t) => {
  // Juke подписывается на stdin и события процесса. Проверяем его в отдельном Node с закрытым вводом.
  const root = tempDirectory(t);
  fs.writeFileSync(path.join(root, 'fixture.dme'), '');
  const byond = new URL('../build/lib/byond.js', import.meta.url);
  const result = spawnSync(process.execPath, ['--input-type=module', '-e', `
    import assert from 'node:assert/strict';
    import childProcess from 'node:child_process';
    const { DreamMaker } = await import(process.argv[1]);
    const { spawn } = childProcess;
    process.env.DM_EXE = process.execPath;
    childProcess.spawn = () => {
      const child = spawn(process.execPath, ['-e', 'setTimeout(() => {}, 5000)']);
      child.kill('SIGTERM');
      return child;
    };
    for (const defines of [[], ['ALL_MAPS']]) {
      await assert.rejects(DreamMaker('fixture.dme', { defines }), { code: null, signal: 'SIGTERM' });
    }
  `, byond.href], { cwd: root, encoding: 'utf8', timeout: 15000 });
  const output = result.stdout + result.stderr;
  assert.equal(result.status, 0, result.error?.message || output);
  assert.match(output, /fixture\.dme.*SIGTERM/);
  assert.match(output, /fixture\.m\.dme.*SIGTERM/);
});

test('отчёт признаёт нестабильным весь набор после чистого повтора', (t) => {
  const result = report(t, {
    shard1: { info: uncleanInfo, results: { first: failed, second: failed } },
    'shard1-retry': { info: cleanInfo, results: { first: passed, second: passed } },
  });
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, /Нестабильные тесты/);
  assert.doesNotMatch(result.stdout, /Упавшие тесты/);
});

for (const [name, info, second] of [
  ['авария', { ...cleanInfo, exit: 139 }, passed],
  ['сигнал', { ...cleanInfo, exit: null, signal: 'SIGKILL' }, passed],
  ['таймаут', { ...cleanInfo, timed_out: true }, passed],
  ['нет маркера', uncleanInfo, passed],
  ['нет world.json', null, passed],
  ['не все тесты запустились', cleanInfo, undefined],
  ['один тест снова упал', uncleanInfo, failed],
]) {
  test('отчёт сохраняет оба отказа при повторе: ' + name, (t) => {
    const result = report(t, {
      shard1: { info: uncleanInfo, results: { first: failed, second: failed } },
      'shard1-retry': { info, results: { first: passed, second } },
    });
    assert.equal(result.status, 1, result.stderr);
    assert.match(result.stdout, /<code>first<\/code>/);
    assert.match(result.stdout, /<code>second<\/code>/);
    assert.doesNotMatch(result.stdout, /Нестабильные тесты/);
  });
}

test('отчёт учитывает нештатное завершение при всех PASS и до записи результатов', (t) => {
  const result = report(t, {
    shard1: { info: uncleanInfo, results: { first: passed } },
    shard2: { info: { ...uncleanInfo, exit: null, signal: 'SIGKILL' } },
  });
  assert.equal(result.status, 1, result.stderr);
  assert.match(result.stdout, /shard1.*clean_run/);
  assert.match(result.stdout, /shard2.*SIGKILL/);
});

for (const [name, info, count] of [
  ['авария исходного мира', { ...uncleanInfo, exit: 139 }, 1],
  ['превышение лимита', uncleanInfo, 11],
]) {
  test('отчёт не принимает успешный повтор: ' + name, (t) => {
    const results = (value) => Object.fromEntries(Array.from({ length: count }, (_, i) => ['test' + i, value]));
    const result = report(t, {
      shard1: { info, results: results(failed) },
      'shard1-retry': { info: cleanInfo, results: results(passed) },
    });
    assert.equal(result.status, 1, result.stderr);
    assert.match(result.stdout, /Упавшие тесты/);
    assert.doesNotMatch(result.stdout, /Нестабильные тесты/);
  });
}
