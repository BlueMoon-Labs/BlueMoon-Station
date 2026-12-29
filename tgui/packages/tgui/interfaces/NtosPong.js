import { useEffect, useRef, useState } from 'react';

import { useBackend } from '../backend';
import { Box, Button, NoticeBox, Section } from '../components';
import { NtosWindow, Window } from '../layouts';

const difficulties = [
  { id: 'easy', label: 'Легко', prizes: 1 },
  { id: 'medium', label: 'Средне', prizes: 2 },
  { id: 'hard', label: 'Сложно', prizes: 3 },
];

const keyDirection = (event) => {
  if (event.key === 'ArrowUp' || event.code === 'KeyW') {
    return -1;
  }
  if (event.key === 'ArrowDown' || event.code === 'KeyS') {
    return 1;
  }
  return 0;
};

export const NtosPong = () => {
  const { act, data } = useBackend();
  const [difficulty, setDifficulty] = useState(data.difficulty);
  const lastPointerMove = useRef(-Infinity);
  const canMove = !!data.game_active && !data.paused && !!data.is_player;

  useEffect(() => {
    if (!canMove) {
      return;
    }
    const heldKeys = new Map();
    const sendDirection = () => {
      const directions = Array.from(heldKeys.values());
      act('direction', { direction: directions.pop() || 0 });
    };
    const keyDown = (event) => {
      if (event.defaultPrevented
        || event.target.closest?.('input, textarea, select, [contenteditable="true"]')) {
        return;
      }
      const direction = keyDirection(event);
      if (direction) {
        event.preventDefault();
        if (!event.repeat) {
          heldKeys.set(event.code || event.key, direction);
          sendDirection();
        }
      }
    };
    const keyUp = (event) => {
      if (keyDirection(event)) {
        event.preventDefault();
        heldKeys.delete(event.code || event.key);
        sendDirection();
      }
    };
    const releaseKeys = () => {
      heldKeys.clear();
      sendDirection();
    };
    document.addEventListener('keydown', keyDown);
    document.addEventListener('keyup', keyUp);
    window.addEventListener('blur', releaseKeys);
    return () => {
      document.removeEventListener('keydown', keyDown);
      document.removeEventListener('keyup', keyUp);
      window.removeEventListener('blur', releaseKeys);
      releaseKeys();
    };
  }, [act, canMove]);

  const movePointer = (event, force = false) => {
    if (!canMove) {
      return;
    }
    const now = performance.now();
    if (!force && now - lastPointerMove.current < 100) {
      return;
    }
    const bounds = event.currentTarget.getBoundingClientRect();
    if (!bounds.height) {
      return;
    }
    lastPointerMove.current = now;
    const target = Math.max(0, Math.min(data.field_height,
      (event.clientY - bounds.top) / bounds.height * data.field_height));
    act('move', { target });
  };

  const GameWindow = data.arcade ? Window : NtosWindow;
  return (
    <GameWindow width={600} height={650}>
      <GameWindow.Content scrollable>
        <Section title="Пинг-понг">
          <Box mb={1}>
            Вы слева. Матч до {data.win_score} очков.
            {' Управление: мышь над полем, W/S или ↑/↓.'}
          </Box>
          {difficulties.map((entry) => (
            <Button
              key={entry.id}
              selected={(data.game_active ? data.difficulty : difficulty) === entry.id}
              disabled={!data.can_start}
              onClick={() => setDifficulty(entry.id)}>
              {entry.label}
            </Button>
          ))}
          {!!data.arcade && (
            <NoticeBox mt={1}>
              За победу автомат выдаёт призы: легко — 1, средне — 2, сложно — 3.
              Призы выдаются автоматически, только один раз за матч.
            </NoticeBox>
          )}
          <div className="NtosPong__score" aria-label="Счёт">
            {data.player_score} : {data.opponent_score}
          </div>
          <svg
            className="NtosPong__field"
            viewBox={`0 0 ${data.field_width} ${data.field_height}`}
            role="img"
            aria-label="Поле для пинг-понга"
            onPointerMove={movePointer}
            onPointerDown={(event) => movePointer(event, true)}>
            <line
              x1={data.field_width / 2}
              y1={0}
              x2={data.field_width / 2}
              y2={data.field_height}
              stroke="#445566"
              strokeDasharray="2 2"
            />
            <rect
              x={data.paddle_x - data.paddle_width / 2}
              y={data.player_y - data.paddle_height / 2}
              width={data.paddle_width}
              height={data.paddle_height}
              fill="#66eeaa"
            />
            <rect
              x={data.field_width - data.paddle_x - data.paddle_width / 2}
              y={data.opponent_y - data.paddle_height / 2}
              width={data.paddle_width}
              height={data.paddle_height}
              fill="#eeaa66"
            />
            <circle cx={data.ball_x} cy={data.ball_y} r={data.ball_radius} fill="white" />
          </svg>
          {!!data.has_result && (
            <NoticeBox success={!!data.game_won} danger={!data.game_won}>
              {data.game_won ? 'Вы победили!' : 'Партия окончена. Попробуйте ещё раз!'}
            </NoticeBox>
          )}
          {!!data.game_active && (
            <Box my={1}>
              {data.paused ? 'Пауза. ' : ''}
              {!data.is_player ? 'Сейчас играет другой игрок.' : ''}
            </Box>
          )}
          {!!data.can_start && (
            <Button color="good" icon="play" onClick={() => act('start', { difficulty })}>
              Новая партия
            </Button>
          )}
          {!!data.game_active && !!data.is_player && (
            <>
              <Button icon={data.paused ? 'play' : 'pause'} onClick={() => act('pause')}>
                {data.paused ? 'Продолжить' : 'Пауза'}
              </Button>
              <Button color="bad" onClick={() => act('surrender')}>Сдаться</Button>
              <Box mt={1}>
                <Button
                  disabled={!canMove}
                  icon="arrow-up"
                  onClick={() => act('move', {
                    target: Math.max(0, data.player_y - data.paddle_height),
                  })}>
                  Вверх
                </Button>
                <Button
                  disabled={!canMove}
                  icon="arrow-down"
                  onClick={() => act('move', {
                    target: Math.min(data.field_height, data.player_y + data.paddle_height),
                  })}>
                  Вниз
                </Button>
              </Box>
            </>
          )}
        </Section>
      </GameWindow.Content>
    </GameWindow>
  );
};
