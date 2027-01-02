import { fireEvent, render, screen } from '@testing-library/react';

import { AnatomyPreview, type AnatomyRow } from './AnatomyPreview';

const organs: AnatomyRow[] = [
  { slot: 'brain', name: 'Позитронный мозг', location: 'груди', zone: 'chest', modified: false },
  { slot: 'power_cell', name: 'Блюспейс-батарея', location: 'груди', zone: 'chest', modified: true },
  { slot: 'eyes', name: 'Оптические сенсоры', location: 'глазах', zone: 'head', modified: false },
];

test('схема показывает физическое расположение ядра и батареи', () => {
  render(<AnatomyPreview organs={organs} />);
  expect(screen.getByText('Позитронный мозг')).toBeTruthy();
  expect(screen.getByText('Блюспейс-батарея')).toBeTruthy();
  expect(screen.getAllByText('груди')).toHaveLength(2);
  expect(screen.getByText('Оптические сенсоры')).toBeTruthy();
});

test('область фильтрует органы и кнопка всего тела возвращает список', () => {
  render(<AnatomyPreview organs={organs} />);
  fireEvent.click(screen.getByRole('button', { name: /Голова/ }));
  expect(screen.getByText('Оптические сенсоры')).toBeTruthy();
  expect(screen.queryByText('Позитронный мозг')).toBeNull();
  fireEvent.click(screen.getByRole('button', { name: /Всё тело/ }));
  expect(screen.getByText('Позитронный мозг')).toBeTruthy();
});

test('смена расы убирает исчезнувшую область и устаревшие органы', () => {
  const ui = render(<AnatomyPreview organs={organs} />);
  fireEvent.click(screen.getByRole('button', { name: /Голова/ }));
  ui.rerender(<AnatomyPreview organs={[{ slot: 'core', name: 'Контрольное ядро', location: 'груди', zone: 'chest', modified: false }]} />);
  expect(screen.getByText('Контрольное ядро')).toBeTruthy();
  expect(screen.queryByText('Оптические сенсоры')).toBeNull();
  expect(screen.queryByRole('button', { name: /Голова/ })).toBeNull();
});

test('пустая схема явно сообщает об отсутствии внутренних органов', () => {
  render(<AnatomyPreview organs={[]} />);
  expect(screen.getByText('В схеме этого тела внутренние органы не предусмотрены.')).toBeTruthy();
});
