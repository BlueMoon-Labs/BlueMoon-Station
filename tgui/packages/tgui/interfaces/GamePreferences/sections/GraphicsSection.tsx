import type { ReactNode } from 'react';

import { useBackend } from '../../../backend';
import { Box, Button, ColorPicker, Dropdown, Input, Slider, Stack } from '../../../components';
import { PrefRow } from '../components/PrefRow';

type GraphicsData = {
  parallax: number;
  clientfps: number;
  ambient_occlusion: boolean;
  ash_storm_particles: boolean;
  widescreen: boolean;
  fullscreen: boolean;
  fit_viewport: boolean;
  outline_enabled: boolean;
  outline_color: string;
  screentip_pref: boolean;
  screentip_color: string;
  screentip_images: boolean;
  tgui_fancy: boolean;
  tgui_lock: boolean;
  chat_on_map: boolean;
  chat_on_map_looc: boolean;
  see_chat_non_mob: boolean;
  see_chat_emotes: boolean;
  runechat_anim: number;
  runechat_speech_fx: boolean;
  runechat_lifespan_percent: number;
  runechat_text_size: number;
  runechat_font: number;
  runechat_backdrop: number;
  runechat_outline: number;
  runechat_outline_color: number;
  runechat_opacity: number;
  runechat_color_mode: number;
  runechat_custom_color: string;
  runechat_width: number;
  runechat_exit: number;
  runechat_stack_limit: number;
  runechat_show_whisper: boolean;
  runechat_show_self: boolean;
  runechat_show_icons: boolean;
  runechat_preview_available: boolean;
  hud_button_flashes: boolean;
  hud_toggle_color: string;
  view_pixelshift: boolean;
  lighting_blur: number;
  visibility_fade: number;
  visibility_transition: number;
  multiz_parallax: boolean;
  multiz_performance: number;
  lighting_brightness: number;
  lighting_lamp_brightness: number;
  lighting_bloom_intensity: number;
  lighting_quality: number;
  UI_style: string;
  mood_vignette: boolean;
};

const MULTIZ_DEPTH_OPTIONS = [
  { value: -1, label: 'Все этажи' },
  { value: 0, label: 'Только свой' },
  { value: 1, label: '1 этаж вниз' },
  { value: 2, label: '2 этажа вниз' },
];

const PARALLAX_OPTIONS = [
  { value: 0, label: 'Выкл.' },
  { value: 1, label: 'Низкий' },
  { value: 2, label: 'Средний' },
  { value: 3, label: 'Высокий' },
  { value: 4, label: 'Безумный' },
];

const FPS_OPTIONS = [
  { value: 0, label: 'По умолчанию' },
  { value: 60, label: '60' },
  { value: 120, label: '120' },
  { value: 240, label: '240' },
  { value: 360, label: '360' },
  { value: 480, label: '480' },
];

const LIGHTING_BLUR_OPTIONS = [
  { value: 0, label: '0' },
  { value: 1, label: '1' },
  { value: 2, label: '2' },
  { value: 3, label: '3' },
  { value: 4, label: '4' },
];

const VISIBILITY_FADE_OPTIONS = [
  'Выключено',
  'Слабое',
  'Среднее',
  'Сильное',
  'Максимальное',
];

const VISIBILITY_TRANSITION_OPTIONS = ['Выключено', '50 мс', '100 мс', '150 мс', '200 мс'];

const LIGHTING_QUALITY_OPTIONS = [
  { value: 1, label: 'Качественно' },
  { value: 0, label: 'Быстро' },
];

const RUNECHAT_ANIM_OPTIONS = [
  { value: 0, label: 'Без анимации' },
  { value: 1, label: 'Снизу вверх' },
  { value: 2, label: 'Печать текста' },
  { value: 3, label: 'Хлопок' },
  { value: 4, label: 'Выезд сбоку' },
  { value: 5, label: 'Падение с отскоком' },
  { value: 6, label: 'Вспышка' },
  { value: 7, label: 'Случайная' },
];

const RUNECHAT_SIZE_OPTIONS = [
  { value: 0, label: 'Мелкий' },
  { value: 1, label: 'Обычный' },
  { value: 2, label: 'Крупный' },
];

const RUNECHAT_FONT_OPTIONS = [
  { value: 0, label: 'Small Fonts' },
  { value: 1, label: 'Tiny5 (пиксельный)' },
];

const RUNECHAT_BACKDROP_OPTIONS = [
  { value: 0, label: 'Нет' },
  { value: 1, label: 'Тень' },
  { value: 2, label: 'Тёмная плашка' },
];

const RUNECHAT_OUTLINE_OPTIONS = [
  { value: 0, label: 'Без обводки' },
  { value: 1, label: '1 px' },
  { value: 2, label: '2 px' },
];

const RUNECHAT_OUTLINE_COLOR_OPTIONS = [
  { value: 0, label: 'Чёрная' },
  { value: 1, label: 'В тон текста' },
  { value: 2, label: 'Белая' },
];

const RUNECHAT_COLOR_MODE_OPTIONS = [
  { value: 0, label: 'По имени' },
  { value: 1, label: 'Свой цвет' },
  { value: 2, label: 'Приглушённый' },
];

const RUNECHAT_WIDTH_OPTIONS = [
  { value: 0, label: 'Узкая' },
  { value: 1, label: 'Обычная' },
  { value: 2, label: 'Широкая' },
];

const RUNECHAT_EXIT_OPTIONS = [
  { value: 0, label: 'Угасание' },
  { value: 1, label: 'Уплывает вверх' },
  { value: 2, label: 'Сжимается' },
  { value: 3, label: 'Рассеивается' },
];

const RUNECHAT_STACK_OPTIONS = [
  { value: 0, label: 'Без ограничения' },
  { value: 1, label: '1' },
  { value: 2, label: '2' },
  { value: 3, label: '3' },
  { value: 4, label: '4' },
  { value: 5, label: '5' },
];

type ToggleDef = { key: string; label: string; flag: string; tooltip?: string };

const RUNECHAT_SHOW_TOGGLES: ToggleDef[] = [
  { key: 'chat_on_map_looc', label: 'LOOC', flag: 'chat_on_map_looc', tooltip: 'LOOC-сообщения над головой мелким текстом' },
  { key: 'see_chat_emotes', label: 'Эмоуты', flag: 'see_chat_emotes', tooltip: 'Действия персонажей (*эмоуты) над головой' },
  { key: 'runechat_show_whisper', label: 'Шёпот', flag: 'runechat_show_whisper', tooltip: 'Шёпот над головой. В чате он виден всегда' },
  { key: 'runechat_show_self', label: 'Свои реплики', flag: 'runechat_show_self', tooltip: 'Ваши собственные слова и эмоуты над вашим персонажем. Пример реплики показывается всегда' },
  { key: 'see_chat_non_mob', label: 'Машины и предметы', flag: 'see_chat_non_mob', tooltip: 'Реплики автоматов, машин, предметов и прочих не-мобов' },
  { key: 'runechat_show_icons', label: 'Значки языка и рации', flag: 'runechat_show_icons', tooltip: 'Значок языка и значок рации перед репликой' },
  { key: 'runechat_speech_fx', label: 'Эффекты речи', flag: 'runechat_speech_fx', tooltip: 'Реплика над головой показывает состояние говорящего: качается - сильно пьян или заплетается язык; дрожит - замёрз, трясёт или злится; вздрагивает - крик; подпрыгивает - весёлый тон; мигает - запыхался, помехи рации или сбой синтетика; тускнеет и опускается - засыпает, грустит или при смерти; вспыхивает красным - боль. Манера речи даёт те же эффекты. LOOC и эмоуты идут без эффектов' },
];

const UI_STYLE_OPTIONS = ['Midnight', 'Retro', 'Plasmafire', 'Slimecore', 'Operative', 'Glass', 'Clockwork', 'Trasen-Knox', 'Detective', 'Liteweb', 'Corru'];

const GFX_TOGGLES: ToggleDef[] = [
  { key: 'blink_display', label: 'Моргание век', flag: 'blink_display', tooltip: 'Показывать анимацию моргания век у персонажей, которыми вы управляете' },
  { key: 'ambient_occlusion', label: 'Объёмное затенение (AO)', flag: 'ambient_occlusion', tooltip: 'Эффект затенения в углах и стыках объектов для более реалистичной картинки. Влияет на производительность' },
  { key: 'ash_storm_particles', label: 'Частицы пепельной бури', flag: 'ash_storm_particles', tooltip: 'Показывать летящий пепел и искры на Лаваленде. Если падает FPS, отключите эту опцию. Сама буря останется видна.' },
  { key: 'multiz_parallax', label: 'Глубина нижних этажей', flag: 'multiz_parallax', tooltip: 'Сжимать этажи, которые видно в дыру в полу. Это и даёт ощущение высоты; выключите, если укачивает' },
  { key: 'widescreen', label: 'Широкоэкранный режим', flag: 'widescreen' },
  { key: 'fullscreen', label: 'Полноэкранный режим', flag: 'fullscreen' },
  { key: 'fit_viewport', label: 'Подгонка экрана', flag: 'fit_viewport', tooltip: 'Автоматически подгонять размер игрового окна под разрешение монитора' },
  { key: 'outline_enabled', label: 'Контур', flag: 'outline_enabled', tooltip: 'Подсвечивать контуры объектов при наведении курсора' },
  { key: 'view_pixelshift', label: 'Сдвигать вид при pixelshift', flag: 'view_pixelshift', tooltip: 'Автоматически сдвигать экран при использовании pixel-сдвига (наклон, тряска)' },
  { key: 'screentip_pref', label: 'Подсказки на экране', flag: 'screentip_pref', tooltip: 'Показывать названия объектов и кнопки взаимодействия в верхней части экрана' },
  { key: 'screentip_images', label: 'Подсказки с изображениями', flag: 'screentip_images', tooltip: 'Показывать иконки действий в подсказках на экране (требует включённой опции «Подсказки на экране»)' },
  { key: 'tgui_fancy', label: 'Украшенный стиль TGUI', flag: 'tgui_fancy', tooltip: 'Использовать стилизованное оформление окон TGUI с закруглениями и тенями. Требует перезапуска клиента' },
  { key: 'tgui_lock', label: 'Блокировка окон TGUI', flag: 'tgui_lock', tooltip: 'Заблокировать возможность перемещать и изменять размер окон TGUI' },
  { key: 'hud_button_flashes', label: 'Мигание кнопок HUD', flag: 'hud_button_flashes', tooltip: 'Анимировать мигание кнопок в интерфейсе при переключении состояний' },
  { key: 'mood_vignette', label: 'Виньетка плохого настроения', flag: 'mood_vignette', tooltip: 'Показывать затемнение экрана при низком уровне настроения и рассудка (всегда работает при депрессии)' },
];

const GroupBox = (props: { title: string; children: ReactNode }) => (
  <Box
    style={{
      border: '1px solid rgba(150, 150, 150, 0.18)',
      borderRadius: '6px',
      padding: '10px 14px 8px 14px',
      background: 'rgba(255, 255, 255, 0.015)',
    }}
  >
    <Box
      mb={1.2}
      style={{
        display: 'flex',
        alignItems: 'center',
        gap: '8px',
        paddingBottom: '6px',
        borderBottom: '1px solid rgba(150, 150, 150, 0.12)',
      }}
    >
      <Box
        style={{
          width: '3px',
          height: '14px',
          background: '#6da6ff',
          borderRadius: '2px',
          opacity: 0.85,
        }}
      />
      <Box
        style={{
          fontWeight: '600',
          fontSize: '11px',
          letterSpacing: '1px',
          textTransform: 'uppercase',
          color: '#6da6ff',
        }}
      >
        {props.title}
      </Box>
    </Box>
    {props.children}
  </Box>
);

const SubTitle = (props: { children: ReactNode }) => (
  <Stack.Item>
    <Box mt={0.8} style={{ fontWeight: '600', opacity: 0.75 }}>
      {props.children}
    </Box>
  </Stack.Item>
);

type Option = { value: number; label: string };

type DropdownRowProps = {
  label: string;
  hint: string;
  options: Option[];
  value: number;
  disabled?: boolean;
  onSelect: (value: number) => void;
};

const DropdownRow = (props: DropdownRowProps) => {
  const { label, hint, options, value, disabled, onSelect } = props;
  const selected = options.find(o => o.value === value)?.label || options[0].label;
  return (
    <Stack.Item>
      <Stack align="center" fill className="GamePreferences__row">
        <Stack.Item grow basis={0}>
          <div className="GamePreferences__label">{label}</div>
          <div className="GamePreferences__hint">{hint}</div>
        </Stack.Item>
        <Stack.Item>
          <Dropdown
            width="160px"
            disabled={disabled}
            options={options.map(o => o.label)}
            selected={selected}
            onSelected={picked => {
              const opt = options.find(o => o.label === picked);
              if (opt) onSelect(opt.value);
            }}
          />
        </Stack.Item>
      </Stack>
    </Stack.Item>
  );
};

const RunechatSettings = () => {
  const { act, data } = useBackend<GraphicsData>();
  const setVal = (flag: string) => (value: number) => act('set_runechat_val', { flag, value });
  const pixelFont = Number(data.runechat_font ?? 0) === 1;
  const outline = Number(data.runechat_outline ?? 1);
  const colorMode = Number(data.runechat_color_mode ?? 0);
  const customColor = data.runechat_custom_color || '#ffffff';
  const half = Math.ceil(RUNECHAT_SHOW_TOGGLES.length / 2);
  const toggleRow = ({ key, label, flag, tooltip }: ToggleDef) => (
    <PrefRow
      key={key}
      label={label}
      checked={data[key]}
      tooltip={tooltip}
      onClick={() => act('toggle_gfx', { flag })}
    />
  );

  return (
    <GroupBox title="Руначат">
      <Stack vertical>
        <PrefRow
          label="Реплики над головой"
          checked={data.chat_on_map}
          hint="Реплики персонажей на карте, над говорящим. Если выключить, остальные настройки руначата не действуют"
          onClick={() => act('toggle_gfx', { flag: 'chat_on_map' })}
        />
        <SubTitle>Появление и уход</SubTitle>
        <DropdownRow
          label="Появление"
          hint="Как реплика появляется над головой. Рывок крика и движение по состоянию говорящего выключаются отдельно - «Эффекты речи» в разделе «Что показывать»"
          options={RUNECHAT_ANIM_OPTIONS}
          value={Number(data.runechat_anim ?? 1)}
          onSelect={value => act('set_runechat_anim', { value })}
        />
        <DropdownRow
          label="Уход"
          hint="Как реплика исчезает, когда её время вышло или её вытеснили новые"
          options={RUNECHAT_EXIT_OPTIONS}
          value={Number(data.runechat_exit ?? 0)}
          onSelect={setVal('runechat_exit')}
        />
        <Stack.Item>
          <Stack align="center" fill className="GamePreferences__row">
            <Stack.Item grow basis={0}>
              <div className="GamePreferences__label">Длительность</div>
              <div className="GamePreferences__hint">Сколько реплика висит над головой, если её не вытеснили новые</div>
            </Stack.Item>
            <Stack.Item basis="160px">
              <Slider
                minValue={50}
                maxValue={300}
                step={25}
                stepPixelSize={12}
                value={Number(data.runechat_lifespan_percent ?? 100)}
                format={value => `x${(value / 100).toFixed(2).replace(/\.?0+$/, '')}`}
                onChange={(_, value) => act('set_runechat_val', { flag: 'runechat_lifespan_percent', value })}
              />
            </Stack.Item>
          </Stack>
        </Stack.Item>
        <DropdownRow
          label="Реплик над одной головой"
          hint="Сколько реплик держать над говорящим одновременно. Лишние старые сразу уходят"
          options={RUNECHAT_STACK_OPTIONS}
          value={Number(data.runechat_stack_limit ?? 0)}
          onSelect={setVal('runechat_stack_limit')}
        />
        <SubTitle>Текст</SubTitle>
        <DropdownRow
          label="Размер текста"
          hint={pixelFont ? 'Для Tiny5 размер не меняется' : 'Шёпот мельче обычной речи, кроме самого мелкого размера'}
          options={RUNECHAT_SIZE_OPTIONS}
          value={Number(data.runechat_text_size ?? 1)}
          disabled={pixelFont}
          onSelect={setVal('runechat_text_size')}
        />
        <DropdownRow
          label="Шрифт"
          hint="Tiny5 - пиксельный, у него один размер"
          options={RUNECHAT_FONT_OPTIONS}
          value={Number(data.runechat_font ?? 0)}
          onSelect={setVal('runechat_font')}
        />
        <DropdownRow
          label="Ширина реплики"
          hint="Узкая 64 px, обычная 96 px, широкая 128 px. Длинная реплика переносится на новые строки"
          options={RUNECHAT_WIDTH_OPTIONS}
          value={Number(data.runechat_width ?? 1)}
          onSelect={setVal('runechat_width')}
        />
        <DropdownRow
          label="Цвет текста"
          hint="По имени - у каждого говорящего свой цвет. Приглушённый - те же цвета, но бледнее. Свой - один цвет для всех"
          options={RUNECHAT_COLOR_MODE_OPTIONS}
          value={colorMode}
          onSelect={setVal('runechat_color_mode')}
        />
        {colorMode === 1 && (
          <Stack.Item>
            <Stack align="center" fill className="GamePreferences__row">
              <Stack.Item grow basis={0}>
                <div className="GamePreferences__label">Свой цвет</div>
                <div className="GamePreferences__hint">Курсив и эмоуты чуть темнее этого цвета</div>
              </Stack.Item>
              <Stack.Item>
                <ColorPicker
                  value={/^#[0-9a-fA-F]{6}$/.test(customColor) ? customColor : '#ffffff'}
                  width="22px"
                  height="22px"
                  tooltip="Свой цвет"
                  onCommit={value => act('set_runechat_color', { value })}
                />
              </Stack.Item>
              <Stack.Item shrink={0} basis="80px">
                <Input
                  width="80px"
                  value={customColor}
                  onChange={(e, value) => act('set_runechat_color', { value })}
                />
              </Stack.Item>
            </Stack>
          </Stack.Item>
        )}
        <SubTitle>Читаемость</SubTitle>
        <DropdownRow
          label="Подложка"
          hint="Тень ложится под буквы, плашка - тёмный прямоугольник под всей репликой"
          options={RUNECHAT_BACKDROP_OPTIONS}
          value={Number(data.runechat_backdrop ?? 0)}
          onSelect={setVal('runechat_backdrop')}
        />
        <DropdownRow
          label="Обводка"
          hint="Контур вокруг букв. Без него текст тоньше, но теряется на светлом полу"
          options={RUNECHAT_OUTLINE_OPTIONS}
          value={outline}
          onSelect={setVal('runechat_outline')}
        />
        <DropdownRow
          label="Цвет обводки"
          hint={outline === 0 ? 'Обводка выключена' : '«В тон текста» - тёмный оттенок цвета самой реплики'}
          options={RUNECHAT_OUTLINE_COLOR_OPTIONS}
          value={Number(data.runechat_outline_color ?? 0)}
          disabled={outline === 0}
          onSelect={setVal('runechat_outline_color')}
        />
        <Stack.Item>
          <Stack align="center" fill className="GamePreferences__row">
            <Stack.Item grow basis={0}>
              <div className="GamePreferences__label">Непрозрачность</div>
              <div className="GamePreferences__hint">Шёпот, грусть и приглушённая речь станут ещё прозрачнее</div>
            </Stack.Item>
            <Stack.Item basis="160px">
              <Slider
                minValue={40}
                maxValue={100}
                step={10}
                stepPixelSize={20}
                value={Number(data.runechat_opacity ?? 100)}
                format={value => `${value}%`}
                onChange={(_, value) => act('set_runechat_val', { flag: 'runechat_opacity', value })}
              />
            </Stack.Item>
          </Stack>
        </Stack.Item>
        <SubTitle>Что показывать</SubTitle>
        <Stack.Item>
          <Stack fill>
            <Stack.Item basis="50%">
              <Stack vertical>{RUNECHAT_SHOW_TOGGLES.slice(0, half).map(toggleRow)}</Stack>
            </Stack.Item>
            <Stack.Item basis="50%">
              <Stack vertical>{RUNECHAT_SHOW_TOGGLES.slice(half).map(toggleRow)}</Stack>
            </Stack.Item>
          </Stack>
        </Stack.Item>
        <Stack.Item>
          <Stack align="center" fill className="GamePreferences__row">
            <Stack.Item grow basis={0}>
              <div className="GamePreferences__label">Пример реплики</div>
              <div className="GamePreferences__hint">
                {data.runechat_preview_available
                  ? 'Реплика с текущими настройками появится над вашим персонажем, её увидите только вы'
                  : 'Доступно, когда персонаж на карте'}
              </div>
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="comment"
                width="160px"
                textAlign="center"
                disabled={!data.runechat_preview_available}
                onClick={() => act('runechat_preview')}
              >
                Показать пример
              </Button>
            </Stack.Item>
          </Stack>
        </Stack.Item>
      </Stack>
    </GroupBox>
  );
};

export const GraphicsSection = (props) => {
  const { act, data } = useBackend<GraphicsData>();
  const parallaxValue = Number(data.parallax ?? 4);
  const selectedParallax = PARALLAX_OPTIONS.find(o => o.value === parallaxValue)?.label
    || PARALLAX_OPTIONS[4].label;
  const fpsValue = Number(data.clientfps ?? 120);
  const selectedFps = FPS_OPTIONS.find(o => o.value === fpsValue)?.label || '120';
  const selectedBlur = LIGHTING_BLUR_OPTIONS.find(o => o.value === Number(data.lighting_blur ?? 3));
  const selectedQuality = LIGHTING_QUALITY_OPTIONS.find(o => o.value === Number(data.lighting_quality ?? 1))?.label || 'Качественно';
  const isFastMode = Number(data.lighting_quality ?? 1) === 0;
  const selectedDepth = MULTIZ_DEPTH_OPTIONS.find(o => o.value === Number(data.multiz_performance ?? -1));
  const selectedUiStyle = UI_STYLE_OPTIONS.includes(data.UI_style) ? data.UI_style : 'Operative';

  const mid = Math.ceil(GFX_TOGGLES.length / 2);
  const leftCol = GFX_TOGGLES.slice(0, mid);
  const rightCol = GFX_TOGGLES.slice(mid);

  const colorRow = (label: string, color: string, flag: string, tooltip?: string) => {
    const safeColor = /^#[0-9a-fA-F]{6}$/.test(color) ? color : '#000000';
    return (
      <Stack.Item>
        <Stack align="center" fill className="GamePreferences__row">
          <Stack.Item grow basis={0}>
            <div className="GamePreferences__label">{label}</div>
            {tooltip && <div className="GamePreferences__hint">{tooltip}</div>}
          </Stack.Item>
          <Stack.Item>
            <ColorPicker
              value={safeColor}
              width="22px"
              height="22px"
              tooltip={label}
              onCommit={value => act('set_gfx_val', { flag, value })}
            />
          </Stack.Item>
          <Stack.Item shrink={0} basis="80px">
            <Input
              width="80px"
              value={color}
              onChange={(e, value) => act('set_gfx_val', { flag, value })}
            />
          </Stack.Item>
        </Stack>
      </Stack.Item>
    );
  };

  const renderRow = ({ key, label, flag, tooltip }) => (
    <PrefRow
      key={key}
      label={label}
      checked={data[key]}
      tooltip={tooltip}
      onClick={() => act('toggle_gfx', { flag })}
    />
  );

  return (
    <Stack vertical>
      <Stack.Item>
        <Stack align="center" fill className="GamePreferences__row">
          <Stack.Item grow basis={0}>
            <div className="GamePreferences__label">Параллакс</div>
            <div className="GamePreferences__hint">Эффект глубины космоса при движении. Влияет на производительность</div>
          </Stack.Item>
          <Stack.Item>
            <Dropdown
              width="160px"
              options={PARALLAX_OPTIONS.map(o => o.label)}
              selected={selectedParallax}
              onSelected={value => {
                const opt = PARALLAX_OPTIONS.find(o => o.label === value);
                if (opt) act('set_parallax', { value: opt.value });
              }}
            />
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item>
        <Stack align="center" fill className="GamePreferences__row">
          <Stack.Item grow basis={0}>
            <div className="GamePreferences__label">FPS (частота кадров)</div>
          </Stack.Item>
          <Stack.Item>
            <Dropdown
              width="160px"
              options={FPS_OPTIONS.map(o => o.label)}
              selected={selectedFps}
              onSelected={value => {
                const opt = FPS_OPTIONS.find(o => o.label === value);
                if (opt) act('set_clientfps', { value: opt.value });
              }}
            />
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item>
        <Stack align="center" fill className="GamePreferences__row">
          <Stack.Item grow basis={0}>
            <div className="GamePreferences__label">Стиль UI</div>
          </Stack.Item>
          <Stack.Item>
            <Dropdown
              width="160px"
              options={UI_STYLE_OPTIONS}
              selected={selectedUiStyle}
              onSelected={value => act('set_ui_pref', { flag: 'UI_style', value })}
            />
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item>
        <GroupBox title="Освещение">
          <Stack vertical>
            <Stack.Item>
              <Stack align="center" fill className="GamePreferences__row">
                <Stack.Item grow basis={0}>
                  <div className="GamePreferences__label">Качество освещения</div>
                  <div className="GamePreferences__hint">Быстро - просто, Качественно - красиво</div>
                </Stack.Item>
                <Stack.Item>
                  <Dropdown
                    width="160px"
                    options={LIGHTING_QUALITY_OPTIONS.map(o => o.label)}
                    selected={selectedQuality}
                    onSelected={value => {
                      const opt = LIGHTING_QUALITY_OPTIONS.find(o => o.label === value);
                      if (opt) act('set_gfx_val', { flag: 'lighting_quality', value: opt.value });
                    }}
                  />
                </Stack.Item>
              </Stack>
            </Stack.Item>
            <Stack.Item>
              <Stack align="center" fill className="GamePreferences__row">
                <Stack.Item grow basis={0}>
                  <div className="GamePreferences__label" style={{ opacity: isFastMode ? 0.5 : 1, color: isFastMode ? '#6e6e6e' : undefined }}>Размытие</div>
                  <div className="GamePreferences__hint" style={{ color: isFastMode ? '#6e6e6e' : undefined }}>Мягкость света и ореолы ламп, 0 - без них</div>
                </Stack.Item>
                <Stack.Item style={{ opacity: isFastMode ? 0.45 : 1 }}>
                  <Dropdown
                    width="160px"
                    options={LIGHTING_BLUR_OPTIONS.map(o => o.label)}
                    selected={selectedBlur?.label || '3'}
                    onSelected={value => {
                      if (isFastMode) return;
                      const opt = LIGHTING_BLUR_OPTIONS.find(o => o.label === value);
                      if (opt) act('set_gfx_val', { flag: 'lighting_blur', value: opt.value });
                    }}
                  />
                </Stack.Item>
              </Stack>
            </Stack.Item>
            <Stack.Item>
              <Stack align="center" fill className="GamePreferences__row">
                <Stack.Item grow basis={0}>
                  <div className="GamePreferences__label">Затемнение границ видимости</div>
                  <div className="GamePreferences__hint">Плавно затемняет край видимой области. Выключите, чтобы вернуть чёткие границы тайлов.</div>
                </Stack.Item>
                <Stack.Item>
                  <Dropdown
                    width="160px"
                    options={VISIBILITY_FADE_OPTIONS}
                    selected={VISIBILITY_FADE_OPTIONS[data.visibility_fade ?? 3]}
                    onSelected={label => {
                      const value = VISIBILITY_FADE_OPTIONS.indexOf(label);
                      if (value >= 0) act('set_gfx_val', { flag: 'visibility_fade', value });
                    }}
                  />
                </Stack.Item>
              </Stack>
            </Stack.Item>
            <Stack.Item>
              <Stack align="center" fill className="GamePreferences__row">
                <Stack.Item grow basis={0}>
                  <div className="GamePreferences__label">Плавность изменения видимости</div>
                  <div className="GamePreferences__hint">Время перехода при каждом шаге. Чем дольше переход, тем плавнее меняется тень у края обзора.</div>
                </Stack.Item>
                <Stack.Item>
                  <Dropdown
                    width="160px"
                    options={VISIBILITY_TRANSITION_OPTIONS}
                    selected={VISIBILITY_TRANSITION_OPTIONS[data.visibility_transition ?? 2]}
                    onSelected={label => {
                      const value = VISIBILITY_TRANSITION_OPTIONS.indexOf(label);
                      if (value >= 0) act('set_gfx_val', { flag: 'visibility_transition', value });
                    }}
                  />
                </Stack.Item>
              </Stack>
            </Stack.Item>
            <Stack.Item>
              <Stack align="center" fill className="GamePreferences__row">
                <Stack.Item grow basis={0}>
                  <div className="GamePreferences__label" style={{ opacity: isFastMode ? 0.5 : 1, color: isFastMode ? '#6e6e6e' : undefined }}>Яркость</div>
                  <div className="GamePreferences__hint" style={{ color: isFastMode ? '#6e6e6e' : undefined }}>Общая яркость</div>
                </Stack.Item>
                <Stack.Item basis="160px" style={{ opacity: isFastMode ? 0.45 : 1 }}>
                  <Slider
                    minValue={0}
                    maxValue={100}
                    step={1}
                    stepPixelSize={2}
                    value={Number(data.lighting_brightness ?? 50)}
                    ranges={{
                      good: [40, 60],
                      yellow: [25, 75],
                      orange: [10, 90],
                    }}
                    onChange={(_, value) => { if (!isFastMode) act('set_gfx_val', { flag: 'lighting_brightness', value }); }}
                  />
                </Stack.Item>
              </Stack>
            </Stack.Item>
            <Stack.Item>
              <Stack align="center" fill className="GamePreferences__row">
                <Stack.Item grow basis={0}>
                  <div className="GamePreferences__label" style={{ opacity: isFastMode ? 0.5 : 1, color: isFastMode ? '#6e6e6e' : undefined }}>Яркость ламп</div>
                  <div className="GamePreferences__hint" style={{ color: isFastMode ? '#6e6e6e' : undefined }}>Свет ламп</div>
                </Stack.Item>
                <Stack.Item basis="160px" style={{ opacity: isFastMode ? 0.45 : 1 }}>
                  <Slider
                    minValue={0}
                    maxValue={100}
                    step={1}
                    stepPixelSize={2}
                    value={Number(data.lighting_lamp_brightness ?? 50)}
                    ranges={{
                      good: [40, 60],
                      yellow: [25, 75],
                      orange: [10, 90],
                    }}
                    onChange={(_, value) => { if (!isFastMode) act('set_gfx_val', { flag: 'lighting_lamp_brightness', value }); }}
                  />
                </Stack.Item>
              </Stack>
            </Stack.Item>
            <Stack.Item>
              <Stack align="center" fill className="GamePreferences__row">
                <Stack.Item grow basis={0}>
                  <div className="GamePreferences__label" style={{ opacity: isFastMode ? 0.5 : 1, color: isFastMode ? '#6e6e6e' : undefined }}>Блум</div>
                  <div className="GamePreferences__hint" style={{ color: isFastMode ? '#6e6e6e' : undefined }}>Свечение ламп</div>
                </Stack.Item>
                <Stack.Item basis="160px" style={{ opacity: isFastMode ? 0.45 : 1 }}>
                  <Slider
                    minValue={0}
                    maxValue={200}
                    step={1}
                    stepPixelSize={1}
                    value={Number(data.lighting_bloom_intensity ?? 70)}
                    ranges={{
                      good: [50, 90],
                      yellow: [20, 130],
                      orange: [0, 170],
                    }}
                    onChange={(_, value) => { if (!isFastMode) act('set_gfx_val', { flag: 'lighting_bloom_intensity', value }); }}
                  />
                </Stack.Item>
              </Stack>
            </Stack.Item>
          </Stack>
        </GroupBox>
      </Stack.Item>
      <Stack.Item>
        <RunechatSettings />
      </Stack.Item>
      <Stack.Item>
        <Stack fill align="center">
          <Stack.Item grow>
            <div className="GamePreferences__label">Глубина мульти-Z</div>
            <div className="GamePreferences__hint">Сколько этажей видно в дыры в полу. Глубже - чёрная пустота, зато клиенту легче</div>
          </Stack.Item>
          <Stack.Item>
            <Dropdown
              width="160px"
              options={MULTIZ_DEPTH_OPTIONS.map(o => o.label)}
              selected={selectedDepth?.label || 'Все этажи'}
              onSelected={value => {
                const opt = MULTIZ_DEPTH_OPTIONS.find(o => o.label === value);
                if (opt) act('set_gfx_val', { flag: 'multiz_performance', value: opt.value });
              }}
            />
          </Stack.Item>
        </Stack>
      </Stack.Item>
      {colorRow('Цвет контура', data.outline_color || '#6086A0', 'outline_color',
        'Цвет свечения вокруг объектов, на которые наведён курсор. Виден в игровом мире вокруг кнопок, шкафов, дверей и прочих объектов интерфейса')}
      {colorRow('Цвет подсказок', data.screentip_color || '#ac10b5', 'screentip_color')}
      {colorRow('Цвет мигания HUD', data.hud_toggle_color || '#ffa5dc', 'hud_toggle_color')}
      <Stack.Item>
        <Stack fill>
          <Stack.Item basis="50%">
            <Stack vertical>{leftCol.map(renderRow)}</Stack>
          </Stack.Item>
          <Stack.Item basis="50%">
            <Stack vertical>{rightCol.map(renderRow)}</Stack>
          </Stack.Item>
        </Stack>
      </Stack.Item>
    </Stack>
  );
};
