import { KEY_ESCAPE, KEY_TAB } from 'common/keycodes';
import { useLayoutEffect, useRef, useState } from 'react';

import { useBackend } from '../backend';
import { Button, Icon, Modal, Section } from '../components';
import { Window } from '../layouts';

const amountFormat = new Intl.NumberFormat('ru-RU');
const formatAmount = (amount) => `${amountFormat.format(amount)} М$`;
const normalizeSearch = (text) => text.toLowerCase().replace(/ё/g, 'е');

const catalogTabs = [
  { id: 'legit', icon: 'building', label: 'Официальный каталог' },
  { id: 'smuggle', icon: 'skull', label: 'Подпольный каталог' },
  { id: 'aspects', icon: 'sliders-h', label: 'Аспекты' },
];

const ShopCard = ({ entry, balance, onlinePlayers, purchaseBlock, inteqMode, fallbackIcon, onBuy }) => {
  const minPlayers = entry.minPlayers || 0;
  const lowPop = onlinePlayers < minPlayers;
  const cantAfford = balance < entry.cost;
  const purchaseDisabled = cantAfford || lowPop || !!(purchaseBlock || entry.purchaseBlock);

  return (
    <article className="MetadollarShop__card">
      <div className="MetadollarShop__product">
        <div className="MetadollarShop__preview" aria-hidden="true">
          {entry.sprite ? <span className={entry.sprite} /> : <Icon name={fallbackIcon} />}
        </div>
        <div>
          <h3>{entry.name}</h3>
          {entry.desc && <p>{entry.desc}</p>}
          {minPlayers > 0 && (
            <div className={lowPop ? 'MetadollarShop__blocked' : 'MetadollarShop__requirement'}>
              <Icon name="users" /> Онлайн: {onlinePlayers} · нужно: {minPlayers}
            </div>
          )}
          {cantAfford && (
            <div className="MetadollarShop__blocked">
              <Icon name="wallet" /> Не хватает {formatAmount(entry.cost - balance)}
            </div>
          )}
          {(entry.majorHazard || entry.purchaseBlock) && (
            <div className="MetadollarShop__blocked">
              <Icon name="exclamation-triangle" /> {entry.purchaseBlock || 'Опасный аспект'}
            </div>
          )}
        </div>
      </div>
      <div className="MetadollarShop__cardFooter">
        <span className="MetadollarShop__price">{formatAmount(entry.cost)}</span>
        <Button
          role="button"
          aria-label={`Купить: ${entry.name} за ${formatAmount(entry.cost)}`}
          aria-disabled={purchaseDisabled}
          icon="shopping-cart"
          color={inteqMode ? 'caution' : undefined}
          disabled={purchaseDisabled}
          onClick={onBuy}>
          Купить
        </Button>
      </div>
    </article>
  );
};

export const MetadollarShop = () => {
  const { act, data } = useBackend();
  const {
    balance = 0,
    activeCatalog = 'legit',
    onlinePlayers = 0,
    aspectPurchaseBlock,
    aspectPurchases = 0,
    aspectPurchaseLimit,
    leaderboard = [],
  } = data;
  const [query, setQuery] = useState('');
  const [showLeaderboard, setShowLeaderboard] = useState(false);
  const resultsRef = useRef(null);
  const leaderboardTriggerRef = useRef(null);
  const closeLeaderboardRef = useRef(null);
  const inteqMode = activeCatalog === 'smuggle';
  const aspectsSelected = activeCatalog === 'aspects';
  const catalog = data[activeCatalog] || [];
  const search = normalizeSearch(query.trim());
  const results = catalog.filter((entry) =>
    normalizeSearch(`${entry.name} ${entry.desc}`).includes(search));
  if (aspectsSelected) {
    results.sort((first, second) => first.cost - second.cost);
  }
  const searchLabel = aspectsSelected ? 'Поиск по аспектам' : 'Поиск по каталогу';
  const countLabel = aspectsSelected ? 'Аспектов' : 'Товаров';
  const emptyMessage = aspectsSelected ? 'Нет доступных аспектов.' : 'В этом каталоге пока нет товаров.';

  useLayoutEffect(() => {
    if (showLeaderboard) {
      closeLeaderboardRef.current?.focus();
    } else {
      leaderboardTriggerRef.current?.focus();
      leaderboardTriggerRef.current = null;
    }
  }, [showLeaderboard]);

  const updateQuery = (value) => {
    setQuery(value);
    if (resultsRef.current) {
      resultsRef.current.scrollTop = 0;
    }
  };

  const switchCatalog = (catalog) => {
    updateQuery('');
    act('select_catalog', { catalog });
  };

  return (
    <Window width={660} height={600} theme={inteqMode ? 'inteq' : 'ntos'} title="Метамагазин">
      <Window.Content fitted className="MetadollarShop">
        <header className="MetadollarShop__header" inert={showLeaderboard}>
          <div className="MetadollarShop__balanceBar">
            <div className="MetadollarShop__balance">
              <span>Ваш баланс</span>
              <strong>{formatAmount(balance)}</strong>
            </div>
            <div className="MetadollarShop__actions">
              <Button
                role="button"
                icon="trophy"
                aria-haspopup="dialog"
                onClick={(event) => {
                  leaderboardTriggerRef.current = event.currentTarget;
                  setShowLeaderboard(true);
                }}>
                Топ-5
              </Button>
              <Button role="button" icon="wallet" onClick={() => act('topup')}>
                Пополнить счёт
              </Button>
            </div>
          </div>
          <div className="MetadollarShop__catalogBar">
            <div className="MetadollarShop__tabs" role="group" aria-label="Каталоги">
              {catalogTabs.map(({ id, icon, label }) => (
                <Button
                  key={id}
                  role="button"
                  icon={icon}
                  selected={id === activeCatalog}
                  aria-pressed={id === activeCatalog}
                  onClick={id === activeCatalog ? undefined : () => switchCatalog(id)}>
                  {label}
                </Button>
              ))}
            </div>
            {aspectsSelected ? (
              <>
                <p className="MetadollarShop__delivery">
                  <Icon name="clock" />
                  Аспекты покупаются до начала раунда: один на игрока, до {aspectPurchaseLimit} на смену.
                  Куплено: {aspectPurchases}/{aspectPurchaseLimit}.
                </p>
                {aspectPurchaseBlock && (
                  <p className="MetadollarShop__blocked" role="status">
                    <Icon name="lock" /> {aspectPurchaseBlock}
                  </p>
                )}
              </>
            ) : (
              <p className="MetadollarShop__delivery">
                <Icon name={inteqMode ? 'box' : 'briefcase'} />
                {inteqMode
                  ? 'Особые заказы для следующей смены.'
                  : 'Заказы появятся в рюкзаке при следующем появлении на станции.'}
              </p>
            )}
          </div>
          <div className="MetadollarShop__toolbar">
            <label className="MetadollarShop__search">
              <Icon name="search" aria-hidden="true" />
              <input
                type="search"
                aria-label={searchLabel}
                placeholder={`${searchLabel}…`}
                value={query}
                onChange={(event) => updateQuery(event.target.value)} />
            </label>
            <span className="MetadollarShop__count">
              {search ? `Найдено: ${results.length} из ${catalog.length}` : `${countLabel}: ${catalog.length}`}
            </span>
          </div>
        </header>
        <Section
          className="MetadollarShop__results"
          fill
          fitted
          scrollable
          scrollableRef={resultsRef}
          inert={showLeaderboard}>
          {results.length > 0 ? (
            <div className="MetadollarShop__grid">
              {results.map((entry) => (
                <ShopCard
                  key={entry.id}
                  entry={entry}
                  balance={balance}
                  onlinePlayers={onlinePlayers}
                  purchaseBlock={aspectsSelected && aspectPurchaseBlock}
                  inteqMode={inteqMode}
                  fallbackIcon={aspectsSelected ? 'sliders-h' : 'box-open'}
                  onBuy={() => act(aspectsSelected ? 'buy_aspect' : 'buy', { id: entry.id })} />
              ))}
            </div>
          ) : (
            <div className="MetadollarShop__empty">
              {search ? 'Ничего не найдено. Попробуйте другой запрос.' : emptyMessage}
            </div>
          )}
        </Section>
        {showLeaderboard && (
          <Modal
            className="MetadollarShop__leaderboard"
            role="dialog"
            aria-modal="true"
            aria-label="Топ-5 по метадолларам"
            onKeyDown={(event) => {
              if (event.key === KEY_TAB) {
                // «Закрыть» — единственная кнопка диалога.
                event.preventDefault();
                event.stopPropagation();
              } else if (event.key === KEY_ESCAPE) {
                event.preventDefault();
                event.stopPropagation();
                setShowLeaderboard(false);
              }
            }}>
            <h2><Icon name="trophy" /> Топ-5 по метадолларам</h2>
            {leaderboard.length > 0 ? (
              <ol>
                {leaderboard.map((entry) => (
                  <li key={entry.name}>
                    <span>{entry.name}</span>
                    <strong>{formatAmount(entry.amount)}</strong>
                  </li>
                ))}
              </ol>
            ) : <p>Пока нет данных.</p>}
            <Button ref={closeLeaderboardRef} role="button" onClick={() => setShowLeaderboard(false)}>
              Закрыть
            </Button>
          </Modal>
        )}
      </Window.Content>
    </Window>
  );
};
