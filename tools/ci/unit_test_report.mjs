#!/usr/bin/env node
// Collects the results of every CI test world: checks that the hermetic shards ran
// each test exactly once, writes failures, flaky tests and map start times to the job
// summary, and refreshes the history files the next run compares with.
//
// Usage: node tools/ci/unit_test_report.mjs <results dir> <durations json> <map init times json>

import fs from 'node:fs';
import path from 'node:path';
import { canRetry, cleanRun, FAILED, failedTests, finished, PASSED, passedRetry, SKIPPED } from './dm_test_results.mjs';
import { gcSummary, summarizeGcLogs } from './dm_gc_report.mjs';

// A clock step back counts as a midnight and adds a day to one test, such times are dropped.
const MAX_TEST_WALL = 3600;
const SKIPPED_BY_PROFILE = 'Skipped by unit test profile';
const HERMETIC_SHARD = /^ci-hermetic-shard\d+$/;
const MAP_WORLD = /^ci-full-map-(.+)$/;
const RETRY_SUFFIX = '-retry';
// Runners differ by tens of percent, only a slowdown above both limits is marked.
const SLOWER_RATIO = 1.25;
const SLOWER_SECONDS = 10;

const [resultsRoot, durationsFile, initTimesFile] = process.argv.slice(2);
if (!resultsRoot || !durationsFile || !initTimesFile) {
  console.error('Usage: unit_test_report.mjs <results dir> <durations json> <map init times json>');
  process.exit(2);
}

const readJson = (file, fallback) => {
  try {
    return JSON.parse(fs.readFileSync(file, 'utf-8'));
  }
  catch {
    return fallback;
  }
};

const findWorlds = (directory) => fs.readdirSync(directory, { withFileTypes: true })
  .flatMap((entry) => {
    const entryPath = path.join(directory, entry.name);
    if (entry.isDirectory()) {
      return findWorlds(entryPath);
    }
    return entry.name === 'unit_tests.json' || entry.name === 'world.json' ? [directory] : [];
  });

const allWorlds = new Map();
const readLog = (directory, name) => {
  const file = path.join(directory, name);
  return fs.existsSync(file) ? fs.readFileSync(file, 'utf8') : null;
};
for (const directory of new Set(fs.existsSync(resultsRoot) ? findWorlds(resultsRoot) : [])) {
  const results = readJson(path.join(directory, 'unit_tests.json'), null);
  allWorlds.set(path.basename(directory), {
    name: path.basename(directory),
    results,
    failed: failedTests(results),
    info: readJson(path.join(directory, 'world.json'), null),
    gc: summarizeGcLogs(readLog(directory, 'runtime.log'), readLog(directory, 'harddels.log')),
  });
}
const worlds = [...allWorlds.values()]
  .filter((world) => !world.name.endsWith(RETRY_SUFFIX))
  .sort((a, b) => a.name.localeCompare(b.name, 'en', { numeric: true }));

const termination = ({ info, failed }) => {
  if (!info) return 'нет world.json';
  if (info.timed_out) return 'таймаут';
  if (info.signal) return 'сигнал ' + info.signal;
  if (!finished(info)) return 'код выхода: ' + info.exit;
  if (failed === null) return 'отсутствует или повреждён unit_tests.json';
  if (!info.clean) return 'нет clean_run.lk';
  return failed.length ? 'есть отказы при clean_run.lk' : 'штатно';
};

const summary = ['## Юнит-тесты', '', '| Мир | Прошло | Упало | Завершение |', '| --- | ---: | ---: | --- |'];
const failures = [];
const flaky = [];
let incomplete = false;
for (const world of worlds) {
  const entries = Object.entries(world.results || {});
  const failed = entries.filter(([, result]) => result?.status === FAILED);
  const retry = allWorlds.get(world.name + RETRY_SUFFIX);
  const recovered = canRetry(world.info, world.failed) && passedRetry(retry?.info, world.failed, retry?.results);
  const accepted = recovered || cleanRun(world.info, world.failed);
  incomplete ||= !accepted;
  let verdict = recovered ? 'прошёл при повторе' : termination(world);
  if (retry && !recovered) {
    const reason = !canRetry(world.info, world.failed) ? 'исходный мир нельзя повторять'
      : cleanRun(retry.info, retry.failed) ? 'не все исходные тесты прошли' : termination(retry);
    verdict += '; повтор не принят: ' + reason;
  }
  summary.push(`| ${world.name} | ${entries.filter(([, result]) => result?.status === PASSED).length} | ${failed.length} | ${verdict} |`);
  for (const [name, result] of failed) {
    const entry = { world: world.name, name, message: typeof result.message === 'string' ? result.message : '' };
    if (recovered) {
      flaky.push(entry);
    }
    else {
      failures.push(entry);
    }
  }
}

const shards = worlds.filter((world) => HERMETIC_SHARD.test(world.name));
const problems = [];
if (shards.length === 0) {
  problems.push('Ни один hermetic-шард не прислал результатов.');
}
const runs = new Map();
for (const shard of shards) {
  for (const [name, result] of Object.entries(shard.results || {})) {
    if (!result || (result.status === SKIPPED && result.message === SKIPPED_BY_PROFILE)) continue;
    if (!runs.has(name)) {
      runs.set(name, []);
    }
    if (result.status === PASSED || result.status === FAILED) {
      runs.get(name).push(shard.name);
    }
  }
}
for (const [name, ranIn] of runs) {
  if (ranIn.length === 0) {
    problems.push(`${name} не прошёл ни в одном шарде.`);
  }
  else if (ranIn.length > 1) {
    problems.push(`${name} прошёл в нескольких шардах: ${ranIn.join(', ')}.`);
  }
}

const reasons = (message) => message.split('\n').slice(1).map((line) => line.trim()).join('\n');
const details = (entry) => [
  `<details><summary><b>${entry.world}</b> <code>${entry.name}</code></summary>`, '', '```', reasons(entry.message), '```', '</details>',
];
if (failures.length > 0) {
  summary.push('', '### Упавшие тесты', '');
  failures.forEach((entry) => summary.push(...details(entry)));
}
if (flaky.length > 0) {
  summary.push('', '### Нестабильные тесты', '', 'Упали, но прошли при повторе в новом мире. Прогон из-за них не красный, но тест стоит починить.', '');
  flaky.forEach((entry) => summary.push(...details(entry)));
}
if (problems.length > 0) {
  summary.push('', '### Покрытие шардов', '');
  summary.push(...problems.slice(0, 50).map((problem) => `- ${problem}`));
  if (problems.length > 50) {
    summary.push(`- ...и ещё ${problems.length - 50}`);
  }
}

summary.push(...gcSummary([...allWorlds.values()]));

const pastInitTimes = readJson(initTimesFile, {});
const initTimes = {};
for (const world of worlds) {
  const map = MAP_WORLD.exec(world.name)?.[1];
  if (map && typeof world.info?.init_seconds === 'number') {
    initTimes[map] = world.info.init_seconds;
  }
}
if (Object.keys(initTimes).length > 0) {
  summary.push('', '### Старт карт', '', '| Карта | Старт, с | На master, с | Разница |', '| --- | ---: | ---: | ---: |');
  for (const [map, seconds] of Object.entries(initTimes).sort(([a], [b]) => a.localeCompare(b))) {
    const past = pastInitTimes[map];
    let change = '-';
    if (typeof past === 'number' && past > 0) {
      const percent = Math.round((seconds / past - 1) * 100);
      change = `${percent > 0 ? '+' : ''}${percent}%`;
      if (seconds > past * SLOWER_RATIO && seconds - past > SLOWER_SECONDS) {
        change = `**${change}**`;
      }
    }
    summary.push(`| ${map} | ${seconds.toFixed(1)} | ${typeof past === 'number' ? past.toFixed(1) : '-'} | ${change} |`);
  }
}

const text = summary.join('\n') + '\n';
if (process.env.GITHUB_STEP_SUMMARY) {
  fs.appendFileSync(process.env.GITHUB_STEP_SUMMARY, text);
}
console.log(text);

const durations = readJson(durationsFile, {});
for (const shard of shards) {
  for (const [name, result] of Object.entries(shard.results || {})) {
    if (typeof result?.wall === 'number' && result.wall >= 0 && result.wall < MAX_TEST_WALL) {
      durations[name] = Math.round(result.wall * 1000) / 1000;
    }
  }
}
for (const [file, data] of [[durationsFile, durations], [initTimesFile, { ...pastInitTimes, ...initTimes }]]) {
  fs.mkdirSync(path.dirname(path.resolve(file)), { recursive: true });
  fs.writeFileSync(file, JSON.stringify(data, null, 1));
}

// GitHub shows ten error annotations per step, the rest is in the summary above.
for (const problem of problems.slice(0, 10)) {
  console.log(`::error title=Покрытие шардов::${problem}`);
}
if (problems.length > 10) {
  console.log(`::error title=Покрытие шардов::Всего проблем: ${problems.length}, список в сводке прогона.`);
}
process.exitCode = incomplete || problems.length > 0 ? 1 : 0;
