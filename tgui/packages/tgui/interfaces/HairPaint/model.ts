export const EMPTY_PIXEL = '------';
export const ERASED_PIXEL = '......';
const RGB_LENGTH = EMPTY_PIXEL.length;
const RGBA_LENGTH = 8;

export enum Dir {
  NORTH = 1,
  SOUTH = 2,
  EAST = 4,
  WEST = 8,
}

export const DIRECTIONS = [Dir.SOUTH, Dir.WEST, Dir.NORTH, Dir.EAST];

/** Sprite RGBA or paint RGB rows, both in top-first order. */
export type Frames = Record<Dir, string[]>;
export type Paint = Record<Dir, string>;
export type Point = [number, number];

export function unpackPaint(frames: Frames | null, width: number, height: number): Paint {
  const rowLength = width * RGB_LENGTH;
  return Object.fromEntries(
    DIRECTIONS.map((dir) => [
      dir,
      Array.from({ length: height }, (_, y) =>
        (frames?.[dir]?.[y] ?? '').padEnd(rowLength, '-'),
      ).join(''),
    ]),
  ) as Paint;
}

/** Drop the unchanged suffixes so sparse drawings stay small regardless of the sprite size. */
export function packPaint(paint: Paint, width: number, height: number): Frames {
  const rowLength = width * RGB_LENGTH;
  return Object.fromEntries(
    DIRECTIONS.map((dir) => {
      const rows = Array.from({ length: height }, (_, y) =>
        paint[dir].slice(y * rowLength, (y + 1) * rowLength).replace(/-+$/, ''),
      );
      while (rows.length && !rows[rows.length - 1]) rows.pop();
      return [dir, rows];
    }),
  ) as Frames;
}

export function paintedPixelAt(
  base: string[],
  paint: string | undefined,
  width: number,
  x: number,
  y: number,
): string {
  const native = base[y]?.slice(x * RGBA_LENGTH, (x + 1) * RGBA_LENGTH) || '00000000';
  const offset = (y * width + x) * RGB_LENGTH;
  const color = paint?.slice(offset, offset + RGB_LENGTH);
  if (!color || color === EMPTY_PIXEL) return native;
  if (color === ERASED_PIXEL) return '00000000';
  const alpha = native.slice(6);
  return color + (alpha === '00' ? 'ff' : alpha);
}

export function framePixels(
  base: string[],
  width: number,
  height: number,
  paint?: string,
): Uint8ClampedArray {
  const bytes = new Uint8ClampedArray(width * height * 4);
  for (let y = 0; y < height; y++) {
    for (let x = 0; x < width; x++) {
      const rgba = Number.parseInt(paintedPixelAt(base, paint, width, x, y), 16);
      const offset = (y * width + x) * 4;
      bytes[offset] = rgba >>> 24;
      bytes[offset + 1] = (rgba >>> 16) & 255;
      bytes[offset + 2] = (rgba >>> 8) & 255;
      bytes[offset + 3] = rgba & 255;
    }
  }
  return bytes;
}

export function collectPalette(frames: Frames, paint: Paint, width: number, height: number): string[] {
  const colors = new Set<string>();
  for (const dir of DIRECTIONS) {
    for (let y = 0; y < height; y++) {
      for (let x = 0; x < width; x++) {
        const pixel = paintedPixelAt(frames[dir], paint[dir], width, x, y);
        if (pixel.slice(6) !== '00') colors.add(`#${pixel.slice(0, 6).toLowerCase()}`);
      }
    }
  }
  return [...colors];
}

/** Draw a continuous stroke, including pixels that are transparent in the native sprite. */
export function paintStroke(
  frame: string,
  width: number,
  height: number,
  start: Point,
  end: Point,
  color: string,
): string {
  const pixels = Array.from({ length: width * height }, (_, index) =>
    frame.slice(index * RGB_LENGTH, (index + 1) * RGB_LENGTH),
  );
  const clamp = (coordinate: number, size: number) =>
    Math.max(0, Math.min(size - 1, Math.floor(coordinate)));
  let x = clamp(start[0], width);
  let y = clamp(start[1], height);
  const endX = clamp(end[0], width);
  const endY = clamp(end[1], height);
  const dx = Math.abs(endX - x);
  const dy = -Math.abs(endY - y);
  const stepX = x < endX ? 1 : -1;
  const stepY = y < endY ? 1 : -1;
  const cell = color.startsWith('#') ? color.slice(1).toLowerCase() : color;
  let error = dx + dy;
  for (;;) {
    pixels[y * width + x] = cell;
    if (x === endX && y === endY) break;
    const doubled = 2 * error;
    if (doubled >= dy) {
      error += dy;
      x += stepX;
    }
    if (doubled <= dx) {
      error += dx;
      y += stepY;
    }
  }
  return pixels.join('');
}
