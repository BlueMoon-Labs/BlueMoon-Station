import { fireEvent, render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { SlimeBodySwapper } from './SlimeBodySwapper';

test('переход доступен только в свободную сознательную копию с выбранной ссылкой', () => {
  const topic = jest.fn();
  (global as any).Byond = { winset: () => {}, topic };
  const store = createStore(combineReducers({ backend: backendReducer, debug: debugReducer }));
  setGlobalStore(store);
  const sample = {
    name: 'Одно имя',
    status: 'Conscious',
    occupied: 'available',
    swappable: 0,
    htmlcolor: '#00ffff',
    area: 'Лаборатория',
    exoticblood: 1200,
  };
  const bodies = [
    { ...sample, ref: 'first', occupied: 'owner' },
    { ...sample, ref: 'second', occupied: 'stranger' },
    { ...sample, ref: 'third', status: 'Barely Conscious' },
    { ...sample, ref: 'fourth', swappable: 1 },
  ];
  store.dispatch(backendUpdate({ config: { interface: 'SlimeBodySwapper' }, data: { bodies } }));
  const view = render(<SlimeBodySwapper />);
  expect(screen.getAllByText(sample.name)).toHaveLength(4);
  expect(screen.getByText('На грани сознания')).toBeTruthy();
  const buttons = screen.getAllByRole('button', { name: /Вы здесь|Занято|Перейти/ });
  expect(buttons).toHaveLength(4);
  for (const button of buttons.slice(0, 3)) {
    expect(button.getAttribute('aria-disabled')).toBe('true');
    fireEvent.click(button);
  }
  fireEvent.click(buttons[3]);
  const swaps = () => topic.mock.calls.filter(([message]) => message.type === 'act/swap');
  expect(swaps()).toHaveLength(1);
  expect(JSON.parse(swaps()[0][0].payload)).toEqual({ ref: 'fourth' });
  store.dispatch(backendUpdate({ data: { bodies: [
    { ...bodies[3], occupied: 'owner', swappable: 0 },
    { ...bodies[0], occupied: 'available', swappable: 1 },
  ] } }));
  view.rerender(<SlimeBodySwapper />);
  expect(screen.getAllByText(sample.name)).toHaveLength(2);
  fireEvent.click(screen.getByRole('button', { name: 'Перейти' }));
  expect(swaps()).toHaveLength(2);
  expect(JSON.parse(swaps()[1][0].payload)).toEqual({ ref: 'first' });
});
