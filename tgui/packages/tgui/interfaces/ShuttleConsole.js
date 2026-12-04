import { useBackend } from '../backend';
import { Box, Button, Dropdown, LabeledList, Section } from '../components';
import { Window } from '../layouts';

export const ShuttleConsole = (props) => {
  const { type = "shuttle", blind_drop } = props;
  return (
    <Window
      width={350}
      height={260}>
      <Window.Content>
        <ShuttleConsoleContent
          type={type}
          blind_drop={blind_drop} />
      </Window.Content>
    </Window>
  );
};

const getLocationNameById = (locations, id) => {
  return locations?.find(location => location.id === id)?.name;
};

const getLocationIdByName = (locations, name) => {
  return locations?.find(location => location.name === name)?.id;
};

const SHUTTLE_STATUSES = {
  'In Transit': { label: 'В пути', color: 'good' },
  Idle: { label: 'Ожидание', color: 'average' },
  Igniting: { label: 'Запуск двигателей', color: 'average' },
  Recharging: { label: 'Перезарядка', color: 'average' },
  Missing: { label: 'Шаттл не найден', color: 'bad' },
  Locked: { label: 'Заблокирован', color: 'bad' },
};

export const ShuttleConsoleContent = (props) => {
  const { act, data } = useBackend();
  const { type, blind_drop } = props;
  const {
    status,
    locked,
    destination,
    docked_location,
    timer_str,
    locations = [],
    pod_depart_locked,
    status_note,
  } = data;
  const shuttleStatus = SHUTTLE_STATUSES[status];
  return (
    <Section>
      <Box
        bold
        fontSize="26px"
        textAlign="center"
        fontFamily="monospace">
        {timer_str || "00:00"}
      </Box>
      <Box
        textAlign="center"
        fontSize="14px"
        mb={1}>
        <Box
          inline
          bold>
          СТАТУС:
        </Box>
        <Box
          inline
          color={shuttleStatus?.color || 'bad'}
          ml={1}>
          {shuttleStatus?.label || status || 'Недоступно'}
        </Box>
      </Box>
      <Section
        title={type === 'shuttle' ? 'Управление шаттлом' : 'Запуск базы'}
        level={2}>
        <LabeledList>
          <LabeledList.Item label="Местоположение">
            {docked_location || 'Недоступно'}
          </LabeledList.Item>
          <LabeledList.Item
            label="Пункт назначения"
            buttons={(
              type !== "shuttle" && locations.length===0 && !!blind_drop && (
                <Button
                  color="bad"
                  icon="exclamation-triangle"
                  disabled={!blind_drop}
                  content="Сброс вслепую"
                  onClick={() => act('random')} />
              ))} >
            {locations.length===0 && (
              <Box
                mb={1.7}
                color="bad">
                Недоступно
              </Box>
            ) || locations.length===1 &&(
              <Box
                mb={1.7}
                color="average">
                {getLocationNameById(locations, destination)}
              </Box>
            ) || (
              <Dropdown
                mb={1.7}
                over
                width="190px"
                options={locations.map(location => location.name)}
                disabled={locked}
                selected={getLocationNameById(locations, destination) || 'Выберите пункт'}
                onSelected={value => act('set_destination', {
                  destination: getLocationIdByName(locations, value),
                })} />)}
          </LabeledList.Item>
        </LabeledList>
        {!!pod_depart_locked && (
          <Box color="bad" mb={1} textAlign="center" fontSize="12px">
            Запуск заблокирован: требуется красный код.
          </Box>
        )}
        {!!status_note && (
          <Box color="bad" mb={1} textAlign="center" fontSize="12px">
            {status_note}
          </Box>
        )}
        <Button
          fluid
          content="Отправить"
          disabled={!getLocationNameById(locations, destination)
            || locked || !!pod_depart_locked}
          icon="arrow-up"
          textAlign="center"
          onClick={() => act('move', {
            shuttle_id: destination,
          })} />
      </Section>
    </Section>
  );
};
