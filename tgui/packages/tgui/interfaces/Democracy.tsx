import { useState } from 'react';

import { useBackend } from '../backend';
import {
  Box,
  Button,
  Divider,
  Icon,
  NoticeBox,
  ProgressBar,
  Section,
  Stack,
  Tabs,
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
  voted_index: number;
  voted_text: string | null;
  options: PollOption[];
  total_votes?: number;
  winner?: string;
  closed_at?: string;
  closed_by?: string;
  close_reason?: string;
};

type DemocracyData = {
  active: DemocracyPoll[];
  archive: DemocracyPoll[];
};

type Tab = 'active' | 'archive';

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

export const Democracy = () => {
  const { act, data } = useBackend<DemocracyData>();
  const [tab, setTab] = useState<Tab>('active');

  const active = data?.active || [];
  const archive = data?.archive || [];
  const effectiveTab: Tab = tab === 'archive' && archive.length ? 'archive' : 'active';

  return (
    <Window title="Демократия" width={880} height={680} resizable>
      <Window.Content scrollable>
        <Section
          title="Гражданские голосования"
          buttons={
            <Button
              icon="sync"
              tooltip="Обновить"
              tooltipPosition="bottom-end"
              onClick={() => act('refresh')}
            />
          }>
          <Box color="label">
            Здесь решается судьба станции. Голос можно изменить до окончания
            голосования, а итоги прошлых опросов остаются в архиве.
          </Box>
        </Section>
        <Tabs>
          <Tabs.Tab
            icon="vote-yea"
            selected={effectiveTab === 'active'}
            onClick={() => setTab('active')}>
            Активные{active.length ? ` (${active.length})` : ''}
          </Tabs.Tab>
          <Tabs.Tab
            icon="archive"
            selected={effectiveTab === 'archive'}
            onClick={() => setTab('archive')}>
            Итоги{archive.length ? ` (${archive.length})` : ''}
          </Tabs.Tab>
        </Tabs>
        {effectiveTab === 'active' ? (
          <ActivePolls polls={active} />
        ) : (
          <ArchivePolls polls={archive} />
        )}
      </Window.Content>
    </Window>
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
            color={poll.voted && !archive ? 'green' : undefined}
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
                {poll.voter_count} {pluralVotes(poll.voter_count)}
              </Stack.Item>
            </Stack>
          </Button>
        );
      })}
    </Section>
  );
};

const ActivePolls = (props: { polls: DemocracyPoll[] }) => {
  const { polls } = props;
  const [selectedId, setSelectedId] = useState<number | null>(null);

  if (!polls.length) {
    return (
      <NoticeBox info mt={1}>
        Сейчас нет активных голосований. Загляните позже или откройте архив
        итогов.
      </NoticeBox>
    );
  }

  const selected = polls.find((poll) => poll.id === selectedId) || polls[0];

  return (
    <Stack mt={1}>
      <Stack.Item width="300px">
        <PollSelector
          polls={polls}
          selectedId={selected.id}
          onSelect={setSelectedId}
        />
      </Stack.Item>
      <Stack.Item grow>
        <ActivePollView poll={selected} />
      </Stack.Item>
    </Stack>
  );
};

const ArchivePolls = (props: { polls: DemocracyPoll[] }) => {
  const { polls } = props;
  const [selectedId, setSelectedId] = useState<number | null>(null);

  if (!polls.length) {
    return (
      <NoticeBox info mt={1}>
        Архив пуст. Когда голосование завершится, его результаты появятся здесь.
      </NoticeBox>
    );
  }

  const selected = polls.find((poll) => poll.id === selectedId) || polls[0];

  return (
    <Stack mt={1}>
      <Stack.Item width="300px">
        <PollSelector
          polls={polls}
          selectedId={selected.id}
          onSelect={setSelectedId}
          archive
        />
      </Stack.Item>
      <Stack.Item grow>
        <ClosedPollView poll={selected} />
      </Stack.Item>
    </Stack>
  );
};

const PollMeta = (props: { poll: DemocracyPoll; archive?: boolean }) => {
  const { poll, archive } = props;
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
      <Stack.Item>
        <Icon name="users" mr={0.5} />
        {poll.voter_count} {pluralVotes(poll.voter_count)}
      </Stack.Item>
      {!!archive && !!poll.closed_at && (
        <Stack.Item ml={2}>
          <Icon name="flag-checkered" mr={0.5} />
          {poll.closed_at}
          {poll.closed_by ? ` · ${poll.closed_by}` : ''}
        </Stack.Item>
      )}
    </Stack>
  );
};

const ActivePollView = (props: { poll: DemocracyPoll }) => {
  const { act } = useBackend<DemocracyData>();
  const { poll } = props;

  return (
    <Section title="Голосование">
      <Box fontSize="16px" bold mb={0.5}>
        {poll.question}
      </Box>
      <PollMeta poll={poll} />
      {!!poll.voted && (
        <NoticeBox success mb={1}>
          Ваш голос: <b>{poll.voted_text}</b>. Пока голосование не завершено,
          выбор можно изменить.
        </NoticeBox>
      )}
      <Stack vertical>
        {poll.options.map((option) => (
          <Stack.Item key={option.index}>
            <Button
              fluid
              mb={0.5}
              color={option.selected ? 'green' : 'transparent'}
              onClick={() =>
                act('vote', {
                  poll: poll.id,
                  option: option.index,
                })
              }>
              <Stack align="center">
                <Stack.Item>
                  <Icon
                    name={option.selected ? 'check-circle' : 'circle'}
                    color={option.selected ? 'green' : undefined}
                  />
                </Stack.Item>
                <Stack.Item grow textAlign="left">
                  {option.text}
                </Stack.Item>
                {!!option.selected && (
                  <Stack.Item>
                    <Box bold color="green">
                      Ваш голос
                    </Box>
                  </Stack.Item>
                )}
              </Stack>
            </Button>
          </Stack.Item>
        ))}
      </Stack>
      <Divider />
      <Box color="label" fontSize="12px" mt={1}>
        <Icon name="info-circle" mr={0.5} />
        До завершения: <b>{poll.remaining}</b>
        {poll.is_rounds
          ? ` · Осталось раундов: ${poll.rounds_left} из ${poll.rounds_total}`
          : ''}
      </Box>
    </Section>
  );
};

const ClosedPollView = (props: { poll: DemocracyPoll }) => {
  const { poll } = props;
  return (
    <Section title="Результаты">
      <Box fontSize="16px" bold mb={0.5}>
        {poll.question}
      </Box>
      <PollMeta poll={poll} archive />
      {!!poll.close_reason && (
        <Box color="label" fontSize="12px" mb={1}>
          Причина завершения: {poll.close_reason}
        </Box>
      )}
      <Stack vertical>
        {poll.options.map((option) => (
          <Stack.Item key={option.index} mb={0.75}>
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
          </Stack.Item>
        ))}
      </Stack>
      <Divider />
      <Box mt={1}>
        Всего голосов: <b>{poll.total_votes ?? 0}</b>. Победитель:{' '}
        <Box inline bold color="good">
          {poll.winner || 'нет голосов'}
        </Box>
      </Box>
    </Section>
  );
};
