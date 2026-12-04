import { useEffect, useRef, useState } from 'react';

export const useSmoothNeedle = (
  marker: number,
  active: boolean,
  speed: number,
  direction: number,
  bounce = true,
) => {
  const [display, setDisplay] = useState(Math.max(0, Math.min(100, marker || 0)));
  const state = useRef({
    position: Math.max(0, Math.min(100, marker || 0)),
    target: Math.max(0, Math.min(100, marker || 0)),
    speed: Math.max(1, speed || 60),
    direction: direction === -1 ? -1 : 1,
    reduced: false,
  });

  useEffect(() => {
    state.current.reduced = window.matchMedia?.('(prefers-reduced-motion: reduce)').matches || false;
  }, []);

  useEffect(() => {
    const current = state.current;
    current.target = Math.max(0, Math.min(100, marker || 0));
    current.speed = Math.max(1, speed || 60);
    if (Math.abs(current.position - current.target) < 18) {
      current.direction = direction === -1 ? -1 : 1;
    }
    if (current.reduced || !active) {
      current.position = current.target;
      setDisplay(current.target);
    }
  }, [marker, active, speed, direction]);

  useEffect(() => {
    if (!active || state.current.reduced) {
      return;
    }
    let frame = 0;
    let last = performance.now();
    let lastRender = 0;
    const tick = (now: number) => {
      const current = state.current;
      const delta = Math.min(0.05, Math.max(0, (now - last) / 1000));
      last = now;

      current.position += current.direction * current.speed * delta;
      if (bounce) {
        if (current.position >= 100) {
          current.position = 100;
          current.direction = -1;
        } else if (current.position <= 0) {
          current.position = 0;
          current.direction = 1;
        }
      } else {
        current.position = Math.max(0, Math.min(100, current.position));
      }

      const difference = current.target - current.position;
      if (Math.abs(difference) > 24) {
        current.position = current.target;
      } else {
        current.position += difference * Math.min(0.2, delta * 12);
      }
      if (!bounce) {
        current.position = Math.max(0, Math.min(100, current.position));
      }

      if (now - lastRender >= 33) {
        lastRender = now;
        setDisplay(current.position);
      }
      frame = requestAnimationFrame(tick);
    };
    frame = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(frame);
  }, [active, bounce]);

  return display;
};
