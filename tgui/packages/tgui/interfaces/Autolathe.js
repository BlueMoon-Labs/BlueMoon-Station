import { capitalize, createSearch } from 'common/string';
import { useMemo, useState } from 'react';

import { useBackend } from '../backend';
import {
  Box,
  Button,
  Collapsible,
  Icon,
  Input,
  NoticeBox,
  ProgressBar,
  Section,
  Stack,
  Table,
  Tabs,
} from '../components';
import { Window } from '../layouts';
import { DesignIcon } from './common/DesignIcon';
import { MATERIAL_KEYS, MaterialIcon } from './common/Materials';

const CATEGORY_NAMES = {
  Tools: 'Инструменты',
  Electronics: 'Электроника',
  Construction: 'Строительство',
  'T-Comm': 'Телекоммуникации',
  Security: 'Безопасность',
  Machinery: 'Оборудование',
  Medical: 'Медицина',
  Misc: 'Разное',
  Dinnerware: 'Посуда',
  Imported: 'С дисков',
  mining: 'Горное дело',
  Toys: 'Игрушки',
  Figurines: 'Фигурки',
  Pistols: 'Пистолеты',
  Rifles: 'Винтовки',
  Heavy: 'Тяжёлое оружие',
  Melee: 'Ближний бой',
  Armor: 'Броня',
  Adult: 'Для взрослых',
};

const formatVolume = (amount) => `${amount.toLocaleString('ru-RU')} см³`;

// Стоимость в описании чертежа приходит строкой вида "100 железа 50 стекла",
// а при манипуляторах ≥2 уровня может быть дробной ("72.8 железа").
// Поэтому итог за тираж считаем, умножая каждое вхождение «<число> <материал>»,
// с учётом дробной части.
const formatTotalCost = (cost, quantity) => {
  if (!cost || !Number.isInteger(quantity) || quantity < 1) return null;
  const parts = [];
  const re = /(\d+(?:\.\d+)?)\s+(\S+)/g;
  let match;
  while ((match = re.exec(cost)) !== null) {
    const amount = parseFloat(match[1]) * quantity;
    const material = match[2];
    if (!isNaN(amount) && material) parts.push(`${amount.toLocaleString('ru-RU')} ${material}`);
  }
  return parts.length ? `Итого: ${parts.join(', ')}` : null;
};

const AutolatheMaterials = ({ materials, materialtotal, materialsmax }) => (
  <Section>
    <Collapsible
      open
      bold
      color="transparent"
      marginBottom={0}
      title="Хранилище материалов"
      buttons={(
        <ProgressBar width={19} value={materialtotal} maxValue={materialsmax || 1}>
          {`${materialtotal.toLocaleString('ru-RU')} / ${formatVolume(materialsmax)}`}
        </ProgressBar>
      )}>
      {materials.length ? (
        <Stack wrap>
          {materials.map((material) => (
            <Stack.Item key={material.id} width={10} textAlign="center">
              {MATERIAL_KEYS[material.id] ? (
                <MaterialIcon material={material.id} />
              ) : (
                <Box inline lineHeight="32px">
                  <Icon name="cubes" size={1.5} style={{ color: material.color }} />
                </Box>
              )}
              <Box bold>{capitalize(material.name)}</Box>
              <Box color="label">{formatVolume(material.amount)}</Box>
            </Stack.Item>
          ))}
        </Stack>
      ) : (
        <Box color="label" ml={1}>Хранилище пусто.</Box>
      )}
    </Collapsible>
  </Section>
);

const AutolatheRecipe = ({ design, iconSize, maxBatch, locked, onMake }) => {
  const { name, desc, cost, stack, id } = design;
  const [quantityText, setQuantityText] = useState(null);
  const quantity = Number(quantityText);
  const disabled = locked || maxBatch < 1;
  // Рецепт невозможно изготовить сейчас: машина работает, но материалов не хватает ни на один тираж.
  const unaffordable = !locked && maxBatch < 1;
  const print = (amount) => {
    setQuantityText(null);
    onMake(id, amount);
  };
  const canPrint = (amount) => !disabled && Number.isInteger(amount) && amount >= 1 && amount <= maxBatch;
  const customQuantityTooltip = `Свой тираж (от 1 до ${maxBatch})`;

  return (
    <Table.Row>
      <Table.Cell>
        <Stack align="center">
          <Stack.Item width={2} shrink={0}>
            {desc && (
              <Button
                color="transparent"
                icon="circle-question"
                aria-label={`Описание: ${name}`}
                tooltip={<span className="Tooltip__text">{desc}</span>} />
            )}
          </Stack.Item>
          <Stack.Item grow={1} minWidth={0}>
            <Button
              fluid
              color="transparent"
              textColor={disabled ? 'label' : 'white'}
              disabled={disabled}
              tooltip={(
                <Box>
                  {disabled ? name : `Напечатать 1 шт.: ${name}`}
                  {cost && <Box mt={0.5}>За шт.: {cost}</Box>}
                </Box>
              )}
              onClick={() => print(1)}>
              <Stack align="center">
                <Stack.Item>
                  <DesignIcon id={id} sizeClass={iconSize} missing={!!design.missing_icon} />
                </Stack.Item>
                <Stack.Item grow={1} minWidth={0}>
                  <Box bold className="Autolathe__recipe-label">
                    {name}
                  </Box>
                  {cost && (
                    <Box color="label" fontSize={0.9} className="Autolathe__recipe-label">
                      За шт.: {cost}
                    </Box>
                  )}
                </Stack.Item>
              </Stack>
            </Button>
          </Stack.Item>
        </Stack>
      </Table.Cell>
      <Table.Cell width={18.5} nowrap textAlign="right" className="Autolathe__print-controls">
        {unaffordable ? (
          <Stack align="center" fill>
            <Box color="label" fontSize={0.9}>Недостаточно материалов</Box>
          </Stack>
        ) : (
          <>
            {(stack ? [10, 25] : [5, 10]).map((amount) => (
              <Button
                key={amount}
                color="transparent"
                width={3.5}
                align="center"
                disabled={locked || amount > maxBatch}
                content={`×${amount}`}
                onClick={() => print(amount)} />
            ))}
            <Button
              color="transparent"
              width={7.5}
              align="center"
              disabled={disabled}
              content={`Макс. ×${maxBatch}`}
              onClick={() => print(maxBatch)} />
            <Button
              icon="keyboard"
              width={2.5}
              align="center"
              color="transparent"
              disabled={disabled}
              selected={!disabled && quantityText !== null}
              tooltip={disabled ? 'Свой тираж' : customQuantityTooltip}
              aria-label="Свой тираж"
              onClick={() => setQuantityText(quantityText === null ? '' : null)} />
            {!disabled && quantityText !== null && (
              <Box mt={0.25}>
                <Input
                  autoFocus
                  width={5}
                  placeholder={`1–${maxBatch}`}
                  value={quantityText}
                  onInput={(_, value) => setQuantityText(value)}
                  onEnter={(_, value) => {
                    const amount = Number(value);
                    if (canPrint(amount)) {
                      print(amount);
                    }
                  }} />
              {cost && canPrint(quantity) && (
                <Box mt={0.2} color="label" fontSize={0.8}>
                  {formatTotalCost(cost, quantity)}
                </Box>
              )}
                <Button content="Печать" disabled={!canPrint(quantity)} onClick={() => print(quantity)} />
              </Box>
            )}
          </>
        )}
      </Table.Cell>
    </Table.Row>
  );
};

export const Autolathe = () => {
  const { act, data } = useBackend();
  const {
    materials = [],
    materialtotal = 0,
    materialsmax = 0,
    categories = [],
    designs = [],
    design_sizes = {},
    max_batches = {},
    busy,
    disabled,
  } = data;
  const [selectedCategory, setSelectedCategory] = useState();
  const [search, setSearch] = useState('');

  const sortedDesigns = useMemo(
    () => [...designs].sort((a, b) => a.name.localeCompare(b.name)),
    [designs],
  );
  const categoryDesigns = useMemo(() => new Map(categories.map((category) => [
    category,
    sortedDesigns.filter((design) => design.categories?.includes(category)),
  ])), [categories, sortedDesigns]);

  const category = selectedCategory === undefined
    ? categories.find((name) => categoryDesigns.get(name).length) ?? null
    : selectedCategory;
  const query = search.trim();
  const recipes = query
    ? sortedDesigns.filter(createSearch(query, (design) => design.name))
    : categoryDesigns.get(category) ?? sortedDesigns;

  const selectCategory = (name) => {
    setSearch('');
    setSelectedCategory(name);
  };

  const make = (id, quantity) => act('make', { id, multiplier: String(quantity) });

  return (
    <Window width={820} height={690}>
      <Window.Content className="Autolathe">
        <Stack vertical fill>
          <Stack.Item>
            <AutolatheMaterials
              materials={materials}
              materialtotal={materialtotal}
              materialsmax={materialsmax} />
          </Stack.Item>
          <Stack.Item grow={1} basis={0} minHeight={0}>
            <Section
              fill
              title={query ? `Найдено: ${recipes.length}` : 'Рецепты'}
              buttons={(
                <Stack align="center">
                  {busy ? (
                    <Stack.Item color="label">
                      <Icon name="cog" spin mr={0.5} />Автолат занят
                    </Stack.Item>
                  ) : !!disabled && (
                    <Stack.Item color="bad">Автолат отключён</Stack.Item>
                  )}
                  <Stack.Item>
                    <Input
                      width={18}
                      value={search}
                      placeholder="Поиск по всем рецептам…"
                      onInput={(_, value) => setSearch(value)} />
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      icon="times"
                      tooltip="Очистить поиск"
                      aria-label="Очистить поиск"
                      disabled={!search}
                      onClick={() => setSearch('')} />
                  </Stack.Item>
                </Stack>
              )}>
              <Stack fill>
                <Stack.Item width={15} shrink={0}>
                  <Section className="Autolathe__categories" fill fitted scrollable>
                    <Tabs vertical px={1}>
                      <Tabs.Tab
                        selected={!query && category === null}
                        onClick={() => selectCategory(null)}>
                        Все рецепты ({sortedDesigns.length})
                      </Tabs.Tab>
                      {categories.map((name) => (
                        <Tabs.Tab
                          key={name}
                          selected={!query && category === name}
                          onClick={() => selectCategory(name)}>
                          {CATEGORY_NAMES[name] || name} ({categoryDesigns.get(name).length})
                        </Tabs.Tab>
                      ))}
                    </Tabs>
                  </Section>
                </Stack.Item>
                <Stack.Divider />
                <Stack.Item grow={1} basis={0} minWidth={0}>
                  <Section key={query ? `search:${query}` : category ?? 'all'} fill scrollable>
                    {recipes.length ? (
                      <Table className="Autolathe__recipes">
                        {recipes.map((design) => (
                          <AutolatheRecipe
                            key={design.id}
                            design={design}
                            iconSize={design_sizes[design.id]}
                            maxBatch={max_batches[design.id] ?? 0}
                            locked={busy || disabled}
                            onMake={make} />
                        ))}
                      </Table>
                    ) : (
                      <NoticeBox>
                        {query ? 'По этому запросу ничего не найдено.' : 'В этой категории нет рецептов.'}
                      </NoticeBox>
                    )}
                  </Section>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
