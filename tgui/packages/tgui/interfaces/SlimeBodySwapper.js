import { useBackend } from '../backend';
import { Box, Button, LabeledList, Section, Stack } from '../components';
import { Window } from '../layouts';

const statusMap = {
  'Dead': { label: 'Мёртвое', color: 'bad' },
  'Unconscious': { label: 'Без сознания', color: 'average' },
  'Barely Conscious': { label: 'На грани сознания', color: 'average' },
  'Conscious': { label: 'В сознании', color: 'good' },
};

const occupiedMap = {
  owner: 'Вы здесь',
  stranger: 'Занято',
  available: 'Перейти',
};

const BodyEntry = ({ body, swapFunc }) => {
  const status = statusMap[body.status];
  return (
    <Section>
      <Stack align="center" mb={0.5}>
        <Stack.Item grow minWidth={0}>
          <Box bold color={body.htmlcolor} style={{ overflowWrap: 'anywhere' }}>
            {body.name}
          </Box>
        </Stack.Item>
        <Stack.Item>
          <Button
            content={occupiedMap[body.occupied]}
            selected={body.occupied === 'owner'}
            disabled={!body.swappable}
            color={body.occupied === 'stranger' && 'bad'}
            onClick={swapFunc}
          />
        </Stack.Item>
      </Stack>
      <LabeledList>
        <LabeledList.Item label="Состояние" color={status?.color}>
          {status?.label || 'Неизвестно'}
        </LabeledList.Item>
        <LabeledList.Item label="Желе">{body.exoticblood}</LabeledList.Item>
        <LabeledList.Item label="Место">
          <Box style={{ overflowWrap: 'anywhere' }}>{body.area}</Box>
        </LabeledList.Item>
      </LabeledList>
    </Section>
  );
};

export const SlimeBodySwapper = () => {
  const { act, data } = useBackend();
  const { bodies = [] } = data;
  return (
    <Window width={400} height={400}>
      <Window.Content scrollable>
        {bodies.map((body) => (
          <BodyEntry
            key={body.ref}
            body={body}
            swapFunc={() => act('swap', { ref: body.ref })}
          />
        ))}
      </Window.Content>
    </Window>
  );
};
