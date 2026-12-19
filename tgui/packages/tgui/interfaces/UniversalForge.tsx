import './UniversalForge.scss';
import './UniversalForgeSkin.scss';

import { useDispatch } from 'common/redux';
import type { MouseEvent, MutableRefObject } from 'react';
import { memo, useCallback, useEffect, useMemo, useRef, useState } from 'react';

import { backendSuspendStart, useBackend } from '../backend';
import { Button, Icon, Tooltip } from '../components';
import { dragStartHandler } from '../drag';
import { Window } from '../layouts';
import type { ForgeTimerSource } from './ForgeTimer';
import { ForgeTimer } from './ForgeTimer';
import { SmoothNeedle } from './SmoothNeedle';
import type { SmoothNeedleSource } from './useSmoothNeedle';

const darkenHex = (color: string, factor = 0.55) => {
  if (!color || !/^#[0-9a-f]{6}$/i.test(color)) {
    return color;
  }
  const value = parseInt(color.slice(1), 16);
  const red = Math.round(((value >> 16) & 0xff) * factor);
  const green = Math.round(((value >> 8) & 0xff) * factor);
  const blue = Math.round((value & 0xff) * factor);
  return `rgb(${red}, ${green}, ${blue})`;
};

const tabs = [
  { key: 'weapon', label: 'ОРУЖИЕ', icon: 'khanda' },
  { key: 'armor', label: 'БРОНЯ', icon: 'shield-halved' },
  { key: 'tool', label: 'ИНСТРУМЕНТЫ', icon: 'screwdriver-wrench' },
  { key: 'unique', label: 'УНИКАЛЬНОЕ', icon: 'gem' },
  { key: 'codex', label: 'КОДЕКС', icon: 'scroll' },
];

const recipeCategoryLabel = (recipe: any) =>
  recipe.category === 'ingot'
    ? 'СЛИТОК'
    : recipe.unique
      ? 'УНИКАЛЬНОЕ'
      : recipe.category === 'armor'
        ? 'БРОНЯ'
        : recipe.category === 'tool'
          ? 'ИНСТРУМЕНТ'
          : 'ОРУЖИЕ';

const recipeIconName = (recipe: any) =>
  recipe.unique
    ? 'gem'
    : recipe.category === 'armor'
      ? 'shield-halved'
      : recipe.category === 'tool'
        ? 'screwdriver-wrench'
        : recipe.category === 'ingot'
          ? 'cube'
          : 'khanda';

const CodexPanel = ({ codex }: { codex: any }) => {
  if (!codex) {
    return <div className="ForgeWorkbench__empty">Кодекс ещё не открыт.</div>;
  }
  const progress = codex.total ? Math.min(100, (codex.unlocked / codex.total) * 100) : 0;
  const milestones = codex.milestones || [];
  const doneMilestones = milestones.filter((milestone: any) => milestone.done).length;
  const affixes = codex.affixes || [];
  const recipes = codex.recipes || [];

  return (
    <div className="ForgeWorkbench__codex">
      <div className="ForgeWorkbench__codexHero">
        <div>
          <span>ТИТУЛ МАСТЕРА</span>
          <b>{codex.title}</b>
          <small>
            {codex.unlocked} из {codex.total} рецептов открыто
          </small>
        </div>
        <em>
          {codex.unlocked}/{codex.total}
        </em>
      </div>

      <div className="ForgeWorkbench__codexProgress">
        <span>ОТКРЫТО {codex.unlocked} ИЗ {codex.total}</span>
        <div className="ForgeWorkbench__codexBar">
          <i style={{ width: `${progress}%` }} />
        </div>
      </div>

      <div className="ForgeWorkbench__codexStats">
        <i>
          <b>{codex.total_crafts}</b>
          <span>работ</span>
        </i>
        <i>
          <b>{codex.masterworks}</b>
          <span>шедевров</span>
        </i>
        <i>
          <b>{codex.points || 0}</b>
          <span>очков</span>
        </i>
        <i>
          <b style={{ color: darkenHex(codex.best_color) }}>{codex.best_quality || '—'}</b>
          <span>лучшее</span>
        </i>
        <i>
          <b>
            {codex.unique_discovered}/{codex.unique_total}
          </b>
          <span>уникальных</span>
        </i>
        <i>
          <b>
            {codex.affixes_seen}/{codex.affixes_total}
          </b>
          <span>рун</span>
        </i>
      </div>

      {!!milestones.length && (
        <>
          <div className="ForgeWorkbench__codexSection">
            <span>ВЕХИ МАСТЕРСТВА</span>
            <em>
              {doneMilestones}/{milestones.length}
            </em>
          </div>
          <div className="ForgeWorkbench__milestones">
            {milestones.map((milestone: any) => {
              const milestoneProgress = milestone.target
                ? Math.min(100, (milestone.progress / milestone.target) * 100)
                : 0;
              return (
                <div
                  key={milestone.name}
                  className={`ForgeWorkbench__milestone ${milestone.done ? 'is-done' : ''}`}>
                  <i>{milestone.done ? '✓' : `${milestone.progress}/${milestone.target}`}</i>
                  <div>
                    <b>{milestone.name}</b>
                    <small>{milestone.desc}</small>
                    <em>{milestone.reward}</em>
                    {!milestone.done && milestone.target > 0 && (
                      <span className="ForgeWorkbench__milestoneTrack">
                        <i style={{ width: `${milestoneProgress}%` }} />
                      </span>
                    )}
                  </div>
                </div>
              );
            })}
          </div>
        </>
      )}

      {!!affixes.length && (
        <>
          <div className="ForgeWorkbench__codexSection">
            <span>РУНЫ</span>
            <em>
              {codex.affixes_seen}/{codex.affixes_total}
            </em>
          </div>
          <div className="ForgeWorkbench__affixList">
            {affixes.map((affix: any) => (
              <div
                key={affix.id}
                className={`ForgeWorkbench__affix ${affix.seen ? 'is-seen' : ''}`}>
                <span
                  className="ForgeWorkbench__affixDot"
                  style={
                    affix.seen
                      ? { background: affix.color, boxShadow: `0 0 8px ${affix.color}` }
                      : undefined
                  }
                />
                <div>
                  <b style={affix.seen ? { color: darkenHex(affix.color) } : undefined}>
                    {affix.seen ? affix.name : '???'}
                  </b>
                  <small>{affix.seen ? affix.desc : 'Ещё не открыта'}</small>
                </div>
                {!!affix.seen && <em>x{affix.count}</em>}
              </div>
            ))}
          </div>
        </>
      )}

      {!!recipes.length && (
        <>
          <div className="ForgeWorkbench__codexSection">
            <span>РЕЦЕПТЫ</span>
            <em>
              {codex.unlocked}/{codex.total}
            </em>
          </div>
          <div className="ForgeWorkbench__codexRecipes">
            {recipes.map((recipe: any) => (
              <div
                key={recipe.id}
                className={`ForgeWorkbench__codexRecipe ${recipe.known ? 'is-known' : ''}`}
                style={recipe.known ? { borderLeftColor: recipe.color } : undefined}>
                <span
                  className="ForgeWorkbench__codexRecipeMark"
                  style={recipe.known ? { color: recipe.color } : undefined}>
                  <Icon name={recipeIconName(recipe)} />
                </span>
                <div>
                  <b>{recipe.name}</b>
                  <small>{recipeCategoryLabel(recipe)}</small>
                </div>
                <em style={{ color: darkenHex(recipe.color) }}>
                  {recipe.known ? recipe.best_name : '—'}
                </em>
                <i>{recipe.crafts ? `x${recipe.crafts}` : recipe.known ? '✓' : '·'}</i>
              </div>
            ))}
          </div>
        </>
      )}
    </div>
  );
};

const RecipeGlyph = ({ category, unique }: { category: string; unique?: boolean }) => {
  if (unique) {
    return (
      <svg viewBox="0 0 28 28" aria-hidden="true">
        <path d="M14 3 17.3 10.2 25 11.2l-5.6 5.4 1.4 7.7L14 20.6 7.2 24.3l1.4-7.7L3 11.2l7.7-1Z" fill="currentColor" />
        <circle cx="14" cy="13" r="3" fill="#1a2323" opacity=".55" />
      </svg>
    );
  }
  if (category === 'armor') {
    return (
      <svg viewBox="0 0 28 28" aria-hidden="true">
        <path d="M14 3 24 7v7c0 6-4.4 9.6-10 11C8.4 23.6 4 20 4 14V7Z" fill="currentColor" />
        <path d="M14 7v14M8 11h12" stroke="#1a2323" strokeWidth="1.6" opacity=".55" />
      </svg>
    );
  }
  if (category === 'tool') {
    return (
      <svg viewBox="0 0 28 28" aria-hidden="true">
        <path d="M4 23c8-2 14-9 18-18 3 4 3 8 1 11-4 6-9 8-17 9Z" fill="currentColor" />
        <path d="M5 24 2 27" stroke="currentColor" strokeWidth="3" />
      </svg>
    );
  }
  return (
    <svg viewBox="0 0 28 28" aria-hidden="true">
      <path d="M20.5 3 25 4.5 25 9 11 23l-6 2 2-6Z" fill="currentColor" />
      <path d="M4 24 9 19" stroke="currentColor" strokeWidth="3" />
    </svg>
  );
};

const PressArt = memo(({
  phase,
  color,
  striking,
  stage = 0,
  hasMiss = false,
}: {
  phase: string;
  color: string;
  striking: boolean;
  stage?: number;
  hasMiss?: boolean;
}) => {
  const active = phase === 'forging' || phase === 'processing';
  return (
    <svg
      className={`ForgeWorkbench__art is-${phase} ${striking ? 'is-striking' : ''}`}
      viewBox="0 0 1000 640"
      role="img"
      aria-label="Кузнечный станок">
      <defs>
        <linearGradient id="ufWall" x1="0" x2="0" y1="0" y2="1">
          <stop stopColor="#283334" />
          <stop offset=".56" stopColor="#172022" />
          <stop offset="1" stopColor="#0a0f11" />
        </linearGradient>
        <linearGradient id="ufSteel" x1="0" x2=".8" y1="0" y2="1">
          <stop stopColor="#aab7b2" />
          <stop offset=".4" stopColor="#576866" />
          <stop offset="1" stopColor="#1c292b" />
        </linearGradient>
        <linearGradient id="ufDark" x1="0" x2="1" y1="0" y2="1">
          <stop stopColor="#3b4849" />
          <stop offset="1" stopColor="#0e1517" />
        </linearGradient>
        <linearGradient id="ufBrass" x1="0" x2="1" y1="0" y2="1">
          <stop stopColor="#e6bd78" />
          <stop offset=".55" stopColor="#aa7639" />
          <stop offset="1" stopColor="#5c3a23" />
        </linearGradient>
        <linearGradient id="ufHot" x1="0" x2="1" y1="0" y2="1">
          <stop stopColor={color || '#d6a25e'} />
          <stop offset=".52" stopColor="#ffc268" />
          <stop offset="1" stopColor="#fff0b4" />
        </linearGradient>
        <radialGradient id="ufGlow">
          <stop stopColor="#ffad55" stopOpacity=".72" />
          <stop offset=".4" stopColor="#ed6f2c" stopOpacity=".24" />
          <stop offset="1" stopColor="#d34b19" stopOpacity="0" />
        </radialGradient>
        <filter id="ufSoft" x="-40%" y="-40%" width="180%" height="180%">
          <feGaussianBlur stdDeviation="10" />
        </filter>
        <pattern id="ufGrid" width="48" height="48" patternUnits="userSpaceOnUse">
          <path d="M48 0H0v48" fill="none" stroke="#8da3a0" strokeWidth="1" opacity=".08" />
        </pattern>
      </defs>

      <rect width="1000" height="640" fill="url(#ufWall)" />
      <rect width="1000" height="640" fill="url(#ufGrid)" />
      <path d="M0 522 1000 506v134H0Z" fill="#0e1617" />
      <path d="M0 552h1000M0 588h1000" stroke="#3a4745" strokeWidth="2" opacity=".5" />

      <g className="ForgeWorkbench__backProps" opacity=".86">
        <path d="M30 106h280v12H30zM58 66h226v40H58Z" fill="#1a2324" stroke="#66563d" strokeWidth="4" />
        <path d="M74 76h18v20H74zm30 0h18v20h-18zm30 0h18v20h-18zm30 0h18v20h-18zm30 0h18v20h-18zm30 0h18v20h-18z" fill="#899791" opacity=".66" />
        <path d="M706 74h246v12H706zM742 86v84m56-84v84m56-84v84" stroke="#5c675f" strokeWidth="7" />
        <path d="M722 150h202v86H722Z" fill="#182221" stroke="#6f5c3f" strokeWidth="4" />
        <path d="M736 165h56v22h-56zm72 0h56v22h-56zm-72 34h56v22h-56zm72 0h56v22h-56z" fill="#52615b" opacity=".72" />
        <path d="M804 244v52m20-52v52m-52-70 32 70m-10-70-32 70" stroke="#68756d" strokeWidth="5" strokeLinecap="round" />
        <circle cx="804" cy="296" r="14" fill="none" stroke="#8f774d" strokeWidth="4" />
        <circle cx="824" cy="296" r="14" fill="none" stroke="#8f774d" strokeWidth="4" />
      </g>

      <ellipse className="ForgeWorkbench__ambientGlow" cx="400" cy="340" rx="310" ry="220" fill="url(#ufGlow)" opacity={active ? 0.72 : 0.22} filter="url(#ufSoft)" />
      <ellipse className="ForgeWorkbench__floorGlow" cx="432" cy="510" rx="270" ry="48" fill="url(#ufGlow)" opacity={active ? 0.3 : 0.1} />

      <g className="ForgeWorkbench__press">
        <path d="M116 168 178 92h366l62 76v342l-56 44H172l-56-44Z" fill="url(#ufDark)" stroke="#786440" strokeWidth="7" />
        <path d="M150 180 202 122h318l50 58v218H150Z" fill="#121a1c" stroke="#52625f" strokeWidth="5" />
        <path d="M152 198h420v16H152zm0 132h420v14H152z" fill="#77837e" opacity=".4" />
        <path d="M258 92V44h206v48M294 44V16h134v28" fill="none" stroke="#697672" strokeWidth="17" />
        <path d="M294 16h134v16H294z" fill="url(#ufBrass)" />
        <path d="M318 176h88v32h-88z" fill="#222c2c" stroke="#a4814b" strokeWidth="4" />
        <path d="M344 208h36v62h-36z" fill="url(#ufSteel)" stroke="#b08b50" strokeWidth="3" />
        <path d="M326 270h72v18h-72z" fill="#8d7249" stroke="#d0ab68" strokeWidth="3" />
        <circle cx="488" cy="266" r="34" fill="#182121" stroke="#9a7b49" strokeWidth="5" />
        <circle cx="488" cy="266" r="23" fill="none" stroke="#4b5c58" strokeWidth="4" strokeDasharray="5 5" />
        <path d="M488 266 508 246" stroke="#e4b466" strokeWidth="5" strokeLinecap="round" />
        <circle cx="488" cy="266" r="5" fill="#f2cd87" />
        <path d="M170 348h64v126h-64z" fill="#1a2425" stroke="#6e5b3d" strokeWidth="4" />
        <path d="M182 362h40v14h-40zm0 26h40v14h-40zm0 26h40v14h-40zm0 26h40v14h-40z" fill="#64736c" opacity=".66" />
        <path d="M494 348h62v126h-62z" fill="#1a2425" stroke="#6e5b3d" strokeWidth="4" />
        <path d="M506 362h38v14h-38zm0 26h38v14h-38zm0 26h38v14h-38zm0 26h38v14h-38z" fill="#64736c" opacity=".66" />
        <path d="M152 474h414v20H152z" fill="#1b2323" stroke="#9c7d4c" strokeWidth="4" />
        <path d="M180 494h360v14H180z" fill="#9c7d4c" opacity=".45" />
        <g transform="translate(-370 0)">
          <g className="ForgeWorkbench__gear">
            <circle cx="590" cy="196" r="27" fill="#1a2424" stroke="#8d7448" strokeWidth="5" />
            <path d="M590 160v10m0 52v10m-36-36h10m52 0h10m-58-25 7 7m42 42 7 7m0-56-7 7m-42 42-7 7" stroke="#8d7448" strokeWidth="4" />
          </g>
        </g>
      </g>

      <g className="ForgeWorkbench__hammer">
        <path d="M350 112h62l-10 114h-42Z" fill="url(#ufSteel)" stroke="#b08b50" strokeWidth="4" />
        <path d="M314 218h134v25H314z" fill="url(#ufBrass)" stroke="#d3ab65" strokeWidth="3" />
        <path d="M366 242v52" stroke="#d2ab68" strokeWidth="9" />
      </g>

      <path d="M264 360h284v20H264z" fill="#25302f" stroke="#9b7d4c" strokeWidth="4" />
      <path d="M304 380h204v46H304z" fill="url(#ufSteel)" stroke="#c09a5c" strokeWidth="5" />
      <g className={`ForgeWorkbench__workpiece is-stage-${Math.min(3, Math.max(0, stage))}`}>
        <path
          className={`ForgeWorkbench__workpieceShape ${stage <= 1 ? 'is-on' : ''}`}
          d="M282 334h246l10 15-10 15H282Z"
          fill="url(#ufHot)"
        />
        <path
          className={`ForgeWorkbench__workpieceShape ${stage === 2 ? 'is-on' : ''}`}
          d="M280 336h132l124 10-124 14H280Z"
          fill="url(#ufHot)"
        />
        <path
          className={`ForgeWorkbench__workpieceShape ${stage >= 3 ? 'is-on' : ''}`}
          d="M278 342h148l114 3-114 7H278Z"
          fill="url(#ufHot)"
        />
        {stage >= 3 && (
          <path className="ForgeWorkbench__workpieceEdge" d="M282 344h144l102 3" fill="none" />
        )}
        {hasMiss && (
          <path className="ForgeWorkbench__workpieceCrack" d="M356 340l7 10 6-6 8 12M438 342l-5 9" fill="none" />
        )}
      </g>
      <path d="M250 438h318v20H250zM278 458h262v14H278z" fill="#1c2322" stroke="#a48350" strokeWidth="4" />
      <path d="M278 426h262v12H278z" fill="#3f4b47" stroke="#796443" strokeWidth="3" />

      {phase === 'assembly' && (
        <g className="ForgeWorkbench__looseParts">
          <path d="M276 396h92v12H276z" fill="url(#ufSteel)" stroke="#d3a961" strokeWidth="2" />
          <path d="M388 390h17v24h-17zM376 398h41v10h-41z" fill="url(#ufSteel)" stroke="#d3a961" strokeWidth="2" />
          <path d="M442 392h38v17h-38z" fill="url(#ufSteel)" stroke="#d3a961" strokeWidth="2" />
          <path d="M484 394h11v13h-11z" fill="#74817a" />
        </g>
      )}

      <g className="ForgeWorkbench__tray">
        <path d="M58 458h180v18H58z" fill="#202a29" stroke="#96794a" strokeWidth="4" />
        <path d="M70 476h156v70H70z" fill="#151e1e" stroke="#5e6c64" strokeWidth="4" />
        <path d="M82 490h132v12H82zm0 26h132v12H82z" fill="#4f5c56" opacity=".58" />
        <path d="M84 556h130v14H84z" fill="#2a3330" />
      </g>

      <g className="ForgeWorkbench__assemblyBench">
        <path d="M698 398h246v18H698z" fill="#232d2c" stroke="#9a7b4a" strokeWidth="4" />
        <path d="M718 416h206v98H718z" fill="#141c1c" stroke="#5f6d64" strokeWidth="4" />
        <path d="M732 430h178v14H732zm0 28h178v14H732zm0 28h178v14H732z" fill="#55645d" opacity=".6" />
        <path d="M728 360h18v46h-18zM900 348h14v58h-14z" stroke="#6e5b3d" strokeWidth="4" />
        <path d="M736 372h160v18H736z" fill="#222b2a" stroke="#8e7449" strokeWidth="3" />
        <path d="M760 334h20v38h-20zM792 340h14v32h-14zM818 330h22v42h-22z" fill="url(#ufSteel)" stroke="#a98854" strokeWidth="2" />
        <circle cx="868" cy="352" r="12" fill="none" stroke="#b28c53" strokeWidth="4" />
      </g>

      <g className="ForgeWorkbench__sparks">
        <circle className="ForgeWorkbench__spark ForgeWorkbench__spark--one" cx="318" cy="310" r="4.5" fill="#ffe6a2" />
        <circle className="ForgeWorkbench__spark ForgeWorkbench__spark--two" cx="494" cy="292" r="3.5" fill="#ffc364" />
        <circle className="ForgeWorkbench__spark ForgeWorkbench__spark--three" cx="566" cy="448" r="3" fill="#fff1bb" />
        <circle className="ForgeWorkbench__spark ForgeWorkbench__spark--four" cx="418" cy="274" r="2.6" fill="#ffd47e" />
        <circle className="ForgeWorkbench__spark ForgeWorkbench__spark--five" cx="248" cy="444" r="2.4" fill="#ffd47e" />
      </g>

      <g className="ForgeWorkbench__quenchTank">
        <path d="M874 344h76v60h-76z" fill="#1a2729" stroke="#7e8c80" strokeWidth="4" />
        <ellipse cx="912" cy="344" rx="38" ry="10" fill="#2f5053" stroke="#8aa19b" strokeWidth="3" />
        <ellipse className="ForgeWorkbench__quenchWater" cx="912" cy="344" rx="28" ry="6" fill="#4c858a" opacity=".82" />
        <path d="M884 360h56m-56 16h56" stroke="#596b64" strokeWidth="3" opacity=".7" />
      </g>

      <g className="ForgeWorkbench__steam" opacity=".55">
        <circle cx="926" cy="306" r="8" fill="#aebbb0" />
        <circle cx="942" cy="284" r="5" fill="#c5cfc4" />
        <circle cx="914" cy="268" r="4" fill="#9faca2" />
      </g>

      <path d="M0 620h1000" stroke="#7e6745" strokeWidth="2" opacity=".28" />
    </svg>
  );
});

type ResultFeedback = {
  text: string;
  result: number;
  key: number;
};

const forgeResultLabel = (result: number) =>
  result === 2 ? 'ИДЕАЛЬНО' : result === 1 ? 'ХОРОШО' : result === 0 ? 'СЛАБО' : 'ПРОМАХ';

const assemblyResultLabel = (result: number) =>
  result > 0 ? 'ДЕТАЛЬ УСТАНОВЛЕНА' : 'НЕ ТА ДЕТАЛЬ';

const useResultFeedback = (
  results: number[] | undefined,
  labelFor: (result: number) => string,
): ResultFeedback => {
  const [feedback, setFeedback] = useState<ResultFeedback>({ text: '', result: 0, key: 0 });
  const count = useRef(0);
  const resultsRef = useRef(results);
  resultsRef.current = results;
  const labelRef = useRef(labelFor);
  labelRef.current = labelFor;
  const length = results?.length || 0;

  useEffect(() => {
    const list = resultsRef.current || [];
    if (list.length > count.current && list.length) {
      const result = list[list.length - 1];
      setFeedback((previous) => ({
        text: labelRef.current(result),
        result,
        key: previous.key + 1,
      }));
      count.current = list.length;
      const timer = window.setTimeout(
        () => setFeedback((previous) => ({ ...previous, text: '' })),
        720,
      );
      return () => window.clearTimeout(timer);
    }
    count.current = list.length;
  }, [length]);

  return feedback;
};

const ForgeHeader = ({
  skill,
  qualityCapName,
  materialTitle,
  loadedMaterial,
  mixed,
  hasMaterialInfo,
  materialDamage,
  loadedPurity,
  purityMax,
  loadedTier,
  combo,
  bestCombo,
  comboBonus,
  onMouseDown,
  onClose,
}: {
  skill: number;
  qualityCapName?: string;
  materialTitle?: string;
  loadedMaterial?: string;
  mixed?: boolean;
  hasMaterialInfo?: boolean;
  materialDamage?: number | string;
  loadedPurity: number;
  purityMax: number;
  loadedTier?: number | string;
  combo: number;
  bestCombo: number;
  comboBonus: number;
  onMouseDown: (event: MouseEvent<HTMLElement>) => void;
  onClose: () => void;
}) => {
  const comboClass = combo >= 3 ? 'is-hot' : combo >= 2 ? 'is-warm' : '';
  return (
    <header className="ForgeWorkbench__rail" onMouseDown={onMouseDown}>
      <div className="ForgeWorkbench__brand">
        <span className="ForgeWorkbench__brandMark">
          <svg viewBox="0 0 32 32" aria-hidden="true">
            <path d="M6 22h17v5H6zM10 13h9v9h-9zM15 6h6v7h-6z" fill="currentColor" />
            <path d="M6 28h21" stroke="currentColor" strokeWidth="2" />
          </svg>
        </span>
        <div>
          <b>Станок и мастерская</b>
        </div>
      </div>

      <div className="ForgeWorkbench__gauges">
        <div className="ForgeWorkbench__gaugeCell">
          <span>МАСТЕРСТВО</span>
          <b>
            {skill}
            <small> / 20</small>
          </b>
          <small>Потолок: {qualityCapName || '—'}</small>
        </div>
        <div className="ForgeWorkbench__gaugeCell ForgeWorkbench__gaugeCell--material" title={materialTitle}>
          <span>МАТЕРИАЛ</span>
          <b>{loadedMaterial || (mixed ? 'СМЕШАН' : '—')}</b>
          <small>
            {hasMaterialInfo
              ? `Урон ×${materialDamage} · Ч ${loadedPurity}/${purityMax}`
              : loadedTier
                ? `Уровень ${loadedTier} · Ч ${loadedPurity}/${purityMax}`
                : 'Заготовки одного сплава'}
          </small>
        </div>
        <div className={`ForgeWorkbench__gaugeCell ForgeWorkbench__combo ${comboClass}`}>
          <span>СЕРИЯ</span>
          <b>
            {combo || bestCombo ? (
              <>
                x{combo}
                <small> / лучшая x{bestCombo}</small>
              </>
            ) : (
              '—'
            )}
          </b>
          <em>{comboBonus > 0 ? `+${comboBonus} к качеству` : '3 идеальных удара = бонус'}</em>
        </div>
      </div>

      <span className="ForgeWorkbench__dragGrip" />
      <Button className="ForgeWorkbench__close" icon="xmark" onClick={onClose} />
    </header>
  );
};

const AnvilHud = ({
  minigame,
  combo,
  projectedQuality,
  projectedQualityColor,
  anvilActions,
  anvilSequence,
  onAnvil,
  feedback,
  timerSource,
}: {
  minigame: any;
  combo: number;
  projectedQuality?: string;
  projectedQualityColor?: string;
  anvilActions: any[];
  anvilSequence: any[];
  onAnvil: (action: string) => void;
  feedback: ResultFeedback;
  timerSource: MutableRefObject<ForgeTimerSource>;
}) => {
  const comboClass = combo >= 3 ? 'is-hot' : combo >= 2 ? 'is-warm' : '';
  return (
    <div className="ForgeWorkbench__hud ForgeWorkbench__hud--forge">
      <div className="ForgeWorkbench__hudHead">
        <div>
          <span>
            ФОРМОВКА · ЭТАП {minigame.stage}/{minigame.total}
          </span>
          <b>{minigame.stage_name}</b>
        </div>
        <div className={`ForgeWorkbench__comboBadge ${comboClass}`}>
          <span>СЕРИЯ</span>
          <b>x{combo}</b>
        </div>
        {!!projectedQuality && (
          <div className="ForgeWorkbench__forecast" style={{ borderColor: projectedQualityColor }}>
            <span>ПРОГНОЗ</span>
            <b style={{ color: projectedQualityColor }}>{projectedQuality}</b>
          </div>
        )}
      </div>

      <div className="ForgeWorkbench__instruction">
        <span>Повторите порядок приёмов</span>
        <em>Быстрый и точный приём — идеально</em>
      </div>

      <div className="ForgeWorkbench__sequence">
        {anvilSequence.map((actionId, index) => {
          const action = anvilActions.find((item) => item.id === actionId);
          return (
            <span
              key={`${actionId}-${index}`}
              className={
                index + 1 < minigame.stage
                  ? 'is-done'
                  : index + 1 === minigame.stage
                    ? 'is-active'
                    : ''
              }>
              <i>{index + 1}</i>
              {action?.name || actionId}
            </span>
          );
        })}
      </div>

      <div className="ForgeWorkbench__anvilActions">
        {anvilActions.map((action) => (
          <button
            type="button"
            key={action.id}
            className="ForgeWorkbench__anvilAction"
            onClick={() => onAnvil(action.id)}>
            <b>{action.name}</b>
            <small>{action.desc}</small>
          </button>
        ))}
      </div>

      {!!feedback.text && (
        <div
          key={feedback.key}
          className={`ForgeWorkbench__feedback is-${feedback.result}`}
          data-result={feedback.result}>
          {feedback.text}
        </div>
      )}

      <div className="ForgeWorkbench__trackFoot">
        <ForgeTimer source={timerSource} lowAt={3} />
        <div className="ForgeWorkbench__pips">
          {(minigame.results || []).map((result, index) => (
            <i key={index} data-result={result}>
              {result > 0 ? (result === 2 ? '✦' : '·') : '×'}
            </i>
          ))}
        </div>
        <span className="ForgeWorkbench__anvilHint">ЖМИ ПРИЁМЫ ПО ПОРЯДКУ</span>
      </div>
    </div>
  );
};

const AssemblyHud = ({
  assembly,
  targetPart,
  projectedQuality,
  projectedQualityColor,
  onAssemble,
  feedback,
  timerSource,
}: {
  assembly: any;
  targetPart: any;
  projectedQuality?: string;
  projectedQualityColor?: string;
  onAssemble: (part: string) => void;
  feedback: ResultFeedback;
  timerSource: MutableRefObject<ForgeTimerSource>;
}) => (
  <div className="ForgeWorkbench__hud ForgeWorkbench__hud--assembly">
    <div className="ForgeWorkbench__hudHead">
      <div>
        <span>
          СБОРКА · {assembly.step}/{assembly.total}
        </span>
        <b>Сейчас: {targetPart?.name || 'деталь'}</b>
      </div>
      <div className={`ForgeWorkbench__comboBadge ${assembly.combo >= 2 ? 'is-warm' : ''}`}>
        <span>СЕРИЯ</span>
        <b>x{assembly.combo || 0}</b>
      </div>
      {!!projectedQuality && (
        <div className="ForgeWorkbench__forecast" style={{ borderColor: projectedQualityColor }}>
          <span>ПРОГНОЗ</span>
          <b style={{ color: projectedQualityColor }}>{projectedQuality}</b>
        </div>
      )}
    </div>

    <div className="ForgeWorkbench__instruction">
      <span>Нажмите подсвеченную деталь</span>
      <em>Ошибка снижает качество</em>
    </div>

    <div className="ForgeWorkbench__parts">
      {(assembly.parts || []).map((part) => (
        <button
          type="button"
          key={part.id}
          className={`ForgeWorkbench__part ${part.is_target ? 'is-target' : ''}`}
          onClick={() => onAssemble(part.id)}>
          <span>{part.name}</span>
          <small>{part.is_target ? 'СЕЙЧАС' : 'ДЕТАЛЬ'}</small>
        </button>
      ))}
    </div>
    {!!feedback.text && (
      <div
        key={feedback.key}
        className={`ForgeWorkbench__feedback is-${feedback.result}`}
        data-result={feedback.result}>
        {feedback.text}
      </div>
    )}

    <div className="ForgeWorkbench__trackFoot">
      <ForgeTimer source={timerSource} lowAt={3} />
      <div className="ForgeWorkbench__pips">
        {(assembly.results || []).map((result, index) => (
          <i key={index} data-result={result}>
            {result > 0 ? '✦' : '×'}
          </i>
        ))}
      </div>
      <span className="ForgeWorkbench__hintChip">Ошибка снижает качество</span>
    </div>
  </div>
);

const QuenchHud = ({
  quench,
  projectedQuality,
  projectedQualityColor,
  targetWidth,
  perfectLeft,
  perfectWidth,
  timerSource,
  needleSource,
  onQuench,
}: {
  quench: any;
  projectedQuality?: string;
  projectedQualityColor?: string;
  targetWidth: number;
  perfectLeft: number;
  perfectWidth: number;
  timerSource: MutableRefObject<ForgeTimerSource>;
  needleSource: MutableRefObject<SmoothNeedleSource>;
  onQuench: () => void;
}) => (
  <div className="ForgeWorkbench__hud ForgeWorkbench__hud--quench">
    <div className="ForgeWorkbench__hudHead">
      <div>
        <span>ФИНАЛЬНАЯ ЗАКАЛКА</span>
        <b>Окуните изделие в закалочную ванну</b>
      </div>
      {!!projectedQuality && (
        <div className="ForgeWorkbench__forecast" style={{ borderColor: projectedQualityColor }}>
          <span>ПРОГНОЗ</span>
          <b style={{ color: projectedQualityColor }}>{projectedQuality}</b>
        </div>
      )}
    </div>
    <div className="ForgeWorkbench__instruction">
      <span>Окуните в яркой полосе</span>
      <em>Успех: +1 к качеству</em>
    </div>
    <div className="ForgeWorkbench__track">
      <div
        className="ForgeWorkbench__trackTarget"
        style={{ left: `${quench.target_min || 0}%`, width: `${targetWidth}%` }}
      />
      <div
        className="ForgeWorkbench__trackPerfect"
        style={{ left: `${perfectLeft}%`, width: `${perfectWidth}%` }}
      />
      <SmoothNeedle className="ForgeWorkbench__trackNeedle" source={needleSource} />
      <div className="ForgeWorkbench__trackTicks" />
    </div>
    <div className="ForgeWorkbench__trackLabels">
      <span className="is-good">ХОРОШО</span>
      <span className="is-perfect">ИДЕАЛЬНО</span>
    </div>
    <div className="ForgeWorkbench__trackFoot">
      <ForgeTimer source={timerSource} lowAt={2} />
      <span className="ForgeWorkbench__hintChip">Вода шипит, металл остывает</span>
      <Button className="ForgeWorkbench__strike" icon="tint" content="ОКУНУТЬ" onClick={onQuench} />
    </div>
  </div>
);

const ProcessingHud = ({ recipeName, progress }: { recipeName?: string; progress: number }) => (
  <div className="ForgeWorkbench__hud ForgeWorkbench__hud--processing">
    <div className="ForgeWorkbench__hudHead">
      <div>
        <span>ПОДГОТОВКА ЗАГОТОВКИ</span>
        <b>{recipeName || 'Обработка'}</b>
      </div>
      <b className="ForgeWorkbench__progressValue">{Math.floor(progress)}%</b>
    </div>
    <div className="ForgeWorkbench__bar">
      <i style={{ width: `${Math.min(100, progress)}%` }} />
    </div>
    <small>Станок режет и прокатывает металл. Приготовьтесь к ковке.</small>
  </div>
);

const ResultReveal = ({
  product,
  accent,
  stars,
}: {
  product: any;
  accent: string;
  stars: string;
}) => (
  <div className="ForgeWorkbench__reveal">
    <span>РАБОТА ЗАВЕРШЕНА</span>
    <div className="ForgeWorkbench__revealArt">
      <img alt={product.name} src={`data:image/png;base64,${product.icon}`} />
    </div>
    <b>{product.name}</b>
    <em style={{ color: accent }}>
      {stars || '···'} <small>{product.quality_name}</small>
    </em>
    <div className="ForgeWorkbench__revealStats">
      {(product.stats || []).slice(0, 4).map((stat, index) => (
        <i key={index}>
          <span>{stat.label}</span>
          {stat.value}
        </i>
      ))}
    </div>
    {!!product.affix_name && (
      <small className="ForgeWorkbench__revealAffix" style={{ color: product.affix_color }}>
        Руна «{product.affix_name}»: {product.affix_desc}
      </small>
    )}
  </div>
);

const TrayStrip = ({ ingots }: { ingots: any[] }) => (
  <div className="ForgeWorkbench__trayStrip">
    {ingots.map((ingot: any, index: number) => (
      <div
        key={index}
        className="ForgeWorkbench__ingot is-loaded"
        style={{
          borderColor: ingot.quality_color,
          boxShadow: `inset 0 0 18px ${ingot.quality_color}33`,
        }}>
        <b>{ingot.material}</b>
        <small>{ingot.quality}</small>
        <em title={`Чистота: ${ingot.purity_name}`}>
          {ingot.form} · Ч{ingot.purity}/{ingot.purity_max}
        </em>
      </div>
    ))}
  </div>
);

const ForgeConsole = ({
  message,
  heldLabel,
  points,
  upgradeLabel,
  phase,
  canStart,
  primaryHint,
  onEject,
  onStart,
}: {
  message?: string;
  heldLabel: string;
  points: number;
  upgradeLabel: string;
  phase: string;
  canStart: boolean;
  primaryHint: string;
  onEject: () => void;
  onStart: () => void;
}) => (
  <div className="ForgeWorkbench__console">
    <div className="ForgeWorkbench__consoleCopy">
      <span>{message || 'Загрузите слиток, выберите чертёж и начните ковку.'}</span>
      <em>
        {heldLabel}
        {points > 0 ? ` · Очки: ${points}` : ''}
        {upgradeLabel ? ` · ${upgradeLabel}` : ''}
      </em>
    </div>
    <div className="ForgeWorkbench__consoleActions">
      {phase === 'idle' && (
        <Button className="ForgeWorkbench__ghost" icon="eject" content="Выгрузить" onClick={onEject} />
      )}
      {phase === 'idle' && (
        <Button
          className={`ForgeWorkbench__primary ${canStart ? 'is-ready' : ''}`}
          icon="play"
          content="НАЧАТЬ КОВКУ"
          tooltip={primaryHint}
          onClick={onStart}
          disabled={!canStart}
        />
      )}
    </div>
  </div>
);

const RecipeBook = ({
  tab,
  onTab,
  selectedRecipe,
  selectedRequirements,
  visibleRecipes,
  phase,
  onSelect,
  codex,
  lastProduct,
  resultAccent,
  qualityStars,
}: {
  tab: string;
  onTab: (tab: string) => void;
  selectedRecipe: any;
  selectedRequirements: any[];
  visibleRecipes: any[];
  phase: string;
  onSelect: (id: string) => void;
  codex: any;
  lastProduct: any;
  resultAccent: string;
  qualityStars: string;
}) => (
  <aside className="ForgeWorkbench__book">
    <div className="ForgeWorkbench__bookHead">
      <div>
        <span>{tab === 'codex' ? 'НАСЛЕДИЕ' : 'ЧЕРТЕЖИ'}</span>
        <b>{tab === 'codex' ? 'Кодекс мастера' : 'Форма, металл, ковка'}</b>
      </div>
      {tab !== 'codex' && visibleRecipes.length > 0 && <em>{visibleRecipes.length}</em>}
    </div>

    <div className="ForgeWorkbench__tabs">
      {tabs.map((item) => (
        <button
          type="button"
          key={item.key}
          className={tab === item.key ? 'is-active' : ''}
          onClick={() => onTab(item.key)}>
          <Icon name={item.icon} />
          <span>{item.label}</span>
        </button>
      ))}
    </div>

    {tab !== 'codex' && selectedRecipe && (
      <div className="ForgeWorkbench__selectedReq">
        <b>{selectedRecipe.name}</b>
        <div>
          {selectedRequirements.map((requirement: any, index: number) => (
            <span key={index} className={requirement.missing ? 'is-missing' : ''}>
              {requirement.text}
            </span>
          ))}
        </div>
      </div>
    )}

    <div className="ForgeWorkbench__recipes">
      {tab === 'codex' ? (
        <CodexPanel codex={codex} />
      ) : (
        <>
          {visibleRecipes.map((recipe) => {
            const requirements = recipe.requirement_status || [];
            return (
              <Tooltip
                key={recipe.id}
                position="left-start"
                content={
                  <div className="ForgeWorkbench__recipeTooltip">
                    <b>{recipe.name}</b>
                    <small>{recipe.desc}</small>
                    {!!recipe.form && <em>Форма: {recipe.form}</em>}
                    <div className="ForgeWorkbench__recipeReqList">
                      {requirements.length ? (
                        requirements.map((requirement: any, index: number) => (
                          <span
                            key={index}
                            className={requirement.missing ? 'is-missing' : ''}>
                            {requirement.text}
                          </span>
                        ))
                      ) : (
                        <span>Нет требований</span>
                      )}
                    </div>
                    {!recipe.available && !!recipe.blocked && (
                      <em className="is-missing">{recipe.blocked}</em>
                    )}
                  </div>
                }>
                <button
                  type="button"
                  className={`ForgeWorkbench__recipe ${recipe.id === selectedRecipe?.id ? 'is-selected' : ''} ${recipe.available ? 'is-available' : 'is-locked'}`}
                  disabled={phase !== 'idle'}
                  onClick={() => onSelect(recipe.id)}>
                  <span className="ForgeWorkbench__recipeMark">
                    <RecipeGlyph category={recipe.category} unique={recipe.unique} />
                  </span>
                  <span className="ForgeWorkbench__recipeCopy">
                    <b>{recipe.name}</b>
                  </span>
                  <span className="ForgeWorkbench__recipeCost">
                    {recipe.ingot_cost}
                    <small>заг.</small>
                  </span>
                </button>
              </Tooltip>
            );
          })}
          {!visibleRecipes.length && (
            <div className="ForgeWorkbench__empty">Нет чертежей в этой категории.</div>
          )}
        </>
      )}
    </div>

    {tab !== 'codex' && (lastProduct.icon || lastProduct.name) && (
      <div className={`ForgeWorkbench__result ${lastProduct.icon ? 'has-item' : ''}`}>
        <div className="ForgeWorkbench__resultArt">
          {lastProduct.icon ? (
            <img alt={lastProduct.name} src={`data:image/png;base64,${lastProduct.icon}`} />
          ) : (
            <RecipeGlyph category="weapon" />
          )}
        </div>
        <div className="ForgeWorkbench__resultCopy">
          <span>ПОСЛЕДНЯЯ РАБОТА</span>
          <b>{lastProduct.name || 'Ещё ничего не выковано'}</b>
          <em className="ForgeWorkbench__resultStars" style={{ color: resultAccent }}>
            {qualityStars || '···'} <small>{lastProduct.quality_name || '—'}</small>
          </em>
          {!!lastProduct.affix_name && (
            <em
              className="ForgeWorkbench__affixBadge"
              style={{ borderColor: lastProduct.affix_color, color: lastProduct.affix_color }}>
              Руна «{lastProduct.affix_name}»: {lastProduct.affix_desc}
            </em>
          )}
          {!!lastProduct.stats?.length && (
            <div className="ForgeWorkbench__stats">
              {lastProduct.stats.map((stat, index) => (
                <i key={index}>
                  <em>{stat.label}</em>
                  {stat.value}
                </i>
              ))}
            </div>
          )}
        </div>
      </div>
    )}
  </aside>
);

const areRequirementsEqual = (a: any[], b: any[]) => {
  if (a === b) {
    return true;
  }
  if (!a || !b || a.length !== b.length) {
    return false;
  }
  for (let i = 0; i < a.length; i++) {
    if (a[i].text !== b[i].text || a[i].missing !== b[i].missing) {
      return false;
    }
  }
  return true;
};

const areRecipesEqual = (a: any[], b: any[]) => {
  if (a === b) {
    return true;
  }
  if (!a || !b || a.length !== b.length) {
    return false;
  }
  for (let i = 0; i < a.length; i++) {
    const left = a[i];
    const right = b[i];
    if (
      left.id !== right.id ||
      left.name !== right.name ||
      left.desc !== right.desc ||
      left.form !== right.form ||
      left.available !== right.available ||
      left.blocked !== right.blocked ||
      left.ingot_cost !== right.ingot_cost ||
      left.unique !== right.unique ||
      left.category !== right.category
    ) {
      return false;
    }
    if (!areRequirementsEqual(left.requirement_status || [], right.requirement_status || [])) {
      return false;
    }
  }
  return true;
};

const areProductsEqual = (a: any, b: any) => {
  if (a === b) {
    return true;
  }
  if (!a || !b) {
    return false;
  }
  if (
    a.name !== b.name ||
    a.icon !== b.icon ||
    a.quality !== b.quality ||
    a.quality_name !== b.quality_name ||
    a.affix_name !== b.affix_name ||
    a.affix_desc !== b.affix_desc ||
    a.affix_color !== b.affix_color
  ) {
    return false;
  }
  const leftStats = a.stats || [];
  const rightStats = b.stats || [];
  if (leftStats.length !== rightStats.length) {
    return false;
  }
  for (let i = 0; i < leftStats.length; i++) {
    if (leftStats[i].label !== rightStats[i].label || leftStats[i].value !== rightStats[i].value) {
      return false;
    }
  }
  return true;
};

const areIngotsEqual = (a: any[], b: any[]) => {
  if (a === b) {
    return true;
  }
  if (!a || !b || a.length !== b.length) {
    return false;
  }
  for (let i = 0; i < a.length; i++) {
    const left = a[i];
    const right = b[i];
    if (
      left.material !== right.material ||
      left.quality !== right.quality ||
      left.form !== right.form ||
      left.purity !== right.purity ||
      left.purity_max !== right.purity_max ||
      left.purity_name !== right.purity_name ||
      left.quality_color !== right.quality_color
    ) {
      return false;
    }
  }
  return true;
};

const areRecipeBookPropsEqual = (prev: any, next: any) => {
  if (
    prev.tab !== next.tab ||
    prev.phase !== next.phase ||
    prev.onTab !== next.onTab ||
    prev.onSelect !== next.onSelect ||
    prev.resultAccent !== next.resultAccent ||
    prev.qualityStars !== next.qualityStars
  ) {
    return false;
  }
  if (next.tab === 'codex') {
    return prev.codex === next.codex;
  }
  if (prev.selectedRecipe?.id !== next.selectedRecipe?.id) {
    return false;
  }
  if (prev.selectedRecipe?.name !== next.selectedRecipe?.name) {
    return false;
  }
  if (!areRequirementsEqual(prev.selectedRequirements, next.selectedRequirements)) {
    return false;
  }
  if (!areRecipesEqual(prev.visibleRecipes, next.visibleRecipes)) {
    return false;
  }
  return areProductsEqual(prev.lastProduct, next.lastProduct);
};

const areNumbersEqual = (a: number[] | undefined, b: number[] | undefined) => {
  const left = a || [];
  const right = b || [];
  if (left.length !== right.length) {
    return false;
  }
  for (let i = 0; i < left.length; i++) {
    if (left[i] !== right[i]) {
      return false;
    }
  }
  return true;
};

const areFeedbackEqual = (a: ResultFeedback, b: ResultFeedback) =>
  a.text === b.text && a.result === b.result && a.key === b.key;

const areAnvilActionsEqual = (a: any[], b: any[]) => {
  if (a === b) {
    return true;
  }
  if (!a || !b || a.length !== b.length) {
    return false;
  }
  for (let i = 0; i < a.length; i++) {
    if (a[i].id !== b[i].id || a[i].name !== b[i].name || a[i].desc !== b[i].desc) {
      return false;
    }
  }
  return true;
};

const areAnvilPropsEqual = (prev: any, next: any) => {
  if (
    prev.onAnvil !== next.onAnvil ||
    prev.timerSource !== next.timerSource ||
    prev.combo !== next.combo ||
    prev.projectedQuality !== next.projectedQuality ||
    prev.projectedQualityColor !== next.projectedQualityColor ||
    !areFeedbackEqual(prev.feedback, next.feedback) ||
    !areAnvilActionsEqual(prev.anvilActions, next.anvilActions) ||
    !areNumbersEqual(prev.anvilSequence, next.anvilSequence)
  ) {
    return false;
  }
  const left = prev.minigame;
  const right = next.minigame;
  return (
    left.stage === right.stage &&
    left.total === right.total &&
    left.stage_name === right.stage_name &&
    left.active === right.active &&
    areNumbersEqual(left.results, right.results)
  );
};

const arePartsEqual = (a: any[], b: any[]) => {
  if (a === b) {
    return true;
  }
  if (!a || !b || a.length !== b.length) {
    return false;
  }
  for (let i = 0; i < a.length; i++) {
    if (
      a[i].id !== b[i].id ||
      a[i].name !== b[i].name ||
      a[i].is_target !== b[i].is_target
    ) {
      return false;
    }
  }
  return true;
};

const areAssemblyPropsEqual = (prev: any, next: any) => {
  if (
    prev.onAssemble !== next.onAssemble ||
    prev.timerSource !== next.timerSource ||
    prev.projectedQuality !== next.projectedQuality ||
    prev.projectedQualityColor !== next.projectedQualityColor ||
    prev.targetPart?.id !== next.targetPart?.id ||
    prev.targetPart?.name !== next.targetPart?.name ||
    !areFeedbackEqual(prev.feedback, next.feedback)
  ) {
    return false;
  }
  const left = prev.assembly;
  const right = next.assembly;
  return (
    left.step === right.step &&
    left.total === right.total &&
    left.combo === right.combo &&
    left.active === right.active &&
    areNumbersEqual(left.results, right.results) &&
    arePartsEqual(left.parts, right.parts)
  );
};

const areQuenchPropsEqual = (prev: any, next: any) => {
  if (
    prev.onQuench !== next.onQuench ||
    prev.timerSource !== next.timerSource ||
    prev.needleSource !== next.needleSource ||
    prev.projectedQuality !== next.projectedQuality ||
    prev.projectedQualityColor !== next.projectedQualityColor ||
    prev.targetWidth !== next.targetWidth ||
    prev.perfectLeft !== next.perfectLeft ||
    prev.perfectWidth !== next.perfectWidth
  ) {
    return false;
  }
  return (
    prev.quench.target_min === next.quench.target_min &&
    prev.quench.target_max === next.quench.target_max
  );
};

const MemoForgeHeader = memo(ForgeHeader);
const MemoAnvilHud = memo(AnvilHud, areAnvilPropsEqual);
const MemoAssemblyHud = memo(AssemblyHud, areAssemblyPropsEqual);
const MemoQuenchHud = memo(QuenchHud, areQuenchPropsEqual);
const MemoProcessingHud = memo(ProcessingHud);
const MemoResultReveal = memo(
  ResultReveal,
  (prev, next) =>
    prev.accent === next.accent &&
    prev.stars === next.stars &&
    areProductsEqual(prev.product, next.product),
);
const MemoTrayStrip = memo(TrayStrip, (prev, next) => areIngotsEqual(prev.ingots, next.ingots));
const MemoForgeConsole = memo(ForgeConsole);
const MemoRecipeBook = memo(RecipeBook, areRecipeBookPropsEqual);

const specialNames: Record<string, string> = {
  stamina: 'только стамина',
  silver: 'антимагия',
  gold: 'электропроводность',
  occult: 'оккультизм',
  uranium: 'радиация',
  wounding: 'глубокие раны',
  bananium: 'бананиум',
  bluespace: 'блюспейс',
};

const getMaterialTitle = (materialInfo: any) => {
  if (!materialInfo) {
    return undefined;
  }
  return [
    `Урон ×${materialInfo.damage}`,
    `Броня ×${materialInfo.armor}`,
    `Пробитие ×${materialInfo.penetration}`,
    materialInfo.magic_armor ? `Магия +${materialInfo.magic_armor}` : null,
    materialInfo.laser_armor ? `Лазер +${materialInfo.laser_armor}` : null,
    materialInfo.special ? specialNames[materialInfo.special] || materialInfo.special : null,
  ]
    .filter(Boolean)
    .join(' · ');
};

const getForgeGuide = (
  phase: string,
  ingotCount: number,
  selectedRecipe: any,
  missingRequirements: any[],
  canStart: boolean,
) => {
  if (phase === 'processing') {
    return { text: 'Идёт подготовка заготовки. Дождитесь окончания обработки.', ready: false };
  }
  if (phase === 'forging') {
    return { text: 'Повторите показанную последовательность ударов по наковальне.', ready: false };
  }
  if (phase === 'assembly') {
    return { text: 'Установите подсвеченную деталь. Неправильная деталь снижает качество.', ready: false };
  }
  if (phase === 'quenching') {
    return { text: 'Окуните изделие, когда указатель окажется в яркой зоне.', ready: false };
  }
  if (!ingotCount) {
    return { text: '1. Загрузите выплавленный слиток в лоток.', ready: false };
  }
  if (!selectedRecipe) {
    return { text: '2. Выберите чертёж справа.', ready: false };
  }
  if (missingRequirements.length) {
    return {
      text: `3. Не хватает: ${missingRequirements
        .slice(0, 3)
        .map((requirement: any) => requirement.text)
        .join(' · ')}`,
      ready: false,
    };
  }
  if (canStart) {
    return { text: '4. Всё готово. Нажмите «НАЧАТЬ КОВКУ».', ready: true };
  }
  return { text: selectedRecipe.blocked || 'Проверьте требования к рецепту.', ready: false };
};

const getPrimaryHint = (
  quenchActive: boolean,
  assemblyActive: boolean,
  minigameActive: boolean,
  phase: string,
  canStart: boolean,
  selectedRecipe: any,
) => {
  if (quenchActive) {
    return 'Окуните изделие, когда указатель в яркой зоне';
  }
  if (assemblyActive) {
    return 'Установите подсвеченную деталь';
  }
  if (minigameActive) {
    return 'Повторите последовательность приёмов';
  }
  if (phase === 'processing') {
    return 'Идёт подготовка заготовки';
  }
  if (canStart) {
    return 'Начать ковку';
  }
  return selectedRecipe ? selectedRecipe.blocked : 'Выберите чертёж';
};

const getForgePhase = (data: any, minigame: any, assembly: any, quench: any) => {
  if (quench.active) {
    return 'quenching';
  }
  if (assembly.active) {
    return 'assembly';
  }
  if (minigame.active) {
    return 'forging';
  }
  if (data.active) {
    return 'processing';
  }
  return 'idle';
};

const getHotColor = (materialColor: string | undefined, ingots: any[]) =>
  materialColor || ingots[0]?.quality_color || '#cf9d5d';

const getHeldLabel = (held: string | undefined) =>
  held ? `В руке: ${held}` : 'В руке: пусто';

const getUpgradeLabel = (upgrades: any) =>
  upgrades.speed || upgrades.precision
    ? `Апгрейды: +${upgrades.speed || 0}% скорость · +${upgrades.precision || 0} точность`
    : '';

const getQualityStars = (product: any) => '★'.repeat(Math.max(0, product.quality || 0));

const getResultAccent = (product: any) => {
  if ((product.quality || 0) > 0) {
    return product.quality_color;
  }
  if ((product.quality || 0) < 0) {
    return '#a34d36';
  }
  return '#9a7b45';
};

const getTimerSource = (
  phase: string,
  minigame: any,
  assembly: any,
  quench: any,
  snapshotAt: number,
): ForgeTimerSource => {
  if (phase === 'forging') {
    return {
      timeLeft: minigame.time_left || 0,
      timeTotal: minigame.time_total || 1,
      resetKey: `forge-${minigame.stage}`,
      snapshotAt,
    };
  }
  if (phase === 'assembly') {
    return {
      timeLeft: assembly.time_left || 0,
      timeTotal: assembly.time_total || 1,
      resetKey: `assembly-${assembly.step}`,
      snapshotAt,
    };
  }
  if (phase === 'quenching') {
    return {
      timeLeft: quench.time_left || 0,
      timeTotal: quench.time_total || 1,
      resetKey: `quench-${quench.run || 0}`,
      snapshotAt,
    };
  }
  return { timeLeft: 0, timeTotal: 1, resetKey: 'idle', snapshotAt };
};

const getQuenchGeometry = (quench: any) => {
  const width = Math.max(0, (quench.target_max || 0) - (quench.target_min || 0));
  const center = ((quench.target_min || 0) + (quench.target_max || 0)) / 2;
  const perfectWidth = width * 0.35;
  return { width, perfectLeft: center - perfectWidth / 2, perfectWidth };
};

const getRootClass = (striking: boolean, held: any) =>
  `ForgeWorkbench ${striking ? 'is-striking' : ''} ${held ? 'has-held' : ''}`;

const canStartRecipe = (selectedRecipe: any, phase: string) =>
  !!selectedRecipe?.available && phase === 'idle';

const getRecipeRequirements = (selectedRecipe: any) =>
  selectedRecipe?.requirement_status || [];

const getAnvilActions = (minigame: any) => minigame.actions || [];

const getAnvilSequence = (minigame: any) => minigame.sequence || [];

const getPressStage = (minigame: any, assembly: any, quench: any) =>
  minigame.stage || (assembly.active || quench.active ? 3 : 0);

const hasAnvilMiss = (minigame: any) => (minigame.results || []).includes(-1);

export const UniversalForge = () => {
  const { act, data } = useBackend<any>();
  const dispatch = useDispatch();
  const {
    selected,
    skill = 0,
    quality_cap_name,
    points = 0,
    message,
    held,
    ingots = [],
    loaded_material,
    loaded_tier,
    loaded_purity = 0,
    purity_max = 2,
    material_color,
    mixed,
    upgrades = {},
    minigame = {},
    assembly = {},
    recipes = [],
    last_product = {},
    material_info,
    product_fresh = false,
    quench = {},
    codex = null,
    tutorial = false,
    combo = 0,
    best_combo = 0,
    combo_bonus = 0,
    projected_quality,
    projected_quality_color,
  } = data;

  const [tab, setTab] = useState('weapon');
  const [striking, setStriking] = useState(false);
  const strikeTimer = useRef<number | null>(null);

  // Новый объект data = новый серверный снимок. Таймер и стрелка закалки
  // читают его из стабильных ref-источников и обновляются сами.
  const dataRef = useRef(data);
  const snapshotAt = useRef(performance.now());
  if (dataRef.current !== data) {
    dataRef.current = data;
    snapshotAt.current = performance.now();
  }
  const timerSource = useRef<ForgeTimerSource>({
    timeLeft: 0,
    timeTotal: 1,
    resetKey: 'idle',
    snapshotAt: snapshotAt.current,
  });
  const quenchNeedle = useRef<SmoothNeedleSource>({
    marker: 0,
    active: false,
    speed: 70,
    direction: 1,
    snapshotAt: snapshotAt.current,
  });

  const beginWindowDrag = useCallback((event: MouseEvent<HTMLElement>) => {
    if (event.button !== 0) {
      return;
    }
    const target = event.target as HTMLElement;
    if (target.closest('button, .Button, input, a')) {
      return;
    }
    dragStartHandler(event);
  }, []);

  const performAnvil = useCallback(
    (action: string) => {
      act('anvil', { action, stage: minigame.stage });
      setStriking(true);
      if (strikeTimer.current !== null) {
        window.clearTimeout(strikeTimer.current);
      }
      strikeTimer.current = window.setTimeout(() => setStriking(false), 220);
    },
    [act, minigame.stage],
  );

  const closeForge = useCallback(() => dispatch(backendSuspendStart()), [dispatch]);
  const loadIngot = useCallback(() => act('load_ingot'), [act]);
  const loadComponent = useCallback(() => act('load_component'), [act]);
  const assemblePart = useCallback(
    (part: string) => act('assemble', { part, stage: assembly.step }),
    [act, assembly.step],
  );
  const quenchForge = useCallback(() => act('quench'), [act]);
  const ejectForge = useCallback(() => act('eject'), [act]);
  const startForge = useCallback(() => act('start'), [act]);
  const selectRecipe = useCallback((id: string) => act('select', { id }), [act]);

  const forgeFeedback = useResultFeedback(minigame.results, forgeResultLabel);
  const assemblyFeedback = useResultFeedback(assembly.results, assemblyResultLabel);

  const phase = getForgePhase(data, minigame, assembly, quench);
  const selectedRecipe = useMemo(
    () => recipes.find((recipe) => recipe.id === selected),
    [recipes, selected],
  );
  const visibleRecipes = useMemo(
    () =>
      recipes
        .filter((recipe) => recipe.category === tab)
        .sort((a, b) => Number(b.available) - Number(a.available)),
    [recipes, tab],
  );
  const targetPart = useMemo(
    () => (assembly.parts || []).find((part) => part.is_target),
    [assembly.parts],
  );
  const hotColor = getHotColor(material_color, ingots);
  const anvilActions = getAnvilActions(minigame);
  const anvilSequence = getAnvilSequence(minigame);
  const canStart = canStartRecipe(selectedRecipe, phase);
  const ingotCount = ingots.length;
  const selectedRequirements = getRecipeRequirements(selectedRecipe);
  const missingRequirements = useMemo(
    () => selectedRequirements.filter((requirement: any) => requirement.missing),
    [selectedRequirements],
  );
  const { text: guideText, ready: guideReady } = getForgeGuide(
    phase,
    ingotCount,
    selectedRecipe,
    missingRequirements,
    canStart,
  );
  const heldLabel = getHeldLabel(held);
  const upgradeLabel = getUpgradeLabel(upgrades);
  const qualityStars = getQualityStars(last_product);
  const resultAccent = getResultAccent(last_product);
  timerSource.current = getTimerSource(phase, minigame, assembly, quench, snapshotAt.current);
  quenchNeedle.current = {
    marker: quench.position || 0,
    active: !!quench.active,
    speed: quench.speed || 70,
    direction: quench.direction || 1,
    resetKey: `quench-${quench.run || 0}`,
    snapshotAt: snapshotAt.current,
  };
  const {
    width: quenchTargetWidth,
    perfectLeft: quenchPerfectLeft,
    perfectWidth: quenchPerfectWidth,
  } = getQuenchGeometry(quench);
  const primaryHint = getPrimaryHint(
    !!quench.active,
    !!assembly.active,
    !!minigame.active,
    phase,
    canStart,
    selectedRecipe,
  );
  const materialTitle = getMaterialTitle(material_info);

  return (
    <Window width={1200} height={760} theme="ntos">
      <Window.Content fitted scrollable={false}>
        <div className={getRootClass(striking, held)}>
          <MemoForgeHeader
            skill={skill}
            qualityCapName={quality_cap_name}
            materialTitle={materialTitle}
            loadedMaterial={loaded_material}
            mixed={mixed}
            hasMaterialInfo={!!material_info}
            materialDamage={material_info?.damage}
            loadedPurity={loaded_purity}
            purityMax={purity_max}
            loadedTier={loaded_tier}
            combo={combo}
            bestCombo={best_combo}
            comboBonus={combo_bonus}
            onMouseDown={beginWindowDrag}
            onClose={closeForge}
          />

          {!!tutorial && (
            <div className={`ForgeWorkbench__guide ${guideReady ? 'is-ready' : ''}`}>
              {guideText}
            </div>
          )}

          <main className="ForgeWorkbench__layout">
            <section className="ForgeWorkbench__stage">
              <div className="ForgeWorkbench__canvas">
                <PressArt
                  phase={phase}
                  color={hotColor}
                  striking={striking}
                  stage={getPressStage(minigame, assembly, quench)}
                  hasMiss={hasAnvilMiss(minigame)}
                />
                <div className={`ForgeWorkbench__impact ${striking ? 'is-active' : ''}`} />

                <button
                  type="button"
                  className="ForgeWorkbench__zone ForgeWorkbench__zone--tray"
                  title="Лоток: только выплавленные слитки"
                  onClick={loadIngot}
                  disabled={phase !== 'idle'}>
                  <span>ЛОТОК</span>
                  <small>положить заготовку</small>
                </button>
                <button
                  type="button"
                  className="ForgeWorkbench__zone ForgeWorkbench__zone--component"
                  title="Детали: компоненты, ткань, реагенты и газ"
                  onClick={loadComponent}
                  disabled={phase !== 'idle'}>
                  <span>ДЕТАЛИ</span>
                  <small>загрузить компонент</small>
                </button>

                {!!ingots.length && <MemoTrayStrip ingots={ingots} />}

                {!!minigame.active && (
                  <MemoAnvilHud
                    minigame={minigame}
                    combo={combo}
                    projectedQuality={projected_quality}
                    projectedQualityColor={projected_quality_color}
                    anvilActions={anvilActions}
                    anvilSequence={anvilSequence}
                    onAnvil={performAnvil}
                    feedback={forgeFeedback}
                    timerSource={timerSource}
                  />
                )}

                {!!assembly.active && (
                  <MemoAssemblyHud
                    assembly={assembly}
                    targetPart={targetPart}
                    projectedQuality={projected_quality}
                    projectedQualityColor={projected_quality_color}
                    onAssemble={assemblePart}
                    feedback={assemblyFeedback}
                    timerSource={timerSource}
                  />
                )}

                {!!quench.active && (
                  <MemoQuenchHud
                    quench={quench}
                    projectedQuality={projected_quality}
                    projectedQualityColor={projected_quality_color}
                    targetWidth={quenchTargetWidth}
                    perfectLeft={quenchPerfectLeft}
                    perfectWidth={quenchPerfectWidth}
                    timerSource={timerSource}
                    needleSource={quenchNeedle}
                    onQuench={quenchForge}
                  />
                )}

                {phase === 'processing' && (
                  <MemoProcessingHud
                    recipeName={selectedRecipe?.name}
                    progress={data.progress || 0}
                  />
                )}

                {!!product_fresh && !!last_product.icon && (
                  <MemoResultReveal
                    product={last_product}
                    accent={resultAccent}
                    stars={qualityStars}
                  />
                )}
              </div>

              <MemoForgeConsole
                message={message}
                heldLabel={heldLabel}
                points={points}
                upgradeLabel={upgradeLabel}
                phase={phase}
                canStart={canStart}
                primaryHint={primaryHint}
                onEject={ejectForge}
                onStart={startForge}
              />
            </section>

            <MemoRecipeBook
              tab={tab}
              onTab={setTab}
              selectedRecipe={selectedRecipe}
              selectedRequirements={selectedRequirements}
              visibleRecipes={visibleRecipes}
              phase={phase}
              onSelect={selectRecipe}
              codex={codex}
              lastProduct={last_product}
              resultAccent={resultAccent}
              qualityStars={qualityStars}
            />
          </main>
        </div>
      </Window.Content>
    </Window>
  );
};
