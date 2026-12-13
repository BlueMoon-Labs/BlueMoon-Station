import { useState } from 'react';

import { useBackend } from '../backend';
import {
  Box,
  Button,
  Input,
  Knob,
  LabeledList,
  NoticeBox,
  NumberInput,
  Section,
  Stack,
} from '../components';
import { Window } from '../layouts';

export const PersonalMusicBox = (props) => {
  const { act, data } = useBackend();
  const {
    playing,
    repeat,
    has_track,
    track_name,
    track_duration,
    volume,
    upload_ready,
    play_ready,
    upload_block_reason,
    play_block_reason,
    in_hand,
    library = [],
    uploads_max,
    track_id,
    track_seconds,
    lyrics,
    lyrics_max,
    lyric_max_length,
    singing,
    singing_self,
    importing_lyrics,
  } = data;

  return (
    <Window title="Персональная музыкальная шкатулка" width={620} height={720}>
      <Window.Content scrollable>
        {!in_hand && (
          <NoticeBox mb={1}>
            Возьмите шкатулку в руку, чтобы загрузить или выбрать трек.
          </NoticeBox>
        )}
        <Section
          title="Воспроизведение"
          buttons={(
            <Box>
              <Button
                content={repeat ? 'Повтор' : '1 Раз'}
                selected={repeat}
                disabled={!has_track}
                onClick={() => act('repeat')}
              />
              <Button
                icon={playing ? 'stop' : 'play'}
                content={playing ? 'Стоп' : 'Играть'}
                color={playing ? 'bad' : 'good'}
                disabled={playing ? false : (!has_track || !play_ready)}
                onClick={() => act('toggle')}
              />
            </Box>
          )}>
          <LabeledList>
            <LabeledList.Item label="Трек">
              {has_track ? track_name : 'Не загружен'}
            </LabeledList.Item>
            {!!track_duration && (
              <LabeledList.Item label="Длительность">
                {track_duration}
              </LabeledList.Item>
            )}
            <LabeledList.Item label="Статус">
              {playing ? 'Играет' : (has_track ? 'Готов' : 'Ожидает .ogg')}
            </LabeledList.Item>
            <LabeledList.Item label="Громкость">
              <Knob
                size={1.25}
                value={volume}
                unit="%"
                minValue={0}
                maxValue={100}
                step={5}
                stepPixelSize={1}
                disabled={!has_track}
                onDrag={(e, value) => act('set_volume', { volume: value })}
              />
            </LabeledList.Item>
          </LabeledList>
          {!!has_track && !playing && !play_ready && play_block_reason && (
            <NoticeBox mt={1}>{play_block_reason}</NoticeBox>
          )}
        </Section>
        {!!has_track && (
          <LyricsEditor
            key={track_id}
            {...{
              act,
              track_id,
              track_seconds,
              lyrics,
              lyrics_max,
              lyric_max_length,
              singing,
              singing_self,
              importing_lyrics,
              in_hand,
              playing,
            }}
          />
        )}
        <Section title={`Библиотека (${library.length} из ${uploads_max})`}>
          {library.length === 0 && (
            <Box color="label">
              Загруженные за раунд треки появятся здесь.
            </Box>
          )}
          {library.map((track) => (
            <Button
              key={track.index}
              fluid
              ellipsis
              icon="music"
              content={`${track.name} (${track.duration})`}
              selected={track.current}
              disabled={!in_hand || playing}
              onClick={() => act('select_track', { index: track.index })}
            />
          ))}
        </Section>
        <Section title="Загрузка">
          <Box mb={1}>
            Выберите файл <b>.ogg</b> с компьютера (до 6 МБ, Ogg Vorbis).
          </Box>
          <Button
            fluid
            icon="upload"
            content="Загрузить трек"
            disabled={!in_hand || playing || !upload_ready}
            onClick={() => act('upload')}
          />
          {!!in_hand && !upload_ready && upload_block_reason && (
            <NoticeBox mt={1}>{upload_block_reason}</NoticeBox>
          )}
        </Section>
      </Window.Content>
    </Window>
  );
};

const LyricsEditor = (props) => {
  const {
    act,
    track_id,
    track_seconds,
    lyrics,
    lyrics_max,
    lyric_max_length,
    singing,
    singing_self,
    importing_lyrics,
    in_hand,
    playing,
  } = props;
  const [editing, setEditing] = useState(null);
  const [time, setTime] = useState(0);
  const [text, setText] = useState('%');
  const editable = !!in_hand && !playing;

  return (
    <Section
      title={`Текст песни (${lyrics.length} из ${lyrics_max})`}
      buttons={(
        <Button
          icon="microphone"
          content={singing_self ? 'Вы поёте' : (singing ? 'Остановить пение' : 'Петь')}
          selected={singing_self}
          disabled={!in_hand || !lyrics.length}
          onClick={() => act('toggle_singing')}
        />
      )}>
      <Box mb={1} color="label">
        Время от начала трека в секундах. % в начале строки включает пение.
        Интервал между строками — от секунды. Для исполнения держите шкатулку в руке.
      </Box>
      <Stack mb={1}>
        <Stack.Item>
          <Button
            icon="file-import"
            content="Импорт JSON"
            disabled={!editable || importing_lyrics}
            onClick={() => {
              setEditing(null);
              act('import_lyrics', { track_id });
            }}
          />
        </Stack.Item>
        <Stack.Item>
          <Button
            icon="file-export"
            content="Экспорт JSON"
            disabled={!in_hand}
            onClick={() => act('export_lyrics')}
          />
        </Stack.Item>
      </Stack>
      <Box mb={1} color="label">
        Строки сохраняются для трека до конца раунда. Экспортируйте JSON,
        чтобы сохранить их на компьютере; импорт заменяет текущий текст.
      </Box>
      {!lyrics.length && <Box mb={1}>Добавьте первую строку песни.</Box>}
      {lyrics.map((line, index) => (
        <Stack key={index} mb={0.5} align="center">
          <Stack.Item width={6}>
            {line.time} с
          </Stack.Item>
          <Stack.Item grow style={{ overflowWrap: 'anywhere' }}>
            {line.text}
          </Stack.Item>
          <Stack.Item>
            <Button
              icon="pen"
              tooltip="Изменить строку"
              disabled={!editable}
              onClick={() => {
                setEditing(index + 1);
                setTime(line.time);
                setText(line.text);
              }}
            />
            <Button
              icon="trash"
              tooltip="Удалить строку"
              disabled={!editable}
              onClick={() => {
                setEditing(null);
                act('remove_lyric', { track_id, index: index + 1 });
              }}
            />
          </Stack.Item>
        </Stack>
      ))}
      {editable && (
        <Box mt={1}>
          <Stack mb={1} align="center">
            <Stack.Item>
              <NumberInput
                value={time}
                minValue={0}
                maxValue={Math.max(0, track_seconds - 0.1)}
                step={0.1}
                stepPixelSize={10}
                unit="с"
                width={7}
                onChange={(event, value) => setTime(value)}
              />
            </Stack.Item>
            <Stack.Item grow>
              <Input
                fluid
                value={text}
                maxLength={lyric_max_length}
                placeholder="%Текст строки"
                onInput={(event, value) => setText(value)}
              />
            </Stack.Item>
          </Stack>
          <Button
            icon={editing === null ? 'plus' : 'save'}
            content={editing === null ? 'Добавить строку' : 'Сохранить строку'}
            disabled={!text.trim() || text.trim() === '%'
              || (editing === null && lyrics.length >= lyrics_max)}
            onClick={() => {
              act('save_lyric', { track_id, index: editing ?? 0, time, text });
              setEditing(null);
            }}
          />
          {editing !== null && (
            <Button
              content="Новая строка"
              onClick={() => {
                setEditing(null);
                setText('%');
                setTime(Math.min(time + 1, Math.max(0, track_seconds - 0.1)));
              }}
            />
          )}
        </Box>
      )}
      {!!playing && (
        <NoticeBox mt={1}>Остановите музыку, чтобы изменить текст песни.</NoticeBox>
      )}
    </Section>
  );
};
