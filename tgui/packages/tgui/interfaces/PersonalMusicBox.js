import { useMemo, useState } from 'react';

import { useBackend } from '../backend';
import {
  Box,
  Button,
  Input,
  Knob,
  NoticeBox,
  NumberInput,
  ProgressBar,
  Section,
  Stack,
  TextArea,
} from '../components';
import { formatTime } from '../format';
import { Window } from '../layouts';

const clock = (seconds) => formatTime(Math.round(seconds * 10)).slice(3);
const roundTime = (seconds) => Math.round(seconds * 10) / 10;

// Как в Bard Music Library, метки куплетов и пустые строки не поются.
const splitLyrics = (text) => text
  .replace(/\[[^\]\r\n]*\]/g, '')
  .replace(/\t/g, ' ')
  .split(/\r\n?|\n/)
  .map((line) => line.trim())
  .filter(Boolean);

const checkLyrics = (lines, maxLines, maxLength, duration) => {
  if (lines.length > maxLines) {
    return `В песне может быть не более ${maxLines} строк.`;
  }
  for (const [index, line] of lines.entries()) {
    const label = `Строка ${index + 1}`;
    if (!line.text.trim() || line.text.trim() === '%') {
      return `${label} пустая. Введите текст или удалите строку.`;
    }
    if (Array.from(line.text).length > maxLength) {
      return `${label} длиннее ${maxLength} символов.`;
    }
    if (!Number.isFinite(line.time) || line.time < 0 || line.time >= duration) {
      return `${label} выходит за границы трека. Уменьшите интервал или сдвиньте начало.`;
    }
    if (index && roundTime(line.time - lines[index - 1].time) < 1) {
      return `${label} должна начинаться хотя бы через секунду после предыдущей.`;
    }
  }
};

export const PersonalMusicBox = () => {
  const { data, act, outgoingPayloadQueues } = useBackend();
  const sending = Object.keys(outgoingPayloadQueues).length > 0;
  return (
    <Window title="Персональная музыкальная шкатулка" width={790} height={565}>
      <Window.Content scrollable>
        <MusicPlayer key={data.lyrics_revision} data={data} act={act} sending={sending} />
      </Window.Content>
    </Window>
  );
};

const MusicPlayer = ({ data, act, sending }) => {
  const {
    playing, repeat, has_track, track_name, track_seconds, elapsed_seconds,
    volume, play_ready, play_block_reason, in_hand, singing, lyrics,
    lyrics_revision: revision, importing_lyrics,
  } = data;
  const [draft, setLines] = useState(null);
  const [rawText, setRawText] = useState(null);
  const [spacing, setSpacing] = useState(data.spacing);
  const lines = draft ?? lyrics;
  const dirty = draft !== null || spacing !== data.spacing;
  const locked = dirty || playing || importing_lyrics || sending;
  const canEdit = revision !== null && !!in_hand;
  const error = useMemo(() => checkLyrics(lines, data.lyrics_max, data.lyric_max_length, track_seconds),
    [lines, data.lyrics_max, data.lyric_max_length, track_seconds]);

  return (
    <Stack vertical fill className="PersonalMusicBox">
      <Stack.Item>
        <Section>
          <Stack align="center" wrap>
            <Stack.Item grow minWidth={12} basis={0}>
              <Box bold fontSize={1.2} style={{ overflowWrap: 'anywhere' }}>
                {has_track ? track_name : 'Выберите трек или загрузите .ogg'}
              </Box>
            </Stack.Item>
            <Stack.Item>
              <Knob
                value={volume}
                unit="%"
                minValue={0}
                maxValue={100}
                step={5}
                stepPixelSize={1}
                onDrag={(event, value) => act('set_volume', { volume: value })}
              />
            </Stack.Item>
            <Stack.Item color="label">{volume}%</Stack.Item>
            <Stack.Item>
              <Button
                icon={repeat ? 'repeat' : 'step-forward'}
                content={repeat ? 'Повтор' : 'Один раз'}
                selected={repeat}
                disabled={!has_track}
                onClick={() => act('repeat')}
              />
              <Button
                icon={singing ? 'microphone' : 'microphone-slash'}
                content={singing ? 'Не петь' : 'Петь'}
                tooltip="Персонаж поёт по разметке, пока держит шкатулку в руке."
                selected={singing}
                disabled={!canEdit || (!singing && (dirty || !lyrics.length))}
                onClick={() => act('toggle_singing', { revision })}
              />
              <Button
                icon={playing ? 'stop' : 'play'}
                content={playing ? 'Стоп' : 'Играть'}
                color={playing ? 'bad' : 'good'}
                disabled={!playing && (!has_track || !play_ready || locked)}
                onClick={() => act('toggle')}
              />
            </Stack.Item>
          </Stack>
          {!!has_track && (
            <ProgressBar mt={0.5} value={elapsed_seconds} maxValue={track_seconds}>
              {clock(Math.min(elapsed_seconds, track_seconds))} / {clock(track_seconds)}
            </ProgressBar>
          )}
          {!!has_track && !playing && !play_ready && play_block_reason && (
            <NoticeBox mt={1}>{play_block_reason}</NoticeBox>
          )}
          {!in_hand && (
            <NoticeBox mt={1}>Возьмите шкатулку в руку, чтобы выбрать трек или петь.</NoticeBox>
          )}
        </Section>
      </Stack.Item>
      <Stack.Item grow minHeight={0}>
        <Box className={`PersonalMusicBox__panes${canEdit ? '' : ' PersonalMusicBox__panes--library-first'}`}>
          <Box minWidth={0}>
            <MusicLibrary data={data} act={act} locked={locked} />
          </Box>
          <Box minWidth={0} className="PersonalMusicBox__editor">
            {!canEdit ? (
              <Section title="Пение" fill>
                Загрузите свой трек и вставьте текст песни. Каждая строка прозвучит
                в заданный момент. Режим «Петь» можно включить даже во время музыки.
              </Section>
            ) : playing ? (
              <LiveLyrics lines={lyrics} elapsed={elapsed_seconds} singing={singing} />
            ) : (
              <Stack vertical fill>
                <Stack.Item grow minHeight={0}>
                  {sending || importing_lyrics ? (
                    <NoticeBox>{sending ? 'Сохраняем текст песни…' : 'Выберите файл с текстом песни…'}</NoticeBox>
                  ) : (
                    <LyricsEditor {...{ data, lines, setLines, spacing, setSpacing, rawText, setRawText }} />
                  )}
                </Stack.Item>
                {!!error && <Stack.Item><NoticeBox danger>{error}</NoticeBox></Stack.Item>}
                <Stack.Item>
                  <Section>
                    <Stack align="center" wrap>
                      <Stack.Item grow>
                        <Button
                          icon="file-import"
                          content="Импорт JSON"
                          disabled={locked}
                          onClick={() => act('import_lyrics', { revision })}
                        />
                        <Button
                          icon="file-export"
                          content="Экспорт JSON"
                          disabled={dirty || !lyrics.length}
                          onClick={() => act('export_lyrics', { revision })}
                        />
                      </Stack.Item>
                      <Stack.Item>
                        {dirty && !sending && (
                          <Button
                            content="Отменить"
                            onClick={() => {
                              setLines(null);
                              setRawText(null);
                              setSpacing(data.spacing);
                            }}
                          />
                        )}
                        <Button
                          icon="save"
                          color="good"
                          content="Сохранить"
                          disabled={!dirty || !!error || importing_lyrics || sending}
                          onClick={() => act('save_lyrics', { revision, lines, spacing })}
                        />
                      </Stack.Item>
                    </Stack>
                    <Box color="label" mt={0.5}>
                      {dirty
                        ? 'Перед запуском или сменой трека сохраните либо отмените правки.'
                        : 'Текст хранится до конца раунда. Для следующего раунда экспортируйте JSON.'}
                    </Box>
                  </Section>
                </Stack.Item>
              </Stack>
            )}
          </Box>
        </Box>
      </Stack.Item>
    </Stack>
  );
};

const MusicLibrary = ({ data, act, locked }) => {
  const { library, uploads_max, upload_ready, upload_block_reason, in_hand, playing } = data;
  return (
    <Stack vertical fill>
      <Stack.Item grow minHeight={0}>
        <Section fill scrollable title={`Библиотека (${library.length} из ${uploads_max})`}>
          {!library.length && (
            <Box color="label">Загруженные за раунд треки появятся здесь.</Box>
          )}
          {library.map((track) => (
            <Button
              key={track.index}
              fluid
              ellipsis
              mb={0.5}
              icon={track.has_lyrics ? 'microphone' : 'music'}
              content={track.name}
              tooltip={`${track.name} · ${track.duration}`}
              selected={track.current}
              disabled={!in_hand || locked}
              onClick={() => act('select_track', { index: track.index })}
            />
          ))}
        </Section>
      </Stack.Item>
      <Stack.Item>
        <Section>
          <Button
            fluid
            icon="upload"
            content="Загрузить трек"
            disabled={!in_hand || locked || !upload_ready}
            onClick={() => act('upload')}
          />
          <Box mt={0.5} color="label">Ogg Vorbis (.ogg) до 6 МБ</Box>
          {!!in_hand && !playing && !upload_ready && upload_block_reason && (
            <NoticeBox mt={1}>{upload_block_reason}</NoticeBox>
          )}
        </Section>
      </Stack.Item>
    </Stack>
  );
};

const LyricsEditor = ({ data, lines, setLines, spacing, setSpacing, rawText, setRawText }) => {
  const [timing, setTiming] = useState(!!lines.length);
  const [shiftFollowing, setShiftFollowing] = useState(true);
  const start = lines[0]?.time ?? 0;
  const nextTime = lines.length ? lines[lines.length - 1].time + spacing : 0;
  const setTime = (index, value) => {
    if (!Number.isFinite(value)) return;
    const delta = roundTime(value - lines[index].time);
    setLines(lines.map((line, i) => i === index || (shiftFollowing && i > index)
      ? { ...line, time: roundTime(line.time + delta) }
      : line));
  };

  return (
    <Stack vertical fill>
      <Stack.Item>
        <Section>
          <Stack align="center" wrap>
            <Stack.Item grow>
              <Button
                icon="align-left"
                content="Текст"
                selected={!timing}
                onClick={() => setTiming(false)}
              />
              <Button
                icon="clock"
                content={`Разметка (${lines.length})`}
                selected={timing}
                disabled={!lines.length || lines.length > data.lyrics_max}
                onClick={() => {
                  setRawText(null);
                  setTiming(true);
                }}
              />
            </Stack.Item>
            <Stack.Item>
              {timing ? (
                <Button.Checkbox
                  checked={shiftFollowing}
                  content="Сдвигать следующие строки"
                  onClick={() => setShiftFollowing(!shiftFollowing)}
                />
              ) : (
                <>
                  Интервал{' '}
                  <NumberInput
                    value={spacing}
                    unit="с"
                    width={6}
                    minValue={1}
                    maxValue={data.spacing_max}
                    step={0.1}
                    stepPixelSize={5}
                    onChange={(event, value) => {
                      if (!Number.isFinite(value)) return;
                      const step = roundTime(value);
                      setSpacing(step);
                      setLines(lines.map((line, index) => ({
                        ...line, time: roundTime(start + index * step),
                      })));
                    }}
                  />
                </>
              )}
            </Stack.Item>
          </Stack>
          <Box mt={0.5} color="label">
            {timing
              ? 'Время в секундах от начала трека. Между строками нужна хотя бы секунда.'
              : 'Одна фраза на строку. Пустые строки и [Припев] пропускаются. Изменение интервала пересчитает время всех строк.'}
          </Box>
        </Section>
      </Stack.Item>
      <Stack.Item grow minHeight={0}>
        {!timing ? (
          <TextArea
            fluid
            scrollbar
            dontUseTabForIndent
            height="100%"
            value={rawText ?? lines.map((line) => line.text).join('\n')}
            placeholder="Вставьте текст песни целиком"
            onInput={(event, value) => {
              setRawText(value);
              const phrases = splitLyrics(value);
              setLines(phrases.map((text, index) => ({
                text,
                time: lines[index]?.time ?? roundTime(nextTime + (index - lines.length) * spacing),
              })));
            }}
          />
        ) : (
          <Section fill scrollable>
            {lines.map((line, index) => (
              <Stack key={index} align="center" mb={0.5}>
                <Stack.Item>
                  <NumberInput
                    value={line.time}
                    minValue={0}
                    maxValue={Math.max(0, data.track_seconds - 0.1)}
                    step={0.1}
                    stepPixelSize={5}
                    width={6}
                    unit="с"
                    onChange={(event, value) => setTime(index, value)}
                  />
                </Stack.Item>
                <Stack.Item grow minWidth={0}>
                  <Input
                    fluid
                    value={line.text}
                    maxLength={data.lyric_max_length}
                    placeholder={`Строка ${index + 1}`}
                    onInput={(event, text) => setLines(lines.map((entry, i) =>
                      i === index ? { ...entry, text } : entry))}
                  />
                </Stack.Item>
                <Stack.Item>
                  <Button
                    icon="trash"
                    aria-label={`Удалить строку ${index + 1}`}
                    tooltip="Удалить строку"
                    onClick={() => setLines(lines.filter((entry, i) => i !== index))}
                  />
                </Stack.Item>
              </Stack>
            ))}
            <Button
              icon="plus"
              content="Добавить строку"
              disabled={lines.length >= data.lyrics_max}
              onClick={() => setLines([...lines, { text: '', time: roundTime(nextTime) }])}
            />
          </Section>
        )}
      </Stack.Item>
    </Stack>
  );
};

const LiveLyrics = ({ lines, elapsed, singing }) => {
  const next = lines.findIndex((line) => line.time > elapsed);
  const current = next === -1 ? lines.length - 1 : next - 1;
  return (
    <Section fill scrollable title={singing ? 'Вы поёте' : 'Текст песни'}>
      {!lines.length && <Box color="label">Остановите музыку, чтобы добавить текст.</Box>}
      {lines.slice(Math.max(0, current - 1), current + 5).map((line) => (
        <Stack
          key={line.time}
          align="center"
          mb={1}
          bold={line === lines[current]}
          color={line === lines[current] ? 'good' : (line.time < elapsed ? 'label' : undefined)}>
          <Stack.Item width={4}>{clock(line.time)}</Stack.Item>
          <Stack.Item grow fontSize={line === lines[current] ? 1.4 : 1.1} style={{ overflowWrap: 'anywhere' }}>
            {line.text}
          </Stack.Item>
        </Stack>
      ))}
    </Section>
  );
};
