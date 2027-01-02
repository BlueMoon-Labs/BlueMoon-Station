import './Objective.scss';

import { useState } from 'react';

import { useBackend } from '../backend';
import { Button, Icon } from '../components';
import { PlanetIcon } from '../components/PlanetIcon';
import { Window } from '../layouts';

const TIERS = {
  1: { numeral: 'I', label: 'Разведка', icon: 'compass', note: 'Первый шаг за пределы станции' },
  2: { numeral: 'II', label: 'Столкновение', icon: 'crosshairs', note: 'Усиленное сопротивление' },
  3: { numeral: 'III', label: 'Прорыв', icon: 'shield-halved', note: 'Тяжёлые цели и редкое снабжение' },
  4: { numeral: 'IV', label: 'Предел', icon: 'skull', note: 'Экстремальные операции' },
};

const SIGNALS = {
  abandoned: { icon: 'spider', label: 'Пауки ужаса' },
  xeno: { icon: 'biohazard', label: 'Ксеноморфы' },
  inteq: { icon: 'crosshairs', label: 'Вооружённый противник' },
  ratvar: { icon: 'gears', label: 'Заводные конструкции' },
  netherworld: { icon: 'ghost', label: 'Потусторонняя угроза' },
  blob: { icon: 'virus', label: 'Биологическая угроза' },
  city: { icon: 'biohazard', label: 'Заражённый объект' },
};

const BIOMES = {
  forest: { icon: 'tree', label: 'Лес', note: 'Зелёная поверхность и реки' },
  desert: { icon: 'sun', label: 'Пустыня', note: 'Песчаная поверхность и скалы' },
  snow: { icon: 'snowflake', label: 'Снег', note: 'Холод, снег и замёрзшие водоёмы' },
  lavaland: { icon: 'fire', label: 'Лаваленд', note: 'Лава и непригодная для дыхания атмосфера' },
  space: { icon: 'meteor', label: 'Космос', note: 'Выход в вакуум: проверьте скафандр и запас воздуха' },
};

const ENEMY_ICONS = ['user', 'shield-halved', 'skull', 'dragon'];

const MissionScene = ({ objective, compact = false }) => {
  const biome = BIOMES[objective.planet_biome] ? objective.planet_biome : 'space';
  return (
    <div className={`Objective__scene Objective__scene--${biome}${compact ? ' Objective__scene--compact' : ''}`} aria-hidden="true">
      <svg className="Objective__landscape" viewBox="0 0 400 160" preserveAspectRatio="xMidYMax slice">
        <g className="Objective__stars" fill="currentColor">
          <circle cx="27" cy="20" r="1" /><circle cx="98" cy="49" r="1.3" />
          <circle cx="166" cy="18" r="1" /><circle cx="255" cy="37" r="1.2" />
          <circle cx="369" cy="24" r="1.4" /><circle cx="311" cy="64" r="1" />
        </g>
        {biome !== 'space' && <PlanetIcon biome={biome} x={25} y={8} size={96} />}
        <path className="Objective__mountains" d="M0 130 53 76 96 111 148 62 209 124 270 85 326 116 377 66 400 99V160H0Z" />
        <path className="Objective__ground" d="M0 142 63 126 143 143 216 121 301 139 361 120 400 136V160H0Z" />
        {biome === 'lavaland' && <path className="Objective__lava" d="M0 150 70 140 147 153 213 139 280 154 351 143 400 151" />}
        {biome === 'forest' && <g className="Objective__trees"><path d="M28 122 40 86 52 122ZM66 135 80 96 94 135ZM319 126 333 87 347 126ZM359 133 372 100 385 133Z" /></g>}
        <g className="Objective__outpost" strokeWidth="1.5">
          <path d="M147 140V106H174V94H218V112H255V140Z" />
          <path d="M194 94V67M184 72H205M189 65H201M218 111V140M170 107V140" fill="none" />
          <path className="Objective__windows" d="M155 116H163V123H155ZM184 106H193V114H184ZM201 106H210V114H201ZM231 121H241V128H231Z" />
          <path d="M188 140V125H203V140" fill="none" />
        </g>
      </svg>
      <div className="Objective__missionEmblem"><Icon name={objective.mission_icon || 'crosshairs'} /></div>
      <div className="Objective__sceneCaption"><Icon name={BIOMES[biome].icon} /> {BIOMES[biome].label}</div>
    </div>
  );
};

export const Objective = () => {
  const { act, data } = useBackend();
  const {
    possible_objectives = [], active_objectives = [], difficulties = [],
    completions = 0, pending_rewards = 0, contract_limit = 6,
  } = data;
  const [tier, setTier] = useState(1);
  const [view, setView] = useState('contracts');
  const [focusedId, setFocusedId] = useState(null);
  const contracts = [...active_objectives, ...possible_objectives];
  const difficulty = difficulties.find((entry) => entry.level === tier);
  const unlocked = !!difficulty?.unlocked;
  const previousTierCompletions = difficulties.find((entry) => entry.level === tier - 1)?.completions || 0;
  const tierContracts = contracts.filter((entry) => entry.difficulty_level === tier);
  const visible = view === 'active' ? tierContracts.filter((entry) => !!entry.is_active) : tierContracts;
  const selected = visible.find((entry) => entry.id === focusedId) || visible[0];
  return (
    <Window width={1140} height={800} resizable theme="ntos">
      <Window.Content fitted scrollable={false}>
        <div className={`Objective Objective--tier${tier}`}>
          <header className="Objective__header">
            <div className="Objective__brand"><Icon name="shuttle-space" /><div><small>ЭКСПЕДИЦИОННЫЙ КОРПУС</small><h1>АВАНГАРД</h1><span>Оперативный атлас контрактов</span></div></div>
            <div className="Objective__metrics">
              <Metric icon="flag-checkered" value={completions} label="успешных экспедиций" />
              <Metric icon="satellite-dish" value={active_objectives.length} label="активных контрактов" />
              <Metric icon="boxes-stacked" value={pending_rewards} label="ящиков в доставке" />
            </div>
          </header>
          <div className="Objective__workspace">
            <nav className="Objective__tiers" aria-label="Тиры экспедиций">
              <div className="Objective__eyebrow">ДОПУСК К ОПЕРАЦИЯМ</div>
              {difficulties.map((entry) => {
                const presentation = TIERS[entry.level];
                const isOpen = !!entry.unlocked;
                const previousCompletions = difficulties.find((previous) => previous.level === entry.level - 1)?.completions || 0;
                const count = contracts.filter((contract) => contract.difficulty_level === entry.level).length;
                return (
                  <button key={entry.level} type="button" className={`Objective__tier Objective__tier--${entry.level}${tier === entry.level ? ' is-selected' : ''}${!isOpen ? ' is-locked' : ''}`} aria-pressed={tier === entry.level} onClick={() => setTier(entry.level)}>
                    <span className="Objective__tierNumeral">{presentation.numeral}</span>
                    <span className="Objective__tierText"><b>{presentation.label}</b><small>Тир {presentation.numeral} · {isOpen ? `${count}/${contract_limit} контрактов` : `побед в ${TIERS[entry.level - 1].numeral}: ${previousCompletions}/${entry.required_completions}`}</small></span>
                    <Icon name={isOpen ? presentation.icon : 'lock'} />
                  </button>
                );
              })}
            </nav>
            <main className="Objective__main">
              <nav className="Objective__tabs" aria-label="Разделы атласа">
                {[
                  ['contracts', 'layer-group', 'Контракты'],
                  ['active', 'satellite-dish', 'Активные'],
                  ['supply', 'box-open', 'Снабжение'],
                ].map(([id, icon, label]) => <button key={id} type="button" className={view === id ? 'is-selected' : ''} aria-pressed={view === id} onClick={() => setView(id)}><Icon name={icon} /> {label}</button>)}
              </nav>
              {difficulty && (
                <div className="Objective__tierHeading">
                  <div><div className="Objective__eyebrow">ТИР {TIERS[tier].numeral} / {difficulty.title}</div><h2>{TIERS[tier].label}</h2><p>{TIERS[tier].note}</p></div>
                  <div className="Objective__slots" aria-label={`Контрактов тира: ${tierContracts.length} из ${contract_limit}`}>
                    {Array.from({ length: contract_limit }, (_, index) => <i key={index} className={index < tierContracts.length ? 'is-filled' : ''} />)}
                  </div>
                </div>
              )}
              {!unlocked ? (
                <div className="Objective__locked"><Icon name="lock" size={4} /><h2>Допуск ещё не открыт</h2><p>Побед в тире {TIERS[tier - 1]?.numeral}: {previousTierCompletions} / {difficulty?.required_completions || 0}</p><div className="Objective__progress"><i style={{ width: `${Math.min(100, previousTierCompletions / (difficulty?.required_completions || 1) * 100)}%` }} /></div><p>Завершайте миссии предыдущего тира. После открытия здесь появятся три разных контракта.</p>{difficulty && <RewardPreview difficulty={difficulty} />}</div>
              ) : view === 'supply' ? (
                <div className="Objective__supply"><RewardPreview difficulty={difficulty} /><div className="Objective__supplyDiagram"><Icon name="flag-checkered" /><span>Успешная миссия</span><Icon name="arrow-right" /><Icon name="shuttle-space" /><span>Ближайший рейс карго</span><Icon name="arrow-right" /><Icon name="boxes-stacked" /></div><h3>Доставка снабжения</h3><p>Ящиков в очереди: <b>{pending_rewards}</b>. Награды доставляются бесплатно ближайшим шаттлом снабжения. Кредиты и очки за контракт не начисляются.</p><p>Каждая параллельная миссия выдаёт свою награду. Отмена не даёт награды и не увеличивает число побед.</p></div>
              ) : (
                <div className="Objective__board">
                  <div className="Objective__contractList" aria-label="Список контрактов">
                    {visible.length === 0 && <div className="Objective__empty"><Icon name={view === 'active' ? 'satellite-dish' : 'radar'} size={3} /><h3>{view === 'active' ? 'Нет активных миссий этого тира' : 'Ожидаем новые контракты'}</h3><p>{view === 'active' ? 'Выберите контракт и активируйте его маяк.' : 'Новые предложения поступят при очередном обновлении.'}</p></div>}
                    {visible.map((objective) => (
                      <button key={objective.id} type="button" className={`Objective__contract${selected?.id === objective.id ? ' is-selected' : ''}`} aria-pressed={selected?.id === objective.id} aria-label={`Контракт №${objective.id}: ${objective.name}`} onClick={() => setFocusedId(objective.id)}>
                        <MissionScene objective={objective} compact />
                        <div className="Objective__contractBody"><div className="Objective__contractMeta"><span>№{objective.id} · ТИР {TIERS[tier].numeral}</span><span className={objective.is_active ? 'Objective__activeTag' : ''}>{objective.is_active ? 'АКТИВЕН' : 'ДОСТУПЕН'}</span></div><h3>{objective.name}</h3><SignalBadge objective={objective} /><small className="Objective__location"><Icon name={objective.planet_biome ? 'globe' : 'meteor'} /> {objective.biome_name || 'Космическая руина'}</small></div>
                      </button>
                    ))}
                  </div>
                  <div className="Objective__dossier" aria-label="Досье контракта">
                    {selected ? <MissionDossier key={selected.id} objective={selected} difficulty={difficulty} onAssign={() => { setFocusedId(selected.id); act('assign', { id: selected.id }); }} onSelectReward={(department) => act('select_reward', { id: selected.id, department })} onRemove={() => act('remove', { id: selected.id })} /> : <div className="Objective__empty"><Icon name="compass" size={4} /><h3>Сектор ожидает приказа</h3><p>Выберите контракт в списке слева.</p></div>}
                  </div>
                </div>
              )}
            </main>
          </div>
        </div>
      </Window.Content>
    </Window>
  );
};

const Metric = ({ icon, value, label }) => <div className="Objective__metric"><Icon name={icon} /><b>{value}</b><small>{label}</small></div>;

const SignalBadge = ({ objective }) => {
  const theme = SIGNALS[objective.signal_theme] ? objective.signal_theme : 'unknown';
  return <span className={`Objective__signal Objective__signal--${theme}`}><Icon name={SIGNALS[theme]?.icon || 'satellite-dish'} /> {objective.signal_type}</span>;
};

const RewardPreview = ({ difficulty, objective }) => (
  <div className="Objective__rewards">
    <div className="Objective__reward"><Icon name="box-open" size={2.5} /><div><small>ОСНОВНОЕ СНАБЖЕНИЕ</small><b>{objective?.reward_department_title || difficulty.reward}</b><span>За успешное завершение · пул выбранного отдела и тира</span></div></div>
    <div className="Objective__reward Objective__reward--bonus"><Icon name="parachute-box" size={2.5} /><div><small>БОНУС АВАНГАРДУ</small><b>Гарантирован</b><span>{difficulty.bonus_description}</span></div></div>
  </div>
);

const RewardCards = ({ objective, onSelectReward }) => (
  <section className="Objective__section" aria-label="Выбор награды отдела">
    <h3><Icon name="layer-group" /> Выберите одну карточку снабжения</h3>
    <p className="Objective__muted">После завершения миссии в карго придёт один ящик из пула выбранного отдела для этого тира. Выбор окончательный; повторное открытие консоли не меняет карточки.</p>
    <div className="Objective__rewardCards">
      {objective.reward_cards.map((card) => (
        <Button key={card.id} className={`Objective__rewardCard Objective__rewardCard--${card.id}`} onClick={() => onSelectReward(card.id)}>
          <Icon name={card.icon} size={2.5} />
          <b>{card.title}</b>
          <small>ТИР {TIERS[objective.difficulty_level].numeral}</small>
        </Button>
      ))}
    </div>
  </section>
);

const EnemyPreview = ({ objective, difficulty }) => {
  const profile = !objective.spawned_enemy_counts && objective.enemy_profiles?.[difficulty.level - 1];
  const counts = objective.spawned_enemy_counts || difficulty.enemy_counts;
  return (
    <section className="Objective__section" aria-label="Состав противника">
      <h3><Icon name="crosshairs" /> {objective.spawned_enemy_counts ? 'Подтверждённый состав' : 'Разведданные'}</h3>
      <div className="Objective__enemies">
        {counts.map((count, index) => {
          const minimum = profile ? profile.min[index] : count;
          const maximum = profile ? profile.max[index] : count;
          const chance = profile ? profile.chance[index] : 100;
          return <div key={index} className={`Objective__enemy Objective__enemy--${index + 1}${maximum === 0 ? ' is-empty' : ''}`}><Icon name={ENEMY_ICONS[index]} /><small>T{index + 1}</small><b>{minimum === maximum ? minimum : `${minimum}–${maximum}`}</b><span>{maximum > 0 && chance < 100 ? `шанс ${chance}%` : 'юнитов'}</span></div>;
        })}
      </div>
      <p className="Objective__muted">{objective.spawned_enemy_counts ? 'Фактическое число противников при генерации сектора; не счётчик оставшихся в живых.' : 'Точный состав определяется при генерации сектора.'}</p>
    </section>
  );
};

const MissionDossier = ({ objective, difficulty, onAssign, onSelectReward, onRemove }) => {
  const biome = BIOMES[objective.planet_biome] || BIOMES.space;
  const choosingReward = !!objective.is_active && !objective.reward_department;
  return (
    <>
      <MissionScene objective={objective} />
      <div className="Objective__dossierBody">
        <div className="Objective__eyebrow">КОНТРАКТ №{objective.id} · {choosingReward ? 'ОЖИДАЕТ ВЫБОРА СНАБЖЕНИЯ' : objective.is_active ? 'МАЯК АКТИВИРОВАН' : 'ОЖИДАЕТ РЕШЕНИЯ'}</div>
        <h2>{objective.name}</h2><p className="Objective__muted">{objective.station_name}</p>
        <div className="Objective__tags"><span><Icon name={objective.mission_icon || 'crosshairs'} /> {objective.mission_type}</span><SignalBadge objective={objective} /></div>
        <section className="Objective__section"><h3><Icon name="flag" /> Задача · целей: {objective.target_count}</h3><p className="Objective__task">{objective.target_description}</p><details className="Objective__briefing"><summary>Полный брифинг</summary><p>{objective.description}</p></details></section>
        <section className="Objective__environment"><Icon name={biome.icon} size={2} /><div><b>{objective.biome_name || 'Космическая руина'}</b><p>{biome.note}</p>{!!objective.beacon_name && <small>Маяк: {objective.beacon_name}</small>}</div></section>
        <EnemyPreview objective={objective} difficulty={difficulty} />
        <RewardPreview difficulty={difficulty} objective={objective} />
        {choosingReward && <RewardCards objective={objective} onSelectReward={onSelectReward} />}
        <div className="Objective__orders">
          {objective.is_active ? <div className="Objective__missionState"><Icon name={choosingReward ? 'layer-group' : objective.is_generating ? 'spinner' : 'satellite-dish'} /> {choosingReward ? 'Выберите карточку для активации маяка' : objective.is_generating ? 'Формирование сектора…' : objective.is_generated ? 'Сектор разведан' : 'Маяк на орбитальной карте'}</div> : <Button.Confirm fluid icon="satellite-dish" color="good" content="Принять контракт" confirmContent="Подтвердить контракт" onClick={onAssign} />}
          <Button.Confirm fluid icon="ban" color="transparent" disabled={!!objective.is_generating} content={objective.is_active ? 'Отменить миссию' : 'Отклонить контракт'} confirmContent="Подтвердить отмену контракта" onClick={onRemove} />
          <p className="Objective__muted">{objective.is_active ? 'Другие контракты остаются доступны. Отмена затронет только эту миссию.' : 'Можно принять несколько миссий одновременно. Тир контракта фиксирован.'}</p>
        </div>
      </div>
    </>
  );
};
