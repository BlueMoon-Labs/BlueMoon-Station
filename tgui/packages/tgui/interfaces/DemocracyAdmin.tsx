import { useState } from 'react';

import { useBackend } from '../backend';
import {
  Box,
  Button,
  Icon,
  Input,
  NoticeBox,
  NumberInput,
  Section,
  Stack,
  Tabs,
  TextArea,
} from '../components';
import { Window } from '../layouts';
import { type DemocracyPoll, DemocracyPollResults, pluralVotes } from './common/DemocracyPoll';

type Limits = {
  min_options: number;
  max_options: number;
  max_question_length: number;
  max_option_length: number;
  max_rounds: number;
  max_realtime_hours: number;
};

type AdminData = {
  active: DemocracyPoll[];
  archive: DemocracyPoll[];
  limits: Limits;
  message: string;
  message_type: string;
};

type Tab = 'active' | 'archive' | 'create';

const pluralRounds = (count: number) => {
  const mod10 = count % 10;
  const mod100 = count % 100;
  if (mod10 === 1 && mod100 !== 11) {
    return 'раунд';
  }
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 10 || mod100 >= 20)) {
    return 'раунда';
  }
  return 'раундов';
};

const pluralHours = (count: number) => {
  const mod10 = count % 10;
  const mod100 = count % 100;
  if (mod10 === 1 && mod100 !== 11) {
    return 'час';
  }
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 10 || mod100 >= 20)) {
    return 'часа';
  }
  return 'часов';
};

const pluralDays = (count: number) => {
  const mod10 = count % 10;
  const mod100 = count % 100;
  if (mod10 === 1 && mod100 !== 11) {
    return 'день';
  }
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 10 || mod100 >= 20)) {
    return 'дня';
  }
  return 'дней';
};

export const DemocracyAdmin = () => {
  const { act, data } = useBackend<AdminData>();
  const [tab, setTab] = useState<Tab>('active');

  const active = data?.active || [];
  const archive = data?.archive || [];
  const limits = data?.limits;

  return (
    <Window
      title="Демократия — панель управления"
      width={1000}
      height={760}
      theme="admin"
      resizable>
      <Window.Content scrollable>
        <Section
          title="Панель демократии"
          buttons={
            <Button
              icon="sync"
              tooltip="Обновить данные"
              tooltipPosition="bottom-end"
              onClick={() => act('refresh')}
            />
          }>
          <Box color="label">
            Запускайте опросы для экипажа, следите за явкой и результатами.
            Активные голосования автоматически показываются игрокам один раз за раунд.
          </Box>
          {!!data.message && (
            <Stack align="center" mt={1}>
              <Stack.Item grow>
                <NoticeBox
                  className="Democracy__text"
                  mb={0}
                  color={
                    data.message_type === 'bad'
                      ? 'bad'
                      : data.message_type === 'good'
                        ? 'good'
                        : 'blue'
                  }>
                  {data.message}
                </NoticeBox>
              </Stack.Item>
              <Stack.Item>
                <Button
                  icon="times"
                  tooltip="Скрыть сообщение"
                  onClick={() => act('clear_message')}
                />
              </Stack.Item>
            </Stack>
          )}
        </Section>
        <Tabs>
          <Tabs.Tab
            icon="vote-yea"
            selected={tab === 'active'}
            onClick={() => setTab('active')}>
            Активные{active.length ? ` (${active.length})` : ''}
          </Tabs.Tab>
          <Tabs.Tab
            icon="archive"
            selected={tab === 'archive'}
            onClick={() => setTab('archive')}>
            Архив{archive.length ? ` (${archive.length})` : ''}
          </Tabs.Tab>
          <Tabs.Tab
            icon="plus"
            selected={tab === 'create'}
            onClick={() => setTab('create')}>
            Создать
          </Tabs.Tab>
        </Tabs>
        <div hidden={tab !== 'active'}>
          <ActiveTab polls={active} />
        </div>
        <div hidden={tab !== 'archive'}>
          <ArchiveTab polls={archive} />
        </div>
        {!!limits && (
          <div hidden={tab !== 'create'}>
            <CreateTab limits={limits} />
          </div>
        )}
      </Window.Content>
    </Window>
  );
};

const PollMeta = (props: { poll: DemocracyPoll }) => {
  const { poll } = props;
  return (
    <Stack wrap color="label" fontSize="12px" mb={1}>
      <Stack.Item mr={2}>
        <Icon name="user" mr={0.5} />
        {poll.creator || 'Неизвестно'}
      </Stack.Item>
      <Stack.Item mr={2}>
        <Icon name="calendar-alt" mr={0.5} />
        {poll.created}
      </Stack.Item>
      <Stack.Item mr={2}>
        <Icon name="hourglass-half" mr={0.5} />
        {poll.duration}
      </Stack.Item>
      {!!poll.is_rounds && (
        <Stack.Item>
          <Icon name="redo" mr={0.5} />
          Раунды: {poll.rounds_completed} / {poll.rounds_total}
        </Stack.Item>
      )}
    </Stack>
  );
};

const PollSelector = (props: {
  polls: DemocracyPoll[];
  selectedId: number | null;
  onSelect: (id: number) => void;
  archive?: boolean;
}) => {
  const { polls, selectedId, onSelect, archive } = props;
  return (
    <Section title={archive ? 'Завершённые' : 'Активные голосования'}>
      {polls.map((poll) => {
        const selected = poll.id === selectedId;
        return (
          <Button
            key={poll.id}
            fluid
            mb={0.75}
            selected={selected}
            textAlign="left"
            onClick={() => onSelect(poll.id)}>
            <Box className="Democracy__text" bold color={selected ? 'white' : 'label'} mb={0.25}>
              {poll.question}
            </Box>
            <Stack align="center" wrap color="label" fontSize="11px">
              <Stack.Item>
                <Icon name={archive ? 'flag-checkered' : 'hourglass-half'} mr={0.5} />
                {poll.remaining}
              </Stack.Item>
              <Stack.Item>
                <Icon name="users" mr={0.5} />
                {poll.voter_count} {pluralVotes(poll.voter_count)}
              </Stack.Item>
            </Stack>
          </Button>
        );
      })}
    </Section>
  );
};

const ActiveTab = (props: { polls: DemocracyPoll[] }) => {
  const { act } = useBackend<AdminData>();
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const { polls } = props;

  if (!polls.length) {
    return (
      <NoticeBox info mt={1}>
        Активных голосований нет. Откройте вкладку «Создать», чтобы запустить
        первое.
      </NoticeBox>
    );
  }

  const selected = polls.find((poll) => poll.id === selectedId) || polls[0];

  return (
    <div className="Democracy__poll-layout">
      <PollSelector
        polls={polls}
        selectedId={selected.id}
        onSelect={setSelectedId}
      />
      <Section
        title="Активное голосование"
        buttons={
          <Button.Confirm
            key={selected.id}
            color="bad"
            icon="stop"
            content="Завершить"
            confirmContent="Завершить досрочно?"
            onClick={() => act('close', { poll: selected.id })}
          />
        }>
        <Box className="Democracy__text" fontSize="16px" bold mb={0.5}>
          {selected.question}
        </Box>
        <PollMeta poll={selected} />
        <Box color="label" mb={1}>
          До завершения: <b>{selected.remaining}</b>
        </Box>
        <DemocracyPollResults poll={selected} />
      </Section>
    </div>
  );
};

const ArchiveTab = (props: { polls: DemocracyPoll[] }) => {
  const { act } = useBackend<AdminData>();
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const { polls } = props;

  if (!polls.length) {
    return (
      <NoticeBox info mt={1}>
        Архив пуст. Завершённые голосования будут появляться здесь вместе с
        результатами.
      </NoticeBox>
    );
  }

  const selected = polls.find((poll) => poll.id === selectedId) || polls[0];

  return (
    <div className="Democracy__poll-layout">
      <PollSelector
        polls={polls}
        selectedId={selected.id}
        onSelect={setSelectedId}
        archive
      />
      <Section
        title="Результаты"
        buttons={
          <Button.Confirm
            key={selected.id}
            color="bad"
            icon="trash"
            content="Удалить"
            confirmContent="Удалить безвозвратно?"
            onClick={() => act('delete', { poll: selected.id })}
          />
        }>
        <Box className="Democracy__text" fontSize="16px" bold mb={0.5}>
          {selected.question}
        </Box>
        <PollMeta poll={selected} />
        {!!selected.closed_at && (
          <Box color="label" fontSize="12px" mb={1}>
            Завершено: {selected.closed_at}
            {selected.closed_by ? ` · ${selected.closed_by}` : ''}
            {selected.close_reason ? ` · ${selected.close_reason}` : ''}
          </Box>
        )}
        <DemocracyPollResults poll={selected} />
      </Section>
    </div>
  );
};

const CreateTab = (props: { limits: Limits }) => {
  const { act } = useBackend<AdminData>();
  const { limits } = props;

  const [question, setQuestion] = useState('');
  const [options, setOptions] = useState(['', '']);
  const [durationType, setDurationType] = useState<'rounds' | 'realtime'>(
    'rounds',
  );
  const [amount, setAmount] = useState(1);
  const [unit, setUnit] = useState<'hours' | 'days'>('hours');

  const cleanOptions = options
    .map((option) => option.trim())
    .filter((option) => option.length > 0);
  const maxAmount =
    durationType === 'rounds'
      ? limits.max_rounds
      : unit === 'days'
        ? Math.floor(limits.max_realtime_hours / 24)
        : limits.max_realtime_hours;
  const canCreate =
    question.trim().length > 0 &&
    question.trim().length <= limits.max_question_length &&
    cleanOptions.length >= limits.min_options &&
    cleanOptions.length <= limits.max_options &&
    amount > 0;

  const updateOption = (index: number, value: string) => {
    setOptions(options.map((option, i) => (i === index ? value : option)));
  };

  const addOption = () => {
    if (options.length < limits.max_options) {
      setOptions([...options, '']);
    }
  };

  const removeOption = (index: number) => {
    if (options.length > limits.min_options) {
      setOptions(options.filter((_, i) => i !== index));
    }
  };

  const switchDurationType = (type: 'rounds' | 'realtime') => {
    setDurationType(type);
    setAmount(1);
  };

  const durationPreview =
    durationType === 'rounds'
      ? `${amount} ${pluralRounds(amount)}`
      : unit === 'days'
        ? `${amount} ${pluralDays(amount)}`
        : `${amount} ${pluralHours(amount)}`;

  return (
    <Section title="Новое голосование" mt={1}>
      <Stack vertical>
        <Stack.Item>
          <Box bold mb={0.5}>
            Вопрос
          </Box>
          <TextArea
            fluid
            height="70px"
            maxLength={limits.max_question_length}
            placeholder="Что вы хотите спросить у экипажа?"
            value={question}
            onInput={(_, value) => setQuestion(value)}
          />
          <Box color="label" fontSize="11px" mt={0.25}>
            {question.length} / {limits.max_question_length}
          </Box>
        </Stack.Item>

        <Stack.Item>
          <Box bold mb={0.5}>
            Варианты ответа
          </Box>
          <Stack vertical>
            {options.map((option, index) => (
              <Stack.Item key={index}>
                <Stack align="center">
                  <Stack.Item width="26px">
                    <Box color="label">{index + 1}.</Box>
                  </Stack.Item>
                  <Stack.Item grow>
                    <Input
                      fluid
                      maxLength={limits.max_option_length}
                      placeholder={`Вариант ${index + 1}`}
                      value={option}
                      onChange={(_, value) => updateOption(index, value)}
                    />
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      color="bad"
                      icon="times"
                      disabled={options.length <= limits.min_options}
                      tooltip="Удалить вариант"
                      onClick={() => removeOption(index)}
                    />
                  </Stack.Item>
                </Stack>
              </Stack.Item>
            ))}
          </Stack>
          <Button
            icon="plus"
            mt={0.5}
            disabled={options.length >= limits.max_options}
            onClick={addOption}>
            Добавить вариант
          </Button>
        </Stack.Item>

        <Stack.Item>
          <Box bold mb={0.5}>
            Длительность
          </Box>
          <Stack align="center" wrap>
            <Stack.Item>
              <Button
                selected={durationType === 'rounds'}
                icon="redo"
                onClick={() => switchDurationType('rounds')}>
                Раунды
              </Button>
            </Stack.Item>
            <Stack.Item>
              <Button
                selected={durationType === 'realtime'}
                icon="clock"
                onClick={() => switchDurationType('realtime')}>
                Реальное время
              </Button>
            </Stack.Item>
            <Stack.Item ml={1}>
              <NumberInput
                value={amount}
                minValue={1}
                maxValue={maxAmount}
                step={1}
                width="90px"
                onChange={(_, value) => setAmount(value)}
              />
            </Stack.Item>
            {durationType === 'realtime' && (
              <Stack.Item>
                <Button
                  selected={unit === 'hours'}
                  onClick={() => {
                    setUnit('hours');
                    setAmount(Math.min(amount, limits.max_realtime_hours));
                  }}>
                  часы
                </Button>
                <Button
                  selected={unit === 'days'}
                  onClick={() => {
                    setUnit('days');
                    setAmount(
                      Math.min(
                        amount,
                        Math.floor(limits.max_realtime_hours / 24),
                      ),
                    );
                  }}>
                  дни
                </Button>
              </Stack.Item>
            )}
          </Stack>
          <Box color="label" mt={0.5}>
            Голосование будет активно {durationPreview}. После завершения
            результаты автоматически попадут в архив.
          </Box>
          {durationType === 'rounds' && (
            <Box color="label" fontSize="11px" mt={0.25}>
              Раунды считаются по окончаниям раундов, начиная с ближайшего.
            </Box>
          )}
        </Stack.Item>

        <Stack.Item>
          <Button.Confirm
            fluid
            color="good"
            icon="bullhorn"
            content="Запустить голосование"
            confirmContent="Опубликовать голосование для всех игроков?"
            disabled={!canCreate}
            onClick={() =>
              act('create', {
                question,
                options: cleanOptions,
                duration_type: durationType,
                amount,
                unit,
              })
            }
          />
        </Stack.Item>
      </Stack>
    </Section>
  );
};
