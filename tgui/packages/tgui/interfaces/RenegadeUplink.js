import { useEffect, useRef, useState } from 'react';

import { resolveAsset } from '../assets';
import { useBackend } from '../backend';
import {
  Box,
  Button,
  Flex,
  Icon,
  NoticeBox,
  Section,
  Stack,
  Tabs,
  Tooltip,
} from '../components';
import { Window } from '../layouts';
import { GenericUplink } from './Uplink';

const reputationLevels = [
  {
    key: 'excommunicate',
    name: 'Новичок',
    description:
      'Начальный уровень доверия. Для доступа к базовому снаряжению InteQ наберите 100 репутации.',
    min_reputation: 0,
    max_reputation: 99,
  },
  {
    key: 'low',
    name: 'Рекрут',
    description:
      'Начальный уровень допуска к базовому снаряжению InteQ.',
    min_reputation: 100,
    max_reputation: 299,
  },
  {
    key: 'specialist',
    name: 'Специалист',
    description:
      'Открывает первый выбор импланта и расширенный каталог снаряжения.',
    min_reputation: 300,
    max_reputation: 599,
  },
  {
    key: 'veteran',
    name: 'Ветеран',
    description:
      'Открывает второй выбор импланта и доступ к продвинутому снаряжению.',
    min_reputation: 600,
    max_reputation: 899,
  },
  {
    key: 'expert',
    name: 'Эксперт',
    description:
      'Открывает третий выбор импланта и доступ к элитному снаряжению.',
    min_reputation: 900,
    max_reputation: 1199,
  },
  {
    key: 'elite',
    name: 'Элита',
    description: 'Максимальный уровень допуска и последний выбор импланта.',
    min_reputation: 1200,
    max_reputation: 1499,
  },
  {
    key: 'legend',
    name: 'Легенда',
    description: 'Максимальный уровень репутации. InteQ открывает финальную операцию.',
    min_reputation: 1500,
    max_reputation: undefined,
  },
];

const getReputationLevel = (reputation, indexChange = 0) => {
  let index = -1;
  for (let i = 0; i < reputationLevels.length; i++) {
    if (reputationLevels[i].min_reputation <= reputation) {
      index = i;
    } else {
      break;
    }
  }
  index += indexChange;
  if (index < 0 || index >= reputationLevels.length) {
    return null;
  }
  return reputationLevels[index];
};

const formatTicksRemaining = (endTicks, nowTicks) => {
  const remainingTicks = Math.max(
    0,
    (Number.isFinite(endTicks) ? endTicks : 0)
      - (Number.isFinite(nowTicks) ? nowTicks : 0),
  );
  return Math.floor(remainingTicks / 10);
};

const RadarMap = (props) => {
  const { rightAlign, sig_err, displayError, target } = props;
  const containerRef = useRef(null);
  const [size, setSize] = useState({ width: 0, height: 0 });

  useEffect(() => {
    const updateDimensions = () => {
      if (!containerRef.current) {
        return;
      }
      setSize({
        width: containerRef.current.clientWidth,
        height: containerRef.current.clientHeight,
      });
    };
    updateDimensions();
    window.addEventListener('resize', updateDimensions);
    return () => {
      window.removeEventListener('resize', updateDimensions);
    };
  }, []);

  const scalingFactor = (size.width < size.height ? size.width : size.height) / 540;
  const offset = size.width - (size.width < size.height ? size.width : size.height);
  const hasTarget = !!target && Object.keys(target).length > 0;

  return (
    <div
      style={{
        position: 'absolute',
        top: 0,
        bottom: 0,
        left: 0,
        right: 0,
        overflow: 'hidden',
      }}
      ref={containerRef}>
      <div
        style={{
          width: '540px',
          height: '540px',
          transform:
            (rightAlign ? 'translate(' + offset + 'px, 0px) ' : '')
            + 'scale('
            + scalingFactor
            + ')',
          transformOrigin: 'top left',
          backgroundImage:
            'url("' + resolveAsset('ntosradarbackground.png') + '")',
          backgroundPosition: 'center',
          backgroundRepeat: 'no-repeat',
        }}>
        {!hasTarget ? (
          !!displayError && (
            <NoticeBox
              position="absolute"
              top={20.6}
              left={1.35}
              width={42}
              fontSize="30px"
              textAlign="center">
              {sig_err}
            </NoticeBox>
          )
        ) : (
          (!!target.use_rotate && (
            <Box>
              <Box
                as="img"
                src={resolveAsset(target.arrowstyle)}
                position="absolute"
                top="20px"
                left="243px"
                style={{
                  transform: `rotate(${target.rotate_angle}deg)`,
                }}
              />
              {!!target.pointer_z && (
                <Icon
                  name={target.pointer_z}
                  position="absolute"
                  size={12}
                  color={target.pin_grand_z_result ? 'purple' : 'orange'}
                  top="200px"
                  left="224px"
                />
              )}
            </Box>
          )) || (
            <Icon
              name={target.pointer_z || 'crosshairs'}
              position="absolute"
              size={target.pointer_z ? 4 : 2}
              color={
                target.pin_grand_z_result
                  ? 'purple'
                  : target.pointer_z
                    ? 'orange'
                    : target.color
              }
              top={target.locy * 10 + 19 + 'px'}
              left={target.locx * 10 + 16 + 'px'}
            />
          )
        )}
        {hasTarget && (
          <Box>
            Дистанция: {target.dist} {target.locz_string}
            {!!target.pointer_z && !!target.pin_grand_z_result && (
              <Tooltip content="Внимание: цель слишком далеко.">
                <Icon name="exclamation-triangle" color="yellow" />
              </Tooltip>
            )}
            <br />
            Координаты: ({target.gpsx}x, {target.gpsy}y, {target.gpsz}z)
          </Box>
        )}
      </div>
    </div>
  );
};

export const RenegadeUplink = () => {
  const { act, data } = useBackend();
  const {
    telecrystals,
    reputation = 0,
    lockable,
    recruit_available,
  } = data;
  const [tab, setTab] = useState(2);
  const currentLevel = getReputationLevel(reputation);

  return (
    <Window theme="inteq" width={900} height={630}>
      <Window.Content scrollable minWidth="680px" minHeight="600px">
        <Tabs>
          <Tabs.Tab
            selected={tab === 2}
            onClick={() => {
              setTab(2);
            }}>
            Карьерная страница
          </Tabs.Tab>
          <Tabs.Tab
            selected={tab === 0}
            onClick={() => {
              setTab(0);
            }}>
            Магазин агента
          </Tabs.Tab>
          <Tabs.Tab
            selected={tab === 1}
            onClick={() => {
              setTab(1);
            }}>
            Приоритетные директивы
            {!!data.objectives
              && data.objectives.some(objective => objective.reward > 0) && (
              <Tooltip content="Доступны новые директивы.">
                <Icon
                  ml={1}
                  name="bell"
                  color="yellow"
                  className="bell_ring"
                />
              </Tooltip>
            )}
          </Tabs.Tab>
          {!!recruit_available && (
            <Tabs.Tab
              selected={tab === 3}
              onClick={() => {
                setTab(3);
              }}>
              Вербовка
            </Tabs.Tab>
          )}
          <Tabs.Tab selected={tab === 4} onClick={() => setTab(4)}>
            Рынок имплантов
          </Tabs.Tab>
          <Tabs.Tab
            className={`reputation ${currentLevel?.key || ''}`}>
            {currentLevel ? currentLevel.name : 'Нейтральная репутация'} (
            {reputation})
          </Tabs.Tab>
          <Box
            style={{
              display: 'flex',
              justifyContent: 'center',
              alignItems: 'center',
              padding: '0px 5px 0px 0px',
            }}>
            {!!lockable && (
              <Button icon="lock" content="Заблокировать" onClick={() => act('lock')} />
            )}
          </Box>
        </Tabs>
        {tab === 0 ? (
          <GenericUplink
            currencyAmount={telecrystals}
            currencySymbol="CR"
          />
        ) : tab === 1 ? (
          <Directives />
        ) : tab === 3 ? (
          <RecruitPanel />
        ) : tab === 4 ? (
          <ImplantMarket />
        ) : (
          <HomePage setTab={setTab} />
        )}
      </Window.Content>
    </Window>
  );
};

const HomePage = (props) => {
  const { setTab } = props;
  const { data } = useBackend();
  const { reputation = 0, completed_directives = [] } = data;
  const previousLevel = getReputationLevel(reputation, -1);
  const currentLevel = getReputationLevel(reputation);
  const nextLevel = getReputationLevel(reputation, 1);
  const completed = Array.isArray(completed_directives)
    ? completed_directives
    : [];

  return (
    <Flex direction="column" className="uplink_page">
      <Flex.Item height="100%">
        <div className="Home Section">
          <div className="HomeTitle">Добро пожаловать, агент.</div>
          <div className="HomeTeam border_section">
            <div className="HomeIntro">
              <div>Добро пожаловать в универсальный аплинк InteQ!</div>
              <div>
                InteQ — объединение корпораций и отдельных лиц, стремящихся
                изменить межгалактические законы и улучшить качество жизни всех
                сотрудников. У каждой организации внутри InteQ свои цели,
                мотивы и конфликты. Несмотря на разногласия, мы смогли
                отложить их в сторону ради общего дела: монополии Нанотрейзен
                над личностью.
              </div>
              <div>
                В этом аплинке есть всё, чтобы начать менять положение вещей.
                Готовы? Перейдите во вкладку
                <Box
                  ml={0.5}
                  mr={0.5}
                  inline
                  className="IntroLink"
                  onClick={() => {
                    setTab(1);
                  }}>
                  приоритетных директив
                </Box>
                и узнайте, чем можно помочь, или откройте наш общий
                <Box
                  ml={0.5}
                  mr={0.5}
                  inline
                  className="IntroLink"
                  onClick={() => {
                    setTab(0);
                  }}>
                  торговый терминал
                </Box>
                .
              </div>
              {!!completed.length && (
                <div>
                  Выполненные директивы: {completed.join(', ')}.
                </div>
              )}
            </div>
          </div>
          <div className="HomeBottom">
            <div className="HomeRanks border_section">
              <RankCard
                name={previousLevel?.name || 'Неизвестно'}
                relation="Предыдущий ранг"
                description={previousLevel?.description || ''}
                reputation={previousLevel?.min_reputation}
                reputation_delta={
                  previousLevel?.max_reputation
                  && previousLevel.max_reputation - reputation
                }
                progression_colour="#6B1313"
              />
              <RankCard
                name={currentLevel?.name || 'Неизвестно'}
                relation="Текущий ранг"
                description={currentLevel?.description || ''}
                reputation={currentLevel?.min_reputation}
                reputation_delta={0}
                current_rank
                progression_colour="#272727"
              />
              <RankCard
                name={nextLevel?.name || 'Неизвестно'}
                relation="Следующий ранг"
                description={nextLevel?.description || ''}
                reputation={nextLevel?.min_reputation}
                reputation_delta={
                  nextLevel?.min_reputation
                  && nextLevel.min_reputation - reputation
                }
                progression_colour="#134F12"
              />
            </div>
            <div className="HomeFaction border_section">
              Сообщение от вашей организации:
              <div className="TextFlash">
                Все оперативники InteQ в этом секторе должны считаться
                враждебными, если не смогут подтвердить кодовые слова.
              </div>
            </div>
          </div>
        </div>
      </Flex.Item>
    </Flex>
  );
};

const RankCard = (props) => {
  const {
    relation,
    name,
    description,
    reputation,
    reputation_delta,
    current_rank = false,
    progression_colour = '#6B1313',
  } = props;
  return (
    <div className="RankCard">
      <div
        className={
          current_rank ? 'RankCardMain RankCardHighlight' : 'RankCardMain'
        }>
        <div className="RankCardTitle">
          {relation}
          <div className="RankCardName">{name}</div>
        </div>
        {description}
        {!!reputation && (
          <div className="RankCardReputation">
            Минимальная репутация: {reputation}
          </div>
        )}
      </div>
      {!current_rank && !!reputation_delta && (
        <div
          className="RankCardProgression"
          style={{
            background:
              'linear-gradient(0deg, #999 -300%, '
              + progression_colour
              + ' 100%)',
          }}>
          {reputation_delta > 0
            ? 'Наберите ' + reputation_delta + ' репутации для повышения'
            : 'Понижение при потере ' + -reputation_delta + ' репутации'}
        </div>
      )}
    </div>
  );
};

const Directives = () => {
  const { act, data } = useBackend();
  const {
    pos_x,
    pos_y,
    pos_z = 0,
    time,
    objectives,
  } = data;
  const [selectedRef, setSelectedRef] = useState(null);
  const objectiveList = Array.isArray(objectives) ? objectives : [];
  const getObjectiveId = (objective) => objective.ref || `final:${objective.name}`;
  const selectedObjective = objectiveList.find(
    (objective) => getObjectiveId(objective) === selectedRef,
  ) || objectiveList[0];
  const selectedObjectiveId = selectedObjective && getObjectiveId(selectedObjective);

  if (!objectiveList.length) {
    return (
      <Box className="uplink_page" p={1}>
        <NoticeBox>
          Активных директив нет. Следующая директива скоро поступит.
        </NoticeBox>
      </Box>
    );
  }

  const { track_x, track_y, track_z, action } = selectedObjective || {};
  const dx = (track_x || 0) - (pos_x || 0);
  const dy = (track_y || 0) - (pos_y || 0);
  const angle = (360 / (Math.PI * 2)) * Math.atan2(dx, dy);
  const hasTrack = Number.isFinite(track_x) && Number.isFinite(track_y);
  const target = !hasTrack
    ? undefined
    : {
        dist:
          Math.abs((pos_x || 0) - track_x)
          + Math.abs((pos_y || 0) - track_y),
        gpsx: track_x,
        gpsy: track_y,
        locy: (pos_y || 0) - track_y + 24,
        locx: track_x - (pos_x || 0) + 24,
        gpsz: track_z || 0,
        use_rotate:
          Math.abs((pos_x || 0) - track_x)
          + Math.abs((pos_y || 0) - track_y) > 26,
        rotate_angle: angle,
        arrowstyle: 'ntosradarpointer.png',
        pointer_z:
          track_z && track_z > pos_z
            ? 'caret-up'
            : track_z && track_z < pos_z
              ? 'caret-down'
              : undefined,
        locz_string: '',
        pin_grand_z_result: pos_z !== track_z,
        color: 'red',
      };

  return (
    <Flex direction="column" className="uplink_page">
      <Flex.Item>
        <Section title="База директив">
          <Flex
            style={{
              overflowY: 'scroll',
            }}>
            {objectiveList.map((objective) => (
              <ObjectiveCard
                key={getObjectiveId(objective)}
                selected={selectedObjectiveId === getObjectiveId(objective)}
                onClick={() => {
                  setSelectedRef(getObjectiveId(objective));
                }}
                objective_info={{
                  name: objective.name,
                  reward: objective.reward || 0,
                  time_left: objective.time
                    ? formatTicksRemaining(objective.time, time)
                    : null,
                  rep_gain: objective.rep_gain || null,
                  rep_loss: objective.rep_loss || null,
                  is_final: !!objective.final,
                }}
              />
            ))}
          </Flex>
        </Section>
      </Flex.Item>
      <Flex.Item grow={1}>
        <div className="directive_container">
          <div className="directive_radar">
            <RadarMap
              sig_err="Цель этой задачи нельзя отследить."
              displayError={!track_x || !track_y || !pos_x || !pos_y}
              rightAlign
              target={target}
            />
          </div>
          <div className="directive_info">
            <div className="directive_section Section">
              <div className="Section__title">
                <span className="Section__titleText">Детали задачи</span>
              </div>
              <div className="Section__rest">
                <div className="Section__content">
                  <Box mb={1} underline bold>
                    Задачи
                  </Box>
                  {(selectedObjective?.tasks || []).map((task, taskIndex) => (
                    <Box key={`${task}-${taskIndex}`}>
                      <Icon
                        inline
                        name="square-o"
                        mr={1}
                        className="directive_check"
                      />
                      {task}
                    </Box>
                  ))}
                  {(selectedObjective?.rep_gain
                    || selectedObjective?.rep_loss) && (
                    <Box>
                      <Box mt={3} mb={1} underline bold>
                        Репутация
                      </Box>
                      <Box>
                        Эта миссия повлияет на ваш уровень репутации.
                        <br />
                        <ul>
                          {!!selectedObjective.rep_gain && (
                            <li>
                              Успех принесёт {selectedObjective.rep_gain}{' '}
                              репутации.
                            </li>
                          )}
                          {!!selectedObjective.rep_loss && (
                            <li>
                              Провал отнимет {selectedObjective.rep_loss}{' '}
                              репутации.
                            </li>
                          )}
                        </ul>
                      </Box>
                    </Box>
                  )}
                  <Box mt={3} mb={1} underline bold>
                    Дополнительные сведения
                  </Box>
                  <Box>
                    {selectedObjective?.details
                      || 'Эта миссия является частью вашего задания и должна быть выполнена. Дополнительная награда вне условий контракта не предусмотрена.'}
                  </Box>
                </div>
              </div>
              <div className="directive_prize">
                <div className="directive_prize_info">
                  <Flex.Item>
                    <Icon name={selectedObjective?.reward ? 'gem' : 'slash'} />
                  </Flex.Item>
                  <Flex.Item grow pl={2}>
                    <Box bold>
                      {selectedObjective?.reward
                        ? selectedObjective.reward + ' CR'
                        : 'Без награды'}
                    </Box>
                    {!!selectedObjective?.rep_gain && (
                      <Box bold>{selectedObjective.rep_gain} репутации</Box>
                    )}
                  </Flex.Item>
                </div>
                <Flex.Item
                  grow
                  height="100%"
                  align="flex-end"
                  textAlign="right">
                  <Button
                    height="100%"
                    fontSize={2}
                    content={action || 'Получить награду'}
                    disabled={!action}
                    icon="hands-helping"
                    onClick={() => act('directive_action', {
                      directive_ref: selectedObjective.ref,
                    })}
                  />
                </Flex.Item>
              </div>
            </div>
          </div>
        </div>
      </Flex.Item>
    </Flex>
  );
};

const ObjectiveCard = (props) => {
  const {
    objective_info = {
      name: 'Директива',
      reward: 0,
      time_left: null,
      rep_gain: null,
      rep_loss: null,
      is_final: false,
    },
    selected = false,
    onClick,
  } = props;
  const { name, reward, time_left, rep_gain, rep_loss, is_final } =
    objective_info;
  return (
    <Flex.Item
      className={'objective_card ' + (selected ? 'selected' : '')}
      onClick={onClick}>
      <Stack vertical>
        <Stack.Item bold>{name}</Stack.Item>
        <Stack.Divider />
      </Stack>
      {!is_final && (
        <Box
          className="reward_overlay"
          align="flex-end"
          color={reward === 0 ? 'orange' : 'good'}>
          <Tooltip
            content={
              (rep_gain || rep_loss)
                ? 'Провал этой директивы приведёт к потере репутации.'
                : ''
            }>
            <Box>
              {(rep_gain || rep_loss) && (
                <Box>
                  {!!rep_loss && (
                    <>
                      <Box color="bad" inline>
                        -{rep_loss}
                      </Box>
                      /
                    </>
                  )}
                  <Box color="good" inline>
                    +{rep_gain || 0}
                  </Box>{' '}
                  репутации
                </Box>
              )}
              {reward === 0 ? 'Задание' : reward + ' CR'}
            </Box>
          </Tooltip>
        </Box>
      )}
      <Box className="time_limit">
        {is_final || time_left === null || time_left > 60 * 60 * 10
          ? '--:--'
          : '00:'
            + String(Math.floor(time_left / 60)).padStart(2, '0')
            + ':'
            + String(Math.floor(time_left) % 60).padStart(2, '0')}
      </Box>
    </Flex.Item>
  );
};

const branchInfo = {
  stealth: { label: 'Скрытность', icon: 'eye-slash' },
  deception: { label: 'Афера', icon: 'user-secret' },
  assault: { label: 'Штурм', icon: 'bolt' },
};

const ImplantMarket = () => {
  const { act, data } = useBackend();
  const pending = Array.isArray(data.pending_ability_choices)
    ? data.pending_ability_choices
    : [];
  const granted = Array.isArray(data.granted_abilities)
    ? data.granted_abilities
    : [];

  return (
    <Box className="uplink_page" p={1}>
      <Section title="Рынок имплантов">
        <Box color="label" mb={1}>
          На каждом уровне допуска выберите один имплант из трёх предложенных.
          Отмена выбора возвращает карточки и отнимает 50 репутации.
        </Box>
        {!pending.length && !granted.length && (
          <NoticeBox info>Первый выбор откроется при 300 репутации.</NoticeBox>
        )}
        {pending.map(({ threshold, candidates = [] }) => (
          <Section key={threshold} title={`Новый заказ · допуск ${threshold}`}>
            <div className="renegade-implant-grid">
              {candidates.map((candidate) => {
                const branch = branchInfo[candidate.branch] || {};
                return (
                  <div className="renegade-implant-card" key={candidate.type}>
                    <div className="renegade-implant-title">
                      <Icon name={branch.icon || 'microchip'} />{' '}
                      {candidate.name}
                    </div>
                    <Box color="label" mb={0.5}>
                      {branch.label || candidate.branch} ·{' '}
                      {candidate.kind === 'passive' ? 'ПАССИВНЫЙ' : 'АКТИВНЫЙ'}
                    </Box>
                    <Box mb={1}>{candidate.desc}</Box>
                    {!!candidate.cooldown_seconds && (
                      <Box color="label" mb={1}>
                        Перезарядка: {candidate.cooldown_seconds} сек.
                      </Box>
                    )}
                    <Button
                      fluid
                      icon="check"
                      content="Установить имплант"
                      onClick={() => act('choose_ability', {
                        threshold,
                        type: candidate.type,
                      })}
                    />
                  </div>
                );
              })}
            </div>
          </Section>
        ))}
        {!!granted.length && (
          <Section title="Установленные импланты">
            <div className="renegade-implant-grid">
              {granted.map((ability) => (
                <div className="renegade-implant-card" key={ability.type}>
                  <div className="renegade-implant-title">{ability.name}</div>
                  <Box color="label" mb={1}>
                    {(branchInfo[ability.branch] || {}).label || ability.branch}
                    {' · допуск '}{ability.threshold}
                  </Box>
                  <Button
                    fluid
                    icon="eject"
                    color="bad"
                    content="Удалить · −50 репутации"
                    onClick={() => act('cancel_ability', {
                      threshold: ability.threshold,
                    })}
                  />
                </div>
              ))}
            </div>
          </Section>
        )}
      </Section>
    </Box>
  );
};

const RecruitPanel = () => {
  const { act, data } = useBackend();
  const { recruit_offer_used, recruit_candidates } = data;
  const [selectedCandidate, setSelectedCandidate] = useState(null);
  const candidates = Array.isArray(recruit_candidates)
    ? recruit_candidates
    : [];
  const selectedRef = candidates.some(
    candidate => candidate.ref === selectedCandidate,
  )
    ? selectedCandidate
    : candidates[0]?.ref;

  return (
    <Box className="uplink_page" p={1}>
      <Section title="Вербовка экипажа">
        {recruit_offer_used ? (
          <NoticeBox info>
            Предложение о вербовке уже отправлено в этом раунде.
          </NoticeBox>
        ) : !candidates.length ? (
          <Stack align="center">
            <Stack.Item grow>
              <Box color="label">Подходящих кандидатов нет.</Box>
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="rotate"
                content="Обновить"
                onClick={() => act('recruit_action', {
                  subaction: 'refresh_candidates',
                })}
              />
            </Stack.Item>
          </Stack>
        ) : (
          <>
            <div className="renegade-recruit-grid">
              {candidates.map((candidate) => (
                <button
                  type="button"
                  className={`renegade-recruit-card ${selectedRef === candidate.ref ? 'selected' : ''}`}
                  key={candidate.ref}
                  onClick={() => setSelectedCandidate(candidate.ref)}>
                  {candidate.portrait ? (
                    /\.(webm|mp4)(?:[?#]|$)/i.test(candidate.portrait) ? (
                      <video
                        className="renegade-recruit-portrait"
                        src={candidate.portrait}
                        autoPlay
                        loop
                        muted
                        playsInline
                      />
                    ) : (
                      <img className="renegade-recruit-portrait" src={candidate.portrait} />
                    )
                  ) : (
                    <div className="renegade-recruit-portrait placeholder">
                      <Icon name="user" />
                    </div>
                  )}
                  <b>{candidate.name}</b>
                  <span>{candidate.role}</span>
                  {!!candidate.nearby && <small>Рядом</small>}
                </button>
              ))}
            </div>
            <Button
              mt={1}
              icon="handshake"
              disabled={!selectedRef}
              content="Предложить вступить в InteQ"
              onClick={() => act('recruit_action', {
                subaction: 'crew_recruit',
                target_ref: selectedRef,
              })}
            />
            <Box color="label" mt={1} fontSize="11px">
              Кандидат получит предложение вступить в InteQ и после согласия станет InteQ Recruit.
            </Box>
          </>
        )}
      </Section>
    </Box>
  );
};
