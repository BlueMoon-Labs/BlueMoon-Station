import { Box, Divider, Icon, ProgressBar, Stack } from '../../components';

type PollOption = {
  index: number;
  text: string;
  selected: boolean;
  votes?: number;
  percent?: number;
  leader?: boolean;
};

export type DemocracyPoll = {
  id: number;
  question: string;
  creator: string;
  created: string;
  duration: string;
  remaining: string;
  status: 'active' | 'closed';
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

export const pluralVotes = (count: number) => {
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

export const DemocracyPollResults = ({ poll }: { poll: DemocracyPoll }) => {
  const total = poll.total_votes ?? 0;
  return (
    <>
      {poll.options.map((option) => {
        const votes = option.votes ?? 0;
        const percent = option.percent ?? 0;
        return (
          <Box key={option.index} mb={0.75}>
            <Stack align="center" mb={0.25}>
              <Stack.Item grow className="Democracy__text">
                <Box bold={!!option.leader} color={option.leader ? 'good' : undefined}>
                  {!!option.leader && <Icon name="trophy" mr={0.5} />}
                  {option.text}
                </Box>
              </Stack.Item>
              <Stack.Item className="Democracy__result-count" color="label">
                {votes} {pluralVotes(votes)}
              </Stack.Item>
            </Stack>
            <ProgressBar
              value={percent}
              maxValue={100}
              color={option.leader ? 'good' : 'average'}>
              {percent}%
            </ProgressBar>
          </Box>
        );
      })}
      <Divider />
      <Box mt={1} className="Democracy__text">
        Всего голосов: <b>{total}</b>
        {!!total && (
          <>
            {poll.status === 'active' ? ' · Лидер: ' : ' · Победитель: '}
            <Box inline bold color="good">{poll.winner}</Box>
          </>
        )}
      </Box>
    </>
  );
};
