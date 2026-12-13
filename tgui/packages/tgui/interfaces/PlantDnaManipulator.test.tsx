import { fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { PlantDnaManipulator } from './PlantDnaManipulator';

jest.mock('common/storage', () => ({
  storage: { get: jest.fn(() => Promise.resolve(undefined)), set: jest.fn() },
}));

const setup = (data = {}) => {
  let now = Date.now();
  jest.spyOn(Date, 'now').mockImplementation(() => (now += 100));
  const topic = jest.fn();
  (global as any).Byond = {
    winset: () => {},
    winget: () => Promise.resolve(null),
    topic,
  };
  const store = createStore(
    combineReducers({ backend: backendReducer, debug: debugReducer }),
  );
  setGlobalStore(store);
  store.dispatch(
    backendUpdate({
      config: { interface: 'PlantDnaManipulator' },
      data: {
        seed: null,
        disk: null,
        disk_read_only: false,
        disk_has_gene: false,
        can_insert: false,
        has_products: false,
        core_genes: [],
        reagent_genes: [],
        trait_genes: [],
        operation: null,
        operation_error: null,
        ...data,
      },
    }),
  );
  return { ...render(<PlantDnaManipulator />), topic, store };
};

const messages = (topic: jest.Mock, action: string) =>
  topic.mock.calls
    .map(([message]) => message)
    .filter((message) => message.type === `act/${action}`);

test('пустое устройство предлагает загрузить образец и диск из руки', () => {
  const ui = setup();
  expect(ui.container.textContent).toContain('Образец не найден.');
  const buttons = ui.getAllByText('Вставить из руки');
  fireEvent.click(buttons[0]);
  fireEvent.click(buttons[1]);
  expect(messages(ui.topic, 'eject_seed')).toHaveLength(1);
  expect(messages(ui.topic, 'eject_disk')).toHaveLength(1);
});

test('извлечение гена запрашивает подтверждение для выбранного гена', () => {
  const ui = setup({
    seed: 'Семена томата',
    disk: 'Пустой диск',
    core_genes: [{ id: 'potency-ref', name: 'Потенция: 100', can_extract: true }],
  });
  fireEvent.click(ui.getAllByText('Извлечь')[1]);
  expect(JSON.parse(messages(ui.topic, 'extract')[0].payload)).toEqual({
    gene: 'potency-ref',
  });
  expect(messages(ui.topic, 'confirm')).toHaveLength(0);
});

test('подтверждение предупреждает об уничтожении, ухудшении и перезаписи', () => {
  const ui = setup({
    seed: 'Семена томата',
    disk: 'Урожайность: 4',
    disk_has_gene: true,
    operation: { id: 7, type: 'extract', gene: 'Потенция: 100', degraded_value: 53 },
  });
  expect(ui.container.textContent).toContain('Образец будет уничтожен');
  expect(ui.container.textContent).toContain('ухудшится до 53');
  expect(ui.container.textContent).toContain('будет перезаписан');
  fireEvent.click(ui.getByText('Подтвердить'));
  expect(JSON.parse(messages(ui.topic, 'confirm')[0].payload)).toEqual({
    operation_id: 7,
  });
});

test('отмена передаёт номер операции, смена материалов при подтверждении заблокирована', () => {
  const ui = setup({
    seed: 'Семена томата',
    disk: 'Пустой диск',
    operation: { id: 8, type: 'remove', gene: 'Скользкая кожура' },
  });
  fireEvent.click(ui.getByText('Извлечь'));
  fireEvent.click(ui.getByText('Извлечь / заменить'));
  expect(messages(ui.topic, 'eject_seed')).toHaveLength(0);
  expect(messages(ui.topic, 'eject_disk')).toHaveLength(0);
  fireEvent.click(ui.getByText('Отмена'));
  expect(JSON.parse(messages(ui.topic, 'abort')[0].payload)).toEqual({
    operation_id: 8,
  });
});

test('защищённый диск допускает добавление гена и показывает ограничение записи', () => {
  const ui = setup({
    seed: 'Семена томата',
    disk: 'Огнестойкость',
    disk_read_only: true,
    disk_gene_type: 'trait',
    can_insert: true,
    has_products: true,
  });
  expect(ui.container.textContent).toContain('извлечение генов на него недоступно');
  fireEvent.click(ui.getByText('Добавить ген: Огнестойкость'));
  expect(messages(ui.topic, 'insert')).toHaveLength(1);
  expect(ui.container.textContent).toContain('Гены синтеза реагентов');
  expect(ui.container.textContent).toContain('Гены свойств');
});

test.each(['Отмена', 'Подтвердить'])(
  '%s: обновление закрывает подтверждение и разблокирует материалы',
  (button) => {
    const ui = setup({
      seed: 'Семена томата',
      disk: 'Пустой диск',
      operation: { id: 9, type: 'remove', gene: 'Скользкая кожура' },
    });
    expect(ui.getByText('Подтверждение операции')).toBeTruthy();
    fireEvent.click(ui.getByText(button));
    ui.store.dispatch(backendUpdate({ data: { operation: null } }));
    ui.rerender(<PlantDnaManipulator />);
    expect(ui.queryByText('Подтверждение операции')).toBeNull();
    expect(ui.getByText('Основные гены')).toBeTruthy();
    fireEvent.click(ui.getByText('Извлечь'));
    expect(messages(ui.topic, 'eject_seed')).toHaveLength(1);
  },
);

test('отклонённая операция показывает причину отказа после обновления', () => {
  const ui = setup({
    seed: 'Семена томата',
    disk: 'Пустой диск',
    operation: { id: 10, type: 'extract', gene: 'Потенция: 100' },
  });
  ui.store.dispatch(
    backendUpdate({
      data: {
        operation: null,
        operation_error: 'Операция отменена: диск защищён от записи.',
        disk_read_only: true,
      },
    }),
  );
  ui.rerender(<PlantDnaManipulator />);
  expect(ui.queryByText('Подтверждение операции')).toBeNull();
  expect(ui.getByText('Операция отменена: диск защищён от записи.')).toBeTruthy();
});
