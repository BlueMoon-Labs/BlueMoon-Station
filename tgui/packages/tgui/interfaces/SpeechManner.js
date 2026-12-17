import { useBackend } from '../backend';
import { Box, Button, Section, Stack } from '../components';
import { Window } from '../layouts';

const MANNER_BUTTON_STYLE = {
  whiteSpace: 'normal',
  lineHeight: '1.35',
  padding: '4px 6px',
  marginBottom: '3px',
};

export const SpeechManner = (props) => {
  const { act, data } = useBackend();
  const { manners = [], groups = [], selected, distort, once } = data;
  const current = manners.find((manner) => manner.id === selected);
  return (
    <Window title="Манера речи" width={430} height={640}>
      <Window.Content scrollable>
        <Section>
          <Stack align="center">
            <Stack.Item grow>
              <Box color="label">
                {once ? 'Следующую реплику вы скажете' : 'Сейчас вы говорите'}
              </Box>
              <Box bold fontSize={1.25}>
                {current ? current.name : 'Как обычно'}
              </Box>
              {current && isSilent(current, distort) && (
                <Box color="average">{SILENT_NOTE}</Box>
              )}
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="comment"
                selected={!current}
                onClick={() => act('clear')}
              >
                Обычная речь
              </Button>
            </Stack.Item>
          </Stack>
          <Stack mt={1}>
            <Stack.Item grow basis={0}>
              <Button.Checkbox
                fluid
                checked={!!distort}
                tooltip="Слова меняются так же, как при настоящем состоянии. Манерам без искажения это не мешает."
                onClick={() => act('toggle_distort')}
              >
                Искажать слова
              </Button.Checkbox>
            </Stack.Item>
            <Stack.Item grow basis={0}>
              <Button.Checkbox
                fluid
                checked={!!once}
                tooltip="После первой сказанной реплики манера снимется сама."
                onClick={() => act('toggle_once')}
              >
                Только следующая реплика
              </Button.Checkbox>
            </Stack.Item>
          </Stack>
          <Box mt={1} color="label">
            Добавьте манеру через «+» на панели эмоций или назначьте клавишу
            в настройках «Горячие клавиши → Манера речи». Повторное нажатие
            вернёт обычную речь.
          </Box>
        </Section>
        {groups.map((group) => (
          <Section key={group} title={group}>
            {manners
              .filter((manner) => manner.group === group)
              .map((manner) => (
                <MannerButton
                  key={manner.id}
                  manner={manner}
                  selected={manner.id === selected}
                  distort={!!distort}
                />
              ))}
          </Section>
        ))}
        <Box color="label" italic mb={1}>
          Жестами слова не искажаются. В жестах видно настроение, дрожь,
          опьянение, сонливость и боль, а голос и дыхание - нет.
        </Box>
      </Window.Content>
    </Window>
  );
};

const SILENT_NOTE = 'Без «Искажать слова» эту манеру не слышно.';

/** Манера только искажает слова, а искажение выключено - в речи её не видно. */
const isSilent = (manner, distort) =>
  !!manner.has_filter && !manner.has_spans && !distort;

const MannerButton = (props) => {
  const { act } = useBackend();
  const { manner, selected, distort } = props;
  const showExample = !!manner.has_filter && distort;
  return (
    <Button
      fluid
      selected={selected}
      style={MANNER_BUTTON_STYLE}
      onClick={() => act('select', { id: manner.id })}
    >
      <Box bold>{manner.name}</Box>
      <Box opacity={0.8}>{manner.desc}</Box>
      {showExample && (
        <Box mt={0.5} italic opacity={0.9}>
          <Box opacity={0.6}>«{manner.example}»</Box>
          <Box>«{manner.example_distorted}»</Box>
        </Box>
      )}
      {isSilent(manner, distort) && (
        <Box mt={0.5} italic opacity={0.9}>
          {SILENT_NOTE}
        </Box>
      )}
    </Button>
  );
};
