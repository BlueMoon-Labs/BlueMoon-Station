/**
 * @file
 * @copyright 2026
 * @license MIT
 */

const path = require('path');
const zlib = require('zlib');

const workspaceRoot = __dirname;
const resolvePackage = (name) => path.resolve(workspaceRoot, 'packages', name);
const lazyInterfaces = require('./packages/tgui/lazyInterfaces.json');

const normalizePath = (filePath) => path.resolve(filePath).replace(/\\/g, '/');

const lazyRuntimeFileIds = new Map([
  ['packages/common/collections.ts', '@tgui-runtime/collections'],
  ['packages/common/fp.js', '@tgui-runtime/fp'],
  ['packages/common/math.ts', '@tgui-runtime/math'],
  ['packages/common/react.ts', '@tgui-runtime/common-react'],
  ['packages/common/redux.js', '@tgui-runtime/redux'],
  ['packages/common/storage.js', '@tgui-runtime/storage'],
  ['packages/common/string.js', '@tgui-runtime/string'],
  ['packages/common/uuid.js', '@tgui-runtime/uuid'],
  ['packages/tgui/assets.js', '@tgui-runtime/assets'],
  ['packages/tgui/backend.ts', '@tgui-runtime/backend'],
  ['packages/tgui/components/index.js', '@tgui-runtime/components'],
  ['packages/tgui/constants.js', '@tgui-runtime/constants'],
  ['packages/tgui/format.js', '@tgui-runtime/format'],
  ['packages/tgui/layouts/index.js', '@tgui-runtime/layouts'],
  ['packages/tgui/sanitize.js', '@tgui-runtime/sanitize'],
].map(([filePath, externalId]) => [
  normalizePath(path.join(workspaceRoot, filePath)),
  externalId,
]));

const lazyRuntimeGlobals = {
  '@tgui-runtime/assets': 'window.__TGUI_LAZY_RUNTIME__.assets',
  '@tgui-runtime/backend': 'window.__TGUI_LAZY_RUNTIME__.backend',
  '@tgui-runtime/collections':
    'window.__TGUI_LAZY_RUNTIME__.commonCollections',
  '@tgui-runtime/common-react':
    'window.__TGUI_LAZY_RUNTIME__.commonReact',
  '@tgui-runtime/components': 'window.__TGUI_LAZY_RUNTIME__.components',
  '@tgui-runtime/constants': 'window.__TGUI_LAZY_RUNTIME__.constants',
  '@tgui-runtime/format': 'window.__TGUI_LAZY_RUNTIME__.format',
  '@tgui-runtime/fp': 'window.__TGUI_LAZY_RUNTIME__.commonFp',
  '@tgui-runtime/layouts': 'window.__TGUI_LAZY_RUNTIME__.layouts',
  '@tgui-runtime/math': 'window.__TGUI_LAZY_RUNTIME__.commonMath',
  '@tgui-runtime/react': 'window.__TGUI_LAZY_RUNTIME__.react',
  '@tgui-runtime/react-jsx-dev-runtime':
    'window.__TGUI_LAZY_RUNTIME__.jsxDevRuntime',
  '@tgui-runtime/react-jsx-runtime':
    'window.__TGUI_LAZY_RUNTIME__.jsxRuntime',
  '@tgui-runtime/react-dom': 'window.__TGUI_LAZY_RUNTIME__.reactDom',
  '@tgui-runtime/react-dom-client':
    'window.__TGUI_LAZY_RUNTIME__.reactDomClient',
  '@tgui-runtime/redux': 'window.__TGUI_LAZY_RUNTIME__.commonRedux',
  '@tgui-runtime/sanitize': 'window.__TGUI_LAZY_RUNTIME__.sanitize',
  '@tgui-runtime/storage': 'window.__TGUI_LAZY_RUNTIME__.commonStorage',
  '@tgui-runtime/string': 'window.__TGUI_LAZY_RUNTIME__.commonString',
  '@tgui-runtime/uuid': 'window.__TGUI_LAZY_RUNTIME__.commonUuid',
};

const aliases = [
  { find: /^~tgui\//, replacement: `${resolvePackage('tgui')}/` },
  { find: /^common\//, replacement: `${resolvePackage('common')}/` },
  { find: /^tgui\//, replacement: `${resolvePackage('tgui')}/` },
  { find: /^tgui-panel\//, replacement: `${resolvePackage('tgui-panel')}/` },
  { find: /^tgui-dev-server\//, replacement: `${resolvePackage('tgui-dev-server')}/` },
];

// Legacy interface files use JSX inside plain .js files, which esbuild
// does not parse by default. Transform them with the jsx loader.
// Uses esbuild directly: requiring 'vite' from CJS breaks on Node 20
// (ESM facade fails to resolve rollup under PnP).
const esbuild = require('esbuild');

const createJsxInJsPlugin = () => ({
  name: 'tgui-jsx-in-js',
  enforce: 'pre',
  async transform(code, id) {
    const normalizedId = id.replace(/\\/g, '/');
    if (!/\/packages\/.*\.js$/.test(normalizedId)) {
      return null;
    }
    const result = await esbuild.transform(code, {
      loader: 'jsx',
      jsx: 'automatic',
      jsxImportSource: 'react',
      sourcefile: id,
      sourcemap: true,
    });
    return {
      code: result.code,
      map: result.map || null,
    };
  },
});

const createCompressBundlePlugin = (bundleName) => {
  const fileName = `${bundleName}.bundle.js`;
  let enabled = false;

  return {
    name: 'tgui-compress-bundle',
    apply: 'build',
    configResolved(config) {
      // В dev/analyze сохраняем обычный файл и source map для отладки.
      enabled = config.mode === 'production' && !config.build.sourcemap;
    },
    generateBundle(_options, bundle) {
      if (!enabled) {
        return;
      }
      const chunk = bundle[fileName];
      if (!chunk || chunk.type !== 'chunk') {
        return;
      }
      // BYOND передаёт tgui.bundle.js без HTTP-сжатия, поэтому упаковываем
      // минифицированный код в gzip+base64 и распаковываем в WebView2.
      const compressed = zlib
        .gzipSync(Buffer.from(chunk.code, 'utf8'), { level: 9 })
        .toString('base64');
      chunk.code = `(function () {
  var data = ${JSON.stringify(compressed)};
  var binary = atob(data);
  var bytes = new Uint8Array(binary.length);
  for (var i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i);
  }
  var stream = new Blob([bytes]).stream()
    .pipeThrough(new DecompressionStream('gzip'));
  new Response(stream).text().then(function (source) {
    var script = document.createElement('script');
    script.textContent = source + '\\n//# sourceURL=${fileName}';
    (document.head || document.documentElement).appendChild(script);
    if (script.parentNode) {
      script.parentNode.removeChild(script);
    }
  }).catch(function (error) {
    setTimeout(function () {
      throw error;
    }, 0);
  });
})();`;
      chunk.map = null;
    },
  };
};

const createLazyEntryPlugin = (interfaceName) => {
  const virtualId = 'virtual:tgui-lazy-entry';
  const resolvedId = `\0${virtualId}`;
  if (!lazyInterfaces.includes(interfaceName)) {
    throw new Error(`Interface '${interfaceName}' is not in lazyInterfaces.json.`);
  }

  return {
    name: 'tgui-lazy-entry',
    resolveId(id) {
      if (id === virtualId) {
        return resolvedId;
      }
    },
    load(id) {
      if (id !== resolvedId) {
        return null;
      }
      return `import * as module from 'tgui/interfaces/${interfaceName}';

if (typeof window.__tguiRegisterLazyInterface__ !== 'function') {
  throw new Error('TGUI lazy bundle registry is unavailable.');
}
window.__tguiRegisterLazyInterface__(${JSON.stringify(interfaceName)}, module);
`;
    },
  };
};

const createLazyRuntimeExternalPlugin = () => ({
  name: 'tgui-lazy-runtime-external',
  enforce: 'pre',
  async resolveId(source, importer, options) {
    if (source === 'react') {
      return { id: '@tgui-runtime/react', external: true };
    }
    if (source === 'react/jsx-runtime') {
      return { id: '@tgui-runtime/react-jsx-runtime', external: true };
    }
    if (source === 'react/jsx-dev-runtime') {
      return { id: '@tgui-runtime/react-jsx-dev-runtime', external: true };
    }
    if (source === 'react-dom') {
      return { id: '@tgui-runtime/react-dom', external: true };
    }
    if (source === 'react-dom/client') {
      return { id: '@tgui-runtime/react-dom-client', external: true };
    }
    if (!importer || source.startsWith('\0')) {
      return null;
    }
    const resolved = await this.resolve(source, importer, {
      ...options,
      skipSelf: true,
    });
    if (!resolved || resolved.external) {
      return null;
    }
    const cleanId = normalizePath(resolved.id.split('?')[0]);
    const externalId = lazyRuntimeFileIds.get(cleanId);
    if (externalId) {
      return { id: externalId, external: true };
    }
    return null;
  },
});

const createViteConfig = ({
  entry,
  bundleName,
  globalName,
  compressBundle = false,
  lazyInterface = null,
}) => {
  const isLazy = !!lazyInterface;
  return ({ mode }) => {
    const plugins = [createJsxInJsPlugin()];
    if (isLazy) {
      plugins.push(createLazyEntryPlugin(lazyInterface));
      plugins.push(createLazyRuntimeExternalPlugin());
    }
    if (compressBundle) {
      plugins.push(createCompressBundlePlugin(bundleName));
    }
    return {
      root: workspaceRoot,
      publicDir: false,
      base: '',
      plugins,
      css: {
        preprocessorOptions: {
          scss: {
            api: 'modern-compiler',
          },
          sass: {
            api: 'modern-compiler',
          },
        },
      },
      resolve: {
        alias: aliases,
        extensions: ['.mjs', '.js', '.cjs', '.ts', '.tsx', '.json'],
      },
      define: {
        'process.env.NODE_ENV': JSON.stringify(mode),
        'process.env.DEV_SERVER_IP': JSON.stringify(
          mode === 'development' ? (process.env.DEV_SERVER_IP || null) : null
        ),
      },
      esbuild: {
        target: 'es2020',
        jsx: 'automatic',
        jsxImportSource: 'react',
        drop: mode === 'production' ? ['console'] : [],
      },
      build: {
        target: 'es2020',
        outDir: path.resolve(workspaceRoot, 'public'),
        emptyOutDir: false,
        // Каждый бандл — один IIFE-файл: BYOND не умеет подгружать отдельные
        // чанки. Ленивые интерфейсы вынесены в самостоятельные IIFE-бандлы и
        // доставляются через asset cache. В production бандлы дополнительно
        // упаковываются в gzip+base64 отдельным плагином.
        chunkSizeWarningLimit: 3000,
        minify: mode === 'production' ? 'terser' : false,
        terserOptions: {
          format: {
            // No ascii_only: the bundle is loaded by tgui.html which declares
            // <meta charset="utf-8">, and escaping Cyrillic UI text would
            // inflate the bundle by ~225 kB.
            comments: false,
          },
        },
        sourcemap: mode !== 'production',
        cssCodeSplit: false,
        assetsInlineLimit: Number.MAX_SAFE_INTEGER,
        rollupOptions: {
          input: isLazy ? 'virtual:tgui-lazy-entry' : path.resolve(workspaceRoot, entry),
          output: {
            format: 'iife',
            name: globalName,
            inlineDynamicImports: true,
            entryFileNames: `${bundleName}.bundle.js`,
            ...(isLazy
              ? { globals: lazyRuntimeGlobals }
              : {}),
            assetFileNames: (assetInfo) => {
              if (assetInfo.name && assetInfo.name.endsWith('.css')) {
                return `${bundleName}.bundle.css`;
              }
              return 'assets/[name][extname]';
            },
          },
        },
      },
    };
  };
};

module.exports = {
  createViteConfig,
};
