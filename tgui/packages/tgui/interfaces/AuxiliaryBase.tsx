import { useBackend } from '../backend';
import { Box, Button, LabeledList, NoticeBox, Section, Table } from '../components';
import { Window } from '../layouts';

type Destination = {
  id: string;
  name: string;
};

type Turret = {
  ref: string;
  name: string;
  integrity: number;
  status: 'broken' | 'disabled' | 'firing' | 'clear';
  on: boolean;
  direction: string;
  distance: number;
};

type AuxiliaryBaseData = {
  has_access: boolean;
  on_station: boolean;
  mining_mode: boolean;
  shuttle_available: boolean;
  shuttle_status: string;
  timer: string;
  can_blind_drop: boolean;
  destinations: Destination[];
  turrets: Turret[];
};

const TURRET_STATUSES = {
  broken: { label: 'Ошибка', color: 'bad' },
  disabled: { label: 'Отключена', color: 'label' },
  firing: { label: 'Ведёт огонь', color: 'average' },
  clear: { label: 'Угроз нет', color: 'good' },
};

const DESTINATION_NAMES = {
  mining_home: 'Шахтёрский док станции',
  mining_away: 'Шахтёрская база',
  mining_public: 'Общественный шахтёрский док',
  landing_zone_dock: 'Посадочная площадка вспомогательной базы',
};

export const AuxiliaryBase = () => {
  const { act, data } = useBackend<AuxiliaryBaseData>();
  const {
    has_access,
    on_station,
    mining_mode,
    shuttle_available,
    shuttle_status,
    timer,
    can_blind_drop,
    destinations,
    turrets,
  } = data;

  return (
    <Window width={turrets.length ? 850 : 560} height={turrets.length ? 560 : 330}>
      <Window.Content scrollable>
        {!has_access && (
          <NoticeBox danger>Доступ к управлению запрещён.</NoticeBox>
        )}
        <Section title={mining_mode ? 'Шахтёрский шаттл' : 'Запуск базы'}>
          <NoticeBox danger={!shuttle_available}>
            {!shuttle_available
              ? 'Нет связи с шаттлом.'
              : on_station && !mining_mode
                ? 'Стыковочные захваты зафиксированы. Ожидание команды.'
                : mining_mode
                  ? 'Связь с шахтёрским шаттлом установлена.'
                  : 'База развёрнута. Повторный сброс невозможен.'}
          </NoticeBox>
          {shuttle_available && (mining_mode || !on_station) && (
            <LabeledList>
              <LabeledList.Item label="Местоположение">
                {shuttle_status}
              </LabeledList.Item>
              <LabeledList.Item label="Таймер">{timer}</LabeledList.Item>
            </LabeledList>
          )}
          {destinations.map((destination) => (
            <Button
              key={destination.id}
              fluid
              icon="rocket"
              disabled={!has_access || (!on_station && !mining_mode)}
              onClick={() => act('move', { destination: destination.id })}
            >
              Отправить: {DESTINATION_NAMES[destination.id] || destination.name}
            </Button>
          ))}
          {!!can_blind_drop && (
            <>
              <NoticeBox warning>
                Зона посадки не задана. Сброс вслепую опасен: место посадки
                выбирается случайно. После подготовки потребуется команда на
                запуск.
              </NoticeBox>
              <Button
                fluid
                color="bad"
                icon="exclamation-triangle"
                disabled={!has_access}
                onClick={() => act('random')}
              >
                Подготовить сброс вслепую (опасно)
              </Button>
            </>
          )}
          {!destinations.length && !can_blind_drop && (
            <Box color="label">Нет доступных пунктов назначения.</Box>
          )}
        </Section>
        {!!turrets.length && (
          <Section
            title="Защита периметра"
            buttons={
              <>
                <Button
                  icon="power-off"
                  disabled={!has_access}
                  onClick={() => act('turrets_power', { power: 'on' })}
                >
                  Включить все
                </Button>
                <Button
                  icon="times"
                  disabled={!has_access}
                  onClick={() => act('turrets_power', { power: 'off' })}
                >
                  Выключить все
                </Button>
              </>
            }
          >
            <Box mb={1}>Подключено турелей: {turrets.length}</Box>
            <Table>
              <Table.Row header>
                <Table.Cell>Турель</Table.Cell>
                <Table.Cell>Состояние</Table.Cell>
                <Table.Cell>Статус</Table.Cell>
                <Table.Cell>Направление</Table.Cell>
                <Table.Cell>Расстояние</Table.Cell>
                <Table.Cell />
              </Table.Row>
              {turrets.map((turret) => (
                <Table.Row key={turret.ref}>
                  <Table.Cell>{turret.name}</Table.Cell>
                  <Table.Cell>{turret.integrity}%</Table.Cell>
                  <Table.Cell color={TURRET_STATUSES[turret.status].color}>
                    {TURRET_STATUSES[turret.status].label}
                  </Table.Cell>
                  <Table.Cell>{turret.direction}</Table.Cell>
                  <Table.Cell>{turret.distance} м</Table.Cell>
                  <Table.Cell collapsing>
                    <Button
                      icon="power-off"
                      selected={!!turret.on}
                      disabled={!has_access}
                      onClick={() =>
                        act('single_turret_power', { ref: turret.ref })
                      }
                    >
                      {turret.on ? 'Выключить' : 'Включить'}
                    </Button>
                  </Table.Cell>
                </Table.Row>
              ))}
            </Table>
          </Section>
        )}
      </Window.Content>
    </Window>
  );
};
