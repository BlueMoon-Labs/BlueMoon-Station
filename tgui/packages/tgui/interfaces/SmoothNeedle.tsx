import { useSmoothNeedle } from './useSmoothNeedle';

export const SmoothNeedle = ({
  className,
  marker,
  active,
  speed,
  direction,
  bounce = true,
}: {
  className: string;
  marker: number;
  active: boolean;
  speed: number;
  direction: number;
  bounce?: boolean;
}) => {
  const position = useSmoothNeedle(marker, active, speed, direction, bounce);
  return <div className={className} style={{ left: `${position}%` }} />;
};
