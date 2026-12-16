import { createSearch, decodeHtmlEntities } from 'common/string';
import { useState } from 'react';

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
      width={620}
      height={580}
      theme={theme || 'syndicate'}>
      <Window.Content overflow="auto">
        {!!reputationProfile && (
          <Button
            mb={1}
            icon={showDossier ? 'box-open' : 'user-secret'}
            selected={showDossier}
            onClick={() => {
              act('traitor_reputation_action', { subaction: 'menu_dossier' });
              setShowDossier(!showDossier);
            }}
            content={showDossier ? 'Вернуться в аплинк' : 'Досье агента'} />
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

const ActionContractPool = (props) => {
  const { profile, act } = props;
  const pool = profile?.contract_pool || [];
  const [draggedContract, setDraggedContract] = useState('');
  const activateContract = (contractId) => {
    act('traitor_reputation_action', {
      subaction: 'activate_contract',
      contract_id: contractId,
    });
    setDraggedContract('');
  };

  return (
    <Section title="Пул контрактов">
      <Stack>
        <Stack.Item width="55%">
          <Section title="Доступные задания" level={2}>
            {pool.length === 0 ? (
              <NoticeBox>Новых контрактов пока нет.</NoticeBox>
            ) : pool.map(contract => (
              <Section
                key={contract.contract_id}
                title={contract.title}
                buttons={
                  <Button
                    icon="check"
                    onClick={() => activateContract(contract.contract_id)}
                    content="Принять" />
                }
                draggable
                onDragStart={() => setDraggedContract(contract.contract_id)}
                style={{ cursor: 'grab' }}>
                <Box>{contract.description}</Box>
                <Box mt={0.5} color="label">
                  Цель: {contract.target_name} · {contract.target_role}
                  {' · '}Базовая награда: {contract.reward_tc} CR ({contract.reward_tc_chance}% шанс) / {contract.reputation_reward} репутации
                </Box>
                {contract.contract_type === 'steal_item' && (
                  <Box mt={0.5} color="label">
                    Где взять: {contract.location} · Пункт передачи: {contract.dropoff_location}
                  </Box>
                )}
              </Section>
            ))}
          </Section>
        </Stack.Item>
        <Stack.Item grow>
          <Section
            title="Активные задания"
            level={2}
            style={{ minHeight: '180px' }}
            onDragOver={event => event.preventDefault()}
            onDrop={() => {
              if (draggedContract) {
                activateContract(draggedContract);
              }
            }}>
            <NoticeBox>
              Перетащите сюда карточку контракта. Одновременно можно выполнять до трёх поручений; редкие поставки и досье эти места не занимают.
            </NoticeBox>
          </Section>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

const ReputationPerks = (props) => {
  const { profile, act } = props;
  const perks = profile?.perks || {};
  const perkCooldowns = profile?.perk_cooldowns || {};
  const recruitCandidates = profile?.recruit_candidates || [];
  const nearbyRecruitCandidates = recruitCandidates.filter(candidate => candidate.nearby);
  const recruitOfferUsed = !!profile?.recruit_offer_used;
  const [showNearbyRecruits, setShowNearbyRecruits] = useState(false);
  const [selectedRecruit, setSelectedRecruit] = useState(recruitCandidates[0]?.ref);
  const candidatesInScope = showNearbyRecruits ? nearbyRecruitCandidates : recruitCandidates;
  const selectedRecruitRef = candidatesInScope.some(candidate => candidate.ref === selectedRecruit)
    ? selectedRecruit
    : candidatesInScope[0]?.ref;

  return (
    <Section title="Способности InteQ">
      <Section title="Связь агентуры" level={2}>
        <Box color="label" mb={1}>
          Откройте защищённый канал, чтобы присоединиться к общей группе агентов.
        </Box>
        <Button
          icon="comments"
          color="teal"
          onClick={() => act('traitor_reputation_action', { subaction: 'open_agent_chat' })}
          content="Открыть групповой чат" />
      </Section>
      {!!perks.comms_blackout && (
        <Section title="Отключение связи" level={2} buttons={
          <Button
            icon="tower-broadcast"
            disabled={(perkCooldowns.comms || 0) > 0}
            onClick={() => act('traitor_reputation_action', { subaction: 'comms_blackout' })}
            content={perkCooldowns.comms > 0 ? 'Перезарядка' : 'Отключить на 90 секунд'} />
        } />
      )}
      {!!perks.crew_recruit && (
        <Section title="Агентский контакт" level={2}>
          {recruitOfferUsed && (
            <NoticeBox mb={1}>Предложение уже отправлено в этом раунде.</NoticeBox>
          )}
          {recruitCandidates.length === 0 ? (
            <Box color="label">Подходящих членов экипажа нет.</Box>
          ) : (
            <>
              <Stack mb={1}>
                <Stack.Item>
                  <Button
                    selected={!showNearbyRecruits}
                    onClick={() => setShowNearbyRecruits(false)}
                    content={`Все доступные (${recruitCandidates.length})`} />
                </Stack.Item>
                <Stack.Item>
                  <Button
                    selected={showNearbyRecruits}
                    onClick={() => {
                      setShowNearbyRecruits(true);
                      act('traitor_reputation_action', {
                        subaction: 'refresh_recruit_candidates',
                      });
                    }}
                    content={`Поблизости (${nearbyRecruitCandidates.length})`} />
                </Stack.Item>
              </Stack>
              {candidatesInScope.length === 0 ? (
                <NoticeBox>Подходящих кандидатов поблизости нет.</NoticeBox>
              ) : (
                <Stack>
                  <Stack.Item grow>
                    <select
                      value={selectedRecruitRef}
                      onChange={event => setSelectedRecruit(event.target.value)}
                      style={{ width: '100%' }}>
                      {candidatesInScope.map(candidate => (
                        <option key={candidate.ref} value={candidate.ref}>
                          {candidate.name} · {candidate.role}
                          {candidate.nearby ? ' · рядом' : ''}
                        </option>
                      ))}
                    </select>
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      icon="handshake"
                      disabled={recruitOfferUsed || !selectedRecruitRef}
                      onClick={() => act('traitor_reputation_action', {
                        subaction: 'crew_recruit',
                        target_ref: selectedRecruitRef,
                      })}
                      content={recruitOfferUsed ? 'Использовано в раунде' : 'Предложить'} />
                  </Stack.Item>
                </Stack>
              )}
            </>
          )}
        </Section>
      )}
      {!!perks.false_alert && (
        <Section title="Кадровая тревога" level={2} buttons={
          <Button
            icon="file-circle-exclamation"
            disabled={(perkCooldowns.alert || 0) > 0}
            onClick={() => act('traitor_reputation_action', { subaction: 'false_alert' })}
            content={perkCooldowns.alert > 0 ? 'Перезарядка' : 'Отправить уведомление'} />
        } />
      )}
      {!!perks.evac_priority && (
        <Section title="Приоритет эвакуации" level={2} buttons={
          <Button
            icon="rocket"
            disabled={(perkCooldowns.evac || 0) > 0}
            onClick={() => act('traitor_reputation_action', { subaction: 'evac_priority' })}
            content={perkCooldowns.evac > 0 ? 'Перезарядка' : 'Ускорить шаттл'} />
        } />
      )}
    </Section>
  );
};

const ReputationDossier = (props) => {
  const { profile, act } = props;
  const contracts = profile?.contracts || [];
  const reputation = profile?.reputation || 0;
  const currentThreshold = profile?.current_threshold || 0;
  const nextThreshold = profile?.next_threshold || 0;
  const reputationProgress = nextThreshold
    ? Math.min(Math.max((reputation - currentThreshold) / (nextThreshold - currentThreshold), 0), 1)
    : 1;
  const qualityScore = profile?.quality_score || 0;
  const nextText = nextThreshold
    ? `До следующего уровня: ${Math.max(nextThreshold - reputation, 0)} репутации`
    : 'Максимальный уровень репутации достигнут';

  return (
    <Stack vertical fill>
      <Section title="Досье агента">
        <Box
          p={1}
          style={{
            background: 'linear-gradient(120deg, rgba(24, 42, 58, 0.95), rgba(18, 22, 30, 0.95))',
            border: '1px solid rgba(91, 170, 216, 0.4)',
            borderRadius: '4px',
            boxShadow: '0 0 14px rgba(55, 152, 207, 0.12)',
          }}>
          <Stack>
            <Stack.Item grow>
              <Box fontSize="20px" bold>{profile?.name || 'Агент'}</Box>
              <Box mt={0.5} color="teal">
                <Icon name="shield-halved" mr={0.5} />
                {profile?.threat_label || 'Нет подтверждённых признаков'}
              </Box>
            </Stack.Item>
            <Stack.Item>
              <Icon name="user-secret" size={2} color="teal" />
            </Stack.Item>
          </Stack>
          <ProgressBar value={reputationProgress} color="teal" mt={1}>
            {nextThreshold
              ? `Репутация ${reputation} / ${nextThreshold}`
              : `Максимальная репутация · ${reputation}`}
          </ProgressBar>
          <Stack mt={0.5}>
            <Stack.Item grow>
              <Box color="label">{nextText}</Box>
            </Stack.Item>
            <Stack.Item>
              <Box bold color="good">
                <Icon name="coins" mr={0.5} />
                {profile?.available_tc || 0} CR
              </Box>
            </Stack.Item>
          </Stack>
        </Box>
      </Section>
      <Section title="Статистика">
        <Stack>
          <Stack.Item grow>
            <Box p={1} style={{ background: 'rgba(255, 255, 255, 0.04)', borderRadius: '3px' }}>
              <Box color="label"><Icon name="check-circle" mr={0.5} />Выполнено</Box>
              <Box fontSize="18px" bold>{profile?.completed_goals || 0}</Box>
            </Box>
          </Stack.Item>
          <Stack.Item grow>
            <Box p={1} style={{ background: 'rgba(255, 255, 255, 0.04)', borderRadius: '3px' }}>
              <Box color="label"><Icon name="coins" mr={0.5} />Получено CR</Box>
              <Box fontSize="18px" bold>{profile?.earned_tc || 0}</Box>
            </Box>
          </Stack.Item>
          <Stack.Item grow>
            <Box p={1} style={{ background: 'rgba(255, 255, 255, 0.04)', borderRadius: '3px' }}>
              <Box color="label"><Icon name="cart-shopping" mr={0.5} />Потрачено CR</Box>
              <Box fontSize="18px" bold>{profile?.spent_tc || 0}</Box>
            </Box>
          </Stack.Item>
        </Stack>
        <ProgressBar
          value={qualityScore / 100}
          color={qualityScore >= 85 ? 'good' : 'teal'}
          mt={1}>
          Качество работы: {qualityScore}/100
          {' · '}Оценено заданий: {profile?.quality_contracts || 0}
        </ProgressBar>
      </Section>
      <ReputationPerks profile={profile} act={act} />
      <Section title="Цели на ликвидацию" buttons={
        <Button
          icon="crosshairs"
          disabled={!profile?.pvp_enabled}
          onClick={() => act('traitor_reputation_action', { subaction: 'spawn_pvp_contract' })}
          content="Получить цель" />
      }>
        <Box color="label">
          Получите задание на скрытую ликвидацию цели.
        </Box>
      </Section>
      <Section title="Контракты" buttons={
        <Button
          icon="rotate"
          disabled={!profile?.reroll_ready}
          onClick={() => act('traitor_reputation_action', { subaction: 'reroll_contract' })}
          content="Обновить" />
      }>
        {contracts.length === 0 ? (
          <NoticeBox>Активных контрактов нет.</NoticeBox>
        ) : contracts.map(contract => (
          <Section
            key={contract.contract_id}
            title={contract.title}
            buttons={
              contract.contract_type === 'item_retrieval' || contract.contract_type === 'steal_item'
                ? (
                  <>
                    <Button
                      icon="box"
                      disabled={!contract.can_call_drop_pod || contract.delivery_pending}
                      onClick={() => act('traitor_reputation_action', {
                        subaction: 'call_drop_pod',
                        contract_id: contract.contract_id,
                      })}
                      content={
                        contract.delivery_pending
                          ? 'Дроппод вызван'
                          : contract.contract_type === 'steal_item' && !contract.theft_completed
                            ? 'Сначала украдите предмет'
                            : 'Вызвать дроппод'
                      } />
                    {!!contract.delivery_pending && !contract.delivery_received && (
                      <Button
                        icon="xmark"
                        color="bad"
                        onClick={() => act('traitor_reputation_action', {
                          subaction: 'decline_delivery',
                          contract_id: contract.contract_id,
                        })}
                        content="Отказаться" />
                    )}
                  </>
                )
                : <Button
                  icon={contract.contract_type === 'pvp_contract' ? 'crosshairs' : 'clock'}
                  disabled
                  content={contract.contract_type === 'pvp_contract' ? 'Цель назначена' : 'Выполняется'} />
            }>
            <Box>{contract.description}</Box>
            {contract.contract_type === 'pvp_contract' && (
              <Box mt={0.5} color="average">
                Цель: {contract.target_name} · Вид: {contract.target_species} · Должность: {contract.target_role}
              </Box>
            )}
            {contract.contract_type === 'steal_item' && (
              <Box mt={0.5} color="average">
                Цель: {contract.target_name} · Должность: {contract.target_role}
                {' · '}Вещь: {contract.required_item_name || 'не указана'}
                {' · '}Кража: {contract.theft_completed ? 'выполнена' : 'не выполнена'}
              </Box>
            )}
            <Box mt={0.5} color="label">
              Где взять: {contract.location}
              {contract.dropoff_location && (
                <> · Пункт сдачи: {contract.dropoff_location}{contract.dropoff_direction ? ` (${contract.dropoff_direction})` : ''}</>
              )}
              {' · '}Базовая награда: {contract.reward_tc} CR ({contract.reward_tc_chance}% шанс) / {contract.reputation_reward} репутации
            </Box>
          </Section>
        ))}
      </Section>
      <ActionContractPool profile={profile} act={act} />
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
