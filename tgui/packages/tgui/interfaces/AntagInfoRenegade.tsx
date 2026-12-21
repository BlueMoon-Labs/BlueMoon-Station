import { BooleanLike } from 'common/react';

import { useBackend } from '../backend';
import { BlockQuote, Box, Section, Stack } from '../components';
import { Window } from '../layouts';

type Objective = {
  count: number;
  name: string;
  explanation: string;
  complete?: BooleanLike;
};

type Info = {
  intro: string;
  allies: string;
  goal: string;
  has_uplink: BooleanLike;
  uplink_intro?: string;
  reputation?: number;
  reputation_name?: string;
  reputation_goal: number;
  completed_directive_count?: number;
  objectives: Objective[];
};

const ObjectiveList = () => {
  const { data } = useBackend<Info>();

  return (
    <Stack vertical>
      <Stack.Item bold>
        Текущие задачи
      </Stack.Item>
      <Stack.Item>
        {!data.objectives?.length ? (
          'Задачи ещё не получены.'
        ) : (
          data.objectives.map((objective) => (
            <Box key={objective.count} mb={1}>
              <Box color={objective.complete ? 'good' : 'label'}>
                {objective.complete ? '✓' : '○'} Задача №{objective.count}
              </Box>
              {objective.explanation}
            </Box>
          ))
        )}
      </Stack.Item>
    </Stack>
  );
};

const IntroductionSection = () => {
  const { data } = useBackend<Info>();

  return (
    <Section fill title="Вводная сводка" scrollable>
      <Stack vertical fill>
        <Stack.Item fontSize="20px" bold>
          {data.intro}
        </Stack.Item>
        <Stack.Item>
          <BlockQuote>
            Вы работаете скрытно. Не раскрывайте связь с InteQ без необходимости,
            выполняйте контракты и используйте аплинк для контроля операции.
          </BlockQuote>
        </Stack.Item>
        <Stack.Item grow>
          <ObjectiveList />
        </Stack.Item>
      </Stack>
    </Section>
  );
};

const EmployerSection = () => {
  const { data } = useBackend<Info>();

  return (
    <Section fill title="InteQ" scrollable>
      <Stack vertical fill>
        <Stack.Item>
          <Box bold color="good">
            Лояльность
          </Box>
          <BlockQuote>{data.allies}</BlockQuote>
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item>
          <Box bold color="average">
            Приказ командования
          </Box>
          <BlockQuote>{data.goal}</BlockQuote>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

const ReputationSection = () => {
  const { data } = useBackend<Info>();
  const reputation = data.reputation || 0;
  const goal = data.reputation_goal || 1500;
  const progress = Math.min(100, Math.round((reputation / goal) * 100));

  return (
    <Section title="Репутация операции">
      <Stack vertical>
        <Stack.Item>
          <Box inline bold>
            {reputation} / {goal}
          </Box>{' '}
          · {data.reputation_name || 'Изгой'}
        </Stack.Item>
        <Stack.Item>
          <Box
            height="8px"
            backgroundColor="rgba(40, 80, 40, 0.8)"
            style={{ borderRadius: '3px', overflow: 'hidden' }}>
            <Box
              height="100%"
              width={`${progress}%`}
              backgroundColor="#87ce87"
              style={{ transition: 'width 200ms ease' }} />
          </Box>
        </Stack.Item>
        <Stack.Item color="label">
          Завершено контрактов: {data.completed_directive_count || 0}
        </Stack.Item>
      </Stack>
    </Section>
  );
};

const UplinkSection = () => {
  const { data } = useBackend<Info>();

  return (
    <Section title="Аплинк ренегата">
      {data.has_uplink ? (
        <BlockQuote>{data.uplink_intro}</BlockQuote>
      ) : (
        <Box color="bad">
          Аплинк не обнаружен. Обратитесь к командованию InteQ.
        </Box>
      )}
    </Section>
  );
};

export const AntagInfoRenegade = () => (
  <Window width={760} height={650} theme="inteq">
    <Window.Content>
      <Stack vertical fill>
        <Stack.Item grow>
          <Stack fill>
            <Stack.Item width="68%">
              <IntroductionSection />
            </Stack.Item>
            <Stack.Item width="32%">
              <EmployerSection />
            </Stack.Item>
          </Stack>
        </Stack.Item>
        <Stack.Item>
          <ReputationSection />
        </Stack.Item>
        <Stack.Item>
          <UplinkSection />
        </Stack.Item>
      </Stack>
    </Window.Content>
  </Window>
);
