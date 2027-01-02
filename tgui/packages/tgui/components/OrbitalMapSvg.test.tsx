import { render, screen } from '@testing-library/react';

import { OrbitalMapSvg } from './OrbitalMapSvg';

const planet = {
  id: 'test-planet',
  name: 'Место экспедиции',
  position_x: 50,
  position_y: -30,
  radius: 10,
  render_mode: 'planet',
};

test.each([
  ['forest', 'Лесной планетоид', '#287ac5'],
  ['desert', 'Пустынный планетоид', '#d8ab38'],
  ['snow', 'Снежный планетоид', '#8ac8e3'],
  ['lavaland', 'Вулканический планетоид', '#493b39'],
])('орбитальная карта рисует биом %s с учётом масштаба и смещения', (biome, label, color) => {
  render(
    <OrbitalMapSvg
      map_objects={[{ ...planet, planet_biome: biome }]}
      zoomScale={2}
      scaledXOffset={7}
      scaledYOffset={11}>
      {({ svgComponent }) => svgComponent}
    </OrbitalMapSvg>,
  );
  const image = screen.getByRole('img', { name: label });
  expect(image.getAttribute('x')).toBe('87');
  expect(image.getAttribute('y')).toBe('-69');
  expect(image.getAttribute('width')).toBe('40');
  expect(image.querySelector('circle')?.getAttribute('fill')).toBe(color);
  expect(screen.getByText('Место экспедиции')).toBeTruthy();
});

test('существующие планеты без биома сохраняют прежнее изображение', () => {
  const { container } = render(
    <OrbitalMapSvg map_objects={[planet]}>
      {({ svgComponent }) => svgComponent}
    </OrbitalMapSvg>,
  );
  expect(screen.queryByRole('img')).toBeNull();
  expect(container.querySelector('circle[fill="#C4704F"]')).toBeTruthy();
});

test('космическая руина остаётся маяком, а не планетой', () => {
  const { container } = render(
    <OrbitalMapSvg map_objects={[{ ...planet, render_mode: 'beacon' }]}>
      {({ svgComponent }) => svgComponent}
    </OrbitalMapSvg>,
  );
  expect(screen.queryByRole('img')).toBeNull();
  expect(container.querySelector('rect[fill="#00E0C8"]')).toBeTruthy();
});
