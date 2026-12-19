import { fireEvent, render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../../backend';
import { AntagsSection } from './AntagsSection';

let actionTime = 0;

beforeEach(() => {
  // sendAct keeps its 50ms duplicate-delivery guard across renders.
  actionTime += 100;
  jest.spyOn(Date, 'now').mockReturnValue(actionTime);
});

afterEach(() => {
  jest.restoreAllMocks();
});

function renderAntags({ banStatus = 'ready', wizardPriority = -1 } = {}) {
  const topic = jest.fn();
  (global as any).Byond = { topic };
  const store = createStore(combineReducers({ backend: backendReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'GamePreferences' },
    data: {
      antag_roles: {
        traitor: { name: 'Предатель', sprite: 'traitor', priority: 1, banned: false },
        brother: { name: 'Кровный брат', sprite: 'brother', priority: -1, banned: false },
        wizard: { name: 'Волшебник', sprite: 'wizard', priority: wizardPriority, banned: true },
      },
      antag_groups: [
        {
          name: 'Начало раунда',
          stage: 'roundstart',
          roles: ['traitor', 'brother', 'wizard'],
          priorities: { traitor: 1, brother: -1, wizard: wizardPriority },
        },
        {
          name: 'Позднее прибытие',
          stage: 'latejoin',
          roles: ['traitor'],
          // Роль выключена именно при позднем прибытии, но включена на старте.
          priorities: { traitor: -1 },
        },
      ],
      antag_ban_status: banStatus,
      no_antag: 0,
      midround_antag: true,
      preferred_chaos_level: 2,
      antag_objective_style: 'quiet',
      antag_objective_styles: [
        { value: 'quiet', name: 'Без убийств', description: 'описание тихого' },
        { value: 'normal', name: 'Как выпадет', description: 'описание обычного' },
        { value: 'violent', name: 'Больше убийств', description: 'описание кровавого' },
      ],
    },
  }));
  render(<AntagsSection />);
  return (action: string) => topic.mock.calls
    .map(([message]) => message)
    .filter((message) => message.type === `act/${action}`)
    .map((message) => JSON.parse(message.payload));
}

test('стиль заданий показывает описание выбранного и отправляет новый стиль', () => {
  const payloads = renderAntags();
  expect(screen.queryByText('0')).toBeNull();
  expect(screen.getByText('Стиль заданий')).toBeTruthy();
  expect(screen.getByText('описание тихого')).toBeTruthy();
  expect(screen.getByText('Без убийств')).toBeTruthy();
  fireEvent.click(screen.getByText('Без убийств'));
  fireEvent.click(screen.getByText('Больше убийств'));
  expect(payloads('set_antag_objective_style')).toEqual([{ value: 'violent' }]);
});

test('карточки одной роли в разных группах независимы, блокируют бан и отправляют этап', () => {
  const payloads = renderAntags();
  const traitorCards = screen.getAllByRole('button', { name: 'Предатель' });

  expect(traitorCards.map((card) => card.getAttribute('aria-pressed'))).toEqual(['true', 'false']);
  fireEvent.click(traitorCards[1]);
  fireEvent.click(screen.getByRole('button', { name: 'Волшебник' }));
  fireEvent.click(screen.getAllByRole('button', { name: 'Включить все' })[0]);
  fireEvent.click(screen.getAllByRole('button', { name: 'Выключить все' })[0]);
  fireEvent.click(screen.getAllByRole('button', { name: 'Приоритет: Предатель' })[0]);

  expect(payloads('set_antags')).toEqual([
    { roles: ['traitor'], enabled: true, stage: 'latejoin' },
    { roles: ['traitor', 'brother', 'wizard'], enabled: true, stage: 'roundstart' },
    { roles: ['traitor', 'brother', 'wizard'], enabled: false, stage: 'roundstart' },
  ]);
  expect(payloads('set_antag_priority')).toEqual([{ role: 'traitor', value: 0, stage: 'roundstart' }]);
});

test('ранее выбранную заблокированную роль можно отключить отдельно', () => {
  const payloads = renderAntags({ wizardPriority: 0 });
  fireEvent.click(screen.getByRole('button', { name: 'Волшебник' }));
  expect(payloads('set_antags')).toEqual([{ roles: ['wizard'], enabled: false, stage: 'roundstart' }]);
});

test.each(['loading', 'unavailable'])('проверка банов: состояние %s блокирует только включение и смену приоритета', (banStatus) => {
  const payloads = renderAntags({ banStatus });
  expect(screen.getByRole('status').textContent).toContain('Пока можно только отключать роли.');
  fireEvent.click(screen.getByRole('button', { name: 'Кровный брат' }));
  const enableAll = screen.getAllByRole('button', { name: 'Включить все' })[0];
  const priority = screen.getAllByRole('button', { name: 'Приоритет: Предатель' })[0];
  expect(enableAll.getAttribute('aria-disabled')).toBe('true');
  expect(priority.getAttribute('aria-disabled')).toBe('true');
  fireEvent.click(enableAll);
  fireEvent.click(priority);
  fireEvent.click(screen.getAllByRole('button', { name: 'Предатель' })[0]);

  expect(payloads('set_antags')).toEqual([{ roles: ['traitor'], enabled: false, stage: 'roundstart' }]);
  expect(payloads('set_antag_priority')).toEqual([]);
  if (banStatus === 'unavailable') {
    fireEvent.click(screen.getByRole('button', { name: 'Повторить проверку' }));
    expect(payloads('retry_antag_bans')).toHaveLength(1);
  }
});
