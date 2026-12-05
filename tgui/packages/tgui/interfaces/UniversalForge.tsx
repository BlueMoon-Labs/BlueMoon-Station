import './UniversalForge.scss';
import './UniversalForgeSkin.scss';

import type { MouseEvent } from 'react';
import { memo, useEffect, useRef, useState } from 'react';

import { useBackend } from '../backend';
import { Button, Icon, Tooltip } from '../components';
import { dragStartHandler } from '../drag';
import { Window } from '../layouts';
import { SmoothNeedle } from './SmoothNeedle';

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

// eslint-disable-next-line complexity
export const UniversalForge = () => {
  const { act, data } = useBackend<any>();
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

  const performAnvil = (action: string) => {
    act('anvil', { action });
    setStriking(true);
    if (strikeTimer.current !== null) {
      window.clearTimeout(strikeTimer.current);
    }
    strikeTimer.current = window.setTimeout(() => setStriking(false), 220);
  };

  const [forgeFeedback, setForgeFeedback] = useState('');
  const [forgeFeedbackResult, setForgeFeedbackResult] = useState(0);
  const [forgeFeedbackKey, setForgeFeedbackKey] = useState(0);
  const [assemblyFeedback, setAssemblyFeedback] = useState('');
  const [assemblyFeedbackResult, setAssemblyFeedbackResult] = useState(0);
  const [assemblyFeedbackKey, setAssemblyFeedbackKey] = useState(0);
  const forgeCount = useRef(0);
  const assemblyCount = useRef(0);

  useEffect(() => {
    const results = minigame.results || [];
    if (results.length > forgeCount.current && results.length) {
      const result = results[results.length - 1];
      setForgeFeedbackResult(result);
      setForgeFeedback(result === 2 ? 'ИДЕАЛЬНО' : result === 1 ? 'ХОРОШО' : result === 0 ? 'СЛАБО' : 'ПРОМАХ');
      const timer = window.setTimeout(() => setForgeFeedback(''), 720);
      forgeCount.current = results.length;
      return () => window.clearTimeout(timer);
    }
    forgeCount.current = results.length;
  }, [minigame.results?.length]);

  useEffect(() => {
    const results = assembly.results || [];
    if (results.length > assemblyCount.current && results.length) {
      const result = results[results.length - 1];
      setAssemblyFeedbackResult(result);
      setAssemblyFeedback(result > 0 ? 'ДЕТАЛЬ УСТАНОВЛЕНА' : 'НЕ ТА ДЕТАЛЬ');
      const timer = window.setTimeout(() => setAssemblyFeedback(''), 720);
      assemblyCount.current = results.length;
      return () => window.clearTimeout(timer);
    }
    assemblyCount.current = results.length;
  }, [assembly.results?.length]);

  const phase = quench.active
    ? 'quenching'
    : assembly.active
      ? 'assembly'
      : minigame.active
        ? 'forging'
        : data.active
          ? 'processing'
          : 'idle';
  const selectedRecipe = recipes.find((recipe) => recipe.id === selected);
  const visibleRecipes = recipes
    .filter((recipe) => recipe.category === tab)
    .sort((a, b) => Number(b.available) - Number(a.available));
  const targetPart = (assembly.parts || []).find((part) => part.is_target);
  const hotColor = material_color || ingots[0]?.quality_color || '#cf9d5d';
  const anvilActions = minigame.actions || [];
  const anvilSequence = minigame.sequence || [];
  const canStart = !!selectedRecipe?.available && phase === 'idle';
  const ingotCount = ingots.length;
  const selectedRequirements = selectedRecipe?.requirement_status || [];
  const missingRequirements = selectedRequirements.filter((requirement: any) => requirement.missing);
  let guideText = '';
  let guideReady = false;
  if (phase === 'processing') {
    guideText = 'Идёт подготовка заготовки. Дождитесь окончания обработки.';
  } else if (phase === 'forging') {
    guideText = 'Повторите показанную последовательность ударов по наковальне.';
  } else if (phase === 'assembly') {
    guideText = 'Установите подсвеченную деталь. Неправильная деталь снижает качество.';
  } else if (phase === 'quenching') {
    guideText = 'Окуните изделие, когда указатель окажется в яркой зоне.';
  } else if (!ingotCount) {
    guideText = '1. Загрузите выплавленный слиток в лоток.';
  } else if (!selectedRecipe) {
    guideText = '2. Выберите чертёж справа.';
  } else if (missingRequirements.length) {
    guideText = `3. Не хватает: ${missingRequirements
      .slice(0, 3)
      .map((requirement: any) => requirement.text)
      .join(' · ')}`;
  } else if (canStart) {
    guideText = '4. Всё готово. Нажмите «НАЧАТЬ КОВКУ».';
    guideReady = true;
  } else {
    guideText = selectedRecipe.blocked || 'Проверьте требования к рецепту.';
  }
  const heldLabel = held ? `В руке: ${held}` : 'В руке: пусто';
  const upgradeLabel =
    upgrades.speed || upgrades.precision
      ? `Апгрейды: +${upgrades.speed || 0}% скорость · +${upgrades.precision || 0} точность`
      : '';
  const qualityStars = '★'.repeat(Math.max(0, last_product.quality || 0));
  const resultAccent =
    (last_product.quality || 0) > 0
      ? last_product.quality_color
      : (last_product.quality || 0) < 0
        ? '#a34d36'
        : '#9a7b45';
  const stageTimeLeft = Math.max(0, minigame.time_left || 0);
  const stageTimePct = minigame.time_total ? Math.max(0, Math.min(100, (stageTimeLeft / minigame.time_total) * 100)) : 0;
  const assemblyTimeLeft = Math.max(0, assembly.time_left || 0);
  const assemblyTimePct = assembly.time_total ? Math.max(0, Math.min(100, (assemblyTimeLeft / assembly.time_total) * 100)) : 0;
  const quenchTargetWidth = Math.max(0, (quench.target_max || 0) - (quench.target_min || 0));
  const quenchTargetCenter = ((quench.target_min || 0) + (quench.target_max || 0)) / 2;
  const quenchPerfectWidth = quenchTargetWidth * 0.35;
  const quenchPerfectLeft = quenchTargetCenter - quenchPerfectWidth / 2;
  const quenchTimeLeft = Math.max(0, quench.time_left || 0);
  const quenchTimePct = quench.time_total ? Math.max(0, Math.min(100, (quenchTimeLeft / quench.time_total) * 100)) : 0;
  const primaryHint = quench.active
    ? 'Окуните изделие, когда указатель в яркой зоне'
    : assembly.active
      ? 'Установите подсвеченную деталь'
      : minigame.active
        ? 'Повторите последовательность приёмов'
        : phase === 'processing'
          ? 'Идёт подготовка заготовки'
          : canStart
            ? 'Начать ковку'
            : selectedRecipe
              ? selectedRecipe.blocked
              : 'Выберите чертёж';
  const comboClass = combo >= 3 ? 'is-hot' : combo >= 2 ? 'is-warm' : '';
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
  const materialTitle = material_info
    ? [
        `Урон ×${material_info.damage}`,
        `Броня ×${material_info.armor}`,
        `Пробитие ×${material_info.penetration}`,
        material_info.magic_armor ? `Магия +${material_info.magic_armor}` : null,
        material_info.laser_armor ? `Лазер +${material_info.laser_armor}` : null,
        material_info.special ? specialNames[material_info.special] || material_info.special : null,
      ]
        .filter(Boolean)
        .join(' · ')
    : undefined;

  return (
    <Window width={1200} height={760} theme="ntos">
      <Window.Content fitted scrollable={false}>
        <div className={`ForgeWorkbench ${striking ? 'is-striking' : ''} ${held ? 'has-held' : ''}`}>
          <header className="ForgeWorkbench__rail" onMouseDown={beginWindowDrag}>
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
                <small>Потолок: {quality_cap_name || '—'}</small>
              </div>
              <div className="ForgeWorkbench__gaugeCell ForgeWorkbench__gaugeCell--material" title={materialTitle}>
                <span>МАТЕРИАЛ</span>
                <b>{loaded_material || (mixed ? 'СМЕШАН' : '—')}</b>
                <small>
                  {material_info
                    ? `Урон ×${material_info.damage} · Ч ${loaded_purity}/${purity_max}`
                    : loaded_tier
                      ? `Уровень ${loaded_tier} · Ч ${loaded_purity}/${purity_max}`
                      : 'Заготовки одного сплава'}
                </small>
              </div>
              <div className={`ForgeWorkbench__gaugeCell ForgeWorkbench__combo ${comboClass}`}>
                <span>СЕРИЯ</span>
                <b>
                  {combo || best_combo ? (
                    <>
                      x{combo}
                      <small> / лучшая x{best_combo}</small>
                    </>
                  ) : (
                    '—'
                  )}
                </b>
                <em>{combo_bonus > 0 ? `+${combo_bonus} к качеству` : '3 идеальных удара = бонус'}</em>
              </div>
            </div>

            <span className="ForgeWorkbench__dragGrip" />
            <Button className="ForgeWorkbench__close" icon="xmark" onClick={() => act('close')} />
          </header>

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
                  stage={minigame.stage || (assembly.active || quench.active ? 3 : 0)}
                  hasMiss={(minigame.results || []).includes(-1)}
                />
                <div className={`ForgeWorkbench__impact ${striking ? 'is-active' : ''}`} />

                <button
                  type="button"
                  className="ForgeWorkbench__zone ForgeWorkbench__zone--tray"
                  title="Лоток: только выплавленные слитки"
                  onClick={() => act('load_ingot')}
                  disabled={phase !== 'idle'}>
                  <span>ЛОТОК</span>
                  <small>положить заготовку</small>
                </button>
                <button
                  type="button"
                  className="ForgeWorkbench__zone ForgeWorkbench__zone--component"
                  title="Детали: компоненты, ткань, реагенты и газ"
                  onClick={() => act('load_component')}
                  disabled={phase !== 'idle'}>
                  <span>ДЕТАЛИ</span>
                  <small>загрузить компонент</small>
                </button>

                {!!ingots.length && (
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
                )}

                {!!minigame.active && (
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
                      {!!projected_quality && (
                        <div className="ForgeWorkbench__forecast" style={{ borderColor: projected_quality_color }}>
                          <span>ПРОГНОЗ</span>
                          <b style={{ color: projected_quality_color }}>{projected_quality}</b>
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
                          onClick={() => performAnvil(action.id)}>
                          <b>{action.name}</b>
                          <small>{action.desc}</small>
                        </button>
                      ))}
                    </div>

                    {!!forgeFeedback && (
                      <div key={forgeFeedbackKey} className={`ForgeWorkbench__feedback is-${forgeFeedbackResult}`} data-result={forgeFeedbackResult}>
                        {forgeFeedback}
                      </div>
                    )}

                    <div className="ForgeWorkbench__trackFoot">
                      <span className={`ForgeWorkbench__countdown ${stageTimeLeft < 3 ? 'is-low' : ''}`}>
                        <i style={{ width: `${stageTimePct}%` }} />
                        <em>{stageTimeLeft.toFixed(1)} с</em>
                      </span>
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
                )}

                {!!assembly.active && (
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
                      {!!projected_quality && (
                        <div className="ForgeWorkbench__forecast" style={{ borderColor: projected_quality_color }}>
                          <span>ПРОГНОЗ</span>
                          <b style={{ color: projected_quality_color }}>{projected_quality}</b>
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
                          onClick={() => act('assemble', { part: part.id })}>
                          <span>{part.name}</span>
                          <small>{part.is_target ? 'СЕЙЧАС' : 'ДЕТАЛЬ'}</small>
                        </button>
                      ))}
                    </div>
                    {!!assemblyFeedback && (
                      <div key={assemblyFeedbackKey} className={`ForgeWorkbench__feedback is-${assemblyFeedbackResult}`} data-result={assemblyFeedbackResult}>
                        {assemblyFeedback}
                      </div>
                    )}

                    <div className="ForgeWorkbench__trackFoot">
                      <span className={`ForgeWorkbench__countdown ${assemblyTimeLeft < 3 ? 'is-low' : ''}`}>
                        <i style={{ width: `${assemblyTimePct}%` }} />
                        <em>{assemblyTimeLeft.toFixed(1)} с</em>
                      </span>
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
                )}

                {!!quench.active && (
                  <div className="ForgeWorkbench__hud ForgeWorkbench__hud--quench">
                    <div className="ForgeWorkbench__hudHead">
                      <div>
                        <span>ФИНАЛЬНАЯ ЗАКАЛКА</span>
                        <b>Окуните изделие в закалочную ванну</b>
                      </div>
                      {!!projected_quality && (
                        <div className="ForgeWorkbench__forecast" style={{ borderColor: projected_quality_color }}>
                          <span>ПРОГНОЗ</span>
                          <b style={{ color: projected_quality_color }}>{projected_quality}</b>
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
                        style={{ left: `${quench.target_min || 0}%`, width: `${quenchTargetWidth}%` }}
                      />
                      <div
                        className="ForgeWorkbench__trackPerfect"
                        style={{ left: `${quenchPerfectLeft}%`, width: `${quenchPerfectWidth}%` }}
                      />
                      <SmoothNeedle
                        className="ForgeWorkbench__trackNeedle"
                        marker={quench.position || 0}
                        active={!!quench.active}
                        speed={quench.speed || 70}
                        direction={quench.direction || 1}
                      />
                      <div className="ForgeWorkbench__trackTicks" />
                    </div>
                    <div className="ForgeWorkbench__trackLabels">
                      <span className="is-good">ХОРОШО</span>
                      <span className="is-perfect">ИДЕАЛЬНО</span>
                    </div>
                    <div className="ForgeWorkbench__trackFoot">
                      <span className={`ForgeWorkbench__countdown ${quenchTimeLeft < 2 ? 'is-low' : ''}`}>
                        <i style={{ width: `${quenchTimePct}%` }} />
                        <em>{quenchTimeLeft.toFixed(1)} с</em>
                      </span>
                      <span className="ForgeWorkbench__hintChip">Вода шипит, металл остывает</span>
                      <Button className="ForgeWorkbench__strike" icon="tint" content="ОКУНУТЬ" onClick={() => act('quench')} />
                    </div>
                  </div>
                )}

                {phase === 'processing' && (
                  <div className="ForgeWorkbench__hud ForgeWorkbench__hud--processing">
                    <div className="ForgeWorkbench__hudHead">
                      <div>
                        <span>ПОДГОТОВКА ЗАГОТОВКИ</span>
                        <b>{selectedRecipe?.name || 'Обработка'}</b>
                      </div>
                      <b className="ForgeWorkbench__progressValue">{Math.floor(data.progress || 0)}%</b>
                    </div>
                    <div className="ForgeWorkbench__bar">
                      <i style={{ width: `${Math.min(100, data.progress || 0)}%` }} />
                    </div>
                    <small>Станок режет и прокатывает металл. Приготовьтесь к ковке.</small>
                  </div>
                )}

                {!!product_fresh && !!last_product.icon && (
                  <div className="ForgeWorkbench__reveal">
                    <span>РАБОТА ЗАВЕРШЕНА</span>
                    <div className="ForgeWorkbench__revealArt">
                      <img alt={last_product.name} src={`data:image/png;base64,${last_product.icon}`} />
                    </div>
                    <b>{last_product.name}</b>
                    <em style={{ color: resultAccent }}>
                      {qualityStars || '···'} <small>{last_product.quality_name}</small>
                    </em>
                    <div className="ForgeWorkbench__revealStats">
                      {(last_product.stats || []).slice(0, 4).map((stat, index) => (
                        <i key={index}>
                          <span>{stat.label}</span>
                          {stat.value}
                        </i>
                      ))}
                    </div>
                    {!!last_product.affix_name && (
                      <small className="ForgeWorkbench__revealAffix" style={{ color: last_product.affix_color }}>
                        Руна «{last_product.affix_name}»: {last_product.affix_desc}
                      </small>
                    )}
                  </div>
                )}
              </div>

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
                    <Button
                      className="ForgeWorkbench__ghost"
                      icon="eject"
                      content="Выгрузить"
                      onClick={() => act('eject')}
                    />
                  )}
                  {phase === 'idle' && (
                    <Button
                      className={`ForgeWorkbench__primary ${canStart ? 'is-ready' : ''}`}
                      icon="play"
                      content="НАЧАТЬ КОВКУ"
                      tooltip={primaryHint}
                      onClick={() => act('start')}
                      disabled={!canStart}
                    />
                  )}
                </div>
              </div>
            </section>

            <aside className="ForgeWorkbench__book">
              <div className="ForgeWorkbench__bookHead">
                <div>
                  <span>{tab === 'codex' ? 'НАСЛЕДИЕ' : 'ЧЕРТЕЖИ'}</span>
                  <b>{tab === 'codex' ? 'Кодекс мастера' : 'Форма, металл, ковка'}</b>
                </div>
                {tab !== 'codex' && visibleRecipes.length > 0 && (
                  <em>{visibleRecipes.length}</em>
                )}
              </div>

              <div className="ForgeWorkbench__tabs">
                {tabs.map((item) => (
                  <button
                    type="button"
                    key={item.key}
                    className={tab === item.key ? 'is-active' : ''}
                    onClick={() => setTab(item.key)}>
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
                      <span
                        key={index}
                        className={requirement.missing ? 'is-missing' : ''}>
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
                            className={`ForgeWorkbench__recipe ${recipe.id === selected ? 'is-selected' : ''} ${recipe.available ? 'is-available' : 'is-locked'}`}
                            disabled={phase !== 'idle'}
                            onClick={() => act('select', { id: recipe.id })}>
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
                      <div className="ForgeWorkbench__empty">
                        Нет чертежей в этой категории.
                      </div>
                    )}
                  </>
                )}
              </div>

              {tab !== 'codex' && (last_product.icon || last_product.name) && (
              <div className={`ForgeWorkbench__result ${last_product.icon ? 'has-item' : ''}`}>
                <div className="ForgeWorkbench__resultArt">
                  {last_product.icon ? (
                    <img alt={last_product.name} src={`data:image/png;base64,${last_product.icon}`} />
                  ) : (
                    <RecipeGlyph category="weapon" />
                  )}
                </div>
                <div className="ForgeWorkbench__resultCopy">
                  <span>ПОСЛЕДНЯЯ РАБОТА</span>
                  <b>{last_product.name || 'Ещё ничего не выковано'}</b>
                  <em className="ForgeWorkbench__resultStars" style={{ color: resultAccent }}>
                    {qualityStars || '···'} <small>{last_product.quality_name || '—'}</small>
                  </em>
                  {!!last_product.affix_name && (
                    <em className="ForgeWorkbench__affixBadge" style={{ borderColor: last_product.affix_color, color: last_product.affix_color }}>
                      Руна «{last_product.affix_name}»: {last_product.affix_desc}
                    </em>
                  )}
                  {!!last_product.stats?.length && (
                    <div className="ForgeWorkbench__stats">
                      {last_product.stats.map((stat, index) => (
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
          </main>
        </div>
      </Window.Content>
    </Window>
  );
};
