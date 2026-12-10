export const MAX_WAD_SIZE = 64 * 1024 * 1024;

/** The engine uses the filename to distinguish shareware from registered Doom. */
export function wadFilename(bytes: Uint8Array): string {
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  const directory = view.getUint32(8, true);
  for (let i = 0; i < view.getUint32(4, true); i++) {
    const name = String.fromCharCode(
      ...bytes.subarray(directory + i * 16 + 8, directory + i * 16 + 16)
    );
    if (name.startsWith('E2M1\0')) return 'doom.wad';
  }
  return 'doom1.wad';
}

/** Reject incomplete files and PWAD patches before passing them to native code. */
export function validateWad(bytes: Uint8Array): void {
  if (bytes.length < 12 || bytes.length > MAX_WAD_SIZE) {
    throw new Error('Размер WAD должен быть от 12 байт до 64 МБ.');
  }
  const text = (offset: number, length: number) =>
    String.fromCharCode(...bytes.subarray(offset, offset + length)).replace(
      /\0.*$/,
      ''
    );
  if (text(0, 4) !== 'IWAD') {
    throw new Error(
      'Нужен основной IWAD игры, а не модификация PWAD или ZIP-архив.'
    );
  }
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  const count = view.getUint32(4, true);
  const directory = view.getUint32(8, true);
  if (!count || directory < 12 || directory + count * 16 > bytes.length) {
    throw new Error('Повреждён каталог WAD-файла.');
  }
  const lumps = new Set<string>();
  for (let i = 0; i < count; i++) {
    const entry = directory + i * 16;
    const offset = view.getUint32(entry, true);
    const length = view.getUint32(entry + 4, true);
    if (offset > bytes.length || length > bytes.length - offset) {
      throw new Error('WAD содержит повреждённые данные.');
    }
    lumps.add(text(entry + 8, 8).toUpperCase());
  }
  if (!lumps.has('E1M1')) {
    throw new Error(
      'Выберите DOOM.WAD или DOOM1.WAD. Этот WAD не содержит уровней DOOM.'
    );
  }
  if (
    ![
      'PLAYPAL',
      'COLORMAP',
      'TEXTURE1',
      'PNAMES',
      'THINGS',
      'LINEDEFS',
      'VERTEXES',
    ].every((name) => lumps.has(name))
  ) {
    throw new Error('В WAD отсутствуют обязательные ресурсы игры.');
  }
}
