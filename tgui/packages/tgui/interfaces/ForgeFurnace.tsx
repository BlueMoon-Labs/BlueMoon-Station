import './ForgeFurnace.scss';
import './ForgeFurnaceSkin.scss';

import { useDispatch } from 'common/redux';
import type { MouseEvent } from 'react';
import { memo, useRef, useState } from 'react';

import { backendSuspendStart, useBackend } from '../backend';
import { Button } from '../components';
import { dragStartHandler } from '../drag';
import { Window } from '../layouts';
import type { ForgeTimerSource } from './ForgeTimer';
import { ForgeTimer } from './ForgeTimer';
import { SmoothNeedle } from './SmoothNeedle';
import type { SmoothNeedleSource } from './useSmoothNeedle';

const FurnaceArt = memo(({
  phase,
  color,
  fill = 0,
  mold = 'ingot',
  heat = 0,
}: {
  phase: string;
  color: string;
  fill?: number;
  mold?: string;
  heat?: number;
}) => {
  const hot = phase === 'smelting' || phase === 'ready' || phase === 'pouring';
  const moldFillX = mold === 'blade' ? 684 : mold === 'billet' ? 702 : 714;
  const moldFillWidth = mold === 'blade' ? 96 : mold === 'billet' ? 84 : 104;
  const glowOpacity = 0.18 + Math.min(1, Math.max(0, heat)) * 0.72;

  return (
    <svg className={`ForgeScene__art is-${phase}`} viewBox="0 0 1000 640" role="img" aria-label="Кузнечная печь">
      <defs>
        <linearGradient id="ffWall" x1="0" x2="0" y1="0" y2="1">
          <stop stopColor="#293334" />
          <stop offset=".55" stopColor="#182022" />
          <stop offset="1" stopColor="#0b1012" />
        </linearGradient>
        <linearGradient id="ffBrick" x1="0" x2="1" y1="0" y2="1">
          <stop stopColor="#8e5843" />
          <stop offset=".6" stopColor="#5f3a30" />
          <stop offset="1" stopColor="#362321" />
        </linearGradient>
        <linearGradient id="ffSteel" x1="0" x2=".8" y1="0" y2="1">
          <stop stopColor="#9eadaa" />
          <stop offset=".45" stopColor="#526360" />
          <stop offset="1" stopColor="#1c2829" />
        </linearGradient>
        <linearGradient id="ffFire" x1="0" x2="0" y1="1" y2="0">
          <stop stopColor="#b92f13" />
          <stop offset=".42" stopColor="#f06a22" />
          <stop offset=".78" stopColor="#ffb34d" />
          <stop offset="1" stopColor="#fff0b0" />
        </linearGradient>
        <linearGradient id="ffGold" x1="0" x2="1" y1="0" y2="1">
          <stop stopColor="#f5c277" />
          <stop offset=".55" stopColor="#c37a3c" />
          <stop offset="1" stopColor="#6e3b24" />
        </linearGradient>
        <radialGradient id="ffGlow">
          <stop stopColor="#ffb35c" stopOpacity=".8" />
          <stop offset=".42" stopColor="#f06422" stopOpacity=".28" />
          <stop offset="1" stopColor="#c53c13" stopOpacity="0" />
        </radialGradient>
        <linearGradient id="ffParchment" x1="0" x2="1" y1="0" y2="1">
          <stop stopColor="#efe3c6" />
          <stop offset="1" stopColor="#c9b78f" />
        </linearGradient>
        <filter id="ffSoft" x="-40%" y="-40%" width="180%" height="180%">
          <feGaussianBlur stdDeviation="9" />
        </filter>
      </defs>

      <rect width="1000" height="640" fill="url(#ffWall)" />
      <g opacity=".22" stroke="#80908b" strokeWidth="1">
        <path d="M0 96h1000M0 188h1000M0 280h1000M0 372h1000" />
        <path d="M120 0v640M290 0v640M460 0v640M630 0v640M800 0v640" />
      </g>
      <path d="M0 520 1000 504v136H0Z" fill="#101819" />
      <path d="M0 548h1000M0 584h1000" stroke="#3a4543" strokeWidth="2" opacity=".48" />

      <g className="ForgeScene__backProps" opacity=".85">
        <path d="M772 104h196v14H772zM806 118v54m64-54v54m64-54v54" stroke="#6b5a3c" strokeWidth="7" />
        <path d="M780 142h178v78H780Z" fill="#1d2626" stroke="#7b6847" strokeWidth="4" />
        <path d="M792 156h54v20h-54zm70 0h54v20h-54zm-70 32h54v20h-54zm70 0h54v20h-54z" fill="#54615d" opacity=".72" />
        <path d="M42 214h126v9H42zM62 178h88v36H62Z" fill="#1b2425" stroke="#64553c" strokeWidth="4" />
        <path d="M72 186h18v20H72zm28 0h18v20h-18zm28 0h18v20h-18z" fill="#8a9a93" opacity=".8" />
        <path d="M612 74v94m22-94v94m-66-128 44 104m-16-104-44 104" stroke="#576461" strokeWidth="6" strokeLinecap="round" />
        <circle cx="612" cy="178" r="16" fill="none" stroke="#8a744d" strokeWidth="5" />
        <circle cx="634" cy="178" r="16" fill="none" stroke="#8a744d" strokeWidth="5" />
      </g>

      <ellipse className="ForgeScene__floorGlow" cx="360" cy="518" rx="270" ry="52" fill="url(#ffGlow)" opacity={glowOpacity * 0.32} />
      <ellipse className="ForgeScene__ambientGlow" cx="366" cy="356" rx="316" ry="212" fill="url(#ffGlow)" opacity={hot ? glowOpacity : glowOpacity * 0.32} filter="url(#ffSoft)" />

      <g className="ForgeScene__smoke">
        <circle className="ForgeScene__smokePuff ForgeScene__smokePuff--one" cx="322" cy="76" r="17" fill="#b8b7a7" />
        <circle className="ForgeScene__smokePuff ForgeScene__smokePuff--two" cx="356" cy="50" r="13" fill="#c7c4b2" />
        <circle className="ForgeScene__smokePuff ForgeScene__smokePuff--three" cx="290" cy="44" r="10" fill="#a5aa9f" />
        <circle className="ForgeScene__smokePuff ForgeScene__smokePuff--four" cx="342" cy="28" r="8" fill="#d1cdb9" />
      </g>

      <g className="ForgeScene__body">
        <path d="M254 64h126v74H254z" fill="#4b4f49" stroke="#7c6544" strokeWidth="6" />
        <path d="M270 78h94v18h-94zm0 30h94v14h-94z" fill="#252d2d" opacity=".78" />
        <path d="M272 28h91v14h-91zM288 42h59v22h-59z" fill="#6e5b3d" />
        <path d="M118 150 190 84h366l76 66v354l-66 52H184l-66-52Z" fill="url(#ffBrick)" stroke="#b8815b" strokeWidth="7" />
        <path d="M160 170 220 116h308l54 54v240H160Z" fill="url(#ffSteel)" stroke="#637673" strokeWidth="5" />
        <path d="M138 204h64v244h-64zm402 0h64v244h-64z" fill="#1c272a" stroke="#b8815b" strokeWidth="6" />
        <path d="M221 120h292v20H221zM196 468h354v24H196z" fill="#171d1e" stroke="#8a6d46" strokeWidth="4" />
        <path d="M184 276h366v12H184zm0 68h366v10H184zm0 66h366v10H184z" fill="#9aa8a3" opacity=".3" />
        <path d="M214 302h306v146H214Z" fill="#090d0f" stroke="#748883" strokeWidth="7" />
        <path d="M232 318h270v116H232Z" fill="#120d0b" />
        <rect className="ForgeScene__chamberGlow" x="238" y="324" width="258" height="104" rx="24" fill={hot ? '#ff7a2f' : color} opacity={hot ? 0.64 : 0.16} />
        <rect className="ForgeScene__chamberMaterial" x="270" y="356" width="196" height="42" rx="14" fill={color} opacity={hot ? 1 : 0.34} />
        <path d="M214 302h306v16H214z" fill="#202b2c" stroke="#8b6d46" strokeWidth="3" />
        <path d="M244 104h248v10H244z" fill="#6b5738" />
        <circle cx="196" cy="238" r="7" fill="#b9985f" />
        <circle cx="536" cy="238" r="7" fill="#b9985f" />
        <circle cx="196" cy="414" r="7" fill="#b9985f" />
        <circle cx="536" cy="414" r="7" fill="#b9985f" />
        <g className="ForgeScene__gauge">
          <circle cx="470" cy="226" r="35" fill="#141c1d" stroke="#b9985f" strokeWidth="5" />
          <circle cx="470" cy="226" r="26" fill="none" stroke="#4d5e5b" strokeWidth="3" strokeDasharray="4 5" />
          <path d="M470 226 489 207" stroke="#ffba63" strokeWidth="5" strokeLinecap="round" />
          <circle cx="470" cy="226" r="5" fill="#ffd88c" />
        </g>
      </g>

      <g className="ForgeScene__fire">
        <path d="M236 470q22-94 55 0 24-134 57 0 22-96 55 0 22-74 50 0v18H236Z" fill="url(#ffFire)" />
        <path d="M278 470q14-56 32 0 14-78 34 0 14-54 30 0Z" fill="#fff1b8" opacity=".86" />
      </g>
      <path d="M210 478h314v18H210z" fill="#1b2221" stroke="#9a7a4d" strokeWidth="4" />
      <path d="M228 496h278v12H228z" fill="#9a7a4d" opacity=".55" />

      <g className="ForgeScene__sideProps">
        <path d="M62 456h74v70H62z" fill="#222b2b" stroke="#7e8c84" strokeWidth="4" />
        <path d="M62 474h74m-74 22h74" stroke="#a8946c" strokeWidth="4" />
        <path d="M86 526c4-22 16-38 32-38s28 16 32 38Z" fill="#232a28" stroke="#626d65" strokeWidth="3" />
        <path d="M98 510c5-14 12-22 20-22s15 8 20 22Z" fill="#a27042" opacity=".7" />
        <path d="M586 500h48v34h-48zm12-22h48v22h-48zm-12 52h96v16h-96z" fill="url(#ffSteel)" stroke="#b98f57" strokeWidth="3" />
        <path d="M668 462h18v104h-18z" stroke="#756244" strokeWidth="4" />
        <path d="M654 556h46v12h-46z" fill="#2b3230" />
      </g>

      <g className="ForgeScene__moldStand">
        <path d="M770 420h184v18H770z" fill="#2a3432" stroke="#9a7a4d" strokeWidth="4" />
        <path d="M792 438h140v92H792z" fill="#1a2222" stroke="#6d7a71" strokeWidth="4" />
        <path d="M804 452h116v14H804zm0 26h116v14H804zm0 26h116v14H804z" fill="#5e6b64" opacity=".7" />
        {mold === 'blade' ? (
          <path d="M674 470h126l18 18H694Z" fill="url(#ffGold)" opacity=".9" />
        ) : mold === 'billet' ? (
          <path d="M700 448h82l20 40H712Z" fill="url(#ffGold)" opacity=".9" />
        ) : (
          <path d="M692 458h98l22 30H704Z" fill="url(#ffGold)" opacity=".9" />
        )}
        <rect
          className="ForgeScene__moldFill"
          x={moldFillX}
          y={494 - Math.max(0, Math.min(18, fill * 0.18))}
          width={moldFillWidth}
          height={Math.max(0, Math.min(18, fill * 0.18))}
          rx="3"
          fill="url(#ffGold)"
          opacity=".92"
        />
        <path d="M648 446h26v42h-26z" fill="#27302f" stroke="#b98f57" strokeWidth="4" />
        <circle cx="661" cy="456" r="5" fill="#e5c07b" />
      </g>

      <path className="ForgeScene__gate" d="M650 438h64v20h-64z" fill="#3a4643" stroke="#d1a465" strokeWidth="4" />
      <path className="ForgeScene__stream" d="M714 458 Q764 476 816 498" fill="none" stroke="url(#ffGold)" strokeWidth="12" strokeLinecap="round" />

      <g className="ForgeScene__spark ForgeScene__spark--one">
        <circle cx="256" cy="330" r="5" fill="#ffe7a8" />
      </g>
      <g className="ForgeScene__spark ForgeScene__spark--two">
        <circle cx="500" cy="310" r="4" fill="#ffc466" />
      </g>
      <g className="ForgeScene__spark ForgeScene__spark--three">
        <circle cx="724" cy="476" r="4" fill="#fff1bd" />
      </g>
      <g className="ForgeScene__spark ForgeScene__spark--four">
        <circle cx="412" cy="286" r="3" fill="#ffd37c" />
      </g>

      <path d="M0 620h1000" stroke="#7f6846" strokeWidth="2" opacity=".28" />
    </svg>
  );
});

const MoldIcon = ({ form }: { form: string }) => (
  <svg viewBox="0 0 44 28" aria-hidden="true">
    {form === 'blade' ? (
      <path d="M4 17h28l8 5H8Z" fill="currentColor" opacity=".9" />
    ) : form === 'billet' ? (
      <path d="M10 8h22l6 16H14Z" fill="currentColor" opacity=".9" />
    ) : (
      <path d="M8 12h24l6 10H12Z" fill="currentColor" opacity=".9" />
    )}
  </svg>
);

// eslint-disable-next-line complexity
export const ForgeFurnace = () => {
  const { act, data } = useBackend<any>();
  const dispatch = useDispatch();
  const [onlyAvailable, setOnlyAvailable] = useState(false);
  const {
    progress = 0,
    selected,
    skill = 0,
    quality_cap_name,
    fuel = 0,
    max_fuel = 0,
    fuel_quality_name,
    temperature = 20,
    target_temperature = 800,
    good_heat = 80,
    bad_heat = 180,
    message,
    held,
    held_action,
    points = 0,
    phase = 'idle',
    pour = {},
    recipes = [],
    stored = {},
    last_quality,
    last_quality_value = 0,
    last_quality_color,
    last_result_fresh = false,
    last_result_name,
    mold = 'ingot',
    molds = [],
    selected_available = false,
    selected_blocked,
    upgrades = {},
  } = data;

  const dataRef = useRef(data);
  const snapshotAt = useRef(performance.now());
  if (dataRef.current !== data) {
    dataRef.current = data;
    snapshotAt.current = performance.now();
  }
  const timerSource = useRef<ForgeTimerSource>({
    timeLeft: 0,
    timeTotal: 1,
    resetKey: 'pour-0',
    snapshotAt: snapshotAt.current,
  });
  const pourNeedle = useRef<SmoothNeedleSource>({
    marker: 0,
    active: false,
    speed: 50,
    direction: 1,
    snapshotAt: snapshotAt.current,
  });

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

  const selectedRecipe = recipes.find((recipe) => recipe.id === selected);
  const visibleRecipes = (onlyAvailable
    ? recipes.filter((recipe) => recipe.available)
    : [...recipes]
  ).sort((a, b) => Number(b.available) - Number(a.available));
  const isBusy = phase !== 'idle';
  const isPouring = phase === 'pouring';
  const color = selectedRecipe?.color || '#cf9654';
  const heldLabel = held ? `В руке: ${held}` : 'В руке: пусто';
  const upgradeParts: string[] = [];
  if (upgrades.speed) {
    upgradeParts.push(`+${upgrades.speed}% скорость`);
  }
  if (upgrades.precision) {
    upgradeParts.push(`+${upgrades.precision} точность`);
  }
  if (upgrades.heating) {
    upgradeParts.push(`+${upgrades.heating} нагрев`);
  }
  const upgradeLabel = upgradeParts.length ? `Апгрейды: ${upgradeParts.join(' · ')}` : '';
  const targetWidth = Math.max(0, (pour.target_max || 0) - (pour.target_min || 0));
  const targetCenter = ((pour.target_min || 0) + (pour.target_max || 0)) / 2;
  const perfectWidth = targetWidth * 0.35;
  const perfectLeft = targetCenter - perfectWidth / 2;
  const heatDelta = Math.abs(temperature - target_temperature);
  const heatState = heatDelta <= good_heat ? 'perfect' : heatDelta <= bad_heat ? 'near' : 'wild';
  const heatRatio = Math.max(0, Math.min(1, temperature / 1200));
  const targetRatio = Math.max(0, Math.min(1, target_temperature / 1200));
  const heatBandLeft = Math.max(0, ((target_temperature - good_heat) / 1200) * 100);
  const heatBandWidth = Math.min(100 - heatBandLeft, ((good_heat * 2) / 1200) * 100);
  const fuelPct = max_fuel ? Math.max(0, Math.min(100, (fuel / max_fuel) * 100)) : 0;
  const pourRunKey = `pour-${pour.stage || 0}-${pour.run || 0}`;
  timerSource.current = {
    timeLeft: pour.time_left || 0,
    timeTotal: pour.time_total || 1,
    resetKey: pourRunKey,
    snapshotAt: snapshotAt.current,
  };
  pourNeedle.current = {
    marker: pour.position || 0,
    active: !!pour.active,
    speed: pour.speed || 50,
    direction: pour.direction || 1,
    resetKey: pourRunKey,
    snapshotAt: snapshotAt.current,
  };
  const qualityStars = '★'.repeat(Math.max(0, last_quality_value || 0));
  const qualityAccent =
    last_quality_value > 0 ? last_quality_color : last_quality_value < 0 ? '#a34d36' : '#9a7b45';
  const activeStep = selectedRecipe ? (selectedRecipe.available ? 2 : 1) : 0;
  const guidedStep = phase === 'pouring' || phase === 'ready' ? 3 : phase === 'smelting' ? 2 : activeStep;
  const steps = ['СПЛАВ', 'ШИХТА', 'ГОРН', 'РАЗЛИВ'];
  const primaryLabel = isPouring
    ? 'ПЕРЕКРЫТЬ СТРУЮ'
    : phase === 'ready'
      ? 'ОТКРЫТЬ ЗАСЛОНКУ'
      : phase === 'smelting'
        ? 'ПОДДУТЬ В ГОРН'
        : 'РАЗЖЕЧЬ ПЕЧЬ';
  const primaryAction = isPouring
    ? 'pour'
    : phase === 'ready'
      ? 'gate'
      : phase === 'smelting'
        ? 'stoke'
        : 'heat';
  const primaryDisabled = phase === 'idle' && (!selectedRecipe || !selected_available);
  const primaryHint = isPouring
    ? 'Остановите металл в зелёной зоне формы'
    : phase === 'ready'
      ? 'Металл готов к разливу'
      : phase === 'smelting'
        ? 'Держите жар ближе к цели'
        : selectedRecipe
          ? selected_available
            ? 'Запустить плавку'
            : selected_blocked
          : 'Сначала выберите сплав';

  return (
    <Window width={1180} height={740} theme="ntos">
      <Window.Content fitted scrollable={false}>
        <div className="ForgeScene">
          <header className="ForgeScene__rail" onMouseDown={beginWindowDrag}>
            <div className="ForgeScene__brand">
              <span className="ForgeScene__brandMark">
                <svg viewBox="0 0 32 32" aria-hidden="true">
                  <path d="M7 20h15v5H7zM10 12h9v8h-9zM15 6h6v6h-6z" fill="currentColor" />
                  <path d="M6 26h20" stroke="currentColor" strokeWidth="2" />
                </svg>
              </span>
              <div>
                <b>Печь и литейный двор</b>
              </div>
            </div>

            <div className="ForgeScene__gauges">
              <div className="ForgeScene__gaugeCell">
                <span>МАСТЕРСТВО</span>
                <b>
                  {skill}
                  <small> / 20</small>
                </b>
                <small>Потолок: {quality_cap_name || '—'}</small>
              </div>
              <div className="ForgeScene__gaugeCell ForgeScene__gaugeCell--fuel">
                <span>ТОПЛИВО</span>
                <b>
                  {fuel}
                  <small> / {max_fuel}</small>
                </b>
                <i>
                  <em style={{ width: `${fuelPct}%` }} />
                </i>
                <small>Качество: {fuel_quality_name || '—'}</small>
              </div>
              <div className={`ForgeScene__gaugeCell ForgeScene__heat is-${heatState}`}>
                <span>
                  ЖАР · ЦЕЛЬ {target_temperature}°
                </span>
                <b>
                  {temperature}
                  <small>°C</small>
                </b>
                <i className="ForgeScene__heatTrack">
                  <em style={{ width: `${heatRatio * 100}%` }} />
                  <u className="ForgeScene__heatBand" style={{ left: `${heatBandLeft}%`, width: `${heatBandWidth}%` }} />
                  <s className="ForgeScene__heatMarker" style={{ left: `${targetRatio * 100}%` }} />
                </i>
              </div>
            </div>

            <span className="ForgeScene__dragGrip" />
            <Button className="ForgeScene__close" icon="xmark" onClick={() => dispatch(backendSuspendStart())} />
          </header>

          <main className="ForgeScene__layout">
            <section className="ForgeScene__stage">
              <div className="ForgeScene__steps">
                {steps.map((label, index) => (
                  <div
                    key={label}
                    className={`ForgeScene__step ${index === guidedStep ? 'is-active' : ''} ${index < guidedStep ? 'is-done' : ''}`}>
                    <i>{index < guidedStep ? '✓' : index + 1}</i>
                    <span>{label}</span>
                  </div>
                ))}
                <em className={`ForgeScene__phase is-${phase}`}>
                  {phase === 'pouring' ? 'РАЗЛИВ' : phase === 'ready' ? 'ГОТОВО' : phase === 'smelting' ? 'ПЛАВКА' : 'ОЖИДАНИЕ'}
                </em>
              </div>

              <div className="ForgeScene__canvas">
                <FurnaceArt
                  phase={phase}
                  color={color}
                  fill={Math.round(pour.position || 0)}
                  mold={mold}
                  heat={Math.round(heatRatio * 100) / 100}
                />

                <button
                  type="button"
                  className={`ForgeScene__zone ForgeScene__zone--fuel ${held_action === 'fuel' && !isBusy ? 'is-hint' : ''}`}
                  title="Загрузить топливо из руки"
                  onClick={() => act('fuel')}
                  disabled={isBusy}>
                  <span>ТОПЛИВО</span>
                </button>
                <button
                  type="button"
                  className={`ForgeScene__zone ForgeScene__zone--chamber ${held_action === 'chamber' && !isBusy ? 'is-hint' : ''}`}
                  title="Загрузить шихту, реагенты или газ из руки"
                  onClick={() => act('chamber')}
                  disabled={isBusy}>
                  <span>КАМЕРА</span>
                </button>
                <button
                  type="button"
                  className="ForgeScene__zone ForgeScene__zone--fire"
                  title="Поддуть в горн"
                  onClick={() => act('stoke')}
                  disabled={phase === 'pouring' || phase === 'ready'}>
                  <span>ГОРН</span>
                </button>
                <button
                  type="button"
                  className="ForgeScene__zone ForgeScene__zone--gate"
                  title="Открыть заслонку и начать разлив"
                  onClick={() => act('gate')}
                  disabled={phase !== 'ready'}>
                  <span>ЗАСЛОНКА</span>
                </button>

                {phase === 'smelting' && (
                  <div className="ForgeScene__overlay ForgeScene__overlay--smelt">
                    <div className="ForgeScene__overlayTop">
                      <span>ПЛАВКА ИДЁТ</span>
                      <b>{Math.floor(progress)}%</b>
                    </div>
                    <div className="ForgeScene__bar">
                      <i style={{ width: `${Math.min(100, progress)}%` }} />
                    </div>
                    <small>Поддувайте, чтобы температура держалась у цели</small>
                  </div>
                )}

                {isPouring && (
                  <div className="ForgeScene__overlay ForgeScene__overlay--pour">
                    <div className="ForgeScene__overlayTop">
                      <span>ЗАЛИВКА ФОРМЫ · {moldLabelFromId(mold)}</span>
                      <b>{Math.round(pour.position || 0)}%</b>
                    </div>
                    <div className="ForgeScene__instruction">
                      <span>Перекройте струю в зелёной зоне</span>
                      <em>Яркая — идеально</em>
                    </div>
                    <div className="ForgeScene__pourTrack">
                      <div
                        className="ForgeScene__pourTarget"
                        style={{ left: `${pour.target_min || 0}%`, width: `${targetWidth}%` }}
                      />
                      <div
                        className="ForgeScene__pourPerfect"
                        style={{ left: `${perfectLeft}%`, width: `${perfectWidth}%` }}
                      />
                      <SmoothNeedle className="ForgeScene__pourNeedle" source={pourNeedle} />
                    </div>
                    <div className="ForgeScene__trackLabels">
                      <span className="is-good">ХОРОШО</span>
                      <span className="is-perfect">ИДЕАЛЬНО</span>
                    </div>
                    <div className="ForgeScene__overlayBottom">
                      <ForgeTimer
                        source={timerSource}
                        lowAt={3}
                        className="ForgeScene__countdown"
                      />
                      <span className="ForgeScene__pips">
                        {(pour.results || []).map((result, index) => (
                          <i key={index} data-result={result}>
                            {result > 0 ? '✦' : result === 0 ? '·' : '×'}
                          </i>
                        ))}
                      </span>
                      <Button
                        className="ForgeScene__primary ForgeScene__primary--small ForgeScene__pourButton"
                        icon="tint"
                        content="ПЕРЕКРЫТЬ СТРУЮ"
                        onClick={() => act('pour', { stage: pour.stage })}
                      />
                    </div>
                  </div>
                )}

                {!!last_result_fresh && !!last_result_name && phase === 'idle' && (
                  <div className="ForgeScene__reveal">
                    <span>ОТЛИВКА ГОТОВА</span>
                    <svg className="ForgeScene__revealIngot" viewBox="0 0 120 80" aria-hidden="true">
                      <path d="M12 42h72l24 17H35Z" fill={color} stroke="#f4cb84" strokeWidth="4" />
                      <path d="M24 30h58l12 12H36Z" fill="#a86e36" opacity=".72" />
                      <path d="M22 36h64" stroke="#ffe2a6" strokeWidth="2" opacity=".7" />
                    </svg>
                    <b>{last_result_name}</b>
                    <em style={{ color: qualityAccent }}>
                      {qualityStars || (last_quality_value < 0 ? '×' : '···')}
                    </em>
                  </div>
                )}
              </div>

              <div className="ForgeScene__console">
                <div className="ForgeScene__consoleCopy">
                  <span>{message || 'Загрузите шихту, разожгите горн и разлейте металл в форму.'}</span>
                  <em>
                    {heldLabel}
                    {points > 0 ? ` · Очки: ${points}` : ''}
                    {upgradeLabel ? ` · ${upgradeLabel}` : ''}
                  </em>
                </div>
                <div className="ForgeScene__consoleActions">
                  {phase === 'idle' && (
                    <Button
                      className="ForgeScene__ghost"
                      icon="fire"
                      content="ПОДДУТЬ В ГОРН"
                      onClick={() => act('stoke')}
                      tooltip={
                        selectedRecipe
                          ? 'Подогреть горн до цели выбранного сплава'
                          : 'Подогреть горн'
                      }
                    />
                  )}
                  {!isBusy && (
                    <Button
                      className="ForgeScene__ghost"
                      icon="eject"
                      content="Выгрузить"
                      onClick={() => act('eject')}
                    />
                  )}
                  <Button
                    className="ForgeScene__primary"
                    icon={isPouring ? 'tint' : phase === 'ready' ? 'door-open' : 'fire'}
                    content={primaryLabel}
                    onClick={() => {
                      if (primaryAction === 'pour') {
                        act('pour', { stage: pour.stage });
                      } else {
                        act(primaryAction);
                      }
                    }}
                    disabled={primaryDisabled}
                    tooltip={primaryHint}
                  />
                </div>
              </div>
            </section>

            <aside className="ForgeScene__book">
              <div className="ForgeScene__bookHead">
                <div>
                  <span>КНИГА СПЛАВОВ</span>
                  <b>Материал и форма</b>
                </div>
                <button
                  type="button"
                  className={`ForgeScene__filter ${onlyAvailable ? 'is-active' : ''}`}
                  onClick={() => setOnlyAvailable((value) => !value)}>
                  ДОСТУПНЫЕ
                </button>
                <em>{visibleRecipes.length > 0 ? visibleRecipes.length : ''}</em>
              </div>

              <div className="ForgeScene__molds">
                <div className="ForgeScene__moldsHead">
                  <span>ФОРМА ОТЛИВКИ</span>
                </div>
                <div className="ForgeScene__moldOptions">
                  {(molds || []).map((form) => (
                    <button
                      type="button"
                      key={form.id}
                      className={`ForgeScene__moldCard ${mold === form.id ? 'is-active' : ''}`}
                      title={form.desc}
                      disabled={isBusy}
                      onClick={() => act('mold', { id: form.id })}>
                      <MoldIcon form={form.id} />
                      <b>{form.name}</b>
                      <small>{form.use || 'универсал'}</small>
                    </button>
                  ))}
                </div>
              </div>

              <div className="ForgeScene__recipes">
                {visibleRecipes.map((recipe) => (
                  <button
                    type="button"
                    key={recipe.id}
                    className={`ForgeScene__recipe ${recipe.id === selected ? 'is-selected' : ''} ${recipe.available ? 'is-available' : 'is-locked'}`}
                    disabled={isBusy}
                    onClick={() => act('select', { id: recipe.id })}>
                    <span
                      className="ForgeScene__recipeDot"
                      style={{ background: recipe.color, color: recipe.color, boxShadow: 'inset 0 0 0 1px rgba(35, 24, 14, 0.28)' }}
                    />
                    <span className="ForgeScene__recipeCopy">
                      <b>{recipe.name}</b>
                      <small>{recipe.desc}</small>
                      <em>{recipe.available ? recipe.requirements?.join(' · ') : recipe.blocked}</em>
                    </span>
                    <span className="ForgeScene__recipeTier">{recipe.tier}</span>
                  </button>
                ))}
                {!visibleRecipes.length && (
                  <div className="ForgeScene__empty">
                    Нет доступных сплавов. Загрузите материалы или отключите фильтр.
                  </div>
                )}
              </div>

              <div className="ForgeScene__bookFoot">
                <div className="ForgeScene__storage">
                  <span>В ПЕЧИ</span>
                  <div>
                    <i>
                      <b>{stored?.stacks?.length || '—'}</b> шихта
                    </i>
                    <i>
                      <b>{stored?.components?.length || '—'}</b> детали
                    </i>
                    <i>
                      <b>{stored?.reagents?.length || '—'}</b> реагенты
                    </i>
                    <i>
                      <b>{stored?.gases?.length || '—'}</b> газ
                    </i>
                  </div>
                </div>
                <div className="ForgeScene__quality" style={{ borderColor: qualityAccent }}>
                  <span>ПОСЛЕДНЕЕ КАЧЕСТВО</span>
                  <b>{last_quality || '—'}</b>
                  <em style={{ color: qualityAccent }}>
                    {qualityStars || (last_quality_value < 0 ? '×' : '···')}
                  </em>
                </div>
              </div>
            </aside>
          </main>
        </div>
      </Window.Content>
    </Window>
  );
};

const moldLabelFromId = (mold: string) =>
  mold === 'blade' ? 'КЛИНОК' : mold === 'billet' ? 'БРУСОК' : 'СЛИТОК';
