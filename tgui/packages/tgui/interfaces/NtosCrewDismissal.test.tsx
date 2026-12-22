import { render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { CrewDismissalContent } from './NtosCrewDismissal';

const base = {
  authorized: false,
  issuer: null,
  card_primary: null,
  card_secondary: null,
  crew: [],
  has_scanner: false,
  has_printer: false,
  paper_loaded: false,
  paper_name: null,
  record: null,
  paper_check: null,
  error: null,
  notice: null,
};

const setup = (data: Record<string, unknown> = {}) => {
  (global as any).Byond = { winset: () => {}, topic: jest.fn() };
  const store = createStore(combineReducers({ backend: backendReducer }));
  setGlobalStore(store);
  store.dispatch(
    backendUpdate({
      config: { interface: 'NtosCrewDismissal' },
      data: { ...base, ...data },
    }),
  );
  return render(<CrewDismissalContent />);
};

const crewEntry = {
  name: 'Иван Иванов',
  first: 'Иван',
  last: 'Иванов',
  rank: 'Инженер',
  real_rank: 'Station Engineer',
  species: 'Человек',
  head: false,
};

const record = {
  serial: 'HR-1-00001',
  issuer_name: 'Пётр Петров',
  issuer_title: 'Глава персонала',
  issuer_stamp: 'Глава персонала',
  employee_name: 'Иван Иванов',
  employee_job: 'Station Engineer',
  employee_race: 'Человек',
  reason: 'Халатность',
  articles: '201',
  nrp_points: '1.2',
  command_count: 2,
  required_stamps: 2,
  state: 'printed',
  approved: false,
  ban_id: 0,
};

describe('NtosCrewDismissal', () => {
  test('без карты главы показывает отказ в доступе', () => {
    const { container } = setup();
    expect(container.textContent).toContain('НЕТ АВТОРИЗАЦИИ');
    expect(container.textContent).toContain(
      'Для доступа к кадровому терминалу',
    );
    // Числовые флаги DM (0/1) не должны попадать в текст как «0».
    expect(container.textContent).not.toContain('0');
  });

  test('с картой главы показывает список экипажа и форму', () => {
    const { container } = setup({
      authorized: true,
      issuer: {
        name: 'Пётр Петров',
        title: 'Глава персонала',
        stamp: 'Глава персонала',
        can_dismiss_heads: false,
      },
      crew: [crewEntry],
      has_printer: true,
      has_scanner: true,
    });
    expect(container.textContent).toContain('Иван Иванов');
    expect(container.textContent).toContain('Сформировать бланк');
    // Флаг главы приходит из DM числом 0/1: ноль не должен просачиваться в текст.
    const crewRow = screen.getByText('Иван Иванов').closest('.Button');
    expect(crewRow?.textContent).not.toContain('0');
  });

  test('напечатанный бланк ждёт проверки', () => {
    const { container } = setup({
      authorized: true,
      record,
      has_printer: true,
      has_scanner: true,
    });
    expect(container.textContent).toContain('HR-1-00001');
    expect(container.textContent).toContain('Проверить документ');
    expect(container.textContent).toContain('Порядок подписания');
    expect(container.textContent).toContain('Подтверждающих печатей');
  });

  test('один глава может начать, но бланк требует две печати', () => {
    const { container } = setup({
      authorized: true,
      crew: [crewEntry],
      has_printer: true,
      has_scanner: true,
    });
    expect(container.textContent).toContain('Сформировать бланк');
    expect(container.textContent).not.toContain('Недостаточно командования');
    const form = setup({
      authorized: true,
      record: { ...record, command_count: 1, required_stamps: 2 },
    });
    expect(form.container.textContent).toContain('Подтверждающих печатей: 1');
  });

  test('одобренный бланк позволяет завершить увольнение', () => {
    const { container } = setup({
      authorized: true,
      record: { ...record, state: 'approved', approved: true },
      has_printer: true,
      has_scanner: true,
    });
    expect(container.textContent).toContain('Завершить увольнение');
    expect(container.textContent).toContain('отстранён от должности на 10 часов');
  });
});
