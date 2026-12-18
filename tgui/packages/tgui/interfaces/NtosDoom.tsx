import { useEffect, useRef, useState } from 'react';

import { resolveAsset } from '../assets';
import { useBackend } from '../backend';
import { Box, Button, NoticeBox, Section } from '../components';
import { NtosWindow, Window } from '../layouts';
import type { DoomSave, DoomWad } from './NtosDoom/storage';
import {
  identifyWad,
  readSaves,
  readWad,
  writeSaves,
  writeWad,
} from './NtosDoom/storage';
import { MAX_WAD_SIZE, validateWad, wadFilename } from './NtosDoom/wad';

type Data = { arcade?: boolean | number; prize_interval?: number };
type Session = { wad?: DoomWad; saves: DoomSave[]; id: string };

export const NtosDoom = () => {
  const { data } = useBackend<Data>();
  // Switching between a cabinet and a PDA starts a fresh interface session.
  return (
    <DoomApplication
      key={String(!!data.arcade)}
      arcade={!!data.arcade}
      prize_interval={data.prize_interval}
    />
  );
};

const DoomApplication = ({ arcade, prize_interval }: Data) => {
  const { act } = useBackend<Data>();
  const frame = useRef<HTMLIFrameElement>(null);
  const input = useRef<HTMLInputElement>(null);
  const [wad, setWad] = useState<DoomWad>();
  const [session, setSession] = useState<Session>();
  const currentSession = useRef(session);
  currentSession.current = session;
  const pendingSaves = useRef<Promise<unknown>[]>([]);
  const [busy, setBusy] = useState(true);
  const [running, setRunning] = useState(false);
  const [paused, setPaused] = useState(false);
  const [error, setError] = useState('');
  const [storageWarning, setStorageWarning] = useState('');
  const title = 'DOOM';
  const GameWindow = arcade ? Window : NtosWindow;
  const GameContent = arcade ? Window.Content : NtosWindow.Content;
  const reportPlaytime = !!arcade && !!session && running && !paused;

  useEffect(() => {
    if (!reportPlaytime) return;
    act('playing');
    const timer = setInterval(() => act('playing'), 10000);
    return () => {
      clearInterval(timer);
      act('stop_playing');
    };
  }, [act, reportPlaytime]);

  useEffect(() => {
    let alive = true;
    readWad()
      .then((stored) => {
        if (!alive || !stored) return;
        validateWad(stored.bytes);
        setWad(stored);
      })
      .catch(() => {
        if (alive) {
          setStorageWarning(
            'Локальное хранилище недоступно. Выбор WAD и сохранения действуют до закрытия приложения.'
          );
        }
      })
      .finally(() => {
        if (alive) setBusy(false);
      });
    return () => {
      alive = false;
    };
  }, []);

  useEffect(() => {
    const receive = (event: MessageEvent) => {
      if (event.source !== frame.current?.contentWindow || !event.data?.doom) {
        return;
      }
      const message = event.data;
      const active = currentSession.current;
      if (!active) return;
      switch (message.doom) {
        case 'ready':
          frame.current?.contentWindow?.postMessage(
            {
              doom: 'start',
              engine: new URL(
                resolveAsset('doom-engine.js'),
                window.location.href
              ).href,
              shareware: new URL(
                resolveAsset('doom-shareware.js'),
                window.location.href
              ).href,
              wad: active.wad?.bytes,
              filename: active.wad
                ? wadFilename(active.wad.bytes)
                : 'doom1.wad',
              saves: active.saves,
            },
            '*'
          );
          break;
        case 'running':
          setRunning(true);
          break;
        case 'paused':
          setPaused(!!message.value);
          break;
        case 'error':
          setError(
            typeof message.message === 'string'
              ? message.message
              : 'Ошибка движка DOOM.'
          );
          setSession(undefined);
          setRunning(false);
          break;
        case 'exit':
          setSession(undefined);
          setRunning(false);
          break;
        case 'save': {
          if (
            !/^doomsav[0-5]\.dsg$/.test(message.name) ||
            !(message.bytes instanceof Uint8Array) ||
            message.bytes.length > 2 * 1024 * 1024
          ) {
            return;
          }
          const saves = active.saves.filter(
            (save) => save.name !== message.name
          );
          saves.push({ name: message.name, bytes: message.bytes });
          active.saves = saves;
          // Persist as soon as the native engine commits its temporary save file.
          pendingSaves.current.push(
            writeSaves(active.id, saves).catch(() =>
              setStorageWarning(
                'Не удалось записать сохранение на диск. Оно доступно до выхода из игры.'
              )
            )
          );
          break;
        }
        case 'flushed':
          // The player acknowledged every message it sent, so all writes can finish.
          Promise.allSettled(pendingSaves.current).then(() => {
            pendingSaves.current = [];
            setSession(undefined);
            setRunning(false);
          });
          break;
      }
    };
    window.addEventListener('message', receive);
    return () => window.removeEventListener('message', receive);
  }, []);

  const selectWad = async (file?: File) => {
    if (!file) return;
    setError('');
    setBusy(true);
    try {
      if (file.size > MAX_WAD_SIZE) {
        throw new Error('WAD-файл не должен превышать 64 МБ.');
      }
      const bytes = new Uint8Array(await file.arrayBuffer());
      validateWad(bytes);
      const selected = { name: file.name, bytes, id: await identifyWad(bytes) };
      setWad(selected);
      try {
        await writeWad(selected);
      } catch {
        setStorageWarning(
          'WAD загружен, но сохранить его на диске не удалось. При следующем запуске выберите файл снова.'
        );
      }
    } catch (cause) {
      setError(
        cause instanceof Error
          ? cause.message
          : 'Не удалось прочитать WAD-файл.'
      );
    } finally {
      setBusy(false);
    }
  };

  const start = async (selected?: DoomWad) => {
    setError('');
    setBusy(true);
    try {
      const id = selected?.id || 'doom-shareware-1.9';
      let saves: DoomSave[] = [];
      try {
        saves = await readSaves(id);
      } catch {
        /* Play without persistence. */
      }
      setRunning(false);
      setPaused(false);
      setSession({ wad: selected, saves, id });
    } finally {
      setBusy(false);
    }
  };

  return (
    <GameWindow width={800} height={750} canMaximize title={title}>
      <GameContent scrollable>
        {error && <NoticeBox danger>{error}</NoticeBox>}
        {storageWarning && <NoticeBox warning>{storageWarning}</NoticeBox>}
        {!!arcade && (
          <NoticeBox>
            Приз за каждые {(prize_interval || 180) / 60} минуты игры.
            Пауза окна и время в меню приложения не учитываются.
          </NoticeBox>
        )}
        <Section title={title}>
          {session ? (
            <>
              <iframe
                ref={frame}
                title={title}
                src={resolveAsset('doom-player.html')}
                sandbox="allow-scripts allow-same-origin"
                allow="autoplay"
                style={{
                  width: '100%',
                  height: '480px',
                  border: 0,
                  background: '#080808',
                }}
              />
              <Box mt={1}>
                <Button
                  icon={paused ? 'play' : 'pause'}
                  disabled={!running}
                  onMouseDown={(event) => event.preventDefault()}
                  onClick={() => {
                    frame.current?.focus();
                    frame.current?.contentWindow?.postMessage(
                      { doom: 'pause', value: !paused },
                      '*'
                    );
                  }}
                >
                  {paused ? 'Продолжить' : 'Пауза'}
                </Button>
                <Button
                  icon="arrow-left"
                  onClick={() => {
                    const target = frame.current?.contentWindow;
                    if (!target) {
                      setSession(undefined);
                      setRunning(false);
                      return;
                    }
                    // Wait for the player to confirm it flushed its pending saves.
                    target.postMessage({ doom: 'pause', value: true }, '*');
                    target.postMessage({ doom: 'flush' }, '*');
                  }}
                >
                  В меню
                </Button>
                <Box inline ml={1} color="label">
                  {running ? (paused ? 'Пауза' : 'Игра запущена') : 'Загрузка…'}
                </Box>
              </Box>
            </>
          ) : (
            <>
              <Box fontSize={2} bold mb={1}>
                Knee-Deep in the Dead
              </Box>
              <Box mb={2}>
                Первый эпизод DOOM включён в приложение. Для полной версии
                выберите DOOM.WAD из своей копии игры.
              </Box>
              <Button
                icon="play"
                color="good"
                disabled={busy}
                onClick={() => start()}
              >
                Играть в DOOM Shareware
              </Button>
              <Button
                icon="folder-open"
                disabled={busy}
                onClick={() => input.current?.click()}
              >
                Выбрать WAD
              </Button>
              <input
                ref={input}
                type="file"
                accept=".wad"
                aria-label="Выбрать WAD-файл"
                style={{ display: 'none' }}
                onChange={(event) => {
                  selectWad(event.currentTarget.files?.[0]);
                  event.currentTarget.value = '';
                }}
              />
              {wad && (
                <Box mt={2}>
                  <Box mb={1}>
                    Выбран: {wad.name} (
                    {(wad.bytes.length / 1024 / 1024).toFixed(1)} МБ)
                  </Box>
                  <Button
                    icon="play"
                    color="good"
                    disabled={busy}
                    onClick={() => start(wad)}
                  >
                    Играть с выбранным WAD
                  </Button>
                </Box>
              )}
              <Box mt={2} color="label">
                WAD и сохранения остаются на вашем компьютере. Подключение к
                NTNet для игры не требуется.
              </Box>
            </>
          )}
        </Section>
        <Section title="Управление">
          <Box>
            Щёлкните по игре, чтобы передать ей управление. WASD — движение, ← →
            — поворот, Ctrl / левая кнопка мыши — огонь.
          </Box>
          <Box mt={0.5}>
            Пробел — двери и переключатели, Shift — бег, 1–7 — оружие, Tab —
            карта, Esc — меню.
          </Box>
          <Box mt={0.5}>
            F2 — сохранить, F3 — загрузить. При потере фокуса игра автоматически
            встаёт на паузу.
          </Box>
        </Section>
      </GameContent>
    </GameWindow>
  );
};
