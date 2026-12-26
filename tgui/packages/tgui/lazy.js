import { sendMessage } from './backend';
import lazyInterfaceNames from './lazyInterfaces.json';

const lazyInterfaces = new Set(lazyInterfaceNames);
const loadedModules = new Map();
const listeners = new Set();

const notifyListeners = () => {
  for (const listener of listeners) {
    try {
      listener();
    }
    catch {
      // Ошибка одного подписчика не должна ломать загрузку остальных.
    }
  }
};

// Проверяет, вынесён ли интерфейс в отдельный ленивый бандл.
export const isLazyInterface = interfaceName => (
  !!interfaceName && lazyInterfaces.has(interfaceName)
);

// Возвращает загруженный ES-модуль интерфейса или null.
export const getLoadedLazyInterface = interfaceName => (
  loadedModules.get(interfaceName) || null
);

export const subscribeLazyInterfaces = listener => {
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
  };
};

// Регистрирует интерфейс из загруженного ленивого бандла.
export const registerLazyInterface = (interfaceName, module) => {
  if (!lazyInterfaces.has(interfaceName) || !module) {
    return;
  }
  if (loadedModules.get(interfaceName) === module) {
    return;
  }
  loadedModules.set(interfaceName, module);
  notifyListeners();
};

// Просит сервер прислать бандл для указанного интерфейса.
export const requestLazyInterface = interfaceName => {
  if (!isLazyInterface(interfaceName) || getLoadedLazyInterface(interfaceName)) {
    return false;
  }
  sendMessage({ type: 'lazyInterface' });
  return true;
};

if (typeof window !== 'undefined') {
  window.__tguiRegisterLazyInterface__ = registerLazyInterface;
}
