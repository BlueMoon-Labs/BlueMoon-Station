const reagentNames: Record<string, string> = {
  Milk: 'Молоко',
  Flour: 'Мука',
  Sugar: 'Сахар',
  Ice: 'Лёд',
  'Coco Powder': 'Какао-порошок',
  'Vanilla Powder': 'Ванильный порошок',
  'Berry Juice': 'Ягодный сок',
  Singulo: 'Сингуло',
  'Peach Juice': 'Персиковый сок',
  'Grape Juice': 'Виноградный сок',
};

export const getKitchenReagentName = (name: string) =>
  Object.prototype.hasOwnProperty.call(reagentNames, name) ? reagentNames[name] : name;
