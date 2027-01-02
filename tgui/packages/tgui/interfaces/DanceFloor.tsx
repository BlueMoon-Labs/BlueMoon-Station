import { useEffect, useRef, useState } from 'react';

import { useBackend } from '../backend';
import { Box, Button, Icon, Input, ProgressBar, Section, Stack } from '../components';
import { formatTime } from '../format';
import { Window } from '../layouts';

const clock = (seconds: number) => formatTime(Math.round(seconds * 10)).slice(3);
const keys = ['A', 'W', 'S', 'D'];
const arrows = ['←', '↑', '↓', '→'];
const feedback = { perfect: 'Идеально!', good: 'В такт!', miss: 'Мимо' };
type Mark = keyof typeof feedback | null;
type Data = {
  styles: Record<string, {
    group: string;
    level: number;
    description: string;
  }>;
  levels: string[];
  durations: number[];
  phase: 'menu' | 'invite' | 'waiting' | 'play' | 'results';
  music: null | {
    title: string;
    artist: string | null;
    source: string;
    distance: number;
    bpm: number;
    duration: number;
    elapsed: number;
  };
  candidates: { id: string; name: string }[];
  cooldown: number;
  partner: string | null;
  travel: boolean | 0 | 1;
  seconds: number;
  style: string;
  level: number;
  steps: string[];
  elapsed: number;
  stages: { start: number; first: number; interval: number; count: number }[];
  window: number;
  marks: Mark[];
  otherMarks: Mark[];
};

export function DanceFloor() {
  const { data, act } = useBackend<Data>();
  const { phase, music, partner, levels } = data;
  return (
    <Window title="Танцпол" width={790} height={565}>
      <Window.Content scrollable>
        <Stack vertical fill className="PersonalMusicBox DanceFloor">
          <Stack.Item>
            <Section>
              <Stack align="center" wrap>
                <Stack.Item grow minWidth={12} basis={0}>
                  <Box bold fontSize={1.2} className="DanceFloor__title">
                    <Icon name="music" /> {music?.title || 'Свой ритм'}
                  </Box>
                  <Box color="label" className="DanceFloor__title">
                    {music
                      ? [music.artist, music.source, `${music.distance} кл.`].filter(Boolean).join(' · ')
                      : 'Рядом нет играющей колонки. Можно танцевать без музыки.'}
                  </Box>
                </Stack.Item>
                {music && music.bpm > 0 && (
                  <Stack.Item color="label">{Math.round(music.bpm)} BPM</Stack.Item>
                )}
                {phase === 'play' && (
                  <Stack.Item>
                    <Button icon="stop" color="bad" onClick={() => act('leave')}>
                      Стоп
                    </Button>
                  </Stack.Item>
                )}
              </Stack>
              {music && (
                <ProgressBar mt={0.5} value={music.elapsed} maxValue={music.duration}>
                  {clock(Math.min(music.elapsed, music.duration))} / {clock(music.duration)}
                </ProgressBar>
              )}
            </Section>
          </Stack.Item>
          <Stack.Item grow minHeight={0}>
            {phase === 'menu' ? (
              <Menu />
            ) : phase === 'play' || phase === 'results' ? (
              <Round />
            ) : (
              <Section fill title="Приглашение на танец">
                <Box textAlign="center" mt={4}>
                  <Icon name="user-friends" size={3} />
                  <h2>{partner}</h2>
                  {phase === 'invite' ? 'Приглашает вас на танец' : 'Ждём ответа'}
                  <h3>{data.style} · {levels[data.level - 1]} · {data.seconds} с</h3>
                  <Box mb={1} color="yellow">
                    При общих попаданиях вы будете шагать по площадке 2×2. Эффекты пола действуют.
                  </Box>
                  {phase === 'invite' && (
                    <Button icon="play" color="good" onClick={() => act('accept')}>
                      Принять и танцевать
                    </Button>
                  )}
                  <Button icon="times" onClick={() => act('leave')}>
                    {phase === 'invite' ? 'Отказаться' : 'Отменить приглашение'}
                  </Button>
                </Box>
              </Section>
            )}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
}

function Menu() {
  const { data, act } = useBackend<Data>();
  const { styles, levels, candidates } = data;
  const names = Object.keys(styles);
  const [query, setQuery] = useState('');
  const [style, setStyle] = useState(names[0]);
  const [partner, setPartner] = useState('solo');
  const solo = partner === 'solo';
  const missing = !solo && !candidates.some((p) => p.id === partner);
  const selected = styles[style];
  const level = selected.level;
  const search = query.trim().toLowerCase();
  const filtered = names.filter((name) =>
    `${name} ${styles[name].group} ${levels[styles[name].level - 1]}`
      .toLowerCase().includes(search)
  );
  return (
    <Box className="PersonalMusicBox__panes PersonalMusicBox__panes--library-first">
      <Stack vertical fill>
        <Stack.Item>
          <Section title={`Библиотека (${names.length})`}>
            <Input
              fluid
              placeholder="Танец, жанр, сложность"
              value={query}
              onInput={(_, value) => setQuery(value)}
            />
          </Section>
        </Stack.Item>
        <Stack.Item grow minHeight={0}>
          <Section fill scrollable>
            {!filtered.length && <Box color="label">Ничего не найдено</Box>}
            {levels.map((label, index) => {
              const dances = filtered.filter((name) => styles[name].level === index + 1);
              if (!dances.length) return null;
              return (
                <Box key={label}>
                  <Box color="label" bold mb={0.5} mt={index ? 0.5 : 0}>
                    {label} ({dances.length})
                  </Box>
                  {dances.map((name) => (
                    <Button
                      key={name}
                      fluid
                      ellipsis
                      mb={0.5}
                      icon="music"
                      selected={style === name}
                      tooltip={styles[name].description}
                      onClick={() => setStyle(name)}>
                      {name}
                    </Button>
                  ))}
                </Box>
              );
            })}
          </Section>
        </Stack.Item>
      </Stack>
      <Box minWidth={0} className="PersonalMusicBox__editor">
        <Stack vertical fill>
          <Stack.Item>
            <Section
              title={style}
              buttons={<Box color="label">{selected.group}</Box>}>
              {selected.description}
            </Section>
          </Stack.Item>
          <Stack.Item>
            <Section
              title={`Сложность: ${levels[level - 1]}`}
              buttons={<Box color="label">≈ {clock(data.durations[level - 1] / 10)}</Box>}>
              <Box color="label">
                {level === 1
                  ? 'Начните с A и D. Во второй части добавятся W и S, в финале темп вырастет.'
                  : level === 2
                    ? 'WASD · Со второй части появятся двойные шаги. Нажимайте обе клавиши вместе.'
                    : 'WASD · Ускорения, случайные шаги и частые пары клавиш. Нажимайте обе вместе.'}
              </Box>
            </Section>
          </Stack.Item>
          <Stack.Item grow minHeight={6}>
            <Section fill scrollable title="Партнёр">
              <Button icon="user" selected={solo} onClick={() => setPartner('solo')}>
                Соло
              </Button>
              {candidates.map((p) => (
                <Button
                  key={p.id}
                  icon="user-friends"
                  selected={partner === p.id}
                  onClick={() => setPartner(p.id)}>
                  {p.name}
                </Button>
              ))}
              <Box color={missing ? 'bad' : 'label'} mt={0.5}>
                {missing
                  ? 'Партнёр недоступен. Выберите другого или соло.'
                  : data.cooldown > 0
                    ? `Приглашения через ${data.cooldown} с`
                    : 'Для дуэта встаньте рядом и дождитесь согласия партнёра.'}
              </Box>
            </Section>
          </Stack.Item>
          <Stack.Item>
            <Section>
              <Stack align="center" wrap>
                  <Stack.Item grow color={solo ? 'label' : 'yellow'}>
                    {solo
                      ? 'Соло · в пределах одной клетки. Нажимайте клавиши на светлой линии.'
                      : 'Дуэт · площадка 2×2. Вы будете переходить на соседние клетки.'}
                  </Stack.Item>
                <Stack.Item>
                  <Button
                    icon="play"
                    color="good"
                    disabled={missing}
                      onClick={() => act('start', { style, partner })}>
                    {solo ? 'Начать танец' : 'Пригласить на танец'}
                  </Button>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
        </Stack>
      </Box>
    </Box>
  );
}

function tally(marks: Mark[], count: number) {
  let hits = 0;
  let combo = 0;
  let best = 0;
  let perfect = 0;
  for (let i = 0; i < count; i++) {
    const mark = marks[i];
    if (mark && mark !== 'miss') {
      hits++;
      combo++;
      best = Math.max(best, combo);
      if (mark === 'perfect') perfect++;
    } else {
      combo = 0;
    }
  }
  return { hits, combo, best, perfect };
}

// Середина между соседними шагами разделяет их даже при смене темпа.
function closestStep(times: number[], time: number) {
  let lo = 0;
  let hi = times.length - 1;
  while (lo < hi) {
    const mid = Math.floor((lo + hi) / 2);
    if (time < (times[mid] + times[mid + 1]) / 2) hi = mid;
    else lo = mid + 1;
  }
  return lo;
}

function Round() {
  const { data, act } = useBackend<Data>();
  const { steps, stages, elapsed, marks, partner, otherMarks } = data;
  const done = data.phase === 'results';
  // Расписание одинаково у обоих партнёров и не меняется до конца раунда.
  const [times] = useState(() => stages.flatMap(({ start, count, interval }) =>
    Array.from({ length: count }, (_, i) => start + i * interval)
  ));
  const finalTime = times[times.length - 1];
  const [time, setTime] = useState(elapsed);
  const origin = useRef(performance.now() - elapsed * 100);
  const last = useRef({ index: -1, keys: '' });
  useEffect(() => {
    const drift = performance.now() - elapsed * 100 - origin.current;
    origin.current += Math.abs(drift) > 250 ? drift : drift * 0.2;
  }, [elapsed]);

  function press(key: string) {
    const now = (performance.now() - origin.current) / 100;
    if (now < -times[1] / 2 || now > finalTime + data.window) return;
    const index = closestStep(times, now);
    if (index < last.current.index) return;
    if (index !== last.current.index) last.current = { index, keys: '' };
    if (last.current.keys.includes(key) || last.current.keys.length >= steps[index].length) return;
    last.current.keys += key;
    act('step', { index: index + 1, key });
  }

  useEffect(() => {
    if (done) return;
    const timer = setInterval(() => setTime((performance.now() - origin.current) / 100), 25);
    function handle(event: KeyboardEvent) {
      const key = event.code.slice(3);
      if (!event.code.startsWith('Key') || !keys.includes(key)) return;
      event.preventDefault();
      event.stopPropagation();
      if (event.type === 'keydown' && !event.repeat) press(key);
    }
    window.addEventListener('keydown', handle, true);
    window.addEventListener('keyup', handle, true);
    return () => {
      clearInterval(timer);
      window.removeEventListener('keydown', handle, true);
      window.removeEventListener('keyup', handle, true);
    };
  }, [done, times]);

  const current = closestStep(times, time);
  const stage = stages.filter((part) => current >= part.first).length;
  const count = done
    ? steps.length
    : Math.max(marks.length, time > finalTime + data.window ? steps.length : current);
  const visible = [];
  for (let i = count; i < times.length && times[i] - time <= 19; i++) {
    if (times[i] - time >= -data.window) visible.push(i);
  }
  const score = tally(marks, count);
  const other = tally(otherMarks, Math.max(count, otherMarks.length));
  const together = marks.filter((mine, i) => {
    const theirs = otherMarks[i];
    return mine && mine !== 'miss' && theirs && theirs !== 'miss';
  }).length;
  const mark = marks[count - 1] || 'miss';
  const title = `${data.style} · ${data.levels[data.level - 1]} · ${data.travel ? '2×2' : '1×1'}`;
  if (done) {
    return (
      <Section fill title={title}>
        <Box textAlign="center" mt={3}>
          <h1>{score.hits} / {steps.length}</h1>
          <strong>
            {score.hits === steps.length ? 'Без промаха!' : 'Танец завершён'}
          </strong>
          <p>Идеально: {score.perfect} · Лучшая серия: {score.best}</p>
          {partner && (
            <p>
              {partner} · {other.hits} / {steps.length}
              <br />Вместе в такт: {together} / {steps.length}
            </p>
          )}
          <Button icon="check" color="good" onClick={() => act('leave')}>
            Завершить
          </Button>
        </Box>
      </Section>
    );
  }
  return (
    <Section
      fill
      scrollable
      title={title}
      buttons={
        <div className="DanceFloor__score">
          {count > 0 && <span className={mark}>{feedback[mark]}</span>}
          Серия: {score.combo} · Попадания: {score.hits}/{steps.length}
        </div>
      }>
      <div className="stage">
        {keys.map((key, lane) => (
          <div key={key} className={`lane lane--${key}`}>
            {visible.map((i) => {
              const note = steps[i];
              if (!note.includes(key)) return null;
              const until = times[i] - time;
              const pressed = last.current.index === i && last.current.keys.includes(key);
              const state = pressed ? ' pressed' : Math.abs(until) <= data.window ? ' hit' : '';
              return (
                <div
                  key={i}
                  className={'note' + (note.length > 1 ? ' double' : '') + state}
                  style={{ top: `${80 - Math.max(0, until) * 4.5}%` }}>
                  {pressed ? '✓' : arrows[lane]} {key}{note.length > 1 ? ' +' : ''}
                </div>
              );
            })}
            <button type="button" onClick={() => press(key)}>
              {last.current.keys.includes(key) && (
                <span key={last.current.index} className="pulse" />
              )}
              {arrows[lane]} {key}
            </button>
          </div>
        ))}
        {time < -5 && (
          <div className="feedback">{Math.ceil(-time / 10)}</div>
        )}
      </div>
      <ProgressBar mt={0.5} value={Math.max(0, time)} maxValue={finalTime}>
        Часть {stage}/{stages.length} · Шаги: {count}/{steps.length} · Осталось {clock(Math.max(0, finalTime - time) / 10)}
      </ProgressBar>
      <Box mt={0.5} color="label">
        {partner && `${partner} · ${other.hits}/${steps.length} · Вместе в такт: ${together} · `}
        {data.level === 1
          ? 'Нажимайте клавиши на светлой линии.'
          : 'Две клавиши с «+» нажимайте вместе.'}
      </Box>
    </Section>
  );
}
