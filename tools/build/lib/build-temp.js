import fs from 'node:fs';
import path from 'node:path';

// Низкоцелостный esbuild не может удалить файл, созданный Node в обычном Temp.
// LocalLow наследует подходящую метку без изменения прав проекта и пользователя.
export const withWindowsBuildTemp = async (run, {
  platform = process.platform,
  environment = process.env,
  warn = console.warn,
} = {}) => {
  if (platform !== 'win32') {
    return run();
  }
  if (!environment.LOCALAPPDATA || !path.isAbsolute(environment.LOCALAPPDATA)) {
    throw new Error('Для сборки TGUI на Windows нужен абсолютный путь LOCALAPPDATA.');
  }
  const root = path.resolve(environment.LOCALAPPDATA, '..', 'LocalLow', 'MOLOT-BlueMoon-Station');
  fs.mkdirSync(root, { recursive: true });
  const directory = fs.mkdtempSync(path.join(root, 'tgui-'));
  let cleaned = false;
  const cleanup = () => {
    if (cleaned) return;
    cleaned = true;
    try {
      fs.rmSync(directory, { recursive: true, force: true, maxRetries: 3, retryDelay: 100 });
    } catch (error) {
      // Ошибка очистки не должна скрывать исходный результат сборки.
      warn(`Не удалось удалить временный каталог сборки ${directory}: ${error.message}`);
    }
  };
  // Juke завершает процесс синхронно при отмене: ожидающий finally уже не исполнится.
  process.once('exit', cleanup);
  try {
    // Windows игнорирует регистр ключей окружения; не оставляем одновременно Temp и TEMP.
    const childEnvironment = Object.fromEntries(
      Object.entries(environment).filter(([key]) => !/^(temp|tmp)$/i.test(key)),
    );
    childEnvironment.TEMP = directory;
    childEnvironment.TMP = directory;
    return await run(childEnvironment);
  } finally {
    process.removeListener('exit', cleanup);
    cleanup();
  }
};
