import { useBackend } from '../../../backend';
import {
  Box,
  Button,
  Input,
  Section,
  Stack,
  Tooltip,
} from '../../../components';
import { TabDataMissing, TextAreaRow } from '../components';

interface FormattedFields {
  flavorText: string;
  nakedFlavorText: string;
  siliconFlavorText: string;
  speciesLore: string;
  oocNotes: string;
  securityRecords: string;
  medicalRecords: string;
}

interface BackgroundData extends FormattedFields {
  previewField?: keyof FormattedFields;
  previewHtml?: string;
  tasteText: string;
  smellText: string;
  deathgasp: string;
  headshots: (string | null)[];
  nakedHeadshots: (string | null)[];
  autoBorgHeadshot: boolean;
  headshotMaxLen: number;
  assPhoto: string;
  flavorMaxLen: number;
  tasteMaxLen: number;
  deathgaspMaxLen: number;
}

interface BackgroundContext {
  background: BackgroundData;
  defaultSlot: number;
}

const FORMAT_HINT =
  '*курсив*, !жирный!, -=ff0000 цвет =-, ## заголовок, ((мелкий текст))';

const PORTRAIT_HEADSHOT_TOOLTIP =
  'Хедшот для отображения миниатюрой 128х128p, при осмотре персонажа '
  + 'Для отображения обязателен формат .png/.jpeg/.jpg.';

const INSPECT_HEADSHOT_TOOLTIP =
  'Хедшот для миниатюр 40х40p, при осмотре персонажа. '
  + 'Для отображения обязателен формат .png/.jpeg/.jpg.';

const NSFW_INSPECT_HEADSHOT_TOOLTIP =
  'Хедшот для миниатюр 40х40p, при осмотре персонажа. '
  + 'Отображается при таких же условиях, как и в профиле персонажа. '
  + 'Для отображения обязателен формат .png/.jpeg/.jpg.';

const getHeadshotSlotMeta = (
  listKind: 'regular' | 'naked' | 'ass',
  index: number,
) => {
  if (listKind === 'regular') {
    if (index === 0) {
      return { label: 'Портретный хедшот', tooltip: PORTRAIT_HEADSHOT_TOOLTIP };
    }
    if (index === 1) {
      return { label: 'Хедшот осмотра 1', tooltip: INSPECT_HEADSHOT_TOOLTIP };
    }
    if (index === 2) {
      return { label: 'Хедшот осмотра 2', tooltip: INSPECT_HEADSHOT_TOOLTIP };
    }
  }
  if (listKind === 'naked') {
    if (index === 0) {
      return {
        label: 'NSFW хедшот осмотра 1',
        tooltip: NSFW_INSPECT_HEADSHOT_TOOLTIP,
      };
    }
    if (index === 1) {
      return {
        label: 'NSFW хедшот осмотра 2',
        tooltip: NSFW_INSPECT_HEADSHOT_TOOLTIP,
      };
    }
  }
  return null;
};

export const BackgroundTab = () => {
  const { act, data } = useBackend<BackgroundContext>();
  const background = data.background;

  if (!background) {
    return <TabDataMissing title="Предыстория" />;
  }

  const flavorLen = background.flavorMaxLen || 4096;
  const tasteLen = background.tasteMaxLen || 4096;
  const formattedField = (field: keyof FormattedFields) => ({
    value: background[field],
    tooltip: FORMAT_HINT,
    maxLength: flavorLen,
    preview: {
      html: background.previewField === field ? background.previewHtml : undefined,
      toggle: () => act('preview_background', { field, character_slot: data.defaultSlot }),
    },
  });

  return (
    <Stack fill>
      <Stack.Item grow basis={0} pr={2}>
        <Section fill scrollable title="Описания">
          <Button
            icon="question"
            content="Формат описания"
            mb={1}
            tooltip={FORMAT_HINT}
            onClick={() => act('format_help')}
          />
          <TextAreaRow
            label="Описание при осмотре"
            {...formattedField('flavorText')}
            action="set_flavor_text"
            height="150px"
            placeholder="Что видно, когда на персонажа смотрят"
            editField="flavor_text"
          />
          <TextAreaRow
            label="Описание без одежды"
            {...formattedField('nakedFlavorText')}
            action="set_naked_flavor_text"
            placeholder="Текст поверх обнажённого персонажа"
            editField="naked_flavor_text"
          />
          <TextAreaRow
            label="Описание силикона"
            {...formattedField('siliconFlavorText')}
            action="set_silicon_flavor_text"
            placeholder="Особенности корпуса борга"
            editField="silicon_flavor_text"
          />
          <TextAreaRow
            label="Описание вкуса"
            value={background.tasteText}
            action="set_taste"
            maxLength={tasteLen}
            placeholder="На вкус персонаж похож на... (узнаётся при облизывании *lick)"
            editField="taste"
          />
          <TextAreaRow
            label="Описание запаха"
            value={background.smellText}
            action="set_smell"
            maxLength={tasteLen}
            placeholder="Запах персонажа... (узнаётся при обнюхивании *sniff)"
            editField="smell"
          />
        </Section>
      </Stack.Item>

      <Stack.Item grow basis={0} pr={2}>
        <Section fill scrollable title="Предыстория и смерть">
          <Button
            icon="question"
            content="Формат описания"
            mb={1}
            tooltip={FORMAT_HINT}
            onClick={() => act('format_help')}
          />
          <TextAreaRow
            label="Предыстория вида"
            {...formattedField('speciesLore')}
            action="set_species_lore"
            placeholder="История и культура вашего вида"
            editField="species_lore"
          />
          <TextAreaRow
            label="OOC-заметки"
            {...formattedField('oocNotes')}
            action="set_ooc_notes"
            placeholder="Всегда видимые заметки о предпочтениях"
            editField="ooc_notes"
          />
          <TextAreaRow
            label="Эмоут смерти"
            value={background.deathgasp}
            action="set_deathgasp"
            maxLength={background.deathgaspMaxLen || 1024}
            height="80px"
            placeholder="Что произойдёт при смерти"
            editField="deathgasp"
          />
          <TextAreaRow
            label="Охранные записи"
            {...formattedField('securityRecords')}
            action="set_security_records"
            height="90px"
            placeholder="Что найдёт служба безопасности"
            editField="security_records"
          />
          <TextAreaRow
            label="Медицинские записи"
            {...formattedField('medicalRecords')}
            action="set_medical_records"
            height="90px"
            placeholder="Что найдёт медслужба"
            editField="medical_records"
          />
        </Section>
      </Stack.Item>

      <Stack.Item grow basis={0}>
        <Section fill scrollable title="Фотографии">
          <Button.Checkbox
            checked={!!background.autoBorgHeadshot}
            onClick={() => act('toggle_auto_borg_headshot')}
          >
            Автопортрет борга
          </Button.Checkbox>
          <Box color="label" mb={1}>
            При включённой настройке в профиле показывается только спрайт борга. Обычные хедшоты показываются, когда настройка отключена.
          </Box>
          <HeadshotGrid
            title="Фотографии"
            listKind="regular"
            slots={background.headshots}
            maxLength={background.headshotMaxLen || 400}
          />
          <HeadshotGrid
            title="Фотографии (NSFW)"
            listKind="naked"
            slots={background.nakedHeadshots}
            maxLength={background.headshotMaxLen || 400}
          />
          <HeadshotGrid
            title="Ass Shot"
            listKind="ass"
            single
            slots={[background.assPhoto || null]}
            maxLength={background.headshotMaxLen || 400}
          />
        </Section>
      </Stack.Item>
    </Stack>
  );
};

const HeadshotGrid = (props: {
  title: string;
  listKind: 'regular' | 'naked' | 'ass';
  slots: (string | null)[];
  maxLength: number;
  single?: boolean;
}) => {
  const { act } = useBackend<any>();
  const { title, listKind, slots, maxLength, single } = props;

  return (
    <Section title={title} mt={1}>
      <Stack vertical>
        {(slots || []).map((link, index) => {
          const slotMeta = getHeadshotSlotMeta(listKind, index);
          return (
            <Stack.Item
              key={index}
              style={{ width: '100%' }}
            >
              {slotMeta && (
                <Box bold mb={0.5}>
                  {slotMeta.label}
                  <Tooltip
                    content={<span className="Tooltip__text">{slotMeta.tooltip}</span>}
                  >
                    <Box as="span" color="label" ml={0.5} style={{ cursor: 'help' }}>
                      (?)
                    </Box>
                  </Tooltip>
                </Box>
              )}
              {link ? (
                <Box
                  style={{
                    display: 'flex',
                    width: '100%',
                    aspectRatio: '1',
                    alignItems: 'center',
                    justifyContent: 'center',
                    overflow: 'hidden',
                    border: '1px solid rgba(255, 255, 255, 0.12)',
                    borderRadius: '3px',
                    backgroundColor: 'rgba(0, 0, 0, 0.35)',
                  }}
                >
                  <Box
                    as="img"
                    src={link}
                    style={{
                      maxWidth: '100%',
                      maxHeight: '100%',
                      objectFit: 'contain',
                    }}
                  />
                </Box>
              ) : null}
              <Stack align="center" mt={link ? 1 : 0}>
                <Stack.Item grow>
                  <Input
                    fluid
                    maxLength={maxLength}
                    placeholder={single ? 'Ссылка' : `Ссылка ${index + 1}`}
                    value={link || ''}
                    onChange={(e, value) =>
                      act('set_headshot', {
                        list: listKind,
                        slot: index + 1,
                        url: value,
                      })
                    }
                  />
                </Stack.Item>
                <Stack.Item>
                  <Button
                    icon="times"
                    color="bad"
                    tooltip="Убрать фото"
                    disabled={!link}
                    onClick={() =>
                      act('set_headshot', {
                        list: listKind,
                        slot: index + 1,
                        url: '',
                      })
                    }
                  />
                </Stack.Item>
              </Stack>
            </Stack.Item>
          );
        })}
      </Stack>
    </Section>
  );
};
