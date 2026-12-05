import { useEffect, useRef, useState } from 'react';

const clampPct = (value: number) => Math.max(0, Math.min(100, value || 0));

export const useSmoothNeedle = (
  marker: number,
  active: boolean,
  speed: number,
  direction: number,
  bounce = true,
) => {
  void speed;
  void direction;
  void bounce;

  const [display, setDisplay] = useState(clampPct(marker));
  const target = useRef(clampPct(marker));
  const position = useRef(clampPct(marker));

  useEffect(() => {
    target.current = clampPct(marker);
    if (!active) {
      position.current = target.current;
      setDisplay(target.current);
    }
  }, [marker, active]);

  useEffect(() => {
    if (!active) {
      return;
    }
    let frame = 0;
    let last = performance.now();
    let lastRender = 0;
    const tick = (now: number) => {
      const delta = Math.min(0.05, Math.max(0, (now - last) / 1000));
      last = now;
      const difference = target.current - position.current;
      if (Math.abs(difference) < 0.01) {
        position.current = target.current;
      } else {
        position.current += difference * Math.min(1, delta * 14);
      }
      if (now - lastRender >= 33) {
        lastRender = now;
        setDisplay(position.current);
      }
      frame = requestAnimationFrame(tick);
    };
    frame = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(frame);
  }, [active]);

  return display;
};
