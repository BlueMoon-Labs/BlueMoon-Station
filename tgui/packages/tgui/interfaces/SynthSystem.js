import { toFixed } from 'common/math';
import { useEffect, useId, useState } from 'react';

import { useBackend } from '../backend';
import { Icon, NumberInput } from '../components';
import { RADIO_CHANNELS } from '../constants';
import { Window } from '../layouts';

/**
 * Системный монитор синтетика.
 * Графики GPU/RAM/CPU декоративные, INTERNET зависит от состояния NTNet.
 */
const METRICS = [
  { key: 'gpu', label: 'GPU', color: '#4cc9f0', base: 37 },
  { key: 'ram', label: 'RAM', color: '#b892ff', base: 64 },
  { key: 'internet', label: 'INTERNET', color: '#43d9a3', base: 29 },
  { key: 'cpu', label: 'CPU', color: '#ffb347', base: 51 },
];

const TABS = [
  { id: 'performance', label: 'Производительность' },
  { id: 'apps', label: 'Приложения' },
  { id: 'radio', label: 'Управление радиочастотой' },
];

const HISTORY_LENGTH = 40;
const SYNTH_STORAGE_GB = 256;

const clamp = (value, min, max) => Math.min(max, Math.max(min, value));

const makeHistory = base =>
  Array.from({ length: HISTORY_LENGTH }, (_, index) =>
    clamp(base + Math.sin(index / 3.5) * 13 + (Math.random() - 0.5) * 18, 4, 96)
  );

const nextValue = (last, base) =>
  clamp(last + (base - last) * 0.2 + (Math.random() - 0.5) * 24, 4, 96);

const PROCESS_ROWS = [
  { name: 'synth_core.sys', description: 'Ядро нейросети', metric: 'cpu' },
  { name: 'memory_alloc', description: 'Аллокация памяти', metric: 'ram' },
  { name: 'render_pipe', description: 'Графический конвейер', metric: 'gpu' },
  { name: 'net_link', description: 'Сетевой интерфейс', metric: 'internet' },
];

/** Небольшой SVG-график в стиле диспетчера задач. */
const MetricGraph = props => {
  const { label, color, values } = props;
  const width = 200;
  const height = 68;
  const rawId = useId();
  const gradientId = `sm-gradient-${rawId.replace(/[^a-zA-Z0-9]/g, '')}`;
  const points = values
    .map(
      (value, index) =>
        `${(index / (values.length - 1)) * width},${height - (value / 100) * height}`
    )
    .join(' ');
  const area = `0,${height} ${points} ${width},${height}`;
  const current = Math.round(values[values.length - 1]);

  return (
    <div className="sm-graph" style={{ '--sm-accent': color }}>
      <div className="sm-graph__head">
        <span className="sm-graph__label">{label}</span>
        <span className="sm-graph__value">{current}%</span>
      </div>
      <svg
        className="sm-graph__svg"
        viewBox={`0 0 ${width} ${height}`}
        preserveAspectRatio="none"
        aria-hidden="true">
        <defs>
          <linearGradient id={gradientId} x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor={color} stopOpacity="0.38" />
            <stop offset="100%" stopColor={color} stopOpacity="0.02" />
          </linearGradient>
        </defs>
        {[0.25, 0.5, 0.75].map(fraction => (
          <line
            key={fraction}
            x1="0"
            x2={width}
            y1={height * fraction}
            y2={height * fraction}
            stroke="rgba(255, 255, 255, 0.06)"
            strokeWidth="1"
          />
        ))}
        <polygon points={area} fill={`url(#${gradientId})`} />
        <polyline
          points={points}
          fill="none"
          stroke={color}
          strokeWidth="1.5"
          vectorEffect="non-scaling-stroke"
        />
      </svg>
      <div className="sm-graph__foot">
        <span>0</span>
        <span>60 с</span>
        <span>100%</span>
      </div>
    </div>
  );
};

/** Вкладка «Магазин приложений» - аналог NT Software Hub из ПДА. */
const AppsPanel = props => {
  const { act, data } = props;
  const {
    ntnet_connected,
    radio_present,
    radio_message,
    disk_size,
    disk_used,
    disk_free,
    download_error,
    downloading,
    downloadname,
    downloadfilename,
    downloadsize,
    downloadcompletion,
    categories = [],
    programs = [],
    installed_apps = [],
  } = data;
  const connected = !!ntnet_connected;
  const allCategories = ['All'].concat(categories);
  const [category, setCategory] = useState(allCategories[0]);
  const visiblePrograms = programs.filter(
    program => category === allCategories[0] || program.category === category
  );
  const total = Number(disk_size) || SYNTH_STORAGE_GB;
  const used = Math.max(0, Number(disk_used) || 0);
  const free = Math.max(
    0,
    Math.min(total, Number(disk_free === undefined ? total - used : disk_free) || 0)
  );
  const usedPercent = total > 0 ? clamp((used / total) * 100, 0, 100) : 0;
  const downloadPercent =
    downloadsize > 0 ? clamp((downloadcompletion / downloadsize) * 100, 0, 100) : 0;

  return (
    <div className="sm-apps">
      <div className="sm-storage">
        <div className="sm-storage__head">
          <span>ВНУТРЕННЯЯ ПАМЯТЬ</span>
          <span className="sm-mono">
            Использовано: {toFixed(used, 0)} ГБ · Свободно: {toFixed(free, 0)} ГБ из{' '}
            {toFixed(total, 0)} ГБ
          </span>
        </div>
        <div className="sm-bar">
          <div className="sm-bar__fill" style={{ width: `${toFixed(usedPercent, 1)}%` }} />
        </div>
      </div>

      {!connected && (
        <div className="sm-notice sm-notice--bad">
          <Icon name="wifi" mr={1} />
          Нет подключения к NTNet. Установка приложений недоступна.
          {!radio_present && !!radio_message && <span> Причина: {radio_message}</span>}
        </div>
      )}
      {!!download_error && (
        <div className="sm-notice sm-notice--warn">
          <span>{download_error}</span>
          <button type="button" className="sm-link" onClick={() => act('app_clear_error')}>
            Закрыть
          </button>
        </div>
      )}
      {!!downloading && (
        <div className="sm-download">
          <div className="sm-download__info">
            <Icon name="download" mr={1} />
            Загрузка: {downloadname}
            <span className="sm-mono">
              {toFixed(downloadcompletion, 1)} / {downloadsize} ГБ
            </span>
          </div>
          <div className="sm-bar sm-bar--thin">
            <div className="sm-bar__fill" style={{ width: `${toFixed(downloadPercent, 0)}%` }} />
          </div>
          <button type="button" className="sm-link" onClick={() => act('app_cancel')}>
            Отменить
          </button>
        </div>
      )}

      <div className="sm-apps__body">
        <div className="sm-cats">
          {allCategories.map(item => (
            <button
              type="button"
              key={item}
              className={`sm-cat ${item === category ? 'sm-cat--active' : ''}`}
              onClick={() => setCategory(item)}>
              {item === 'All' ? 'Все приложения' : item}
            </button>
          ))}
        </div>
        <div className="sm-apps__list">
          {visiblePrograms.length === 0 && (
            <div className="sm-empty">В этой категории приложений нет.</div>
          )}
          {visiblePrograms.map(program => {
            const installed =
              program.installed || (downloading && program.filename === downloadfilename);
            const noSpace = program.size > free;
            return (
              <div className="sm-app" key={program.filename}>
                <div className="sm-app__icon">
                  <Icon name={program.icon || 'cube'} />
                </div>
                <div className="sm-app__info">
                  <div className="sm-app__name">{program.filedesc}</div>
                  <div className="sm-app__desc">{program.fileinfo}</div>
                </div>
                <div className="sm-app__size">{program.size} ГБ</div>
                <button
                  type="button"
                  className={`sm-btn ${installed ? 'sm-btn--good' : ''}`}
                  disabled={installed || !connected || downloading || noSpace}
                  onClick={() => act('app_download', { filename: program.filename })}>
                  {installed
                    ? 'Установлено'
                    : !connected
                      ? 'Нет сети'
                      : noSpace
                        ? 'Мало места'
                        : 'Установить'}
                </button>
              </div>
            );
          })}
        </div>
      </div>

      <div className="sm-installed">
        <div className="sm-panel__head">
          ЗАГРУЖЕННЫЕ ПРИЛОЖЕНИЯ ({installed_apps.length})
        </div>
        {installed_apps.length === 0 ? (
          <div className="sm-empty">Приложения не установлены.</div>
        ) : (
          installed_apps.map(app => (
            <div className="sm-installed__row" key={app.filename}>
              <Icon name={app.icon || 'cube'} mr={1} />
              <span className="sm-installed__name">{app.filedesc}</span>
              <span className="sm-mono">{app.size} ГБ</span>
              <button
                type="button"
                className="sm-btn sm-btn--good"
                onClick={() => act('app_run', { filename: app.filename })}>
                Открыть
              </button>
              <button
                type="button"
                className="sm-btn sm-btn--bad"
                onClick={() => act('app_uninstall', { filename: app.filename })}>
                Удалить
              </button>
            </div>
          ))
        )}
      </div>
    </div>
  );
};

/** Вкладка «Управление радиочастотой» - встроенная гарнитура синтетика. */
const RadioPanel = props => {
  const { act, data } = props;
  const {
    radio_present,
    radio_status,
    radio_message,
    on,
    frequency,
    minFrequency,
    maxFrequency,
    freqlock,
    listening,
    broadcasting,
    command,
    useCommand,
    subspace,
    jammed,
    channels = {},
    keys = [],
  } = data;
  const tunedChannel = RADIO_CHANNELS.find(channel => channel.freq === frequency);
  const channelNames = Object.keys(channels);

  const hasRadio =
    !!radio_present || frequency !== undefined || (keys && keys.length > 0);

  if (!hasRadio) {
    return (
      <div className="sm-notice sm-notice--bad">
        {radio_message || 'Встроенная гарнитура не установлена.'}
      </div>
    );
  }

  return (
    <div className="sm-radio">
      <div className="sm-radio__left">
        <div className="sm-panel__head">УПРАВЛЕНИЕ ГАРНИТУРОЙ</div>
        {radio_status === 'damaged' && (
          <div className="sm-notice sm-notice--warn">{radio_message}</div>
        )}
        <div className="sm-radio__row">
          <span className="sm-radio__label">ПИТАНИЕ</span>
          <button
            type="button"
            className={`sm-toggle ${on ? 'sm-toggle--on' : ''}`}
            onClick={() => act('radio_power')}>
            {on ? 'ВКЛ' : 'ВЫКЛ'}
          </button>
        </div>
        <div className="sm-radio__row">
          <span className="sm-radio__label">ЧАСТОТА</span>
          {freqlock ? (
            <span className="sm-mono">{toFixed(frequency / 10, 1)} кГц</span>
          ) : (
            <NumberInput
              animate
              unit="кГц"
              step={0.2}
              stepPixelSize={10}
              minValue={minFrequency / 10}
              maxValue={maxFrequency / 10}
              value={frequency / 10}
              format={value => toFixed(value, 1)}
              onDrag={(event, value) => act('frequency', { adjust: value - frequency / 10 })}
            />
          )}
          {!!tunedChannel && (
            <span className="sm-radio__channel" style={{ color: tunedChannel.color }}>
              [{tunedChannel.name}]
            </span>
          )}
        </div>
        <div className="sm-radio__row">
          <span className="sm-radio__label">ПРИЁМ</span>
          <button
            type="button"
            className={`sm-toggle ${listening ? 'sm-toggle--on' : ''}`}
            onClick={() => act('listen')}>
            {listening ? 'ВКЛ' : 'ВЫКЛ'}
          </button>
          <span className="sm-radio__label">ПЕРЕДАЧА</span>
          <button
            type="button"
            className={`sm-toggle ${broadcasting ? 'sm-toggle--on' : ''}`}
            onClick={() => act('broadcast')}>
            {broadcasting ? 'ВКЛ' : 'ВЫКЛ'}
          </button>
        </div>
        {!!command && (
          <div className="sm-radio__row">
            <span className="sm-radio__label">ГРОМКОГОВОРИТЕЛЬ</span>
            <button
              type="button"
              className={`sm-toggle ${useCommand ? 'sm-toggle--on' : ''}`}
              onClick={() => act('command')}>
              {useCommand ? 'ВКЛ' : 'ВЫКЛ'}
            </button>
            <span className="sm-radio__hint sm-radio__hint--inline">
              Речь передаётся жирным шрифтом и на всю станцию.
            </span>
          </div>
        )}
        {!!jammed && (
          <div className="sm-notice sm-notice--bad">Радио заглушено - есть помехи.</div>
        )}
        {!!subspace && (
          <div className="sm-radio__channels">
            <div className="sm-panel__head">КАНАЛЫ СВЯЗИ</div>
            {channelNames.length === 0 && (
              <div className="sm-empty">Ключи шифрования не установлены.</div>
            )}
            {channelNames.map(channel => (
              <button
                type="button"
                key={channel}
                className={`sm-channel ${channels[channel] ? 'sm-channel--on' : ''}`}
                onClick={() => act('channel', { channel: channel })}>
                {channels[channel] ? '■' : '□'} {channel}
              </button>
            ))}
          </div>
        )}
      </div>
      <div className="sm-radio__right">
        <div className="sm-panel__head">КЛЮЧИ ШИФРОВАНИЯ ({keys.length})</div>
        {keys.length === 0 && (
          <div className="sm-empty">Ключи шифрования не установлены.</div>
        )}
        {keys.map((key, index) => (
          <div className="sm-key" key={index}>
            {!!key.icon && (
              <img className="sm-key__icon" src={`data:image/png;base64,${key.icon}`} alt="" />
            )}
            <div className="sm-key__info">
              <div className="sm-key__name">{key.name}</div>
              <div className="sm-key__tokens">{key.tokens || 'Нет доступных частот'}</div>
              <div className="sm-key__desc">{key.desc}</div>
            </div>
          </div>
        ))}
        <div className="sm-radio__hint">
          Токены в скобках - сокращения каналов для связи: <b>:u</b> - снабжение,{' '}
          <b>:c</b> - командование, <b>:s</b> - охрана.
        </div>
      </div>
    </div>
  );
};

export const SynthSystem = props => {
  const { act, data } = useBackend();
  const { name, species, station_time, online, ntnet_connected } = data;
  const connected = !!ntnet_connected;
  const [tab, setTab] = useState('performance');
  const [graphs, setGraphs] = useState(() => {
    const initial = {};
    for (const metric of METRICS) {
      initial[metric.key] = makeHistory(metric.base);
    }
    return initial;
  });

  useEffect(() => {
    if (!connected) {
      setGraphs(previous => ({
        ...previous,
        internet: Array(HISTORY_LENGTH).fill(0),
      }));
    }
  }, [connected]);

  useEffect(() => {
    const timer = setInterval(() => {
      setGraphs(previous => {
        const updated = {};
        for (const metric of METRICS) {
          const history = previous[metric.key];
          const offline = metric.key === 'internet' && !connected;
          updated[metric.key] = [
            ...history.slice(1),
            offline ? 0 : nextValue(history[history.length - 1], metric.base),
          ];
        }
        return updated;
      });
    }, 900);
    return () => clearInterval(timer);
  }, [connected]);

  return (
    <Window
      width={940}
      height={560}
      title="Монитор ресурсов"
      theme="ntos_darkmode">
      <Window.Content fitted className="sm-content">
        <div className="sm-root">
          <div className="sm-topbar">
            <div className="sm-brand">
              <span className="sm-brand__mark">▣</span>
              МОНИТОР РЕСУРСОВ
              <span className="sm-brand__sub">/ СИНТЕТИК</span>
            </div>
            <div className="sm-tabs">
              {TABS.map(item => (
                <button
                  type="button"
                  key={item.id}
                  className={`sm-tab ${tab === item.id ? 'sm-tab--active' : ''}`}
                  onClick={() => setTab(item.id)}>
                  {item.label}
                </button>
              ))}
            </div>
            <div className={`sm-status ${online ? 'sm-status--on' : 'sm-status--off'}`}>
              <span className="sm-status__dot" />
              {online ? 'ОНЛАЙН' : 'ОТКЛЮЧЁН'}
            </div>
          </div>

          <div className="sm-summary">
            <div className="sm-summary__cell">
              <span className="sm-summary__key">ОБЪЕКТ</span>
              <span className="sm-summary__val">{name}</span>
            </div>
            <div className="sm-summary__cell">
              <span className="sm-summary__key">МОДЕЛЬ</span>
              <span className="sm-summary__val">{species}</span>
            </div>
            <div className="sm-summary__cell">
              <span className="sm-summary__key">ВРЕМЯ СТАНЦИИ</span>
              <span className="sm-summary__val sm-summary__val--mono">{station_time}</span>
            </div>
          </div>

          <div className="sm-body">
            {tab === 'performance' && (
              <div className="sm-perf">
                <div className="sm-graphs">
                  {METRICS.map(metric => (
                    <MetricGraph
                      key={metric.key}
                      label={metric.label}
                      color={
                        metric.key === 'internet' && !connected ? '#ff6b6b' : metric.color
                      }
                      values={graphs[metric.key]}
                    />
                  ))}
                </div>
                <div className="sm-lower">
                  <div className="sm-panel">
                    <div className="sm-panel__head">ПРОЦЕССЫ</div>
                    <div className="sm-table">
                      <div className="sm-table__row sm-table__row--head">
                        <span>ПРОЦЕСС</span>
                        <span>НАГРУЗКА</span>
                      </div>
                      {PROCESS_ROWS.map(process => {
                        const values = graphs[process.metric];
                        const metric = METRICS.find(item => item.key === process.metric);
                        return (
                          <div className="sm-table__row" key={process.name}>
                            <span className="sm-table__process">
                              <span
                                className="sm-table__bullet"
                                style={{
                                  background:
                                    process.metric === 'internet' && !connected
                                      ? '#ff6b6b'
                                      : metric.color,
                                }}
                              />
                              <span className="sm-table__name">{process.name}</span>
                              <span className="sm-table__desc">{process.description}</span>
                            </span>
                            <span className="sm-table__value">
                              {Math.round(values[values.length - 1])}%
                            </span>
                          </div>
                        );
                      })}
                    </div>
                  </div>
                  <div className="sm-panel">
                    <div className="sm-panel__head">СВОДКА СИСТЕМЫ</div>
                    <div className="sm-fact">
                      <span>ЯДРО</span>
                      <span className="sm-fact__ok">СТАБИЛЬНО</span>
                    </div>
                    <div className="sm-fact">
                      <span>ПАМЯТЬ</span>
                      <span className="sm-fact__ok">ВЫДЕЛЕНА</span>
                    </div>
                    <div className="sm-fact">
                      <span>СЕТЬ NTNET</span>
                      <span className={connected ? 'sm-fact__ok' : 'sm-fact__bad'}>
                        {connected ? 'ПОДКЛЮЧЕНО' : 'НЕТ СОЕДИНЕНИЯ'}
                      </span>
                    </div>
                    <div className="sm-fact">
                      <span>ДИРЕКТИВЫ</span>
                      <span className="sm-fact__ok">В НОРМЕ</span>
                    </div>
                  </div>
                </div>
              </div>
            )}
            {tab === 'apps' && <AppsPanel act={act} data={data} />}
            {tab === 'radio' && <RadioPanel act={act} data={data} />}
          </div>
        </div>

        <style>{`
          .sm-content {
            background: #0b0f14 !important;
          }
          .sm-root {
            height: 100%;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            background: radial-gradient(circle at 15% -20%, #172433 0%, #0b0f14 60%);
            color: #d8e2ee;
            font-family: "Segoe UI", Tahoma, sans-serif;
            font-size: 12px;
          }
          .sm-topbar {
            display: flex;
            align-items: center;
            gap: 12px;
            height: 46px;
            min-height: 46px;
            padding: 0 16px;
            background: #111820;
            border-bottom: 1px solid #243040;
            box-shadow: inset 0 2px 0 #4cc9f0;
          }
          .sm-brand {
            font-size: 14px;
            font-weight: 700;
            letter-spacing: 1.5px;
            color: #eaf3ff;
            white-space: nowrap;
          }
          .sm-brand__mark {
            color: #4cc9f0;
            margin-right: 8px;
          }
          .sm-brand__sub {
            color: #6f8499;
            font-size: 11px;
            font-weight: 400;
            letter-spacing: 1px;
            margin-left: 6px;
          }
          .sm-tabs {
            display: flex;
            align-items: stretch;
            gap: 2px;
            height: 100%;
            flex: 1;
            min-width: 0;
          }
          .sm-tab {
            display: flex;
            align-items: center;
            padding: 0 10px;
            color: #8fa3b8;
            background: transparent;
            border: none;
            border-bottom: 2px solid transparent;
            font-family: inherit;
            font-size: 12px;
            cursor: pointer;
            white-space: nowrap;
          }
          .sm-tab:hover { color: #eaf3ff; background: rgba(255, 255, 255, 0.03); }
          .sm-tab--active {
            color: #eaf3ff;
            border-bottom-color: #4cc9f0;
            background: rgba(76, 201, 240, 0.07);
          }
          .sm-status {
            display: flex;
            align-items: center;
            gap: 7px;
            font-size: 10px;
            letter-spacing: 1px;
            white-space: nowrap;
          }
          .sm-status__dot {
            width: 7px;
            height: 7px;
            border-radius: 50%;
            background: currentColor;
            box-shadow: 0 0 8px currentColor;
          }
          .sm-status--on { color: #43d9a3; }
          .sm-status--off { color: #ff6b6b; }
          .sm-summary {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            border-bottom: 1px solid #243040;
            background: #0e141b;
          }
          .sm-summary__cell {
            display: flex;
            flex-direction: column;
            gap: 4px;
            padding: 10px 14px;
            border-right: 1px solid #1e2a36;
            min-width: 0;
          }
          .sm-summary__cell:last-child { border-right: none; }
          .sm-summary__key {
            color: #6f8499;
            font-size: 9px;
            letter-spacing: 1.2px;
          }
          .sm-summary__val {
            color: #eaf3ff;
            font-size: 14px;
            font-weight: 600;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
          }
          .sm-mono { font-family: Consolas, "Courier New", monospace; }
          .sm-summary__val--mono { color: #4cc9f0; }
          .sm-body {
            flex: 1;
            min-height: 0;
            display: flex;
            flex-direction: column;
            overflow: hidden;
          }
          .sm-perf {
            display: flex;
            flex-direction: column;
            flex: 1;
            min-height: 0;
          }
          .sm-graphs {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 10px;
            padding: 14px;
            flex: 1;
            min-height: 0;
          }
          .sm-graph {
            display: flex;
            flex-direction: column;
            min-width: 0;
            padding: 10px 12px 8px;
            background: #121a24;
            border: 1px solid #243040;
            border-radius: 3px;
            box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.03);
          }
          .sm-graph__head {
            display: flex;
            align-items: baseline;
            justify-content: space-between;
            margin-bottom: 8px;
          }
          .sm-graph__label {
            color: #8fa3b8;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 1.4px;
          }
          .sm-graph__value {
            color: var(--sm-accent);
            font-family: Consolas, "Courier New", monospace;
            font-size: 22px;
            font-weight: 700;
            line-height: 1;
            text-shadow: 0 0 12px var(--sm-accent);
          }
          .sm-graph__svg {
            width: 100%;
            flex: 1;
            min-height: 0;
            background: linear-gradient(180deg, rgba(255, 255, 255, 0.015), transparent);
            border-bottom: 1px solid #1e2a36;
          }
          .sm-graph__foot {
            display: flex;
            justify-content: space-between;
            padding-top: 4px;
            color: #5c7085;
            font-size: 9px;
            font-family: Consolas, "Courier New", monospace;
          }
          .sm-lower {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px;
            padding: 0 14px 14px;
            min-height: 150px;
          }
          .sm-panel {
            background: #121a24;
            border: 1px solid #243040;
            border-radius: 3px;
            overflow: hidden;
          }
          .sm-panel__head {
            padding: 8px 12px;
            background: #161f2a;
            border-bottom: 1px solid #243040;
            color: #8fa3b8;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 1.4px;
          }
          .sm-table__row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            padding: 7px 12px;
            border-bottom: 1px solid #1b2530;
          }
          .sm-table__row:last-child { border-bottom: none; }
          .sm-table__row--head {
            padding-top: 5px;
            padding-bottom: 5px;
            color: #5c7085;
            font-size: 9px;
            letter-spacing: 1px;
          }
          .sm-table__process {
            display: flex;
            align-items: center;
            gap: 8px;
            min-width: 0;
          }
          .sm-table__bullet {
            width: 6px;
            height: 6px;
            border-radius: 50%;
            flex-shrink: 0;
          }
          .sm-table__name {
            font-family: Consolas, "Courier New", monospace;
            white-space: nowrap;
          }
          .sm-table__desc {
            color: #5c7085;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
          }
          .sm-table__value {
            font-family: Consolas, "Courier New", monospace;
            flex-shrink: 0;
          }
          .sm-fact {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 7px 12px;
            border-bottom: 1px solid #1b2530;
            color: #8fa3b8;
            font-size: 10px;
            letter-spacing: 1px;
          }
          .sm-fact:last-child { border-bottom: none; }
          .sm-fact__ok {
            color: #43d9a3;
            font-family: Consolas, "Courier New", monospace;
          }
          .sm-fact__bad {
            color: #ff6b6b;
            font-family: Consolas, "Courier New", monospace;
          }
          .sm-apps, .sm-radio {
            display: flex;
            flex-direction: column;
            flex: 1;
            min-height: 0;
            gap: 10px;
            padding: 12px 14px 14px;
            overflow: auto;
          }
          .sm-storage {
            padding: 10px 12px;
            background: #121a24;
            border: 1px solid #243040;
            border-radius: 3px;
          }
          .sm-storage__head {
            display: flex;
            justify-content: space-between;
            color: #8fa3b8;
            font-size: 10px;
            letter-spacing: 1px;
            margin-bottom: 8px;
          }
          .sm-bar {
            height: 12px;
            background: #0b1118;
            border: 1px solid #243040;
            overflow: hidden;
          }
          .sm-bar--thin { height: 8px; }
          .sm-bar__fill {
            height: 100%;
            background: linear-gradient(90deg, #2a7f9e, #4cc9f0);
            transition: width 500ms ease-out;
          }
          .sm-notice {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            padding: 8px 12px;
            border: 1px solid #5a4a2a;
            background: #241e12;
            color: #ffb347;
            font-size: 11px;
          }
          .sm-notice--bad {
            border-color: #5a2b2b;
            background: #241313;
            color: #ff8f8f;
          }
          .sm-notice--warn { color: #ffb347; }
          .sm-link {
            background: none;
            border: none;
            color: #4cc9f0;
            font-family: inherit;
            font-size: 11px;
            cursor: pointer;
            text-decoration: underline;
          }
          .sm-download {
            padding: 10px 12px;
            background: #121a24;
            border: 1px solid #4cc9f0;
            border-radius: 3px;
          }
          .sm-download__info {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 8px;
          }
          .sm-download__info .sm-mono { margin-left: auto; color: #4cc9f0; }
          .sm-apps__body {
            display: flex;
            gap: 10px;
            min-height: 180px;
            flex: 1;
          }
          .sm-cats {
            display: flex;
            flex-direction: column;
            width: 150px;
            flex-shrink: 0;
            background: #121a24;
            border: 1px solid #243040;
            overflow: auto;
          }
          .sm-cat {
            padding: 8px 10px;
            text-align: left;
            color: #8fa3b8;
            background: transparent;
            border: none;
            border-bottom: 1px solid #1e2a36;
            border-left: 2px solid transparent;
            font-family: inherit;
            font-size: 11px;
            cursor: pointer;
          }
          .sm-cat:hover { background: rgba(255, 255, 255, 0.03); color: #eaf3ff; }
          .sm-cat--active {
            color: #eaf3ff;
            border-left-color: #4cc9f0;
            background: rgba(76, 201, 240, 0.08);
          }
          .sm-apps__list {
            flex: 1;
            min-width: 0;
            background: #121a24;
            border: 1px solid #243040;
            overflow: auto;
          }
          .sm-app {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 8px 10px;
            border-bottom: 1px solid #1e2a36;
          }
          .sm-app:last-child { border-bottom: none; }
          .sm-app__icon {
            width: 26px;
            text-align: center;
            color: #4cc9f0;
            font-size: 16px;
            flex-shrink: 0;
          }
          .sm-app__info { flex: 1; min-width: 0; }
          .sm-app__name { color: #eaf3ff; font-weight: 600; }
          .sm-app__desc {
            color: #6f8499;
            font-size: 10px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
          }
          .sm-app__size { color: #8fa3b8; font-family: Consolas, monospace; flex-shrink: 0; }
          .sm-btn {
            padding: 5px 10px;
            min-width: 92px;
            background: #1b2b38;
            border: 1px solid #35516a;
            color: #4cc9f0;
            font-family: inherit;
            font-size: 11px;
            cursor: pointer;
          }
          .sm-btn:hover:not(:disabled) { background: #26435a; }
          .sm-btn:disabled { opacity: 0.5; cursor: default; }
          .sm-btn--good { color: #43d9a3; border-color: #2c5a48; }
          .sm-btn--bad { color: #ff8f8f; border-color: #5a2b2b; min-width: 70px; }
          .sm-installed {
            background: #121a24;
            border: 1px solid #243040;
          }
          .sm-installed__row {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 7px 12px;
            border-bottom: 1px solid #1e2a36;
          }
          .sm-installed__row:last-child { border-bottom: none; }
          .sm-installed__name { flex: 1; color: #d8e2ee; }
          .sm-empty { padding: 14px; color: #6f8499; font-style: italic; }
          .sm-radio { flex-direction: row; }
          .sm-radio__left, .sm-radio__right {
            background: #121a24;
            border: 1px solid #243040;
            min-width: 0;
          }
          .sm-radio__left { flex: 1; }
          .sm-radio__right { width: 45%; }
          .sm-radio__row {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 10px 12px;
            border-bottom: 1px solid #1e2a36;
          }
          .sm-radio__label { color: #6f8499; font-size: 10px; letter-spacing: 1px; }
          .sm-radio__channel { font-family: Consolas, monospace; font-weight: 700; }
          .sm-toggle {
            padding: 4px 14px;
            min-width: 54px;
            color: #ff8f8f;
            background: #241313;
            border: 1px solid #5a2b2b;
            font-family: Consolas, monospace;
            font-size: 11px;
            cursor: pointer;
          }
          .sm-toggle--on {
            color: #43d9a3;
            background: #12241c;
            border-color: #2c5a48;
          }
          .sm-radio__channels { margin-top: 10px; }
          .sm-channel {
            display: inline-block;
            margin: 4px;
            padding: 4px 8px;
            color: #6f8499;
            background: #0e141b;
            border: 1px solid #243040;
            font-family: Consolas, monospace;
            font-size: 11px;
            cursor: pointer;
          }
          .sm-channel--on { color: #4cc9f0; border-color: #35516a; }
          .sm-key {
            display: flex;
            gap: 10px;
            padding: 10px 12px;
            border-bottom: 1px solid #1e2a36;
          }
          .sm-key__icon {
            width: 32px;
            height: 32px;
            object-fit: contain;
            image-rendering: pixelated;
            flex-shrink: 0;
          }
          .sm-key__info { min-width: 0; }
          .sm-key__name { color: #eaf3ff; font-weight: 600; }
          .sm-key__tokens {
            margin-top: 3px;
            color: #ffb347;
            font-family: Consolas, monospace;
            font-size: 11px;
          }
          .sm-key__desc { margin-top: 3px; color: #6f8499; font-size: 10px; }
          .sm-radio__hint {
            padding: 10px 12px;
            color: #5c7085;
            font-size: 10px;
          }
          .sm-radio__hint b { color: #4cc9f0; }
          .sm-radio__hint--inline { padding: 0; flex: 1; }
        `}
        </style>
      </Window.Content>
    </Window>
  );
};
