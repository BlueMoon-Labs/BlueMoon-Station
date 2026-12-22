import { useEffect, useRef, useState } from 'react';

const SMOOTH_RENDER_INTERVAL_MS = 16;

export const useSmoothedValue = (target: number, rate = 14) => {
  const [display, setDisplay] = useState(target);
  const targetRef = useRef(target);
  const displayRef = useRef(target);
  const lastRender = useRef(0);
  const startLoop = useRef<() => void>(() => {});

  useEffect(() => {
    targetRef.current = target;
    if (target !== displayRef.current) {
      startLoop.current();
    }
  }, [target]);

  useEffect(() => {
    let frame = 0;
    let last = performance.now();
    const tick = (now: number) => {
      frame = 0;
      const delta = Math.min(0.1, Math.max(0, (now - last) / 1000));
      last = now;
      const current = displayRef.current;
      const goal = targetRef.current;
      const next = current + (goal - current) * (1 - Math.exp(-rate * delta));
      const settled = Math.abs(goal - next) < 0.01;
      const value = settled ? goal : next;
      if (
        value !== current &&
        (settled || now - lastRender.current >= SMOOTH_RENDER_INTERVAL_MS)
      ) {
        lastRender.current = now;
        displayRef.current = value;
        setDisplay(value);
      }
      if (displayRef.current !== targetRef.current) {
        frame = requestAnimationFrame(tick);
      }
    };
    const start = () => {
      if (!frame) {
        last = performance.now();
        frame = requestAnimationFrame(tick);
      }
    };
    startLoop.current = start;
    if (displayRef.current !== targetRef.current) {
      start();
    }
    return () => {
      cancelAnimationFrame(frame);
      frame = 0;
      startLoop.current = () => {};
    };
  }, [rate]);

  return display;
};
