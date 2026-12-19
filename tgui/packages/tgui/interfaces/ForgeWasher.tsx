import './ForgeWasher.scss';

import { useDispatch } from 'common/redux';
import type { MouseEvent } from 'react';
import { useState } from 'react';

import { backendSuspendStart, useBackend } from '../backend';
import { Button } from '../components';
import { dragStartHandler } from '../drag';
import { Window } from '../layouts';
import { useSmoothedValue } from './useSmoothedValue';

const clampPct = (value: number) => Math.max(0, Math.min(100, value || 0));

const WasherNeedle = ({ pressure }: { pressure: number }) => {
  const displayPressure = useSmoothedValue(pressure);
  const needleAngle = -120 + (clampPct(displayPressure) / 100) * 240;
  return (
    <g transform={`rotate(${needleAngle} 526 260)`}>
      <path d="M526 260 526 224" stroke="#ffd98b" strokeWidth="5" strokeLinecap="round" />
    </g>
  );
};

const WasherArt = ({
  active,
  pressure,
  progress,
  targetMin,
  targetMax,
}: {
  active: boolean;
  pressure: number;
  progress: number;
  targetMin: number;
  targetMax: number;
}) => {
  const waterLevel = 42 + (clampPct(progress) / 100) * 18;
  const targetStartAngle = -120 + (clampPct(targetMin) / 100) * 240;
  const targetEndAngle = -120 + (clampPct(targetMax) / 100) * 240;
  const polar = (angle: number) => {
    const radians = (angle * Math.PI) / 180;
    return {
      x: 526 + 42 * Math.sin(radians),
      y: 260 - 42 * Math.cos(radians),
    };
  };
  const targetStart = polar(targetStartAngle);
  const targetEnd = polar(targetEndAngle);
  const targetLargeArc = targetEndAngle - targetStartAngle > 180 ? 1 : 0;
  const targetPath = `M ${targetStart.x} ${targetStart.y} A 42 42 0 ${targetLargeArc} 1 ${targetEnd.x} ${targetEnd.y}`;
  return (
    <svg
      className={`ForgeWasher__art ${active ? 'is-active' : ''}`}
      viewBox="86 0 548 536"
      role="img"
      aria-label="Промывочная ванна">
      <defs>
        <linearGradient id="fwWall" x1="0" x2="0" y1="0" y2="1">
          <stop stopColor="#253433" />
          <stop offset=".55" stopColor="#131d1c" />
          <stop offset="1" stopColor="#080d0d" />
        </linearGradient>
        <linearGradient id="fwSteel" x1="0" x2=".8" y1="0" y2="1">
          <stop stopColor="#aebfba" />
          <stop offset=".42" stopColor="#61736e" />
          <stop offset="1" stopColor="#27312f" />
        </linearGradient>
        <linearGradient id="fwWater" x1="0" x2="0" y1="0" y2="1">
          <stop stopColor="#8dd6d2" />
          <stop offset=".55" stopColor="#3c8f93" />
          <stop offset="1" stopColor="#194f57" />
        </linearGradient>
        <linearGradient id="fwBrass" x1="0" x2="1" y1="0" y2="1">
          <stop stopColor="#e0c07a" />
          <stop offset=".5" stopColor="#a87b3e" />
          <stop offset="1" stopColor="#5d4022" />
        </linearGradient>
        <radialGradient id="fwGlow">
          <stop stopColor="#8bd8da" stopOpacity=".45" />
          <stop offset=".55" stopColor="#3c8f93" stopOpacity=".14" />
          <stop offset="1" stopColor="#1d5f66" stopOpacity="0" />
        </radialGradient>
        <filter id="fwSoft" x="-40%" y="-40%" width="180%" height="180%">
          <feGaussianBlur stdDeviation="10" />
        </filter>
      </defs>

      <rect width="720" height="520" fill="url(#fwWall)" />
      <g opacity=".18" stroke="#94aaa3" strokeWidth="1">
        <path d="M120 0v520M280 0v520M440 0v520M600 0v520" />
        <path d="M0 110h720M0 250h720M0 390h720" />
      </g>
      <path d="M0 400 720 388v132H0Z" fill="#0b1111" />
      <path d="M0 430h720M0 462h720" stroke="#33413e" strokeWidth="2" opacity=".55" />

      <ellipse
        cx="330"
        cy="404"
        rx="258"
        ry="54"
        fill="url(#fwGlow)"
        opacity={active ? 0.8 : 0.36}
        filter="url(#fwSoft)"
      />

      <g className="ForgeWasher__pipes">
        <path d="M532 186h98v24h-98zM606 186v112h24V186z" fill="url(#fwSteel)" stroke="#202c2b" strokeWidth="4" />
        <path d="M588 298h58v72h-58z" fill="#24302e" stroke="#6c817b" strokeWidth="4" />
        <circle cx="617" cy="334" r="24" fill="none" stroke="url(#fwBrass)" strokeWidth="7" />
        <path d="M617 312v44M595 334h44" stroke="#a67b3f" strokeWidth="4" />
        <path d="M545 214v96m-18-96v96" stroke="#4c5c58" strokeWidth="4" />
      </g>

      <g className="ForgeWasher__vat">
        <path d="M104 176h430v236l-34 34H138l-34-34Z" fill="url(#fwSteel)" stroke="#1d2928" strokeWidth="7" />
        <path d="M116 190h406v210H116Z" fill="#111c1d" stroke="#667a74" strokeWidth="5" />
        <path d="M126 202h386v184H126Z" fill="#0a1213" />
        <rect
          x="126"
          y={510 - waterLevel * 4.6}
          width="386"
          height={waterLevel * 4.6}
          fill="url(#fwWater)"
          opacity=".82"
        />
        <ellipse
          cx="319"
          cy={510 - waterLevel * 4.6}
          rx="193"
          ry="15"
          fill="#9fe1dd"
          opacity={active ? 0.54 : 0.32}
        />
        <path d="M126 202h386" stroke="#c0d2ca" strokeWidth="4" opacity=".45" />
        <path d="M104 164h430v26H104z" fill="url(#fwSteel)" stroke="#1d2928" strokeWidth="5" />
        <path d="M122 154h394v16H122z" fill="#8ca39c" stroke="#2a3734" strokeWidth="4" />
        <path d="M96 404h446v22H96z" fill="#394946" stroke="#1c2726" strokeWidth="4" />
        <path d="M122 426h78v18h-78zm358 0h78v18h-78z" fill="#26322f" />
        <path d="M250 430h134v20H250z" fill="url(#fwBrass)" stroke="#4a321d" strokeWidth="3" />
      </g>

      <g className="ForgeWasher__gauge">
        <circle cx="526" cy="260" r="48" fill="#132020" stroke="url(#fwBrass)" strokeWidth="7" />
        <circle cx="526" cy="260" r="34" fill="none" stroke="#51706c" strokeWidth="3" strokeDasharray="3 6" />
        <path
          className="ForgeWasher__gaugeTarget"
          d={targetPath}
          fill="none"
          stroke="#7ad7a0"
          strokeWidth="7"
          strokeLinecap="round"
        />
        <WasherNeedle pressure={pressure} />
        <circle cx="526" cy="260" r="7" fill="#e6c37b" />
      </g>

      <g className="ForgeWasher__bubbles">
        <circle cx="214" cy="342" r="5" />
        <circle cx="268" cy="318" r="3.4" />
        <circle cx="338" cy="352" r="7" />
        <circle cx="392" cy="324" r="3" />
        <circle cx="442" cy="346" r="5.5" />
        <circle cx="298" cy="372" r="2.6" />
      </g>

      <g className="ForgeWasher__sparkles">
        <path d="M196 286h4v14h-4zm-5 5h14v4h-14z" fill="#d8f6f2" />
        <path d="M438 272h3v10h-3zm-4 4h11v3h-11z" fill="#bde8e4" />
      </g>

      <path d="M0 508h720" stroke="#8b6a45" strokeWidth="2" opacity=".3" />
    </svg>
  );
};

export const ForgeWasher = () => {
  const { act, data } = useBackend<any>();
  const dispatch = useDispatch();
  const {
    active = false,
    pressure = 50,
    target_min = 46,
    target_max = 64,
    progress = 0,
    skill = 0,
    points = 0,
    message,
    water = 0,
    beer = 0,
    water_max = 0,
    purity = 0,
    max_purity = 2,
    can_start = false,
    ingots = [],
  } = data;

  const [helpOpen, setHelpOpen] = useState(false);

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

  const liquid = water + beer;
  const liquidPct = water_max ? Math.max(0, Math.min(100, (liquid / water_max) * 100)) : 0;
  const purityStars = '◆'.repeat(Math.max(0, Math.min(max_purity, purity)));
  const allClean = ingots.length > 0 && ingots.every((ingot: any) => ingot.purity >= max_purity);

  return (
    <Window width={940} height={640} theme="ntos">
      <Window.Content fitted scrollable={false}>
        <div className="ForgeWasher">
          <header className="ForgeWasher__head" onMouseDown={beginWindowDrag}>
            <div className="ForgeWasher__brand">
              <span className="ForgeWasher__mark">
                <svg viewBox="0 0 32 32" aria-hidden="true">
                  <path d="M6 11h20v17H6z" fill="currentColor" />
                  <path d="M4 8h24v4H4z" fill="currentColor" opacity=".7" />
                  <path d="M10 18h12v10H10z" fill="#1b2b2a" />
                </svg>
              </span>
              <div>
                <b>Промывочная ванна</b>
              </div>
            </div>

            <div className="ForgeWasher__gauges">
              <i>
                <span>МАСТЕРСТВО</span>
                <b>
                  {skill}
                  <small> / 20</small>
                </b>
              </i>
              <i title={`Вода: ${Math.round(water)} · Пиво: ${Math.round(beer)}`}>
                <span>ЖИДКОСТЬ</span>
                <b>
                  {Math.round(liquid)}
                  <small> / {water_max}</small>
                </b>
                <em>
                  <u style={{ width: `${liquidPct}%` }} />
                </em>
              </i>
              <i>
                <span>ЧИСТОТА</span>
                <b>{purityStars || '—'}</b>
                <small>
                  {purity}/{max_purity}
                </small>
              </i>
              <i>
                <span>ОЧКИ</span>
                <b>{points}</b>
              </i>
            </div>

            <span className="ForgeWasher__dragGrip" />
            <Button className="ForgeWasher__close" icon="xmark" onClick={() => dispatch(backendSuspendStart())} />
          </header>

          <main className="ForgeWasher__layout">
            <section className="ForgeWasher__stage">
              <WasherArt
                active={active}
                pressure={pressure}
                progress={progress}
                targetMin={target_min}
                targetMax={target_max}
              />

              <div className="ForgeWasher__progress">
                <span>ОЧИСТКА</span>
                <div>
                  <i style={{ width: `${Math.max(0, Math.min(100, progress))}%` }} />
                </div>
                <em>{Math.round(progress)}%</em>
              </div>
            </section>

            <aside className="ForgeWasher__side">
              <div className="ForgeWasher__slotsHead">
                <span>В ВАННЕ</span>
              </div>

              <div className="ForgeWasher__slots">
                {[0, 1, 2].map((slot) => {
                  const ingot = ingots[slot];
                  return (
                    <div key={slot} className={`ForgeWasher__slot ${ingot ? 'is-loaded' : ''}`}>
                      {ingot ? (
                        <>
                          <b>{ingot.material}</b>
                          <small>{ingot.form}</small>
                          <em>
                            <i style={{ width: `${(ingot.purity / Math.max(1, ingot.purity_max)) * 100}%` }} />
                          </em>
                          <span>
                            {ingot.quality} · {ingot.purity_name}
                          </span>
                        </>
                      ) : (
                        <span className="is-empty">пусто</span>
                      )}
                    </div>
                  );
                })}
              </div>

              <button
                type="button"
                className={`ForgeWasher__helpToggle ${helpOpen ? 'is-open' : ''}`}
                onClick={() => setHelpOpen((value) => !value)}>
                КАК ПРОМЫВАТЬ
                <span>{helpOpen ? '−' : '+'}</span>
              </button>

              {helpOpen && (
                <>
                  <div className="ForgeWasher__guide">
                    <ol>
                      <li>Загрузите слитки и залейте воду.</li>
                      <li>Запустите ванну и качайте насос.</li>
                      <li>Держите давление в зелёной зоне, пока шкала очистки не заполнится.</li>
                      <li>5 ед. моющего средства ускоряют очистку на 25%.</li>
                    </ol>
                  </div>

                  <div className="ForgeWasher__tip">
                    <b>ЗАЧЕМ ЭТО</b>
                    <span>Чистота 2/2 нужна для уникальных чертежей и повышает качество ковки.</span>
                  </div>
                </>
              )}

              <div className="ForgeWasher__message">{message || 'Ванна ждёт слитки и воду.'}</div>

              <div className="ForgeWasher__actions">
                {active ? (
                  <Button
                    className="ForgeWasher__primary"
                    icon="water"
                    content="КАЧАТЬ"
                    onClick={() => act('pump')}
                  />
                ) : (
                  <Button
                    className="ForgeWasher__primary"
                    icon="play"
                    content={allClean ? 'ВСЁ ОЧИЩЕНО' : 'НАЧАТЬ ПРОМЫВКУ'}
                    onClick={() => act('start')}
                    disabled={!can_start || allClean}
                  />
                )}
                <Button
                  className="ForgeWasher__ghost"
                  icon="eject"
                  content="СНЯТЬ СЛИТКИ"
                  onClick={() => act('eject')}
                  disabled={active || !ingots.length}
                />
              </div>
            </aside>
          </main>
        </div>
      </Window.Content>
    </Window>
  );
};
