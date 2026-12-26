import './ForgeGrindstone.scss';

import { useDispatch } from 'common/redux';
import type { MouseEvent, MutableRefObject } from 'react';
import { useEffect, useRef, useState } from 'react';

import { backendSuspendStart, useBackend } from '../backend';
import { Button } from '../components';
import { dragStartHandler } from '../drag';
import { Window } from '../layouts';

const clamp = (value: number, min: number, max: number) =>
  Math.max(min, Math.min(max, value));

const GrindstoneArt = ({ angle, active }: { angle: number; active: boolean }) => {
  const bladeAngle = -20 + (angle / 100) * 40;
  return (
    <svg className={`ForgeGrindstone__art ${active ? 'is-active' : ''}`} viewBox="0 0 720 520" role="img" aria-label="Точильный педальный станок">
      <defs>
        <linearGradient id="fgWall" x1="0" x2="0" y1="0" y2="1">
          <stop stopColor="#2a3431" />
          <stop offset=".55" stopColor="#151d1b" />
          <stop offset="1" stopColor="#090d0c" />
        </linearGradient>
        <linearGradient id="fgStone" x1="0" x2="1" y1="0" y2="1">
          <stop stopColor="#d2cfba" />
          <stop offset=".42" stopColor="#9b9b8b" />
          <stop offset="1" stopColor="#5c6057" />
        </linearGradient>
        <linearGradient id="fgRust" x1="0" x2="1" y1="0" y2="1">
          <stop stopColor="#b96b3b" />
          <stop offset=".55" stopColor="#773a21" />
          <stop offset="1" stopColor="#3b1d12" />
        </linearGradient>
        <linearGradient id="fgWood" x1="0" x2="1" y1="0" y2="1">
          <stop stopColor="#a66a3b" />
          <stop offset=".6" stopColor="#6b3c22" />
          <stop offset="1" stopColor="#3c2115" />
        </linearGradient>
        <linearGradient id="fgBlade" x1="0" x2="1" y1="0" y2="0">
          <stop stopColor="#dbe0d5" />
          <stop offset=".55" stopColor="#8c9a92" />
          <stop offset="1" stopColor="#4a5550" />
        </linearGradient>
        <radialGradient id="fgGlow">
          <stop stopColor="#ffd27a" stopOpacity=".5" />
          <stop offset=".45" stopColor="#ef8b3e" stopOpacity=".18" />
          <stop offset="1" stopColor="#ef8b3e" stopOpacity="0" />
        </radialGradient>
        <filter id="fgSoft" x="-40%" y="-40%" width="180%" height="180%">
          <feGaussianBlur stdDeviation="9" />
        </filter>
      </defs>

      <rect width="720" height="520" fill="url(#fgWall)" />
      <g opacity=".16" stroke="#a5b5a9" strokeWidth="1">
        <path d="M120 0v520M300 0v520M480 0v520M660 0v520" />
        <path d="M0 120h720M0 260h720M0 400h720" />
      </g>
      <path d="M0 402 720 390v130H0Z" fill="#0d1210" />
      <path d="M0 430h720M0 458h720M0 486h720" stroke="#3d453e" strokeWidth="2" opacity=".45" />

      <g className="ForgeGrindstone__backProps" opacity=".72">
        <path d="M548 150h132v12H548zM566 162v84m58-84v84" stroke="#6e5335" strokeWidth="6" />
        <path d="M556 178h116v70H556z" fill="#1a2220" stroke="#705b3c" strokeWidth="3" />
        <path d="M568 190h34v14h-34zm50 0h34v14h-34zm-50 24h34v14h-34zm50 0h34v14h-34z" fill="#59645c" opacity=".7" />
        <path d="M584 262v58m34-58v58" stroke="#5f6256" strokeWidth="4" />
        <path d="M438 100h9v118h-9zM462 100h5v96h-5z" fill="#7a5b38" />
        <path d="M438 218h34l8 16h-48Z" fill="#8a6239" />
      </g>

      <ellipse className="ForgeGrindstone__glow" cx="270" cy="320" rx="280" ry="190" fill="url(#fgGlow)" filter="url(#fgSoft)" />

      <g className="ForgeGrindstone__frame">
        <path d="M116 404 196 176h22L152 430Z" fill="url(#fgRust)" stroke="#2c180f" strokeWidth="4" />
        <path d="M382 404 294 176h-20l70 254Z" fill="#4a281a" stroke="#2c180f" strokeWidth="4" />
        <path d="M120 382h256v18H120zM150 326h202v14H150z" fill="url(#fgRust)" stroke="#2c180f" strokeWidth="3" />
        <path d="M198 236h44v28h-44z" fill="#714029" stroke="#2c180f" strokeWidth="3" />
        <path d="M396 278h16v152h-16zM370 430h104v16H370z" fill="url(#fgRust)" stroke="#2c180f" strokeWidth="3" />
        <path d="M346 268h116l26 24-18 18H342Z" fill="url(#fgWood)" stroke="#2b170e" strokeWidth="4" />
        <path d="M358 272h86l18 18-10 10H352Z" fill="#b47947" opacity=".56" />
        <path d="M432 300v130m-56-130v130" stroke="#4a281a" strokeWidth="8" />
        <path d="M114 430 80 488h-24l32-58Z" fill="url(#fgRust)" stroke="#2c180f" strokeWidth="4" />
        <path d="M306 430 352 488h24l-46-58Z" fill="#4a281a" stroke="#2c180f" strokeWidth="4" />
        <path d="M214 424 264 486h20l-46-62Z" fill="url(#fgRust)" stroke="#2c180f" strokeWidth="4" />
        <path d="M200 486h170v12H200z" fill="#281810" />
        <path d="M242 398h16v98h-16z" fill="url(#fgRust)" stroke="#2c180f" strokeWidth="3" />
        <path d="M258 428h74v14h-74z" fill="url(#fgWood)" stroke="#2c180f" strokeWidth="3" />
        <path d="M268 442h52v8h-52z" fill="#2a1910" />
      </g>

      <g className="ForgeGrindstone__trough">
        <path d="M72 384h148v78H72z" fill="#4d2c1c" stroke="#28170f" strokeWidth="4" />
        <path d="M82 396h128v48H82z" fill="#2f5859" />
        <path d="M86 408h120v24H86z" fill="#4f8484" opacity=".7" />
        <path d="M82 396h128" stroke="#937149" strokeWidth="3" />
        <path d="M90 444h112" stroke="#6d5033" strokeWidth="3" />
        <circle cx="112" cy="420" r="3" fill="#8ab4ad" opacity=".5" />
        <circle cx="158" cy="432" r="2" fill="#8ab4ad" opacity=".5" />
      </g>

      <g className="ForgeGrindstone__wheel">
        <circle cx="230" cy="252" r="112" fill="#4d5148" />
        <circle cx="230" cy="252" r="104" fill="url(#fgStone)" stroke="#393d36" strokeWidth="7" />
        <circle cx="230" cy="252" r="78" fill="none" stroke="#666a5f" strokeWidth="3" opacity=".65" />
        <circle cx="230" cy="252" r="52" fill="none" stroke="#777b6d" strokeWidth="2" opacity=".45" />
        <g className="ForgeGrindstone__spokes">
          <path d="M230 150v204M128 252h204M157 179l146 146M303 179 157 325" stroke="#6e4a35" strokeWidth="7" opacity=".92" />
          <path d="M230 160v184M138 252h184M166 186l128 128M294 186 166 314" stroke="#a66c45" strokeWidth="2" opacity=".5" />
        </g>
        <circle cx="230" cy="252" r="20" fill="#5d3423" stroke="#2c1911" strokeWidth="4" />
        <circle cx="230" cy="252" r="9" fill="#c08450" />
        <circle cx="230" cy="252" r="4" fill="#4a2819" />
        <path d="M144 188q28-32 70-38" stroke="#e0dcc4" strokeWidth="5" opacity=".5" fill="none" />
        <path d="M310 318q-26 24-60 30" stroke="#5f6358" strokeWidth="5" opacity=".42" fill="none" />
      </g>

      <g className="ForgeGrindstone__toolrest">
        <path d="M322 288h94v14h-94z" fill="url(#fgRust)" stroke="#2c180f" strokeWidth="3" />
        <path d="M402 302h12v86h-12z" fill="#4a281a" stroke="#2c180f" strokeWidth="3" />
      </g>

      <g className="ForgeGrindstone__blade" style={{ transform: `rotate(${bladeAngle}deg)` }}>
        <g transform="translate(838 0) scale(-1 1)">
          <path d="M330 240h164l18 10-18 10H330Z" fill="url(#fgBlade)" stroke="#252d29" strokeWidth="4" />
          <path d="M338 246h148l10 4-10 4H338Z" fill="#eef0df" opacity=".42" />
          <path d="M330 228h22v44h-22z" fill="#6b4328" stroke="#2c1911" strokeWidth="3" />
          <path d="M352 224h36v52h-36z" fill="url(#fgWood)" stroke="#2c1911" strokeWidth="3" />
          <path d="M388 234h20v32h-20z" fill="#c99656" />
          <path d="M408 242h16v16h-16z" fill="#5f3a23" />
        </g>
      </g>

      <g className="ForgeGrindstone__sparks">
        <circle cx="330" cy="250" r="3.4" fill="#ffe5a0" />
        <circle cx="344" cy="236" r="2.6" fill="#ffc46c" />
        <circle cx="318" cy="266" r="2.2" fill="#fff0b6" />
        <circle cx="356" cy="262" r="2" fill="#ffd47c" />
      </g>

      <path d="M0 508h720" stroke="#8b6a45" strokeWidth="2" opacity=".32" />
    </svg>
  );
};

type GrindZoneSource = {
  active: boolean;
  moving: boolean;
  center: number;
  amplitude: number;
  halfWidth: number;
  phase: number;
  speed: number;
  run?: number | string;
  snapshotAt: number;
};

type GrindZoneCorrection = {
  offset: number;
  at: number;
};

const GRIND_ZONE_CORRECTION_MS = 140;
const GRIND_ZONE_RENDER_INTERVAL_MS = 16;
const GRIND_ZONE_SNAP_DEGREES = 60;

const wrapDegrees = (value: number) => ((value % 360) + 360) % 360;

const wrapDegreeDelta = (value: number) => {
  const wrapped = wrapDegrees(value);
  return wrapped > 180 ? wrapped - 360 : wrapped;
};

const correctionDegreesAt = (
  correction: { current: GrindZoneCorrection },
  at: number,
) => {
  const current = correction.current;
  if (!current.offset) {
    return 0;
  }
  const progress = (at - current.at) / GRIND_ZONE_CORRECTION_MS;
  if (progress >= 1) {
    correction.current = { offset: 0, at };
    return 0;
  }
  return current.offset * (1 - Math.max(0, progress));
};

const grindZoneSignature = (snapshot: GrindZoneSource) =>
  `${snapshot.snapshotAt}|${snapshot.active ? 1 : 0}|${snapshot.moving ? 1 : 0}|${snapshot.run ?? ''}|${snapshot.center}|${snapshot.amplitude}|${snapshot.halfWidth}|${snapshot.phase}|${snapshot.speed}`;

const useLiveGrindZone = (
  source: MutableRefObject<GrindZoneSource>,
  initialMin: number,
  initialMax: number,
) => {
  const [bounds, setBounds] = useState({ min: initialMin, max: initialMax });
  const rendered = useRef({ min: initialMin, max: initialMax });
  const anchor = useRef({
    phase: source.current.phase,
    at: source.current.snapshotAt,
    speed: source.current.speed,
    snapshotAt: source.current.snapshotAt,
    active: source.current.active,
    moving: source.current.moving,
    run: source.current.run,
  });
  const correction = useRef<GrindZoneCorrection>({ offset: 0, at: -Infinity });
  const startLoop = useRef<() => void>(() => {});
  const idleSignature = useRef<string | null>(null);

  useEffect(() => {
    let frame = 0;
    let lastRender = 0;
    const tick = (now: number) => {
      frame = 0;
      const snapshot = source.current;
      if (snapshot.snapshotAt !== anchor.current.snapshotAt) {
        const restarted =
          !snapshot.active ||
          !snapshot.moving ||
          !anchor.current.active ||
          !anchor.current.moving ||
          snapshot.run !== anchor.current.run;
        const elapsed = Math.max(0, (snapshot.snapshotAt - anchor.current.at) / 1000);
        const predicted =
          anchor.current.phase +
          anchor.current.speed * elapsed +
          correctionDegreesAt(correction, snapshot.snapshotAt);
        const offset = wrapDegreeDelta(snapshot.phase - predicted);
        if (restarted || Math.abs(offset) > GRIND_ZONE_SNAP_DEGREES) {
          correction.current = { offset: 0, at: snapshot.snapshotAt };
        } else {
          correction.current = { offset, at: snapshot.snapshotAt };
        }
        anchor.current = {
          phase: snapshot.phase,
          at: snapshot.snapshotAt,
          speed: snapshot.moving ? snapshot.speed : 0,
          snapshotAt: snapshot.snapshotAt,
          active: snapshot.active,
          moving: snapshot.moving,
          run: snapshot.run,
        };
      }

      let center = snapshot.center;
      if (snapshot.active && snapshot.moving) {
        const phase =
          anchor.current.phase +
          anchor.current.speed * Math.max(0, (now - anchor.current.at) / 1000) +
          correctionDegreesAt(correction, now);
        center += Math.sin((phase * Math.PI) / 180) * snapshot.amplitude;
      }
      const next = {
        min: clamp(center - snapshot.halfWidth, 0, 100),
        max: clamp(center + snapshot.halfWidth, 0, 100),
      };
      if (now - lastRender >= GRIND_ZONE_RENDER_INTERVAL_MS) {
        lastRender = now;
        if (
          Math.abs(next.min - rendered.current.min) > 0.02 ||
          Math.abs(next.max - rendered.current.max) > 0.02
        ) {
          rendered.current = next;
          setBounds(next);
        }
      }
      const animating =
        snapshot.active &&
        snapshot.moving &&
        snapshot.amplitude !== 0 &&
        (anchor.current.speed !== 0 || Boolean(correction.current.offset));
      const pendingRender =
        Math.abs(next.min - rendered.current.min) > 0.02 ||
        Math.abs(next.max - rendered.current.max) > 0.02;
      if (animating || pendingRender) {
        frame = requestAnimationFrame(tick);
      } else {
        idleSignature.current = grindZoneSignature(snapshot);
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
    if (grindZoneSignature(source.current) !== idleSignature.current) {
      startLoop.current();
    }
  });

  return bounds;
};

export const ForgeGrindstone = () => {
  const { act, data } = useBackend<any>();
  const dispatch = useDispatch();
  const {
    active = false,
    progress = 0,
    pass = 1,
    passes = 5,
    target_min = 35,
    target_max = 65,
    skill = 0,
    message,
    finished = false,
    last_result = 0,
    accuracy = 0,
    weapon = null,
    zone = null,
    can_operate = true,
  } = data;

  const [angle, setAngle] = useState(50);
  const [holding, setHolding] = useState(false);
  const angleRef = useRef(50);
  const activeRef = useRef(false);
  activeRef.current = !!active;
  const lastPointerMove = useRef(0);
  const hasWeapon = Boolean(weapon);
  const dataRef = useRef(data);
  const snapshotAt = useRef(performance.now());
  if (dataRef.current !== data) {
    dataRef.current = data;
    snapshotAt.current = performance.now();
  }
  const zoneSource = useRef<GrindZoneSource>({
    active: false,
    moving: false,
    center: 50,
    amplitude: 0,
    halfWidth: (target_max - target_min) / 2,
    phase: 0,
    speed: 22,
    snapshotAt: snapshotAt.current,
  });
  zoneSource.current = {
    active: !!active,
    moving: !!zone?.moving,
    center: zone?.center ?? 50,
    amplitude: zone?.amplitude ?? 0,
    halfWidth: zone?.half_width ?? Math.max(0, (target_max - target_min) / 2),
    phase: zone?.phase ?? 0,
    speed: zone?.speed ?? 22,
    run: zone?.run,
    snapshotAt: snapshotAt.current,
  };
  const displayZone = useLiveGrindZone(zoneSource, target_min, target_max);

  useEffect(() => {
    if (!holding) {
      return;
    }
    if (!can_operate) {
      setHolding(false);
      return;
    }
    const timer = window.setInterval(() => {
      if (!activeRef.current) {
        act('start');
      }
      act('grind', { angle: Math.round(angleRef.current) });
    }, 250);
    return () => window.clearInterval(timer);
  }, [holding, can_operate]);

  useEffect(() => {
    if (holding && (!weapon || finished || weapon?.sharpened)) {
      setHolding(false);
      act('stop');
    }
  }, [holding, weapon, finished]);

  useEffect(() => {
    const release = () => {
      if (holding) {
        setHolding(false);
        act('stop');
      }
    };
    window.addEventListener('mouseup', release);
    return () => window.removeEventListener('mouseup', release);
  }, [holding]);

  const beginWindowDrag = (event: MouseEvent<HTMLElement>) => {
    if (event.button !== 0) {
      return;
    }
    const target = event.target as HTMLElement;
    if (target.closest('button, .Button, input, a')) {
      return;
    }
    dragStartHandler(event);
  };

  const setPointerAngle = (event: MouseEvent<HTMLDivElement>) => {
    const now = performance.now();
    if (now - lastPointerMove.current < 33) {
      return;
    }
    lastPointerMove.current = now;
    const rect = event.currentTarget.getBoundingClientRect();
    const next = clamp(((rect.bottom - event.clientY) / rect.height) * 100, 0, 100);
    angleRef.current = next;
    setAngle(next);
  };

  const beginGrind = () => {
    if (!can_operate || !weapon || finished || active || weapon.sharpened) {
      return;
    }
    setHolding(true);
    act('start');
  };

  const endGrind = () => {
    if (holding) {
      setHolding(false);
      act('stop');
    }
  };

  const targetHeight = Math.max(0, displayZone.max - displayZone.min);
  const targetTop = 100 - displayZone.max;
  const angleDegrees = Math.round(20 + (angle / 100) * 50);
  const targetDegreesMin = Math.round(20 + (displayZone.min / 100) * 50);
  const targetDegreesMax = Math.round(20 + (displayZone.max / 100) * 50);

  return (
    <Window width={880} height={600} theme="ntos">
      <Window.Content fitted scrollable={false}>
        <div
          className={`ForgeGrindstone ${holding ? 'is-holding' : ''} ${
            hasWeapon ? 'has-weapon' : 'is-empty'
          }`}>
          <header className="ForgeGrindstone__head" onMouseDown={beginWindowDrag}>
            <div className="ForgeGrindstone__brand">
              <span className="ForgeGrindstone__mark">
                <svg viewBox="0 0 32 32" aria-hidden="true">
                  <circle cx="16" cy="16" r="10" fill="currentColor" />
                  <circle cx="16" cy="16" r="4" fill="#1b211e" />
                  <path d="M16 2v5M16 25v5M2 16h5M25 16h5" stroke="currentColor" strokeWidth="2" />
                </svg>
              </span>
              <div>
                <b>Точильный станок</b>
              </div>
            </div>
            <div className="ForgeGrindstone__gauges">
              <i>
                <span>МАСТЕРСТВО</span>
                <b>{skill}<small> / 20</small></b>
              </i>
              <i>
                <span>УГОЛ</span>
                <b>{hasWeapon ? `${angleDegrees}°` : '—'}</b>
              </i>
              <i>
                <span>КРОМКА</span>
                <b>
                  {hasWeapon ? (
                    <>
                      {Math.round(progress)}
                      <small>%</small>
                    </>
                  ) : (
                    '—'
                  )}
                </b>
              </i>
            </div>
            <span className="ForgeGrindstone__dragGrip" />
            <Button className="ForgeGrindstone__close" icon="xmark" onClick={() => dispatch(backendSuspendStart())} />
          </header>

          <main className="ForgeGrindstone__layout">
            <section
              className="ForgeGrindstone__stage"
              onMouseMove={hasWeapon ? setPointerAngle : undefined}
              onMouseDown={(event) => {
                if (!hasWeapon) {
                  return;
                }
                event.preventDefault();
                beginGrind();
              }}
              onMouseUp={endGrind}
              onMouseLeave={endGrind}>
              <GrindstoneArt angle={angle} active={holding || active} />

              {hasWeapon ? (
                <>
                  <div className="ForgeGrindstone__angleBar" title="Двигайте мышью вверх или вниз">
                    <span>УГОЛ</span>
                    <div>
                      <i style={{ top: `${targetTop}%`, height: `${targetHeight}%` }} />
                      <b style={{ top: `${100 - angle}%` }} />
                    </div>
                    <em>{targetDegreesMin}–{targetDegreesMax}°</em>
                  </div>

                  <div className="ForgeGrindstone__progress">
                    <span>
                      УЧАСТОК {pass}/{passes}
                    </span>
                    <div>
                      <i style={{ width: `${progress}%` }} />
                    </div>
                    <em>{Math.round(progress)}%</em>
                  </div>
                </>
              ) : (
                <div className="ForgeGrindstone__empty">
                  <span className="ForgeGrindstone__emptyMark" aria-hidden="true">
                    <svg viewBox="0 0 32 32">
                      <path d="M4 25 21 8l4 4L8 29z" fill="currentColor" opacity=".8" />
                      <path d="M19 6l7 7-3 3-7-7z" fill="currentColor" />
                      <path d="M4 25l4 4" stroke="currentColor" strokeWidth="2" />
                    </svg>
                  </span>
                  <b>Вставьте кованое оружие</b>
                  <small>Возьмите клинок в руку и нажмите им по станку.</small>
                </div>
              )}

              {!!finished && (
                <div className="ForgeGrindstone__result">
                  <span>КРОМКА ДОВЕДЕНА</span>
                  <b>+{last_result} к силе</b>
                  <Button icon="hand" content="ЗАБРАТЬ КЛИНОК" onClick={() => act('eject')} />
                </div>
              )}
            </section>

            <aside className="ForgeGrindstone__side">
              <div className="ForgeGrindstone__scroll">
                <div className="ForgeGrindstone__weapon">
                  <span>НА СТАНКЕ</span>
                  {weapon ? (
                    <>
                      <b>{weapon.name}</b>
                      <em style={{ color: weapon.quality_color }}>{weapon.quality}</em>
                      <div className="ForgeGrindstone__weaponStats">
                        <i>
                          <span>СИЛА</span>
                          <b>{weapon.force}<small> / {weapon.max_force}</small></b>
                        </i>
                        <i>
                          <span>ТОЧНОСТЬ</span>
                          <b>{accuracy}%</b>
                        </i>
                      </div>
                      {!finished && (
                        <small>{weapon.sharpened ? 'Кромка уже доведена' : 'Кромка ждёт камня'}</small>
                      )}
                    </>
                  ) : (
                    <div className="ForgeGrindstone__weaponEmpty">
                      <b>Станок свободен</b>
                      <small>Возьмите кованое оружие в руку и нажмите по станку, чтобы закрепить клинок.</small>
                    </div>
                  )}
                </div>

                <div className="ForgeGrindstone__message">{message || 'Станок ждёт клинок.'}</div>
              </div>

              <div className="ForgeGrindstone__actions">
                <Button
                  className="ForgeGrindstone__primary"
                  icon="hand"
                  content={holding ? 'ТОЧИТЬ...' : 'УДЕРЖИВАТЬ'}
                  onMouseDown={(event) => {
                    event.preventDefault();
                    beginGrind();
                  }}
                  onMouseUp={endGrind}
                  onMouseLeave={endGrind}
                  disabled={!can_operate || !weapon || finished || weapon.sharpened}
                />
                <Button
                  className="ForgeGrindstone__ghost"
                  icon="eject"
                  content="СНЯТЬ КЛИНОК"
                  onClick={() => act('eject')}
                  disabled={!can_operate || !weapon}
                />
              </div>
            </aside>
          </main>
        </div>
      </Window.Content>
    </Window>
  );
};
