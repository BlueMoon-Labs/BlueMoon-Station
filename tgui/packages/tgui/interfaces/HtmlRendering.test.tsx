import { fireEvent, render, screen } from '@testing-library/react';
import { combineReducers, createStore, setGlobalStore } from 'common/redux';

import { backendReducer, backendUpdate } from '../backend';
import { debugReducer } from '../debug';
import { Roundend } from './Roundend';
import { SecurityRecords } from './SecurityRecords';

const setupStore = (interfaceName: string, data: Record<string, unknown>) => {
  (global as any).Byond = { winset: () => {}, topic: () => {} };
  const store = createStore(
    combineReducers({ backend: backendReducer, debug: debugReducer }),
  );
  setGlobalStore(store);
  store.dispatch(backendUpdate({ config: { interface: interfaceName }, data }));
};

test('security logs preserve formatting and display escaped text', () => {
  setupStore('SecurityRecords', {
    loginState: { logged_in: true },
    currentPage: 4,
    allLogs: [{
      name: 'Test subject',
      id: '123',
      text: '<b style="color: red">A &lt; B &amp; C</b><br><u>Officer</u>'
        + ' <a href="https://example.invalid/record">Record</a>',
    }],
  });

  const { container } = render(<SecurityRecords />);

  const entry = screen.getByText('A < B & C');
  expect(entry.tagName).toBe('B');
  expect(entry.hasAttribute('style')).toBe(false);
  expect(screen.getByText('Officer').tagName).toBe('U');
  expect(screen.getByText('Record')).toBeTruthy();
  expect(container.querySelector('a[href]')).toBeNull();
});

test('archived round reports keep report formatting and omit interactive markup', () => {
  setupStore('Roundend', {
    common_report_html: '<div class="panel"><b>Report &amp; notes</b>'
      + ' <a href="https://example.invalid/stats">Statistics</a>'
      + ' <a href="?action=openLink&amp;link=https%3A%2F%2Fexample.invalid">Legacy statistics</a>'
      + ' <a href="?view=other">Other</a><form><input></form></div>',
  });
  const { container } = render(<Roundend />);

  fireEvent.click(screen.getByText('Подробный отчёт'));

  const report = container.querySelector('.roundend-report');
  expect(report?.querySelector('.panel b')?.textContent).toBe('Report & notes');
  expect(screen.getByText('Statistics').getAttribute('href')).toBe('https://example.invalid/stats');
  expect(screen.getByText('Legacy statistics').getAttribute('href'))
    .toBe('?action=openLink&link=https%3A%2F%2Fexample.invalid');
  expect(screen.getByText('Other').hasAttribute('href')).toBe(false);
  expect(report?.querySelector('form, input')).toBeNull();
});
