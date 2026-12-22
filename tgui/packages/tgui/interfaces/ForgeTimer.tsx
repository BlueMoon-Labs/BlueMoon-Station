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

type TimerCorrection = {
  offset: number;
  at: number;
};

const clampPct = (value: number) => Math.max(0, Math.min(100, value || 0));
const TIMER_CORRECTION_MS = 140;
const TIMER_RENDER_INTERVAL_MS = 33;

const correctionAt = (
  correction: { current: TimerCorrection },
  at: number,
) => {
  const current = correction.current;
  if (!current.offset) {
    return 0;
  }
  const progress = (at - current.at) / TIMER_CORRECTION_MS;
  if (progress >= 1) {
    correction.current = { offset: 0, at };
    return 0;
  }
  return current.offset * (1 - Math.max(0, progress));
};

const timerSignature = (snapshot: ForgeTimerSource) =>
  `${snapshot.snapshotAt}|${snapshot.resetKey}|${snapshot.timeLeft}|${snapshot.timeTotal}`;

export const ForgeTimer = ({
  source,
  lowAt = 3,
  className = 'ForgeWorkbench__countdown',
}: ForgeTimerProps) => {
  const initial = Math.max(0, source.current.timeLeft || 0);
  const [display, setDisplay] = useState(initial);
  const rendered = useRef(initial);
  const anchor = useRef({
    value: initial,
    at: source.current.snapshotAt,
    running: initial > 0,
  });
  const correction = useRef<TimerCorrection>({ offset: 0, at: -Infinity });
  const lastSnapshot = useRef(source.current.snapshotAt);
  const lastReset = useRef(source.current.resetKey);
  const startLoop = useRef<() => void>(() => {});
  const idleSignature = useRef<string | null>(null);

  useEffect(() => {
    let frame = 0;
    let lastRender = 0;

    const tick = (now: number) => {
      frame = 0;
      const snapshot = source.current;
      const left = Math.max(0, snapshot.timeLeft || 0);
      const isNewSnapshot = snapshot.snapshotAt !== lastSnapshot.current;
      const isNewStage = snapshot.resetKey !== lastReset.current;

      if (isNewSnapshot || isNewStage) {
        if (isNewStage || left <= 0) {
          anchor.current = { value: left, at: snapshot.snapshotAt, running: false };
          correction.current = { offset: 0, at: snapshot.snapshotAt };
        } else {
          const elapsed = anchor.current.running
            ? Math.max(0, (snapshot.snapshotAt - anchor.current.at) / 1000)
            : 0;
          const predicted =
            anchor.current.value - elapsed + correctionAt(correction, snapshot.snapshotAt);
          const offset = left - predicted;
          if (!anchor.current.running || Math.abs(offset) > 1) {
            correction.current = { offset: 0, at: snapshot.snapshotAt };
          } else {
            correction.current = { offset, at: snapshot.snapshotAt };
          }
          anchor.current = { value: left, at: snapshot.snapshotAt, running: true };
        }
        lastSnapshot.current = snapshot.snapshotAt;
        lastReset.current = snapshot.resetKey;
      }

      const state = anchor.current;
      let remaining = state.value;
      if (state.running) {
        remaining = Math.max(0, state.value - Math.max(0, (now - state.at) / 1000));
        if (remaining <= 0) {
          state.value = 0;
          state.at = now;
          state.running = false;
        }
      }
      const next = Math.max(0, remaining + correctionAt(correction, now));

      if (
        now - lastRender >= TIMER_RENDER_INTERVAL_MS &&
        next !== rendered.current
      ) {
        lastRender = now;
        rendered.current = next;
        setDisplay(next);
      }

      const pendingRender = next !== rendered.current;
      if (state.running || correction.current.offset || pendingRender) {
        frame = requestAnimationFrame(tick);
      } else {
        idleSignature.current = timerSignature(snapshot);
      }
    };
    const start = () => {
      if (!frame) {
        frame = requestAnimationFrame(tick);
      }
    };
    startLoop.current = start;
    start();
    return () => {
      cancelAnimationFrame(frame);
      frame = 0;
      startLoop.current = () => {};
    };
  }, [source]);

  useEffect(() => {
    if (timerSignature(source.current) !== idleSignature.current) {
      startLoop.current();
    }
  });

  const total = Math.max(0.001, source.current.timeTotal || 0);
  const pct = clampPct((display / total) * 100);
  return (
    <span className={`${className} ${display < lowAt ? 'is-low' : ''}`}>
      <i style={{ width: `${pct}%`, transition: 'none' }} />
      <em>{display.toFixed(1)} с</em>
    </span>
  );
};
