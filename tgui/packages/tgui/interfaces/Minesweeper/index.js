import { useState } from 'react';

import { useBackend } from '../../backend';
import { Button } from '../../components';
import { NtosWindow, Window } from '../../layouts';

const DIFFICULTIES = [
  { id: 'easy', label: 'Лёгкий: 9×9, 10 мин' },
  { id: 'medium', label: 'Средний: 16×16, 40 мин' },
  { id: 'hard', label: 'Сложный: 20×14, 60 мин' },
];

export const Minesweeper = ({ arcade = false }) => {
  const { act, data } = useBackend();
  const {
    game_id,
    game_active = false,
    game_won = false,
    grid_w = 9,
    grid_h = 9,
    mine_count = 10,
    flags_placed = 0,
    difficulty = 'easy',
    elapsed = 0,
    grid = [],
  } = data;

  const [flagMode, setFlagMode] = useState(false);
  const hasGame = grid.length > 0;
  const GameWindow = arcade ? Window : NtosWindow;
  const startGame = (id) => {
    setFlagMode(false);
    act('start', { difficulty: id });
  };
  const hiddenCellAction = flagMode ? 'Поставить флажок' : 'Открыть клетку';

  const minutes = Math.floor(elapsed / 60);
  const seconds = elapsed % 60;
  const timeStr =
    String(minutes).padStart(2, '0') + ':' + String(seconds).padStart(2, '0');

  // Размер окна по сложности
  const winW = Math.max(440, grid_w * 32 + 80);
  const winH = Math.max(480, grid_h * 32 + 240);

  // Рендерим строки поля
  const fieldRows = [];
  if (hasGame) {
    for (let yi = 0; yi < grid.length; yi++) {
      const row = grid[yi];
      const cells = [];
      for (let xi = 0; xi < row.length; xi++) {
        const cell = row[xi];
        const x = xi + 1;
        const y = yi + 1;
        const key = x + ',' + y;

        if (cell === 'H') {
          cells.push(
            <button
              key={key}
              type="button"
              aria-label={`${hiddenCellAction} ${x}, ${y}`}
              disabled={!game_active}
              className="NtosMinesweeper__cell NtosMinesweeper__cell--hidden"
              onClick={() =>
                flagMode
                  ? act('flag', { x, y, game_id })
                  : act('reveal', { x, y, game_id })
              }
              onContextMenu={(e) => {
                e.preventDefault();
                if (game_active) {
                  act('flag', { x, y, game_id });
                }
              }}
            />
          );
        } else if (cell === 'F') {
          cells.push(
            <button
              key={key}
              type="button"
              aria-label={`Снять флажок ${x}, ${y}`}
              disabled={!game_active}
              className="NtosMinesweeper__cell NtosMinesweeper__cell--flagged"
              onClick={() => act('flag', { x, y, game_id })}
              onContextMenu={(e) => {
                e.preventDefault();
                if (game_active) {
                  act('flag', { x, y, game_id });
                }
              }}>
              {'🚩'}
            </button>
          );
        } else if (cell === -1) {
          cells.push(
            <button
              key={key}
              type="button"
              disabled
              aria-label="Мина"
              className="NtosMinesweeper__cell NtosMinesweeper__cell--mine">
              {'💣'}
            </button>
          );
        } else {
          cells.push(
            <button
              key={key}
              type="button"
              disabled={!game_active || cell === 0}
              aria-label={`Клетка ${x}, ${y}: ${cell} мин рядом`}
              className="NtosMinesweeper__cell NtosMinesweeper__cell--revealed"
              onClick={() => act('chord', { x, y, game_id })}>
              {cell > 0 ? (
                <span
                  className={
                    'NtosMinesweeper__num NtosMinesweeper__num--n' + cell
                  }>
                  {cell}
                </span>
              ) : (
                ''
              )}
            </button>
          );
        }
      }
      fieldRows.push(
        <div key={'row' + yi} className="NtosMinesweeper__row">
          {cells}
        </div>
      );
    }
  }

  return (
    <GameWindow width={winW} height={winH}>
      <GameWindow.Content>
        <div className="NtosMinesweeper">
          {/* Toolbar */}
          <div className="NtosMinesweeper__toolbar">
            <div className="NtosMinesweeper__mines-counter">
              {'💣 ' + (mine_count - flags_placed)}
            </div>
            <div className="NtosMinesweeper__face">
              {!hasGame
                ? '🙂'
                : game_won
                  ? '😎'
                  : !game_active
                    ? '💀'
                    : '🙂'}
            </div>
            <div className="NtosMinesweeper__timer">
              {'⏱ ' + timeStr}
            </div>
          </div>

          {/* Переключатель режима */}
          {!!game_active && (
            <Button
              onClick={() => setFlagMode(!flagMode)}
              color={flagMode ? 'orange' : ''}
              bold
              fluid
              textAlign="center">
              {flagMode
                ? '🚩 Режим: ФЛАЖОК (ЛКМ ставит флажки)'
                : '⛏ Режим: КОПАНИЕ (ЛКМ открывает клетки)'}
            </Button>
          )}

          {/* Меню / результат */}
          <div className="NtosMinesweeper__menu">
            {!game_active && hasGame && (
              <div
                className={
                  'NtosMinesweeper__result' +
                  (game_won
                    ? ' NtosMinesweeper__result--win'
                    : ' NtosMinesweeper__result--lose')
                }>
                {game_won
                  ? '🎉 Победа! Время: ' + timeStr
                  : '💥 Подорвались!'}
              </div>
            )}
            <div className="NtosMinesweeper__diff-btns">
              {DIFFICULTIES.map(({ id, label }) => (
                <Button
                  key={id}
                  onClick={() => startGame(id)}
                  selected={difficulty === id}
                  bold>
                  {label}
                </Button>
              ))}
              {hasGame && (
                <Button icon="redo" onClick={() => startGame(difficulty)}>
                  Новая игра
                </Button>
              )}
            </div>
          </div>

          {/* Поле */}
          {hasGame && (
            <div className="NtosMinesweeper__field-wrap">
              <div className="NtosMinesweeper__field">{fieldRows}</div>
            </div>
          )}

          {/* Подсказка */}
          <div className="NtosMinesweeper__hint">
            {'ЛКМ — открыть | ПКМ — флажок | Нажатие на число — открыть соседей с учётом флажков. Первый ход безопасен.'}
            {arcade && (
              <div>
                {'Призы за победу: лёгкий — 1, средний — 2, сложный — 3. '
                  + 'На выбранной сложности: ' + data.prize_count + '.'}
              </div>
            )}
          </div>
        </div>
      </GameWindow.Content>
    </GameWindow>
  );
};
