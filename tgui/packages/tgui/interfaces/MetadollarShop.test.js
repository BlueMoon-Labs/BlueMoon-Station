import { fireEvent, render, within } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { MetadollarShop } from './MetadollarShop';

const gloves = { id: 'gloves', name: 'Перчатки', desc: 'Жёлтые перчатки.', cost: 10 };
const token = { id: 'token', name: 'Жетон', desc: 'Подпольный заказ.', cost: 250, minPlayers: 50 };

const setup = (data = {}) => {
  let now = Date.now();
  jest.spyOn(Date, 'now').mockImplementation(() => (now += 100));
  const topic = jest.fn();
  global.Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({
    config: { interface: 'MetadollarShop' },
    data: { balance: 100, onlinePlayers: 20, legit: [gloves], smuggle: [token], ...data },
  }));
  const ui = render(<MetadollarShop />);
  const update = (data) => {
    store.dispatch(backendUpdate({ data }));
    ui.rerender(<MetadollarShop />);
  };
  return { ...ui, topic, update };
};

afterEach(() => jest.restoreAllMocks());

test('поиск учитывает описание и сбрасывается при переключении каталога', () => {
  const ui = setup();
  const search = ui.getByRole('searchbox');
  fireEvent.change(search, { target: { value: 'ЖЕЛТЫЕ' } });
  expect(ui.getByText(gloves.name)).toBeTruthy();
  fireEvent.change(search, { target: { value: 'Жетон' } });
  expect(ui.getByText(/Ничего не найдено/)).toBeTruthy();

  fireEvent.click(ui.getByRole('button', { name: 'Подпольный каталог' }));
  expect(ui.topic).toHaveBeenCalledWith(expect.objectContaining({
    type: 'act/select_catalog',
    payload: JSON.stringify({ catalog: 'smuggle' }),
  }));
  ui.update({ activeCatalog: 'smuggle' });

  expect(search.value).toBe('');
  expect(ui.getByText(token.name)).toBeTruthy();
  expect(ui.queryByText(gloves.name)).toBeNull();
});

test('покупка недоступна, пока не выполнены оба условия', () => {
  const ui = setup({ activeCatalog: 'smuggle' });
  const buy = ui.getByRole('button', { name: /Купить: Жетон/ });
  expect(ui.getByText(/Онлайн: 20 · нужно: 50/)).toBeTruthy();
  expect(ui.getByText(/Не хватает 150 М\$/)).toBeTruthy();
  fireEvent.click(buy);
  ui.update({ balance: 250 });
  fireEvent.click(buy);
  expect(ui.topic).not.toHaveBeenCalled();

  ui.update({ onlinePlayers: 50 });
  fireEvent.click(buy);
  expect(ui.topic).toHaveBeenCalledWith(expect.objectContaining({
    type: 'act/buy',
    payload: JSON.stringify({ id: token.id }),
  }));
});

test('во вкладке аспектов можно купить выбранный аспект только в открытом лобби', () => {
  const aspect = {
    id: '/datum/station_trait/strong_supply_lines',
    name: 'Сильные линии снабжения',
    desc: 'Цены на поставки ниже.',
    cost: 50,
  };
  const ui = setup({ balance: 50 });
  const tab = ui.getByRole('button', { name: 'Аспекты' });
  expect(ui.queryByText(aspect.name)).toBeNull();
  fireEvent.click(tab);
  expect(ui.topic).toHaveBeenCalledWith(expect.objectContaining({
    type: 'act/select_catalog',
    payload: JSON.stringify({ catalog: 'aspects' }),
  }));
  ui.update({ activeCatalog: 'aspects', aspects: [aspect] });
  expect(tab.getAttribute('aria-pressed')).toBe('true');
  expect(ui.queryByText(gloves.name)).toBeNull();
  expect(ui.getByText(aspect.desc)).toBeTruthy();
  const buy = ui.getByRole('button', { name: 'Купить: Сильные линии снабжения за 50 М$' });

  expect(ui.getByText('Доступно только до начала раунда')).toBeTruthy();
  ui.topic.mockClear();
  fireEvent.click(buy);
  expect(ui.topic).not.toHaveBeenCalled();

  ui.update({ lobbyPurchasesOpen: 1 });
  fireEvent.click(buy);
  expect(ui.topic).toHaveBeenCalledWith(expect.objectContaining({
    type: 'act/buy_aspect',
    payload: JSON.stringify({ id: aspect.id }),
  }));

  ui.update({ balance: 0, aspects: [] });
  expect(ui.queryByText(aspect.name)).toBeNull();
  expect(ui.getByText('Нет доступных аспектов.')).toBeTruthy();
});

test('Топ-5 удерживает фокус внутри диалога и возвращает его при закрытии', () => {
  const ui = setup();
  const trigger = ui.getByRole('button', { name: 'Топ-5' });
  const topup = ui.getByRole('button', { name: 'Пополнить счёт' });
  const buy = ui.getByRole('button', { name: /Купить: Перчатки/ });

  trigger.focus();
  fireEvent.keyDown(trigger, { key: 'Enter' });
  const dialog = ui.getByRole('dialog');
  const close = within(dialog).getByRole('button', { name: 'Закрыть' });
  expect(document.activeElement).toBe(close);
  expect(topup.closest('[inert]')).not.toBeNull();
  expect(buy.closest('[inert]')).not.toBeNull();
  expect(fireEvent.keyDown(close, { key: 'Tab' })).toBe(false);
  expect(fireEvent.keyDown(close, { key: 'Tab', shiftKey: true })).toBe(false);

  fireEvent.keyDown(close, { key: 'Escape' });
  expect(ui.queryByRole('dialog')).toBeNull();
  expect(document.activeElement).toBe(trigger);
  expect(topup.closest('[inert]')).toBeNull();
  expect(buy.closest('[inert]')).toBeNull();
  expect(ui.topic).not.toHaveBeenCalled();
});
