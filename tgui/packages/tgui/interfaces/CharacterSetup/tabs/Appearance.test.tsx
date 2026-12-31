import { render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../../../backend';
import { debugReducer } from '../../../debug';
import { AppearanceTab } from './Appearance';

// Bluemoon ADD: A species can expose its size field without exposing its colors.
const sizeLabel = 'Размер тела, %';
const normalizedSizeLabel = 'Нормализованный размер, %';
const colorLabel = 'Основной цвет тела';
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

const renderAppearance = (
  species: string,
  canChangeBodySize: boolean,
  hasMutantColors = false,
) => {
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
          species,
          speciesList: [species],
          canChangeBodySize,
          hasMutantColors,
          values: { body_size: 90, normalized_size: 100, mcolor: '#FFFFFF' },
        },
        featureFields: [
          { key: 'body_size', label: sizeLabel, type: 'num', scope: 'feature' },
          {
            key: 'normalized_size',
            label: normalizedSizeLabel,
            type: 'num',
            scope: 'feature',
          },
          { key: 'mcolor', label: colorLabel, type: 'color', scope: 'feature' },
        ],
      },
    }),
  );
  render(<AppearanceTab />);
};

test('вокс может менять размер тела, не получая настройки цвета', () => {
  renderAppearance('Vox', true);
  expect(screen.getByText(sizeLabel)).toBeTruthy();
  expect(screen.getByText(normalizedSizeLabel)).toBeTruthy();
  expect(screen.queryByText(colorLabel)).toBeNull();
});

test('вид без разрешения не получает поле размера', () => {
  renderAppearance('Human', false);
  expect(screen.queryByText(sizeLabel)).toBeNull();
  expect(screen.queryByText(normalizedSizeLabel)).toBeNull();
});

test('у видов с настраиваемым цветом сохраняются оба поля', () => {
  renderAppearance('Lizardperson', true, true);
  expect(screen.getByText(sizeLabel)).toBeTruthy();
  expect(screen.getByText(normalizedSizeLabel)).toBeTruthy();
  expect(screen.getByText(colorLabel)).toBeTruthy();
});
