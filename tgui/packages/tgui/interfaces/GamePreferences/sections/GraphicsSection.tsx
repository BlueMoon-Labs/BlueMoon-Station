import { useBackend } from '../../../backend';
import { Box, Button, ColorPicker, Dropdown, Input, Slider, Stack } from '../../../components';
import { PrefRow } from '../components/PrefRow';

type GraphicsData = {
  parallax: number;
  clientfps: number;
  ambient_occlusion: boolean;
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
  runechat_preview_available: boolean;
  hud_button_flashes: boolean;
  hud_toggle_color: string;
  view_pixelshift: boolean;
  lighting_blur: number;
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

const UI_STYLE_OPTIONS = ['Midnight', 'Retro', 'Plasmafire', 'Slimecore', 'Operative', 'Glass', 'Clockwork', 'Trasen-Knox', 'Detective', 'Liteweb', 'Corru'];

const GFX_TOGGLES: { key: string; label: string; flag: string; tooltip?: string }[] = [
  { key: 'ambient_occlusion', label: 'Объёмное затенение (AO)', flag: 'ambient_occlusion', tooltip: 'Эффект затенения в углах и стыках объектов для более реалистичной картинки. Влияет на производительность' },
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
  { key: 'chat_on_map', label: 'Руначат', flag: 'chat_on_map', tooltip: 'Показывать реплики персонажей непосредственно на карте, рядом с говорящим' },
  { key: 'chat_on_map_looc', label: 'Руначат для LOOC', flag: 'chat_on_map_looc', tooltip: 'Показывать LOOC-сообщения в руначате на карте (требует включённого руначата)' },
  { key: 'see_chat_non_mob', label: 'Руначат для не-мобов', flag: 'see_chat_non_mob', tooltip: 'Показывать руначат от объектов, структур и прочих не-мобов' },
  { key: 'see_chat_emotes', label: 'Руначат для эмоутов', flag: 'see_chat_emotes', tooltip: 'Показывать эмоуты (*действия) персонажей в руначате на карте' },
  { key: 'runechat_speech_fx', label: 'Эффекты речи над головой', flag: 'runechat_speech_fx', tooltip: 'Реплика над головой дрожит, качается, мерцает, тускнеет или меняет оттенок, если персонаж говорит пьяно, сквозь дрожь, при смерти, через помехи рации, шёпотом или в выбранной манере. LOOC и эмоуты идут без эффектов' },
  { key: 'mood_vignette', label: 'Виньетка плохого настроения', flag: 'mood_vignette', tooltip: 'Показывать затемнение экрана при низком уровне настроения и рассудка (всегда работает при депрессии)' },
];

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
  const selectedRunechatAnim = RUNECHAT_ANIM_OPTIONS.find(
    o => o.value === Number(data.runechat_anim ?? 1),
  )?.label || RUNECHAT_ANIM_OPTIONS[1].label;
  const selectedRunechatSize = RUNECHAT_SIZE_OPTIONS.find(
    o => o.value === Number(data.runechat_text_size ?? 1),
  )?.label || RUNECHAT_SIZE_OPTIONS[1].label;
  const selectedRunechatFont = RUNECHAT_FONT_OPTIONS.find(
    o => o.value === Number(data.runechat_font ?? 0),
  )?.label || RUNECHAT_FONT_OPTIONS[0].label;
  const runechatLifespan = Number(data.runechat_lifespan_percent ?? 100);
  const runechatPixelFont = Number(data.runechat_font ?? 0) === 1;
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
              Освещение
            </Box>
          </Box>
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
        </Box>
      </Stack.Item>
      <Stack.Item>
        <Stack align="center" fill className="GamePreferences__row">
          <Stack.Item grow basis={0}>
            <div className="GamePreferences__label">Анимация руначата</div>
            <div className="GamePreferences__hint">Как появляются сообщения над головами персонажей</div>
          </Stack.Item>
          <Stack.Item>
            <Dropdown
              width="160px"
              options={RUNECHAT_ANIM_OPTIONS.map(o => o.label)}
              selected={selectedRunechatAnim}
              onSelected={value => {
                const opt = RUNECHAT_ANIM_OPTIONS.find(o => o.label === value);
                if (opt) act('set_runechat_anim', { value: opt.value });
              }}
            />
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item>
        <Stack align="center" fill className="GamePreferences__row">
          <Stack.Item grow basis={0}>
            <div className="GamePreferences__label">Длительность руначата</div>
            <div className="GamePreferences__hint">Сколько реплика висит над головой, если её не вытеснили новые</div>
          </Stack.Item>
          <Stack.Item basis="160px">
            <Slider
              minValue={50}
              maxValue={300}
              step={25}
              stepPixelSize={12}
              value={runechatLifespan}
              format={value => `x${(value / 100).toFixed(2).replace(/\.?0+$/, '')}`}
              onChange={(_, value) => act('set_runechat_val', { flag: 'runechat_lifespan_percent', value })}
            />
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item>
        <Stack align="center" fill className="GamePreferences__row">
          <Stack.Item grow basis={0}>
            <div className="GamePreferences__label">Размер текста руначата</div>
            <div className="GamePreferences__hint">
              {runechatPixelFont
                ? 'Для Tiny5 размер не меняется'
                : 'Шёпот мельче обычной речи, кроме самого мелкого размера'}
            </div>
          </Stack.Item>
          <Stack.Item>
            <Dropdown
              width="160px"
              disabled={runechatPixelFont}
              options={RUNECHAT_SIZE_OPTIONS.map(o => o.label)}
              selected={selectedRunechatSize}
              onSelected={value => {
                const opt = RUNECHAT_SIZE_OPTIONS.find(o => o.label === value);
                if (opt) act('set_runechat_val', { flag: 'runechat_text_size', value: opt.value });
              }}
            />
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item>
        <Stack align="center" fill className="GamePreferences__row">
          <Stack.Item grow basis={0}>
            <div className="GamePreferences__label">Шрифт руначата</div>
            <div className="GamePreferences__hint">Tiny5 - пиксельный, у него один размер</div>
          </Stack.Item>
          <Stack.Item>
            <Dropdown
              width="160px"
              options={RUNECHAT_FONT_OPTIONS.map(o => o.label)}
              selected={selectedRunechatFont}
              onSelected={value => {
                const opt = RUNECHAT_FONT_OPTIONS.find(o => o.label === value);
                if (opt) act('set_runechat_val', { flag: 'runechat_font', value: opt.value });
              }}
            />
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
