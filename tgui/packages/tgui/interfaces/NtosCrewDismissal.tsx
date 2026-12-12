// BLUEMOON ADD - интерфейс приложения "Увольнение экипажа" (модульные консоли).
import { ReactNode, useMemo, useState } from 'react';

import { useBackend } from '../backend';
import {
  Box,
  Button,
  Icon,
  Input,
  NoticeBox,
  Section,
  Stack,
  TextArea,
} from '../components';
import { NtosWindow } from '../layouts';

type CardSummary = { name: string; job: string } | null;

type CrewEntry = {
  name: string;
  first: string;
  last: string;
  rank: string;
  real_rank: string;
  species: string;
  head: boolean;
};

type DismissalRecord = {
  serial: string;
  issuer_name: string;
  issuer_title: string;
  issuer_stamp: string;
  employee_name: string;
  employee_job: string;
  employee_race: string;
  reason: string;
  articles: string;
  nrp_points: string;
  approver_name: string;
  command_count: number;
  required_stamps: number;
  state: string;
  approved: boolean;
  ban_id: number;
};

type PaperStamp = { id: string; name: string; by?: string };

type PaperCheck = {
  checked: boolean;
  approved: boolean;
  serial_found: boolean;
  command_count?: number;
  required_stamps?: number;
  stamps: PaperStamp[];
  errors: string[];
} | null;

type Data = {
  authorized: boolean;
  issuer: {
    name: string;
    title: string;
    stamp: string;
    can_dismiss_heads: boolean;
  } | null;
  card_primary: CardSummary;
  card_secondary: CardSummary;
  crew: CrewEntry[];
  has_scanner: boolean;
  has_printer: boolean;
  paper_loaded: boolean;
  paper_name: string | null;
  record: DismissalRecord | null;
  paper_check: PaperCheck;
  error: string | null;
  notice: string | null;
};

const ACCENT = '#e8b04b';
const ACCENT_SOFT = 'rgba(232, 176, 75, 0.16)';
const PANEL_BORDER = '1px solid rgba(255, 255, 255, 0.10)';
const MUTED = 'rgba(220, 228, 240, 0.55)';

const STEPS = ['Данные', 'Бланк', 'Проверка', 'Карта'];

const Chip = (props: {
  icon: string;
  text: string;
  ok?: boolean;
  warn?: boolean;
}) => {
  const { icon, text, ok, warn } = props;
  const color = ok ? '#7ed9a0' : warn ? '#e8b04b' : '#e07a7a';
  return (
    <Box
      style={{
        display: 'inline-flex',
        alignItems: 'center',
        gap: '5px',
        padding: '3px 7px',
        border: `1px solid ${color}55`,
        borderRadius: '3px',
        background: `${color}14`,
        fontSize: '10px',
        color,
      }}>
      <Icon name={icon} />
      {text}
    </Box>
  );
};

const HeroHeader = (props: {
  issuer: Data['issuer'];
  authorized: boolean;
}) => {
  const { issuer, authorized } = props;
  return (
    <Box
      mb={1}
      style={{
        background:
          'linear-gradient(135deg, rgba(30, 58, 95, 0.75), rgba(12, 20, 34, 0.9))',
        border: '1px solid rgba(120, 170, 255, 0.28)',
        borderRadius: '6px',
        padding: '12px 14px',
      }}>
      <Stack align="center">
        <Stack.Item>
          <Box
            style={{
              width: '46px',
              height: '46px',
              borderRadius: '50%',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              background: ACCENT_SOFT,
              border: `1px solid ${ACCENT}99`,
            }}>
            <Icon name="user-slash" size={2} color={ACCENT} />
          </Box>
        </Stack.Item>
        <Stack.Item grow>
          <Box
            bold
            style={{
              fontSize: '18px',
              letterSpacing: '1.5px',
              color: '#f2d27a',
            }}>
            УВОЛЬНЕНИЕ ЭКИПАЖА
          </Box>
          <Box style={{ fontSize: '11px', color: '#9db4d0' }}>
            Nanotrasen · Отдел кадров · Кадровый терминал
          </Box>
        </Stack.Item>
        <Stack.Item>
          <Box
            style={{
              padding: '4px 9px',
              borderRadius: '3px',
              fontSize: '10px',
              fontWeight: 700,
              letterSpacing: '0.5px',
              border: `1px solid ${authorized ? '#7ed9a055' : '#e07a7a55'}`,
              background: authorized ? '#7ed9a014' : '#e07a7a14',
              color: authorized ? '#7ed9a0' : '#e07a7a',
            }}>
            <Icon
              name={authorized ? 'circle-check' : 'circle-xmark'}
              mr={0.5}
            />
            {issuer ? `${issuer.title} · ${issuer.name}` : 'НЕТ АВТОРИЗАЦИИ'}
          </Box>
        </Stack.Item>
      </Stack>
    </Box>
  );
};

const StepBar = (props: { current: number }) => {
  const { current } = props;
  return (
    <Stack align="center" mb={1}>
      {STEPS.map((title, index) => {
        const done = index < current;
        const active = index === current;
        const color = active ? '#f2d27a' : done ? '#7ed9a0' : MUTED;
        return (
          <Stack.Item key={title} grow>
            <Box style={{ display: 'flex', alignItems: 'center' }}>
              <Box
                style={{
                  width: '22px',
                  height: '22px',
                  borderRadius: '50%',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  fontSize: '11px',
                  fontWeight: 700,
                  color,
                  border: `1px solid ${color}`,
                  background: active ? ACCENT_SOFT : 'transparent',
                }}>
                {done ? <Icon name="check" /> : index + 1}
              </Box>
              <Box ml={0.75} fontSize="11px" bold color={color}>
                {title}
              </Box>
              {index < STEPS.length - 1 && (
                <Box
                  mx={1}
                  style={{
                    flexGrow: 1,
                    height: '1px',
                    background: done
                      ? 'rgba(126, 217, 160, 0.4)'
                      : 'rgba(255, 255, 255, 0.12)',
                  }}
                />
              )}
            </Box>
          </Stack.Item>
        );
      })}
    </Stack>
  );
};

const CardChip = (props: {
  card: CardSummary;
  slot: number;
  act: (action: string, params?: Record<string, unknown>) => void;
}) => {
  const { card, slot, act } = props;
  return (
    <Box
      style={{
        border: PANEL_BORDER,
        borderRadius: '4px',
        padding: '6px 8px',
        background: 'rgba(255, 255, 255, 0.03)',
      }}>
      <Stack align="center">
        <Stack.Item>
          <Icon
            name="id-card"
            color={card ? '#7fb2ff' : 'rgba(255,255,255,0.25)'}
          />
        </Stack.Item>
        <Stack.Item grow>
          <Box fontSize="11px" bold>
            {card ? card.name : 'Слот пуст'}
          </Box>
          <Box fontSize="10px" color={MUTED}>
            {card ? card.job : `ID-слот ${slot}`}
          </Box>
        </Stack.Item>
        {!!card && (
          <Stack.Item>
            <Button
              icon="eject"
              color="transparent"
              tooltip="Извлечь карту"
              onClick={() => act('eject_card', { slot })}
            />
          </Stack.Item>
        )}
      </Stack>
    </Box>
  );
};

const FieldLabel = (props: { children: ReactNode; hint?: string }) => (
  <Box mb={0.3}>
    <Box
      fontSize="10px"
      bold
      style={{
        textTransform: 'uppercase',
        letterSpacing: '0.6px',
        color: '#9db4d0',
      }}>
      {props.children}
    </Box>
    {!!props.hint && (
      <Box fontSize="10px" style={{ color: MUTED }}>
        {props.hint}
      </Box>
    )}
  </Box>
);

const DismissalForm = (props: {
  crew: CrewEntry[];
  hasPrinter: boolean;
  act: (action: string, params?: Record<string, unknown>) => void;
}) => {
  const { crew, hasPrinter, act } = props;
  const [search, setSearch] = useState('');
  const [selected, setSelected] = useState<string | null>(null);
  const [firstName, setFirstName] = useState('');
  const [lastName, setLastName] = useState('');
  const [race, setRace] = useState('');
  const [reason, setReason] = useState('');
  const [articles, setArticles] = useState('');
  const [nrpPoints, setNrpPoints] = useState('');

  const filtered = useMemo(() => {
    const needle = search.trim().toLowerCase();
    if (!needle) {
      return crew;
    }
    return crew.filter(
      (entry) =>
        entry.name.toLowerCase().includes(needle) ||
        entry.rank.toLowerCase().includes(needle) ||
        entry.species.toLowerCase().includes(needle),
    );
  }, [crew, search]);

  const selectCrew = (entry: CrewEntry) => {
    setSelected(entry.name);
    setFirstName(entry.first);
    setLastName(entry.last);
    setRace(entry.species);
  };

  const canPrint = hasPrinter && !!firstName && !!reason && !!selected;

  return (
    <Section
      title="Оформление увольнения"
      buttons={
        <Box fontSize="10px" color={MUTED}>
          <Icon name="shield-halved" mr={0.5} />
          Доступ: ГП · НТР · Капитан
        </Box>
      }>
      <Stack>
        <Stack.Item width="44%">
          <FieldLabel hint="Только сотрудники подведомственных отделов">
            Сотрудник
          </FieldLabel>
          <Input
            fluid
            mb={0.5}
            placeholder="Поиск по имени, должности или расе..."
            value={search}
            onInput={(e, value) => setSearch(value)}
          />
          <Box
            style={{
              maxHeight: '360px',
              overflowY: 'auto',
              paddingRight: '3px',
            }}>
            {filtered.length === 0 && (
              <Box
                p={1}
                fontSize="11px"
                textAlign="center"
                style={{ color: MUTED }}>
                Никого не найдено. Список строится по манифесту экипажа.
              </Box>
            )}
            {filtered.map((entry) => (
              <Button
                key={entry.name}
                fluid
                mb={0.25}
                color={selected === entry.name ? 'green' : 'transparent'}
                onClick={() => selectCrew(entry)}
                style={{ textAlign: 'left' }}>
                <Stack align="center">
                  <Stack.Item>
                    <Icon name={entry.head ? 'crown' : 'user'} />
                  </Stack.Item>
                  <Stack.Item grow>
                    <Box bold fontSize="11px">
                      {entry.name}
                    </Box>
                    <Box fontSize="10px" opacity={0.7}>
                      {entry.rank} · {entry.species}
                    </Box>
                  </Stack.Item>
                  {!!entry.head && (
                    <Stack.Item>
                      <Box fontSize="9px" color={ACCENT}>
                        ГЛАВА
                      </Box>
                    </Stack.Item>
                  )}
                </Stack>
              </Button>
            ))}
          </Box>
        </Stack.Item>
        <Stack.Item grow>
          <Stack>
            <Stack.Item grow>
              <FieldLabel>Имя</FieldLabel>
              <Input
                fluid
                maxLength={32}
                value={firstName}
                onInput={(e, value) => setFirstName(value)}
              />
            </Stack.Item>
            <Stack.Item grow>
              <FieldLabel>Фамилия</FieldLabel>
              <Input
                fluid
                maxLength={32}
                value={lastName}
                onInput={(e, value) => setLastName(value)}
              />
            </Stack.Item>
          </Stack>
          <Box mt={1}>
            <FieldLabel hint="Заполняется из манифеста, можно исправить">
              Раса
            </FieldLabel>
            <Input
              fluid
              maxLength={48}
              value={race}
              onInput={(e, value) => setRace(value)}
            />
          </Box>
          <Box mt={1}>
            <FieldLabel hint={`${reason.length} / 512`}>
              Причина увольнения
            </FieldLabel>
            <TextArea
              height="80px"
              maxLength={512}
              placeholder="За что сотрудник отстраняется от должности..."
              value={reason}
              onInput={(e, value) => setReason(value)}
            />
          </Box>
          <Stack mt={1}>
            <Stack.Item grow>
              <FieldLabel hint={`${articles.length} / 256`}>
                Нарушенные статьи КЗ
              </FieldLabel>
              <TextArea
                height="60px"
                maxLength={256}
                placeholder="Например: 201, 305..."
                value={articles}
                onInput={(e, value) => setArticles(value)}
              />
            </Stack.Item>
            <Stack.Item grow>
              <FieldLabel hint={`${nrpPoints.length} / 256`}>
                Пункты НРП
              </FieldLabel>
              <TextArea
                height="60px"
                maxLength={256}
                placeholder="Например: 1.2, 3.4..."
                value={nrpPoints}
                onInput={(e, value) => setNrpPoints(value)}
              />
            </Stack.Item>
          </Stack>
          <Box mt={1}>
            <Button
              fluid
              color="green"
              icon="print"
              disabled={!canPrint}
              onClick={() =>
                act('print_form', {
                  first_name: firstName,
                  last_name: lastName,
                  race,
                  reason,
                  articles,
                  nrp_points: nrpPoints,
                })
              }>
              Сформировать бланк
            </Button>
            {!hasPrinter && (
              <Box mt={0.5} fontSize="10px" color="#e07a7a">
                <Icon name="triangle-exclamation" mr={0.5} />
                В консоли нет принтера - бланк напечатать некуда.
              </Box>
            )}
          </Box>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

const RecordSummary = (props: { record: DismissalRecord }) => {
  const { record } = props;
  const rows: [string, string][] = [
    ['Сотрудник', record.employee_name],
    ['Раса', record.employee_race || 'Не указана'],
    ['Должность', record.employee_job],
    ['Инициатор', `${record.issuer_name} · ${record.issuer_title}`],
    ['Причина', record.reason],
    ['Статьи КЗ', record.articles || 'не указаны'],
    ['Пункты НРП', record.nrp_points || 'не указаны'],
  ];
  if (record.approver_name) {
    rows.push(['Подтвердил', record.approver_name]);
  }
  return (
    <Box
      mb={1}
      style={{
        border: PANEL_BORDER,
        borderRadius: '4px',
        overflow: 'hidden',
      }}>
      <Box
        px={1}
        py={0.5}
        style={{
          background: ACCENT_SOFT,
          borderBottom: `1px solid ${ACCENT}44`,
        }}>
        <Stack align="center">
          <Stack.Item grow>
            <Box bold fontSize="12px" color="#f2d27a">
              <Icon name="file-signature" mr={0.5} />
              Бланк {record.serial}
            </Box>
          </Stack.Item>
          <Stack.Item>
            <Chip
              icon={record.approved ? 'circle-check' : 'hourglass-half'}
              text={
                record.approved
                  ? 'ОДОБРЕНО'
                  : record.state === 'cancelled'
                    ? 'АННУЛИРОВАН'
                    : 'ОЖИДАЕТ ПРОВЕРКИ'
              }
              ok={record.approved}
              warn={!record.approved}
            />
          </Stack.Item>
        </Stack>
      </Box>
      <Box p={1}>
        {rows.map(([label, value]) => (
          <Stack key={label} mb={0.25}>
            <Stack.Item width="110px">
              <Box fontSize="10px" bold color={MUTED}>
                {label}
              </Box>
            </Stack.Item>
            <Stack.Item grow>
              <Box fontSize="11px">{value}</Box>
            </Stack.Item>
          </Stack>
        ))}
      </Box>
    </Box>
  );
};

const CheckResult = (props: { check: PaperCheck }) => {
  const { check } = props;
  if (!check) {
    return null;
  }
  return (
    <Box mt={1}>
      <NoticeBox success={check.approved} danger={!check.approved}>
        <Stack align="center">
          <Stack.Item>
            <Icon
              name={check.approved ? 'circle-check' : 'circle-xmark'}
              size={1.4}
            />
          </Stack.Item>
          <Stack.Item grow>
            <Box bold fontSize="12px">
              {check.approved ? 'ДОКУМЕНТ ОДОБРЕН' : 'ДОКУМЕНТ ОТКЛОНЁН'}
            </Box>
            <Box fontSize="10px">
              Серийный номер {check.serial_found ? 'подтверждён' : 'не найден'}
            </Box>
            {!!check.required_stamps && (
              <Box fontSize="10px">
                Требуется печатей: {check.required_stamps} (командования:{' '}
                {check.command_count})
              </Box>
            )}
          </Stack.Item>
        </Stack>
      </NoticeBox>
      <Box mt={0.5}>
        <Box fontSize="10px" bold color={MUTED} mb={0.25}>
          НАЙДЕННЫЕ ПЕЧАТИ
        </Box>
        {check.stamps.length === 0 && (
          <Box fontSize="11px" color={MUTED}>
            Печатей нет.
          </Box>
        )}
        <Stack wrap>
          {check.stamps.map((stamp, index) => (
            <Stack.Item key={`${stamp.id}-${index}`} mr={0.5} mb={0.5}>
              <Box
                style={{
                  padding: '3px 7px',
                  borderRadius: '3px',
                  fontSize: '10px',
                  border: '1px solid rgba(255,255,255,0.14)',
                  background: 'rgba(255,255,255,0.05)',
                }}>
                <Icon name="stamp" mr={0.5} />
                {stamp.name}
                {!!stamp.by && (
                  <Box as="span" opacity={0.65}>
                    {' '}
                    · {stamp.by}
                  </Box>
                )}
              </Box>
            </Stack.Item>
          ))}
        </Stack>
      </Box>
      {check.errors.length > 0 && (
        <Box mt={0.5}>
          {check.errors.map((error) => (
            <Box key={error} fontSize="11px" color="#e07a7a" mb={0.25}>
              <Icon name="triangle-exclamation" mr={0.5} />
              {error}
            </Box>
          ))}
        </Box>
      )}
    </Box>
  );
};

const RecordPanel = (props: {
  record: DismissalRecord;
  paperCheck: PaperCheck;
  paperLoaded: boolean;
  hasScanner: boolean;
  act: (action: string, params?: Record<string, unknown>) => void;
}) => {
  const { record, paperCheck, paperLoaded, hasScanner, act } = props;
  const [confirmCancel, setConfirmCancel] = useState(false);

  return (
    <Section
      title="Оформленный бланк"
      buttons={
        <Button
          icon="ban"
          color={confirmCancel ? 'red' : 'transparent'}
          onClick={() => {
            if (confirmCancel) {
              act('cancel');
              return;
            }
            setConfirmCancel(true);
          }}>
          {confirmCancel ? 'Точно аннулировать?' : 'Аннулировать бланк'}
        </Button>
      }>
      <RecordSummary record={record} />

      {!record.approved && (
        <>
          <Box
            mb={1}
            p={1}
            fontSize="11px"
            style={{
              border: `1px dashed ${ACCENT}66`,
              borderRadius: '4px',
              background: ACCENT_SOFT,
            }}>
            <Box bold mb={0.5} color="#f2d27a">
              <Icon name="stamp" mr={0.5} />
              Порядок подписания
            </Box>
            <Box mb={0.25}>
              1. Поставьте на бланк печать инициатора:{' '}
              <b>{record.issuer_stamp}</b>.
            </Box>
            <Box mb={0.25}>
              2. Подтверждающих печатей: <b>{record.required_stamps - 1}</b>.
              Каждая - от другого игрока (глава отдела, АВД, Капитан, ГП или
              ЦК).
            </Box>
            <Box mb={0.25}>
              Командования на станции: <b>{record.command_count}</b> - от этого
              зависит число печатей (2 / 3).
            </Box>
            <Box color="#e8b04b">
              <Icon name="fingerprint" mr={0.5} />
              Каждая печать привязывается к ckey игрока: один и тот же человек
              не может поставить две печати.
            </Box>
          </Box>
          <Stack>
            <Stack.Item grow>
              <Button
                fluid
                color="blue"
                icon="file-signature"
                disabled={!paperLoaded || !hasScanner}
                onClick={() => act('check_paper')}>
                Проверить документ
              </Button>
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="eject"
                disabled={!paperLoaded}
                onClick={() => act('eject_paper')}>
                Извлечь документ
              </Button>
            </Stack.Item>
          </Stack>
          {!hasScanner && (
            <Box mt={0.5} fontSize="10px" color="#e07a7a">
              <Icon name="triangle-exclamation" mr={0.5} />
              В консоли нет модуля сканера документов.
            </Box>
          )}
          <CheckResult check={paperCheck} />
        </>
      )}

      {!!record.approved && (
        <>
          <NoticeBox success>
            Бланк проверен и одобрен. Вставьте ID-карту сотрудника во второй
            слот и завершите процедуру.
          </NoticeBox>
          <Button
            fluid
            color="green"
            icon="gavel"
            onClick={() => act('process')}>
            Завершить увольнение
          </Button>
          <Box mt={0.5} fontSize="10px" color={MUTED}>
            <Icon name="circle-info" mr={0.5} />
            Карта будет понижена до ассистентской, а сотрудник отстранён от
            должности на 10 часов игры. Администрация получит уведомление.
          </Box>
        </>
      )}
    </Section>
  );
};

export const NtosCrewDismissal = () => (
  <NtosWindow width={780} height={760}>
    <NtosWindow.Content overflow="auto">
      <CrewDismissalContent />
    </NtosWindow.Content>
  </NtosWindow>
);

export const CrewDismissalContent = () => {
  const { act, data } = useBackend<Data>();
  const {
    authorized,
    issuer,
    card_primary,
    card_secondary,
    crew,
    has_scanner,
    has_printer,
    paper_loaded,
    paper_name,
    record,
    paper_check,
    error,
    notice,
  } = data;

  const currentStep = record ? (record.approved ? 3 : 2) : 0;

  return (
    <>
      <HeroHeader issuer={issuer} authorized={authorized} />
      <StepBar current={currentStep} />
      {!!error && (
        <NoticeBox danger mb={1}>
          {error}
        </NoticeBox>
      )}
      {!!notice && (
        <NoticeBox info mb={1}>
          {notice}
        </NoticeBox>
      )}
      <Stack mb={1}>
        <Stack.Item grow>
          <CardChip card={card_primary} slot={1} act={act} />
        </Stack.Item>
        <Stack.Item grow>
          <CardChip card={card_secondary} slot={2} act={act} />
        </Stack.Item>
      </Stack>
      <Stack mb={1} wrap>
        <Stack.Item>
          <Chip icon="print" ok={has_printer} text="Принтер" />
        </Stack.Item>
        <Stack.Item>
          <Chip icon="file-signature" ok={has_scanner} text="Сканер документов" />
        </Stack.Item>
        <Stack.Item>
          <Chip
            icon="paperclip"
            ok={paper_loaded}
            text={paper_loaded ? paper_name || 'Документ в сканере' : 'Нет документа'}
          />
        </Stack.Item>
      </Stack>

      {!authorized && (
        <NoticeBox warning>
          Для доступа к кадровому терминалу вставьте ID-карту Главы
          персонала, Представителя Nanotrasen или Капитана.
        </NoticeBox>
      )}

      {!!authorized && !record && (
        <DismissalForm crew={crew} hasPrinter={has_printer} act={act} />
      )}

      {!!record && (
        <RecordPanel
          record={record}
          paperCheck={paper_check}
          paperLoaded={paper_loaded}
          hasScanner={has_scanner}
          act={act}
        />
      )}
    </>
  );
};
