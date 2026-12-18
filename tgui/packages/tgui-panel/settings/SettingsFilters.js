import { classes } from 'common/react';
import { useDispatch, useSelector } from 'common/redux';
import { Box, Button, Section } from 'tgui/components';

import { updateSettings } from './actions';
import { createHighlightSet, DEFAULT_HIGHLIGHT_COLOR, FILTER_MODE_COLLAPSE, FILTER_MODE_HIDE, FILTER_TEXT_MAX, HIGHLIGHT_SET_LIMIT, HIGHLIGHT_TEXT_MAX, nextHighlightSetId } from './highlightSets';
import { selectSettings } from './selectors';
import { ColorInput } from './SettingsPanel';
import { TermEditor } from './TermEditor';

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
    <div
      className={classes([
        'HighlightSet',
        !set.enabled && 'HighlightSet--off',
      ])}>
      <div className="HighlightSet__side">
        <Button.Checkbox
          checked={set.enabled}
          tooltip={set.enabled ? 'Выключить набор' : 'Включить набор'}
          onClick={() => onPatch({ enabled: !set.enabled })} />
        <ColorInput
          compact
          value={set.color}
          defaultColor={DEFAULT_HIGHLIGHT_COLOR}
          onChange={value => HEX_COLOR.test(value)
            && onPatch({ color: value })} />
      </div>
      <div className="HighlightSet__body">
        <TermEditor
          value={set.text}
          max={HIGHLIGHT_TEXT_MAX}
          color={set.color}
          placeholder="Слово или имя, Enter - добавить"
          onChange={text => onPatch({ text })}>
          <Button.Checkbox
            checked={set.sound}
            tooltip="Звук, когда приходит подсвеченное этим набором"
            onClick={() => onPatch({ sound: !set.sound })}>
            Звук
          </Button.Checkbox>
          <Button.Checkbox
            checked={set.speechOnly}
            tooltip="Искать в имени говорящего и его реплике, включая шёпот, рацию и телепатию. Пропускать /me, действия и уведомления."
            onClick={() => onPatch({ speechOnly: !set.speechOnly })}>
            Только речь
          </Button.Checkbox>
          <Button.Checkbox
            checked={set.messageOnly}
            tooltip="Искать только в тексте сообщения, пропуская имя отправителя. Вместе с «Только речь» искать только в репликах персонажей."
            onClick={() => onPatch({ messageOnly: !set.messageOnly })}>
            Только текст
          </Button.Checkbox>
          <Button.Checkbox
            checked={set.matchWord}
            tooltip="Проверять обе границы слова. «Кот» не найдётся в «котёнок» и «бойкот»."
            onClick={() => onPatch({ matchWord: !set.matchWord })}>
            Целое слово
          </Button.Checkbox>
          <Button.Checkbox
            checked={set.matchWord || set.matchStart}
            disabled={set.matchWord}
            tooltip="«Кот» найдётся в «котёнок», но не в «бойкот»."
            onClick={() => onPatch({ matchStart: !set.matchStart })}>
            Начало слова
          </Button.Checkbox>
          <Button.Checkbox
            checked={set.matchWord || set.matchEnd}
            disabled={set.matchWord}
            tooltip="«Кот» найдётся в «бойкот», но не в «котёнок»."
            onClick={() => onPatch({ matchEnd: !set.matchEnd })}>
            Конец слова
          </Button.Checkbox>
          <Button.Checkbox
            checked={set.matchCase}
            tooltip="«Боб» и «боб» - разные слова"
            onClick={() => onPatch({ matchCase: !set.matchCase })}>
            Регистр
          </Button.Checkbox>
        </TermEditor>
      </div>
      <div className="HighlightSet__actions">
        <Button
          icon="arrow-up"
          disabled={first}
          tooltip="Выше в списке: этот цвет главнее"
          onClick={onMoveUp} />
        <Button
          icon="trash"
          color="bad"
          tooltip="Удалить набор"
          onClick={onRemove} />
      </div>
    </div>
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
        <Box className="SettingsNote" mb={0.5}>
          Слова и фразы от двух знаков. Enter или запятая добавляют слово,
          клик по нему - исправить. Если слово есть в нескольких наборах,
          красит верхний.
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
        <div className="SettingsGrid">
          <div className="SettingsGrid__label">Слова</div>
          <TermEditor
            value={filterWords}
            max={FILTER_TEXT_MAX}
            placeholder="спойлер, реклама"
            onChange={text => dispatch(updateSettings({
              filterWords: text,
            }))} />
          <div className="SettingsGrid__label">Игроки</div>
          <TermEditor
            value={filterNames}
            max={FILTER_TEXT_MAX}
            placeholder="имя персонажа"
            onChange={text => dispatch(updateSettings({
              filterNames: text,
            }))} />
          <div className="SettingsGrid__label">Как скрывать</div>
          <div className="SettingsGrid__control">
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
          </div>
        </div>
        <Box className="SettingsNote" mt={1}>
          Ищутся целые слова. Фильтр по игрокам ищет имя персонажа в речи,
          эмоутах и LOOC. Тикеты, ПМ, админские сообщения и объявления
          не скрываются никогда. Скрытое не звучит и не считается непрочитанным.
        </Box>
      </Section>
    </>
  );
};
