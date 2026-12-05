import { fireEvent, render, within } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { type DemocracyPoll } from './common/DemocracyPoll';
import { DemocracyAdmin } from './DemocracyAdmin';

test('панель администрации обновляет голоса и лидера активного опроса', () => {
  const poll: DemocracyPoll = {
    id: 1,
    question: 'Провести мероприятие?',
    creator: 'Tester',
    created: '06.12.2026',
    duration: '1 час',
    remaining: '45 минут',
    status: 'active',
    voter_count: 0,
    is_rounds: false,
    rounds_total: 0,
    rounds_completed: 0,
    rounds_left: 0,
    voted: false,
    voted_index: 0,
    voted_text: null,
    total_votes: 0,
    options: [
      { index: 1, text: 'Да', selected: false, votes: 0, percent: 0 },
      { index: 2, text: 'Нет', selected: false, votes: 0, percent: 0 },
    ],
  };
  (global as any).Byond = { winset: () => {}, winget: () => Promise.resolve(null) };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'DemocracyAdmin' },
    data: {
      active: [poll],
      archive: [{ ...poll, id: 2, status: 'closed' }],
    },
  }));

  const ui = render(<DemocracyAdmin />);
  const active = ui.getByText('Активное голосование').closest<HTMLElement>('.Section')!;
  const archive = ui.getByText('Результаты').closest<HTMLElement>('.Section')!;
  expect(active.closest('[hidden]')).toBeNull();
  expect(archive.closest('[hidden]')).not.toBeNull();
  const results = within(active);
  expect(results.getAllByText('0 голосов')).toHaveLength(2);
  expect(results.queryByText(/Лидер:/)).toBeNull();
  expect(results.getByText('45 минут')).toBeTruthy();

  const updatedPoll = {
    ...poll,
    voter_count: 3,
    total_votes: 3,
    winner: 'Да',
    options: [
      { ...poll.options[0], votes: 2, percent: 66.7, leader: true },
      { ...poll.options[1], votes: 1, percent: 33.3 },
    ],
  };
  store.dispatch(backendUpdate({ data: { active: [updatedPoll] } }));
  ui.rerender(<DemocracyAdmin />);

  expect(results.getByText('2 голоса')).toBeTruthy();
  expect(results.getByText('1 голос')).toBeTruthy();
  expect(results.getByText('66.7%')).toBeTruthy();
  expect(results.getByText(/Лидер:/).textContent).toContain('Лидер: Да');
  expect(results.queryByText(/Победитель:/)).toBeNull();

  fireEvent.click(ui.getByText('Архив (1)'));
  expect(active.closest('[hidden]')).not.toBeNull();
  expect(archive.closest('[hidden]')).toBeNull();
});
