import { fireEvent, render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { Uplink } from './Uplink';

const setup = (reputationProfile) => {
  global.Byond = { winset: () => {}, topic: jest.fn() };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'Uplink' },
    data: {
      theme: 'inteq',
      telecrystals: 10,
      currencySymbol: 'CR',
      categories: [],
      reputationProfile,
    },
  }));
  render(<Uplink />);
};

const profile = {
  name: 'Оперативник',
  reputation: 1000,
  current_threshold: 1000,
  next_threshold: 0,
  completed_goals: 0,
  earned_tc: 10,
  available_tc: 10,
  contracts: [],
  contract_pool: [],
  perks: {},
  perk_cooldowns: {},
  recruit_candidates: [],
  final_mission_unlocked: 1,
  final_mission: {
    title: 'Операция «Перехват»',
    description: 'Не допустите эвакуации руководителей.',
  },
};

test('последняя миссия появляется в досье только после достижения порога', () => {
  setup({ ...profile, final_mission_unlocked: 0, final_mission: null });
  fireEvent.click(screen.getByText('Досье Renegade'));
  expect(screen.queryByText('Последняя миссия')).toBeNull();
});

test('досье показывает одну выпавшую последнюю миссию', () => {
  setup(profile);
  fireEvent.click(screen.getByText('Досье Renegade'));
  fireEvent.click(screen.getByText('Последняя миссия'));
  expect(screen.getByText('Операция «Перехват»')).toBeTruthy();
  expect(screen.getByText('Не допустите эвакуации руководителей.')).toBeTruthy();
  const actionsBeforeActivation = global.Byond.topic.mock.calls
    .filter(([message]) => message.type === 'act/traitor_reputation_action')
    .map(([message]) => JSON.parse(message.payload));
  expect(actionsBeforeActivation).not.toContainEqual({ subaction: 'activate_final_mission' });
  fireEvent.click(screen.getByText('Активировать испытание'));
  const activationActions = global.Byond.topic.mock.calls
    .filter(([message]) => message.type === 'act/traitor_reputation_action')
    .map(([message]) => JSON.parse(message.payload));
  expect(activationActions).toContainEqual({ subaction: 'activate_final_mission' });
});

test('вкладка способностей показывает полученные способности', () => {
  setup({
    ...profile,
    granted_abilities: [
      { name: 'Отключение АПЦ', branch: 'stealth', threshold: 150 },
      { name: 'Клинок богомола', branch: 'assault', threshold: 600 },
    ],
  });
  fireEvent.click(screen.getByText('Досье Renegade'));
  fireEvent.click(screen.getByText('Способности'));
  expect(screen.getByText('Отключение АПЦ')).toBeTruthy();
  expect(screen.getByText('Клинок богомола')).toBeTruthy();
  expect(screen.getByText(/Скрытность/)).toBeTruthy();
});

test('последняя миссия без санкции командования помечена закрытой', () => {
  setup({ ...profile, final_mission_blocked_medium: 1, final_mission_type: 'crystal' });
  fireEvent.click(screen.getByText('Досье Renegade'));
  fireEvent.click(screen.getByText('Последняя миссия'));
  expect(screen.getByText(/уровень угрозы станции недостаточен/)).toBeTruthy();
  expect(screen.getByText(/Тип испытания: Каскад/)).toBeTruthy();
});
