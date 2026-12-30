import { act, fireEvent, render } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { CargoContent } from './Cargo';
import { CargoExpress } from './CargoExpress';
import { NtosCargo } from './NtosCargo';

jest.mock('common/storage', () => ({ storage: { get: jest.fn(() => Promise.resolve(undefined)), set: jest.fn(() => Promise.resolve()) } }));

const offer = (uid, extra = {}) => ({
  uid,
  partner: 'Гильдия старателей',
  partner_id: 'prospectors',
  item: 'слитки золота',
  requirement: '"слитки золота"',
  quantity: 10,
  delivered: 3,
  unit_price: 60,
  unit_reward: 120,
  premium: 600,
  reward: 1200,
  paid: 180,
  accepted: 0,
  contraband: 0,
  time_left: 125,
  ...extra,
});

const backend = {
  location: 'Станция',
  points: 5000,
  away: 1,
  docked: 1,
  loan: 0,
  loan_dispatched: 0,
  requestonly: 0,
  can_send: 1,
  can_approve_requests: 1,
  can_take_offers: 1,
  self_paid: 0,
  message: 'Сообщение',
  private_markup: 1.1,
  tier_step: 250,
  tier_max: 4,
  manifest_department: null,
  manifest_fee: 12,
  contracts_help_topics: [{ title: 'Как выполнить', lines: ['Справка о контрактах.'] }],
  supplies: {
    Materials: {
      name: 'Canisters & Materials',
      packs: [
        { name: '50 Metal Sheets', id: '/datum/supply_pack/materials/metal50', goody: 0, commodity: 'Металлы' },
        { name: '50 Glass Sheets', id: '/datum/supply_pack/materials/glass50', goody: 0, commodity: 'Стройматериалы' },
      ],
    },
  },
  prices: {
    '/datum/supply_pack/materials/metal50': [3000, 'prospectors', 1],
    '/datum/supply_pack/materials/glass50': [1500, null, 0],
  },
  cart: [{ id: 11, object: 'Ящик', cost: 700, orderer: 'Тест', paid: 0, pack: '/datum/supply_pack/materials/metal50' }],
  requests: [{ id: 21, object: 'Заявка', cost: 400, orderer: 'Врач', reason: 'Нужно' }],
  department_requests: [{ id: 31, object: 'Инструменты', department: 'Инженерия', orderer: 'СЕ', reason: 'Ремонт', prepaid: 900 }],
  special_offers: [offer(7), offer(8, { accepted: 1, item: 'слитки серебра' })],
  market: {
    price_index: 1.05,
    commodities: [
      { id: 'metals', name: 'Металлы', factor: 1.1, sell: 2.4, hot: 2, demand: 80, history: [1, 1.1, 1.2], buyer: 'Гильдия старателей' },
      { id: 'culture', name: 'Культура', factor: 1, sell: 0, hot: 0, demand: 100, history: [1, 1], buyer: null },
    ],
  },
  partners: [
    { id: 'prospectors', name: 'Гильдия старателей', desc: 'Шахтёры', unlocked: 1, tier: 1, reputation: 300, discount: 3, markup: 0.95, wealth: 15000, next_unlock: null, buys: 'Металлы x1.05', sells: 'Canisters & Materials' },
    { id: 'nakamura', name: 'Накамура Инжиниринг', desc: 'Двигатели', unlocked: 0, tier: 0, reputation: 0, discount: 0, markup: 0.95, wealth: 15000, next_unlock: 'Откроется, когда репутация у партнёра "НТ Логистика" дойдёт до ступени 2.', buys: 'Энергия x1.3', sells: 'Engineering' },
  ],
  contracts: [
    { uid: 1, department: 'CIV', department_name: 'Гражданские', title: 'Контракт 1', desc: 'Описание', reward: 5000, urgent: 0, time_left: null, taken_by: null, taker_id: null, takeable: 1, special: 0, progress: '0/1', rotates_in: null, started: 0 },
  ],
  my_account: 111,
  performer_share: 30,
};

const setup = (data = {}, Component = CargoContent) => {
  let now = Date.now();
  jest.spyOn(Date, 'now').mockImplementation(() => (now += 100));
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  store.dispatch(backendUpdate({ config: { interface: 'Cargo' }, data: { ...backend, ...data } }));
  return { ...render(<Component />), topic, store };
};

const sent = (topic, action) =>
  topic.mock.calls
    .map(([message]) => message)
    .filter((message) => message.type === `act/${action}`)
    .map((message) => (message.payload ? JSON.parse(message.payload) : {}));

const openTab = (ui, label: RegExp) => fireEvent.click(ui.getByText(label));

test('заказ пака шлёт прежнее действие add с id, пак без наличия заказать нельзя', () => {
  const ui = setup();
  expect(ui.getByText('Гильдия старателей')).toBeTruthy();
  expect(ui.getByText('нет в наличии')).toBeTruthy();
  fireEvent.click(ui.getByText('3 000 кр.'));
  fireEvent.click(ui.getByText('1 500 кр.'));
  expect(sent(ui.topic, 'add')).toEqual([{ id: '/datum/supply_pack/materials/metal50' }]);
});

test('частичное обновление с таблицей цен меняет цену, поставщика и наличие, каталог остаётся прежним', () => {
  const ui = setup();
  ui.store.dispatch(
    backendUpdate({
      data: {
        prices: {
          '/datum/supply_pack/materials/metal50': [3600, null, 0],
          '/datum/supply_pack/materials/glass50': [1700, 'nakamura', 1],
        },
      },
    }),
  );
  ui.rerender(<CargoContent />);
  expect(ui.getByText('50 Metal Sheets')).toBeTruthy();
  expect(ui.getAllByText('нет в наличии')).toHaveLength(1);
  expect(ui.getByText('Накамура Инжиниринг')).toBeTruthy();
  fireEvent.click(ui.getByText('3 600 кр.'));
  fireEvent.click(ui.getByText('1 700 кр.'));
  expect(sent(ui.topic, 'add')).toEqual([{ id: '/datum/supply_pack/materials/glass50' }]);
});

test('пак без строки в таблице цен недоступен: без цены "0 кр.", заказать нельзя', () => {
  const ui = setup({ prices: { '/datum/supply_pack/materials/metal50': [3000, 'prospectors', 1] } });
  expect(ui.queryByText('0 кр.')).toBeNull();
  expect(ui.getAllByText('нет в наличии')).toHaveLength(1);
  fireEvent.click(ui.getByText('-'));
  fireEvent.click(ui.getByText('3 000 кр.'));
  expect(sent(ui.topic, 'add')).toEqual([{ id: '/datum/supply_pack/materials/metal50' }]);
});

test('частный заказ показывает цену с наценкой и переключается toggleprivate', () => {
  const ui = setup({ self_paid: 1 });
  expect(ui.getByText('3 300 кр.')).toBeTruthy();
  fireEvent.click(ui.getByText('Купить лично'));
  expect(sent(ui.topic, 'toggleprivate')).toHaveLength(1);
});

test('личный каталог: без наценки частного заказа, в поиске пак один раз', () => {
  const corgi = { name: 'Corgi Crate', id: '/datum/supply_pack/critter/corgi', desc: 'Корги', cost: 5000, goody: 0, commodity: null, supplier: 'НТ Логистика', in_stock: 1, personal: 1 };
  const cow = { name: 'Cow Crate', id: '/datum/supply_pack/critter/cow', desc: 'Корова', cost: 3000, goody: 0, commodity: null, supplier: 'НТ Логистика', in_stock: 1 };
  const supplies = {
    Livestock: { name: 'Livestock', packs: [corgi, cow] },
    'Личный каталог': { name: 'Личный каталог', packs: [corgi] },
  };
  const ui = setup({ self_paid: 1, supplies, points: 12345 });
  expect(ui.getByText('3 300 кр.')).toBeTruthy();
  expect(ui.getByText('5 000 кр.')).toBeTruthy();
  fireEvent.click(ui.getByText('Личный каталог (1)'));
  expect(ui.getByText('Без наценки')).toBeTruthy();
  fireEvent.click(ui.getByText('5 000 кр.'));
  expect(sent(ui.topic, 'add')).toEqual([{ id: '/datum/supply_pack/critter/corgi' }]);
  fireEvent.input(ui.getByPlaceholderText('Поиск по названию, описанию и описи'), { target: { value: 'Corgi' } });
  expect(ui.getAllByText('Corgi Crate')).toHaveLength(1);
});

test('вкладка "Рынок" показывает горячий товар с пометкой ×2 и товар без покупателя', () => {
  const ui = setup();
  openTab(ui, /^Рынок$/);
  expect(ui.getByText('горячий ×2')).toBeTruthy();
  expect(ui.getByText('нет покупателя, груз вернётся')).toBeTruthy();
  expect(ui.getByText('Индекс цен: ×1.05')).toBeTruthy();
});

test('вкладка "Рынок" рисует тренд по двум точкам, а до первого сдвига ставит прочерк с пояснением', () => {
  const ui = setup({
    market: {
      price_index: 1,
      commodities: [
        { id: 'metals', name: 'Металлы', factor: 1, sell: 1, hot: 0, demand: 100, history: [1, 1.1], buyer: 'Гильдия старателей' },
        { id: 'gases', name: 'Газы', factor: 1, sell: 1, hot: 0, demand: 100, history: [1], buyer: 'Накамура Инжиниринг' },
      ],
    },
  });
  openTab(ui, /^Рынок$/);
  expect(ui.container.querySelectorAll('polyline')).toHaveLength(1);
  expect(ui.getByText('—')).toBeTruthy();
});

test('вкладка "Партнёры" показывает закрытого партнёра с условием открытия и ступень открытого', () => {
  const ui = setup();
  openTab(ui, /^Партнёры$/);
  expect(ui.getByText('Откроется, когда репутация у партнёра "НТ Логистика" дойдёт до ступени 2.')).toBeTruthy();
  expect(ui.getByText('Закрыт')).toBeTruthy();
  expect(ui.getByText('Ступень 1 из 4')).toBeTruthy();
  expect(ui.getByText('300, до ступени 2: 200')).toBeTruthy();
  expect(ui.queryByText(/Эмбарго/)).toBeNull();
});

test('у партнёра логотип по id из спрайтшита economy_logos', () => {
  const ui = setup();
  openTab(ui, /^Партнёры$/);
  expect(ui.container.querySelector('.economy_logos32x32.logo-prospectors')).not.toBeNull();
  expect(ui.container.querySelector('.economy_logos32x32.logo-nakamura')).not.toBeNull();
});

test('партнёр под эмбарго показывает оставшиеся минуты', () => {
  const ui = setup({
    partners: [{ ...backend.partners[0], embargo_minutes: 17 }, backend.partners[1]],
  });
  openTab(ui, /^Партнёры$/);
  expect(ui.getByText('Эмбарго: ещё 17 мин. партнёр не покупает и не продаёт.')).toBeTruthy();
});

test('партнёр, чьи спецзаказы не берут, помечен на карточке', () => {
  const ui = setup({
    partners: [{ ...backend.partners[0], offers_slowed: 1 }, backend.partners[1]],
  });
  openTab(ui, /^Партнёры$/);
  expect(ui.getAllByText('Выставляет реже: спецзаказы не берут')).toHaveLength(1);
});

test('пустые спецзаказы и скупка объясняют, что партнёры выставляют реже, когда их не берут', () => {
  const ui = setup({ special_offers: [], bundles: [] });
  openTab(ui, /^Спецзаказы/);
  expect(ui.getByText('Спецзаказов сейчас нет. Партнёры выставляют реже, когда их не берут.')).toBeTruthy();
  fireEvent.click(ui.getByText('Скупка'));
  expect(ui.getByText('Сейчас партнёры ничего не распродают. Партнёры выставляют реже, когда их не берут.')).toBeTruthy();
});

test('спецзаказ: "Принять" шлёт accept_offer с uid, взятый печатает накладную', () => {
  const ui = setup();
  openTab(ui, /^Спецзаказы/);
  fireEvent.click(ui.getByText('Принять'));
  fireEvent.click(ui.getByText('Накладная'));
  expect(sent(ui.topic, 'accept_offer')).toEqual([{ uid: 7 }]);
  expect(sent(ui.topic, 'print_offer_manifest')).toEqual([{ uid: 8 }]);
  expect(ui.getAllByText('3 из 10')).toHaveLength(2);
});

test('спецзаказ партнёра под эмбарго: невзятый не принять, взятый можно выполнить', () => {
  const ui = setup({ special_offers: [offer(7, { embargoed: 1 }), offer(8, { accepted: 1, embargoed: 1, item: 'слитки серебра' })] });
  openTab(ui, /^Спецзаказы/);
  expect(ui.queryByText('Принять')).toBeNull();
  expect(ui.getByText('Партнёр под эмбарго: взять спецзаказ нельзя, пока эмбарго не снимут.')).toBeTruthy();
  expect(ui.getByText('Партнёр под эмбарго, но взятый спецзаказ можно выполнить.')).toBeTruthy();
  fireEvent.click(ui.getByText('Накладная'));
  expect(sent(ui.topic, 'print_offer_manifest')).toEqual([{ uid: 8 }]);
  expect(sent(ui.topic, 'accept_offer')).toEqual([]);
});

test('на КПК спецзаказы только для просмотра, шаттл не отправить', () => {
  const ui = setup({ can_take_offers: 0, can_send: 0, can_edit_cart: 1, is_app: 1 });
  expect(ui.getByText('Шаттл, его аренда и спецзаказы - только с консоли снабжения.')).toBeTruthy();
  openTab(ui, /^Спецзаказы/);
  expect(ui.queryByText('Принять')).toBeNull();
  expect(ui.queryByText('Накладная')).toBeNull();
  expect(ui.getByText(/только на консоли снабжения станции/)).toBeTruthy();
  openTab(ui, /^Корзина/);
  expect(ui.queryByText('Вызвать шаттл с заказом')).toBeNull();
  fireEvent.click(ui.getByText('Очистить'));
  expect(sent(ui.topic, 'clear')).toHaveLength(1);
});

test('аренда шаттла с консоли шлёт loan, на КПК ряда аренды нет', () => {
  const ui = setup({ loan: 1 });
  fireEvent.click(ui.getByText('Сдать шаттл ЦК'));
  expect(sent(ui.topic, 'loan')).toHaveLength(1);
  const app = setup({ loan: 1, is_app: 1, can_send: 0 });
  expect(app.queryByText('Аренда шаттла')).toBeNull();
});

test('заявка с консоли запросов шлёт add с причиной из окна', () => {
  const ui = setup({ requestonly: 1, can_send: 0, can_approve_requests: 0, reason_max: 200 });
  const input = ui.container.querySelector('input[placeholder^="Если оставить"]') as HTMLInputElement;
  fireEvent.input(input, { target: { value: 'Ремонт палаты' } });
  fireEvent.click(ui.getByText('3 000 кр.'));
  expect(sent(ui.topic, 'add')).toEqual([{ id: '/datum/supply_pack/materials/metal50', reason: 'Ремонт палаты' }]);
});

const medicalSupplies = {
  Medical: {
    name: 'Medical',
    packs: [{ name: 'Medical Supplies', id: '/datum/supply_pack/medical/supplies', goody: 0, budget: 'MED' }],
  },
  Materials: backend.supplies.Materials,
};
const medicalPrices = {
  ...backend.prices,
  '/datum/supply_pack/medical/supplies': [1200, 'prospectors', 1, [['prospectors', 1200], ['nakamura', 1300]]],
};

test('консоль заявок: паки каталога отдела помечены, их оплатит бюджет отдела, остальные - снабжение', () => {
  const ui = setup({
    requestonly: 1,
    can_send: 0,
    can_approve_requests: 0,
    supplies: medicalSupplies,
    prices: medicalPrices,
    budget_request: { id: 'MED', name: 'Медицина', balance: 4500, manager: 0, any: 0, approver: 1, auto_limit: 2000 },
  });
  expect(ui.getByText(/оплатит бюджет отдела "Медицина" \(сейчас 4 500 кр\.\)/)).toBeTruthy();
  expect(ui.getByText(/или кнопкой в сообщении на карте, сама она не одобряется\./)).toBeTruthy();
  expect(ui.getByText('Каталог: заявка отделу или снабжению')).toBeTruthy();
  expect(ui.getByText('бюджет отдела')).toBeTruthy();
  fireEvent.click(ui.getByText('Medical Supplies'));
  expect(ui.getByText('бюджет отдела "Медицина"')).toBeTruthy();
  expect(ui.queryByText(/Накамура Инжиниринг -/)).toBeNull();
  fireEvent.click(ui.getByText('Подать заявку за 1 200 кр.'));
  expect(sent(ui.topic, 'add')).toEqual([{ id: '/datum/supply_pack/medical/supplies' }]);
  fireEvent.click(ui.getByText('Canisters & Materials (2)'));
  expect(ui.queryByText('бюджет отдела')).toBeNull();
  fireEvent.click(ui.getByText('50 Metal Sheets'));
  expect(ui.getByText('бюджет снабжения, если снабжение одобрит заявку')).toBeTruthy();
});

test('консоль заявок: капитану паки отделов заказываются сразу, без отдела и при личной покупке пометок нет', () => {
  const captain = setup({
    requestonly: 1,
    can_send: 0,
    supplies: medicalSupplies,
    prices: medicalPrices,
    budget_request: { id: null, name: null, balance: null, manager: 1, any: 1, auto_limit: 2000 },
  });
  expect(captain.getByText(/вы заказываете сразу за бюджет отдела пака/)).toBeTruthy();
  expect(captain.getByText('бюджет отдела')).toBeTruthy();
  captain.unmount();
  const visitor = setup({ requestonly: 1, can_send: 0, supplies: medicalSupplies, prices: medicalPrices, budget_request: null });
  expect(visitor.queryByText('бюджет отдела')).toBeNull();
  expect(visitor.queryByText(/оплатит бюджет/)).toBeNull();
  visitor.unmount();
  const privateBuy = setup({
    requestonly: 1,
    can_send: 0,
    self_paid: 1,
    supplies: medicalSupplies,
    prices: medicalPrices,
    budget_request: { id: 'MED', name: 'Медицина', balance: 4500, manager: 0, any: 0, auto_limit: 2000 },
  });
  expect(privateBuy.queryByText('бюджет отдела')).toBeNull();
});

test('консоль заявок: ГП и капитану окно не называет бюджет отдела их счёта, пак отдела заказывается сразу', () => {
  const captain = setup({
    requestonly: 1,
    can_send: 0,
    supplies: medicalSupplies,
    prices: medicalPrices,
    budget_request: { id: 'SEC', name: 'Служба безопасности', balance: 9000, manager: 1, any: 1, approver: 1, auto_limit: 2000 },
  });
  expect(captain.getByText(/вы заказываете сразу за бюджет отдела пака/)).toBeTruthy();
  expect(captain.queryByText(/Служба безопасности/)).toBeNull();
  expect(captain.getByText('Каталог: заказ за бюджет отдела или заявка снабжению')).toBeTruthy();
  fireEvent.click(captain.getByText('Medical Supplies'));
  expect(captain.getByText('бюджет отдела пака')).toBeTruthy();
  fireEvent.click(captain.getByText('Заказать за 1 200 кр.'));
  expect(sent(captain.topic, 'add')).toEqual([{ id: '/datum/supply_pack/medical/supplies' }]);
});

test('консоль заявок: без начальства на смене дорогой пак отдела уходит снабжению, недорогой оплатит отдел', () => {
  const supplies = {
    Medical: {
      name: 'Medical',
      packs: [
        { name: 'Medical Supplies', id: '/datum/supply_pack/medical/supplies', goody: 0, budget: 'MED' },
        { name: 'Surgery Kit', id: '/datum/supply_pack/medical/surgery', goody: 0, budget: 'MED' },
      ],
    },
  };
  const prices = { ...medicalPrices, '/datum/supply_pack/medical/surgery': [2500, 'prospectors', 1, [['prospectors', 2500]]] };
  const ui = setup({
    requestonly: 1,
    can_send: 0,
    supplies,
    prices,
    budget_request: { id: 'MED', name: 'Медицина', balance: 4500, manager: 0, any: 0, approver: 0, auto_limit: 2000 },
  });
  expect(ui.getByText(/Начальства отдела и ИИ на смене нет: пак своего каталога до 2 000 кр\., кроме расходников, оплатит бюджет отдела "Медицина"/)).toBeTruthy();
  expect(ui.getByText(/Пак дороже уйдёт заявкой снабжению/)).toBeTruthy();
  expect(ui.getAllByText('бюджет отдела')).toHaveLength(1);
  fireEvent.click(ui.getByText('Surgery Kit'));
  expect(ui.getByText('бюджет снабжения, если снабжение одобрит заявку')).toBeTruthy();
  fireEvent.click(ui.getByText('Medical Supplies'));
  expect(ui.getByText('бюджет отдела "Медицина"')).toBeTruthy();
});

test('консоль заявок: дорогой расходник без начальства оплатит отдел, пока хватает часового лимита', () => {
  const supplies = {
    Medical: {
      name: 'Medical',
      packs: [{ name: 'Surgery Kit', id: '/datum/supply_pack/medical/surgery', goody: 0, budget: 'MED', staple: 1 }],
    },
  };
  const prices = { ...medicalPrices, '/datum/supply_pack/medical/surgery': [2500, 'prospectors', 1, [['prospectors', 2500]]] };
  const budget = { id: 'MED', name: 'Медицина', balance: 4500, manager: 0, any: 0, approver: 0, auto_limit: 2000 };
  const ui = setup({ requestonly: 1, can_send: 0, supplies, prices, budget_request: { ...budget, staple_left: 6000 } });
  expect(ui.getByText(/Расходники своего отдела вы заказываете без одобрения, по своему часовому лимиту, осталось 6\s000\sкр\. Сверх остатка расходник ждёт решения или уходит заявкой снабжению, сам он не одобряется/)).toBeTruthy();
  expect(ui.getAllByText('бюджет отдела')).toHaveLength(1);
  ui.unmount();
  const spent = setup({ requestonly: 1, can_send: 0, supplies, prices, budget_request: { ...budget, staple_left: 1000 } });
  expect(spent.queryAllByText('бюджет отдела')).toHaveLength(0);
  spent.unmount();
  const cheap = { ...prices, '/datum/supply_pack/medical/surgery': [900, 'prospectors', 1, [['prospectors', 900]]] };
  const cheapSpent = setup({ requestonly: 1, can_send: 0, supplies, prices: cheap, budget_request: { ...budget, staple_left: 0 } });
  expect(cheapSpent.queryAllByText('бюджет отдела')).toHaveLength(0);
});

test('консоль заявок: недорогая заявка отделу одобряется сразу', () => {
  const budget = { id: 'MED', name: 'Медицина', balance: 4500, manager: 0, any: 0, approver: 1, auto_limit: 2000, instant: 1, auto_cooldown: 10 };
  const ui = setup({ requestonly: 1, can_send: 0, supplies: medicalSupplies, prices: medicalPrices, budget_request: budget });
  expect(ui.getByText(/Заявка до 2 000 кр\., кроме расходников, одобряется сама сразу, если после заказа в бюджете остаётся на зарплату сотрудникам, не чаще раза в 10 мин\.; дороже - одобряет глава отдела, ГП, капитан или ИИ, им приходит сообщение на карту\./)).toBeTruthy();
});

test('консоль заявок СБ при начальстве на смене не предлагает ИИ', () => {
  const budget = { id: 'SEC', name: 'Служба безопасности', balance: 9000, manager: 0, any: 0, approver: 1, auto_limit: 2000 };
  const ui = setup({ requestonly: 1, can_send: 0, supplies: medicalSupplies, prices: medicalPrices, budget_request: budget });
  expect(ui.getByText(/Заявку одобряет глава отдела, ГП или капитан в программе .*сама она не одобряется\./)).toBeTruthy();
  expect(ui.queryByText(/или ИИ/)).toBeNull();
  ui.unmount();
  const medical = setup({ requestonly: 1, can_send: 0, supplies: medicalSupplies, prices: medicalPrices, budget_request: { ...budget, id: 'MED', name: 'Медицина' } });
  expect(medical.getByText(/Заявку одобряет глава отдела, ГП, капитан или ИИ в программе/)).toBeTruthy();
});

test('приложение NtosCargo открывает окно снабжения', () => {
  const ui = setup({ is_app: 1, can_send: 0, PC_device_theme: 'ntos', PC_programheaders: [] }, NtosCargo);
  expect(ui.getByText(/Бюджет снабжения/)).toBeTruthy();
  expect(ui.getByText('50 Metal Sheets')).toBeTruthy();
});

test('корзина, заявки и заказы отделов шлют прежние действия', () => {
  const ui = setup();
  openTab(ui, /^Корзина/);
  expect(ui.getAllByText('Вызвать шаттл с заказом')).toHaveLength(2);
  fireEvent.click(ui.getAllByText('Вызвать шаттл с заказом')[1]);
  fireEvent.click(ui.getByText('Очистить'));
  fireEvent.click(ui.container.querySelector('.fa-minus') as Element);
  openTab(ui, /^Заявки$/);
  fireEvent.click(ui.getByText('Одобрить'));
  fireEvent.click(ui.getByText('Отклонить'));
  fireEvent.click(ui.getByText('Отклонить все общие'));
  expect(sent(ui.topic, 'send')).toHaveLength(1);
  expect(sent(ui.topic, 'clear')).toHaveLength(1);
  expect(sent(ui.topic, 'remove')).toEqual([{ id: 11 }]);
  expect(sent(ui.topic, 'approve')).toEqual([{ id: 21 }]);
  expect(sent(ui.topic, 'deny')).toEqual([{ id: 21 }]);
  expect(sent(ui.topic, 'denyall')).toHaveLength(1);
});

test('без разрешения сервера консоль не показывает одобрение заявок', () => {
  const ui = setup({ requestonly: 1, can_send: 0, can_approve_requests: 0 });
  expect(ui.queryByText(/^Корзина/)).toBeNull();
  openTab(ui, /^Заявки$/);
  expect(ui.queryByText('Одобрить')).toBeNull();
  expect(ui.queryByText('Отклонить все общие')).toBeNull();
});

test('консоль заявок не предлагает одобрение или отклонение', () => {
  const ui = setup({ requestonly: 1, can_send: 0, can_approve_requests: 0 });
  expect(ui.queryByText(/^Корзина/)).toBeNull();
  openTab(ui, /^Заявки$/);
  expect(ui.queryByText('Одобрить')).toBeNull();
  expect(ui.queryByText('Отклонить')).toBeNull();
  expect(ui.queryByText('Отклонить все общие')).toBeNull();
  expect(sent(ui.topic, 'send')).toHaveLength(0);
});

test('консоль снабжения различает общую заявку и заявку отдела с тем же номером', () => {
  const ui = setup({
    requests: [
      ...backend.requests,
      { id: 21, department_id: 'MED', department: 'Медицина', object: 'Инструменты', cost: 2500, orderer: 'Анна', reason: 'Для операции' },
    ],
  });
  openTab(ui, /^Заявки$/);
  expect(ui.getByText('Бюджет: Медицина')).toBeTruthy();
  fireEvent.click(ui.getAllByText('Одобрить')[1]);
  fireEvent.click(ui.getAllByText('Отклонить')[1]);
  expect(sent(ui.topic, 'approve')).toEqual([{ id: 21, department: 'MED' }]);
  expect(sent(ui.topic, 'deny')).toEqual([{ id: 21, department: 'MED' }]);
});

test('накладная отдела и справка о рынке: строка без тем показывается целиком', () => {
  const ui = setup({ manifest_department: 'Сервис', market_help: 'Ящик пака - залог' });
  fireEvent.click(ui.getByText('Накладная: Сервис'));
  expect(sent(ui.topic, 'print_manifest')).toHaveLength(1);
  expect(ui.queryByText('Ящик пака - залог')).toBeNull();
  openTab(ui, /^Справка$/);
  expect(ui.getByText('Ящик пака - залог')).toBeTruthy();
});

test('справка разбита на темы с отдельными пунктами', () => {
  const ui = setup({
    help_topics: [
      { title: 'Заказ и доставка', icon: 'shopping-cart', lines: ['Ящик пака - залог.', 'Частный заказ дороже на 10%.'] },
      { title: 'Спецзаказы', icon: 'star', lines: ['Срок - 30 мин.'] },
    ],
  });
  openTab(ui, /^Справка$/);
  expect(ui.getByText('Заказ и доставка')).toBeTruthy();
  expect(ui.getByText('Частный заказ дороже на 10%.')).toBeTruthy();
  expect(ui.getByText('Срок - 30 мин.')).toBeTruthy();
});

test('шапка: шаттл в пути с таймером, у ЦК - вызов, на станции - отправка', () => {
  const transit = setup({ shuttle: { state: 'to_station', eta: 84 } });
  expect(transit.getByText(/летит на станцию/)).toBeTruthy();
  expect(transit.getByText('1:24')).toBeTruthy();
  expect(transit.queryByText(/шаттл с заказом/)).toBeNull();
  transit.unmount();
  const home = setup({ shuttle: { state: 'station', eta: 0 } });
  fireEvent.click(home.getByText('Отправить шаттл к ЦК'));
  expect(sent(home.topic, 'send')).toHaveLength(1);
  home.unmount();
  const empty = setup({ shuttle: { state: 'centcom', eta: 0 }, cart: [] });
  expect(empty.getByText('Вызвать шаттл')).toBeTruthy();
});

test('карточка пака: опись, количество и заказ нескольких штук одним add', () => {
  const ui = setup();
  fireEvent.click(ui.getByText('50 Metal Sheets'));
  expect(sent(ui.topic, 'pack_info')).toEqual([{ id: '/datum/supply_pack/materials/metal50' }]);
  expect(ui.getByText('Загружаю описание...')).toBeTruthy();
  ui.store.dispatch(backendUpdate({ data: { pack_info: { id: '/datum/supply_pack/materials/metal50', desc: 'Листы металла', contents: ['metal ×50'] } } }));
  ui.rerender(<CargoContent />);
  expect(ui.getByText('Листы металла')).toBeTruthy();
  expect(ui.getByText('metal ×50')).toBeTruthy();
  const plus = ui.container.querySelector('.NtTerm__detail .fa-plus') as Element;
  fireEvent.click(plus);
  fireEvent.click(plus);
  fireEvent.click(ui.getByText('В корзину за 9 000 кр.'));
  expect(sent(ui.topic, 'add')).toEqual([{ id: '/datum/supply_pack/materials/metal50', amount: 3 }]);
});

test('поиск: до ответа сервера по названию, затем по найденному сервером в описании и описи', () => {
  jest.useFakeTimers();
  const ui = setup();
  fireEvent.input(ui.getByPlaceholderText('Поиск по названию, описанию и описи'), { target: { value: 'Glass' } });
  expect(ui.getByText('50 Glass Sheets')).toBeTruthy();
  expect(ui.queryByText('50 Metal Sheets')).toBeNull();
  fireEvent.input(ui.getByPlaceholderText('Поиск по названию, описанию и описи'), { target: { value: 'листы' } });
  expect(sent(ui.topic, 'search')).toEqual([]);
  act(() => {
    jest.advanceTimersByTime(300);
  });
  expect(sent(ui.topic, 'search')).toEqual([{ text: 'листы' }]);
  ui.store.dispatch(backendUpdate({ data: { search: 'листы', search_hits: ['/datum/supply_pack/materials/metal50'], search_total: 1 } }));
  ui.rerender(<CargoContent />);
  expect(ui.getByText('50 Metal Sheets')).toBeTruthy();
  expect(ui.queryByText('50 Glass Sheets')).toBeNull();
  jest.useRealTimers();
});

test('избранное: звёздочка собирает пак во вкладку "Избранное"', () => {
  const ui = setup();
  fireEvent.click(ui.getByText('Избранное (0)'));
  expect(ui.getByText(/Отметьте звёздочкой/)).toBeTruthy();
  fireEvent.click(ui.getByText('Canisters & Materials (2)'));
  fireEvent.click(ui.container.querySelectorAll('td .fa-star')[0]);
  fireEvent.click(ui.getByText('Избранное (1)'));
  expect(ui.getByText('50 Metal Sheets')).toBeTruthy();
  expect(ui.queryByText('50 Glass Sheets')).toBeNull();
});

test('корзина складывает одинаковые паки, плюс добавляет ещё один, видно остаток бюджета', () => {
  const metal = '/datum/supply_pack/materials/metal50';
  const ui = setup({
    points: 1000,
    cart: [
      { id: 11, object: 'Металл', cost: 700, orderer: 'Тест', paid: 0, pack: metal },
      { id: 12, object: 'Металл', cost: 700, orderer: 'Тест', paid: 0, pack: metal },
      { id: 13, object: 'Металл', cost: 770, orderer: 'Иван', paid: 1, pack: metal },
      { id: 14, object: 'Инструменты (оплачено: Инженерия)', cost: 0, orderer: 'СЕ', paid: 0, pack: '/datum/supply_pack/tools', department: 'Инженерия' },
    ],
  });
  openTab(ui, /^Корзина/);
  expect(ui.getByText('Снабжение')).toBeTruthy();
  expect(ui.getByText('Лично: Иван')).toBeTruthy();
  expect(ui.getByText('Отдел: Инженерия')).toBeTruthy();
  expect(ui.getAllByText('1 400 кр.')).toHaveLength(2);
  expect(ui.getByText('-400 кр.')).toBeTruthy();
  expect(ui.getByText(/Бюджета не хватает на всё/)).toBeTruthy();
  fireEvent.click(ui.container.querySelector('.fa-plus') as Element);
  fireEvent.click(ui.container.querySelector('.fa-minus') as Element);
  expect(sent(ui.topic, 'add')).toEqual([{ id: metal }]);
  expect(sent(ui.topic, 'remove')).toEqual([{ id: 12 }]);
});

test('личный заказ, оплаченный с КПК, в корзине помечен оплаченным и не путается с частным заказом при доставке', () => {
  const pet = '/datum/supply_pack/critter/corgi';
  const ui = setup({
    cart: [
      { id: 21, object: 'Corgi Crate (оплачено с КПК)', cost: 0, orderer: 'Иван', paid: 1, prepaid: 1, pack: pet },
      { id: 22, object: 'Corgi Crate', cost: 5000, orderer: 'Иван', paid: 1, prepaid: 0, pack: pet },
    ],
  });
  openTab(ui, /^Корзина/);
  expect(ui.getAllByText('Лично: Иван')).toHaveLength(2);
  expect(ui.getByText('Corgi Crate (оплачено с КПК)')).toBeTruthy();
  expect(ui.getByText('оплачено')).toBeTruthy();
  expect(ui.getByText('при доставке')).toBeTruthy();
});

test('карточка пака: выбор партнёра меняет цену и уходит в add, показана репутация', () => {
  const ui = setup({
    reputation_per_credit: 0.1,
    prices: {
      '/datum/supply_pack/materials/metal50': [3000, 'prospectors', 1, [['nt_logistics', 3300], ['prospectors', 3000]]],
      '/datum/supply_pack/materials/glass50': [1500, null, 0],
    },
    partners: [...backend.partners, { ...backend.partners[0], id: 'nt_logistics', name: 'НТ Логистика' }],
  });
  fireEvent.click(ui.getByText('50 Metal Sheets'));
  expect(ui.getByText(/НТ Логистика - 3 300 кр\./)).toBeTruthy();
  expect(ui.getByText(/\+165 репутации/)).toBeTruthy();
  fireEvent.click(ui.getByText(/НТ Логистика - 3 300 кр\./));
  fireEvent.click(ui.getByText('В корзину за 3 300 кр.'));
  expect(sent(ui.topic, 'add')).toEqual([{ id: '/datum/supply_pack/materials/metal50', partner: 'nt_logistics' }]);
});

test('закрытый эксклюзив партнёра объясняет, на какой ступени откроется', () => {
  const supplies = {
    Medical: { name: 'Medical', packs: [{ name: 'Хирургический набор Вей-Мед', id: '/x', desc: 'Набор', goody: 0, exclusive: ['Вей-Мед', 2] }] },
  };
  const ui = setup({ supplies, prices: { '/x': [4500, null, 0] } });
  expect(ui.getByText('ступень 2 у Вей-Мед')).toBeTruthy();
  expect(ui.getByText('эксклюзив Вей-Мед')).toBeTruthy();
});

test('аукцион: лот, ставки соперников и ставка станции шлёт auction_bid', () => {
  const ui = setup({
    auction: {
      uid: 4,
      name: 'золотая скрипка',
      desc: 'Скрипка из золота.',
      value: 4000,
      bid: 1700,
      bidder: 'станция "Кило-7"',
      mine: 0,
      min_bid: 1785,
      increment: 85,
      left: 45,
      rivals: 2,
      rival_cap: 110,
      history: [
        { who: 'станция "Кило-7"', amount: 1700 },
        { who: 'Иван Петров', amount: 1600 },
      ],
    },
    my_balance: 5000,
  });
  fireEvent.click(ui.getByText(/^Аукцион/));
  expect(ui.getByText('Лот: золотая скрипка')).toBeTruthy();
  expect(ui.getByText('осталось 0:45')).toBeTruthy();
  expect(ui.getByText('1 700 кр. - станция "Кило-7"')).toBeTruthy();
  expect(ui.getByText('2 станции сектора, дороже 110% оценки не дают')).toBeTruthy();
  fireEvent.click(ui.getByText('Поставить 1 785 кр.'));
  fireEvent.click(ui.getByText('+2 шага'));
  fireEvent.click(ui.getByText('Поставить 1 955 кр.'));
  expect(sent(ui.topic, 'auction_bid')).toEqual([
    { uid: 4, amount: 1785 },
    { uid: 4, amount: 1955 },
  ]);
});

const typeBid = (input: HTMLInputElement, value: string, enter = false) => {
  fireEvent.focus(input);
  input.value = value;
  fireEvent.input(input);
  if (enter) {
    fireEvent.keyDown(input, { key: 'Enter' });
  } else {
    fireEvent.blur(input);
  }
};

test('аукцион: вписанная сумма ставится одним Enter, ниже шага - отказ с суммой, «Перебить соперников» шлёт outbid', () => {
  const lot = {
    uid: 4,
    name: 'золотая скрипка',
    desc: 'Скрипка из золота.',
    value: 4000,
    bid: 1700,
    bidder: 'станция "Кило-7"',
    mine: 0,
    min_bid: 1785,
    increment: 85,
    left: 300,
    rivals: 2,
    rival_cap: 110,
    rival_ceiling: 4400,
    outbid_price: 4191,
    history: [],
  };
  const ui = setup({ auction: lot, my_balance: 5000 });
  fireEvent.click(ui.getByText(/^Аукцион/));
  const input = ui.container.querySelector('.Input__input') as HTMLInputElement;
  typeBid(input, '1750');
  expect(ui.getByText('Мало: сейчас ставка 1 700 кр., шаг 85 кр. - ставьте от 1 785 кр.')).toBeTruthy();
  expect(ui.getByText('Поставить 1 750 кр.').closest('.Button')?.className).toContain('Button--disabled');
  typeBid(input, '1750', true);
  expect(sent(ui.topic, 'auction_bid')).toEqual([]);
  typeBid(input, '2400', true);
  expect(sent(ui.topic, 'auction_bid')).toEqual([{ uid: 4, amount: 2400 }]);
  expect(ui.getByText('Поставить 1 785 кр.')).toBeTruthy();
  fireEvent.click(ui.getByText('Перебить соперников: 4 191 кр.'));
  expect(sent(ui.topic, 'auction_bid')).toEqual([
    { uid: 4, amount: 2400 },
    { uid: 4, outbid: true, amount: 4191 },
  ]);
  ui.store.dispatch(backendUpdate({ data: { auction: { ...lot, outbid_price: 4191 }, my_balance: 4000 } }));
  ui.rerender(<CargoContent />);
  expect(ui.getByText('Перебить соперников: 4 191 кр.').closest('.Button')?.className).toContain('Button--disabled');
  ui.store.dispatch(backendUpdate({ data: { auction: { ...lot, bid: 4191, mine: 1, min_bid: 4400, outbid_price: null }, my_balance: 4000 } }));
  ui.rerender(<CargoContent />);
  expect(ui.queryByText(/Перебить соперников/)).toBeNull();
});

test('аукцион без лота: когда следующий и итоги прошлых', () => {
  const ui = setup({
    auction: null,
    auction_next: 300,
    auction_results: [{ name: 'корона', winner: 'Иван Петров', price: 2600, ours: 1 }],
  });
  fireEvent.click(ui.getByText(/^Аукцион/));
  expect(ui.getByText(/примерно через 5:00/)).toBeTruthy();
  expect(ui.getByText('наша станция: Иван Петров, 2 600 кр.')).toBeTruthy();
});

test('аукцион: лоты экипажа с продавцом, ставка шлёт auction_bid, на свой лот кнопки нет', () => {
  const crew = (uid, extra = {}) => ({
    uid,
    name: `лот ${uid}`,
    desc: 'старая гитара',
    value: 0,
    bid: 0,
    bidder: null,
    mine: 0,
    min_bid: 100,
    increment: 25,
    left: 90,
    rivals: 0,
    history: [],
    seller: 'аноним',
    my_lot: 0,
    ...extra,
  });
  const ui = setup({
    auction: null,
    auction_fee: 10,
    crew_lots: [crew(7), crew(8, { my_lot: 1, seller: 'Иван Петров', bid: 300, bidder: 'Анна', min_bid: 325 })],
  });
  fireEvent.click(ui.getByText(/^Аукцион/));
  const content = ui.container.textContent?.replace(/\s/g, ' ');
  expect(ui.getByText('Лоты экипажа')).toBeTruthy();
  expect(content).toContain('ставок нет, старт 100 кр., осталось 1:30');
  expect(content).toContain('продаёт аноним: старая гитара');
  expect(content).toContain('300 кр. - Анна');
  expect(content).toContain('ваш лот: старая гитара');
  expect(ui.queryByText('Поставить 325 кр.')).toBeNull();
  fireEvent.click(ui.getByText('Поставить 100 кр.'));
  expect(sent(ui.topic, 'auction_bid')).toEqual([{ uid: 7, amount: 100 }]);
});

test('аукцион: лот экипажа покупают сразу с подтверждением, ставка у цены выкупа пропадает, надпись и итоги экипажа отдельно', () => {
  const crew = (uid, extra = {}) => ({
    uid,
    name: `лот ${uid}`,
    desc: 'старая гитара',
    value: 0,
    bid: 0,
    bidder: null,
    mine: 0,
    min_bid: 100,
    increment: 25,
    left: 90,
    rivals: 0,
    history: [],
    seller: 'аноним',
    my_lot: 0,
    buyout: 0,
    inscription: null,
    ...extra,
  });
  const ui = setup({
    auction: null,
    auction_fee: 10,
    crew_lots: [
      crew(7, { buyout: 300, inscription: 'Гитара Вована' }),
      crew(8, { buyout: 300, bid: 290, bidder: 'Анна', min_bid: 315 }),
      crew(9, { my_lot: 1, buyout: 500 }),
    ],
    auction_results: [{ name: 'корона', winner: 'Иван Петров', price: 2600, ours: 1 }],
    crew_results: [
      { name: 'ваза', winner: null, price: 0 },
      { name: 'шляпа', winner: 'Анна', price: 150 },
    ],
  });
  fireEvent.click(ui.getByText(/^Аукцион/));
  const content = ui.container.textContent?.replace(/\s/g, ' ');
  expect(content).toContain('На вещи надпись: Гитара Вована');
  expect(ui.getByText('Поставить 100 кр.')).toBeTruthy();
  expect(ui.queryByText('Поставить 315 кр.')).toBeNull();
  expect(ui.queryByText('Купить за 500 кр.')).toBeNull();
  expect(ui.getAllByText('Купить за 300 кр.')).toHaveLength(2);
  fireEvent.click(ui.getAllByText('Купить за 300 кр.')[0]);
  expect(sent(ui.topic, 'auction_buyout')).toEqual([]);
  fireEvent.click(ui.getByText('Купить сразу за 300 кр.?'));
  expect(sent(ui.topic, 'auction_buyout')).toEqual([{ uid: 7 }]);
  expect(ui.getByText('Прошлые лоты сектора')).toBeTruthy();
  expect(content).toContain('наша станция: Иван Петров, 2 600 кр.');
  expect(content).toContain('без ставок, вернулся продавцу');
  expect(content).toContain('Анна, 150 кр.');
  expect(content).not.toContain('наша станция: Анна');
});

test('скупка: пачка для отдела только целиком, цена со скидкой, покупка шлёт buy_bundle', () => {
  const ui = setup({
    bundles: [
      {
        uid: 9,
        partner: 'Вей-Мед',
        partner_id: 'vey_med',
        department: 'Медицина',
        whom: 'медбея',
        packs: ['Medical Supplies Crate', 'Blood Pack Variety Crate'],
        need: 'Medical Supplies Crate',
        need_why: 'Раненых на станции: 3',
        full_value: 2000,
        price: 1400,
        discount: 30,
        left: 600,
      },
    ],
  });
  fireEvent.click(ui.getByText('Скупка'));
  expect(ui.getByText('Для медбея: 2 пака, только вместе')).toBeTruthy();
  expect(ui.getByText('Medical Supplies Crate, Blood Pack Variety Crate')).toBeTruthy();
  expect(ui.getByText('Нужно сейчас: Medical Supplies Crate - Раненых на станции: 3')).toBeTruthy();
  expect(ui.getByText('1 400 кр.')).toBeTruthy();
  expect(ui.getByText('ещё 10:00')).toBeTruthy();
  expect(ui.queryByText('За бюджет отдела')).toBeNull();
  fireEvent.click(ui.getByText('Купить пачку'));
  expect(sent(ui.topic, 'buy_bundle')).toEqual([{ uid: 9 }]);
});

test('глава отдела берёт пачку скупки за бюджет отдела', () => {
  const ui = setup({
    requestonly: 1,
    bundles: [
      {
        uid: 9,
        partner: 'Вей-Мед',
        partner_id: 'vey_med',
        department: 'Медицина',
        whom: 'медбея',
        packs: ['Medical Supplies Crate', 'Blood Pack Variety Crate'],
        full_value: 2000,
        price: 1400,
        discount: 30,
        left: 600,
        can_budget: 1,
      },
    ],
  });
  fireEvent.click(ui.getByText('Скупка'));
  fireEvent.click(ui.getByText('За бюджет отдела'));
  expect(sent(ui.topic, 'buy_bundle')).toEqual([{ uid: 9, budget: 1 }]);
});

test('скупка: чужому отделу причина нужды не видна, лично пачку с паками СБ не купить, в окно отдела - только за его бюджет', () => {
  const bundle = {
    uid: 9,
    partner: 'НТ Логистика',
    partner_id: 'nt_logistics',
    department: 'Служба безопасности',
    whom: 'СБ',
    packs: ['Bulletproof Armor Crate', 'Riot Shotguns Crate'],
    need: 'Bulletproof Armor Crate',
    full_value: 6000,
    price: 4200,
    discount: 30,
    left: 900,
    private_ok: 0,
  };
  const ui = setup({ self_paid: 1, bundle_first: 5, bundles: [bundle] });
  fireEvent.click(ui.getByText('Скупка'));
  expect(ui.getByText('Нужно сейчас: Bulletproof Armor Crate')).toBeTruthy();
  const buy = ui.getByText('Купить пачку').closest('.Button');
  expect(buy?.className).toContain('Button--disabled');
  fireEvent.click(ui.getByText('Купить пачку'));
  expect(sent(ui.topic, 'buy_bundle')).toEqual([]);
  ui.store.dispatch(backendUpdate({ data: { self_paid: 1, bundles: [{ ...bundle, private_ok: 1, department_left: 170 }] } }));
  ui.rerender(<CargoContent />);
  expect(ui.getByText('для отдела ещё 3 мин.')).toBeTruthy();
  expect(ui.getByText('Купить пачку').closest('.Button')?.className).toContain('Button--disabled');
  ui.store.dispatch(backendUpdate({ data: { self_paid: 1, bundles: [{ ...bundle, private_ok: 1, department_left: 0 }] } }));
  ui.rerender(<CargoContent />);
  expect(ui.queryByText(/для отдела ещё/)).toBeNull();
  fireEvent.click(ui.getByText('Купить пачку'));
  expect(sent(ui.topic, 'buy_bundle')).toEqual([{ uid: 9 }]);
});

test('лично пачка и пак стоят столько, сколько спишет сервер: цена пачки от сервера, наценка пака округляется вниз', () => {
  const bundle = { uid: 9, partner: 'Вей-Мед', partner_id: 'vey_med', packs: ['Medical Supplies Crate', 'Blood Pack Variety Crate'], full_value: 2000, price: 1405, private_price: 1545, discount: 30, left: 600, private_ok: 1 };
  const supplies = { Livestock: { name: 'Livestock', packs: [{ name: 'Cow Crate', id: '/datum/supply_pack/critter/cow', desc: 'Корова', cost: 3005, goody: 0, commodity: null, supplier: 'НТ Логистика', in_stock: 1 }] } };
  const ui = setup({ self_paid: 1, supplies, bundles: [bundle] });
  expect(ui.getByText('3 305 кр.')).toBeTruthy();
  fireEvent.click(ui.getByText('Скупка'));
  expect(ui.getByText('1 545 кр.')).toBeTruthy();
  expect(ui.queryByText('1 546 кр.')).toBeNull();
});

test('пачку партнёра под эмбарго купить нельзя', () => {
  const ui = setup({
    bundles: [
      {
        uid: 9,
        partner: 'Вей-Мед',
        partner_id: 'vey_med',
        packs: ['Medical Supplies Crate', 'Blood Pack Variety Crate'],
        full_value: 2000,
        price: 1400,
        discount: 30,
        left: 600,
        embargoed: 1,
        can_budget: 1,
      },
    ],
  });
  fireEvent.click(ui.getByText('Скупка'));
  expect(ui.getByText('Эмбарго: пока не купить')).toBeTruthy();
  expect(ui.queryByText('Купить пачку')).toBeNull();
  expect(ui.queryByText('За бюджет отдела')).toBeNull();
});

test('счётчики дел видны в навигации', () => {
  const ui = setup();
  expect(ui.getByText('Заявки')).toBeTruthy();
  const nav = ui.container.querySelectorAll('.NtTerm__menuCount');
  expect(Array.from(nav).map((badge) => badge.textContent)).toEqual(['1', '1', '2']);
});

test('контракты в консоли снабжения только для просмотра', () => {
  const ui = setup();
  openTab(ui, /^Контракты$/);
  expect(ui.getByText('Контракт 1')).toBeTruthy();
  expect(ui.getByText('Свободен')).toBeTruthy();
  expect(ui.queryByText('Взять')).toBeNull();
});

test('экспресс-консоль показывает каталог из Cargo без наценки частного заказа и заказывает через add', () => {
  const ui = setup(
    {
      locked: 0,
      supplies: {
        Materials: {
          name: 'Canisters & Materials',
          packs: [{ name: '50 Metal Sheets', id: '/datum/supply_pack/materials/metal50', desc: 'Металл', cost: 3000 }],
        },
      },
      usingBeacon: 0,
      hasBeacon: 0,
      beaconzone: '',
      beaconName: 'Нет',
      printMsg: 'Печать',
      canBuyBeacon: 0,
      beacon_only: 0,
      self_paid: 1,
      private_markup: undefined,
    },
    CargoExpress,
  );
  expect(ui.queryByText('Очистить')).toBeNull();
  fireEvent.click(ui.getByText('Купить лично'));
  expect(sent(ui.topic, 'toggleprivate')).toHaveLength(1);
  fireEvent.click(ui.getByText('3 000 кр.'));
  expect(sent(ui.topic, 'add')).toEqual([{ id: '/datum/supply_pack/materials/metal50' }]);
});

test('аукцион: перебитая ставка видна сразу, своя новая ставка убирает сообщение', () => {
  const lot = {
    uid: 4,
    name: 'золотая скрипка',
    desc: 'Скрипка из золота.',
    value: 4000,
    bid: 1700,
    bidder: 'Иван Петров',
    mine: 1,
    min_bid: 1785,
    increment: 85,
    left: 45,
    rivals: 2,
    history: [{ who: 'Иван Петров', amount: 1700 }],
  };
  const ui = setup({ auction: lot });
  fireEvent.click(ui.getByText(/^Аукцион/));
  expect(ui.container.textContent).not.toContain('Вашу ставку перебили');
  expect(ui.container.querySelector('.NtTerm__pulse')).toBeNull();
  ui.store.dispatch(backendUpdate({ data: { auction: { ...lot, bid: 1800, bidder: 'станция "Кило-7"', mine: 0 } } }));
  ui.rerender(<CargoContent />);
  expect(ui.container.textContent?.replace(/\s/g, ' ')).toContain('Вашу ставку перебили: станция "Кило-7", 1 800 кр.; ваши деньги вернулись на счёт.');
  expect(ui.container.querySelector('.NtTerm__pulse--new')?.textContent?.replace(/\s/g, ' ')).toContain('1 800 кр.');
  ui.store.dispatch(backendUpdate({ data: { auction: { ...lot, bid: 1900, mine: 1 } } }));
  ui.rerender(<CargoContent />);
  expect(ui.container.textContent).not.toContain('Вашу ставку перебили');
});

test('новая заявка: счётчик вкладки вспыхивает, когда заявок стало больше, а не при открытии окна', () => {
  const ui = setup();
  const badge = () => Array.from(ui.container.querySelectorAll('.NtTerm__menuItem')).find((node) => node.textContent?.startsWith('Заявки'))?.querySelector('.NtTerm__menuCount');
  const count = Number(badge()?.textContent || 0);
  expect(badge()?.className).not.toContain('NtTerm__menuCount--new');
  const requests = ((ui.store.getState() as any).backend.data.requests || []) as any[];
  ui.store.dispatch(backendUpdate({ data: { requests: [...requests, { id: 99, object: 'Pizza Crate', cost: 100, orderer: 'Анна', reason: 'обед' }] } }));
  ui.rerender(<CargoContent />);
  expect(badge()?.textContent).toBe(String(count + 1));
  expect(badge()?.className).toContain('NtTerm__menuCount--new');
});
