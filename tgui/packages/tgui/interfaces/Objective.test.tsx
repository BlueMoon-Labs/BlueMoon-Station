import { act, fireEvent, render, screen, within } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { Objective } from './Objective';

jest.mock('./Objective.scss', () => ({}));

const difficulties = [
  { level: 1, title: 'I — нормальная', required_completions: 0, enemy_counts: [12, 0, 0, 0], reward: 'Сервисный ящик', bonus_chance: 10 },
  { level: 2, title: 'II — повышенная', required_completions: 2, enemy_counts: [18, 6, 0, 0], reward: 'Инженерный ящик', bonus_chance: 20 },
  { level: 3, title: 'III — тяжёлая', required_completions: 5, enemy_counts: [20, 12, 4, 0], reward: 'Оружейный ящик', bonus_chance: 30 },
  { level: 4, title: 'IV — экстремальная', required_completions: 9, enemy_counts: [24, 16, 6, 2], reward: 'Уникальный шаблон', bonus_chance: 40 },
];
const mission = {
  id: 0,
  name: 'Экстракция Артефакта',
  station_name: 'Тестовый аванпост',
  mission_type: 'Извлечение артефакта',
  mission_icon: 'gem',
  difficulty_level: 1,
  signal_type: 'Шипящий сигнал',
  signal_theme: 'abandoned',
  target_count: 1,
  target_description: 'Доставить артефакт на станцию',
  description: 'Найдите артефакт на аванпосте.',
  spawned_enemy_counts: null,
  is_active: 0,
  is_generated: 0,
};

const setup = (overrides: object = {}) => {
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'Objective' },
    data: { difficulties, possible_objectives: [mission], active_objectives: [], completions: 0, pending_rewards: 0, contract_limit: 6, ...overrides },
  }));
  return { topic, store, ...render(<Objective />) };
};

const sent = (topic: jest.Mock, action: string) =>
  topic.mock.calls.filter(([message]) => message.type === `act/${action}`).map(([message]) => JSON.parse(message.payload));
const dossier = () => within(screen.getByLabelText('Досье контракта'));

test('цветные вкладки, карточка, иллюстрация и досье заменяют длинный список', () => {
  const ui = setup();
  expect(screen.getByRole('navigation', { name: 'Тиры экспедиций' })).toBeTruthy();
  expect(screen.getByRole('navigation', { name: 'Разделы атласа' })).toBeTruthy();
  expect(screen.getByRole('button', { name: 'Контракт №0: Экстракция Артефакта' })).toBeTruthy();
  expect(dossier().getByText('Извлечение артефакта')).toBeTruthy();
  expect(dossier().getByText('Доставить артефакт на станцию')).toBeTruthy();
  expect(ui.container.querySelector('.Objective__signal--abandoned')).toBeTruthy();
  expect(ui.container.querySelectorAll('.Objective__scene--space')).toHaveLength(2);
  expect(ui.container.querySelectorAll('.Objective__enemy')).toHaveLength(4);
});

test('фиксированные тиры фильтруют контракты, а принятие отправляет только ID', () => {
  const ui = setup({ completions: 2, possible_objectives: [mission, { ...mission, id: 20, difficulty_level: 2 }] });
  fireEvent.click(screen.getByRole('button', { name: /Столкновение/ }));
  expect(screen.queryByRole('button', { name: /Контракт №0:/ })).toBeNull();
  expect(screen.getByRole('button', { name: /Контракт №20:/ })).toBeTruthy();
  expect(dossier().getByText('Инженерный ящик')).toBeTruthy();
  fireEvent.click(screen.getByText('Принять контракт'));
  expect(sent(ui.topic, 'assign')).toEqual([{ id: 20 }]);
  expect(ui.container.querySelector('.Objective--tier2')).toBeTruthy();
});

test('активная миссия не блокирует принятие другого контракта', () => {
  const ui = setup({ active_objectives: [{ ...mission, id: 1, is_active: 1 }] });
  fireEvent.click(screen.getByRole('button', { name: /Контракт №0:/ }));
  fireEvent.click(screen.getByText('Принять контракт'));
  expect(sent(ui.topic, 'assign')).toEqual([{ id: 0 }]);
  fireEvent.click(screen.getByRole('button', { name: 'Активные' }));
  expect(screen.queryByRole('button', { name: /Контракт №0:/ })).toBeNull();
  expect(screen.getByRole('button', { name: /Контракт №1:/ })).toBeTruthy();
  expect(dossier().getByText('Маяк на орбитальной карте')).toBeTruthy();
});

test('отмена адресуется выбранному контракту, а не последнему принятому', () => {
  const ui = setup({ active_objectives: [{ ...mission, id: 1, is_active: 1 }, { ...mission, id: 2, is_active: 1 }] });
  fireEvent.click(screen.getByRole('button', { name: /Контракт №2:/ }));
  fireEvent.click(screen.getByText('Отменить миссию'));
  fireEvent.click(screen.getByText('Подтвердить отмену контракта'));
  expect(sent(ui.topic, 'remove')).toEqual([{ id: 2 }]);
});

test('неподходящее предложение можно отклонить до принятия', () => {
  const { topic } = setup();
  fireEvent.click(screen.getByText('Отклонить контракт'));
  fireEvent.click(screen.getByText('Подтвердить отмену контракта'));
  expect(sent(topic, 'remove')).toEqual([{ id: 0 }]);
  expect(sent(topic, 'assign')).toEqual([]);
});

test('закрытый тир показывает прогресс и награду, но не позволяет принять контракт', () => {
  const { topic } = setup({ possible_objectives: [mission, { ...mission, id: 4, difficulty_level: 4 }] });
  fireEvent.click(screen.getByRole('button', { name: /Предел/ }));
  expect(screen.getByText('Допуск ещё не открыт')).toBeTruthy();
  expect(screen.getByText('Успешных экспедиций: 0 / 9')).toBeTruthy();
  expect(screen.getByText('Уникальный шаблон')).toBeTruthy();
  expect(screen.queryByText('Принять контракт')).toBeNull();
  expect(sent(topic, 'assign')).toEqual([]);
});

test.each([
  ['forest', 'Лесной планетоид'], ['desert', 'Пустынный планетоид'],
  ['snow', 'Снежный планетоид'], ['lavaland', 'Вулканический планетоид'],
])('биом %s имеет цветную сцену и обозначение в досье', (biome, label) => {
  const ui = setup({ possible_objectives: [{ ...mission, planet_biome: biome, biome_name: label }] });
  expect(ui.container.querySelectorAll(`.Objective__scene--${biome}`)).toHaveLength(2);
  expect(dossier().getByText(label)).toBeTruthy();
  expect(ui.container.querySelectorAll(`svg[aria-label="${label}"]`)).toHaveLength(2);
});

test('при нулевых числовых флагах не рисуется случайный ноль', () => {
  const ui = setup();
  expect(ui.container.querySelector('.Objective__missionState')).toBeNull();
  expect(dossier().getByText('Принять контракт')).toBeTruthy();
  expect([...ui.container.querySelectorAll('.Objective__dossierBody, .Objective__orders')].flatMap((node) => [...node.childNodes]).filter((node) => node.nodeType === 3 && node.textContent === '0')).toHaveLength(0);
});

test('формирующуюся карту нельзя отменить кнопкой во время генерации', () => {
  const { topic } = setup({ possible_objectives: [], active_objectives: [{ ...mission, is_active: 1, is_generating: 1 }] });
  expect(screen.getByText('Формирование сектора…')).toBeTruthy();
  const cancel = screen.getByText('Отменить миссию');
  expect(cancel.closest('.Button')?.getAttribute('aria-disabled')).toBe('true');
  fireEvent.click(cancel);
  expect(sent(topic, 'remove')).toEqual([]);
});

test('диапазоны и шансы противников показаны отдельно по четырём цветным тирам', () => {
  setup({ possible_objectives: [{ ...mission, enemy_profiles: [{ min: [12, 2, 0, 0], max: [12, 3, 1, 0], chance: [100, 100, 15, 100] }] }] });
  const enemies = within(screen.getByLabelText('Состав противника'));
  expect(enemies.getByText('2–3')).toBeTruthy();
  expect(enemies.getByText('шанс 15%')).toBeTruthy();
  expect(enemies.getByText('Точный состав определяется при генерации сектора.')).toBeTruthy();
});

test('после генерации показывается фактический состав вместо диапазонов', () => {
  setup({ possible_objectives: [], active_objectives: [{ ...mission, is_active: 1, is_generated: 1, spawned_enemy_counts: [0, 36, 4, 0] }] });
  const enemies = within(screen.getByLabelText('Состав противника'));
  expect(enemies.getByText('Подтверждённый состав')).toBeTruthy();
  expect(enemies.getByText('36')).toBeTruthy();
  expect(enemies.getByText('4')).toBeTruthy();
  expect(screen.getByText('Сектор разведан')).toBeTruthy();
});

test('снабжение показывает бесплатную доставку и очередь', () => {
  setup({ pending_rewards: 3 });
  fireEvent.click(screen.getByRole('button', { name: 'Снабжение' }));
  expect(screen.getByText('Сервисный ящик')).toBeTruthy();
  expect(screen.getByText('10%')).toBeTruthy();
  expect(screen.getByText(/Кредиты и очки за контракт не начисляются/)).toBeTruthy();
});

test('после удаления выбранной миссии досье переключается на оставшуюся без побочных запросов', () => {
  const ui = setup({ possible_objectives: [mission, { ...mission, id: 2, name: 'Второй контракт' }] });
  act(() => ui.store.dispatch(backendUpdate({ data: { possible_objectives: [{ ...mission, id: 2, name: 'Второй контракт' }] } })));
  ui.rerender(<Objective />);
  expect(dossier().getByText('Второй контракт')).toBeTruthy();
  expect(sent(ui.topic, 'assign')).toEqual([]);
  expect(sent(ui.topic, 'remove')).toEqual([]);
});

test('пустые каталог и вкладка активных миссий имеют отдельные состояния', () => {
  setup({ possible_objectives: [] });
  expect(screen.getByText('Ожидаем новые контракты')).toBeTruthy();
  fireEvent.click(screen.getByRole('button', { name: 'Активные' }));
  expect(screen.getByText('Нет активных миссий этого тира')).toBeTruthy();
  expect(screen.queryByText('Отменить миссию')).toBeNull();
});
