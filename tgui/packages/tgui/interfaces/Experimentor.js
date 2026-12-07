import { useBackend } from '../backend';
import { Box, Button, LabeledList, NoticeBox, Section, Stack } from '../components';
import { Window } from '../layouts';

const SCAN_TYPES = [
  { id: 1, name: 'Ткнуть', icon: 'hand-pointer' },
  { id: 2, name: 'Облучить', icon: 'radiation' },
  { id: 3, name: 'Газ', icon: 'wind' },
  { id: 4, name: 'Нагреть', icon: 'fire' },
  { id: 5, name: 'Заморозить', icon: 'snowflake' },
  { id: 6, name: 'Уничтожить', icon: 'trash' },
];

const BOOST_STATUS = {
  available: { color: 'good', label: '' },
  boosted: { color: 'bad', label: ' (уже ускорено)' },
  researched: { color: 'average', label: ' (уже исследовано)' },
};

export const Experimentor = () => {
  const { act, data } = useBackend();
  const {
    boost_data = [],
    is_relic,
    linked_console,
    loaded_item,
    loaded_item_ref,
    recently_experimented,
  } = data;

  return (
    <Window width={620} height={520}>
      <Window.Content scrollable>
        <Section title="Экспериментатор">
          {!linked_console && (
            <NoticeBox>
              Консоль R&amp;D не подключена.
              <Button
                ml={1}
                content="Найти консоль R&D"
                onClick={() => act('search')}
              />
            </NoticeBox>
          )}
          <Section
            title="Загруженный предмет"
            buttons={
              !!loaded_item && (
                <Button
                  icon="eject"
                  content="Извлечь"
                  onClick={() => act('eject')}
                />
              )
            }>
            {loaded_item ? (
              <Box bold>{loaded_item}</Box>
            ) : (
              <Box color="label">Ничего не загружено.</Box>
            )}
          </Section>
          {!!loaded_item && (
            <Section title="Доступные тесты">
              <Stack wrap>
                {SCAN_TYPES.map((type) => (
                  <Stack.Item key={type.id}>
                    <Button
                      icon={type.icon}
                      content={type.name}
                      disabled={recently_experimented}
                      onClick={() =>
                        act('experiment', {
                          scan_type: type.id,
                          item_ref: loaded_item_ref,
                        })
                      }
                    />
                  </Stack.Item>
                ))}
                {!!is_relic && (
                  <Stack.Item>
                    <Button
                      icon="search"
                      content="Изучить"
                      disabled={recently_experimented}
                      onClick={() =>
                        act('experiment', {
                          scan_type: 7,
                          item_ref: loaded_item_ref,
                        })
                      }
                    />
                  </Stack.Item>
                )}
              </Stack>
            </Section>
          )}
          {!!boost_data.length && (
            <Section title="Данные об ускорении исследований">
              <LabeledList>
                {boost_data.map((entry, index) => {
                  const status = BOOST_STATUS[entry.status]
                    || BOOST_STATUS.available;
                  return (
                    <LabeledList.Item
                      key={index}
                      label={entry.name}
                      color={status.color}>
                      {entry.points === null
                        ? 'Раскрытие технологии'
                        : `${entry.points} очков`}
                      {status.label}
                    </LabeledList.Item>
                  );
                })}
              </LabeledList>
            </Section>
          )}
          <Stack>
            <Stack.Item>
              <Button
                icon="sync"
                content="Рекалибровать алгоритм"
                onClick={() => act('recalibrate')}
              />
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="redo"
                content="Обновить"
                onClick={() => act('refresh')}
              />
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="times"
                content="Закрыть"
                onClick={() => act('close')}
              />
            </Stack.Item>
          </Stack>
        </Section>
      </Window.Content>
    </Window>
  );
};
