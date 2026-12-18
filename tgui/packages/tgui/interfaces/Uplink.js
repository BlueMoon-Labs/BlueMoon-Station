import { createSearch, decodeHtmlEntities } from 'common/string';
import { useEffect, useState } from 'react';

import { useBackend } from '../backend';
import { Box, Button, Icon, Input, NoticeBox, ProgressBar, Section, Stack, Tooltip } from '../components';
import { formatMoney } from '../format';
import { Window } from '../layouts';

const MAX_SEARCH_RESULTS = 25;

export const Uplink = () => {
  const { act, data } = useBackend();
  const {
    theme,
    telecrystals,
    currencySymbol,
    reputationProfile,
  } = data;
  const [showDossier, setShowDossier] = useState(false);

  return (
    <Window
      width={700}
      height={620}
      theme={theme || 'syndicate'}>
      <Window.Content overflow="auto">
        {!!reputationProfile && (
          <Stack mb={1}>
            <Stack.Item>
              <Button
                selected={!showDossier}
                icon="store"
                onClick={() => {
                  act('traitor_reputation_action', { subaction: 'menu_dossier' });
                  setShowDossier(false);
                }}
                content="Аплинк" />
            </Stack.Item>
            <Stack.Item>
              <Button
                selected={showDossier}
                icon="user-secret"
                onClick={() => {
                  act('traitor_reputation_action', { subaction: 'menu_dossier' });
                  setShowDossier(true);
                }}
                content="Досье Renegade" />
            </Stack.Item>
          </Stack>
        )}
        {showDossier ? (
          <ReputationDossier
            profile={reputationProfile}
            act={act} />
        ) : (
          <GenericUplink
            currencyAmount={telecrystals}
            currencySymbol={currencySymbol || 'TC'} />
        )}
      </Window.Content>
    </Window>
  );
};


const PerkRow = ({ icon, title, children }) => (
  <Box mb={1} p={1} style={{ background: 'rgba(255,255,255,0.03)', borderRadius: '3px', borderLeft: '2px solid rgba(91,170,216,0.4)' }}>
    <Stack align="center" mb={0.5}>
      <Stack.Item>
        <Icon name={icon} color="teal" mr={0.5} />
      </Stack.Item>
      <Stack.Item grow>
        <Box bold>{title}</Box>
      </Stack.Item>
    </Stack>
    {children}
  </Box>
);

const ABILITY_BRANCH_LABELS = {
  stealth: 'Скрытность',
  deception: 'Афера',
  assault: 'Штурм',
};

const FINAL_MISSION_TYPE_LABELS = {
  reinforcement: 'Подкрепление',
  crystal: 'Каскад',
  heads: 'Коллекция',
  hijack: 'Захват',
  nuclear_finale: 'Ядерный финал',
};

const ABILITY_BRANCH_ICONS = {
  stealth: 'eye-slash',
  deception: 'user-secret',
  assault: 'bolt',
};

const ABILITY_BRANCH_ACCENTS = {
  stealth: 'rgba(94, 200, 220, 0.7)',
  deception: 'rgba(220, 180, 50, 0.7)',
  assault: 'rgba(220, 80, 80, 0.7)',
};

const THREAT_LEVEL_COLORS = {
  neutral: 'label',
  caution: 'average',
  warning: 'orange',
  high_alert: 'bad',
  critical: 'red',
};

const ABILITY_CANCEL_PENALTY = 50;

const ReputationPerks = (props) => {
  const { profile, act, perkCooldowns, submittedChoices, setSubmittedChoices } = props;
  const perks = profile?.perks || {};
  const grantedAbilities = profile?.granted_abilities || [];
  const pendingChoices = profile?.pending_ability_choices || [];
  const recruitCandidates = profile?.recruit_candidates || [];
  const nearbyRecruitCandidates = recruitCandidates.filter(c => c.nearby);
  const recruitOfferUsed = !!profile?.recruit_offer_used;
  const [showNearbyRecruits, setShowNearbyRecruits] = useState(false);
  const [selectedRecruit, setSelectedRecruit] = useState(recruitCandidates[0]?.ref);
  const candidatesInScope = showNearbyRecruits ? nearbyRecruitCandidates : recruitCandidates;
  const selectedRecruitRef = candidatesInScope.some(c => c.ref === selectedRecruit)
    ? selectedRecruit
    : candidatesInScope[0]?.ref;
  const [choicesCollapsed, setChoicesCollapsed] = useState(false);

  return (
    <Box>
      {pendingChoices.length > 0 && (choicesCollapsed ? (
        <Box mb={1}>
          <Button
            icon="check"
            onClick={() => setChoicesCollapsed(false)}
            content={`Выбор способности (${pendingChoices.length})`} />
        </Box>
      ) : (
        <Box
          mb={1}
          style={{
            border: '1px solid rgba(255, 255, 255, 0.25)',
            borderRadius: '3px',
          }}>
          <Stack
            align="center"
            p={1}
            style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.15)' }}>
            <Stack.Item grow>
              <Box
                bold
                fontSize="12px"
                style={{ letterSpacing: '0.12em' }}>
                ВЫБОР СПОСОБНОСТИ
              </Box>
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="xmark"
                tooltip="Свернуть"
                onClick={() => setChoicesCollapsed(true)} />
            </Stack.Item>
          </Stack>
          {pendingChoices.map(choice => (
            <Box
              key={`choice-${choice.threshold}`}
              p={1}>
              <Box bold fontSize="11px" mb={0.5}>
                {'Порог '}{choice.threshold}
                {' · выберите одну из '}{(choice.candidates || []).length}
                {' — остальные сгорят'}
              </Box>
              <Stack>
                {(choice.candidates || []).map(candidate => (
                  <Stack.Item
                    key={candidate.type}
                    grow={1}>
                    <Box
                      style={{
                        border: '1px solid rgba(255, 255, 255, 0.35)',
                        borderRadius: '3px',
                        height: '100%',
                        margin: '0 4px',
                        display: 'flex',
                        flexDirection: 'column',
                      }}>
                      <Box
                        style={{
                          height: '12px',
                          borderBottom: '1px solid rgba(255, 255, 255, 0.2)',
                          background: ABILITY_BRANCH_ACCENTS[candidate.branch] || 'rgba(255, 255, 255, 0.05)',
                          opacity: 0.35,
                        }} />
                      <Box textAlign="center" mt={1}>
                        <Box
                          style={{
                            width: '64px',
                            height: '64px',
                            margin: '0 auto',
                            border: '1px solid rgba(255, 255, 255, 0.35)',
                            display: 'flex',
                            alignItems: 'center',
                            justifyContent: 'center',
                          }}>
                          <Icon
                            name={ABILITY_BRANCH_ICONS[candidate.branch] || 'bolt'}
                            size={3}
                            color="teal" />
                        </Box>
                      </Box>
                      <Box bold textAlign="center" mt={0.5} px={0.5}>
                        {candidate.name}
                      </Box>
                      <Box
                        textAlign="center"
                        fontSize="11px"
                        mt={0.25}
                        style={{
                          color: ABILITY_BRANCH_ACCENTS[candidate.branch] || 'rgba(255, 255, 255, 0.6)',
                        }}>
                        {ABILITY_BRANCH_LABELS[candidate.branch] || candidate.branch}
                      </Box>
                      <Box
                        textAlign="center"
                        fontSize="11px"
                        mt={0.25}
                        color={candidate.kind === 'passive' ? 'label' : 'orange'}>
                        {candidate.kind === 'passive' ? 'ПАССИВНАЯ' : 'АКТИВНАЯ'}
                        {candidate.kind !== 'passive' && (candidate.cooldown_seconds || 0) > 0
                          ? ` · ${candidate.cooldown_seconds}с`
                          : ''}
                      </Box>
                      {!!candidate.desc && (
                        <Box
                          color="label"
                          fontSize="11px"
                          textAlign="center"
                          p={1}
                          style={{ flexGrow: 1 }}>
                          {candidate.desc}
                        </Box>
                      )}
                      <Box p={1} pt={0}>
                        <Button
                          fluid
                          icon="check"
                          disabled={(profile?.reputation || 0) < choice.threshold || !!submittedChoices[choice.threshold]}
                          tooltip={candidate.desc}
                          onClick={() => {
                            setSubmittedChoices(prev => ({ ...prev, [choice.threshold]: true }));
                            act('traitor_reputation_action', {
                              subaction: 'choose_ability',
                              threshold: choice.threshold,
                              ability_type: candidate.type,
                            });
                          }}
                          content={submittedChoices[choice.threshold] ? 'Выбрано' : 'Выбрать'} />
                      </Box>
                    </Box>
                  </Stack.Item>
                ))}
              </Stack>
            </Box>
          ))}
        </Box>
      ))}
      <PerkRow icon="bolt" title="Полученные способности">
        {grantedAbilities.length === 0 ? (
          <Box color="label" fontSize="11px">
            Пока ни одной. Достигайте порогов репутации 150, 300, 600 и 1000 — на каждом доступно выбрать одну из трёх случайных способностей разных веток: выбор появится в блоке «Выбор способности» выше.
          </Box>
        ) : (
          grantedAbilities.map(ability => (
            <Stack
              key={`${ability.branch}-${ability.threshold}`}
              align="center"
              mb={0.75}
              pl={1}
              style={{
                borderLeft: `2px solid ${ABILITY_BRANCH_ACCENTS[ability.branch] || 'rgba(91, 170, 216, 0.4)'}`,
              }}>
              <Stack.Item grow>
                <Box fontSize="11px">
                  <Icon name={ABILITY_BRANCH_ICONS[ability.branch] || 'bolt'} mr={0.5} />
                  <Box inline bold>{ability.name}</Box>
                  {' · '}{ABILITY_BRANCH_LABELS[ability.branch] || ability.branch}
                  {' · порог '}{ability.threshold}
                </Box>
              </Stack.Item>
              <Stack.Item>
                <Button
                  icon="xmark"
                  color="bad"
                  disabled={(profile?.reputation || 0) < ABILITY_CANCEL_PENALTY}
                  tooltip={`Отменить выбор: −${ABILITY_CANCEL_PENALTY} репутации, карточки порога вернутся в выбор`}
                  onClick={() => act('traitor_reputation_action', {
                    subaction: 'cancel_ability',
                    threshold: ability.threshold,
                  })}
                  content="Отменить" />
              </Stack.Item>
            </Stack>
          ))
        )}
      </PerkRow>
      {!!perks.comms_blackout && (
        <PerkRow icon="tower-broadcast" title="Отключение связи">
          <Stack align="center">
            <Stack.Item grow>
              <Box color="label" fontSize="11px">Глушит телекоммуникации станции на 90 сек.</Box>
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="tower-broadcast"
                disabled={(perkCooldowns.comms || 0) > 0}
                onClick={() => act('traitor_reputation_action', { subaction: 'comms_blackout' })}
                content={(perkCooldowns.comms || 0) > 0 ? 'Перезарядка' : 'Активировать'} />
            </Stack.Item>
          </Stack>
        </PerkRow>
      )}
      {!!perks.crew_recruit && (
        <PerkRow icon="handshake" title="Вербовка экипажа">
          {recruitOfferUsed && (
            <Box color="average" mb={0.5} fontSize="11px">Предложение уже отправлено в этом раунде.</Box>
          )}
          {recruitCandidates.length === 0 ? (
            <Stack align="center">
              <Stack.Item grow>
                <Box color="label" fontSize="11px">Подходящих кандидатов нет.</Box>
              </Stack.Item>
              <Stack.Item>
                <Button
                  icon="rotate"
                  onClick={() => act('traitor_reputation_action', { subaction: 'refresh_recruit_candidates' })}
                  content="Обновить" />
              </Stack.Item>
            </Stack>
          ) : (
            <Stack align="center">
              <Stack.Item>
                <Button
                  compact
                  selected={!showNearbyRecruits}
                  onClick={() => setShowNearbyRecruits(false)}
                  content={`Все (${recruitCandidates.length})`} />
                <Button
                  compact
                  selected={showNearbyRecruits}
                  onClick={() => {
                    setShowNearbyRecruits(true);
                    act('traitor_reputation_action', { subaction: 'refresh_recruit_candidates' });
                  }}
                  content={`Рядом (${nearbyRecruitCandidates.length})`} />
              </Stack.Item>
              <Stack.Item grow>
                {candidatesInScope.length === 0 ? (
                  <Box color="label" fontSize="11px">Поблизости нет.</Box>
                ) : (
                  <select
                    value={selectedRecruitRef}
                    onChange={e => setSelectedRecruit(e.target.value)}
                    style={{ width: '100%' }}>
                    {candidatesInScope.map(c => (
                      <option key={c.ref} value={c.ref}>
                        {c.name} · {c.role}{c.nearby ? ' · рядом' : ''}
                      </option>
                    ))}
                  </select>
                )}
              </Stack.Item>
              <Stack.Item>
                <Button
                  icon="handshake"
                  disabled={recruitOfferUsed || !selectedRecruitRef || candidatesInScope.length === 0}
                  onClick={() => act('traitor_reputation_action', { subaction: 'crew_recruit', target_ref: selectedRecruitRef })}
                  content={recruitOfferUsed ? 'Использовано' : 'Предложить'} />
              </Stack.Item>
            </Stack>
          )}
        </PerkRow>
      )}
      {!!perks.false_alert && (
        <PerkRow icon="file-circle-exclamation" title="Ложная тревога">
          <Stack align="center">
            <Stack.Item grow>
              <Box color="label" fontSize="11px">Отправляет командованию ложное кадровое уведомление.</Box>
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="file-circle-exclamation"
                disabled={(perkCooldowns.alert || 0) > 0}
                onClick={() => act('traitor_reputation_action', { subaction: 'false_alert' })}
                content={(perkCooldowns.alert || 0) > 0 ? 'Перезарядка' : 'Активировать'} />
            </Stack.Item>
          </Stack>
        </PerkRow>
      )}
      {!!perks.evac_priority && (
        <PerkRow icon="rocket" title="Приоритет эвакуации">
          <Stack align="center">
            <Stack.Item grow>
              <Box color="label" fontSize="11px">Ускоряет отправление эвакуационного шаттла.</Box>
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="rocket"
                disabled={(perkCooldowns.evac || 0) > 0}
                onClick={() => act('traitor_reputation_action', { subaction: 'evac_priority' })}
                content={(perkCooldowns.evac || 0) > 0 ? 'Перезарядка' : 'Активировать'} />
            </Stack.Item>
          </Stack>
        </PerkRow>
      )}
    </Box>
  );
};

const FinalMissionTab = (props) => {
  const { unlocked, selected, onSelect } = props;
  if (!unlocked) {
    return null;
  }
  return (
    <Stack.Item>
      <Button
        selected={selected}
        icon="flag"
        onClick={onSelect}
        content="Последняя миссия" />
    </Stack.Item>
  );
};

const FinalMissionPanel = (props) => {
  const { unlocked, selected, mission, missionType, blockedMedium, activated, onActivate } = props;
  if (!unlocked || !selected) {
    return null;
  }
  const typeLabel = FINAL_MISSION_TYPE_LABELS[missionType];
  const stampText = blockedMedium
    ? 'ДОСТУП ОГРАНИЧЕН · ТРЕБУЕТСЯ КРИТИЧЕСКИЙ УРОВЕНЬ УГРОЗЫ'
    : activated
      ? 'ИСПЫТАНИЕ АКТИВИРОВАНО · КОМАНДОВАНИЕ УВЕДОМЛЕНО'
      : 'ДОСЬЕ РАССЕКРЕЧЕНО · ДОСТУП ПОДТВЕРЖДЁН';
  return (
    <Section title="Последняя миссия">
      {!!blockedMedium && (
        <NoticeBox>
          Испытание не санкционировано: уровень угрозы станции недостаточен. Центральное командование одобрит операцию только при подтверждённой критической угрозе.
        </NoticeBox>
      )}
      <Box
        className={`UplinkFinalMission${blockedMedium ? ' UplinkFinalMission--blocked' : ''}`}
        p={1}>
        <Box className="UplinkFinalMission__stamp">{stampText}</Box>
        {mission ? (
          <>
            <Box className="UplinkFinalMission__title" bold fontSize="14px" mb={0.5}>
              {mission.title}
            </Box>
            {!!typeLabel && (
              <Box color="label" mb={0.5}>
                <Icon name="flag" /> Тип испытания: {typeLabel}
              </Box>
            )}
            <Box color="label">{mission.description}</Box>
            {blockedMedium ? (
              <Box color="average" mt={0.5}>
                <Icon name="lock" /> Операция останется закрытой, пока командование не подтвердит критический уровень угрозы.
              </Box>
            ) : activated ? (
              <Box color="bad" mt={0.5}>
                <Icon name="triangle-exclamation" /> Испытание активировано. Центральное командование уведомлено, ход операции фиксируется.
              </Box>
            ) : (
              <Box color="average" mt={0.5}>
                <Icon name="check" /> Испытание санкционировано командованием. Активация уведомит Центральное командование и запишет ход операции.
              </Box>
            )}
            {!blockedMedium && !activated && (
              <Box mt={1}>
                <Button
                  icon="triangle-exclamation"
                  color="bad"
                  onClick={onActivate}
                  content="Активировать испытание" />
              </Box>
            )}
          </>
        ) : (
          <NoticeBox>Финальное задание ещё не назначено.</NoticeBox>
        )}
      </Box>
    </Section>
  );
};

const ReputationHeader = (props) => {
  const { profile, reputationProgress, reputation, nextThreshold } = props;
  const qualityScore = profile?.quality_score || 0;
  return (
    <Section>
      <Stack align="center">
        <Stack.Item>
          <Icon name="user-secret" size={2} color="teal" mr={1} />
        </Stack.Item>
        <Stack.Item grow>
          <Box color="label" fontSize="9px" style={{ letterSpacing: '0.18em' }}>
            INTEQ // ДОСЬЕ АГЕНТА
          </Box>
          <Box fontSize="16px" bold>{profile?.name || 'Агент'}</Box>
          <Box color={THREAT_LEVEL_COLORS[profile?.threat_level] || 'teal'} fontSize="11px">
            <Icon name="shield-halved" mr={0.5} />
            {profile?.threat_label || 'Нет подтверждённых признаков'}
          </Box>
        </Stack.Item>
        <Stack.Item>
          <Stack>
            <Stack.Item>
              <Box textAlign="center" color="label" fontSize="10px">Выполнено</Box>
              <Box textAlign="center" bold fontSize="15px">{profile?.completed_goals || 0}</Box>
            </Stack.Item>
            <Stack.Item ml={1}>
              <Box textAlign="center" color="label" fontSize="10px">Получено CR</Box>
              <Box textAlign="center" bold color="good" fontSize="15px">{profile?.earned_tc || 0}</Box>
            </Stack.Item>
            <Stack.Item ml={1}>
              <Box textAlign="center" color="label" fontSize="10px">Доступно CR</Box>
              <Box textAlign="center" bold color="good" fontSize="15px">{profile?.available_tc || 0}</Box>
            </Stack.Item>
          </Stack>
        </Stack.Item>
      </Stack>
      <ProgressBar value={reputationProgress} color="teal" mt={1}>
        {nextThreshold
          ? `Репутация ${reputation} / ${nextThreshold} · осталось ${Math.max(nextThreshold - reputation, 0)}`
          : `Максимальная репутация · ${reputation}`}
      </ProgressBar>
      {qualityScore > 0 && (
        <ProgressBar
          value={qualityScore / 100}
          color={qualityScore >= 85 ? 'good' : 'teal'}
          mt={0.5}>
          Качество: {qualityScore}/100 · оценено заданий: {profile?.quality_contracts || 0}
        </ProgressBar>
      )}
    </Section>
  );
};

const ReputationDossier = (props) => {
  const { profile, act } = props;
  const contracts = profile?.contracts || [];
  const contractPool = profile?.contract_pool || [];
  const finalMission = profile?.final_mission;
  const finalMissionUnlocked = !!profile?.final_mission_unlocked;
  const reputation = profile?.reputation || 0;
  const currentThreshold = profile?.current_threshold || 0;
  const nextThreshold = profile?.next_threshold || 0;
  const reputationProgress = nextThreshold
    ? Math.min(Math.max((reputation - currentThreshold) / (nextThreshold - currentThreshold), 0), 1)
    : 1;
  const [tab, setTab] = useState('contracts');

  const activeActionContracts = contracts.filter(c =>
    c.contract_type !== 'item_retrieval' && c.contract_type !== 'pvp_contract'
  ).length;
  const nextActionContractIn = profile?.next_action_contract_in || 0;
  const [actionCooldown, setActionCooldown] = useState(nextActionContractIn);
  useEffect(() => {
    setActionCooldown(nextActionContractIn);
  }, [nextActionContractIn]);
  useEffect(() => {
    if (actionCooldown <= 0) return;
    const timer = setTimeout(() => setActionCooldown(c => Math.max(0, c - 1)), 1000);
    return () => clearTimeout(timer);
  }, [actionCooldown]);
  const actionContractBlocked = activeActionContracts >= 1 || actionCooldown > 0;
  const rerollReadyIn = profile?.reroll_ready_in || 0;
  const [rerollCountdown, setRerollCountdown] = useState(rerollReadyIn);
  useEffect(() => {
    setRerollCountdown(rerollReadyIn);
  }, [rerollReadyIn]);
  useEffect(() => {
    if (rerollCountdown <= 0) return;
    const timer = setTimeout(() => setRerollCountdown(c => Math.max(0, c - 1)), 1000);
    return () => clearTimeout(timer);
  }, [rerollCountdown]);
  const rerollReady = !!profile?.reroll_ready || rerollCountdown <= 0;
  const serverPerkCooldowns = profile?.perk_cooldowns || {};
  const [perkCooldowns, setPerkCooldowns] = useState(serverPerkCooldowns);
  const [submittedChoices, setSubmittedChoices] = useState({});
  useEffect(() => {
    setSubmittedChoices({});
  }, [profile?.pending_ability_choices]);
  useEffect(() => {
    setPerkCooldowns(serverPerkCooldowns);
  }, [profile?.perk_cooldowns]);
  useEffect(() => {
    const hasActiveCooldown = Object.values(perkCooldowns).some(value => value > 0);
    if (!hasActiveCooldown) return;
    const timer = setTimeout(() => {
      setPerkCooldowns(current => Object.fromEntries(
        Object.entries(current).map(([name, value]) => [name, Math.max(0, value - 1)]),
      ));
    }, 1000);
    return () => clearTimeout(timer);
  }, [perkCooldowns]);

  return (
    <Stack vertical fill>
      <ReputationHeader
        profile={profile}
        reputationProgress={reputationProgress}
        reputation={reputation}
        nextThreshold={nextThreshold} />

      {/* Вкладки */}
      <Stack mb={1}>
        <Stack.Item>
          <Button
            selected={tab === 'contracts'}
            icon="scroll"
            onClick={() => setTab('contracts')}
            content={`Контракты${contracts.length > 0 ? ` (${contracts.length})` : ''}`} />
        </Stack.Item>
        <Stack.Item>
          <Button
            selected={tab === 'pool'}
            icon="list-check"
            onClick={() => setTab('pool')}
            content={`Задания${contractPool.length > 0 ? ` (${contractPool.length})` : ''}`} />
        </Stack.Item>
        <Stack.Item>
          <Button
            selected={tab === 'perks'}
            icon="bolt"
            onClick={() => setTab('perks')}
            content="Способности" />
        </Stack.Item>
        <FinalMissionTab
          unlocked={finalMissionUnlocked}
          selected={tab === 'final'}
          onSelect={() => setTab('final')} />
      </Stack>

      {/* Вкладка: Контракты */}
      {tab === 'contracts' && (
        <Stack vertical fill>
          <Section
            title="Активные контракты"
            buttons={
              <Stack>
                <Stack.Item>
                  <Button
                    icon="crosshairs"
                    disabled={!profile?.pvp_enabled}
                    tooltip="Получить заказ на ликвидацию цели"
                    onClick={() => act('traitor_reputation_action', { subaction: 'spawn_pvp_contract' })}
                    content="PVP-досье" />
                </Stack.Item>
                <Stack.Item>
                  <Button
                    icon="rotate"
                    disabled={!rerollReady || activeActionContracts >= 1}
                    tooltip="Обновить поставочный контракт"
                    onClick={() => act('traitor_reputation_action', { subaction: 'reroll_contract' })}
                    content="Обновить" />
                </Stack.Item>
              </Stack>
            }>
            {contracts.length === 0 ? (
              <NoticeBox>Активных контрактов нет. Примите задания из вкладки «Задания».</NoticeBox>
            ) : contracts.map(contract => (
              <Box
                key={contract.contract_id}
                mb={1}
                p={1}
                style={{
                  background: 'rgba(255,255,255,0.03)',
                  borderRadius: '3px',
                  borderLeft: `2px solid ${
                    contract.contract_type === 'pvp_contract'
                      ? 'rgba(220,50,50,0.6)'
                      : contract.contract_type === 'steal_item'
                        ? 'rgba(220,180,50,0.6)'
                        : 'rgba(91,170,216,0.4)'
                  }`,
                }}>
                <Stack align="center" mb={0.5}>
                  <Stack.Item grow>
                    <Box bold>
                      <Icon
                        name={
                          contract.contract_type === 'pvp_contract' ? 'crosshairs'
                            : contract.contract_type === 'steal_item' ? 'hand'
                              : 'box'
                        }
                        mr={0.5}
                        color={
                          contract.contract_type === 'pvp_contract' ? 'bad'
                            : contract.contract_type === 'steal_item' ? 'average'
                              : 'teal'
                        }
                      />
                      {contract.title}
                    </Box>
                  </Stack.Item>
                  <Stack.Item>
                    {(contract.contract_type === 'item_retrieval' || contract.contract_type === 'steal_item') ? (
                      <Stack>
                        <Stack.Item>
                          <Button
                            icon="box"
                            disabled={contract.delivery_pending || contract.delivery_received}
                            onClick={() => act('traitor_reputation_action', {
                              subaction: 'call_drop_pod',
                              contract_id: contract.contract_id,
                            })}
                            content={
                              contract.delivery_pending
                                ? 'Дроппод вызван'
                                : contract.contract_type === 'steal_item' && !contract.theft_completed
                                  ? 'Украдите предмет'
                                  : 'Вызвать дроппод'
                            } />
                        </Stack.Item>
                        {!contract.delivery_received && (contract.contract_type === 'steal_item' || !!contract.delivery_pending) && (
                          <Stack.Item>
                            <Button
                              icon="xmark"
                              color="bad"
                              onClick={() => act('traitor_reputation_action', {
                                subaction: 'decline_delivery',
                                contract_id: contract.contract_id,
                              })}
                              content={contract.delivery_pending ? 'Отмена' : 'Отказаться'} />
                          </Stack.Item>
                        )}
                      </Stack>
                    ) : (contract.contract_type === 'injure_zone' || contract.contract_type === 'knock_out') ? (
                      <Button
                        icon="xmark"
                        color="bad"
                        tooltip="Отказаться от контракта"
                        onClick={() => act('traitor_reputation_action', {
                          subaction: 'decline_delivery',
                          contract_id: contract.contract_id,
                        })}
                        content="Отказаться" />
                    ) : (
                      <Button
                        icon={contract.contract_type === 'pvp_contract' ? 'crosshairs' : 'clock'}
                        disabled
                        content={contract.contract_type === 'pvp_contract' ? 'Цель назначена' : 'Выполняется'} />
                    )}
                  </Stack.Item>
                </Stack>
                <Box color="label" fontSize="11px">{contract.description}</Box>
                {contract.contract_type === 'pvp_contract' && (
                  <Box mt={0.5} color="average" fontSize="11px">
                    <Icon name="crosshairs" mr={0.5} />
                    {contract.target_name} · {contract.target_role} · {contract.target_species}
                  </Box>
                )}
                {contract.contract_type === 'steal_item' && (
                  <Box mt={0.5} color="average" fontSize="11px">
                    <Icon name="hand" mr={0.5} />
                    {contract.target_name} · {contract.required_item_name || '—'}
                    {' · '}кража: {contract.theft_completed ? '✓ выполнена' : '✗ не выполнена'}
                  </Box>
                )}
                <Box mt={0.5} color="label" fontSize="11px">
                  {contract.location && <><Icon name="location-dot" mr={0.3} />{contract.location}</>}
                  {contract.dropoff_location && (
                    <> · <Icon name="flag" mr={0.3} />{contract.dropoff_location}
                      {contract.dropoff_direction ? ` (${contract.dropoff_direction})` : ''}
                    </>
                  )}
                  {' · '}<Icon name="coins" mr={0.3} />
                  {contract.reward_tc} CR ({contract.reward_tc_chance}% шанс) / {contract.reputation_reward} реп.
                </Box>
              </Box>
            ))}
          </Section>
        </Stack>
      )}

      {/* Вкладка: Задания (пул) */}
      {tab === 'pool' && (
        <Section
          title={`Доступные задания · слот: ${activeActionContracts}/1`}
          buttons={
            <Button
              icon="rotate"
              disabled={!rerollReady || activeActionContracts >= 1}
              onClick={() => act('traitor_reputation_action', { subaction: 'reroll_contract' })}
              content="Обновить пул" />
          }>
          {actionCooldown > 0 && (
            <NoticeBox>
              Следующее задание доступно через {Math.floor(actionCooldown / 60)}:{String(actionCooldown % 60).padStart(2, '0')}
            </NoticeBox>
          )}
          {contractPool.length === 0 ? (
            <NoticeBox>Новых заданий пока нет.</NoticeBox>
          ) : contractPool.map(contract => (
            <Box
              key={contract.contract_id}
              mb={1}
              p={1}
              style={{
                background: 'rgba(255,255,255,0.03)',
                borderRadius: '3px',
                borderLeft: '2px solid rgba(91,170,216,0.3)',
              }}>
              <Stack align="center" mb={0.5}>
                <Stack.Item grow>
                  <Box bold fontSize="12px">{contract.title}</Box>
                </Stack.Item>
                <Stack.Item>
                  <Button
                    icon="check"
                    disabled={actionContractBlocked}
                    onClick={() => act('traitor_reputation_action', {
                      subaction: 'activate_contract',
                      contract_id: contract.contract_id,
                    })}
                    content={activeActionContracts >= 1 ? 'Слот занят' : actionCooldown > 0 ? 'Перезарядка...' : 'Принять'} />
                </Stack.Item>
              </Stack>
              <Box color="label" fontSize="11px">{contract.description}</Box>
              <Box mt={0.5} color="label" fontSize="11px">
                <Icon name="user" mr={0.3} />{contract.target_name} · {contract.target_role}
                {' · '}<Icon name="coins" mr={0.3} />
                {contract.reward_tc} CR ({contract.reward_tc_chance}% шанс) / {contract.reputation_reward} реп.
              </Box>
              {contract.contract_type === 'steal_item' && (
                <Box mt={0.3} color="label" fontSize="11px">
                  <Icon name="location-dot" mr={0.3} />{contract.location}
                  {' · '}<Icon name="flag" mr={0.3} />{contract.dropoff_location}
                </Box>
              )}
            </Box>
          ))}
        </Section>
      )}

      {/* Вкладка: Способности */}
      {tab === 'perks' && (
        <Section title="Способности Renegade">
          <ReputationPerks profile={profile} act={act} perkCooldowns={perkCooldowns} submittedChoices={submittedChoices} setSubmittedChoices={setSubmittedChoices} />
        </Section>
      )}
      <FinalMissionPanel
        unlocked={finalMissionUnlocked}
        selected={tab === 'final'}
        mission={finalMission}
        missionType={profile?.final_mission_type}
        blockedMedium={!!profile?.final_mission_blocked_medium}
        activated={!!profile?.final_mission_activated}
        onActivate={() => act('traitor_reputation_action', { subaction: 'activate_final_mission' })} />
    </Stack>
  );
};

const ItemIcon = (props) => {
  const { icon, size = 64 } = props;
  if (!icon) {
    return <ItemPlaceholder size={size} />;
  }
  const scale = size / 32;
  return (
    <Box
      width={size + 'px'}
      height={size + 'px'}
      style={{ overflow: 'hidden', position: 'relative' }}>
      <span
        className={icon}
        style={{
          display: 'block',
          position: 'absolute',
          top: 0,
          left: 0,
          width: '32px',
          height: '32px',
          transform: `scale(${scale})`,
          transformOrigin: 'top left',
          imageRendering: 'pixelated',
        }} />
    </Box>
  );
};

const ItemPlaceholder = (props) => {
  const { size } = props;
  return (
    <Box
      width={size}
      height={size}
      opacity={0.3}
      style={{ textAlign: 'center' }}>
      —
    </Box>
  );
};

export const GenericUplink = (props) => {
  const {
    currencyAmount = 0,
    currencySymbol = 'cr',
  } = props;
  const { act, data } = useBackend();
  const {
    compactMode,
    lockable,
    categories = [],
  } = data;
  const [
    searchText,
    setSearchText,
  ] = useState('');
  const [
    selectedCategory,
    setSelectedCategory,
  ] = useState(categories[0]?.name);
  const testSearch = createSearch(searchText, item => {
    return item.name + item.desc;
  });
  const items = searchText.length > 0
    // Flatten all categories and apply search to it
    && categories
      .flatMap(category => category.items || [])
      .filter(testSearch)
      .filter((item, i) => i < MAX_SEARCH_RESULTS)
    // Select a category and show all items in it
    || categories
      .find(category => category.name === selectedCategory)
      ?.items
    // If none of that results in a list, return an empty list
    || [];
  return (
    <Stack fill>
      <Stack.Item width="160px">
        <Stack vertical fill>
          <Stack.Item>
            <Stack>
              <Stack.Item grow>
                <Button
                  bold
                  fluid
                  lineHeight={2}
                  color={currencyAmount > 0 ? 'good' : 'bad'}
                  tooltip="Снять валюту"
                  onClick={() => act('buy_raw_tc')}
                  style={{
                    overflow: 'hidden',
                    whiteSpace: 'nowrap',
                    textOverflow: 'ellipsis',
                    textAlign: 'center',
                  }}
                  content={formatMoney(currencyAmount) + ' ' + currencySymbol} />
              </Stack.Item>
              <Stack.Item>
                <Button
                  fluid
                  lineHeight={2}
                  icon={compactMode ? 'maximize' : 'minimize'}
                  tooltip={compactMode ? 'Detailed view' : 'Compact view'}
                  onClick={() => act('compact_toggle')} />
              </Stack.Item>
              {!!lockable && (
                <Stack.Item>
                  <Button
                    fluid
                    lineHeight={2}
                    icon="lock"
                    tooltip="Lock"
                    onClick={() => {
                      act('traitor_reputation_action', { subaction: 'menu_category' });
                      act('lock');
                    }} />
                </Stack.Item>
              )}
            </Stack>
          </Stack.Item>
          <Stack.Item>
            <Input
              autoFocus
              value={searchText}
              placeholder="Search..."
              onInput={(e, value) => setSearchText(value)}
              fluid />
          </Stack.Item>
          <Stack.Item grow>
            <Stack vertical fill>
              {categories.map(category => {
                const selected = category.name === selectedCategory;
                return (
                  <Stack.Item key={category.name} mt={0}>
                    <Button
                      fluid
                      color={selected ? 'red' : 'default'}
                      onClick={() => {
                        act('traitor_reputation_action', { subaction: 'menu_category' });
                        setSelectedCategory(category.name);
                        if (searchText.length > 0) {
                          setSearchText('');
                        }
                      }}
                      style={{
                        padding: '4px 8px',
                        lineHeight: '1.4',
                        minHeight: 'unset',
                        borderRadius: '3px',
                        marginBottom: '3px',
                      }}>
                      {category.name}
                    </Button>
                  </Stack.Item>
                );
              })}
            </Stack>
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item grow>
        <Box height="100%" pr={1} mr={-1}>
          {items.length === 0 ? (
            <NoticeBox>
              {searchText.length === 0
                ? 'No items in this category.'
                : 'No results found.'}
            </NoticeBox>
          ) : (
            <ItemList
              compactMode={searchText.length > 0 || compactMode}
              currencyAmount={currencyAmount}
              currencySymbol={currencySymbol}
              items={items} />
          )}
        </Box>
      </Stack.Item>
    </Stack>
  );
};

const ItemList = (props) => {
  const {
    compactMode,
    currencyAmount,
    currencySymbol,
  } = props;
  const { act } = useBackend();
  const [
    hoveredItem,
    setHoveredItem,
  ] = useState({});
  const hoveredCost = hoveredItem && hoveredItem.cost || 0;
  // Append extra hover data to items
  const items = props.items.map(item => {
    const notSameItem = hoveredItem && hoveredItem.name !== item.name;
    const notEnoughHovered = currencyAmount - hoveredCost < item.cost;
    const disabledDueToHovered = notSameItem && notEnoughHovered;
    const disabled = item.locked || currencyAmount < item.cost || disabledDueToHovered;
    return {
      ...item,
      disabled,
    };
  });
  const buyButton = (item) => (
    <Button
      width="55px"
      textAlign="center"
      content={item.locked ? '???' : formatMoney(item.cost) + ' ' + currencySymbol}
      disabled={item.disabled}
      tooltip={item.desc}
      tooltipPosition="left"
      onMouseOver={() => setHoveredItem(item)}
      onMouseOut={() => setHoveredItem({})}
      onClick={() => act('buy', {
        name: item.name,
      })} />
  );
  if (compactMode) {
    return (
      <Section fill scrollable>
        <Stack vertical>
          {items.map(item => (
            <Stack.Item key={item.name} mt={0.5}>
              <Section
                fitted
                className={item.locked ? 'uplink--locked' : undefined}>
                <Stack align="center">
                  <Stack.Item>
                    <Box width="32px" height="32px" m="2px" mr={1}>
                      <ItemIcon icon={item.icon} size={32} />
                    </Box>
                  </Stack.Item>
                  <Stack.Item
                    bold
                    lineHeight="36px"
                    style={{
                      overflow: 'hidden',
                      whiteSpace: 'nowrap',
                      textOverflow: 'ellipsis',
                      flexShrink: 1,
                      minWidth: '70px',
                    }}>
                    {decodeHtmlEntities(item.name)}
                  </Stack.Item>
                  <Stack.Item grow>
                    <Box
                      style={{
                        width: '100%',
                        borderBottom: '2px dotted rgba(255, 255, 255, 0.25)',
                        marginBottom: '4px',
                      }} />
                  </Stack.Item>
                  <Stack.Item>
                    <Tooltip content={item.desc}>
                      <Box lineHeight="36px">
                        <Icon name="info-circle" />
                      </Box>
                    </Tooltip>
                  </Stack.Item>
                  <Stack.Item>
                    {buyButton(item)}
                  </Stack.Item>
                </Stack>
              </Section>
            </Stack.Item>
          ))}
        </Stack>
      </Section>
    );
  }
  return (
    <Section
      fill
      scrollable
      style={{
        background: 'transparent',
      }}>
      <Stack
        vertical
        mt={-1}
        style={{
          paddingRight: '4px',
        }}>
        {items.map(item => (
          <Stack.Item key={item.name}>
            <Section
              className={item.locked ? 'uplink--locked' : undefined}
              style={{
                background: 'rgba(0, 0, 0, 0.3)',
                border: 'none',
                borderRadius: '4px',
                overflow: 'hidden',
                padding: '2px',
                marginBottom: '3px',
              }}>
              <Stack align="center">
                <Stack.Item>
                  <Box width="64px" height="64px" mr={1}>
                    <ItemIcon icon={item.icon} size={64} />
                  </Box>
                </Stack.Item>
                <Stack.Item grow>
                  <Section
                    title={decodeHtmlEntities(item.name)}
                    level={2}
                    buttons={buyButton(item)}
                    style={{
                      background: 'transparent',
                      border: 'none',
                    }}>
                    <Box style={{ opacity: '0.75' }}>
                      {decodeHtmlEntities(item.desc)}
                    </Box>
                  </Section>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
        ))}
      </Stack>
    </Section>
  );
};
