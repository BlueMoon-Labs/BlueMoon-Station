import { MAX_WAD_SIZE, validateWad, wadFilename } from './wad';

const resources = [
  'PLAYPAL',
  'COLORMAP',
  'TEXTURE1',
  'PNAMES',
  'THINGS',
  'LINEDEFS',
  'VERTEXES',
];
const makeWad = (names: string[], magic = 'IWAD') => {
  const bytes = new Uint8Array(12 + names.length * 16);
  const view = new DataView(bytes.buffer);
  bytes.set(Array.from(magic, (c) => c.charCodeAt(0)));
  view.setUint32(4, names.length, true);
  view.setUint32(8, 12, true);
  names.forEach((name, i) => {
    view.setUint32(12 + i * 16, 12, true);
    bytes.set(
      Array.from(name, (c) => c.charCodeAt(0)),
      20 + i * 16
    );
  });
  return bytes;
};

test('accepts Doom IWADs and rejects incompatible map formats', () => {
  const doom = makeWad([...resources, 'E1M1']);
  const incompatible = makeWad([...resources, 'MAP01']);
  expect(() => validateWad(doom)).not.toThrow();
  expect(() => validateWad(incompatible)).toThrow('DOOM.WAD');
});

test('rejects patch WADs and incomplete IWADs before native initialization', () => {
  expect(() => validateWad(makeWad([...resources, 'E1M1'], 'PWAD'))).toThrow(
    'IWAD'
  );
  expect(() => validateWad(makeWad(['E1M1']))).toThrow('ресурсы');
  expect(() => validateWad(new Uint8Array(11))).toThrow('Размер');
  expect(() => validateWad(new Uint8Array(MAX_WAD_SIZE + 1))).toThrow('Размер');
});

test('rejects truncated directories, overflowing lump offsets, and oversized lumps', () => {
  const bytes = makeWad([...resources, 'E1M1']);
  const view = new DataView(bytes.buffer);
  view.setUint32(8, 0xfffffff0, true);
  expect(() => validateWad(bytes)).toThrow('каталог');
  view.setUint32(8, 12, true);
  view.setUint32(12, 0xffffffff, true);
  expect(() => validateWad(bytes)).toThrow('повреждённые');
  view.setUint32(12, 12, true);
  view.setUint32(16, bytes.length, true);
  expect(() => validateWad(bytes)).toThrow('повреждённые');
});

test('uses WAD contents rather than the user-supplied filename to select edition', () => {
  expect(wadFilename(makeWad(['E1M1']))).toBe('doom1.wad');
  expect(wadFilename(makeWad(['E1M1', 'E2M1']))).toBe('doom.wad');
});
