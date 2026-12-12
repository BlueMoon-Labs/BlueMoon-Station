import type { MutableRefObject } from 'react';
import { useEffect, useRef, useState } from 'react';

const clampPct = (value: number) => Math.max(0, Math.min(100, value || 0));

export type SmoothNeedleSource = {
  marker: number;
  active: boolean;
  speed?: number;
  direction?: number;
  snapshotAt: number;
};

/**
 * Экстраполирует позицию стрелки от последнего серверного снимка по её скорости.
 * Так указатель движется с реальной скоростью сервера, а не догоняет его лерпом.
 */
export const useLiveSmoothNeedle = (source: MutableRefObject<SmoothNeedleSource>) => {
  const initial = clampPct(source.current.marker);
  const [display, setDisplay] = useState(initial);
  const position = useRef(initial);
  const anchor = useRef({
    marker: initial,
    speed: source.current.speed || 0,
    direction: source.current.direction || 1,
    at: source.current.snapshotAt,
    snapshotAt: source.current.snapshotAt,
  });

  useEffect(() => {
    let frame = 0;
    let lastRender = 0;
    const tick = (now: number) => {
      const snapshot = source.current;
      if (snapshot.snapshotAt !== anchor.current.snapshotAt) {
        anchor.current = {
          marker: clampPct(snapshot.marker),
          speed: snapshot.speed || 0,
          direction: snapshot.direction || 1,
          at: snapshot.snapshotAt,
          snapshotAt: snapshot.snapshotAt,
        };
      }

      if (!snapshot.active) {
        position.current = clampPct(snapshot.marker);
      } else {
        const elapsed = Math.max(0, (now - anchor.current.at) / 1000);
        const distance =
          anchor.current.marker +
          anchor.current.direction * anchor.current.speed * elapsed;
        const phase = ((distance % 200) + 200) % 200;
        position.current = clampPct(phase <= 100 ? phase : 200 - phase);
      }

      if (now - lastRender >= 33) {
        lastRender = now;
        setDisplay(position.current);
      }
      frame = requestAnimationFrame(tick);
    };
    frame = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(frame);
  }, [source]);

  return display;
};
