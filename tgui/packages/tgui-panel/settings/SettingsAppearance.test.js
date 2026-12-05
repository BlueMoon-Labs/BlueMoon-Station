import { setGlobalStore } from 'common/redux';
import { act } from 'react';
import { createRoot } from 'react-dom/client';

import { settingsReducer } from './reducer';
import { SettingsAppearance } from './SettingsPanel';

const DEFAULTS = settingsReducer(undefined, { type: 'init' });
const HINT = 'Текст плохо читается? Добавьте подложку сообщений.';

const mounted = [];

beforeAll(() => {
  globalThis.IS_REACT_ACT_ENVIRONMENT = true;
});

afterEach(() => {
  for (const { root, container } of mounted.splice(0)) {
    act(() => root.unmount());
    container.remove();
  }
});

const render = settings => {
  setGlobalStore({
    getState: () => ({ settings: { ...DEFAULTS, ...settings } }),
    dispatch: () => {},
  });
  const container = document.createElement('div');
  document.body.appendChild(container);
  const root = createRoot(container);
  act(() => root.render(<SettingsAppearance />));
  mounted.push({ root, container });
  return container.textContent;
};

test.each([
  [{ chatBgAnimation: 'orbit', chatBgAnimOpacity: 0.7, messageBacking: 0 }, true],
  [{ chatBgAnimation: 'orbit', chatBgAnimOpacity: 0.6, messageBacking: 0 }, false],
  [{ chatBgAnimation: 'orbit', chatBgAnimOpacity: 0.9, messageBacking: 20 }, false],
  [{ chatBgAnimation: 'none', chatBgAnimOpacity: 0.9, messageBacking: 0 }, false],
])('bright background hints at the message backing: %o', (settings, shown) => {
  expect(render(settings).includes(HINT)).toBe(shown);
});
