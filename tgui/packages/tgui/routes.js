/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { useEffect, useState } from 'react';

import { selectBackend } from './backend';
import { Icon, Stack } from './components';
import { KitchenSink } from './debug';
import { selectDebug } from './debug/selectors';
import { IS_DEVELOPMENT } from './env';
import { Window } from './layouts';
import {
  getLoadedLazyInterface,
  isLazyInterface,
  requestLazyInterface,
  subscribeLazyInterfaces,
} from './lazy';

const interfaceModules = import.meta.glob(
  [
    './interfaces/*.{js,tsx}',
    './interfaces/*/index.{js,tsx}',
    // Jest test files must never be bundled: a top-level describe() would
    // crash the whole bundle at boot.
    '!./interfaces/**/*.{test,spec}.{js,tsx}',
    '!./interfaces/**/__tests__/**',
    // Ленивые интерфейсы и их локальные вспомогательные файлы не должны
    // попадать в основной бандл. Список синхронизирован с lazyInterfaces.json.
    '!./interfaces/NtosWiki.js',
    '!./interfaces/wikiData.js',
    '!./interfaces/AntagInfoBloodBrother.tsx',
    '!./interfaces/DnaConsole.js',
    '!./interfaces/ForbiddenLore.tsx',
    '!./interfaces/HereticBookAtmosphere.tsx',
    '!./interfaces/HereticBookPreferences.tsx',
    '!./interfaces/HereticIllumination.tsx',
    '!./interfaces/Hypertorus/index.tsx',
    '!./interfaces/NtosPapirus.tsx',
    '!./interfaces/NtosSyndimatic.tsx',
    '!./interfaces/PaiSoftware.js',
    '!./interfaces/PortalDevice.tsx',
    '!./interfaces/SentientDisease.js',
    '!./interfaces/SynthSystem.js',
  ],
  { eager: true },
);
const loggedMissingExports = new Set();
const lazyRouteComponents = new Map();
const LAZY_INTERFACE_RETRY_MS = 3000;

const routingError = (type, name) => () => {
  return (
    <Window>
      <Window.Content scrollable>
        {type === 'notFound' && (
          <div>Interface <b>{name}</b> was not found.</div>
        )}
        {type === 'missingExport' && (
          <div>Interface <b>{name}</b> is missing an export.</div>
        )}
      </Window.Content>
    </Window>
  );
};

const SuspendedWindow = () => {
  return (
    <Window>
      <Window.Content scrollable />
    </Window>
  );
};

const RefreshingWindow = () => {
  return (
    <Window height={130} title="Loading" width={150}>
      <Window.Content>
        <Stack align="center" fill justify="center" vertical>
          <Stack.Item>
            <Icon color="blue" name="toolbox" spin size={4} />
          </Stack.Item>
          <Stack.Item>
            Please wait...
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const LazyLoadingWindow = () => {
  return (
    <Window height={130} title="Загрузка" width={240}>
      <Window.Content>
        <Stack align="center" fill justify="center" vertical>
          <Stack.Item>
            <Icon color="blue" name="toolbox" spin size={4} />
          </Stack.Item>
          <Stack.Item>
            Загрузка интерфейса...
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const resolveInterfaceComponent = (esModule, name) => {
  if (!esModule) {
    return null;
  }
  if (typeof esModule === 'function') {
    return esModule;
  }
  if (esModule[name]) {
    return esModule[name];
  }
  const defaultExport = esModule.default;
  if (defaultExport?.[name]) {
    return defaultExport[name];
  }
  if (typeof defaultExport === 'function') {
    return defaultExport;
  }
  return null;
};

const getLazyRouteComponent = name => {
  if (!lazyRouteComponents.has(name)) {
    const LazyInterfaceRoute = () => {
      const [esModule, setEsModule] = useState(() => (
        getLoadedLazyInterface(name)
      ));
      useEffect(() => {
        if (esModule) {
          return undefined;
        }
        let active = true;
        const syncLoadedModule = () => {
          const loadedModule = getLoadedLazyInterface(name);
          if (active && loadedModule) {
            setEsModule(loadedModule);
          }
        };
        const unsubscribe = subscribeLazyInterfaces(syncLoadedModule);
        syncLoadedModule();
        let retryTimer;
        const requestBundle = () => {
          if (!active || getLoadedLazyInterface(name)) {
            return;
          }
          requestLazyInterface(name);
          retryTimer = setTimeout(requestBundle, LAZY_INTERFACE_RETRY_MS);
        };
        requestBundle();
        return () => {
          active = false;
          unsubscribe();
          clearTimeout(retryTimer);
        };
      }, [esModule]);
      if (!esModule) {
        return <LazyLoadingWindow />;
      }
      const Component = resolveInterfaceComponent(esModule, name);
      if (!Component) {
        const MissingExport = routingError('missingExport', name);
        return <MissingExport />;
      }
      return <Component />;
    };
    lazyRouteComponents.set(name, LazyInterfaceRoute);
  }
  return lazyRouteComponents.get(name);
};

export const getRoutedComponent = store => {
  const state = store.getState();
  const { suspended, config } = selectBackend(state);
  if (suspended) {
    return SuspendedWindow;
  }
  if (config.refreshing) {
    return RefreshingWindow;
  }
  if (IS_DEVELOPMENT) {
    const debug = selectDebug(state);
    // Show a kitchen sink
    if (debug.kitchenSink) {
      return KitchenSink;
    }
  }
  const name = config?.interface;
  if (isLazyInterface(name)) {
    return getLazyRouteComponent(name);
  }
  const interfacePathCandidates = [
    `./interfaces/${name}.tsx`,
    `./interfaces/${name}.js`,
    `./interfaces/${name}/index.tsx`,
    `./interfaces/${name}/index.js`,
  ];
  const esModule = interfacePathCandidates
    .map(path => interfaceModules[path])
    .find(Boolean);
  if (!esModule) {
    return routingError('notFound', name);
  }
  const Component = resolveInterfaceComponent(esModule, name);
  if (!Component) {
    if (IS_DEVELOPMENT && !loggedMissingExports.has(name)) {
      loggedMissingExports.add(name);
      console.error(`Interface ${name} is missing an export.`, {
        exports: Object.keys(esModule),
      });
    }
    return routingError('missingExport', name);
  }
  return Component;
};
