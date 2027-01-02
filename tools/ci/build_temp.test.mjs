import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import test from 'node:test';
import { withWindowsBuildTemp } from '../build/lib/build-temp.js';

const fixture = (context) => {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bluemoon-build-temp-test-'));
  context.after(() => fs.rmSync(root, { recursive: true, force: true }));
  return {
    root,
    options: {
      platform: 'win32',
      environment: {
        ...process.env,
        LOCALAPPDATA: path.join(root, 'Local с пробелами'),
        Temp: path.join(root, 'original-temp'),
        Tmp: path.join(root, 'original-tmp'),
        TEMP: path.join(root, 'original-temp-uppercase'),
        BUILD_TEMP_TEST: 'сохранённое значение',
      },
    },
  };
};

test('другие платформы сохраняют штатное окружение без LOCALAPPDATA', async () => {
  const value = await withWindowsBuildTemp((environment) => {
    assert.equal(environment, undefined);
    return 17;
  }, { platform: 'linux', environment: {} });
  assert.equal(value, 17);
});

test('Windows отклоняет отсутствующий и относительный LOCALAPPDATA', async () => {
  for (const environment of [{}, { LOCALAPPDATA: 'relative-directory' }]) {
    await assert.rejects(
      withWindowsBuildTemp(() => assert.fail('Сборка не должна запускаться'), { platform: 'win32', environment }),
      /абсолютный путь LOCALAPPDATA/,
    );
  }
});

test('дочерний Node использует отдельный LocalLow, окружение родителя неизменно', async (context) => {
  const { root, options } = fixture(context);
  const original = { ...options.environment };
  const parentTemp = process.env.TEMP;
  const parentTmp = process.env.TMP;
  const exitListeners = process.listenerCount('exit');
  let directory;
  const value = await withWindowsBuildTemp((environment) => {
    assert.equal(process.listenerCount('exit'), exitListeners + 1);
    directory = environment.TEMP;
    assert.equal(environment.TMP, directory);
    assert.equal(path.dirname(directory), path.join(root, 'LocalLow', 'MOLOT-BlueMoon-Station'));
    assert.deepEqual(Object.keys(environment).filter((key) => /^(temp|tmp)$/i.test(key)).sort(), ['TEMP', 'TMP']);
    assert.equal(environment.PATH, original.PATH);
    const child = spawnSync(process.execPath, ['-e', `
      const fs = require('node:fs');
      const os = require('node:os');
      const path = require('node:path');
      const file = path.join(process.env.TEMP, 'проверка.txt');
      fs.writeFileSync(file, process.env.BUILD_TEMP_TEST);
      const value = fs.readFileSync(file, 'utf8');
      fs.unlinkSync(file);
      console.log(JSON.stringify({ directory: os.tmpdir(), configuredTemp: process.env.TEMP, value }));
    `], { env: environment, encoding: 'utf8', windowsHide: true });
    assert.equal(child.status, 0, child.stderr);
    const result = JSON.parse(child.stdout);
    assert.equal(path.normalize(result.configuredTemp), path.normalize(directory));
    if (process.platform === 'win32') {
      assert.equal(path.normalize(result.directory), path.normalize(directory));
    }
    assert.equal(result.value, original.BUILD_TEMP_TEST);
    return 23;
  }, options);
  assert.equal(value, 23);
  assert.equal(fs.existsSync(directory), false);
  assert.deepEqual(options.environment, original);
  assert.equal(process.env.TEMP, parentTemp);
  assert.equal(process.env.TMP, parentTmp);
  assert.equal(process.listenerCount('exit'), exitListeners);
});

test('параллельные сборки получают разные каталоги и не удаляют соседние файлы', async (context) => {
  const { root, options } = fixture(context);
  const preserved = path.join(root, 'keep.txt');
  fs.writeFileSync(preserved, 'не удалять');
  const directories = [];
  let release;
  const ready = new Promise((resolve) => { release = resolve; });
  await Promise.all([0, 1].map(() => withWindowsBuildTemp(async (environment) => {
    directories.push(environment.TEMP);
    if (directories.length === 2) release();
    await ready;
    assert.notEqual(directories[0], directories[1]);
    assert.ok(directories.every((directory) => fs.existsSync(directory)));
  }, options)));
  assert.ok(directories.every((directory) => !fs.existsSync(directory)));
  assert.equal(fs.readFileSync(preserved, 'utf8'), 'не удалять');
});

test('отказ сборки сохраняет исходную ошибку и очищает свой каталог', async (context) => {
  const { options } = fixture(context);
  const expected = new Error('исходный отказ сборки');
  const exitListeners = process.listenerCount('exit');
  let directory;
  await assert.rejects(withWindowsBuildTemp((environment) => {
    directory = environment.TEMP;
    fs.writeFileSync(path.join(directory, 'interrupted.txt'), 'остаток');
    throw expected;
  }, options), (error) => error === expected);
  assert.equal(fs.existsSync(directory), false);
  assert.equal(process.listenerCount('exit'), exitListeners);
});

test('ошибка очистки предупреждает о каталоге и не скрывает результат сборки', async (context) => {
  const { options } = fixture(context);
  const expected = new Error('исходный отказ');
  const warnings = [];
  const remove = fs.rmSync;
  const mocked = context.mock.method(fs, 'rmSync', () => {
    throw new Error('каталог занят');
  });
  try {
    assert.equal(await withWindowsBuildTemp(() => 31, { ...options, warn: (message) => warnings.push(message) }), 31);
    await assert.rejects(
      withWindowsBuildTemp(() => { throw expected; }, { ...options, warn: (message) => warnings.push(message) }),
      (error) => error === expected,
    );
  } finally {
    mocked.mock.restore();
  }
  assert.equal(fs.rmSync, remove);
  assert.equal(warnings.length, 2);
  assert.ok(warnings.every((message) => message.includes('tgui-') && message.includes('каталог занят')));
});

test('синхронный выход с обработчиками Juke очищает каталог до завершения callback', (context) => {
  const { root, options } = fixture(context);
  const preserved = path.join(root, 'keep.txt');
  fs.writeFileSync(preserved, 'не удалять');
  const child = spawnSync(process.execPath, ['--input-type=module', '-e', `
    import fs from 'node:fs';
    import path from 'node:path';
    const { withWindowsBuildTemp } = await import(process.argv[1]);
    await import(process.argv[2]);
    await withWindowsBuildTemp((environment) => {
      fs.writeFileSync(path.join(environment.TEMP, 'interrupted.txt'), 'остаток');
      fs.writeSync(1, JSON.stringify({ directory: environment.TEMP }));
      process.exit(23);
    }, { platform: 'win32', environment: { ...process.env, LOCALAPPDATA: process.argv[3] } });
    throw new Error('callback не должен завершиться');
  `, new URL('../build/lib/build-temp.js', import.meta.url).href,
  new URL('../build/juke/index.js', import.meta.url).href, options.environment.LOCALAPPDATA], {
    encoding: 'utf8', windowsHide: true,
  });
  assert.equal(child.status, 23, child.stderr);
  const { directory } = JSON.parse(child.stdout);
  assert.equal(path.dirname(directory), path.join(root, 'LocalLow', 'MOLOT-BlueMoon-Station'));
  assert.equal(fs.existsSync(directory), false);
  assert.equal(fs.readFileSync(preserved, 'utf8'), 'не удалять');
});
