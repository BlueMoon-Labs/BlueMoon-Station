import { fireEvent, render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate, useBackend } from '../backend';
import { debugReducer } from '../debug';
import { FloorReplacer } from './FloorReplacer';

const act = jest.fn();

jest.mock('../backend', () => ({
  ...jest.requireActual('../backend'),
  useBackend: jest.fn(),
}));

const setup = (overrides = {}) => {
  (global as any).Byond = { winset: () => {}, topic: () => {} };
  const store = createStore(
    combineReducers({ backend: backendReducer, debug: debugReducer }),
  );
  setGlobalStore(store);
  const data = {
    total: 120,
    capacity: 300,
    stacks: [
      { id: 'first', label: 'floor tile', amount: 60, selected: 1 },
      { id: 'second', label: 'floor tile', amount: 60, selected: 0 },
    ],
    styles: [
      { id: 'plain', label: 'Обычная', icon: 'plain' },
      { id: 'dark', label: 'Тёмная', icon: 'dark' },
    ],
    style: 'plain',
    tile_color: null,
    decal_color: '#EFB341',
    decal: 'none',
    decals: [
      { id: 'none', label: 'Без декали' },
      { id: 'arrows', label: 'Стрелки' },
    ],
    direction: 2,
    area_size: 1,
    area_3: 0,
    area_6: 0,
    cooling: 0,
    preserve_decals: 0,
    auto_lay: 0,
    ...overrides,
  };
  store.dispatch(
    backendUpdate({ config: { interface: 'FloorReplacer' }, data }),
  );
  (useBackend as jest.Mock).mockImplementation(() => ({
    ...store.getState().backend,
    act,
  }));
  act.mockClear();
  return render(<FloorReplacer />);
};

test('показывает все одинаковые стопки и извлекает выбранную по ID', () => {
  setup();
  expect(screen.getAllByText('floor tile — 60')).toHaveLength(2);
  fireEvent.click(screen.getAllByText('Извлечь')[1]);
  expect(act).toHaveBeenCalledWith('eject', { id: 'second' });
  fireEvent.click(screen.getAllByText('floor tile — 60')[1]);
  expect(act).toHaveBeenCalledWith('select_stack', { id: 'second' });
});

test('пустой запас не ломает окно', () => {
  setup({ total: 0, stacks: [], styles: [] });
  expect(screen.getByText('Загрузите плитку или листы металла.')).toBeTruthy();
});

test('области без дисков недоступны, числовые флаги не выводят лишний ноль', () => {
  const { container } = setup();
  fireEvent.click(screen.getByText('3×3'));
  fireEvent.click(screen.getByText('6×6'));
  expect(act).not.toHaveBeenCalled();
  expect(container.textContent).toContain('Без ускорения');
  expect(container.textContent).toContain('Прежние декали удаляются');
});

test('установленные диски открывают области и режим ходьбы', () => {
  setup({ area_3: 1, area_6: 1, cooling: 1, preserve_decals: 1, auto_lay: 1 });
  fireEvent.click(screen.getByText('6×6'));
  expect(act).toHaveBeenCalledWith('area', { size: 6 });
  fireEvent.click(screen.getByText('Укладывать под ногами'));
  expect(act).toHaveBeenCalledWith('auto_lay');
  expect(screen.getByText(/Ускорение установлено/)).toBeTruthy();
});

test('поиск фильтрует текстуры без отправки действия на сервер', () => {
  setup();
  fireEvent.input(screen.getByPlaceholderText('Поиск покрытия...'), {
    target: { value: 'тём' },
  });
  expect(screen.queryByAltText('Обычная')).toBeNull();
  fireEvent.click(screen.getByAltText('Тёмная'));
  expect(act).toHaveBeenCalledTimes(1);
  expect(act).toHaveBeenCalledWith('style', { id: 'dark' });
});

test('направление, декаль и цвет используют серверные действия', () => {
  setup();
  fireEvent.click(screen.getByText('Восток'));
  expect(act).toHaveBeenCalledWith('direction', { direction: 4 });
  fireEvent.click(screen.getByText('Стрелки'));
  expect(act).toHaveBeenCalledWith('decal', { id: 'arrows' });
  fireEvent.click(screen.getByText('Выбрать цвет'));
  expect(act).toHaveBeenCalledWith('tile_color');
});
