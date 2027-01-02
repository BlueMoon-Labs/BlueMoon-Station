const BIOMES = {
  forest: { label: 'Лесной планетоид', ocean: '#287ac5', land: '#54a65a' },
  desert: { label: 'Пустынный планетоид', ocean: '#d8ab38', land: '#f4d477' },
  snow: { label: 'Снежный планетоид', ocean: '#8ac8e3', land: '#effaff' },
  lavaland: { label: 'Вулканический планетоид', ocean: '#493b39', land: '#fa651e' },
};

export const PlanetIcon = (props) => {
  const { biome, size = 48, x, y } = props;
  const palette = BIOMES[biome];
  if (!palette) {
    return null;
  }
  return (
    <svg
      x={x}
      y={y}
      width={size}
      height={size}
      viewBox="-20 -20 40 40"
      role="img"
      aria-label={palette.label}>
      <circle r="19" fill={palette.ocean} />
      <path
        d="M-12-12-5-16 1-13 0-8 5-5 1 0-4 1-6 8-11 5-10-1-16-5Z M7 1 14-2 18 3 14 10 9 15 5 10Z"
        fill={palette.land} />
      {biome === 'snow' && (
        <path d="M-11-15Q0-22 11-15L6-10-1-12-6-9Z M-10 16Q0 22 10 16L5 12-3 13Z" fill={palette.land} />
      )}
      {biome === 'lavaland' && (
        <path d="M-6-17 0-9-3-3 5 4 2 11 8 17 M-3-3-13 2-17 0 M5 4 15 0" fill="none" stroke="#ffbe39" strokeWidth="1.5" />
      )}
      {biome === 'desert' && (
        <path d="M-16 7Q-8 3 0 7T16 7 M-12 12Q-4 8 4 12T12 12" fill="none" stroke="#b78c2b" strokeWidth="1.5" />
      )}
      <path d="M7-17A19 19 0 0 1 7 17Q23 0 7-17Z" fill="#000" opacity="0.25" />
      <circle r="19" fill="none" stroke={palette.land} strokeWidth="0.7" />
    </svg>
  );
};
