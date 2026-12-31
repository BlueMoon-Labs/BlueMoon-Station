import { useState } from 'react';

import { useBackend } from '../backend';
import {
  Box,
  Button,
  ColorBox,
  Input,
  LabeledList,
  NoticeBox,
  Section,
  Stack,
} from '../components';
import { Window } from '../layouts';

type Flag = boolean | number;
type Option = { id: string; label: string };
type TileStack = Option & { amount: number; selected: Flag };
type TileStyle = Option & { icon: string };

type FloorReplacerData = {
  total: number;
  capacity: number;
  stacks: TileStack[];
  styles: TileStyle[];
  style: string;
  tile_color: string | null;
  decal_color: string;
  decal: string;
  decals: Option[];
  direction: number;
  area_size: number;
  area_3: Flag;
  area_6: Flag;
  cooling: Flag;
  preserve_decals: Flag;
  auto_lay: Flag;
};

const directions = [
  { value: 1, label: 'Север' },
  { value: 2, label: 'Юг' },
  { value: 4, label: 'Восток' },
  { value: 8, label: 'Запад' },
];

export const FloorReplacer = () => {
  const { act, data } = useBackend<FloorReplacerData>();
  const [search, setSearch] = useState('');
  const styles = data.styles.filter((style) =>
    style.label.toLowerCase().includes(search.toLowerCase()),
  );

  return (
    <Window width={700} height={720}>
      <Window.Content scrollable>
        <Section title="Укладка пола">
          <LabeledList>
            <LabeledList.Item label="Запас плитки">
              {data.total} / {data.capacity}
            </LabeledList.Item>
            <LabeledList.Item label="Область по клику">
              {[1, 3, 6].map((size) => (
                <Button
                  key={size}
                  selected={data.area_size === size}
                  disabled={
                    (size === 3 && !data.area_3) || (size === 6 && !data.area_6)
                  }
                  onClick={() => act('area', { size })}>
                  {size}×{size}
                </Button>
              ))}
            </LabeledList.Item>
            <LabeledList.Item label="При движении">
              <Button.Checkbox
                checked={!!data.auto_lay}
                onClick={() => act('auto_lay')}>
                Укладывать под ногами
              </Button.Checkbox>
            </LabeledList.Item>
            <LabeledList.Item label="Улучшения">
              {data.cooling ? 'Ускорение установлено' : 'Без ускорения'}
              {' · '}
              {data.preserve_decals
                ? 'Прежние декали сохраняются'
                : 'Прежние декали удаляются'}
            </LabeledList.Item>
          </LabeledList>
          <Box mt={1} color="label">
            Металл: 1 лист → 4 плитки. На грунте и решётках нужна ещё одна плитка
            на обшивку. Пустой космос и специальные полы недоступны. Автоукладка
            работает только с устройством в активной руке, по одной клетке за шаг.
            Для областей и сохранения декалей установите соответствующие диски.
          </Box>
        </Section>
        <Section title="Загруженные стопки">
          {data.stacks.length === 0 ? (
            <NoticeBox>Загрузите плитку или листы металла.</NoticeBox>
          ) : (
            data.stacks.map((stack) => (
              <Stack key={stack.id} mb={0.5}>
                <Stack.Item grow>
                  <Button
                    fluid
                    selected={!!stack.selected}
                    onClick={() => act('select_stack', { id: stack.id })}>
                    {stack.label} — {stack.amount}
                  </Button>
                </Stack.Item>
                <Stack.Item>
                  <Button
                    icon="eject"
                    tooltip="Извлечь стопку"
                    onClick={() => act('eject', { id: stack.id })}>
                    Извлечь
                  </Button>
                </Stack.Item>
              </Stack>
            ))
          )}
        </Section>
        <Section title="Форма и текстура покрытия">
          <Input
            fluid
            placeholder="Поиск покрытия..."
            value={search}
            onInput={(_, value) => setSearch(value)}
          />
          <Box mt={1}>
            {styles.map((style) => (
              <Button
                key={style.id}
                selected={data.style === style.id}
                tooltip={style.label}
                onClick={() => act('style', { id: style.id })}>
                <img
                  src={`data:image/png;base64,${style.icon}`}
                  alt={style.label}
                  width={32}
                  height={32}
                  style={{ imageRendering: 'pixelated' }}
                />
              </Button>
            ))}
          </Box>
          <LabeledList>
            <LabeledList.Item label="Цвет покрытия">
              <Button onClick={() => act('tile_color')}>
                <ColorBox color={data.tile_color || '#ffffff'} mr={0.5} />
                Выбрать цвет
              </Button>
              <Button
                disabled={!data.tile_color}
                onClick={() => act('reset_color')}>
                Исходный цвет
              </Button>
            </LabeledList.Item>
            <LabeledList.Item label="Направление">
              {directions.map(({ value, label }) => (
                <Button
                  key={value}
                  selected={data.direction === value}
                  onClick={() => act('direction', { direction: value })}>
                  {label}
                </Button>
              ))}
            </LabeledList.Item>
          </LabeledList>
        </Section>
        <Section title="Новая декаль">
          {data.decals.map((decal) => (
            <Button
              key={decal.id}
              selected={data.decal === decal.id}
              onClick={() => act('decal', { id: decal.id })}>
              {decal.label}
            </Button>
          ))}
          <Box mt={1}>
            <Button onClick={() => act('decal_color')}>
              <ColorBox color={data.decal_color} mr={0.5} />
              Цвет декали
            </Button>
          </Box>
        </Section>
      </Window.Content>
    </Window>
  );
};
