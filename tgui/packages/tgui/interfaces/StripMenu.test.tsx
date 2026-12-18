import { fireEvent, render } from '@testing-library/react';

import { useBackend } from '../backend';
import { StripMenu } from './StripMenu';

jest.mock('../backend', () => ({ useBackend: jest.fn() }));
jest.mock('../layouts', () => {
  const Wrapper = ({ children }) => <div>{children}</div>;
  return { Window: Object.assign(Wrapper, { Content: Wrapper }) };
});

test.each([false, true])('футболка и топ доступны отдельно (длинное меню: %s)', (longMenu) => {
  const act = jest.fn();
  (useBackend as jest.Mock).mockReturnValue({
    act,
    data: {
      name: 'Манекен',
      long_strip_menu: longMenu,
      items: {
        undershirt: { name: 'Футболка', icon: 'shirt', interactable: false },
        top: { name: 'Топ', icon: 'top', interactable: false },
      },
    },
  });
  const { container } = render(<StripMenu />);
  const itemImages = container.querySelectorAll('img[src^="data:image/png;base64,"]');
  expect(itemImages).toHaveLength(2);
  fireEvent.click(itemImages[0].closest('[role="button"]')!);
  fireEvent.click(itemImages[1].closest('[role="button"]')!);
  expect(act.mock.calls).toEqual([
    ['use', { key: 'undershirt' }],
    ['use', { key: 'top' }],
  ]);
});
