// Статистика журналов не подменяет исход тестов: ожидаемые тестовые harddel тоже видны.
export function summarizeGcLogs(runtime, harddels) {
  const result = { warnfail: null, harddels: null, humanHarddels: null, types: {}, truncated: false };
  if (runtime !== null) {
    result.warnfail = (runtime.match(/## GC: -- .*\(warnfail,/g) || []).length;
  }
  if (harddels === null) return result;
  result.harddels = 0;
  result.humanHarddels = 0;
  const add = (type, count) => {
    result.types[type] = (result.types[type] || 0) + count;
    if (type === '/mob/living/carbon/human' || type.startsWith('/mob/living/carbon/human/')) {
      result.humanHarddels += count;
    }
  };
  for (const line of harddels.split(/\r?\n/)) {
    const single = /## HARD DELETE (\/[\w/]+):/.exec(line);
    if (single) {
      result.harddels++;
      add(single[1], 1);
      continue;
    }
    const batch = /## HARD DELETE сводка .*?: (\d+) шт .*?\| (.*)/.exec(line);
    if (!batch) continue;
    result.harddels += Number(batch[1]);
    let listed = 0;
    for (const entry of batch[2].matchAll(/(\/[\w/]+) x(\d+)/g)) {
      const count = Number(entry[2]);
      listed += count;
      add(entry[1], count);
    }
    // Сводка GC ограничивает число типов: число human может оказаться только нижней границей.
    result.truncated ||= listed !== Number(batch[1]);
  }
  return result;
}

export function gcSummary(worlds) {
  if (!worlds.some(({ gc }) => gc.warnfail !== null || gc.harddels !== null)) return [];
  const lines = [
    '', '### Очистка объектов', '',
    'PASS и clean_run.lk не означают отсутствие harddel. Здесь учтены и намеренные удаления тестовых объектов. Warnfail возникает с задержкой и сам по себе не указывает на тест, создавший объект.', '',
    '| Мир | Warnfail | Harddel | Из них human |',
    '| --- | ---: | ---: | ---: |',
  ];
  const display = (value) => value === null ? 'нет журнала' : String(value);
  for (const { name, gc } of worlds) {
    lines.push('| ' + name + ' | ' + display(gc.warnfail) + ' | ' + display(gc.harddels) + ' | ' + (gc.truncated ? '≥ ' : '') + display(gc.humanHarddels) + ' |');
  }
  const types = new Map();
  for (const { gc } of worlds) {
    for (const [type, count] of Object.entries(gc.types)) {
      types.set(type, (types.get(type) || 0) + count);
    }
  }
  if (types.size) {
    lines.push('', 'Типы из harddel-журналов (не более 20):', '');
    for (const [type, count] of [...types].sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0])).slice(0, 20)) {
      lines.push('- ' + type + ': ' + count);
    }
  }
  if (worlds.some(({ gc }) => gc.truncated)) {
    lines.push('', 'Часть пакетных сводок сокращена самим GC: общее число harddel полное, распределение по типам и число human могут быть неполными.');
  }
  return lines;
}
