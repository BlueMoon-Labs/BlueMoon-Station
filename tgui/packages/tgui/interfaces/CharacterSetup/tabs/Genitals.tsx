import { useBackend } from '../../../backend';
import { Box, Button, Section, Stack } from '../../../components';
import {
  AppearancePaintButton,
  ColorField,
  FeatureField,
  FeatureFieldView,
  SelectRow,
  SettingsGrid,
  ToggleRow,
} from '../components';

export interface GenitalPart {
  key: string;
  label: string;
  activeKey: string;
  active: boolean;
  glow: boolean;
  subGlowKey?: string;
  subGlow?: boolean;
  fields: string[];
}

export interface GenitalData {
  supported: boolean;
  colorOverride?: boolean;
  cockShape?: { value: string; options: string[] };
  cockSpriteSizes?: Record<string, { options: string[]; value: string }>;
  parts: GenitalPart[];
  hasNeckfire: boolean;
  neckfire: boolean;
}

interface GenitalsContext {
  appearance?: { values?: Record<string, unknown> };
  featureFields?: FeatureField[];
  previewAroused: boolean;
}

export const GenitalsSection = (props: {
  genitals: GenitalData;
  skinTone: string | null;
}) => {
  const { act, data } = useBackend<GenitalsContext>();
  const fields = data.featureFields || [];
  const values = (data.appearance?.values || {}) as Record<string, unknown>;
  const { genitals, skinTone } = props;

  if (!genitals.supported) {
    return (
      <Section title="Гениталии">
        <Box color="label">Ваш вид не поддерживает гениталии.</Box>
      </Section>
    );
  }

  const paintButton = (part: string, label: string) => {
    const pose = part === 'penis' || part === 'vagina'
      ? ` (${data.previewAroused ? 'возбуждённое' : 'спокойное'} состояние, переключается в предпросмотре)`
      : '';
    return (
      <AppearancePaintButton
        label={`Попиксельная раскраска — ${label}${pose}`}
        onClick={() => act('open_genital_paint', { part })}
      />
    );
  };

  const renderField = (key: string) => {
    const field = fields.find((entry) => entry.key === key);
    if (!field) {
      return null;
    }
    const spriteSizes = genitals.cockSpriteSizes?.[key];
    if (genitals.colorOverride && field.type === 'color') {
      return (
        <ColorField
          key={key}
          label={field.label}
          value={skinTone}
          disabled
          disabledNote="тон кожи"
          tooltip="Цвет берётся из текущего тона кожи."
        />
      );
    }
    return (
      <FeatureFieldView
        key={key}
        field={spriteSizes ? { ...field, options: spriteSizes.options } : field}
        value={spriteSizes?.value ?? values[key]}
        cycle={field.type === 'list' && !key.endsWith('_visibility')}
      />
    );
  };

  return (
    <Section title="Гениталии">
      <SettingsGrid compact>
        {(genitals.parts || []).map((part) => (
          <Box
            key={part.key}
            data-search-label={part.label}
            p={1}
            style={{
              border: '1px solid rgba(255,255,255,0.15)',
              borderRadius: '2px',
            }}
          >
            <Box mb={1}>
              <Stack align="center">
                <Stack.Item grow>
                  <b>{part.label}</b>
                </Stack.Item>
                {!!part.active && (
                  <Stack.Item>{paintButton(part.key, part.label)}</Stack.Item>
                )}
                <Stack.Item>
                  <Button.Checkbox
                    className="CharacterSetup__icon-button"
                    icon={part.active ? 'check' : 'times'}
                    checked={!!part.active}
                    tooltip={part.active ? 'Убрать' : 'Иметь'}
                    aria-label={'Иметь: ' + part.label}
                    onClick={() =>
                      act('set_feature', {
                        key: part.activeKey,
                        value: !part.active,
                      })
                    }
                  />
                </Stack.Item>
              </Stack>
            </Box>
            {!!part.active && (
              <ToggleRow
                label="Свечение"
                value={part.glow}
                action="toggle_emissive_part"
                params={{ part: part.key }}
                onLabel="Да"
                offLabel="Нет"
              />
            )}
            {!!part.active &&
              part.fields.map((key) => {
                if (key === 'cock_shape' && genitals.cockShape) {
                  return (
                    <SelectRow
                      key={key}
                      label="Форма пениса"
                      labelBasis="34%"
                      options={genitals.cockShape.options || []}
                      value={genitals.cockShape.value || ''}
                      action="set_cock_shape"
                      onCycle={(dir) => act('set_cock_shape', { dir })}
                    />
                  );
                }
                if (key === 'anus_glow') {
                  return (
                    <Stack key={key} align="center">
                      <Stack.Item grow>
                        <ToggleRow
                          label="Свечение ануса"
                          value={!!part.subGlow}
                          action="toggle_emissive_part"
                          params={{ part: part.subGlowKey }}
                        />
                      </Stack.Item>
                      <Stack.Item>{paintButton('anus', 'Анус')}</Stack.Item>
                    </Stack>
                  );
                }
                return <Box key={key}>{renderField(key)}</Box>;
              })}
          </Box>
        ))}
      </SettingsGrid>

      {!!genitals.hasNeckfire && (
        <Box
          mt={1}
          p={1}
          style={{
            border: '1px solid rgba(255,255,255,0.15)',
            borderRadius: '2px',
          }}
        >
          <Box mb={1}>
            <Stack align="center">
              <Stack.Item grow>
                <b>Огонь шеи</b>
              </Stack.Item>
              <Stack.Item>
                <Button.Checkbox
                  className="CharacterSetup__icon-button"
                  icon={genitals.neckfire ? 'check' : 'times'}
                  checked={!!genitals.neckfire}
                  tooltip={genitals.neckfire ? 'Убрать' : 'Иметь'}
                  aria-label="Иметь: Огонь шеи"
                  onClick={() =>
                    act('set_feature', {
                      key: 'neckfire',
                      value: !genitals.neckfire,
                    })
                  }
                />
              </Stack.Item>
            </Stack>
          </Box>
          {!!genitals.neckfire && renderField('neckfire_color')}
        </Box>
      )}
    </Section>
  );
};
