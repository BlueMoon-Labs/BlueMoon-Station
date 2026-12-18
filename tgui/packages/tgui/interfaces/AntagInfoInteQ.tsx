import { BooleanLike } from 'common/react';
import { multiline } from 'common/string';

import { useBackend } from '../backend';
import { BlockQuote, Box, Button, Dimmer, Section, Stack } from '../components';
import { Window } from '../layouts';

const allystyle = {
  fontWeight: 'bold',
  color: 'yellow',
};

const badstyle = {
  color: 'red',
  fontWeight: 'bold',
};

const goalstyle = {
  color: 'lightblue',
  fontWeight: 'bold',
};

export type Objective = {
  count: number;
  name: string;
  explanation: string;
  hint?: string;
  ref?: string;
  swappable?: BooleanLike;
  swap_locked?: string | null;
}

type Info = {
  phrases: string;
  responses: string;
  theme: string;
  allies: string;
  goal: string;
  intro: string;
  code: string;
  has_uplink: BooleanLike;
  show_codewords?: BooleanLike;
  uplink_intro: string;
  uplink_unlock_info: string;
  objectives: Objective[];
  economy_note?: string | null;
};

export const ObjectivePrintout = (props) => {
  const { act, data } = useBackend<Info>();
  const {
    objectives,
    economy_note,
  } = data;
  return (
    <Stack vertical>
      <Stack.Item bold>
        Текущие цели:
      </Stack.Item>
      <Stack.Item>
        {!objectives && 'Нет целей.'
        || objectives.map(objective => (
          <Stack.Item key={objective.count}>
            #{objective.count}: {objective.explanation}
            {!!objective.swappable && (
              <Button.Confirm
                ml={1}
                icon="exchange-alt"
                content="Заменить"
                confirmContent="Новое случайное, назад нельзя. Точно?"
                tooltip="Один раз за смену экономическое задание можно заменить на обычное, пока не вызван эвакуационный шаттл. Новое задание выпадет случайно, вернуть прежнее нельзя."
                onClick={() => act('swap_economy_objective', { ref: objective.ref })} />
            )}
            {!objective.swappable && !!objective.swap_locked && (
              <Button
                ml={1}
                icon="exchange-alt"
                content="Заменить"
                disabled
                tooltip={objective.swap_locked} />
            )}
            {!!objective.hint && (
              <Box color="label" fontSize="11px" ml={2}>
                Как выполнить: {objective.hint}
              </Box>
            )}
          </Stack.Item>
        )) }
      </Stack.Item>
      {!!economy_note && (
        <Stack.Item color="label" italic>
          {economy_note}
        </Stack.Item>
      )}
    </Stack>
  );
};

const IntroductionSection = (props) => {
  const { act, data } = useBackend<Info>();
  const {
    intro,
  } = data;
  return (
    <Section fill title="Вводная" scrollable>
      <Stack vertical fill>
        <Stack.Item fontSize="25px">
          {intro}
        </Stack.Item>
        <Stack.Item grow>
          <ObjectivePrintout />
        </Stack.Item>
      </Stack>
    </Section>
  );
};

const EmployerSection = (props) => {
  const { data } = useBackend<Info>();
  const {
    allies,
    goal,
  } = data;
  return (
    <Section
      fill
      title="Штаб InteQ"
      scrollable
      buttons={
        <Button
          icon="hammer"
          tooltip={multiline`
            Это дополнительные рекомендации по отыгрышу.
            Их соблюдение не обязательно.`}
          tooltipPosition="bottom-start">
          Инструкции
        </Button>
      }>
      <Stack vertical fill>
        <Stack.Item grow>
          <Stack vertical>
            <Stack.Item>
              <span style={allystyle}>
                Ваша принадлежность:<br />
              </span>
              <BlockQuote>
                {allies}
              </BlockQuote>
            </Stack.Item>
            <Stack.Divider />
            <Stack.Item>
              <span style={goalstyle}>
                Приказ штаба:<br />
              </span>
              <BlockQuote>
                {goal}
              </BlockQuote>
            </Stack.Item>
          </Stack>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

const UplinkSection = (props) => {
  const { data } = useBackend<Info>();
  const {
    has_uplink,
    uplink_intro,
    uplink_unlock_info,
    code,
  } = data;
  return (
    <Section
      title="Аплинк"
      mb={!has_uplink && -1}>
      <Stack fill>
        {!has_uplink && (
          <Dimmer>
            <Stack.Item fontSize="18px">
              Аплинк пока не найден.
            </Stack.Item>
          </Dimmer>
        ) || (
          <>
            <Stack.Item bold>
              {uplink_intro}
              <br />
              <span style={goalstyle}>{code}</span>
            </Stack.Item>
            <Stack.Divider />
            <Stack.Item mt="1%">
              <BlockQuote>
                {uplink_unlock_info}
              </BlockQuote>
            </Stack.Item>
          </>
        )}
      </Stack>
    </Section>
  );
};

const CodewordsSection = (props) => {
  const { data } = useBackend<Info>();
  const {
    phrases,
    responses,
  } = data;
  return (
    <Section title="Кодовые слова">
      <Stack fill>
        <Stack.Item grow basis={0}>
          <BlockQuote>
            В нынешней ситуации в секторе «Голубая Луна» только мы способны
            разрушить союз НТ и Синдиката. Удачи, оперативник. Адмирал Браун
            рассчитывает на вас.
            <span style={badstyle}>
            &ensp;Вы знаете кодовые фразы и сможете узнать их в разговоре.
            </span>
          </BlockQuote>
        </Stack.Item>
        <Stack.Divider mr={1} />
        <Stack.Item grow basis={0}>
          <Stack vertical>
            <Stack.Item>
              Кодовые фразы:
            </Stack.Item>
            <Stack.Item bold textColor="blue">
              {phrases}
            </Stack.Item>
            <Stack.Item>
              Ответы:
            </Stack.Item>
            <Stack.Item bold textColor="red">
              {responses}
            </Stack.Item>
          </Stack>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

export const AntagInfoInteQ = (props) => {
  const { data } = useBackend<Info>();
  const { show_codewords } = data;
  return (
    <Window
      width={620}
      height={580}
      theme="inteq">
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item grow>
            <Stack fill>
              <Stack.Item width="70%">
                <IntroductionSection />
              </Stack.Item>
              <Stack.Item width="30%">
                <EmployerSection />
              </Stack.Item>
            </Stack>
          </Stack.Item>
          <Stack.Item>
            <UplinkSection />
          </Stack.Item>
          {!!(show_codewords ?? 1) && (
            <Stack.Item>
              <CodewordsSection />
            </Stack.Item>
          )}
        </Stack>
      </Window.Content>
    </Window>
  );
};
