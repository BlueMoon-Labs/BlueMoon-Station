import type { MutableRefObject } from 'react';
import { useEffect, useRef, useState } from 'react';

export type ForgeTimerSource = {
  timeLeft: number;
  timeTotal: number;
  resetKey: string | number;
  snapshotAt: number;
};

type ForgeTimerProps = {
  source: MutableRefObject<ForgeTimerSource>;
  lowAt?: number;
  className?: string;
};

const clampPct = (value: number) => Math.max(0, Math.min(100, value || 0));

export const ForgeTimer = ({
  source,
  lowAt = 3,
  className = 'ForgeWorkbench__countdown',
}: ForgeTimerProps) => {
  const initial = Math.max(0, source.current.timeLeft || 0);
  const [display, setDisplay] = useState(initial);
  const anchor = useRef({ value: initial, at: source.current.snapshotAt, running: initial > 0 });
  const lastSnapshot = useRef(source.current.snapshotAt);
  const lastReset = useRef(source.current.resetKey);
  const lastServer = useRef(initial);

  useEffect(() => {
    let frame = 0;
    let lastRender = 0;

    const tick = (now: number) => {
      const snapshot = source.current;
      const left = Math.max(0, snapshot.timeLeft || 0);
      const isNewSnapshot = snapshot.snapshotAt !== lastSnapshot.current;
      const isNewStage = snapshot.resetKey !== lastReset.current;

      if (isNewStage) {
        lastReset.current = snapshot.resetKey;
        lastServer.current = left;
        anchor.current = { value: left, at: snapshot.snapshotAt, running: left > 0 };
      } else if (isNewSnapshot) {
        const delta = lastServer.current - left;
        const restarted = delta < -0.05;
        lastServer.current = left;
        anchor.current = {
          value: left,
          at: snapshot.snapshotAt,
          running: (restarted || delta > 0.05) && left > 0,
        };
      }
      if (isNewSnapshot) {
        lastSnapshot.current = snapshot.snapshotAt;
      }

      const state = anchor.current;
      let next = state.value;
      if (state.running) {
        const remaining = state.value - (now - state.at) / 1000;
        if (remaining <= 0) {
          state.value = 0;
          state.at = now;
          state.running = false;
          next = 0;
        } else {
          next = remaining;
        }
      }

      if (now - lastRender >= 33) {
        lastRender = now;
        setDisplay(next);
      }

      frame = requestAnimationFrame(tick);
    };

    frame = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(frame);
  }, [source]);

  const total = Math.max(0.001, source.current.timeTotal || 0);
  const pct = clampPct((display / total) * 100);
  return (
    <span className={`${className} ${display < lowAt ? 'is-low' : ''}`}>
      <i style={{ width: `${pct}%`, transition: 'none' }} />
      <em>{display.toFixed(1)} с</em>
    </span>
  );
};
