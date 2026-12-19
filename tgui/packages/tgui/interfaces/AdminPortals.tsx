import { useState } from 'react';

import { useBackend } from '../backend';
import { Box, Button, Input, LabeledList, NoticeBox, NumberInput, Section, Stack } from '../components';
import { Window } from '../layouts';

const MODES = {
  one_way: { label: 'Односторонний', description: 'Вход в точке 1 ведёт в точку 2. Обратного портала нет.' },
  pair: { label: 'Двусторонняя пара', description: 'Два портала: 1 ↔ 2. Через каждый можно вернуться обратно.' },
  ring: { label: 'Кольцо', description: 'Каждая точка ведёт в следующую: 1 → 2 → 3 → 1.' },
  random: { label: 'Случайная сеть', description: 'Каждый портал ведёт в случайный другой портал этой сети.' },
};

export type AdminPortalsData = {
  points: { x: number; y: number; z: number; area: string }[];
  mode: keyof typeof MODES;
  lifetime: number;
  name: string;
  mech_sized: boolean;
  force_teleport: boolean;
  single_use: boolean;
  picking: boolean;
  message: string;
  networks: {
    id: string;
    name: string;
    creator: string;
    mode: keyof typeof MODES;
    count: number;
    remaining: number | null;
  }[];
  max_points: number;
  max_lifetime: number;
  max_x: number;
  max_y: number;
  max_z: number;
};

export const AdminPortals = () => {
  const { act, data } = useBackend<AdminPortalsData>();
  const [coordinates, setCoordinates] = useState({ x: 1, y: 1, z: 1 });
  const pairMode = data.mode === 'pair' || data.mode === 'one_way';
  const canCreate = pairMode ? data.points.length === 2 : data.points.length >= 2;
  const full = data.points.length >= data.max_points;

  return (
    <Window width={780} height={740} title="Порталы">
      <Window.Content scrollable>
        <Section title="Создание порталов">
          <Box mb={1}>Порталы ручного телепортера. Сначала выберите схему, затем добавьте точки в нужном порядке.</Box>
          <Box mb={1}>
            {Object.entries(MODES).map(([mode, option]) => (
              <Button key={mode} selected={data.mode === mode} onClick={() => act('settings', { mode })}>
                {option.label}
              </Button>
            ))}
          </Box>
          <NoticeBox info>{MODES[data.mode].description}</NoticeBox>
          <LabeledList>
            <LabeledList.Item label="Название сети">
              <Input value={data.name} maxLength={40} onChange={(_, name: string) => act('settings', { name })} />
            </LabeledList.Item>
            <LabeledList.Item label="Время жизни">
              <NumberInput value={data.lifetime} minValue={0} maxValue={data.max_lifetime} step={1} unit="сек." onChange={(_, lifetime: number) => act('settings', { lifetime })} />
              <Box inline ml={1} color="label">0 — до ручного удаления</Box>
            </LabeledList.Item>
            <LabeledList.Item label="Параметры">
              <Button.Checkbox checked={data.mech_sized} onClick={() => act('settings', { mech_sized: Number(!data.mech_sized) })}>Пропускать мехов</Button.Checkbox>
              <Button.Checkbox checked={data.single_use} onClick={() => act('settings', { single_use: Number(!data.single_use) })}>Один проход на всю сеть</Button.Checkbox>
              <Button.Checkbox checked={data.force_teleport} onClick={() => act('settings', { force_teleport: Number(!data.force_teleport) })}>Обход запретов телепортации</Button.Checkbox>
            </LabeledList.Item>
          </LabeledList>
          <Box mt={1} color="label">Без обхода действуют обычные ограничения блюспейс-телепортации. Воздух между порталами не передаётся.</Box>
        </Section>
        <Section title={`Точки: ${data.points.length}/${data.max_points}`} buttons={<Button.Confirm icon="trash" content="Очистить точки" disabled={!data.points.length} onClick={() => act('clear')} />}>
          <Box mb={1}>
            <Button icon="crosshairs" selected={data.picking} disabled={full && !data.picking} onClick={() => act('pick')}>{data.picking ? 'Завершить выбор кликом' : 'Выбирать кликом на карте'}</Button>
            <Button icon="map-marker" disabled={full} onClick={() => act('add_here')}>Моя позиция</Button>
            <Button icon="bookmark" disabled={full} onClick={() => act('add_marked')}>Маркированный объект</Button>
          </Box>
          {data.picking && <NoticeBox>ЛКМ по карте добавляет точку. Нажмите «Завершить выбор кликом» для выхода; закрытие окна также отключит выбор.</NoticeBox>}
          <Stack align="center" mb={1}>
            {(['x', 'y', 'z'] as const).map(axis => (
              <Stack.Item key={axis}>
                <Box inline mr={1}>{axis.toUpperCase()}</Box>
                <NumberInput value={coordinates[axis]} minValue={1} maxValue={data[`max_${axis}`]} step={1} width="70px" onChange={(_, value: number) => setCoordinates({ ...coordinates, [axis]: value })} />
              </Stack.Item>
            ))}
            <Stack.Item><Button disabled={full} onClick={() => act('add_coordinates', coordinates)}>Добавить координаты</Button></Stack.Item>
          </Stack>
          {!data.points.length && <Box color="label">Точек пока нет. Для пары нужны две разные клетки.</Box>}
          {data.points.map((point, index) => (
            <Stack key={`${point.x},${point.y},${point.z}`} align="center" mb={0.5}>
              <Stack.Item grow>
                <Box bold>{index + 1}. {point.area} ({point.x}, {point.y}, {point.z})</Box>
                <Box color="label">{data.mode === 'one_way' ? (index === 0 ? 'Вход' : 'Выход без обратного портала') : data.mode === 'random' ? 'Выход: случайная другая точка' : `Выход: точка ${(index + 1) % data.points.length + 1}`}</Box>
              </Stack.Item>
              <Stack.Item>
                <Button icon="arrow-up" aria-label={`Точка ${index + 1}: выше`} tooltip="Выше" disabled={index === 0} onClick={() => act('move_point', { index: index + 1, direction: -1 })} />
                <Button icon="arrow-down" aria-label={`Точка ${index + 1}: ниже`} tooltip="Ниже" disabled={index === data.points.length - 1} onClick={() => act('move_point', { index: index + 1, direction: 1 })} />
                <Button icon="times" aria-label={`Убрать точку ${index + 1}`} tooltip="Убрать точку" onClick={() => act('remove_point', { index: index + 1 })} />
              </Stack.Item>
            </Stack>
          ))}
          {data.message && <NoticeBox>{data.message}</NoticeBox>}
          <Button fluid mt={1} icon="door-open" color="good" disabled={!canCreate} onClick={() => act('create')}>Создать порталы</Button>
          {!canCreate && <Box mt={0.5} color="label">{pairMode ? 'Для этой схемы нужны ровно две точки.' : 'Добавьте хотя бы две точки.'}</Box>}
        </Section>
        <Section title={`Активные сети: ${data.networks.length}`}>
          {!data.networks.length && <Box color="label">Созданных администрацией сетей пока нет.</Box>}
          {data.networks.map(network => (
            <Section key={network.id} title={network.name} level={2} buttons={
              <>
                <Button icon="location-arrow" onClick={() => act('jump', { id: network.id })}>К порталу</Button>
                <Button.Confirm color="bad" icon="trash" content="Закрыть сеть" onClick={() => act('close_network', { id: network.id })} />
              </>
            }>
              {MODES[network.mode].label} · порталов: {network.count} · {network.remaining === null ? 'без ограничения времени' : `осталось ${network.remaining} сек.`}
              <Box color="label">Создал: {network.creator}</Box>
            </Section>
          ))}
        </Section>
      </Window.Content>
    </Window>
  );
};
