import type { MutableRefObject } from 'react';
import { useEffect, useRef, useState } from 'react';

const clampPct = (value: number) => Math.max(0, Math.min(100, value || 0));
const NEEDLE_PERIOD = 200;
const NEEDLE_HALF = 100;
const NEEDLE_RENDER_INTERVAL_MS = 33;
const NEEDLE_CORRECTION_MS = 140;
const NEEDLE_SNAP_DELTA = 45;

export type SmoothNeedleSource = {
  marker: number;
  active: boolean;
  speed?: number;
  direction?: number;
  resetKey?: string | number;
  snapshotAt: number;
};

type NeedleAnchor = {
  phase: number;
  at: number;
  speed: number;
  snapshotAt: number;
  active: boolean;
  resetKey?: string | number;
};

type NeedleCorrection = {
  offset: number;
  at: number;
};

const wrapPhase = (value: number) =>
  ((value % NEEDLE_PERIOD) + NEEDLE_PERIOD) % NEEDLE_PERIOD;

const wrapDelta = (value: number) => {
  const wrapped = wrapPhase(value);
  return wrapped > NEEDLE_HALF ? wrapped - NEEDLE_PERIOD : wrapped;
};

const trianglePosition = (phase: number) => {
  const wrapped = wrapPhase(phase);
  return clampPct(wrapped <= NEEDLE_HALF ? wrapped : NEEDLE_PERIOD - wrapped);
};

const phaseFromSnapshot = (snapshot: SmoothNeedleSource) => {
  const marker = clampPct(snapshot.marker);
  return (snapshot.direction ?? 1) < 0 ? NEEDLE_PERIOD - marker : marker;
};

const snapshotSignature = (snapshot: SmoothNeedleSource) =>
  `${snapshot.snapshotAt}|${snapshot.active ? 1 : 0}|${snapshot.resetKey ?? ''}|${snapshot.marker}|${snapshot.speed ?? ''}|${snapshot.direction ?? ''}`;

const correctionAt = (
  correction: { current: NeedleCorrection },
  at: number,
) => {
  const current = correction.current;
  if (!current.offset) {
    return 0;
  }
  const progress = (at - current.at) / NEEDLE_CORRECTION_MS;
  if (progress >= 1) {
    correction.current = { offset: 0, at };
    return 0;
  }
  return current.offset * (1 - Math.max(0, progress));
};

// Экстраполирует позицию стрелки между серверными снимками и плавно
// подтягивает расхождение, чтобы обновления интерфейса не дёргали указатель.
export const useLiveSmoothNeedle = (source: MutableRefObject<SmoothNeedleSource>) => {
  const initial = clampPct(source.current.marker);
  const [display, setDisplay] = useState(initial);
  const rendered = useRef(initial);
  const anchor = useRef<NeedleAnchor>({
    phase: phaseFromSnapshot(source.current),
    at: source.current.snapshotAt,
    speed: Math.abs(source.current.speed || 0),
    snapshotAt: source.current.snapshotAt,
    active: !!source.current.active,
    resetKey: source.current.resetKey,
  });
  const correction = useRef<NeedleCorrection>({ offset: 0, at: -Infinity });
  const startLoop = useRef<() => void>(() => {});
  const idleSignature = useRef<string | null>(null);

  useEffect(() => {
    let frame = 0;
    let lastRender = 0;
    const tick = (now: number) => {
      frame = 0;
      const snapshot = source.current;
      const active = !!snapshot.active;
      const speed = Math.abs(snapshot.speed || 0);
      const serverPhase = phaseFromSnapshot(snapshot);
      if (snapshot.snapshotAt !== anchor.current.snapshotAt) {
        const restarted =
          !active ||
          !anchor.current.active ||
          snapshot.resetKey !== anchor.current.resetKey;
        const elapsed = Math.max(
          0,
          (snapshot.snapshotAt - anchor.current.at) / 1000,
        );
        const predicted =
          anchor.current.phase +
          anchor.current.speed * elapsed +
          correctionAt(correction, snapshot.snapshotAt);
        const offset = wrapDelta(serverPhase - predicted);
        if (restarted || Math.abs(offset) > NEEDLE_SNAP_DELTA) {
          correction.current = { offset: 0, at: snapshot.snapshotAt };
        } else {
          correction.current = { offset, at: snapshot.snapshotAt };
        }
        anchor.current = {
          phase: serverPhase,
          at: snapshot.snapshotAt,
          speed: active ? speed : 0,
          snapshotAt: snapshot.snapshotAt,
          active,
          resetKey: snapshot.resetKey,
        };
      }

      const phase = active
        ? anchor.current.phase +
          anchor.current.speed * Math.max(0, (now - anchor.current.at) / 1000) +
          correctionAt(correction, now)
        : anchor.current.phase;
      const position = trianglePosition(phase);
      if (
        !active ||
        (now - lastRender >= NEEDLE_RENDER_INTERVAL_MS &&
          Math.abs(position - rendered.current) > 0.01)
      ) {
        lastRender = now;
        if (Math.abs(position - rendered.current) > 0.01) {
          rendered.current = position;
          setDisplay(position);
        }
      }
      const moving =
        active &&
        (anchor.current.speed !== 0 || Boolean(correction.current.offset));
      const pendingRender = Math.abs(position - rendered.current) > 0.01;
      if (moving || pendingRender) {
        frame = requestAnimationFrame(tick);
      } else {
        idleSignature.current = snapshotSignature(snapshot);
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
    if (snapshotSignature(source.current) !== idleSignature.current) {
      startLoop.current();
    }
  });

  return display;
};
