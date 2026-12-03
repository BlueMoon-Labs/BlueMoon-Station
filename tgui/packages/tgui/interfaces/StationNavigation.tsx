import { KEY_DOWN, KEY_ENTER, KEY_ESCAPE, KEY_SPACE, KEY_UP } from 'common/keycodes';
import { createSearch } from 'common/string';
import { type KeyboardEvent, useEffect, useRef, useState } from 'react';

import { useBackend } from '../backend';
import { Box, Button, Flex, Icon, Input, Section, Stack } from '../components';
import { Window } from '../layouts';

type Location = {
  entry: string;
  name: string;
  floor: 'same' | 'up' | 'down';
  stairway: boolean;
};

type NavigationData = {
  title: string;
  locations: Location[];
  large_buttons: boolean;
  swapped_buttons: boolean;
};

const destinationLabels = new Map<string, [string, string]>([
  ['bridge', ['Мостик', 'star']],
  ['head of personnel\'s office', ['Кабинет главы персонала', 'id-card']],
  ['vault', ['Хранилище', 'lock']],
  ['teleporter', ['Телепорт', 'location-arrow']],
  ['gateway', ['Врата', 'door-open']],
  ['eva storage', ['Хранилище скафандров', 'user-astronaut']],
  ['ai upload', ['Загрузка законов ИИ', 'microchip']],
  ['ai minisat access', ['Доступ к спутнику ИИ', 'satellite']],
  ['telecomms minisat access', ['Доступ к спутнику связи', 'satellite']],
  ['ai and telecomms minisat access', ['Доступ к спутнику ИИ и связи', 'satellite']],
  ['telecommunications', ['Телекоммуникации', 'broadcast-tower']],
  ['security', ['Служба безопасности', 'shield-alt']],
  ['detective\'s office', ['Кабинет детектива', 'search']],
  ['research', ['Научный отдел', 'flask']],
  ['engineering', ['Инженерный отдел', 'wrench']],
  ['technical storage', ['Технический склад', 'tools']],
  ['atmospherics', ['Атмосферный отсек', 'wind']],
  ['medical', ['Медицинский отдел', 'briefcase-medical']],
  ['chemistry factory', ['Химическая фабрика', 'flask']],
  ['cargo', ['Отдел снабжения', 'boxes']],
  ['bar', ['Бар', 'glass-martini-alt']],
  ['dormitories', ['Дормиторий', 'bed']],
  ['courtroom', ['Зал суда', 'gavel']],
  ['tool storage', ['Склад инструментов', 'tools']],
  ['library', ['Библиотека', 'book']],
  ['chapel', ['Часовня', 'church']],
  ['chapel and library minisat access', ['Доступ к спутнику часовни и библиотеки', 'satellite']],
  ['kitchen', ['Кухня', 'utensils']],
  ['hydroponics', ['Гидропоника', 'seedling']],
  ['janitor\'s closet', ['Кладовая уборщика', 'broom']],
  ['lawyer\'s office', ['Кабинет адвоката', 'balance-scale']],
  ['arrival shuttle dock', ['Стыковка шаттла прибытия', 'plane-arrival']],
  ['escape shuttle dock', ['Стыковка шаттла эвакуации', 'plane-departure']],
  ['escape pod dock', ['Стыковка спасательной капсулы', 'life-ring']],
  ['escape pod 1 dock', ['Стыковка спасательной капсулы № 1', 'life-ring']],
  ['escape pod 2 dock', ['Стыковка спасательной капсулы № 2', 'life-ring']],
  ['escape pod 3 dock', ['Стыковка спасательной капсулы № 3', 'life-ring']],
  ['escape pod 4 dock', ['Стыковка спасательной капсулы № 4', 'life-ring']],
  ['auxiliary dock', ['Вспомогательная стыковка', 'space-shuttle']],
  ['incinerator', ['Мусоросжигатель', 'fire']],
  ['disposals', ['Мусоропровод', 'trash']],
  ['blueshield\'s office', ['Кабинет офицера Синего Щита', 'shield-alt']],
  ['psychologist\'s office', ['Кабинет психолога', 'brain']],
  ['nearest way up', ['Ближайшая лестница наверх', 'arrow-up']],
  ['nearest way down', ['Ближайшая лестница вниз', 'arrow-down']],
]);

const floorGroups = [
  { id: 'stairs', title: 'Переходы между этажами' },
  { id: 'same', title: 'На этом этаже' },
  { id: 'up', title: 'На этажах выше' },
  { id: 'down', title: 'На этажах ниже' },
] as const;

export const StationNavigation = () => {
  const { act, data } = useBackend<NavigationData>();
  const { title, locations = [], large_buttons, swapped_buttons } = data;
  const [query, setQuery] = useState('');
  const [selectedEntry, setSelectedEntry] = useState<string | null>(null);
  const listRef = useRef<HTMLDivElement>(null);

  const search = createSearch(query, (location: { name: string, label: string }) => (
    `${location.label} ${location.name}`
  ));
  const matches = locations.map(location => {
    const [label, icon] = destinationLabels.get(location.name.toLowerCase())
      ?? [location.name, 'map-marker-alt'];
    return { ...location, label, icon, group: location.stairway ? 'stairs' : location.floor };
  }).filter(search).sort((a, b) => a.label.localeCompare(b.label, 'ru'));
  const groups = floorGroups.map(group => ({
    ...group,
    locations: matches.filter(location => location.group === group.id),
  }));
  const visible = groups.flatMap(group => group.locations);
  const selected = visible.find(location => location.entry === selectedEntry)
    ?? (query.trim() ? visible[0] : undefined);

  useEffect(() => {
    listRef.current?.querySelector('[aria-selected="true"]')?.scrollIntoView?.({ block: 'nearest' });
  }, [selected?.entry]);

  const submit = (entry?: string) => {
    if (entry) {
      act('submit', { entry });
    }
  };

  const handleKeyDown = (event: KeyboardEvent<HTMLDivElement>) => {
    if (event.nativeEvent.isComposing) {
      return;
    }
    if (event.key === KEY_ESCAPE) {
      event.preventDefault();
      act('cancel');
      return;
    }
    if (!visible.length || (event.key !== KEY_UP && event.key !== KEY_DOWN)) {
      return;
    }
    event.preventDefault();
    const step = event.key === KEY_UP ? -1 : 1;
    const currentIndex = selected ? visible.indexOf(selected) : -1;
    const nextIndex = currentIndex === -1 && step === -1
      ? visible.length - 1
      : (currentIndex + step + visible.length) % visible.length;
    setSelectedEntry(visible[nextIndex].entry);
    if ((event.target as HTMLElement).closest('[role="option"]')) {
      listRef.current?.querySelectorAll<HTMLElement>('[role="option"]')[nextIndex]?.focus();
    }
  };

  return (
    <Window title={title} width={520} height={540}>
      <Window.Content onKeyDown={handleKeyDown}>
        <Stack fill vertical>
          <Stack.Item>
            <Section title="Куда идём?">
              <Input
                autoFocus
                fluid
                value={query}
                placeholder="Поиск места: например, мостик или Bridge"
                onInput={(_, value) => {
                  if (value !== query) {
                    setQuery(value);
                    setSelectedEntry(null);
                  }
                }}
                onEnter={(event) => {
                  if (!event.nativeEvent.isComposing) {
                    event.preventDefault();
                    submit(selected?.entry);
                  }
                }} />
              <Box mt={0.5} color="label">
                Для точки на другом этаже маршрут ведёт до ближайшей лестницы.
              </Box>
            </Section>
          </Stack.Item>
          <Stack.Item grow minHeight={0}>
            <Section fill scrollable title="Точки назначения">
              {!visible.length && (
                <Box color="label" m={1}>
                  {query.trim() ? 'Ничего не найдено.' : 'Нет доступных точек навигации.'}
                </Box>
              )}
              <div ref={listRef} role="listbox" aria-label="Точки назначения">
                {groups.filter(group => group.locations.length > 0).map(group => (
                  <Box key={group.id} mb={1} role="group" aria-label={group.title}>
                    <Box color="label" bold mx={0.5} mb={0.5}>{group.title}</Box>
                    {group.locations.map(location => {
                      const active = selected?.entry === location.entry;
                      const select = () => setSelectedEntry(location.entry);
                      return (
                        <Button
                          key={location.entry}
                          role="option"
                          aria-selected={active}
                          fluid
                          color="transparent"
                          style={active ? undefined : { color: 'inherit' }}
                          selected={active}
                          py={0.25}
                          onClick={select}
                          onFocus={select}
                          onDoubleClick={() => submit(location.entry)}
                          onKeyDown={(event) => {
                            if (event.key === KEY_ENTER) {
                              event.preventDefault();
                              submit(location.entry);
                            } else if (event.key === KEY_SPACE) {
                              event.preventDefault();
                              select();
                            }
                          }}>
                          <Stack align="center">
                            <Stack.Item width={2} textAlign="center" aria-hidden="true">
                              <Icon name={location.icon} size={1.25} />
                            </Stack.Item>
                            <Stack.Item grow style={{ whiteSpace: 'normal' }}>
                              <Box bold>{location.label}</Box>
                              {location.label !== location.name && (
                                <Box opacity={0.8} fontSize="11px" lineHeight={1.2}>{location.name}</Box>
                              )}
                            </Stack.Item>
                          </Stack>
                        </Button>
                      );
                    })}
                  </Box>
                ))}
              </div>
            </Section>
          </Stack.Item>
          <Stack.Item>
            <Section>
              <Box mb={0.5} color="label">{selected ? `Цель: ${selected.label}` : 'Выберите точку назначения'}</Box>
              <Flex
                direction={swapped_buttons ? 'row-reverse' : 'row'}
                justify="space-between"
                style={{ gap: '0.5rem' }}>
                <Flex.Item grow={large_buttons ? 1 : 0}>
                  <Button
                    role="button"
                    color="danger"
                    fluid={!!large_buttons}
                    py={large_buttons ? 0.4 : 0}
                    textAlign="center"
                    onClick={() => act('cancel')}>
                    Отмена
                  </Button>
                </Flex.Item>
                <Flex.Item grow={large_buttons ? 1 : 0}>
                  <Button
                    role="button"
                    aria-disabled={!selected}
                    icon="route"
                    color="good"
                    fluid={!!large_buttons}
                    py={large_buttons ? 0.4 : 0}
                    textAlign="center"
                    disabled={!selected}
                    onClick={() => submit(selected?.entry)}>
                    Построить маршрут
                  </Button>
                </Flex.Item>
              </Flex>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
