import { render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../../../backend';
import { debugReducer } from '../../../debug';
import { AppearanceTab } from './Appearance';

const originalResizeObserver = globalThis.ResizeObserver;

beforeAll(() => {
  globalThis.ResizeObserver = class {
    observe = jest.fn();
    unobserve = jest.fn();
    disconnect = jest.fn();
  };
});

afterAll(() => {
  globalThis.ResizeObserver = originalResizeObserver;
});

const renderAppearance = (blinkEnabled: boolean) => {
  const store = createStore(
    combineReducers({ backend: backendReducer, debug: debugReducer }),
  );
  setGlobalStore(store);
  store.dispatch(
    backendUpdate({
      config: { interface: 'CharacterSetup' },
      data: {
        appearanceSplitView: false,
        appearance: {
          species: 'Human',
          speciesId: 'human',
          speciesList: [{ value: 'human', label: 'Human' }],
          hasEyes: true,
          hasEyecolor: true,
          hasHair: false,
          values: {},
          blinkEnabled,
          blinkStyle: 'normal',
          blinkStyles: [
            { value: 'normal', label: 'Обычное (горизонтальное)' },
            { value: 'vertical', label: 'Вертикальное' },
          ],
          blinkSpeed: 100,
          blinkSpeeds: [{ value: 100, label: 'Обычно (1×)' }],
          eyelidColor: '#FFFFFF',
          eyelidColorAuto: true,
        },
        featureFields: [],
      },
    }),
  );
  render(<AppearanceTab />);
};

test('продвинутые настройки моргания раскрываются по галочке', () => {
  renderAppearance(true);
  expect(screen.getByText('Тип моргания')).toBeTruthy();
  expect(screen.getByText('Скорость моргания')).toBeTruthy();
  expect(screen.getByText('Цвет век')).toBeTruthy();
});

test('без галочки остаётся только переключатель моргания', () => {
  renderAppearance(false);
  expect(screen.getByText('Моргание и продвинутые настройки')).toBeTruthy();
  expect(screen.queryByText('Тип моргания')).toBeNull();
  expect(screen.queryByText('Скорость моргания')).toBeNull();
  expect(screen.queryByText('Цвет век')).toBeNull();
});
