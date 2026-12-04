import { useEffect, useMemo, useRef, useState } from 'react';

import { useBackend } from '../backend';
import { Box, Button, Icon, Section, Stack } from '../components';
import { Window } from '../layouts';
import {
  collectPalette,
  Dir,
  DIRECTIONS,
  EMPTY_PIXEL,
  ERASED_PIXEL,
  framePixels,
  type Frames,
  packPaint,
  type Paint,
  paintedPixelAt,
  paintStroke,
  type Point,
  unpackPaint,
} from './HairPaint/model';

type Data = {
  frames: Frames;
  backgrounds: Frames;
  paint: Frames | null;
  title: string;
  width: number;
  height: number;
  draw_behind: boolean;
  response: number;
  color_picker_open: boolean;
  brush_color: string | null;
  brush_color_revision: number;
};

type Stroke = { direction: Dir; last: Point; before: Paint; color: string };
const TOOLS = [
  { id: 'paint', icon: 'brush', label: 'Кисть', hint: 'ЛКМ — рисовать' },
  {
    id: 'erase',
    icon: 'eraser',
    label: 'Ластик',
    hint: 'Сделать пиксель выбранного спрайта прозрачным',
  },
  {
    id: 'restore',
    icon: 'image',
    label: 'Восстановить',
    hint: 'Вернуть исходный пиксель спрайта. Быстро: ПКМ',
  },
  {
    id: 'pick',
    icon: 'eye-dropper',
    label: 'Пипетка',
    hint: 'Взять цвет с рисунка. Быстро: Alt + ЛКМ',
  },
] as const;
const LABELS = {
  [Dir.SOUTH]: 'Спереди',
  [Dir.WEST]: 'Слева',
  [Dir.NORTH]: 'Сзади',
  [Dir.EAST]: 'Справа',
};

function drawFrame(canvas: HTMLCanvasElement | null, rows: string[], paint?: string) {
  if (!canvas) return;
  const context = canvas.getContext('2d');
  if (!context) return;
  const { width, height } = canvas;
  const image = context.createImageData(width, height);
  image.data.set(framePixels(rows, width, height, paint));
  context.putImageData(image, 0, 0);
}

export function HairPaint() {
  const { data, act } = useBackend<Data>();
  const { frames, backgrounds, title, width, height } = data;
  const [paint, setPaint] = useState<Paint>(() => unpackPaint(data.paint, width, height));
  const paintRef = useRef(paint);
  const canvasRef = useRef<HTMLCanvasElement>(null);
  const backgroundRef = useRef<HTMLCanvasElement>(null);
  const [direction, setDirection] = useState(Dir.SOUTH);
  const [showGrid, setShowGrid] = useState(false);
  const [showCharacter, setShowCharacter] = useState(true);
  const [zoom, setZoom] = useState(1);
  const viewportRef = useRef<HTMLDivElement>(null);
  const panRef = useRef<Point | null>(null);
  const [panning, setPanning] = useState(false);
  const [tool, setTool] = useState<(typeof TOOLS)[number]['id']>('paint');
  const strokeRef = useRef<Stroke | null>(null);
  const palettePaint = strokeRef.current?.before ?? paint;
  const palette = useMemo(
    () => collectPalette(frames, palettePaint, width, height),
    [frames, palettePaint, width, height],
  );
  const [color, setColor] = useState(() => palette[0] ?? '#000000');
  const [history, setHistory] = useState<Paint[]>([]);
  const [saving, setSaving] = useState(false);

  useEffect(() => setSaving(false), [data.response]);
  useEffect(() => {
    if (data.brush_color) setColor(data.brush_color);
  }, [data.brush_color, data.brush_color_revision]);

  useEffect(() => {
    drawFrame(canvasRef.current, frames[direction], paint[direction]);
  }, [frames, paint, direction]);
  useEffect(() => {
    if (showCharacter) drawFrame(backgroundRef.current, backgrounds[direction]);
  }, [backgrounds, direction, showCharacter]);

  useEffect(() => {
    const stopPan = () => {
      panRef.current = null;
      setPanning(false);
    };
    const movePan = (event: MouseEvent) => {
      const viewport = viewportRef.current;
      const previous = panRef.current;
      if (!viewport || !previous) return;
      if (!(event.buttons & 4)) return stopPan();
      event.preventDefault();
      viewport.scrollLeft -= event.clientX - previous[0];
      viewport.scrollTop -= event.clientY - previous[1];
      panRef.current = [event.clientX, event.clientY];
    };
    const endPan = (event: MouseEvent) => {
      if (event.button === 1) stopPan();
    };
    window.addEventListener('mousemove', movePan);
    window.addEventListener('mouseup', endPan);
    window.addEventListener('blur', stopPan);
    return () => {
      window.removeEventListener('mousemove', movePan);
      window.removeEventListener('mouseup', endPan);
      window.removeEventListener('blur', stopPan);
    };
  }, []);

  // Штрих должен завершаться и тогда, когда мышь отпустили за пределами холста.
  useEffect(() => {
    const finish = () => finishStroke();
    window.addEventListener('mouseup', finish);
    window.addEventListener('blur', finish);
    return () => {
      window.removeEventListener('mouseup', finish);
      window.removeEventListener('blur', finish);
    };
  }, []);

  useEffect(() => {
    const viewport = viewportRef.current;
    if (!viewport) return;
    viewport.scrollLeft = (viewport.scrollWidth - viewport.clientWidth) / 2;
    viewport.scrollTop = (viewport.scrollHeight - viewport.clientHeight) / 2;
  }, [zoom]);

  const updatePaint = (next: Paint) => {
    paintRef.current = next;
    setPaint(next);
  };
  const finishStroke = () => {
    const stroke = strokeRef.current;
    if (
      stroke &&
      stroke.before[stroke.direction] !== paintRef.current[stroke.direction]
    ) {
      setHistory((previous) => [...previous.slice(-29), stroke.before]);
    }
    strokeRef.current = null;
  };
  const plot = (point: Point) => {
    const stroke = strokeRef.current;
    if (!stroke) return;
    const current = paintRef.current[stroke.direction];
    const next = paintStroke(
      current,
      width,
      height,
      stroke.last,
      point,
      stroke.color,
    );
    if (next !== current) {
      updatePaint({ ...paintRef.current, [stroke.direction]: next });
    }
    stroke.last = point;
  };
  const localPoint = (event: React.MouseEvent<HTMLCanvasElement>): Point | null => {
    const rect = event.currentTarget.getBoundingClientRect();
    if (!rect.width || !rect.height) return null;
    return [
      Math.max(
        0,
        Math.min(width - 1, Math.floor(((event.clientX - rect.left) / rect.width) * width)),
      ),
      Math.max(
        0,
        Math.min(height - 1, Math.floor(((event.clientY - rect.top) / rect.height) * height)),
      ),
    ];
  };
  const rotate = (step: number) => {
    finishStroke();
    setDirection(DIRECTIONS[(DIRECTIONS.indexOf(direction) + step + 4) % 4]);
  };
  const openPicker = () => {
    finishStroke();
    act('pick_color', { color });
  };
  const changeZoom = (next: number) => {
    finishStroke();
    setZoom(Math.max(1, Math.min(3, next)));
  };
  const onCanvasMouseDown = (event: React.MouseEvent<HTMLCanvasElement>) => {
    if (saving || (event.button !== 0 && event.button !== 2)) {
      event.preventDefault();
      return;
    }
    event.preventDefault();
    const point = localPoint(event);
    if (!point) return;
    if (event.button === 0 && (event.altKey || tool === 'pick')) {
      const pixel = paintedPixelAt(frames[direction], paintRef.current[direction], width, ...point);
      if (pixel.slice(6) !== '00') setColor(`#${pixel.slice(0, 6).toLowerCase()}`);
      return;
    }
    const strokeColor = tool === 'erase' ? ERASED_PIXEL : color;
    strokeRef.current = {
      direction,
      last: point,
      before: paintRef.current,
      color: event.button === 2 || tool === 'restore' ? EMPTY_PIXEL : strokeColor,
    };
    plot(point);
  };

  return (
    <Window
      width={540}
      height={740}
      title={title}
    >
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item grow basis={0} minHeight={0}>
            <Section fill className="HairPaint__drawing">
              <Stack fill vertical align="center">
                <Stack.Item>
                  <Stack align="center" wrap="wrap">
                    {TOOLS.map((entry) => (
                      <Stack.Item key={entry.id}>
                        <Button
                          icon={entry.icon}
                          selected={tool === entry.id}
                          tooltip={entry.hint}
                          disabled={saving}
                          onClick={() => {
                            finishStroke();
                            setTool(entry.id);
                          }}
                        >
                          {entry.label}
                        </Button>
                      </Stack.Item>
                    ))}
                    <Stack.Item>
                      <Button
                        icon="undo"
                        aria-label="Отменить последний штрих"
                        tooltip="Отменить последний штрих"
                        disabled={saving || !history.length}
                        onClick={() => {
                          finishStroke();
                          updatePaint(history[history.length - 1]);
                          setHistory(history.slice(0, -1));
                        }}
                      />
                    </Stack.Item>
                    <Stack.Item>
                      <Button.Confirm
                        icon="trash"
                        content="Сброс"
                        tooltip="Вернуть исходный спрайт во всех ракурсах"
                        confirmContent="Сбросить всё?"
                        disabled={saving}
                        onClick={() => {
                          finishStroke();
                          setHistory((previous) => [
                            ...previous.slice(-29),
                            paintRef.current,
                          ]);
                          updatePaint(unpackPaint(null, width, height));
                        }}
                      />
                    </Stack.Item>
                  </Stack>
                </Stack.Item>
                <Stack.Item
                  grow
                  basis={0}
                  minHeight={0}
                  width="100%"
                  className="HairPaint__canvas"
                  onContextMenu={(event: React.MouseEvent) => event.preventDefault()}
                >
                  <div
                    ref={viewportRef}
                    className={`HairPaint__viewport${panning ? ' HairPaint__viewport--panning' : ''}`}
                    onMouseDownCapture={(event: React.MouseEvent) => {
                      if (event.button !== 1) return;
                      event.preventDefault();
                      event.stopPropagation();
                      finishStroke();
                      panRef.current = [event.clientX, event.clientY];
                      setPanning(true);
                    }}
                    onAuxClick={(event: React.MouseEvent) => {
                      if (event.button === 1) event.preventDefault();
                    }}
                    onMouseDown={(event: React.MouseEvent) => event.stopPropagation()}
                  >
                    <div
                      className="HairPaint__stage"
                      style={{
                        '--hair-paint-zoom': zoom,
                        '--hair-paint-ratio': width / height,
                      } as React.CSSProperties}
                    >
                      {showCharacter && (
                        <canvas
                          ref={backgroundRef}
                          className={data.draw_behind ? 'HairPaint__body HairPaint__body--front' : 'HairPaint__body'}
                          width={width}
                          height={height}
                        />
                      )}
                      <canvas
                        ref={canvasRef}
                        className="HairPaint__surface"
                        width={width}
                        height={height}
                        onMouseDown={onCanvasMouseDown}
                        onMouseMove={(event: React.MouseEvent<HTMLCanvasElement>) => {
                          if (saving || !strokeRef.current) return;
                          const point = localPoint(event);
                          if (point) plot(point);
                        }}
                        onMouseUp={finishStroke}
                        onContextMenu={(event: React.MouseEvent) => event.preventDefault()}
                      />
                      {showGrid && (
                        <div
                          className="HairPaint__grid"
                          style={{ backgroundSize: `${100 / width}% ${100 / height}%` }}
                        />
                      )}
                    </div>
                  </div>
                </Stack.Item>
                <Stack align="center" justify="space-between" mt={1}>
                  <Stack align="center">
                    <Button
                      icon="chevron-left"
                      tooltip="Повернуть вид влево"
                      disabled={saving}
                      onClick={() => rotate(-1)}
                    />
                    <Box width={5} textAlign="center">
                      {LABELS[direction]}
                    </Box>
                    <Button
                      icon="chevron-right"
                      tooltip="Повернуть вид вправо"
                      disabled={saving}
                      onClick={() => rotate(1)}
                    />
                  </Stack>
                  <Stack align="center">
                    <Button
                      icon="search-minus"
                      tooltip="Уменьшить масштаб"
                      disabled={saving || zoom === 1}
                      onClick={() => changeZoom(zoom - 1)}
                    />
                    <Button
                      tooltip="Вписать холст в окно"
                      disabled={saving}
                      onClick={() => changeZoom(1)}
                    >
                      {zoom}×
                    </Button>
                    <Button
                      icon="search-plus"
                      tooltip="Увеличить масштаб"
                      disabled={saving || zoom === 3}
                      onClick={() => changeZoom(zoom + 1)}
                    />
                  </Stack>
                  <Stack align="center">
                    <Button
                      icon="border-all"
                      selected={showGrid}
                      tooltip="Показать границы пикселей"
                      disabled={saving}
                      onClick={() => {
                        finishStroke();
                        setShowGrid(!showGrid);
                      }}
                    >
                      Сетка
                    </Button>
                    <Button
                      icon="user"
                      selected={showCharacter}
                      tooltip="Показать персонажа под рисунком"
                      disabled={saving}
                      onClick={() => {
                        finishStroke();
                        setShowCharacter(!showCharacter);
                      }}
                    >
                      Персонаж
                    </Button>
                  </Stack>
                </Stack>
              </Stack>
            </Section>
          </Stack.Item>
          <Stack.Item>
            <Section>
              <Stack align="center">
                <Stack.Item>
                  <Button
                    className="HairPaint__brushColor"
                    width={4}
                    height={3}
                    style={{ backgroundColor: color }}
                    tooltip="Выбрать цвет кисти"
                    disabled={saving || data.color_picker_open}
                    onClick={openPicker}
                  >
                    <Icon
                      name="eye-dropper"
                      className="HairPaint__brushColorIcon"
                    />
                  </Button>
                </Stack.Item>
                <Stack.Item grow>
                  <Box textColor="label">Цвет кисти</Box>
                  <Box>{color.toUpperCase()}</Box>
                </Stack.Item>
              </Stack>
              <Box mt={1} pt={1}>
                <Box textColor="label" mb={1}>
                  Цвета рисунка
                </Box>
                <Box className="HairPaint__palette">
                  {palette.map((paletteColor) => (
                    <Box
                      key={paletteColor}
                      className={`HairPaint__swatch${color === paletteColor ? ' HairPaint__swatch--selected' : ''}`}
                    >
                      <Button
                        width={2}
                        height={2}
                        m={0}
                        style={{ backgroundColor: paletteColor }}
                        tooltip={
                          color === paletteColor
                            ? `${paletteColor} — текущий цвет`
                            : paletteColor
                        }
                        disabled={saving}
                        onClick={() => setColor(paletteColor)}
                      />
                    </Box>
                  ))}
                </Box>
              </Box>
            </Section>
          </Stack.Item>
          <Stack.Item>
            <Stack align="center" justify="space-between">
              <Stack.Item grow>
                <Button
                  icon="xmark"
                  color="bad"
                  content="Отмена"
                  disabled={saving}
                  onClick={() => {
                    if (saving) return;
                    setSaving(true);
                    act('cancel');
                  }}
                />
              </Stack.Item>
              <Stack.Item grow>
                <Button
                  icon="check"
                  color="good"
                  content={saving ? 'Сохранение…' : 'Готово'}
                  disabled={saving}
                  onClick={() => {
                    if (saving) return;
                    finishStroke();
                    setSaving(true);
                    act('save', { frames: packPaint(paintRef.current, width, height) });
                  }}
                />
              </Stack.Item>
            </Stack>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
}
