import './AccessController.scss';

import { BooleanLike } from 'common/react';

import { useBackend } from '../backend';
import { Box, Button, Icon, NoticeBox, Section, Stack } from '../components';
import { Window } from '../layouts';

type DoorState = boolean | number | null;

type AccessControllerData = {
  exterior_open: DoorState;
  interior_open: DoorState;
  busy: BooleanLike;
  initializing: BooleanLike;
  has_access: BooleanLike;
};

export const AccessController = () => {
  const { data } = useBackend<AccessControllerData>();
  const { exterior_open, interior_open, busy, initializing, has_access } = data;
  const noDoors = exterior_open === null && interior_open === null;
  const disabled = !!busy || !!initializing || !has_access;

  return (
    <Window width={480} height={340}>
      <Window.Content scrollable>
        <Section title="Управление шлюзом">
          <Stack align="center">
            <Stack.Item>
              <Icon
                name={busy || initializing ? 'spinner' : 'shield-alt'}
                spin={!!busy || !!initializing}
                size={2}
                color={noDoors ? 'bad' : 'blue'} />
            </Stack.Item>
            <Stack.Item grow>
              <Box bold>
                {noDoors ? 'Нет подключённых дверей'
                  : initializing ? 'Инициализация контроллера'
                    : busy ? 'Выполняется операция'
                      : 'Контроллер готов к работе'}
              </Box>
              <Box color="label" mt={0.5}>
                {busy || initializing
                  ? 'Дождитесь завершения операции.'
                  : 'Открытие дверей с блокировкой противоположной стороны.'}
              </Box>
            </Stack.Item>
          </Stack>
        </Section>
        {!has_access && (
          <NoticeBox danger>
            Доступ запрещён. Требуется соответствующий допуск на ID-карте.
          </NoticeBox>
        )}
        {!!exterior_open && !!interior_open && (
          <NoticeBox danger>
            Обе двери открыты! Закройте одну из них для изоляции шлюза.
          </NoticeBox>
        )}
        <div className="AccessController__doors">
          <DoorControl
            side="exterior"
            title="Внешняя дверь"
            open={exterior_open}
            oppositeOpen={interior_open}
            disabled={disabled} />
          <DoorControl
            side="interior"
            title="Внутренняя дверь"
            open={interior_open}
            oppositeOpen={exterior_open}
            disabled={disabled} />
        </div>
      </Window.Content>
    </Window>
  );
};

type DoorControlProps = {
  side: 'exterior' | 'interior';
  title: string;
  open: DoorState;
  oppositeOpen: DoorState;
  disabled: boolean;
};

const DoorControl = (props: DoorControlProps) => {
  const { side, title, open, oppositeOpen, disabled } = props;
  const { act } = useBackend<AccessControllerData>();
  const connected = open !== null;
  const cycle = !open && !!oppositeOpen;
  const action = open ? 'close' : cycle ? 'cycle' : 'open';
  const color = !connected ? 'label' : open ? 'average' : 'good';

  return (
    <Section title={title}>
      <Box textAlign="center" py={1.5}>
        <Icon
          name={!connected ? 'unlink' : open ? 'door-open' : 'door-closed'}
          size={3}
          color={color} />
        <Box bold mt={1} color={color}>
          {!connected ? 'Нет связи' : open ? 'Открыта' : 'Закрыта'}
        </Box>
      </Box>
      <Button
        fluid
        textAlign="center"
        py={0.5}
        icon={cycle ? 'exchange-alt' : open ? 'door-closed' : 'door-open'}
        disabled={disabled || !connected}
        tooltip={cycle ? 'Закрыть противоположную дверь и открыть эту.' : undefined}
        onClick={() => act(`${action}_${side}`)}>
        {!connected ? 'Не подключена'
          : open ? 'Закрыть'
            : cycle ? 'Переключить сюда' : 'Открыть'}
      </Button>
    </Section>
  );
};
