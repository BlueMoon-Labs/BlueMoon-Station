import { useEffect, useState } from 'react';

import { useBackend } from '../../../backend';
import {
  Box,
  Button,
  Dropdown,
  Section,
  Stack,
  Tabs,
} from '../../../components';
import {
  AppearancePaintButton,
  AppearanceSubTab,
  asArray,
  asOptions,
  ColorField,
  CycleChoice,
  FeatureField,
  FieldRow,
  getAppearanceSubTab,
  renderFeatureField,
  SelectRow,
  setAppearanceSubTab,
  SettingsGrid,
  subscribeAppearanceSubTab,
  TabDataMissing,
  TextRow,
  ToggleRow,
} from '../components';
import { GenitalData, GenitalsSection } from './Genitals';

interface MutantPartColor {
  label: string;
  key: string;
  value: string;
}

interface MutantPart {
  key: string;
  label: string;
  value: string;
  options: string[];
  glowKey: string;
  hasGlow: boolean;
  glow: boolean;
  canPaint: boolean;
  colors?: MutantPartColor[];
}

interface AppearanceData {
  values: Record<string, string | number | boolean>;

  gender: string;
  genderOptions: Record<string, string>;
  bodyModel: string;
  bodyModelOptions: Record<string, string>;
  speciesSexes: boolean;
  species: string;
  speciesList: string[];
  customSpecies: string | null;
  advancedColors: boolean;

  useSkintones: boolean;
  skinTone: string;
  useCustomSkinTone: boolean;
  skinToneOptions: string[];
  hasMutantColors: boolean;
  canChangeVoxBodyColor?: boolean; // Bluemoon ADD
  canChangeVoxTailColor?: boolean; // Bluemoon ADD
  canChangeVoxParadiseSkinTone?: boolean; // Bluemoon ADD
  canChangeBodySize: boolean; // Bluemoon ADD

  hasEyes: boolean;
  hasEyecolor: boolean;
  eyeType: string;
  eyeTypes: string[];
  eyesGlow: boolean;
  blinkEnabled: boolean;
  blinkStyle: string;
  blinkStyles: { value: string; label: string }[];
  blinkSpeed: number;
  blinkSpeeds: { value: number; label: string }[];
  eyelidColor: string;
  eyelidColorAuto: boolean;

  hasHair: boolean;
  hairStyle: string;
  facialHairStyle: string;
  gradStyle: string;
  hairOptions?: Record<string, string[]>;

  mutantParts: MutantPart[];

  bodySprite: string;
  bodySprites: string[];
  hasScars: boolean;

  bodyWeight: string;
  weightOptions: Record<string, string>;
  weightLocked: boolean;

  genitals?: GenitalData;
}

interface AppearanceContext {
  emissivesAllowed: boolean;
  appearanceSplitView?: boolean | 0 | 1;
  appearance?: AppearanceData;
  featureFields?: FeatureField[];
}

const HairStyleRow = (props: {
  label: string;
  kind: string;
  style: string;
}) => {
  const { act, data } = useBackend<AppearanceContext>();
  const { label, kind, style } = props;
  return (
    <FieldRow label={label} labelBasis="30%">
      <Stack align="center" style={{ width: '100%' }}>
        <Stack.Item grow>
          <CycleChoice
            arrowsTogether
            onCycle={(dir) => act('cycle_hair_style', { kind, dir })}
          >
            <Dropdown width="100%" searchable
              selected={style} options={data.appearance?.hairOptions?.[kind] || []}
              onSelected={(value) => act('set_hair_style', { kind, value })} />
          </CycleChoice>
        </Stack.Item>
        <Stack.Item>
          <Button
            className="CharacterSetup__icon-button"
            icon="brush"
            tooltip="Выбрать из списка"
            onClick={() => act('pick_hair_style', { kind })}
          />
        </Stack.Item>
      </Stack>
    </FieldRow>
  );
};

const MutantPartCard = (props: { part: MutantPart }) => {
  const { act, data } = useBackend<AppearanceContext>();
  const { part } = props;
  return (
    <Box
      data-search-label={part.label}
      data-search-id={'part:' + part.key}
      p={1}
      style={{
        border: '1px solid rgba(255,255,255,0.15)',
        borderRadius: '2px',
      }}
    >
      <Box mb={1}>
        <b>{part.label}</b>
      </Box>
      <Stack align="center">
        <Stack.Item grow>
          <CycleChoice
            disabled={(part.options || []).length < 2}
            onCycle={(dir) => act('set_mutant_part', { part: part.key, dir })}
          >
            <Dropdown
              width="100%"
              options={part.options || []}
              selected={part.value || ''}
              onSelected={(next) =>
                act('set_mutant_part', { part: part.key, value: next })
              }
            />
          </CycleChoice>
        </Stack.Item>
        {!!part.canPaint && (
          <Stack.Item>
            <AppearancePaintButton
              label={`Попиксельная раскраска: ${part.label}`}
              disabledReason={!part.value || part.value === 'None' ? 'Сначала выберите стиль' : undefined}
              onClick={() => act('open_accessory_paint', { part: part.key })}
            />
          </Stack.Item>
        )}
        {!!data.emissivesAllowed && !!part.hasGlow && (
          <Stack.Item>
            <Button
              className="CharacterSetup__icon-button"
              icon="lightbulb"
              selected={!!part.glow}
              tooltip="Свечение части"
              onClick={() =>
                act('toggle_emissive_part', { part: part.glowKey })
              }
            />
          </Stack.Item>
        )}
      </Stack>
      {asArray(part.colors).map((row) => (
        <ColorField
          key={row.key}
          label={row.label}
          value={row.value}
          action="set_part_color"
          params={{ part: part.key, key: row.key }}
        />
      ))}
    </Box>
  );
};

export const AppearanceTab = () => {
  const { act, data } = useBackend<AppearanceContext>();
  const appearance = data.appearance;
  const fields = data.featureFields || [];
  const [subTab, setSubTabLocal] = useState<AppearanceSubTab>(
    getAppearanceSubTab()
  );
  const splitView = !!(data.appearanceSplitView ?? true);

  useEffect(
    () =>
      subscribeAppearanceSubTab(() => setSubTabLocal(getAppearanceSubTab())),
    []
  );

  if (!appearance) {
    return <TabDataMissing title="Внешность" />;
  }

  const values = appearance.values || {};
  const field = (key: string) => renderFeatureField(fields, values, key);
  const fieldIf = (visible: boolean, key: string) =>
    visible ? field(key) : null;

  const weightNames = Object.keys(appearance.weightOptions || {});
  const hasGenitals = !!appearance.genitals?.supported;
  // Если гениталии вдруг стали недоступны, откатываемся на «Тело».
  const activeSubTab: AppearanceSubTab =
    subTab === 'genitals' && !hasGenitals ? 'body' : subTab;
  const selectSubTab = (next: AppearanceSubTab) => {
    setSubTabLocal(next);
    setAppearanceSubTab(next);
  };

  const showBody = !splitView || activeSubTab === 'body';
  const showParts = !splitView || activeSubTab === 'parts';
  const showGenitals =
    (!splitView || activeSubTab === 'genitals') && hasGenitals && !!appearance.genitals;

  return (
    <Section
      fill
      scrollable
      title="Внешность"
      className="CharacterSetup__appearance"
      buttons={
        <Button
          icon={splitView ? 'layer-group' : 'list'}
          selected={splitView}
          tooltip={
            splitView
              ? 'Внешность разделена на подсекции. Нажмите, чтобы показать всё одной вкладкой.'
              : 'Внешность показана одной вкладкой. Нажмите, чтобы разделить на подсекции.'
          }
          aria-label={
            splitView
              ? 'Показать внешность одной вкладкой'
              : 'Разделить внешность на подсекции'
          }
          onClick={() =>
            act('set_appearance_split_view', { value: !splitView })
          }
        />
      }
    >
      {splitView && (
        <Tabs mb={1}>
          <Tabs.Tab
            selected={activeSubTab === 'body'}
            onClick={() => selectSubTab('body')}
          >
            Тело
          </Tabs.Tab>
          <Tabs.Tab
            selected={activeSubTab === 'parts'}
            onClick={() => selectSubTab('parts')}
          >
            Части тела
          </Tabs.Tab>
          {hasGenitals && (
            <Tabs.Tab
              selected={activeSubTab === 'genitals'}
              onClick={() => selectSubTab('genitals')}
            >
              Гениталии
            </Tabs.Tab>
          )}
        </Tabs>
      )}
      {showBody && (
        <SettingsGrid>
        <Section title="Тело">
          <SelectRow
            label="Пол"
            value={appearance.gender}
            options={asOptions(appearance.genderOptions)}
            action="set_gender"
          />
          {!!appearance.speciesSexes && (
            <SelectRow
              label="Телосложение"
              value={appearance.bodyModel}
              options={asOptions(appearance.bodyModelOptions)}
              action="set_body_model"
            />
          )}
          <SelectRow
            label="Вид"
            value={appearance.species}
            options={appearance.speciesList || []}
            action="set_species"
          />
          <TextRow
            label="Кастомная раса"
            tooltip="Имя, показываемое вместо вида."
            value={appearance.customSpecies}
            action="set_custom_species"
          />
          <ToggleRow
            label="Продвинутая раскраска"
            tooltip="Отдельные цвета частей тела вместо общего оттенка."
            value={appearance.advancedColors}
            action="toggle_color_scheme"
          />
          {field('show_mismatched_markings')}
          {field('allow_emissives')}
          {field('be_random_body')}
          <Box mb={1}>
            <Button
              icon="dice"
              content="Случайное тело"
              onClick={() => act('randomize')}
            />
          </Box>
          {(appearance.bodySprites || []).length > 0 && (
            <SelectRow
              label="Спрайт тела"
              value={appearance.bodySprite}
              options={appearance.bodySprites || []}
              action="set_body_sprite"
            />
          )}
        </Section>

        <Section title="Цвет тела и размер">
          {!!appearance.useSkintones && (
            <>
              <SelectRow
                label="Тон кожи"
                value={
                  appearance.useCustomSkinTone ? 'custom' : appearance.skinTone
                }
                options={appearance.skinToneOptions || []}
                action="set_skin_tone"
                onCycle={(dir) => act('set_skin_tone', { dir })}
              />
              {!!appearance.useCustomSkinTone && (
                <ColorField
                  label="Цвет тона"
                  value={appearance.skinTone}
                  action="set_skin_tone"
                />
              )}
            </>
          )}
          {fieldIf(appearance.hasMutantColors, 'mcolor')}
          {fieldIf(!!appearance.canChangeVoxBodyColor, 'vox_body_color')}
          {fieldIf(!!appearance.canChangeVoxTailColor, 'vox_tail_color')}
          {fieldIf(!!appearance.canChangeVoxParadiseSkinTone, 'vox_paradise_skin_tone')}
          {fieldIf(appearance.hasMutantColors, 'mcolor2')}
          {fieldIf(appearance.hasMutantColors, 'mcolor3')}
          {fieldIf(
            appearance.hasMutantColors && appearance.useSkintones,
            'genitals_use_skintone'
          )}
          {field('character_height')}
          {fieldIf(appearance.canChangeBodySize, 'body_size')}
          {fieldIf(appearance.canChangeBodySize, 'normalized_size')}
          {fieldIf(appearance.hasMutantColors, 'fuzzy')}
          {!!appearance.hasMutantColors && (
            <>
              <SelectRow
                label="Вес персонажа"
                tooltip={
                  appearance.weightLocked
                    ? 'Квирк «Пожиратель» несовместим с любым весом, кроме стандартного.'
                    : (appearance.weightOptions || {})[appearance.bodyWeight]
                }
                value={appearance.bodyWeight}
                options={weightNames}
                action="set_body_weight"
              />
              {!!appearance.weightLocked && (
                <Box color="label" italic mb={1}>
                  Сейчас действует вес «средний».
                </Box>
              )}
            </>
          )}
        </Section>

        <Section title="Глаза и волосы">
          {!!appearance.hasEyes && (
            <>
              <SelectRow
                label="Форма глаз"
                value={appearance.eyeType}
                options={appearance.eyeTypes || []}
                action="set_eye_type"
                onCycle={(dir) => act('set_eye_type', { dir })}
              />
              <ToggleRow
                label="Светящиеся глаза"
                value={appearance.eyesGlow}
                action="toggle_emissive_part"
                params={{ part: 'eyes' }}
              />
              <ToggleRow
                label="Моргание и продвинутые настройки"
                value={appearance.blinkEnabled}
                action="toggle_blinking"
              />
              {!!appearance.blinkEnabled && (
                <>
                  <SelectRow
                    label="Тип моргания"
                    value={appearance.blinkStyle}
                    options={appearance.blinkStyles || []}
                    action="set_blink_style"
                    onCycle={(dir) => act('set_blink_style', { dir })}
                  />
                  <SelectRow
                    label="Скорость моргания"
                    value={appearance.blinkSpeed}
                    options={appearance.blinkSpeeds || []}
                    action="set_blink_speed"
                    onCycle={(dir) => act('set_blink_speed', { dir })}
                  />
                  <ColorField
                    label="Цвет век"
                    value={appearance.eyelidColor}
                    action="set_eyelid_color"
                  >
                    {!appearance.eyelidColorAuto && (
                      <Button
                        icon="undo"
                        tooltip="Вернуть цвет кожи"
                        onClick={() => act('reset_eyelid_color')}
                      />
                    )}
                  </ColorField>
                </>
              )}
              {!!appearance.hasEyecolor &&
                (values.split_eye_colors ? (
                  <>
                    {field('split_eye_colors')}
                    {field('left_eye_color')}
                    {field('right_eye_color')}
                  </>
                ) : (
                  <>
                    {field('split_eye_colors')}
                    <ColorField
                      label="Цвет глаз"
                      value={values.left_eye_color as string}
                      action="set_eye_color"
                    />
                  </>
                ))}
            </>
          )}
          {!!appearance.hasHair && (
            <>
              <HairStyleRow
                label="Причёска"
                kind="hair"
                style={appearance.hairStyle}
              />
              {field('hair_color')}
              <HairStyleRow
                label="Борода"
                kind="facial"
                style={appearance.facialHairStyle}
              />
              {field('facial_hair_color')}
              <HairStyleRow
                label="Градиент"
                kind="grad"
                style={appearance.gradStyle}
              />
              {field('grad_color')}
            </>
          )}
        </Section>
        </SettingsGrid>
      )}

      {showParts && (
        <Section title="Части тела">
          <SettingsGrid compact>
            {asArray(appearance.mutantParts).map((part) => (
              <MutantPartCard key={part.key} part={part} />
            ))}
          </SettingsGrid>
        </Section>
      )}

      {showGenitals && appearance.genitals && (
        <GenitalsSection
          genitals={appearance.genitals}
          skinTone={
            appearance.useSkintones ? (appearance.skinTone as string) : null
          }
        />
      )}
    </Section>
  );
};
