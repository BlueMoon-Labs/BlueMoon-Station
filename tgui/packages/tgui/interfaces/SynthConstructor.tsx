import { toArray } from 'common/collections';
import { BooleanLike } from 'common/react';
import { ReactNode, useState } from 'react';

import { useBackend, useSharedState } from '../backend';
import {
  Box,
  Button,
  ColorBox,
  Dropdown,
  Icon,
  Input,
  LabeledList,
  NoticeBox,
  NumberInput,
  PixelArtImage,
  ProgressBar,
  Table,
} from '../components';
import { Window } from '../layouts';
import {
  NtEmpty,
  NtFrame,
  NtHelpTopics,
  NtLine,
  NtMenu,
  NtMenuItem,
  NtReadout,
  NtScreen,
} from './common/NtTerminal';

type Tab = 'build' | 'chassis' | 'modules' | 'body' | 'resources';

type Slot = {
  id: string;
  label: string;
  occupied: BooleanLike;
  optional: BooleanLike;
  name: string;
  type?: string;
  style?: string | null;
  style_changeable?: BooleanLike;
  styles?: string[] | null;
};

type GenitalOption = {
  id: string;
  label: string;
  enabled: BooleanLike;
  disabled?: BooleanLike;
};

type GenitalValue = {
  id: string;
  label: string;
  type: 'list' | 'number';
  value: string | number;
  options?: string[];
  min?: number;
  max?: number;
  enabled: BooleanLike;
};

type SynthConstructorData = {
  screens: string[];
  limb_styles: string[];
  size_min: number;
  size_max: number;
  hair_styles: string[];
  facial_styles: string[];
  gender_options: { value: string; displayText: string }[];
  busy: BooleanLike;
  suggested_first: string;
  suggested_last: string;
  selected_size: number;
  selected_screen: string;
  selected_hair: string;
  selected_facial: string;
  selected_gender: string;
  assemblies_built: number;
  assembly_id: string;
  assembly_serial: string;
  cell_occupied: BooleanLike;
  cell_name: string;
  cell_percent: number;
  mind_source: string;
  stored_metal: number;
  stored_glass: number;
  stored_plastic: number;
  material_capacity: number;
  required_metal: number;
  required_glass: number;
  required_plastic: number;
  estimated_time_seconds: number;
  assembly_progress: number;
  assembly_remaining_seconds: number;
  assembly_status_text: string;
  assembly_part_tier: number;
  preinstalled_software: string;
  preview_icon: string | null;
  implants: { id: string; name: string }[];
  genitals_enabled: BooleanLike;
  genital_options: GenitalOption[];
  genital_size_options: GenitalValue[];
  genital_color_options: { id: string; label: string; value: string; enabled: BooleanLike }[];
  missing_optional_parts: string[];
  bodyparts: Slot[];
  organs: Slot[];
  issues: string[];
};

const HELP = [
  {
    title: 'Как собрать синтетика',
    icon: 'clipboard-list',
    lines: [
      'Загрузите шасси и обязательные модули в конструктор вручную.',
      'Заполните имя и фамилию, настройте монитор, размер, причёску и бороду.',
      'Нажмите «Собрать синтетика» - конструктор заблокируется до конца сборки.',
    ],
  },
  {
    title: 'Когнитивное ядро',
    icon: 'brain',
    lines: [
      'Конструктор установит загруженный позитронный мозг в торс синтетика.',
      'Вместо позитронного мозга можно установить ММИ с живым мозгом. При извлечении мозг останется внутри ММИ.',
      'Если позитронный мозг пуст или ядро не загружено, синтетика сможет активировать призрак.',
    ],
  },
  {
    title: 'Дополнительно',
    icon: 'cog',
    lines: [
      'Загруженная батарея заменит стандартную. Биогенератор для переработки пищи можно установить дополнительно.',
      'Шасси получит только загруженные руки и ноги. Для встроенного кабеля нужна левая рука.',
      'При сборке конструктор установит совместимые импланты. Остальные останутся в лотке.',
      'Количество и качество компонентов конструктора ускоряют сборку и снижают расход материалов.',
    ],
  },
];

/** Код серии корпуса для маркировочной татуировки. */
const SERIES_CODES: Record<string, string> = {
  standard: 'STD',
  engineer: 'ENG',
  security: 'SEC',
  mining: 'MIN',
  Talon: 'TLN',
  Nanotrasen: 'NTS',
  Veymed: 'VEY',
  Grayson: 'GRY',
  Cybersolutions: 'CYS',
  Morpheus: 'MOR',
  Bishop: 'BSH',
  'Bishop 2.0': 'BS2',
  Hephaestus: 'HEP',
  'Hephaestus 2.0': 'HP2',
  Shellguard: 'SHL',
  Ward: 'WRD',
  Xion: 'XION',
  'Xion 2.0': 'XI2',
  'Zeng-Hu': 'ZHU',
  Mariinsky: 'MAR',
  Mixed: 'MIX',
};

const getSeriesCode = (bodyparts: Slot[]): string => {
  const styles = bodyparts.flatMap((slot) => (slot.occupied && slot.style ? [slot.style] : []));
  const series = styles.length && styles.every((style) => style === styles[0]) ? styles[0] : 'Mixed';
  return SERIES_CODES[series] || series.slice(0, 4).toUpperCase();
};

/** Строка таблицы с показываемым/скрытым состоянием и кнопкой извлечения. */
const SlotRow = (props: { slot: Slot; busy: boolean; limbStyles: string[] }) => {
  const { act } = useBackend();
  const { slot, busy, limbStyles } = props;
  const styles = slot.styles?.length ? slot.styles : limbStyles;
  return (
    <Table.Row>
      <Table.Cell>{slot.label}</Table.Cell>
      <Table.Cell>{slot.occupied ? slot.name : slot.optional ? 'Необязательно' : 'Не установлено'}</Table.Cell>
      <Table.Cell>
        {!!slot.occupied && !!slot.style_changeable && (
          <Dropdown
            width={14}
            options={styles}
            selected={slot.style || 'standard'}
            disabled={busy}
            onSelected={(value) => act('set_limb_style', { slot: slot.id, style: value })}
          />
        )}
      </Table.Cell>
      <Table.Cell collapsing>
        <Button
          icon="eject"
          disabled={!slot.occupied || busy}
          content="Извлечь"
          onClick={() => act('eject', { slot: slot.id })}
        />
      </Table.Cell>
    </Table.Row>
  );
};

const PartTable = (props: { slots: Slot[]; busy: boolean; limbStyles: string[] }) => (
  <Table>
    <Table.Row header>
      <Table.Cell>Слот</Table.Cell>
      <Table.Cell>Модуль</Table.Cell>
      <Table.Cell>Серия</Table.Cell>
      <Table.Cell collapsing>Действие</Table.Cell>
    </Table.Row>
    {props.slots.map((slot) => (
      <SlotRow key={slot.id} slot={slot} busy={props.busy} limbStyles={props.limbStyles} />
    ))}
  </Table>
);

const PreviewPanel = (props: { icon: string | null; name: string; assemblyId: string }) => (
  <div
    style={{
      minHeight: 260,
      background: 'radial-gradient(circle at 50% 18%, rgba(105, 185, 218, 0.08), transparent 32%), #0d1218',
      border: '1px solid rgba(100, 142, 169, 0.2)',
      borderRadius: 6,
      overflow: 'hidden',
    }}>
    <Box px={1} py={0.5} color="label" style={{ letterSpacing: '0.06em', fontSize: '11px' }}>
      {props.assemblyId} · {props.name || 'синтетик без имени'}
    </Box>
    {props.icon ? (
      <PixelArtImage src={`data:image/png;base64,${props.icon}`} fit="contain" maxHeight={280} />
    ) : (
      <NtEmpty>Предпросмотр недоступен</NtEmpty>
    )}
  </div>
);

const OrderTab = () => {
  const { act, data } = useBackend<SynthConstructorData>();
  const [firstName, setFirstName] = useSharedState<string>('synth_first_name', data.suggested_first || '');
  const [lastName, setLastName] = useSharedState<string>('synth_last_name', data.suggested_last || '');
  const busy = !!data.busy;
  const issues: string[] = toArray(data.issues);
  const screens: string[] = toArray(data.screens);
  const hairStyles: string[] = toArray(data.hair_styles);
  const facialStyles: string[] = toArray(data.facial_styles);
  const genderOptions = toArray(data.gender_options);
  const minSize = Number(data.size_min ?? 0.9) * 100;
  const maxSize = Number(data.size_max ?? 1.25) * 100;
  const sizePercent = Number(data.selected_size ?? 1) * 100;

  return (
    <>
      <NtFrame
        title="Заказ на сборку"
        help={<NtHelpTopics topics={HELP} />}
        buttons={<Box color="label">Собрано синтетиков: {data.assemblies_built || 0}</Box>}>
        <div style={{ display: 'flex', gap: 12, alignItems: 'flex-start', flexWrap: 'wrap' }}>
          <div style={{ flex: '0 1 330px', minWidth: 260 }}>
            <PreviewPanel
              icon={data.preview_icon}
              name={`${firstName} ${lastName}`.trim()}
              assemblyId={data.assembly_id || 'SN-0000'}
            />
          </div>
          <div style={{ flex: '1 1 360px', minWidth: 300 }}>
            {issues.length > 0 ? (
              <NoticeBox danger>
                Готовность к сборке:
                {issues.map((issue) => (
                  <Box key={issue} mt={0.5}>
                    · {issue}
                  </Box>
                ))}
              </NoticeBox>
            ) : (
              <NoticeBox info>Все обязательные модули загружены. Можно собирать.</NoticeBox>
            )}

            <LabeledList>
              <LabeledList.Item label="Имя">
                <Input
                  fluid
                  maxLength={24}
                  value={firstName}
                  placeholder={data.suggested_first || 'например, Марк'}
                  disabled={busy}
                  onInput={(e, value) => setFirstName(value)}
                />
              </LabeledList.Item>
              <LabeledList.Item label="Фамилия">
                <Input
                  fluid
                  maxLength={24}
                  value={lastName}
                  placeholder={data.suggested_last || 'например, О\'Нил'}
                  disabled={busy}
                  onInput={(e, value) => setLastName(value)}
                />
              </LabeledList.Item>
              <LabeledList.Item label="Монитор">
                <Dropdown
                  width="100%"
                  options={screens}
                  selected={data.selected_screen}
                  disabled={busy}
                  onSelected={(value) => act('set_screen', { screen: value })}
                />
              </LabeledList.Item>
              <LabeledList.Item label="Размер тела">
                <NumberInput
                  fluid
                  step={5}
                  stepPixelSize={4}
                  minValue={minSize}
                  maxValue={maxSize}
                  value={sizePercent}
                  format={(value) => `${value}%`}
                  disabled={busy}
                  onDrag={(e, value) => act('set_size', { size: Number(value) / 100 })}
                  onChange={(e, value) => act('set_size', { size: Number(value) / 100 })}
                />
              </LabeledList.Item>
              <LabeledList.Item label="Причёска">
                <Dropdown
                  width="100%"
                  options={hairStyles}
                  selected={data.selected_hair}
                  disabled={busy}
                  onSelected={(value) => act('set_hair', { style: value })}
                />
              </LabeledList.Item>
              <LabeledList.Item label="Борода">
                <Dropdown
                  width="100%"
                  options={facialStyles}
                  selected={data.selected_facial}
                  disabled={busy}
                  onSelected={(value) => act('set_facial', { style: value })}
                />
              </LabeledList.Item>
              <LabeledList.Item label="Местоимение">
                <Dropdown
                  width="100%"
                  options={genderOptions}
                  selected={data.selected_gender}
                  disabled={busy}
                  onSelected={(value) => act('set_gender', { gender: value })}
                />
              </LabeledList.Item>
            </LabeledList>
          </div>
        </div>
      </NtFrame>

      <NtFrame title="Сборка" minor>
        {busy ? (
          <>
            <NoticeBox info>{data.assembly_status_text || 'Идёт сборка...'}</NoticeBox>
            <ProgressBar
              value={Number(data.assembly_progress ?? 0)}
              min={0}
              max={1}
              ranges={{
                good: [0.75, 1],
                average: [0.35, 0.75],
                bad: [0, 0.35],
              }}>
              {Math.round(Number(data.assembly_progress ?? 0) * 100)}% · осталось {data.assembly_remaining_seconds} с
            </ProgressBar>
          </>
        ) : (
          <>
            <NtLine label="Расчётное время">{data.estimated_time_seconds} с</NtLine>
            <NtLine label="Качество компонентов">T{data.assembly_part_tier}</NtLine>
            <NtLine label="Сознание в ядре">{data.preinstalled_software}</NtLine>
            <Box mt={1}>
              {issues.length ? (
                <Button color="bad" icon="ban" content="Собрать синтетика" disabled />
              ) : (
                <Button.Confirm
                  icon="cog"
                  color="good"
                  content="Собрать синтетика"
                  confirmContent="Подтвердить сборку? Конструктор будет заблокирован."
                  onClick={() => act('assemble', { first_name: firstName, last_name: lastName })}
                />
              )}
            </Box>
          </>
        )}
      </NtFrame>
    </>
  );
};

const ChassisTab = () => {
  const { act, data } = useBackend<SynthConstructorData>();
  const busy = !!data.busy;
  const bodyparts: Slot[] = toArray(data.bodyparts);
  const implants: SynthConstructorData['implants'] = toArray(data.implants);
  const missing: string[] = toArray(data.missing_optional_parts);
  return (
    <>
      <NtFrame title="Шасси и конечности" help={<NtHelpTopics topics={HELP} />}>
        {missing.length > 0 && (
          <NoticeBox warning>Синтетик будет собран без следующих частей тела — {missing.join(', ')}.</NoticeBox>
        )}
        <PartTable slots={bodyparts} busy={busy} limbStyles={toArray(data.limb_styles)} />
      </NtFrame>
      <NtFrame title="Импланты" minor>
        {implants.length > 0 && (
          <NoticeBox info>Импланты без подходящего свободного места останутся в лотке.</NoticeBox>
        )}
        {implants.length === 0 ? (
          <NtEmpty>Импланты не загружены. Просто приложите имплант или имплантер к конструктору.</NtEmpty>
        ) : (
          <LabeledList>
            {implants.map((implant) => (
              <LabeledList.Item
                key={implant.id}
                label={implant.name}
                buttons={
                  <Button
                    icon="eject"
                    content="Извлечь"
                    disabled={busy}
                    onClick={() => act('eject_implant', { implant: implant.id })}
                  />
                }
              />
            ))}
          </LabeledList>
        )}
      </NtFrame>
    </>
  );
};

const ModulesTab = () => {
  const { act, data } = useBackend<SynthConstructorData>();
  const busy = !!data.busy;
  const organs: Slot[] = toArray(data.organs);
  return (
    <>
      <NtFrame title="Внутренние модули" help={<NtHelpTopics topics={HELP} />}>
        <PartTable slots={organs} busy={busy} limbStyles={[]} />
        <NoticeBox info>
          {data.mind_source}. В торс можно установить позитронный мозг или ММИ вместе с мозгом. Если ничего не загрузить,
          конструктор установит пустой позитронный мозг.
        </NoticeBox>
      </NtFrame>
      <NtFrame title="Батарея (необязательно)" minor>
        <NtLine label="Состояние" tone={data.cell_occupied ? 'good' : 'dim'}>
          {data.cell_name}
        </NtLine>
        {!!data.cell_occupied && <NtLine label="Заряд">{data.cell_percent}%</NtLine>}
        <Box mt={1} color="label">
          Если ячейка не загружена, синтетик получит стандартную батарею.
        </Box>
        <Box mt={0.5}>
          <Button
            icon="eject"
            content="Извлечь батарею"
            disabled={!data.cell_occupied || busy}
            onClick={() => act('eject_cell')}
          />
        </Box>
      </NtFrame>
    </>
  );
};

const GenitalOptionRow = (props: { option: GenitalOption }) => {
  const { act } = useBackend();
  const { option } = props;
  return (
    <LabeledList.Item
      label={option.label}
      buttons={
        <Button.Checkbox
          checked={!!option.enabled}
          disabled={!!option.disabled}
          content={option.enabled ? 'Установить' : 'Не устанавливать'}
          onClick={() =>
            act('set_genital_option', {
              option: option.id,
              enabled: option.enabled ? 0 : 1,
            })
          }
        />
      }
    />
  );
};

const GenitalValueRow = (props: { option: GenitalValue }) => {
  const { act } = useBackend();
  const { option } = props;
  const disabled = !option.enabled;
  return (
    <LabeledList.Item label={option.label}>
      {option.type === 'list' ? (
        <Dropdown
          width="100%"
          options={option.options || []}
          selected={String(option.value ?? '')}
          disabled={disabled}
          onSelected={(value) => act('set_genital_size', { size_id: option.id, value })}
        />
      ) : (
        <NumberInput
          fluid
          step={1}
          minValue={option.min ?? 0}
          maxValue={option.max ?? 10}
          value={Number(option.value ?? 0)}
          disabled={disabled}
          onDrag={(e, value) => act('set_genital_size', { size_id: option.id, value })}
          onChange={(e, value) => act('set_genital_size', { size_id: option.id, value })}
        />
      )}
    </LabeledList.Item>
  );
};

const BodyTab = () => {
  const { act, data } = useBackend<SynthConstructorData>();
  const enabled = !!data.genitals_enabled;
  const options: GenitalOption[] = toArray(data.genital_options);
  const values: GenitalValue[] = toArray(data.genital_size_options);
  const colors: SynthConstructorData['genital_color_options'] = toArray(data.genital_color_options);
  return (
    <NtFrame
      title="Половые системы"
      help={
        <NtHelpTopics
          topics={[
            {
              title: 'Взаимосвязи',
              icon: 'venus-mars',
              lines: [
                'Семенники требуют половой член, матка - вагину, анус - ягодицы.',
                'Все системы могут быть установлены одновременно.',
              ],
            },
          ]}
        />
      }
      buttons={
        <Button.Checkbox
          checked={enabled}
          content={enabled ? 'Модуль включён' : 'Модуль выключен'}
          onClick={() => act('toggle_genitals', { enabled: enabled ? 0 : 1 })}
        />
      }>
      {!enabled ? (
        <NoticeBox info>Половые системы не будут установлены. Пластик для них не расходуется.</NoticeBox>
      ) : (
        <>
          <NoticeBox info>Выберите органы, типы, размеры и цвета. Изменения сразу видны в предпросмотре.</NoticeBox>
          <LabeledList>
            {options.map((option) => (
              <GenitalOptionRow key={option.id} option={option} />
            ))}
          </LabeledList>
          <Box mt={1} bold>
            Типы и размеры
          </Box>
          <LabeledList>
            {values.map((option) => (
              <GenitalValueRow key={option.id} option={option} />
            ))}
          </LabeledList>
          <Box mt={1} bold>
            Цвета
          </Box>
          <LabeledList>
            {colors.map((color) => (
              <LabeledList.Item
                key={color.id}
                label={color.label}
                buttons={
                  <>
                    <ColorBox color={`#${color.value || 'FFFFFF'}`} width="2rem" height="1.7rem" />
                    <Button
                      icon="palette"
                      content="Выбрать"
                      disabled={!color.enabled}
                      onClick={() => act('set_genital_color', { color_id: color.id })}
                    />
                  </>
                }
              />
            ))}
          </LabeledList>
        </>
      )}
    </NtFrame>
  );
};

const MaterialBar = (props: { label: string; have: number; need: number; capacity: number }) => {
  const have = Number(props.have ?? 0);
  const need = Number(props.need ?? 0);
  return (
    <Box mt={0.75}>
      <NtLine label={props.label} tone={have >= need ? 'good' : 'bad'}>
        {have} / {need} листов
      </NtLine>
      <ProgressBar
        value={Math.min(have, need)}
        min={0}
        max={Math.max(need, 1)}
        ranges={{
          good: [need, Infinity],
          bad: [0, need],
        }}>
        {have >= need ? 'Материала достаточно' : `Не хватает ${need - have}`}
      </ProgressBar>
      <Box color="label" fontSize="11px">
        Ёмкость хранилища: {props.capacity}
      </Box>
    </Box>
  );
};

const ResourcesTab = () => {
  const { data } = useBackend<SynthConstructorData>();
  const issues: string[] = toArray(data.issues);
  return (
    <>
      <NtFrame title="Ресурсы сборки" help={<NtHelpTopics topics={HELP} />}>
        <MaterialBar label="Сталь" have={data.stored_metal} need={data.required_metal} capacity={data.material_capacity} />
        <MaterialBar label="Стекло" have={data.stored_glass} need={data.required_glass} capacity={data.material_capacity} />
        {!!data.required_plastic && (
          <MaterialBar
            label="Пластик"
            have={data.stored_plastic}
            need={data.required_plastic}
            capacity={data.material_capacity}
          />
        )}
      </NtFrame>
      <NtFrame title="Техническое состояние" minor>
        <NtLine label="ID сборки">{data.assembly_id}</NtLine>
        <NtLine label="Маркировка">Серия {getSeriesCode(toArray(data.bodyparts))} · ID {data.assembly_serial}</NtLine>
        <NtLine label="Собрано синтетиков">{data.assemblies_built || 0}</NtLine>
        <NtLine label="Уровень деталей">T{data.assembly_part_tier}</NtLine>
        <NtLine label="Время сборки">{data.estimated_time_seconds} с</NtLine>
        <NtLine label="Сознание">{data.mind_source}</NtLine>
        <NtLine label="Батарея">{data.cell_name}</NtLine>
      </NtFrame>
      <NtFrame title="Чек-лист" minor>
        {issues.length ? (
          <NoticeBox danger>
            {issues.map((issue) => (
              <Box key={issue}>· {issue}</Box>
            ))}
          </NoticeBox>
        ) : (
          <NoticeBox success>Всё готово к сборке.</NoticeBox>
        )}
      </NtFrame>
    </>
  );
};

export const SynthConstructor = (props) => {
  const { data } = useBackend<SynthConstructorData>();
  const [tab, setTab] = useState<Tab>('build');
  const issues: string[] = toArray(data.issues);
  const modules: Slot[] = toArray(data.organs);
  const missing = modules.filter((slot) => !slot.optional && !slot.occupied).length;
  const tabs: NtMenuItem<Tab>[] = [
    { key: 'build', label: 'Сборка', count: issues.length },
    { key: 'chassis', label: 'Шасси' },
    { key: 'modules', label: 'Модули', count: missing },
    { key: 'body', label: 'Внешность' },
    { key: 'resources', label: 'Ресурсы' },
  ];
  const views: Record<Tab, ReactNode> = {
    build: <OrderTab />,
    chassis: <ChassisTab />,
    modules: <ModulesTab />,
    body: <BodyTab />,
    resources: <ResourcesTab />,
  };

  return (
    <Window width={980} height={780} resizable>
      <Window.Content scrollable>
        <NtScreen
          tone="science"
          device="Конструктор синтетиков"
          status={
            <>
              <Icon name="microchip" mr={0.5} />
              {data.busy ? data.assembly_status_text || 'Сборка...' : `Сборка ${data.assembly_id || 'SN-0000'} ожидает запуска`}
            </>
          }
          readout={
            <>
              <NtReadout label="Собрано">{data.assemblies_built || 0}</NtReadout>
              <NtReadout label="Время" tone={data.busy ? 'warn' : undefined}>
                {data.busy ? `${data.assembly_remaining_seconds} с` : `${data.estimated_time_seconds} с`}
              </NtReadout>
              <NtReadout label="Статус" tone={issues.length ? 'bad' : 'good'}>
                {issues.length ? `${issues.length} замечаний` : 'Готов'}
              </NtReadout>
            </>
          }
          menu={<NtMenu<Tab> items={tabs} selected={tab} onSelect={setTab} />}>
          {views[tab]}
        </NtScreen>
      </Window.Content>
    </Window>
  );
};
