import { fireEvent, render, screen } from '@testing-library/react';

import { ModificationsTab } from './Modifications';

const mockAct = jest.fn();
let mockMods: Record<string, unknown>;
jest.mock('../../../backend', () => ({
  useBackend: () => ({ act: mockAct, data: { modsTab: mockMods } }),
}));

beforeEach(() => {
  mockAct.mockClear();
  mockMods = {
    balance: 3, organBalance: 9, organBudget: 6, relocationLimit: 2,
    limbs: [], limbKinds: [], limbBrands: [], prostheticCount: 0,
    amputationCount: 0, limbBonus: 0, maxProsthetics: 4, prostheticBonus: 0,
    amputationBonus: 0, limbMaxDamage: 50, prostheticMaxDamage: 30,
    anatomy: [{ slot: 'power_cell', name: 'Обычная батарея', location: 'груди', zone: 'chest', modified: 1 }],
    organs: [{ slot: 'power_cell', label: 'Аккумулятор', selected: 'stock', locked: 0, options: [
      { id: 'stock', label: 'Штатная супербатарея', cost: 0 },
      { id: 'basic', label: 'Обычная батарея', cost: -3 },
      { id: 'bluespace', label: 'Блюспейс-батарея', cost: 2 },
    ] }],
    implants: [],
  };
});

test('бюджеты органов и квирков отображаются раздельно', () => {
  render(<ModificationsTab />);
  expect(screen.getByText(/Очки органов: 9/)).toBeTruthy();
  expect(screen.getByText('Очки особенностей:')).toBeTruthy();
});

test('список показывает возврат очков и передаёт ID разрешённой батареи', () => {
  render(<ModificationsTab />);
  fireEvent.click(screen.getByText('Штатная супербатарея (бесплатно)'));
  fireEvent.click(screen.getByText('Обычная батарея (+3 оч.)'));
  expect(mockAct).toHaveBeenCalledWith('set_organ', { slot: 'power_cell', value: 'basic' });
});

test('превышение бюджета оставляет выбранные органы видимыми для исправления', () => {
  mockMods.organBalance = -2;
  render(<ModificationsTab />);
  expect(screen.getByText(/Превышен бюджет органов/)).toBeTruthy();
  expect(screen.getByText('Обычная батарея')).toBeTruthy();
});

test('перенос показывает серверные зоны и возвращает модуль на штатное место', () => {
  const module = {
    slot: 'backup_power', name: 'Резервный аккумулятор', modified: 1,
    position: 'chest', location: 'грудь', zone: 'chest',
    locations: [{ id: 'chest', label: 'грудь' }, { id: 'r_arm', label: 'правая рука' }],
  };
  mockMods.anatomy = [module];
  const ui = render(<ModificationsTab />);
  fireEvent.click(screen.getByRole('button', { name: /Место: Резервный/ }));
  expect(screen.queryByText('левая рука')).toBeNull();
  fireEvent.click(screen.getByText('правая рука'));
  expect(mockAct).toHaveBeenCalledWith('set_organ_placement', { slot: 'backup_power', zone: 'r_arm' });
  expect(screen.getByText('Переносы: 0 / 2')).toBeTruthy();
  const movedModule = { ...module, position: 'r_arm', zone: 'r_arm', location: 'правая рука' };
  mockMods.anatomy = [movedModule];
  ui.rerender(<ModificationsTab />);
  expect(screen.getByText('Переносы: 1 / 2')).toBeTruthy();
  mockMods.anatomy = [
    movedModule,
    {
      slot: 'power_saving', name: 'Энергосбережение', modified: 1,
      position: 'l_leg', zone: 'l_leg', location: 'левая нога',
      locations: [{ id: 'chest', label: 'грудь' }, { id: 'l_leg', label: 'левая нога' }],
    },
    {
      slot: 'coolant_generator', name: 'Генератор хладагента', modified: 1,
      position: 'chest', zone: 'chest', location: 'грудь',
      locations: [{ id: 'chest', label: 'грудь' }],
    },
  ];
  ui.rerender(<ModificationsTab />);
  expect(screen.getByText('Переносы: 2 / 2')).toBeTruthy();
  expect(screen.getByText(/Лимит исчерпан/)).toBeTruthy();
  expect(screen.queryByRole('button', { name: /Место: Генератор/ })).toBeNull();
  fireEvent.click(screen.getByRole('button', { name: /Вернуть Резервный/ }));
  expect(mockAct).toHaveBeenLastCalledWith('set_organ_placement', { slot: 'backup_power', zone: 'chest' });
  expect(mockAct).toHaveBeenCalledTimes(2);
});
