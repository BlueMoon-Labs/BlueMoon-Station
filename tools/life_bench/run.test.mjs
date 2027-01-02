import assert from 'node:assert/strict';
import test from 'node:test';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import crypto from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { benchmarkSource, checkBuild, compareRuns, validateMeasurements, validateRun } from './run.mjs';

const clone = (value) => structuredClone(value);
const testName = '/datum/unit_test/human_life_benchmark';
const cohorts = { human_50: 50, human_100: 100, human_200: 200, ipc_100: 100, mixed: 100, damaged: 100, species: 100, organ: 100 };
const report = Object.fromEntries(Object.entries(cohorts).map(([name, bodies]) => [name,
  { bodies, calls: bodies * 8, p10_us: 50, p50_us: 100, p90_us: 150, max_us: 200, mean_us: 110, subscriptions: bodies * 10 }]));
const profiles = Object.fromEntries(Object.entries(cohorts).map(([name, bodies]) => [name,
  [{ name: ['species', 'organ'].includes(name) ? '/datum/species/proc/regenerate_organs' : '/mob/living/proc/Life', calls: bodies * 8 }]]));
const baseManifest = {
  schema: 1,
  benchmarkSha256: 'benchmark', rustSha256: 'rust', defines: ['BENCH'], machine: { cpu: 'cpu' },
  world: { exit: 0, signal: null, timed_out: false, clean: true },
  gc: { warnfail: 0, harddels: 0 }, runtimeErrors: 0, shutdownComplete: true, sourceUnchanged: true,
};

test('экспорт бенчмарка сохраняет вложенные defines и исключает последующие тесты', () => {
  const source = '#if defined(BENCH)\r\n#ifdef EXTRA\r\n/extra\r\n#endif\r\n#endif\r\n/regression\r\n';
  assert.equal(benchmarkSource(source), '#if defined(BENCH)\n#ifdef EXTRA\n/extra\n#endif\n#endif\n');
  assert.throws(() => benchmarkSource('#ifdef BENCH\n/missing_end'), /Незакрытый/);
});

test('замеры требуют все нагрузки и соответствующее число Life в профиле', () => {
  validateMeasurements(report, profiles);
  const missing = clone(report);
  delete missing.mixed;
  assert.throws(() => validateMeasurements(missing, profiles), /Неполный/);
  const calls = clone(profiles);
  calls.ipc_100[0].calls--;
  assert.throws(() => validateMeasurements(report, calls), /Профиль/);
  const invalid = clone(report);
  invalid.organ.p50_us = Infinity;
  assert.throws(() => validateMeasurements(invalid, profiles), /Недопустимый/);
});

test('код 0 и маркер не скрывают сигнал, runtime, harddel или неполный запуск', () => {
  const results = { [testName]: { status: 0 } };
  validateRun(baseManifest, results);
  for (const patch of [
    { world: { ...baseManifest.world, signal: 'SIGKILL' } },
    { world: { ...baseManifest.world, timed_out: true } },
    { world: { ...baseManifest.world, clean: false } },
    { gc: { warnfail: 0, harddels: 1 } }, { runtimeErrors: 1 }, { sourceUnchanged: false },
  ]) assert.throws(() => validateRun({ ...baseManifest, ...patch }, results));
  assert.throws(() => validateRun(baseManifest, {}));
  assert.throws(() => validateRun(baseManifest, { ...results, extra: { status: 0 } }));
});

function pair(index, candidate = false) {
  const offset = index * 4000 + (candidate ? 2000 : 0);
  const measurements = clone(report);
  for (const row of Object.values(measurements)) row.p50_us = candidate ? 120 + index * 10 : 100 + index * 10;
  return { manifest: { ...clone(baseManifest), artifactSha256: candidate ? 'branch-dmb' : 'master-dmb',
    sourceFingerprint: candidate ? 'branch-source' : 'master-source',
    started: new Date(1_800_000_000_000 + offset).toISOString(), finished: new Date(1_800_000_001_000 + offset).toISOString() },
  conditions: { schema: 1, fps: 20, byond_build: 1694 }, report: measurements };
}

test('сравниваются медианы трёх последовательных пар', () => {
  const a = [0, 1, 2].map((index) => pair(index));
  const b = [0, 1, 2].map((index) => pair(index, true));
  const result = compareRuns(a, b);
  assert.equal(result.human_100.baseline_p50_us, 110);
  assert.equal(result.human_100.candidate_p50_us, 130);
  assert.equal(result.human_100.ratio, 130 / 110);
  assert.throws(() => compareRuns(a.slice(1), b.slice(1)), /трёх пар/);
  for (const field of ['benchmarkSha256', 'rustSha256', 'machine']) {
    const changed = clone(b);
    changed[1].manifest[field] = 'other';
    assert.throws(() => compareRuns(a, changed), /Несопоставимые/);
  }
  const overlap = clone(b);
  overlap[0].manifest.started = a[0].manifest.started;
  assert.throws(() => compareRuns(a, overlap), /пересекаются/);
  const rebuild = clone(b);
  rebuild[2].manifest.artifactSha256 = 'another-dmb';
  assert.throws(() => compareRuns(a, rebuild), /разные DMB/);
});

test('проверка готовой сборки отклоняет старый исходник, иной DME и define-набор', (t) => {
  const directory = fs.mkdtempSync(path.join(os.tmpdir(), 'life-bench-'));
  t.after(() => {
    assert.equal(path.dirname(directory), path.resolve(os.tmpdir()));
    assert.ok(path.basename(directory).startsWith('life-bench-'));
    fs.rmSync(directory, { recursive: true, force: true });
  });
  const defines = ['CBT', 'CIBUILDING', 'HUMAN_LIFE_BENCH_LOAD', 'LOWMEMORYMODE', 'UNIT_TEST_PROFILE_HERMETIC'].sort();
  const signature = crypto.createHash('sha256').update(JSON.stringify(defines)).digest('hex').slice(0, 12);
  const base = path.join(directory, 'tgstation.test.hermetic.' + signature);
  const source = path.join(directory, 'source.dm');
  fs.writeFileSync(source, '/datum/example\n');
  fs.writeFileSync(base + '.dme', 'project\r\n');
  fs.writeFileSync(base + '.rsc', 'resources');
  fs.writeFileSync(base + '.dmb', 'binary fixture');
  const stamp = new Date(Date.now() - 10000);
  fs.utimesSync(source, stamp, stamp);
  assert.deepEqual(checkBuild(base + '.dmb', [source], 'project\n'), defines);
  assert.throws(() => checkBuild(base + '.dmb', [source], 'different\n'), /DME/);
  fs.utimesSync(source, new Date(Date.now() + 10000), new Date(Date.now() + 10000));
  assert.throws(() => checkBuild(base + '.dmb', [source], 'project\n'), /Устаревшая/);
  const wrong = path.join(directory, 'tgstation.test.hermetic.000000000000');
  fs.writeFileSync(wrong + '.dme', 'project\n');
  assert.throws(() => checkBuild(wrong + '.dmb', [], 'project\n'), /defines/);
});

test('CLI читает полные архивы, пишет сравнение и отказывает при потерянном профиле', (t) => {
  const directory = fs.mkdtempSync(path.join(os.tmpdir(), 'life-bench-'));
  t.after(() => {
    assert.equal(path.dirname(directory), path.resolve(os.tmpdir()));
    assert.ok(path.basename(directory).startsWith('life-bench-'));
    fs.rmSync(directory, { recursive: true, force: true });
  });
  for (const [series, candidate] of [['master', false], ['candidate', true]]) {
    for (const index of [0, 1, 2]) {
      const run = pair(index, candidate);
      const target = path.join(directory, series, String(index));
      fs.mkdirSync(target, { recursive: true });
      const files = {
        'manifest.json': run.manifest, 'human_life_load.json': run.report,
        'human_life_conditions.json': { schema: 1, byond_version: 516, byond_build: 1694, map: 'Runtime Station',
          fps: 20, tick_lag: 0.5, delta_time: 2, warmup: 4, rounds: 8, clients: 0, nearby_player: 1, timings_profiled: 0 },
        'unit_tests.json': { [testName]: { status: 0 } },
      };
      for (const [cohort, profile] of Object.entries(profiles)) files['human_life_profile_' + cohort + '.json'] = profile;
      for (const [file, data] of Object.entries(files)) fs.writeFileSync(path.join(target, file), JSON.stringify(data));
    }
  }
  const args = ['tools/life_bench/run.mjs', 'compare', path.join(directory, 'master'), path.join(directory, 'candidate'), path.join(directory, 'comparison.json')];
  execFileSync(process.execPath, args, { stdio: 'pipe' });
  const result = JSON.parse(fs.readFileSync(path.join(directory, 'comparison.json'), 'utf8'));
  assert.equal(result.ipc_100.candidate_p50_us, 130);
  const missingProfile = path.join(directory, 'candidate/1/human_life_profile_ipc_100.json');
  fs.unlinkSync(missingProfile);
  args[args.length - 1] = path.join(directory, 'invalid.json');
  assert.throws(() => execFileSync(process.execPath, args, { stdio: 'pipe' }));
  assert.equal(fs.existsSync(args[args.length - 1]), false);
});
