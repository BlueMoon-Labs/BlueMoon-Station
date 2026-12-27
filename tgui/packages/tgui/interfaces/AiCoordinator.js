import { useLayoutEffect, useMemo, useRef, useState } from 'react';

import { useBackend } from '../backend';
import { Box, Button, Input, NoticeBox, Section, Stack } from '../components';
import { Window } from '../layouts';
import { StationMap } from './common/StationMap';
import { StationAreaTooltip } from './StationMinimap';

const modes = {
  root: { label: 'Root', icon: 'key', color: 'good', tint: [30, 224, 144, 125],
    hint: 'Мгновенный доступ к ЛКП и воздушным сигнализациям, блокировка помещений.' },
  standard: { label: 'Стандарт', icon: 'user', color: 'blue', tint: [60, 150, 245, 48],
    hint: 'Обычные права ИИ без дополнительных разрешений.' },
  deny: { label: 'Запрет', icon: 'ban', color: 'bad', tint: [255, 65, 67, 145],
    hint: 'Ограничивает доступ ИИ к дверям и оборудованию в выбранной зоне.' },
};

const pixelKey = (bytes, i) => (bytes[i] << 16) | (bytes[i + 1] << 8) | bytes[i + 2];

const AccessMap = ({ floor, rooms, access, hitMap }) => {
  const canvas = useRef(null);
  const [pixels, setPixels] = useState(null);
  const { names, colors, ids } = useMemo(() => {
    const names = {};
    const colors = {};
    const ids = {};
    for (const [color, id] of Object.entries(floor.refs)) {
      if (!rooms.has(id)) {
        continue;
      }
      const mode = modes[access[id] || 'standard'];
      const key = parseInt(color.slice(1), 16);
      names[color.toLowerCase()] = `${rooms.get(id).name} · ${mode.label}`;
      colors[key] = mode.tint;
      ids[key] = id;
    }
    return { names, colors, ids };
  }, [floor.refs, rooms, access]);

  useLayoutEffect(() => {
    if (!pixels) {
      return;
    }
    const context = canvas.current.getContext('2d');
    const layer = context.createImageData(pixels.width, pixels.height);
    for (let i = 0; i < pixels.data.length; i += 4) {
      const tint = colors[pixelKey(pixels.data, i)];
      if (tint) {
        layer.data.set(tint, i);
      }
    }
    context.putImageData(layer, 0, 0);
    hitMap.current = { pixels, ids, z: floor.z };
    return () => { hitMap.current = null; };
  }, [pixels, colors, ids, floor.z, hitMap]);

  return (
    <>
      <canvas ref={canvas} width={pixels?.width} height={pixels?.height}
        style={{ position: 'absolute', inset: 0, width: '100%', height: '100%', imageRendering: 'pixelated', pointerEvents: 'none' }} />
      <StationAreaTooltip areas={{ image: floor.areas.image, names }} onPixels={setPixels} />
    </>
  );
};

const ModeButtons = ({ current, onSet, compact, confirm }) => (
  <>
    {Object.entries(modes).map(([id, mode]) => {
      const Control = confirm ? Button.Confirm : Button;
      return (
        <Control key={id} icon={mode.icon} tooltip={`${mode.label}: ${mode.hint}`}
          color={!current || current === id ? mode.color : 'transparent'}
          content={compact ? undefined : mode.label}
          {...(confirm ? { confirmContent: `${mode.label}?` } : {})}
          onClick={() => current !== id && onSet(id)} />
      );
    })}
  </>
);

export const AiCoordinator = () => {
  const { data, act } = useBackend();
  const { rooms, modes: access, events, online, connected } = data;
  const [brush, setBrush] = useState(null);
  const [search, setSearch] = useState('');
  const [journal, setJournal] = useState(false);
  const [expanded, setExpanded] = useState({});
  const hitMap = useRef(null);
  const byId = useMemo(() => new Map(rooms.map(room => [room.id, room])), [rooms]);
  const groups = useMemo(() => {
    const result = new Map();
    for (const room of rooms) {
      if (!`${room.group} ${room.name}`.toLowerCase().includes(search.trim().toLowerCase())) {
        continue;
      }
      if (!result.has(room.group)) {
        result.set(room.group, []);
      }
      result.get(room.group).push(room);
    }
    return Array.from(result).sort(([a], [b]) => a.localeCompare(b, 'ru'));
  }, [rooms, search]);
  const setMode = (scope, selection, mode) => act('set', { scope, selection, mode });
  const clickMap = (floor, x, y) => {
    const hit = hitMap.current;
    if (!hit || hit.z !== floor.z || x < 0 || x >= 1 || y < 0 || y >= 1) {
      return;
    }
    const { width, height, data } = hit.pixels;
    const index = (Math.floor(y * height) * width + Math.floor(x * width)) * 4;
    const id = hit.ids[pixelKey(data, index)];
    if (id && brush && (access[id] || 'standard') !== brush) {
      setMode('room', id, brush);
    }
  };
  return (
    <Window title="Координатор ИИ" width={1120} height={720}>
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            <Section title={connected ? 'В сети' : online ? 'Нет подключения к сети ИИ' : 'Отключён · действуют стандартные права'}
              buttons={(
                <>
                  <Button icon="list" selected={journal} onClick={() => setJournal(!journal)}>
                    {journal ? 'Вернуться к зонам' : `Журнал аудита · ${events.length}`}
                  </Button>
                  <Button.Confirm icon="power-off" color={online ? 'bad' : 'good'}
                    content={online ? 'Выключить' : 'Включить'}
                    confirmContent="Подтвердить" onClick={() => act('power')} />
                </>
              )}>
              <Stack align="center">
                <Stack.Item grow>
                  {Object.entries(modes).map(([id, mode]) => (
                    <Box inline mr={2} color={mode.color} key={id}>
                      {mode.label}: {rooms.filter(room => (access[room.id] || 'standard') === id).length}
                    </Box>
                  ))}
                </Stack.Item>
                <Stack.Item>Все зоны станции:</Stack.Item>
                <Stack.Item><ModeButtons confirm onSet={mode => setMode('all', '', mode)} /></Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
          <Stack.Item grow>
            <Stack fill>
              <Stack.Item grow>
                <Section fill title="Доступ по карте" buttons={(
                  <>
                    <Button icon="mouse-pointer" selected={!brush} onClick={() => setBrush(null)}>Обзор</Button>
                    <ModeButtons current={brush} onSet={setBrush} />
                  </>
                )}>
                  <Stack vertical fill>
                    <Stack.Item color={brush ? modes[brush].color : 'label'}>
                      {brush ? `Клик → ${modes[brush].label}. ${modes[brush].hint}` : 'Выберите режим над картой, затем нажмите на помещение.'}
                    </Stack.Item>
                    <Stack.Item grow>
                      <StationMap maps={data.maps} initialZ={data.z} statePrefix="coordinator"
                        onMapClick={brush ? clickMap : null}
                        renderMarkers={floor => (
                          <AccessMap key={floor.z} floor={floor} rooms={byId} access={access} hitMap={hitMap} />
                        )} />
                    </Stack.Item>
                  </Stack>
                </Section>
              </Stack.Item>
              <Stack.Item width="33rem">
                {journal ? (
                  <Section fill scrollable title="Журнал аудита · последние 64 записи">
                    {!events.length && <NoticeBox>Журнал аудита пуст.</NoticeBox>}
                    {events.map((entry, index) => <Box key={index} mb={1}>{entry}</Box>)}
                  </Section>
                ) : (
                  <Section fill scrollable title="Отделы и помещения" buttons={(
                    <Input width="13rem" placeholder="Поиск…" value={search} onInput={(_, value) => setSearch(value)} />
                  )}>
                    {!groups.length && <NoticeBox>Помещения не найдены.</NoticeBox>}
                    {groups.map(([group, entries]) => {
                      const open = !!search || expanded[group];
                      return (
                        <Box key={group} mb={1}>
                          <Stack align="center">
                            <Stack.Item grow>
                              <Button fluid icon={open ? 'chevron-down' : 'chevron-right'}
                                onClick={() => setExpanded({ ...expanded, [group]: !open })}>
                                {group} · {entries.length}
                              </Button>
                            </Stack.Item>
                            {!search && (
                              <Stack.Item><ModeButtons compact confirm onSet={mode => setMode('group', group, mode)} /></Stack.Item>
                            )}
                          </Stack>
                          {open && entries.map(room => (
                            <Stack align="center" key={room.id} mt={0.5}>
                              <Stack.Item grow color={modes[access[room.id] || 'standard'].color}>{room.name}</Stack.Item>
                              <Stack.Item>
                                <ModeButtons compact current={access[room.id] || 'standard'}
                                  onSet={mode => setMode('room', room.id, mode)} />
                              </Stack.Item>
                            </Stack>
                          ))}
                        </Box>
                      );
                    })}
                  </Section>
                )}
              </Stack.Item>
            </Stack>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
