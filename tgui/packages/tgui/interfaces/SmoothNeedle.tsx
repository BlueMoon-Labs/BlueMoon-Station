import type { MutableRefObject } from 'react';

import type { SmoothNeedleSource } from './useSmoothNeedle';
import { useLiveSmoothNeedle } from './useSmoothNeedle';

export const SmoothNeedle = ({
  className,
  source,
}: {
  className: string;
  source: MutableRefObject<SmoothNeedleSource>;
}) => {
  const position = useLiveSmoothNeedle(source);
  return <div className={className} style={{ left: `${position}%` }} />;
};
