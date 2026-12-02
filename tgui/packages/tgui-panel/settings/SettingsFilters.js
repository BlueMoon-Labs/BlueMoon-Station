import { useDispatch, useSelector } from 'common/redux';
import { Box, Button, Input, LabeledList, Section, Stack } from 'tgui/components';

import { updateSettings } from './actions';
import { clampText, createHighlightSet, DEFAULT_HIGHLIGHT_COLOR, FILTER_MODE_COLLAPSE, FILTER_MODE_HIDE, FILTER_TEXT_MAX, HIGHLIGHT_SET_LIMIT, HIGHLIGHT_TEXT_MAX, nextHighlightSetId } from './highlightSets';
import { selectSettings } from './selectors';
import { ColorInput } from './SettingsPanel';

const HEX_COLOR = /^#[0-9a-fA-F]{6}$/;

const FILTER_MODE_OPTIONS = [
  {
    id: FILTER_MODE_COLLAPSE,
    name: 'Свернуть',
    tooltip: 'Вместо сообщения серая строка с причиной, по клику раскрывается.',
  },
  {
    id: FILTER_MODE_HIDE,
    name: 'Убрать совсем',
    tooltip: 'Сообщения не видно вовсе.',
  },
];

const HighlightSetRow = (props) => {
  const { set, first, onPatch, onMoveUp, onRemove } = props;
  return (
    <Box
      className="HighlightSet"
      mb={1}
      style={{ opacity: set.enabled ? 1 : 0.55 }}>
      <Stack align="center">
        <Stack.Item>
          <Button.Checkbox
            checked={set.enabled}
            tooltip={set.enabled ? 'Выключить набор' : 'Включить набор'}
            onClick={() => onPatch({ enabled: !set.enabled })} />
        </Stack.Item>
        <Stack.Item>
          <ColorInput
            compact
            value={set.color}
            defaultColor={DEFAULT_HIGHLIGHT_COLOR}
            onChange={value => HEX_COLOR.test(value)
              && onPatch({ color: value })} />
        </Stack.Item>
        <Stack.Item grow={1} basis={0}>
          <Input
            fluid
            value={set.text}
            placeholder="слова через запятую"
            maxLength={HIGHLIGHT_TEXT_MAX}
            onChange={(e, value) => onPatch({
              text: clampText(value, HIGHLIGHT_TEXT_MAX),
            })} />
        </Stack.Item>
        <Stack.Item>
          <Button
            icon="arrow-up"
            disabled={first}
            tooltip="Выше в списке: этот цвет главнее"
            onClick={onMoveUp} />
        </Stack.Item>
        <Stack.Item>
          <Button
            icon="trash"
            color="bad"
            tooltip="Удалить набор"
            onClick={onRemove} />
        </Stack.Item>
      </Stack>
      <Box mt={0.5} ml={2.5}>
        <Button.Checkbox
          checked={set.sound}
          tooltip="Звук, когда приходит подсвеченное этим набором"
          onClick={() => onPatch({ sound: !set.sound })}>
          Звук
        </Button.Checkbox>
        <Button.Checkbox
          checked={set.matchWord}
          tooltip="«кот» не найдётся в «который»"
          onClick={() => onPatch({ matchWord: !set.matchWord })}>
          Целое слово
        </Button.Checkbox>
        <Button.Checkbox
          checked={set.matchCase}
          tooltip="«Боб» и «боб» - разные слова"
          onClick={() => onPatch({ matchCase: !set.matchCase })}>
          Регистр
        </Button.Checkbox>
      </Box>
    </Box>
  );
};

export const SettingsFilters = (props) => {
  const {
    highlightSets,
    filterWords,
    filterNames,
    filterMode,
  } = useSelector(selectSettings);
  const dispatch = useDispatch();
  const sets = Array.isArray(highlightSets) ? highlightSets : [];
  const setSets = next => dispatch(updateSettings({ highlightSets: next }));
  const atLimit = sets.length >= HIGHLIGHT_SET_LIMIT;
  return (
    <>
      <Section
        title="Подсветка"
        buttons={(
          <Button
            icon="plus"
            disabled={atLimit}
            tooltip={atLimit
              ? `Не больше ${HIGHLIGHT_SET_LIMIT} наборов`
              : 'Свои слова, цвет и звук'}
            onClick={() => setSets([...sets,
              createHighlightSet(nextHighlightSetId(sets))])}>
            Добавить набор
          </Button>
        )}>
        <Box color="label" mb={1}>
          Слова и фразы от двух букв, через запятую, до {HIGHLIGHT_TEXT_MAX}
          {' '}знаков в наборе. Если слово есть в нескольких наборах, красит
          верхний.
        </Box>
        {sets.map((set, index) => (
          <HighlightSetRow
            key={set.id}
            set={set}
            first={index === 0}
            onPatch={patch => setSets(sets.map(other => (
              other.id === set.id ? { ...other, ...patch } : other)))}
            onMoveUp={() => {
              const next = [...sets];
              next.splice(index - 1, 0, next.splice(index, 1)[0]);
              setSets(next);
            }}
            onRemove={() => setSets(sets.filter(other => other.id !== set.id))}
          />
        ))}
        {sets.length === 0 && (
          <Box color="label">Наборов нет - подсветка выключена.</Box>
        )}
      </Section>
      <Section title="Скрытие сообщений">
        <LabeledList>
          <LabeledList.Item label="Слова">
            <Input
              fluid
              value={filterWords}
              placeholder="спойлер, реклама"
              maxLength={FILTER_TEXT_MAX}
              onChange={(e, value) => dispatch(updateSettings({
                filterWords: clampText(value, FILTER_TEXT_MAX),
              }))} />
          </LabeledList.Item>
          <LabeledList.Item label="Игроки">
            <Input
              fluid
              value={filterNames}
              placeholder="имя персонажа или ckey"
              maxLength={FILTER_TEXT_MAX}
              onChange={(e, value) => dispatch(updateSettings({
                filterNames: clampText(value, FILTER_TEXT_MAX),
              }))} />
          </LabeledList.Item>
          <LabeledList.Item label="Как скрывать">
            {FILTER_MODE_OPTIONS.map(option => (
              <Button
                key={option.id}
                selected={filterMode === option.id}
                tooltip={option.tooltip}
                onClick={() => dispatch(updateSettings({
                  filterMode: option.id,
                }))}>
                {option.name}
              </Button>
            ))}
          </LabeledList.Item>
        </LabeledList>
        <Box color="label" mt={1}>
          Через запятую, целыми словами, до {FILTER_TEXT_MAX} знаков
          в поле. Игрок - имя персонажа в речи,
          эмоутах и LOOC или ckey в OOC. Тикеты, ПМ, админские сообщения
          и объявления не скрываются никогда. Скрытое не звучит и не
          считается непрочитанным.
        </Box>
      </Section>
    </>
  );
};
