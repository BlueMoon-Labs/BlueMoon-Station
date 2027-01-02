import { useBackend } from '../../../backend';
import { Box, Button, Dropdown, NoticeBox, Section, Stack } from '../../../components';
import { AnatomyPreview, type AnatomyRow } from '../AnatomyPreview';
import { FieldRow, SelectRow, TabDataMissing } from '../components';

interface LimbRow {
  zone: string;
  kind: string;
  brand?: string;
}

interface OrganOption {
  id: string;
  label: string;
  cost: number;
  desc?: string;
}

interface OrganGroup {
  slot: string;
  label: string;
  options: OrganOption[];
  selected: string | null;
  locked: boolean;
  lockReason?: string;
}

interface ImplantRow {
  id: string;
  label: string;
  desc: string;
  cost: number;
  selected: boolean;
  locked: boolean;
  organ?: boolean;
  lockReason?: string;
}

interface ModsData {
  balance: number;
  organBalance: number;
  organBudget: number;
  relocationLimit: number;
  anatomy: AnatomyRow[];
  limbs: LimbRow[];
  limbKinds: string[];
  limbBrands: string[];
  prostheticCount: number;
  amputationCount: number;
  limbBonus: number;
  maxProsthetics: number;
  prostheticBonus: number;
  amputationBonus: number;
  limbMaxDamage: number;
  prostheticMaxDamage: number;
  organs: OrganGroup[];
  implants: ImplantRow[];
}

interface ModsContext {
  modsTab?: ModsData;
}

const ZONE_LABELS: Record<string, string> = {
  l_arm: 'Левая рука',
  r_arm: 'Правая рука',
  l_leg: 'Левая нога',
  r_leg: 'Правая нога',
};

const KIND_LABELS: Record<string, string> = {
  Normal: 'Обычная',
  Prosthetic: 'Протез',
  Amputated: 'Ампутирована',
};

const costLabel = (cost: number): string => cost < 0 ? ' (+' + -cost + ' оч.)' : cost > 0 ? ' (-' + cost + ' оч.)' : ' (бесплатно)';

const limbKindLabel = (kind: string, mods: ModsData): string => {
  const label = KIND_LABELS[kind] || kind;
  if (kind === 'Prosthetic') {
    return mods.prostheticBonus > 0
      ? `${label} (+${mods.prostheticBonus} оч.)`
      : `${label} (без очков)`;
  }
  if (kind === 'Amputated') {
    return mods.amputationBonus > 0
      ? `${label} (+${mods.amputationBonus} оч.)`
      : `${label} (без очков)`;
  }
  return label;
};

const brandLabel = (brand: string): string =>
  brand === 'prosthetic'
    ? 'Стандартная'
    : brand.charAt(0).toUpperCase() + brand.slice(1);

export const ModificationsTab = () => {
  const { act, data } = useBackend<ModsContext>();
  const mods = data.modsTab;

  if (!mods) {
    return <TabDataMissing title="Модификации" />;
  }

  const balance = mods.balance ?? 0;

  return (
    <Section fill scrollable title="Модификации">
      <Stack mb={1} wrap>
        <Stack.Item>
          <Box inline bold mr={1}>
            Очки особенностей:
          </Box>
          <Box inline color={balance < 0 ? 'bad' : undefined}>
            {balance}
          </Box>
        </Stack.Item>
        <Stack.Item>
          <Box inline bold mr={1} color="label">
            Протезов:
          </Box>
          <Box inline color="label">
            {mods.prostheticCount} / {mods.maxProsthetics}
          </Box>
        </Stack.Item>
        <Stack.Item>
          <Box inline bold mr={1} color="label">
            Ампутаций:
          </Box>
          <Box inline color="label">{mods.amputationCount}</Box>
        </Stack.Item>
        <Stack.Item>
          <Box inline bold mr={1} color="label">
            Бонус конечностей:
          </Box>
          <Box inline color={mods.limbBonus > 0 ? 'good' : 'label'}>
            +{mods.limbBonus} оч.
          </Box>
        </Stack.Item>
      </Stack>

      {mods.organBalance < 0 ? (
        <NoticeBox danger>
          Превышен бюджет органов. Снимите часть модификаций перед входом в раунд.
          Сохранённый выбор остаётся доступен для редактирования.
        </NoticeBox>
      ) : null}
      <Box mb={1}>
        <Box bold color={mods.organBalance < 0 ? 'bad' : 'good'} mb={1}>
          Очки органов: {mods.organBalance} (базовый запас: {mods.organBudget})
        </Box>
      </Box>
      <AnatomyPreview
        organs={mods.anatomy}
        relocationLimit={mods.relocationLimit}
        onMove={(slot, zone) => act('set_organ_placement', { slot, zone })}
      />
      <Section title="Конечности">
        <Box color="label" mb={1}>
          {mods.prostheticBonus > 0
            ? `Протез - дешёвая кибернетика: держит ${mods.prostheticMaxDamage} урона вместо ${mods.limbMaxDamage}, не лечится лекарствами (только сваркой и кабелем), ЭМИ его обжигает и оглушает, зато он не получает ран.`
            : `Конечности вашего вида уже роботизированы: протез лишь меняет одну механическую конечность на другую, поэтому очков не даёт. Учтите: протез держит ${mods.prostheticMaxDamage} урона вместо ${mods.limbMaxDamage} и отрывается раньше, зато не получает ран.`}
        </Box>
        {mods.amputationBonus === 0 && (
          <Box color="label" mb={1}>
            Ваш вид способен отращивать конечности, поэтому ампутации не дают
            очков особенностей.
          </Box>
        )}
        {mods.limbs.map((limb) => (
          <SelectRow
            key={limb.zone}
            label={ZONE_LABELS[limb.zone] || limb.zone}
            value={limb.kind}
            options={mods.limbKinds.map((kind) => ({
              value: kind,
              displayText: limbKindLabel(kind, mods),
            }))}
            action="set_limb"
            params={{ zone: limb.zone }}
            extra={
              limb.kind === 'Prosthetic' ? (
                <Dropdown
                  width="118px"
                  tooltip="Модель протеза"
                  options={mods.limbBrands.map((brand) => ({
                    value: brand,
                    displayText: brandLabel(brand),
                  }))}
                  selected={limb.brand || 'prosthetic'}
                  onSelected={(value) =>
                    act('set_limb', { zone: limb.zone, value })
                  }
                />
              ) : undefined
            }
          />
        ))}
      </Section>

      <Section title="Органы">
        <Box bold color="label" mb={1}>
          Замены органов и кибернетические модули используют отдельный бюджет: {mods.organBudget} очков.
          Слабые батареи возвращают очки, улучшенные расходуют их.
        </Box>
        {mods.organs.map((group) =>
          group.locked ? (
            <FieldRow key={group.slot} label={group.label} tooltip={group.lockReason}>
              <Box color="label">недоступно</Box>
            </FieldRow>
          ) : (
            <SelectRow
              key={group.slot}
              label={group.label}
              value={group.selected}
              options={group.options.map((option) => ({
                value: option.id,
                displayText: `${option.label}${costLabel(option.cost)}`,
              }))}
              action="set_organ"
              params={{ slot: group.slot }}
              tooltip={group.options.find((option) => option.id === group.selected)?.desc}
            />
          )
        )}
      </Section>

      <Section title="Импланты">
        {mods.implants.map((implant) => (
          <Stack key={implant.id} align="center" mb={1}>
            <Stack.Item grow>
              <Box bold={implant.selected}>{implant.label}</Box>
              <Box color="label">{implant.desc}</Box>
              <Box color="label">{implant.organ ? 'Бюджет органов' : 'Очки особенностей'}</Box>
            </Stack.Item>
            <Stack.Item width="70px" textAlign="right">
              <Box color={implant.cost > 0 ? 'bad' : 'label'}>
                {implant.cost} оч.
              </Box>
            </Stack.Item>
            <Stack.Item>
              {implant.locked ? (
                <Button icon="lock" disabled tooltip={implant.lockReason}>
                  Недоступно
                </Button>
              ) : (
                <Button
                  icon={implant.selected ? 'check' : 'plus'}
                  selected={implant.selected}
                  onClick={() => act('toggle_implant', { id: implant.id })}
                >
                  {implant.selected ? 'Взято' : 'Взять'}
                </Button>
              )}
            </Stack.Item>
          </Stack>
        ))}
      </Section>
    </Section>
  );
};
