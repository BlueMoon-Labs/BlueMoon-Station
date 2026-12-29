import { fireEvent, render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { Objective } from './Objective';

const difficulties = [
  { level: 1, title: 'I — нормальная', required_completions: 0, enemy_counts: [12, 0, 0, 0], reward: 'Сервисный ящик', bonus_chance: 10 },
  { level: 2, title: 'II — повышенная', required_completions: 2, enemy_counts: [18, 6, 0, 0], reward: 'Инженерный ящик', bonus_chance: 20 },
  { level: 3, title: 'III — тяжёлая', required_completions: 5, enemy_counts: [20, 12, 4, 0], reward: 'Оружейный ящик', bonus_chance: 30 },
  { level: 4, title: 'IV — экстремальная', required_completions: 9, enemy_counts: [24, 16, 6, 2], reward: 'Уникальный шаблон', bonus_chance: 40 },
];
const mission = {
  id: 0,
  name: 'Экстракция Артефакта',
  mission_type: 'Извлечение артефакта',
  difficulty_level: 1,
  signal_type: 'Шипящий сигнал',
  target_count: 1,
  target_description: 'Доставить артефакт на станцию',
  description: 'Найдите артефакт на аванпосте.',
  spawned_enemy_counts: null,
};

const setup = (overrides: object = {}) => {
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'Objective' },
    data: {
      difficulties,
      possible_objectives: [mission],
      selected_objective: null,
      completions: 0,
      pending_rewards: 0,
      ...overrides,
    },
  }));
  render(<Objective />);
  return topic;
};

const sent = (topic: jest.Mock, action: string) =>
  topic.mock.calls.filter(([message]) => message.type === `act/${action}`).map(([message]) => JSON.parse(message.payload));

test('миссия, сложность и сигнал независимы; нулевые значения не оставляют мусор в JSX', () => {
  setup();
  expect(screen.getByText('Миссия: Экстракция Артефакта')).toBeTruthy();
  expect(screen.getByText('Шипящий сигнал')).toBeTruthy();
  expect(screen.getByText(/12 юнитов — T1: 12, T2: 0, T3: 0, T4: 0/)).toBeTruthy();
  expect(screen.getByText('Ящиков ожидает доставки: 0')).toBeTruthy();
  expect(screen.queryByText(/кредитов окупит/)).toBeNull();
});

test('открытая сложность меняет состав врага и отправляется вместе с ID миссии', () => {
  const topic = setup({ completions: 2 });
  fireEvent.click(screen.getByRole('button', { name: 'II — повышенная' }));
  expect(screen.getByText(/24 юнитов — T1: 18, T2: 6, T3: 0, T4: 0/)).toBeTruthy();
  expect(screen.getByText('Инженерный ящик')).toBeTruthy();
  fireEvent.click(screen.getByText('Принять миссию'));
  expect(sent(topic, 'assign')).toEqual([{ id: 0, difficulty: 2 }]);
});

test('закрытая сложность недоступна; активная миссия блокирует принятие других', () => {
  const topic = setup({ selected_objective: { ...mission, id: 1, difficulty_level: 2 } });
  const accept = screen.getByText('Принять миссию');
  expect(accept.closest('.Button')?.className).toMatch(/Button--disabled/);
  fireEvent.click(accept);
  expect(sent(topic, 'assign')).toEqual([]);
  expect(screen.getByText('Выполняется: Экстракция Артефакта')).toBeTruthy();
});

test('нельзя выбрать закрытый уровень; доступный остаётся выбранным', () => {
  const topic = setup();
  const locked = screen.getByRole('button', { name: 'IV — экстремальная' });
  expect(locked.getAttribute('aria-disabled')).toBe('true');
  fireEvent.click(locked);
  fireEvent.click(screen.getByText('Принять миссию'));
  expect(sent(topic, 'assign')).toEqual([{ id: 0, difficulty: 1 }]);
});

test('без предложений и активной миссии отображается пустое состояние', () => {
  setup({ possible_objectives: [] });
  expect(screen.getByText('Новые контракты пока не поступили.')).toBeTruthy();
  expect(screen.queryByText('Отказаться от миссии')).toBeNull();
});

test.each([
  ['forest', 'Лесной планетоид'],
  ['desert', 'Пустынный планетоид'],
  ['snow', 'Снежный планетоид'],
  ['lavaland', 'Вулканический планетоид'],
])('планетарный контракт %s показывает биом и планету, сохраняя тип задачи', (biome, label) => {
  setup({ possible_objectives: [{ ...mission, planet_biome: biome, biome_name: label }] });
  expect(screen.getByRole('img', { name: label })).toBeTruthy();
  expect(screen.getByText(label)).toBeTruthy();
  expect(screen.getByText('Извлечение артефакта')).toBeTruthy();
});

test('у космического контракта нет планеты; активный контракт сохраняет биом', () => {
  setup({ selected_objective: { ...mission, id: 1, planet_biome: 'snow', biome_name: 'Снежный планетоид' } });
  expect(screen.getAllByRole('img')).toHaveLength(1);
  expect(screen.getByText('Космическая руина')).toBeTruthy();
  expect(screen.getByText('Снежный планетоид')).toBeTruthy();
});

const spiderProfiles = [
  { min: [12, 2, 0, 0], max: [12, 3, 0, 0], chance: [100, 100, 100, 100] },
  { min: [18, 8, 1, 0], max: [18, 8, 1, 0], chance: [100, 100, 15, 100] },
  { min: [0, 24, 2, 0], max: [0, 24, 3, 0], chance: [100, 100, 100, 100] },
  { min: [0, 36, 3, 1], max: [0, 36, 5, 1], chance: [100, 100, 100, 5] },
];

test('шипящий сигнал показывает свои диапазоны и шансы боссов вместо общих чисел', () => {
  setup({ completions: 9, possible_objectives: [{ ...mission, enemy_profiles: spiderProfiles }] });
  expect(screen.getByText('T1: 12, T2: 2–3, T3: 0, T4: 0')).toBeTruthy();
  fireEvent.click(screen.getByRole('button', { name: 'II — повышенная' }));
  expect(screen.getByText('T1: 18, T2: 8, T3: 1 (шанс 15%), T4: 0')).toBeTruthy();
  fireEvent.click(screen.getByRole('button', { name: 'IV — экстремальная' }));
  expect(screen.getByText('T1: 0, T2: 36, T3: 3–5, T4: 1 (шанс 5%)')).toBeTruthy();
});

test('после генерации показывается фактический состав, а не повторный бросок', () => {
  setup({
    possible_objectives: [],
    selected_objective: {
      ...mission,
      difficulty_level: 4,
      enemy_profiles: spiderProfiles,
      spawned_enemy_counts: [0, 36, 4, 0],
    },
  });
  expect(screen.getByText(/40 юнитов — T1: 0, T2: 36, T3: 4, T4: 0/)).toBeTruthy();
  expect(screen.queryByText(/шанс 5%/)).toBeNull();
});
