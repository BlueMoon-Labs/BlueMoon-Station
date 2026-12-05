import { useState } from 'react';

import { useBackend } from '../backend';
import {
  Box,
  Button,
  Divider,
  Icon,
  Input,
  NoticeBox,
  NumberInput,
  ProgressBar,
  Section,
  Stack,
  Tabs,
  TextArea,
} from '../components';
import { Window } from '../layouts';

type PollOption = {
  index: number;
  text: string;
  selected: boolean;
  votes?: number;
  percent?: number;
  leader?: boolean;
};

type DemocracyPoll = {
  id: number;
  question: string;
  creator: string;
  created: string;
  duration: string;
  remaining: string;
  status: string;
  voter_count: number;
  is_rounds: boolean;
  rounds_total: number;
  rounds_completed: number;
  rounds_left: number;
  voted: boolean;
  voted_text: string | null;
  options: PollOption[];
  total_votes?: number;
  winner?: string;
  closed_at?: string;
  closed_by?: string;
  close_reason?: string;
};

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

const pluralVotes = (count: number) => {
  const mod10 = count % 10;
  const mod100 = count % 100;
  if (mod10 === 1 && mod100 !== 11) {
    return 'голос';
  }
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 10 || mod100 >= 20)) {
    return 'голоса';
  }
  return 'голосов';
};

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
            Активные голосования автоматически показываются игрокам при входе.
          </Box>
          {!!data.message && (
            <Stack align="center" mt={1}>
              <Stack.Item grow>
                <NoticeBox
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
        <Box display={tab === 'active' ? 'block' : 'none'}>
          <ActiveTab polls={active} />
        </Box>
        <Box display={tab === 'archive' ? 'block' : 'none'}>
          <ArchiveTab polls={archive} />
        </Box>
        {!!limits && (
          <Box display={tab === 'create' ? 'block' : 'none'}>
            <CreateTab limits={limits} />
          </Box>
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
      <Stack.Item mr={2}>
        <Icon name="users" mr={0.5} />
        {poll.voter_count} {pluralVotes(poll.voter_count)}
      </Stack.Item>
      {poll.is_rounds && (
        <Stack.Item>
          <Icon name="redo" mr={0.5} />
          Раунды: {poll.rounds_completed} / {poll.rounds_total}
        </Stack.Item>
      )}
    </Stack>
  );
};

const ResultBars = (props: { poll: DemocracyPoll }) => {
  const { poll } = props;
  return (
    <>
      {poll.options.map((option) => (
        <Box key={option.index} mb={0.75}>
          <Stack align="center" mb={0.25}>
            <Stack.Item grow>
              <Box bold={!!option.leader} color={option.leader ? 'good' : undefined}>
                {option.leader ? <Icon name="trophy" mr={0.5} /> : null}
                {option.text}
              </Box>
            </Stack.Item>
            <Stack.Item>
              <Box color={option.leader ? 'good' : 'label'} bold={!!option.leader}>
                {option.votes ?? 0} · {option.percent ?? 0}%
              </Box>
            </Stack.Item>
          </Stack>
          <ProgressBar
            value={(option.percent ?? 0) / 100}
            color={option.leader ? 'good' : 'average'}
          />
        </Box>
      ))}
      <Divider />
      <Box mt={1}>
        Всего голосов: <b>{poll.total_votes ?? 0}</b>. Победитель:{' '}
        <Box inline bold color="good">
          {poll.winner || 'нет голосов'}
        </Box>
      </Box>
    </>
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
            <Box bold color={selected ? 'white' : 'label'} mb={0.25}>
              {poll.question}
            </Box>
            <Stack align="center" color="label" fontSize="11px">
              <Stack.Item>
                <Icon name={archive ? 'flag-checkered' : 'hourglass-half'} mr={0.5} />
                {poll.remaining}
              </Stack.Item>
              <Stack.Item>
                <Icon name="users" mr={0.5} />
                {poll.voter_count}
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
    <Stack mt={1}>
      <Stack.Item width="320px">
        <PollSelector
          polls={polls}
          selectedId={selected.id}
          onSelect={setSelectedId}
        />
      </Stack.Item>
      <Stack.Item grow>
        <Section
          title="Активное голосование"
          buttons={
            <Button.Confirm
              color="bad"
              icon="stop"
              content="Завершить"
              confirmContent="Завершить голосование досрочно?"
              onClick={() => act('close', { poll: selected.id })}
            />
          }>
          <Box fontSize="16px" bold mb={0.5}>
            {selected.question}
          </Box>
          <PollMeta poll={selected} />
          <ResultBars poll={selected} />
        </Section>
      </Stack.Item>
    </Stack>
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
    <Stack mt={1}>
      <Stack.Item width="320px">
        <PollSelector
          polls={polls}
          selectedId={selected.id}
          onSelect={setSelectedId}
          archive
        />
      </Stack.Item>
      <Stack.Item grow>
        <Section
          title="Результаты"
          buttons={
            <Button.Confirm
              color="bad"
              icon="trash"
              content="Удалить"
              confirmContent="Удалить результаты безвозвратно?"
              onClick={() => act('delete', { poll: selected.id })}
            />
          }>
          <Box fontSize="16px" bold mb={0.5}>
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
          <ResultBars poll={selected} />
        </Section>
      </Stack.Item>
    </Stack>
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
