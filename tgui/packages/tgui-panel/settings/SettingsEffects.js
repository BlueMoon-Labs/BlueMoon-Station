import { useDispatch, useSelector } from 'common/redux';
import { Fragment, useState } from 'react';
import { Box, Button, Divider, Section, Stack } from 'tgui/components';

import { getBlockFxClasses, SETTLE_KEEP } from '../chat/messageFx';
import { updateSettings } from './actions';
import { ChatPreview, getPreviewRootClasses } from './ChatPreview';
import { GAME_EFFECTS } from './constants';
import { selectSettings } from './selectors';

const SETTLE_TOOLTIP = 'Анимации у сообщений старше последних '
  + SETTLE_KEEP + ' останавливаются - меньше нагрузки на видеокарту.'
  + ' Выключите, если хотите, чтобы вся история продолжала анимироваться.';

// Кнопка без своего оформления: образец выглядит как строка чата.
const SAMPLE_STYLE = {
  display: 'block',
  width: '100%',
  margin: 0,
  padding: 0,
  border: 0,
  background: 'none',
  color: 'inherit',
  font: 'inherit',
  textAlign: 'left',
  cursor: 'pointer',
};

let sampleFx = null;

// Блочные классы образцов - тем же правилом, что у рендерера.
const getSampleFx = id => {
  if (!sampleFx) {
    sampleFx = {};
    for (const effect of GAME_EFFECTS) {
      const node = document.createElement('div');
      node.innerHTML = effect.sample;
      sampleFx[effect.id] = getBlockFxClasses(node)
        .map(cls => ' ' + cls).join('');
    }
  }
  return sampleFx[id];
};

// whole - общий флажок группы.
const EFFECT_GROUPS = [
  { title: 'Состояния', effects: GAME_EFFECTS.filter(effect => !effect.manner) },
  {
    title: 'Манеры отыгрыша',
    effects: GAME_EFFECTS.filter(effect => effect.manner),
    whole: 'Включить или выключить все манеры отыгрыша разом',
  },
];

const toggledEffects = (effects, ids, on) => {
  const next = { ...effects };
  for (const id of ids) {
    if (on) {
      delete next[id];
    }
    else {
      next[id] = false;
    }
  }
  return next;
};

export const SettingsEffects = props => {
  const {
    gameEffects,
    gameEffectsEnabled,
    settleOldAnimations,
  } = useSelector(selectSettings);
  const dispatch = useDispatch();
  // Новый key пересоздаёт образец, и его анимация идёт сначала.
  const [replays, setReplays] = useState({});
  const allOn = gameEffectsEnabled !== false;
  const isOn = effect => gameEffects?.[effect.id] !== false;
  const rootClass = getPreviewRootClasses({
    chatStyle: 'classic',
    gameEffects,
    gameEffectsEnabled,
  });
  const effectRow = effect => {
    const on = isOn(effect);
    return (
      <Stack key={effect.id} align="center" mb={0.5}>
        <Stack.Item basis="13em" shrink={0}>
          <Button.Checkbox
            checked={on}
            disabled={!allOn}
            tooltip={effect.tooltip}
            onClick={() => dispatch(updateSettings({
              gameEffects: toggledEffects(gameEffects, [effect.id], !on),
            }))}>
            {effect.name}
          </Button.Checkbox>
        </Stack.Item>
        <Stack.Item grow basis={0} style={{ minWidth: 0 }}>
          <button
            type="button"
            key={replays[effect.id] || 0}
            className={'ChatMessage' + getSampleFx(effect.id)}
            title="Нажмите, чтобы повторить"
            style={SAMPLE_STYLE}
            onClick={() => setReplays({
              ...replays,
              [effect.id]: (replays[effect.id] || 0) + 1,
            })}
            // eslint-disable-next-line react/no-danger -- образцы: константы GAME_EFFECTS, не ввод игрока
            dangerouslySetInnerHTML={{ __html: effect.sample }}
          />
        </Stack.Item>
      </Stack>
    );
  };
  const groupHeader = group => {
    if (!group.whole) {
      return (
        <Box bold color="label" my={0.5}>
          {group.title}
        </Box>
      );
    }
    const on = group.effects.every(isOn);
    return (
      <Box my={0.5}>
        <Button.Checkbox
          checked={on}
          disabled={!allOn}
          tooltip={group.whole}
          onClick={() => dispatch(updateSettings({
            gameEffects: toggledEffects(gameEffects,
              group.effects.map(effect => effect.id), !on),
          }))}>
          <Box inline bold>
            {group.title}
          </Box>
        </Button.Checkbox>
      </Box>
    );
  };
  return (
    <Section>
      <Box color="label" mb={1}>
        Текст в чате отражает состояние персонажей: дрожь, опьянение,
        помехи рации и т.п., а также манеру речи, которую игрок выбрал
        для отыгрыша. Каждый эффект можно выключить - тогда он
        показывается обычным текстом. Нажмите на образец, чтобы
        повторить его анимацию.
      </Box>
      <Box>
        <Button.Checkbox
          checked={allOn}
          onClick={() => dispatch(updateSettings({
            gameEffectsEnabled: !allOn,
          }))}>
          Игровые эффекты текста
        </Button.Checkbox>
      </Box>
      <Box>
        <Button.Checkbox
          checked={settleOldAnimations !== false}
          tooltip={SETTLE_TOOLTIP}
          onClick={() => dispatch(updateSettings({
            settleOldAnimations: settleOldAnimations === false,
          }))}>
          Гасить анимации старых сообщений
        </Button.Checkbox>
      </Box>
      <Divider />
      <div
        className={rootClass + ' SettingsEffects__samples'}
        style={{ overflow: 'hidden' }}>
        {EFFECT_GROUPS.map(group => (
          <Fragment key={group.title}>
            {groupHeader(group)}
            {group.effects.map(effectRow)}
          </Fragment>
        ))}
      </div>
      <Divider />
      <ChatPreview />
      <Divider />
      <Button
        icon="undo"
        onClick={() => dispatch(updateSettings({
          gameEffects: {},
          gameEffectsEnabled: true,
          settleOldAnimations: true,
        }))}>
        Сбросить эффекты
      </Button>
    </Section>
  );
};
