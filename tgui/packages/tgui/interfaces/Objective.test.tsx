import { act, fireEvent, render, screen, within } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { Objective } from './Objective';

jest.mock('./Objective.scss', () => ({}));

const difficulties = [
  { level: 1, title: 'I — нормальная', required_completions: 0, completions: 0, unlocked: 1, enemy_counts: [12, 0, 0, 0], reward: 'Сервисный ящик', bonus_description: '30%: диски; 40%: трофеи; 20%: ресурсы; 10%: оружие' },
  { level: 2, title: 'II — повышенная', required_completions: 3, completions: 0, unlocked: 0, enemy_counts: [18, 6, 0, 0], reward: 'Инженерный ящик', bonus_description: 'Таблица II тира ещё не задана' },
  { level: 3, title: 'III — тяжёлая', required_completions: 3, completions: 0, unlocked: 0, enemy_counts: [20, 12, 4, 0], reward: 'Оружейный ящик', bonus_description: 'Таблица III тира ещё не задана' },
  { level: 4, title: 'IV — экстремальная', required_completions: 3, completions: 0, unlocked: 0, enemy_counts: [24, 16, 6, 2], reward: 'Уникальный шаблон', bonus_description: 'Таблица IV тира ещё не задана' },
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
  reward_cards: [],
  reward_department: 'MED',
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
  const ui = setup({ completions: 3, difficulties: difficulties.map((entry) => ({ ...entry, completions: entry.level === 1 ? 3 : 0, unlocked: entry.level <= 2 ? 1 : 0 })), possible_objectives: [mission, { ...mission, id: 20, difficulty_level: 2 }] });
  fireEvent.click(screen.getByRole('button', { name: /Столкновение/ }));
  expect(screen.queryByRole('button', { name: /Контракт №0:/ })).toBeNull();
  expect(screen.getByRole('button', { name: /Контракт №20:/ })).toBeTruthy();
  expect(dossier().getByText('Инженерный ящик')).toBeTruthy();
  fireEvent.click(screen.getByText('Принять контракт'));
  expect(sent(ui.topic, 'assign')).toEqual([]);
  fireEvent.click(screen.getByText('Подтвердить контракт'));
  expect(sent(ui.topic, 'assign')).toEqual([{ id: 20 }]);
  expect(ui.container.querySelector('.Objective--tier2')).toBeTruthy();
});

test('активная миссия не блокирует принятие другого контракта', () => {
  const ui = setup({ active_objectives: [{ ...mission, id: 1, is_active: 1 }] });
  fireEvent.click(screen.getByRole('button', { name: /Контракт №0:/ }));
  fireEvent.click(screen.getByText('Принять контракт'));
  fireEvent.click(screen.getByText('Подтвердить контракт'));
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

test.each<[number, string, string, string]>([
  [2, 'Столкновение', 'I', 'Инженерный ящик'],
  [3, 'Прорыв', 'II', 'Оружейный ящик'],
  [4, 'Предел', 'III', 'Уникальный шаблон'],
])('тир %s требует три победы предыдущего тира, а не общий счётчик', (level, label, previousNumeral, reward) => {
  const ui = setup({ completions: 99, difficulties: difficulties.map((entry) => ({ ...entry, completions: entry.level === level - 1 ? 2 : 0 })), possible_objectives: [mission, { ...mission, id: level, difficulty_level: level }] });
  fireEvent.click(screen.getByRole('button', { name: new RegExp(label) }));
  expect(screen.getByText('Допуск ещё не открыт')).toBeTruthy();
  expect(screen.getByText(`Побед в тире ${previousNumeral}: 2 / 3`)).toBeTruthy();
  expect(screen.getByText(`Тир ${['I', 'II', 'III', 'IV'][level - 1]} · побед в ${previousNumeral}: 2/3`)).toBeTruthy();
  expect(screen.getByText(reward)).toBeTruthy();
  expect(parseFloat((ui.container.querySelector('.Objective__progress i') as HTMLElement).style.width)).toBeCloseTo(200 / 3);
  expect(screen.queryByText('Принять контракт')).toBeNull();
  expect(sent(ui.topic, 'assign')).toEqual([]);

  act(() => ui.store.dispatch(backendUpdate({ data: { completions: 100, difficulties: difficulties.map((entry) => ({ ...entry, completions: entry.level === level - 1 ? 3 : 0, unlocked: entry.level === level || entry.level === 1 ? 1 : 0 })) } })));
  ui.rerender(<Objective />);
  expect(screen.queryByText('Допуск ещё не открыт')).toBeNull();
  expect(dossier().getByText(reward)).toBeTruthy();
  fireEvent.click(screen.getByText('Принять контракт'));
  fireEvent.click(screen.getByText('Подтвердить контракт'));
  expect(sent(ui.topic, 'assign')).toEqual([{ id: level }]);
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
  expect(screen.getByText('Гарантирован')).toBeTruthy();
  expect(screen.getByText('30%: диски; 40%: трофеи; 20%: ресурсы; 10%: оружие')).toBeTruthy();
  expect(screen.getByText(/Кредиты и очки за контракт не начисляются/)).toBeTruthy();
});

test('после подтверждения сервер предлагает три карточки и принимает выбранный отдел отдельно', () => {
  const ui = setup({ possible_objectives: [{ ...mission, reward_department: null }] });
  fireEvent.click(screen.getByText('Принять контракт'));
  fireEvent.click(screen.getByText('Подтвердить контракт'));
  const pendingMission = {
    ...mission, is_active: 1, reward_department: null,
    reward_cards: [
      { id: 'SRV', title: 'Сервис', icon: 'utensils' },
      { id: 'MED', title: 'Медицинский отсек', icon: 'briefcase-medical' },
      { id: 'SCI', title: 'РНД', icon: 'flask' },
    ],
  };
  act(() => ui.store.dispatch(backendUpdate({ data: { possible_objectives: [], active_objectives: [pendingMission] } })));
  ui.rerender(<Objective />);
  const cards = within(screen.getByLabelText('Выбор награды отдела'));
  expect(cards.getAllByRole('button')).toHaveLength(3);
  expect(cards.queryByText('Инженерия')).toBeNull();
  expect(screen.getByText('Выберите карточку для активации маяка')).toBeTruthy();
  expect(sent(ui.topic, 'select_reward')).toEqual([]);
  fireEvent.click(cards.getByRole('button', { name: /Медицинский отсек/ }));
  expect(sent(ui.topic, 'select_reward')).toEqual([{ id: 0, department: 'MED' }]);
  act(() => ui.store.dispatch(backendUpdate({ data: { active_objectives: [{ ...pendingMission, reward_department: 'MED', reward_department_title: 'Медицинский отсек' }] } })));
  ui.rerender(<Objective />);
  expect(screen.queryByLabelText('Выбор награды отдела')).toBeNull();
  expect(dossier().getByText('Медицинский отсек')).toBeTruthy();
  expect(screen.getByText('Маяк на орбитальной карте')).toBeTruthy();
});

test('карточки ожидающего контракта восстанавливаются при повторном открытии без переброса', () => {
  const pendingMission = { ...mission, is_active: 1, reward_department: null, reward_cards: [
    { id: 'ENG', title: 'Инженерия', icon: 'wrench' },
    { id: 'CAR', title: 'Карго', icon: 'boxes-stacked' },
    { id: 'SRV', title: 'Сервис', icon: 'utensils' },
  ] };
  const ui = setup({ possible_objectives: [], active_objectives: [pendingMission] });
  const titles = () => within(screen.getByLabelText('Выбор награды отдела')).getAllByRole('button').map((card) => card.textContent);
  const before = titles();
  fireEvent.click(screen.getByRole('button', { name: 'Снабжение' }));
  fireEvent.click(screen.getByRole('button', { name: 'Контракты' }));
  expect(titles()).toEqual(before);
  expect(sent(ui.topic, 'assign')).toEqual([]);
  expect(sent(ui.topic, 'select_reward')).toEqual([]);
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
