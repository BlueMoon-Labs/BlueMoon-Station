import fs from 'node:fs';
import { createRequire } from 'node:module';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import { build } from 'vite';

const require = createRequire(import.meta.url);
const { createViteConfig } = require('../vite.base.config.cjs');

const workspaceRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const interfaces = JSON.parse(
  fs.readFileSync(path.join(workspaceRoot, 'packages/tgui/lazyInterfaces.json'), 'utf8'),
);

const options = {
  mode: 'production',
  sourcemap: false,
  watch: false,
};

for (let i = 2; i < process.argv.length; i++) {
  const arg = process.argv[i];
  if (arg === '--watch') {
    options.watch = true;
  }
  else if (arg === '--sourcemap') {
    options.sourcemap = true;
  }
  else if (arg === '--mode') {
    options.mode = process.argv[++i] || options.mode;
  }
  else if (arg.startsWith('--mode=')) {
    options.mode = arg.slice('--mode='.length);
  }
}

const createLazyConfig = (interfaceName) => {
  const bundleName = `tgui.lazy.${interfaceName.toLowerCase()}`;
  const configFactory = createViteConfig({
    lazyInterface: interfaceName,
    bundleName,
    globalName: `TguiLazy${interfaceName}Bundle`,
    compressBundle: true,
  });
  const config = configFactory({ mode: options.mode });
  config.configFile = false;
  config.logLevel = 'warn';
  if (options.sourcemap) {
    config.build.sourcemap = true;
  }
  if (options.watch) {
    config.build.watch = {};
  }
  return config;
};

const reportBundleSize = (result, interfaceName) => {
  const outputs = Array.isArray(result) ? result : [result];
  const chunk = outputs
    .flatMap(output => output?.output || [])
    .find(entry => entry.type === 'chunk' && entry.fileName.endsWith('.bundle.js'));
  if (!chunk) {
    return;
  }
  const size = Buffer.byteLength(chunk.code, 'utf8') / 1024;
  console.log(`lazy ${interfaceName}: ${chunk.fileName} (${size.toFixed(2)} kB)`);
};

if (options.watch) {
  const watchers = [];
  let closing = false;
  const closeAll = async () => {
    if (closing) {
      return;
    }
    closing = true;
    await Promise.all(watchers.map(watcher => new Promise(resolve => {
      try {
        watcher.close(resolve);
      }
      catch {
        resolve();
      }
    })));
    process.exit(0);
  };
  process.on('SIGINT', closeAll);
  process.on('SIGTERM', closeAll);

  for (const interfaceName of interfaces) {
    const watcher = await build(createLazyConfig(interfaceName));
    watchers.push(watcher);
    if (watcher?.on) {
      watcher.on('event', event => {
        if (event?.code === 'ERROR') {
          console.error(`lazy ${interfaceName} build failed:`, event.error);
        }
      });
    }
  }
}
else {
  for (const interfaceName of interfaces) {
    const result = await build(createLazyConfig(interfaceName));
    reportBundleSize(result, interfaceName);
  }
}
