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
    balance: 3, organBalance: 9, organBudget: 6,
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
