const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { test } = require('node:test');
const { pathToFileURL } = require('node:url');
const { crc32, inflateSync } = require('node:zlib');
const crypto = require('node:crypto');
const { DownloadError, download, selectCompatibleRenderer } = require('./renderer.cjs');

const root = path.resolve(__dirname, '../..');
const manifest = 'code/modules/asset_cache/assets/nanomaps.dm';
const image = 'icons/_nanomaps/nanomap-test-z1.png';
const secondImage = 'icons/_nanomaps/nanomap-test-z2.png';
const fakeManifest = `/datum/asset/simple/nanomaps\n\tassets = list(\n\t\t"first.png" = '${image}',\n\t\t"second.png" = '${secondImage}',\n\t)\n`;

function fixture(t) {
  const parent = path.join(root, 'data');
  fs.mkdirSync(parent, { recursive: true });
  const directory = fs.mkdtempSync(path.join(parent, 'nanomaps-ci-'));
  t.after(() => {
    // Удаляем только созданный этим тестом каталог непосредственно внутри data.
    assert.equal(path.dirname(directory), parent);
    assert.ok(path.basename(directory).startsWith('nanomaps-ci-'));
    fs.rmSync(directory, { recursive: true, force: true });
  });
  const write = (name, contents) => {
    const filename = path.join(directory, name);
    fs.mkdirSync(path.dirname(filename), { recursive: true });
    fs.writeFileSync(filename, contents);
  };
  write('SpacemanDMM.toml', '');
  write('_maps/test.json', '{"map_path": "map_files", "map_file": "test.dmm"}');
  write('_maps/map_files/test.dmm', '');
  write('_maps/map_files/generic/ruin.dmm', '');
  write('icons/test.dmi', '');
  write('modular_test/icons/test.dmi', '');
  write('tools/nanomaps/renderer.cjs', '');
  write(manifest, fakeManifest);
  // Подменяем только дорогой рендер; проверяется настоящая цель NanoMap и механизм Juke.
  write('tools/nanomaps/render.cjs', `
    const fs = require('node:fs');
    fs.mkdirSync('icons/_nanomaps', { recursive: true });
    fs.mkdirSync('code/modules/asset_cache/assets', { recursive: true });
    fs.writeFileSync(${JSON.stringify(manifest)}, ${JSON.stringify(fakeManifest)});
    fs.writeFileSync(${JSON.stringify(image)}, 'png');
    fs.writeFileSync(${JSON.stringify(secondImage)}, 'png');
    fs.appendFileSync('renders.txt', 'render\\n');
  `);
  const targetUrl = pathToFileURL(path.join(root, 'tools/build/lib/nanomaps.js')).href;
  const jukeUrl = pathToFileURL(path.join(root, 'tools/build/juke/index.js')).href;
  write('build.mjs', `
    import Juke from ${JSON.stringify(jukeUrl)};
    export { NanomapsTarget } from ${JSON.stringify(targetUrl)};
    Juke.chdir('.', import.meta.url);
    Juke.setup({ file: import.meta.url }).then(code => process.exit(code));
  `);
  const run = (expectedStatus = 0) => {
    const result = spawnSync(process.execPath, ['build.mjs', 'nanomaps'], {
      cwd: directory,
      encoding: 'utf8',
      timeout: 30000,
      env: { ...process.env, PATH: `${path.dirname(process.execPath)}${path.delimiter}${process.env.PATH || ''}` },
    });
    assert.equal(result.error, undefined);
    assert.equal(result.status, expectedStatus, result.stdout + result.stderr);
    return result;
  };
  const renders = () => fs.readFileSync(path.join(directory, 'renders.txt'), 'utf8').split('render').length - 1;
  const change = name => {
    write(name, 'changed');
    // Не полагаемся на разрешение файловых меток времени и скорость выполнения CI.
    const future = new Date(Date.now() + 2000);
    fs.utimesSync(path.join(directory, name), future, future);
  };
  return { directory, run, renders, change };
}

test('чистая копия: PNG из манифеста создаются, повторная сборка пропускает рендер', t => {
  const f = fixture(t);
  f.run();
  assert.ok(fs.existsSync(path.join(f.directory, image)));
  assert.ok(fs.existsSync(path.join(f.directory, secondImage)));
  f.run();
  assert.equal(f.renders(), 1);
});

test('обычные правки DM и DME не запускают рендер', t => {
  const f = fixture(t);
  f.run();
  f.change('code/unrelated.dm');
  f.change('modular_test/code/unrelated.dm');
  f.change('tgstation.dme');
  f.run();
  assert.equal(f.renders(), 1);
});

test('правка карты вне _maps/*.json не запускает рендер', t => {
  const f = fixture(t);
  f.run();
  f.change('_maps/map_files/generic/ruin.dmm');
  f.run();
  assert.equal(f.renders(), 1);
});

test('пересборка не трогает метки времени готовых PNG', t => {
  const f = fixture(t);
  f.run();
  // Рендер с неизменным результатом не переписывает PNG; Juke касается только штампа.
  fs.writeFileSync(path.join(f.directory, 'tools/nanomaps/render.cjs'), "require('node:fs').appendFileSync('renders.txt', 'render\\n');\n");
  const past = new Date(Date.now() - 60000);
  fs.utimesSync(path.join(f.directory, image), past, past);
  const originalMtime = fs.statSync(path.join(f.directory, image)).mtimeMs;
  f.change('_maps/map_files/test.dmm');
  f.run();
  assert.equal(f.renders(), 2);
  assert.equal(fs.statSync(path.join(f.directory, image)).mtimeMs, originalMtime);
});

test('манифест пишется только при изменениях и сохраняет CRLF', t => {
  const { writeIfChanged } = require('./render.cjs');
  const f = fixture(t);
  const file = path.join(f.directory, 'manifest.dm');
  fs.writeFileSync(file, 'a\r\nb\r\n');
  const past = new Date(Date.now() - 60000);
  fs.utimesSync(file, past, past);
  const originalMtime = fs.statSync(file).mtimeMs;
  assert.equal(writeIfChanged(file, 'a\nb\n'), false);
  assert.equal(fs.statSync(file).mtimeMs, originalMtime);
  assert.equal(writeIfChanged(file, 'a\nc\n'), true);
  assert.equal(fs.readFileSync(file, 'utf8'), 'a\r\nc\r\n');
  const png = path.join(f.directory, 'same.png');
  fs.writeFileSync(png, Buffer.from([1, 2, 3]));
  assert.equal(writeIfChanged(png, Buffer.from([1, 2, 3])), false);
  assert.equal(writeIfChanged(png, Buffer.from([1, 2, 4])), true);
});

test('LOWMEMORYMODE: манифест не ссылается на PNG, сборка не требует NanoMap', t => {
  const { buildManifest } = require('./render.cjs');
  const source = buildManifest([{ key: 'map_files/test.dmm', width: 10, height: 20, names: ['nanomap-test-z1.png'] }]);
  const guarded = source.slice(source.indexOf('#ifndef LOWMEMORYMODE'), source.indexOf('#else'));
  assert.ok(guarded.includes("'icons/_nanomaps/nanomap-test-z1.png'"));
  assert.ok(!source.slice(source.indexOf('#else')).includes('icons/_nanomaps'));

  // Импорт Juke держит процесс открытым, поэтому проверка идёт в отдельном Node.
  const targetUrl = pathToFileURL(path.join(root, 'tools/build/lib/nanomaps.js')).href;
  const isLowMemoryBuild = (defines, file) => {
    const result = spawnSync(process.execPath, ['--input-type=module', '-e', `
      import { isLowMemoryBuild } from ${JSON.stringify(targetUrl)};
      console.log(isLowMemoryBuild(${JSON.stringify(defines)}, ${JSON.stringify(file)}));
      process.exit(0);
    `], { encoding: 'utf8', timeout: 30000 });
    assert.equal(result.status, 0, result.stderr);
    return result.stdout.trim() === 'true';
  };
  const f = fixture(t);
  const basemap = path.join(f.directory, '_basemap.dm');
  fs.writeFileSync(basemap, '//#define LOWMEMORYMODE //uncomment this\r\n');
  assert.equal(isLowMemoryBuild([], basemap), false);
  assert.equal(isLowMemoryBuild(['LOWMEMORYMODE'], basemap), true);
  fs.writeFileSync(basemap, '#define LOWMEMORYMODE //uncomment this\r\n');
  assert.equal(isLowMemoryBuild([], basemap), true);
});

for (const output of [image, secondImage, manifest]) {
  test(`восстанавливается отсутствующий результат: ${output}`, t => {
    const f = fixture(t);
    f.run();
    fs.unlinkSync(path.join(f.directory, output));
    f.run();
    assert.ok(fs.existsSync(path.join(f.directory, output)));
    assert.equal(f.renders(), 2);
  });
}

for (const input of [
  '_maps/map_files/test.dmm', '_maps/test.json', 'icons/test.dmi',
  'modular_test/icons/test.dmi', 'SpacemanDMM.toml', 'tools/nanomaps/renderer.cjs',
]) {
  test(`изменение входного файла запускает рендер: ${input}`, t => {
    const f = fixture(t);
    f.run();
    f.change(input);
    f.run();
    assert.equal(f.renders(), 2);
  });
}

test('изменение самого генератора запускает рендер', t => {
  const f = fixture(t);
  f.run();
  const filename = path.join(f.directory, 'tools/nanomaps/render.cjs');
  fs.appendFileSync(filename, '\n// Изменение генератора.\n');
  const future = new Date(Date.now() + 2000);
  fs.utimesSync(filename, future, future);
  f.run();
  assert.equal(f.renders(), 2);
});

test('настоящие PNG целы и соответствуют размерам всех этажей манифеста', () => {
  const source = fs.readFileSync(path.join(root, manifest), 'utf8');
  const entries = [...source.matchAll(/list\("asset" = "([^"]+)", "width" = (\d+), "height" = (\d+)\)/g)];
  assert.ok(entries.length > 0, 'В манифесте нет этажей.');
  const assets = new Map([...source.matchAll(/"([^"]+\.png)" = '(icons\/_nanomaps\/[^']+\.png)'/g)]
    .map(match => [match[1], match[2]]));
  assert.equal(assets.size, entries.length);
  const seen = new Set();
  for (const [, name, width, height] of entries) {
    assert.ok(!seen.has(name), `Повтор ассета: ${name}`);
    seen.add(name);
    assert.ok(assets.has(name), `Нет объявления ассета: ${name}`);
    const png = fs.readFileSync(path.join(root, assets.get(name)));
    assert.deepEqual(png.subarray(0, 8), Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), name);
    assert.equal(png.toString('ascii', 12, 16), 'IHDR', name);
    assert.equal(png.readUInt32BE(16), Number(width) * 8, name);
    assert.equal(png.readUInt32BE(20), Number(height) * 8, name);
    const idat = [];
    let ended = false;
    for (let offset = 8; offset < png.length;) {
      const size = png.readUInt32BE(offset);
      assert.ok(offset + size + 12 <= png.length, `Обрезанный PNG: ${name}`);
      const type = png.toString('ascii', offset + 4, offset + 8);
      assert.equal(crc32(png.subarray(offset + 4, offset + size + 8)), png.readUInt32BE(offset + size + 8), name);
      if (type === 'IDAT') idat.push(png.subarray(offset + 8, offset + size + 8));
      offset += size + 12;
      if (type === 'IEND') {
        assert.equal(offset, png.length, name);
        ended = true;
        break;
      }
    }
    assert.ok(ended && idat.length > 0, `Незавершённый PNG: ${name}`);
    assert.ok(inflateSync(Buffer.concat(idat)).length > 0, name);
  }
});

test('совместимый Linux-релиз не требует Cargo', async () => {
  let builds = 0;
  const selected = await selectCompatibleRenderer('release', {
    platform: 'linux', run: () => {}, build: () => { builds++; },
  });
  assert.equal(selected, 'release');
  assert.equal(builds, 0);
});

test('ошибка GLIBC_2.39 включает локальную сборку и проверку её результата', async () => {
  const checked = [];
  const selected = await selectCompatibleRenderer('release', {
    platform: 'linux',
    run: file => {
      checked.push(file);
      if (file === 'release') {
        const error = new Error('Command failed');
        error.stderr = Buffer.from("libc.so.6: version `GLIBC_2.39' not found");
        throw error;
      }
    },
    build: async () => 'local',
  });
  assert.equal(selected, 'local');
  assert.deepEqual(checked, ['release', 'local']);
});

test('посторонние ошибки запуска не скрываются локальной сборкой', async () => {
  const error = new Error('Permission denied');
  await assert.rejects(selectCompatibleRenderer('release', {
    platform: 'linux', run: () => { throw error; },
    build: () => assert.fail('Сборка не должна запускаться'),
  }), candidate => candidate === error);
});

test('ошибка самой локальной сборки передаётся вызывающему коду', async () => {
  const error = new Error('Cargo build failed');
  await assert.rejects(selectCompatibleRenderer('release', {
    platform: 'linux', run: () => { throw new Error('GLIBC_2.39 not found'); },
    build: async () => { throw error; },
  }), candidate => candidate === error);
});

test('успешная загрузка не повторяется', async t => {
  const f = fixture(t);
  const data = Buffer.from('renderer');
  const checksum = crypto.createHash('sha256').update(data).digest('hex');
  const fetch = t.mock.method(globalThis, 'fetch', async () => new Response(data));
  const file = path.join(f.directory, 'download');
  await download('https://nanomaps.invalid/renderer', file, checksum);
  assert.equal(fetch.mock.callCount(), 1);
  assert.deepEqual(fs.readFileSync(file), data);
});

test('после ошибок сети, чтения тела и HTTP выполняется по одному повтору в секунду', async t => {
  const f = fixture(t);
  const data = Buffer.from('renderer');
  const checksum = crypto.createHash('sha256').update(data).digest('hex');
  const started = [];
  t.mock.method(globalThis, 'fetch', async () => {
    started.push(performance.now());
    if (started.length === 1) throw new TypeError('fetch failed');
    if (started.length === 2) return { ok: true, arrayBuffer: async () => { throw new Error('Body interrupted'); } };
    if (started.length === 3) return new Response('unavailable', { status: 503 });
    return new Response(data);
  });
  const errors = t.mock.method(console, 'error', () => {});
  const file = path.join(f.directory, 'download');
  await download('https://nanomaps.invalid/renderer', file, checksum);
  assert.equal(started.length, 4);
  for (let i = 1; i < started.length; i++) assert.ok(started[i] - started[i - 1] >= 950);
  assert.deepEqual(fs.readFileSync(file), data);
  assert.equal(errors.mock.callCount(), 0);
});

test('полный отказ загрузки выводит URL и исходную причину', async t => {
  const f = fixture(t);
  const cause = new Error('Connection reset');
  const failure = new TypeError('fetch failed', { cause });
  const url = 'https://nanomaps.invalid/renderer';
  const fetch = t.mock.method(globalThis, 'fetch', async () => { throw failure; });
  const errors = t.mock.method(console, 'error', () => {});
  const file = path.join(f.directory, 'download');
  await assert.rejects(download(url, file, 'unused'), error => error instanceof DownloadError && error.cause === failure);
  assert.equal(fetch.mock.callCount(), 4);
  assert.ok(errors.mock.calls.some(call => call.arguments.some(argument => typeof argument === 'string' && argument.includes(url))));
  assert.ok(errors.mock.calls.some(call => call.arguments.includes(cause)));
  assert.ok(!fs.existsSync(file));
});

test('при отказе загрузки используется сохранённый файл с правильной SHA-256', async t => {
  const f = fixture(t);
  const data = Buffer.from('cached patch');
  const checksum = crypto.createHash('sha256').update(data).digest('hex');
  const file = path.join(f.directory, 'download');
  fs.writeFileSync(file, data);
  const past = new Date(Date.now() - 60000);
  fs.utimesSync(file, past, past);
  const originalMtime = fs.statSync(file).mtimeMs;
  t.mock.method(globalThis, 'fetch', async () => { throw new TypeError('fetch failed'); });
  t.mock.method(console, 'error', () => {});
  t.mock.method(console, 'warn', () => {});
  await download('https://nanomaps.invalid/patch', file, checksum);
  assert.deepEqual(fs.readFileSync(file), data);
  assert.equal(fs.statSync(file).mtimeMs, originalMtime);
});

test('неверная SHA-256 скачанного и сохранённого файла не позволяет продолжить сборку', async t => {
  const f = fixture(t);
  const file = path.join(f.directory, 'download');
  fs.writeFileSync(file, 'old invalid file');
  const fetch = t.mock.method(globalThis, 'fetch', async () => new Response('new invalid file'));
  t.mock.method(console, 'error', () => {});
  await assert.rejects(download('https://nanomaps.invalid/patch', file, 'unused'), DownloadError);
  assert.equal(fetch.mock.callCount(), 4);
  assert.equal(fs.readFileSync(file, 'utf8'), 'old invalid file');
});

function offlineFixture(t, error = 'new DownloadError("https://nanomaps.invalid/renderer", new Error("fetch failed"))') {
  const f = fixture(t);
  f.run();
  const renderer = path.join(root, 'tools/nanomaps/renderer.cjs');
  fs.writeFileSync(path.join(f.directory, 'tools/nanomaps/renderer.cjs'), `
    const { DownloadError } = require(${JSON.stringify(renderer)});
    module.exports = { DownloadError, ensureRenderer: async () => { throw ${error}; } };
  `);
  const file = path.join(f.directory, 'tools/nanomaps/render.cjs');
  const original = fs.readFileSync(file, 'utf8');
  fs.copyFileSync(path.join(root, 'tools/nanomaps/render.cjs'), file);
  // На быстрых дисках запись сценария и отметка предыдущей сборки могут совпасть по времени.
  const stamp = path.join(f.directory, 'data/nanomaps.stamp');
  const past = new Date(Date.now() - 60000);
  fs.utimesSync(stamp, past, past);
  // Используем настоящий PNG: фиктивные изображения обычных тестов зависимостей не подходят.
  const png = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII=', 'base64');
  fs.writeFileSync(path.join(f.directory, image), png);
  fs.writeFileSync(path.join(f.directory, secondImage), png);
  return { ...f, file, original, marker: path.join(f.directory, 'data/nanomaps-offline') };
}

test('без сети сборка использует все сохранённые PNG и повторяет обновление до восстановления', t => {
  const f = offlineFixture(t);
  const before = fs.readFileSync(path.join(f.directory, image));
  const manifestBefore = fs.readFileSync(path.join(f.directory, manifest));
  assert.match(f.run().stderr, /используются сохранённые PNG/);
  assert.ok(fs.existsSync(f.marker));
  assert.match(f.run().stderr, /используются сохранённые PNG/);
  assert.deepEqual(fs.readFileSync(path.join(f.directory, image)), before);
  assert.deepEqual(fs.readFileSync(path.join(f.directory, manifest)), manifestBefore);
  fs.writeFileSync(f.file, f.original + '\nfs.rmSync("data/nanomaps-offline", { force: true });\n');
  f.run();
  assert.ok(!fs.existsSync(f.marker));
  assert.equal(f.renders(), 2);
  f.run();
  assert.equal(f.renders(), 2);
});

for (const damage of ['missing', 'empty', 'invalid', 'truncated']) {
  test(`без сети неполный или повреждённый комплект PNG не используется: ${damage}`, t => {
    const f = offlineFixture(t);
    const file = path.join(f.directory, secondImage);
    if (damage === 'missing') fs.unlinkSync(file);
    else if (damage === 'truncated') fs.truncateSync(file, 24);
    else fs.writeFileSync(file, damage === 'empty' ? '' : 'invalid PNG');
    f.run(1);
    assert.ok(!fs.existsSync(f.marker));
  });
}

test('посторонняя ошибка рендерера не скрывается сохранёнными PNG', t => {
  const f = offlineFixture(t, 'new Error("Permission denied")');
  assert.match(f.run(1).stderr, /Permission denied/);
  assert.ok(!fs.existsSync(f.marker));
});
