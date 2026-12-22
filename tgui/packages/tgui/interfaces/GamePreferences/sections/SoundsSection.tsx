import { type KeyboardEvent, type ReactNode } from 'react';

import { useBackend } from '../../../backend';
import { Box, Button, Slider, Stack } from '../../../components';

type SoundsData = {
  sound_lobby: boolean;
  sound_actions_button: boolean;
  sound_midi: boolean;
  sound_instruments: boolean;
  sound_jukeboxes: boolean;
  sound_personal_jukeboxes: boolean;
  sound_ambience: boolean;
  sound_ship_ambience: boolean;
  sound_announcements: boolean;
  sound_prayers: boolean;
  sound_adminhelp: boolean;
  sound_mentorhelp: boolean;
  sound_fax: boolean;
  sound_reverb: boolean;
  sound_bark: boolean;
  sound_tts: boolean;
  sound_emote: boolean;
  sound_volume_master: number;
  sound_volume_buttons: number;
  sound_volume_midi: number;
  sound_volume_ambience: number;
  sound_volume_ship_ambience: number;
  sound_volume_announcements: number;
  sound_volume_bark: number;
  sound_volume_instruments: number;
  sound_volume_jukeboxes: number;
  sound_volume_emote: number;
  sound_volume_personal_jukeboxes: number;
  sound_volume_heretic_dance: number;
  sound_volume_heretic_sky: number;
};

type SoundRow = {
  /** Ключ тумблера */
  key?: string;
  label: string;
  /** Ключ ползунка */
  volKey?: string;
  hint?: string;
};

type SoundGroup = {
  title: string;
  accent: string;
  rows: SoundRow[];
};

const GROUPS: SoundGroup[] = [
  {
    title: 'Музыка и окружение',
    accent: '#6da6ff',
    rows: [
      { key: 'sound_lobby', label: 'Музыка лобби' },
      {
        key: 'sound_midi',
        label: 'Админские MIDI',
        volKey: 'sound_volume_midi',
      },
      {
        key: 'sound_instruments',
        label: 'Инструменты',
        volKey: 'sound_volume_instruments',
      },
      {
        key: 'sound_jukeboxes',
        label: 'Джукбоксы',
        volKey: 'sound_volume_jukeboxes',
      },
      {
        key: 'sound_personal_jukeboxes',
        label: 'Персональные шкатулки',
        volKey: 'sound_volume_personal_jukeboxes',
      },
      {
        key: 'sound_ambience',
        label: 'Эмбиент',
        volKey: 'sound_volume_ambience',
      },
      {
        key: 'sound_ship_ambience',
        label: 'Гул станции',
        volKey: 'sound_volume_ship_ambience',
      },
      {
        key: 'sound_reverb',
        label: 'Реверб помещений',
        hint: 'Выключи, если эхо мешает',
      },
    ],
  },
  {
    title: 'Интерфейс и персонаж',
    accent: '#f0b35b',
    rows: [
      {
        key: 'sound_actions_button',
        label: 'Кнопки способностей',
        volKey: 'sound_volume_buttons',
      },
      {
        key: 'sound_announcements',
        label: 'Объявления',
        volKey: 'sound_volume_announcements',
      },
      {
        key: 'sound_adminhelp',
        label: 'Админ-хелп',
        volKey: 'sound_volume_adminhelp',
      },
      {
        key: 'sound_mentorhelp',
        label: 'Ментор-хелп',
        volKey: 'sound_volume_mentorhelp',
      },
      {
        key: 'sound_prayers',
        label: 'Молитвы',
        volKey: 'sound_volume_prayers',
      },
      {
        key: 'sound_fax',
        label: 'Факсы',
        volKey: 'sound_volume_fax',
      },
      { key: 'sound_bark', label: 'Голосовые барки', volKey: 'sound_volume_bark' },
      {
        key: 'sound_tts',
        label: 'Синтез речи (TTS)',
        hint: 'Озвучка текста в голос, например Поли. Громкость — ползунок барков',
      },
      { key: 'sound_emote', label: 'Эмоуты', volKey: 'sound_volume_emote' },
    ],
  },
  {
    title: 'Особые события',
    accent: '#ff7b89',
    rows: [
      {
        label: 'Музыка Пляски',
        volKey: 'sound_volume_heretic_dance',
        hint: 'Часть механики еретика',
      },
      { label: 'Небо вознесений', volKey: 'sound_volume_heretic_sky' },
    ],
  },
];

const cardStyle = {
  border: '1px solid rgba(150, 150, 150, 0.18)',
  borderRadius: '6px',
  padding: '8px 12px 6px 12px',
  background: 'rgba(255, 255, 255, 0.015)',
};

type VolumeSliderProps = {
  label: string;
  value: number;
  onChange: (value: number) => void;
};

const VolumeSlider = ({ label, value, onChange }: VolumeSliderProps) => {
  const safeValue = Math.max(0, Math.min(100, Math.round(value)));
  const handleKeyDown = (event: KeyboardEvent<HTMLDivElement>) => {
    const step = event.shiftKey ? 10 : 1;
    let next: number;
    switch (event.key) {
      case 'ArrowRight':
      case 'ArrowUp':
        next = safeValue + step;
        break;
      case 'ArrowLeft':
      case 'ArrowDown':
        next = safeValue - step;
        break;
      case 'Home':
        next = 0;
        break;
      case 'End':
        next = 100;
        break;
      default:
        return;
    }
    event.preventDefault();
    onChange(Math.max(0, Math.min(100, next)));
  };

  return (
    <Slider
      minValue={0}
      maxValue={100}
      step={1}
      stepPixelSize={2}
      value={safeValue}
      unit="%"
      color="blue"
      role="slider"
      tabIndex={0}
      aria-label={label}
      aria-valuemin={0}
      aria-valuemax={100}
      aria-valuenow={safeValue}
      aria-valuetext={`${safeValue}%`}
      onKeyDown={handleKeyDown}
      onChange={(_, nextValue) => onChange(nextValue)}
    />
  );
};

const GroupCard = (props: {
  title: string;
  accent: string;
  children: ReactNode;
}) => {
  const { title, accent, children } = props;
  return (
    <Box mb={1} style={cardStyle}>
      <Box
        mb={0.8}
        style={{
          display: 'flex',
          alignItems: 'center',
          gap: '8px',
          paddingBottom: '6px',
          borderBottom: '1px solid rgba(150, 150, 150, 0.12)',
        }}>
        <Box
          style={{
            width: '3px',
            height: '14px',
            background: accent,
            borderRadius: '2px',
            opacity: 0.85,
          }}
        />
        <Box
          style={{
            fontWeight: '600',
            fontSize: '11px',
            letterSpacing: '1px',
            textTransform: 'uppercase',
            color: accent,
          }}>
          {title}
        </Box>
      </Box>
      <Stack vertical>{children}</Stack>
    </Box>
  );
};

const SoundRowView = (props: {
  row: SoundRow;
  data: SoundsData;
  act: Function;
  last?: boolean;
}) => {
  const { row, data, act, last } = props;
  const enabled = row.key ? Boolean(data[row.key as keyof SoundsData]) : true;
  const volume = row.volKey
    ? Number(data[row.volKey as keyof SoundsData] ?? 100)
    : null;

  return (
    <Stack.Item>
      <Stack
        align="center"
        fill
        className="GamePreferences__row"
        style={{
          borderBottom: last
            ? 'none'
            : '1px solid rgba(255, 255, 255, 0.045)',
        }}>
        <Stack.Item grow basis={0} pr={1}>
          <div
            className="GamePreferences__label"
            style={{ opacity: enabled ? 1 : 0.6 }}>
            {row.label}
          </div>
          {row.hint && <div className="GamePreferences__hint">{row.hint}</div>}
        </Stack.Item>
        <Stack.Item
          shrink={0}
          basis="210px"
          mr={1}
          style={{ opacity: enabled ? 1 : 0.4 }}>
          {row.volKey ? (
            <VolumeSlider
              label={`Громкость: ${row.label}`}
              value={volume ?? 100}
              onChange={(value) =>
                act('set_volume', { flag: row.volKey, value })
              }
            />
          ) : null}
        </Stack.Item>
        <Stack.Item shrink={0} basis="40px">
          {row.key ? (
            <Button
              icon={enabled ? 'toggle-on' : 'toggle-off'}
              color={enabled ? 'good' : 'default'}
              tooltip={enabled ? 'Выключить' : 'Включить'}
              aria-label={`${row.label}: ${enabled ? 'включено' : 'выключено'}`}
              aria-pressed={enabled}
              onClick={() => act('toggle_sound', { flag: row.key })}
              style={{ width: '38px', justifyContent: 'center' }}
            />
          ) : null}
        </Stack.Item>
      </Stack>
    </Stack.Item>
  );
};

export const SoundsSection = (props) => {
  const { act, data } = useBackend<SoundsData>();

  return (
    <Stack vertical>
      <GroupCard title="Громкость" accent="#6da6ff">
        <Stack.Item>
          <Stack align="center" fill className="GamePreferences__row">
            <Stack.Item grow basis={0} pr={1}>
              <div className="GamePreferences__label">Общая громкость</div>
              <div className="GamePreferences__hint">
                Множитель поверх всех звуков. 0 — полная тишина.
              </div>
            </Stack.Item>
            <Stack.Item shrink={0} basis="280px">
              <VolumeSlider
                label="Общая громкость"
                value={Number(data.sound_volume_master ?? 100)}
                onChange={(value) =>
                  act('set_volume', {
                    flag: 'sound_volume_master',
                    value,
                  })
                }
              />
            </Stack.Item>
            <Stack.Item shrink={0} basis="40px" />
          </Stack>
        </Stack.Item>
      </GroupCard>

      {GROUPS.map((group) => (
        <GroupCard key={group.title} title={group.title} accent={group.accent}>
          {group.rows.map((row, index) => (
            <SoundRowView
              key={row.key || row.volKey || row.label}
              row={row}
              data={data}
              act={act}
              last={index === group.rows.length - 1}
            />
          ))}
        </GroupCard>
      ))}
    </Stack>
  );
};
