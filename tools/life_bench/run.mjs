import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import crypto from 'node:crypto';
import { spawn, execFileSync } from 'node:child_process';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { cleanRun, failedTests } from '../ci/dm_test_results.mjs';
import { summarizeGcLogs } from '../ci/dm_gc_report.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const testName = '/datum/unit_test/human_life_benchmark';
const cohorts = { human_50: 50, human_100: 100, human_200: 200, ipc_100: 100, mixed: 100, damaged: 100, species: 100, organ: 100 };
const readJson = (file) => JSON.parse(fs.readFileSync(file, 'utf8'));
const hash = (file) => crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex');
const git = (directory, ...args) => execFileSync('git', args, { cwd: directory, encoding: 'utf8', windowsHide: true });
const median = (values) => {
  const sorted = values.slice().sort((a, b) => a - b);
  const middle = Math.floor(sorted.length / 2);
  return sorted.length % 2 ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) / 2;
};

export function validateMeasurements(report, profiles) {
  if (!report || Object.keys(report).sort().join() !== Object.keys(cohorts).sort().join()) {
    throw new Error('Неполный набор нагрузок Life');
  }
  for (const [cohort, bodies] of Object.entries(cohorts)) {
    const row = report[cohort];
    if (row?.bodies !== bodies || row.calls !== bodies * 8) throw new Error('Неверное число вызовов: ' + cohort);
    for (const field of ['mean_us', 'p10_us', 'p50_us', 'p90_us', 'max_us', 'subscriptions']) {
      if (!Number.isFinite(row[field]) || row[field] < 0) throw new Error('Недопустимый замер ' + cohort + '.' + field);
    }
    if (row.p10_us > row.p50_us || row.p50_us > row.p90_us || row.p90_us > row.max_us) {
      throw new Error('Перепутаны процентили: ' + cohort);
    }
    const profile = profiles[cohort];
    if (!Array.isArray(profile) || !profile.length) throw new Error('Нет профиля: ' + cohort);
    // У переходов измеряется set_species/Insert; Life в их профиле не вызывается.
    if (!['species', 'organ'].includes(cohort)) {
      const calls = profile.filter((row) => /\/Life$/.test(row.name)).map((row) => row.calls);
      if (Math.max(...calls) !== bodies * 8) throw new Error('Профиль не соответствует замеру Life: ' + cohort);
    }
  }
}

export function validateRun(manifest, results) {
  const failed = failedTests(results);
  if (!cleanRun(manifest.world, failed) || Object.keys(results).length !== 1 || results[testName]?.status !== 0) {
    throw new Error('Мир бенчмарка не завершился чисто или исполнил посторонние тесты');
  }
  if (manifest.gc?.warnfail !== 0 || manifest.gc?.harddels !== 0 || manifest.runtimeErrors !== 0) {
    throw new Error('В мире бенчмарка есть runtime, warnfail или harddel');
  }
  if (!manifest.shutdownComplete || !manifest.sourceUnchanged) throw new Error('Незавершённый или изменённый во время замера снимок');
}

// Экспортируется только первый условный блок бенчмарка, без регрессионных тестов ветки.
export function benchmarkSource(text) {
  const lines = text.replaceAll('\r\n', '\n').split('\n');
  if (!/^#if/.test(lines[0])) throw new Error('Не найден начальный блок бенчмарка');
  let depth = 0;
  for (let index = 0; index < lines.length; index++) {
    if (/^#if(?:def|ndef)?\b/.test(lines[index])) depth++;
    if (/^#endif\b/.test(lines[index]) && --depth === 0) return lines.slice(0, index + 1).join('\n') + '\n';
  }
  throw new Error('Незакрытый условный блок бенчмарка');
}

// Проверка консервативна: даже изменение неиспользуемой карты требует новой сборки.
export function checkBuild(artifact, sourceFiles, projectText) {
  const base = artifact.replace(/\.dmb$/i, '');
  if (base === artifact || !path.basename(base).startsWith('tgstation.test.hermetic.')) throw new Error('Требуется hermetic test DMB');
  const builtProject = fs.readFileSync(base + '.dme', 'utf8').replaceAll('\r\n', '\n');
  const sourceProject = projectText.replaceAll('\r\n', '\n');
  if (builtProject !== sourceProject) throw new Error('DME сборки не совпадает с текущим проектом');
  // Штатный сборщик включает defines во временный .m.dme, а в имени DMB оставляет их SHA-256.
  const defines = ['CBT', 'CIBUILDING', 'HUMAN_LIFE_BENCH_LOAD', 'LOWMEMORYMODE', 'UNIT_TEST_PROFILE_HERMETIC'].sort();
  const signature = crypto.createHash('sha256').update(JSON.stringify(defines)).digest('hex').slice(0, 12);
  if (path.basename(base) !== 'tgstation.test.hermetic.' + signature) {
    throw new Error('Требуется только HUMAN_LIFE_BENCH_LOAD со штатными hermetic defines');
  }
  const builtAt = fs.statSync(artifact).mtimeMs;
  fs.accessSync(base + '.rsc');
  const stale = sourceFiles.find((file) => fs.statSync(file).mtimeMs > builtAt);
  if (stale) throw new Error('Устаревшая DMB: новее исходник ' + stale);
  return defines;
}

function sourceSnapshot(directory = root) {
  const files = git(directory, 'ls-files', '-z', '--cached', '--others', '--exclude-standard').split('\0')
    .filter((file) => /\.(dm|dme|dmm|dmi|dmf|dll|so)$/.test(file) || file === 'dependencies.sh').sort();
  const digest = crypto.createHash('sha256');
  for (const file of files) {
    const stat = fs.statSync(path.join(directory, file));
    digest.update(JSON.stringify([file, stat.size, stat.mtimeMs]));
  }
  return { files: files.map((file) => path.join(directory, file)), fingerprint: digest.digest('hex') };
}

async function capture(artifactArg, destinationArg) {
  const artifact = path.resolve(root, artifactArg);
  const snapshot = path.dirname(artifact);
  const destination = path.resolve(root, destinationArg);
  const before = sourceSnapshot(snapshot);
  const defines = checkBuild(artifact, before.files, fs.readFileSync(path.join(snapshot, 'tgstation.dme'), 'utf8'));
  if (fs.existsSync(destination)) throw new Error('Каталог результата уже существует');
  fs.mkdirSync(path.join(root, 'data'), { recursive: true });
  const lock = path.join(root, 'data/life_benchmark.lock');
  const lease = fs.openSync(lock, 'wx');
  try {
    fs.mkdirSync(destination, { recursive: true });
    const instance = 'life-benchmark-' + crypto.randomUUID();
    const directory = path.join(snapshot, 'data/logs', instance);
    fs.mkdirSync(directory, { recursive: true });
    const testList = path.join(directory, 'tests.txt');
    fs.writeFileSync(testList, testName + '\n');
    const artifactHash = hash(artifact);
    const benchmarkHash = crypto.createHash('sha256').update(benchmarkSource(fs.readFileSync(path.join(snapshot, 'code/modules/unit_tests/human_life_perf.dm'), 'utf8'))).digest('hex');
    const rustHash = hash(path.join(snapshot, process.platform === 'win32' ? 'rust_g.dll' : 'librust_g.so'));
    const { getDreamDaemonPath, dreamDaemonArguments } = await import('../build/lib/byond.js');
    const executable = await getDreamDaemonPath();
    const output = fs.createWriteStream(path.join(directory, 'world.out.log'));
    const started = Date.now();
    let timedOut = false;
    const child = spawn(executable, dreamDaemonArguments(artifact, '-close', '-invisible', '-trusted', '-verbose', '-ip', '127.0.0.1', '-params',
      'log-directory=' + instance + '&unit-test-list=' + encodeURIComponent(testList)),
    { cwd: snapshot, stdio: ['ignore', 'pipe', 'pipe'], windowsHide: true });
    child.stdout.on('data', (chunk) => output.write(chunk));
    child.stderr.on('data', (chunk) => output.write(chunk));
    const deadline = setTimeout(() => { timedOut = true; child.kill('SIGKILL'); }, 20 * 60_000);
    let outcome;
    try {
      outcome = await new Promise((resolve, reject) => {
        child.once('error', reject);
        child.once('close', (exit, signal) => resolve({ exit, signal }));
      });
    }
    finally {
      clearTimeout(deadline);
      await new Promise((resolve) => output.end(resolve));
    }
    const stdout = fs.readFileSync(path.join(directory, 'world.out.log'), 'utf8');
    const readLog = (name) => fs.existsSync(path.join(directory, name)) ? fs.readFileSync(path.join(directory, name), 'utf8') : null;
    const runtime = readLog('runtime.log');
    const harddels = readLog('harddels.log');
    const manifest = {
      schema: 1, head: git(snapshot, 'rev-parse', 'HEAD').trim(), dirty: git(snapshot, 'status', '--porcelain').trim().length > 0,
      artifact: path.basename(artifact), artifactSha256: artifactHash, benchmarkSha256: benchmarkHash, rustSha256: rustHash,
      defines, sourceFingerprint: before.fingerprint,
      sourceUnchanged: before.fingerprint === sourceSnapshot(snapshot).fingerprint && artifactHash === hash(artifact),
      machine: { host: os.hostname(), platform: process.platform, arch: process.arch, cpu: os.cpus()[0]?.model, cpuCount: os.cpus().length },
      started: new Date(started).toISOString(), finished: new Date().toISOString(),
      world: { ...outcome, timed_out: timedOut, clean: fs.existsSync(path.join(directory, 'clean_run.lk')) },
      shutdownComplete: stdout.includes('Shutdown complete'),
      runtimeErrors: runtime === null ? null : (runtime.match(/runtime error:/gi) || []).length,
      gc: summarizeGcLogs(runtime, harddels),
    };
    fs.writeFileSync(path.join(directory, 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n');
    fs.cpSync(directory, destination, { recursive: true });
    const run = loadRun(destination);
    console.log(JSON.stringify({ destination, head: run.manifest.head, elapsedSeconds: (Date.now() - started) / 1000 }));
  }
  finally {
    fs.closeSync(lease);
    fs.unlinkSync(lock);
  }
}

export function loadRun(directory) {
  const manifest = readJson(path.join(directory, 'manifest.json'));
  if (manifest.schema !== 1) throw new Error('Неизвестная схема результата');
  const results = readJson(path.join(directory, 'unit_tests.json'));
  validateRun(manifest, results);
  const report = readJson(path.join(directory, 'human_life_load.json'));
  const conditions = readJson(path.join(directory, 'human_life_conditions.json'));
  if (conditions?.schema !== 1 || !Number.isFinite(conditions.byond_version) || !Number.isFinite(conditions.byond_build)
    || typeof conditions.map !== 'string' || !conditions.map
    || ![conditions.fps, conditions.tick_lag, conditions.delta_time].every((value) => Number.isFinite(value) && value > 0)
    || conditions.warmup !== 4 || conditions.rounds !== 8
    || conditions.clients !== 0 || conditions.nearby_player !== 1 || conditions.timings_profiled !== 0) {
    throw new Error('Неполные или неожиданные условия DM-бенчмарка');
  }
  const profiles = Object.fromEntries(Object.keys(cohorts).map((cohort) => [cohort, readJson(path.join(directory, 'human_life_profile_' + cohort + '.json'))]));
  validateMeasurements(report, profiles);
  return { manifest, report, conditions, profiles };
}

export function compareRuns(baseline, candidate) {
  if (baseline.length < 3 || baseline.length !== candidate.length) throw new Error('Нужны не менее трёх пар миров');
  const runs = baseline.flatMap((run, index) => [run, candidate[index]]);
  const reference = runs[0];
  for (let index = 0; index < runs.length; index++) {
    const run = runs[index];
    for (const field of ['benchmarkSha256', 'rustSha256', 'defines', 'machine']) {
      if (JSON.stringify(run.manifest[field]) !== JSON.stringify(reference.manifest[field])) throw new Error('Несопоставимые условия: ' + field);
    }
    if (JSON.stringify(run.conditions) !== JSON.stringify(reference.conditions)) throw new Error('Различаются условия внутри DM-мира');
    if (!Number.isFinite(Date.parse(run.manifest.started)) || !Number.isFinite(Date.parse(run.manifest.finished))) throw new Error('Нет времени запуска');
    if (Date.parse(run.manifest.finished) <= Date.parse(run.manifest.started)) throw new Error('Некорректная длительность мира');
    if (index && Date.parse(run.manifest.started) < Date.parse(runs[index - 1].manifest.finished)) throw new Error('Миры пересекаются или пары идут не по порядку');
  }
  for (const series of [baseline, candidate]) {
    if (new Set(series.map(({ manifest }) => manifest.artifactSha256)).size !== 1) throw new Error('В одной серии разные DMB');
    if (new Set(series.map(({ manifest }) => manifest.sourceFingerprint)).size !== 1) throw new Error('Внутри серии менялись исходники');
  }
  return Object.fromEntries(Object.keys(cohorts).map((cohort) => {
    const a = median(baseline.map(({ report }) => report[cohort].p50_us));
    const b = median(candidate.map(({ report }) => report[cohort].p50_us));
    return [cohort, { baseline_p50_us: a, candidate_p50_us: b, ratio: a > 0 ? b / a : null,
      baseline_p90_us: median(baseline.map(({ report }) => report[cohort].p90_us)),
      candidate_p90_us: median(candidate.map(({ report }) => report[cohort].p90_us)) }];
  }));
}

async function main() {
  const [command, ...args] = process.argv.slice(2);
  if (command === 'export' && args.length === 1) {
    fs.writeFileSync(args[0], benchmarkSource(fs.readFileSync(path.join(root, 'code/modules/unit_tests/human_life_perf.dm'), 'utf8')), { flag: 'wx' });
    return;
  }
  if (command === 'capture' && args.length === 2) return capture(...args);
  if (command === 'compare' && args.length === 3) {
    const [baselineRoot, candidateRoot, output] = args;
    const directories = (directory) => fs.readdirSync(directory, { withFileTypes: true }).filter((entry) => entry.isDirectory())
      .map((entry) => loadRun(path.join(directory, entry.name))).sort((a, b) => a.manifest.started.localeCompare(b.manifest.started));
    const result = compareRuns(directories(baselineRoot), directories(candidateRoot));
    fs.writeFileSync(output, JSON.stringify(result, null, 2) + '\n', { flag: 'wx' });
    console.table(result);
    return;
  }
  throw new Error('Команды: export <новый DM-фрагмент> | capture <готовая DMB> <новый каталог> | compare <серия master> <серия ветки> <новый JSON>');
}

if (process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href) {
  main().catch((error) => { console.error(error.message); process.exitCode = 1; });
}
