import { useState } from 'react';

import { useBackend } from '../backend';
import {
  BlockQuote,
  Box,
  Button,
  Dimmer,
  Icon,
  ProgressBar,
  Section,
  Stack,
  Tabs,
} from '../components';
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

type Objective = {
  count: number;
  name: string;
  explanation: string;
  complete?: number;
};

type Power = {
  name: string;
  chem: number;
};

type Stage = {
  name: string;
  biomass: number;
  chem_storage: number;
  genome: number;
  resistance: number;
  rip_chance: number;
  regen: number;
  acid_blood: boolean;
  apex: boolean;
  powers: Power[];
};

type Info = {
  panel_buttons: { id: string; name: string; selected: boolean }[];
  panel_limit: number;
  hunter_form: boolean;
  changeling_id: string;
  objectives: Objective[];
  owned_powers: string[];
  evolution_active: boolean;
  biomass: number;
  stage_index: number;
  stage_name?: string | null;
  next_biomass?: number | null;
  evolution_level: number;
  harvest_multiplier: number;
  harvest_uses: number;
  harvest_limit: number;
  chem_charges: number;
  chem_storage: number;
  genome: number;
  genome_max: number;
  dna_count: number;
  blood_state: string;
  stages: Stage[];
};

const faq = [
  {
    question: 'Как получать биомассу?',
    answer:
      'Новая ДНК даёт 20 биомассы при поглощении или 5 при уколе. С каждым уровнем награда удваивается. За уже известную ДНК биомассу не начисляют.',
  },
  {
    question: 'Как часто можно собирать ДНК?',
    answer:
      'После поглощения нужно подождать 10 минут, после укола всего 5. Они восстанавливаются независимо. Всего можно собрать 10 новых образцов ДНК.',
  },
  {
    question: 'Пример быстрого старта',
    answer:
      'Поглотите двух разных людей. Первый принесёт 20 биомассы, второй ещё 40. Этого хватит для стадии «Охотник». Чтобы превратиться, добавьте Hunter Form на вкладке «Панель».',
  },
  {
    question: 'Что дает сопротивление стадии?',
    answer:
      'Входящий урон и оглушение режутся на 25, 50 или 85 процентов. Стадии заменяют друг друга и не суммируются.',
  },
  {
    question: 'Как работает отрывание конечности?',
    answer:
      'Когда человек бьет вас оружием или голой рукой в ближнем бою, его бьющая рука может оторваться. Шанс у Хищника 45 процентов, у Апекса 100 процентов.',
  },
  {
    question: 'Что делает кислотная кровь?',
    answer:
      'Начиная со стадии Хищник каждый удар в ближнем бою обжигает атакующего вашей кровью.',
  },
  {
    question: 'Почему Апекс уязвим к огню?',
    answer:
      'Пока Апекс горит, он не лечится и не может воскреснуть из стазиса. Сначала потухните, потом используйте лечение.',
  },
  {
    question: 'Куда делся магазин способностей?',
    answer:
      'В режимах Динамик способности выдаются стадиями автоматически. Эмпориум в этих режимах только показывает информацию.',
  },
  {
    question: 'Что будет если меня поглотит другой генокрад?',
    answer:
      'Вы потеряете стадию и биомассу. Помимо награды за новую ДНК, поглотитель получит ещё 20 биомассы и полторы величины вашего запаса.',
  },
  {
    question: 'Пример пути до Апекса',
    answer:
      'Если только поглощать людей с новой ДНК, после второй жертвы вы станете Охотником, после четвёртой Хищником, после седьмой Апексом. Уколы дают меньше биомассы, но расходуют тот же запас из десяти заборов.',
  },
];

const ObjectivePrintout = (props) => {
  const { data } = useBackend<Info>();
  const { objectives } = data;
  return (
    <Stack vertical>
      <Stack.Item bold>Ваши задания:</Stack.Item>
      <Stack.Item>
        {!objectives || !objectives.length
          ? 'Заданий пока нет.'
          : objectives.map((objective) => (
              <Stack.Item key={objective.count}>
                <Box
                  color={objective.complete ? 'good' : undefined}
                  bold={!!objective.complete}>
                  {!!objective.complete && <Icon name="check" />} #
                  {objective.count}: {objective.explanation}
                </Box>
              </Stack.Item>
            ))}
      </Stack.Item>
    </Stack>
  );
};

const EvolutionSection = (props) => {
  const { data } = useBackend<Info>();
  const {
    biomass,
    blood_state,
    chem_charges,
    chem_storage,
    dna_count,
    evolution_active,
    evolution_level,
    genome,
    harvest_limit,
    harvest_uses,
    genome_max,
    next_biomass,
    stage_index,
    stage_name,
    stages,
  } = data;
  const progress =
    evolution_active && next_biomass
      ? Math.min(1, Math.max(0, biomass / next_biomass))
      : 1;
  const currentStage = stages?.[(stage_index || 1) - 1];
  return (
    <Section fill title="Эволюция" scrollable>
      {!evolution_active ? (
        <Dimmer>
          <Stack.Item fontSize="18px">
            Эволюция по стадиям отключена. Способности можно купить в
            клеточном эмпориуме.
          </Stack.Item>
        </Dimmer>
      ) : (
        <Stack vertical fill>
          <Stack.Item>
            <span style={allystyle}>
              Текущая стадия:
              <br />
            </span>
            <Box fontSize="20px" bold color="#DD66DD">
              {stage_name || currentStage?.name || 'Личинка'}
            </Box>
          </Stack.Item>
          <Stack.Item>
            <ProgressBar value={progress} color="purple">
              {next_biomass !== null && next_biomass !== undefined
                ? `Биомасса ${biomass} из ${next_biomass} до уровня ${(evolution_level || 1) + 1}`
                : 'Максимальный уровень'}
            </ProgressBar>
          </Stack.Item>
          <Stack.Item>
            <Stack vertical>
              <Stack.Item>
                Химикаты:
                <Box bold color="#DD66DD">
                  {chem_charges} из {chem_storage}
                </Box>
              </Stack.Item>
              <Stack.Item>
                Геном:
                <Box bold color="#DD66DD">
                  {genome} из {genome_max}
                </Box>
              </Stack.Item>
              <Stack.Item>
                Собранная ДНК:
                <Box bold color="#DD66DD">
                  {dna_count}
                </Box>
              </Stack.Item>
              <Stack.Item>
                Уровень эволюции:
                <Box bold color="#DD66DD">
                  {evolution_level || 1} из 10
                </Box>
              </Stack.Item>
              <Stack.Item>
                Заборы ДНК:
                <Box bold color="#DD66DD">
                  {harvest_uses || 0} из {harvest_limit || 10}
                </Box>
              </Stack.Item>
              <Stack.Item>
                Кровь:
                <Box bold>{blood_state}</Box>
              </Stack.Item>
            </Stack>
          </Stack.Item>
          <Stack.Divider />
          <Stack.Item>
            <span style={goalstyle}>
              Лестница стадий:
              <br />
            </span>
            <Stack vertical>
              {stages &&
                stages.map((stage, stagePos) => (
                  <Stack.Item key={stage.name}>
                    <Box
                      bold={stage_index === stagePos + 1}
                      color={
                        stage_index === stagePos + 1
                          ? 'yellow'
                          : stage_index > stagePos + 1
                            ? 'good'
                            : 'label'
                      }>
                      {stage.name} · {stage.biomass} биомассы
                    </Box>
                  </Stack.Item>
                ))}
            </Stack>
          </Stack.Item>
          {!!currentStage?.apex && (
            <>
              <Stack.Divider />
              <Stack.Item>
                <span style={badstyle}>
                  Пока вы горите, лечение и воскрешение заблокированы.
                </span>
              </Stack.Item>
            </>
          )}
        </Stack>
      )}
    </Section>
  );
};

const IntroductionSection = () => {
  const { data } = useBackend<Info>();
  const nextStage = data.stages[data.stage_index];
  const remaining = Math.max(0, data.harvest_limit - data.harvest_uses);
  return (
    <Section fill title={`Генокрад · ${data.changeling_id}`} scrollable>
      <Stack vertical>
        <Stack.Item>
          <Box bold fontSize="20px" color="#DD66DD">
            Чужое лицо поможет вам скрыться.
          </Box>
        </Stack.Item>
        <Stack.Item>
          Запомните должность носителя. Отвечайте на его имя, работайте в его
          отделе и заранее выберите, под чьим именем уйдёте, если вас раскроют.
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item>
          <ObjectivePrintout />
        </Stack.Item>
        <Stack.Divider />
        {data.evolution_active ? (
          <Stack.Item>
            <Box bold color="lightblue" mb={0.5}>
              {nextStage
                ? `До стадии «${nextStage.name}»: ${Math.max(0, nextStage.biomass - data.biomass)} биомассы`
                : 'Апекс · последняя стадия'}
            </Box>
            {remaining > 0 ? (
              <>
                <Box>
                  Выберите цель с новой ДНК. Осталось заборов: {remaining}.
                </Box>
                <Box>
                  Жало: +{5 * data.harvest_multiplier} биомассы · раз в 5 минут.
                </Box>
                <Box>
                  Поглощение: +{20 * data.harvest_multiplier} · раз в 10 минут.
                </Box>
              </>
            ) : (
              <Box color="warning">Лимит заборов ДНК исчерпан.</Box>
            )}
            <Box mt={0.5}>
              Каждый уровень удваивает награду. Новая стадия открывает
              способности автоматически, но о переходе узнает вся станция.
            </Box>
          </Stack.Item>
        ) : (
          <Stack.Item>
            <Box bold color="lightblue">
              Клеточный эмпориум · очки генома: {data.genome}
            </Box>
            Выберите способности под свои задачи. В этом раунде сбор ДНК
            даёт новые облики, но не повышает уровень.
          </Stack.Item>
        )}
        <Stack.Item color="label">
          Чем заметнее ваши способности, тем опаснее нагрев крови.
          Сейчас она {data.blood_state}.
        </Stack.Item>
      </Stack>
    </Section>
  );
};

const OverviewTab = (props) => (
  <Stack fill>
    <Stack.Item width="68%">
      <IntroductionSection />
    </Stack.Item>
    <Stack.Item width="32%">
      <EvolutionSection />
    </Stack.Item>
  </Stack>
);

const PerksTab = (props) => {
  const { data } = useBackend<Info>();
  const { evolution_active, owned_powers, stage_index, stages } = data;
  const owned = new Set(owned_powers || []);
  return (
    <Section fill title="Способности по стадиям" scrollable>
      <Stack vertical>
        {stages &&
          stages.map((stage, stagePos) => {
            const reached = !evolution_active || stage_index > stagePos;
            const isCurrent = evolution_active && stage_index === stagePos + 1;
            return (
              <Stack.Item key={stage.name}>
                <Stack vertical>
                  <Stack.Item>
                    <Box
                      fontSize="16px"
                      bold
                      color={isCurrent ? 'yellow' : reached ? 'good' : 'label'}>
                      {stage.name} · {stage.biomass} биомассы
                      {isCurrent ? ' · текущая стадия' : ''}
                    </Box>
                  </Stack.Item>
                  <Stack.Item color="label">
                    Химикаты до {stage.chem_storage}
                    {!!stage.resistance &&
                      `. Сопротивление урону и стану ${stage.resistance} процентов`}
                    {!!stage.genome &&
                      `. Плюс ${stage.genome} очка генома`}
                    {!!stage.rip_chance &&
                      `. Отрывание бьющей руки ${stage.rip_chance} процентов`}
                    {!!stage.regen && '. Усиленная регенерация'}
                    {!!stage.acid_blood &&
                      '. Кислотная кровь в ближнем бою'}
                    {!!stage.apex &&
                      '. Слабость к огню. Пока горит, нет лечения и воскрешения'}
                  </Stack.Item>
                  <Stack.Item>
                    <Stack vertical>
                      {stage.powers.map((power) => (
                        <Stack.Item key={power.name}>
                          <Stack>
                            <Stack.Item grow>
                              <Box
                                bold={owned.has(power.name)}
                                color={
                                  owned.has(power.name)
                                    ? '#DD66DD'
                                    : undefined
                                }>
                                <Icon
                                  name="dna"
                                  color={
                                    owned.has(power.name)
                                      ? '#DD66DD'
                                      : 'gray'
                                  }
                                />{' '}
                                {power.name}
                              </Box>
                            </Stack.Item>
                            {!!power.chem && (
                              <Stack.Item color="label">
                                <Icon name="flask" /> {power.chem}
                              </Stack.Item>
                            )}
                            <Stack.Item>
                              {owned.has(power.name) ? (
                                <Box bold color="good">
                                  Уже есть
                                </Box>
                              ) : !evolution_active ? (
                                <Box color="label">В эмпориуме</Box>
                              ) : reached ? (
                                <Box bold color="good">
                                  Открыто
                                </Box>
                              ) : (
                                <Box bold color="bad">
                                  Откроется позже
                                </Box>
                              )}
                            </Stack.Item>
                          </Stack>
                        </Stack.Item>
                      ))}
                    </Stack>
                  </Stack.Item>
                </Stack>
              </Stack.Item>
            );
          })}
      </Stack>
    </Section>
  );
};

const PanelTab = () => {
  const { act, data } = useBackend<Info>();
  const { panel_buttons, panel_limit, hunter_form } = data;
  const count = panel_buttons.filter((power) => power.selected).length;
  const full = count >= panel_limit;
  return (
    <Section
      fill
      scrollable
      title={hunter_form ? 'Панель охотника' : 'Панель генокрада'}
      buttons={<Box bold>{`${count} из ${panel_limit}`}</Box>}>
      <Box mb={1}>
        {full
          ? 'Чтобы заменить способность, уберите одну с панели и добавьте другую.'
          : 'Выберите способности, которые хотите видеть на экране.'}{' '}
        Для каждого облика выбор сохраняется отдельно до конца раунда.
      </Box>
      {panel_buttons.length === 0 && 'В этом облике нет доступных способностей.'}
      {panel_buttons.map((power) => (
        <Stack key={power.id} align="center" mb={0.5}>
          <Stack.Item width={1.5} textAlign="center">
            <Icon
              name={power.selected ? 'check-circle' : 'circle-o'}
              color={power.selected ? 'good' : 'label'}
            />
          </Stack.Item>
          <Stack.Item grow bold={!!power.selected}>
            {power.name}
          </Stack.Item>
          <Stack.Item width={9} shrink={0}>
            <Button
              fluid
              color={power.selected ? 'transparent' : undefined}
              disabled={full && !power.selected}
              icon={power.selected ? 'minus' : 'plus'}
              onClick={() => act('toggle_panel_power', { id: power.id })}>
              {power.selected ? 'Убрать' : 'Добавить'}
            </Button>
          </Stack.Item>
        </Stack>
      ))}
    </Section>
  );
};

const FaqTab = (props) => (
  <Section fill title="Вопросы и ответы" scrollable>
    <Stack vertical>
      {faq.map((entry, entryIndex) => (
        <Stack.Item key={entry.question}>
          <Stack vertical>
            <Stack.Item>
              <span style={goalstyle}>{entry.question}</span>
            </Stack.Item>
            <Stack.Item>
              <BlockQuote>{entry.answer}</BlockQuote>
            </Stack.Item>
          </Stack>
          {entryIndex < faq.length - 1 && <Stack.Divider />}
        </Stack.Item>
      ))}
    </Stack>
  </Section>
);

export const AntagInfoChangeling = (props) => {
  const [tab, setTab] = useState('overview');
  return (
    <Window width={640} height={560} theme="abductor">
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            <Tabs fluid>
              <Tabs.Tab
                icon="eye"
                selected={tab === 'overview'}
                onClick={() => setTab('overview')}>
                Обзор
              </Tabs.Tab>
              <Tabs.Tab
                icon="th-large"
                selected={tab === 'panel'}
                onClick={() => setTab('panel')}>
                Панель
              </Tabs.Tab>
              <Tabs.Tab
                icon="dna"
                selected={tab === 'perks'}
                onClick={() => setTab('perks')}>
                Перки
              </Tabs.Tab>
              <Tabs.Tab
                icon="question-circle"
                selected={tab === 'faq'}
                onClick={() => setTab('faq')}>
                FAQ
              </Tabs.Tab>
            </Tabs>
          </Stack.Item>
          <Stack.Item grow>
            {tab === 'overview' && <OverviewTab />}
            {tab === 'panel' && <PanelTab />}
            {tab === 'perks' && <PerksTab />}
            {tab === 'faq' && <FaqTab />}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
