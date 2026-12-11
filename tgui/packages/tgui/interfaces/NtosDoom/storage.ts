export type DoomWad = { name: string; bytes: Uint8Array; id: string };
export type DoomSave = { name: string; bytes: Uint8Array };

// One database per client; save slots additionally belong to a particular IWAD.
const openDatabase = (): Promise<IDBDatabase> =>
  new Promise((resolve, reject) => {
    const request = indexedDB.open('bluemoon-doom', 1);
    request.onupgradeneeded = () => {
      request.result.createObjectStore('files');
    };
    request.onsuccess = () => resolve(request.result);
    request.onerror = () => reject(request.error);
  });

async function stored<T>(key: string, value?: T): Promise<T | undefined> {
  const db = await openDatabase();
  try {
    return await new Promise((resolve, reject) => {
      const transaction = db.transaction(
        'files',
        value === undefined ? 'readonly' : 'readwrite'
      );
      const store = transaction.objectStore('files');
      const request =
        value === undefined ? store.get(key) : store.put(value, key);
      transaction.oncomplete = () =>
        resolve(value === undefined ? request.result : value);
      transaction.onerror = () => reject(transaction.error);
      transaction.onabort = () => reject(transaction.error);
    });
  } finally {
    db.close();
  }
}

async function updateStored<T>(
  key: string,
  update: (current: T | undefined) => T
): Promise<T> {
  const db = await openDatabase();
  try {
    return await new Promise((resolve, reject) => {
      const transaction = db.transaction('files', 'readwrite');
      const store = transaction.objectStore('files');
      const request = store.get(key);
      let value: T | undefined;
      request.onsuccess = () => {
        value = update(request.result);
        store.put(value, key);
      };
      transaction.oncomplete = () => resolve(value as T);
      transaction.onerror = () => reject(transaction.error);
      transaction.onabort = () => reject(transaction.error);
    });
  } finally {
    db.close();
  }
}

export const readWad = () => stored<DoomWad>('wad:doom');
export const writeWad = (wad: DoomWad) => stored('wad:doom', wad);
export const readSaves = async (id: string): Promise<DoomSave[]> =>
  (await stored<DoomSave[]>(`saves:${id}`)) || [];
export const writeSaves = (id: string, saves: DoomSave[]) =>
  // Merge inside one readwrite transaction so a stale local snapshot cannot drop other slots.
  updateStored<DoomSave[]>(`saves:${id}`, (current) => {
    const merged = new Map<string, DoomSave>();
    for (const save of current || []) merged.set(save.name, save);
    for (const save of saves) merged.set(save.name, save);
    return [...merged.values()];
  });

export async function identifyWad(bytes: Uint8Array): Promise<string> {
  // WebCrypto is unavailable in some BYOND resource origins.
  // This stable identifier is only a local save namespace, not a security check.
  let first = 0x811c9dc5;
  let second = 0x9e3779b9;
  for (const byte of bytes) {
    first = Math.imul(first ^ byte, 0x01000193);
    second = Math.imul(second ^ byte, 0x85ebca6b);
  }
  return `${bytes.length}-${first >>> 0}-${second >>> 0}`;
}
