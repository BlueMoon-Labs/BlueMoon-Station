import { fireEvent, render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../../../backend';
import { debugReducer } from '../../../debug';
import { AppearanceTab } from './Appearance';

// Bluemoon ADD: A species can expose its size field without exposing its colors.
const sizeLabel = 'Размер тела, %';
const normalizedSizeLabel = 'Нормализованный размер, %';
const colorLabel = 'Основной цвет тела';
const originalResizeObserver = globalThis.ResizeObserver;
const originalByond = (global as any).Byond;

afterEach(() => {
  (global as any).Byond = originalByond;
});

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
  speciesId: string | null = species.toLowerCase(),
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
          speciesId,
          speciesList: [
            ...(speciesId ? [{ value: speciesId, label: species }] : []),
            { value: 'mammal', label: 'Anthropomorph' },
          ],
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

test('выбор вида отправляет ID, а в меню видно название', () => {
  const topic = jest.fn();
  (global as any).Byond = { topic, winset: () => {} };
  renderAppearance('Human', false);
  fireEvent.click(screen.getByText('Human'));
  fireEvent.click(screen.getByText('Anthropomorph'));
  const actions = topic.mock.calls.filter(([msg]) => msg.type === 'act/set_species');
  expect(actions).toHaveLength(1);
  expect(JSON.parse(actions[0][0].payload)).toEqual({ value: 'mammal' });
});

test('недоступный вид остаётся виден до явного выбора', () => {
  renderAppearance('Dwarf', false, false, null);
  expect(screen.getByText('Dwarf (недоступно)')).toBeTruthy();
});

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
