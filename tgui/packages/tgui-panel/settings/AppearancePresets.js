import { useDispatch, useSelector } from 'common/redux';
import { useMemo, useState } from 'react';
import { Box, Button, Flex, Input } from 'tgui/components';

import { updateSettings } from './actions';
import { selectSettings } from './selectors';
import { addPreset, appearanceKey, MAX_PRESET_NAME, MAX_USER_PRESETS, overwritePreset, presetCode, presetSettings, readPresets, removePreset, renamePreset, snapshotAppearance } from './userPresets';

const selectAll = e => e.target.select();

const copyText = text => {
  const area = document.createElement('textarea');
  area.value = text;
  area.setAttribute('readonly', '');
  area.style.position = 'fixed';
  area.style.opacity = '0';
  document.body.appendChild(area);
  area.select();
  let copied = false;
  try {
    copied = document.execCommand('copy');
  }
  catch {
    copied = false;
  }
  area.remove();
  return copied;
};

const PresetRow = (props) => {
  const { preset, active, renaming, codeShown, onApply, onRename,
    onStartRename, onOverwrite, onCode, onRemove } = props;
  return (
    <Box mb={0.5}>
      <Flex align="center">
        <Flex.Item grow={1} basis={0} style={{ minWidth: 0 }}>
          {renaming ? (
            <Input
              fluid
              autoSelect
              maxLength={MAX_PRESET_NAME}
              value={preset.name}
              onChange={(e, value) => onRename(value)} />
          ) : (
            <Button
              fluid
              ellipsis
              icon={active ? 'check' : 'palette'}
              selected={active}
              tooltip={active
                ? 'Это оформление сейчас и стоит.'
                : 'Применить: оформление станет как в пресете.'}
              onClick={onApply}>
              {preset.name}
            </Button>
          )}
        </Flex.Item>
        <Flex.Item ml={0.5}>
          <Button
            icon="pen"
            tooltip="Переименовать"
            onClick={onStartRename} />
        </Flex.Item>
        <Flex.Item>
          <Button.Confirm
            icon="save"
            confirmIcon="save"
            confirmContent="Перезаписать?"
            confirmColor="average"
            tooltip="Перезаписать пресет текущим оформлением"
            onClick={onOverwrite} />
        </Flex.Item>
        <Flex.Item>
          <Button
            icon="copy"
            selected={codeShown}
            tooltip="Скопировать код оформления этого пресета"
            onClick={onCode} />
        </Flex.Item>
        <Flex.Item>
          <Button.Confirm
            icon="trash"
            confirmIcon="trash"
            confirmContent="Удалить?"
            tooltip="Удалить пресет"
            onClick={onRemove} />
        </Flex.Item>
      </Flex>
      {codeShown && (
        <Box className="TextArea" height="3em" mt={0.5}>
          <textarea
            className="TextArea__textarea TextArea__textarea--scrollable"
            readOnly
            spellCheck={false}
            value={presetCode(preset)}
            onFocus={selectAll}
            onClick={selectAll}
          />
        </Box>
      )}
    </Box>
  );
};

export const AppearancePresets = (props) => {
  const settings = useSelector(selectSettings);
  const dispatch = useDispatch();
  const stored = settings.appearancePresets;
  const presets = useMemo(() => readPresets({ appearancePresets: stored }),
    [stored]);
  const presetKeys = useMemo(() => presets.map(
    preset => appearanceKey(presetSettings(preset))), [presets]);
  const currentKey = appearanceKey(settings);
  const [name, setName] = useState('');
  const [renamingId, setRenamingId] = useState(null);
  const [codeId, setCodeId] = useState(null);
  const [status, setStatus] = useState(null);
  const full = presets.length >= MAX_USER_PRESETS;
  const commit = (result, text) => {
    if (result.error) {
      setStatus({ color: 'bad', text: result.error });
      return false;
    }
    dispatch(updateSettings({ appearancePresets: result.presets }));
    setStatus(text ? { color: 'good', text } : null);
    return true;
  };
  const saveCurrent = () => {
    const result = addPreset(presets, name, snapshotAppearance(settings));
    if (commit(result, result.preset && `Сохранено: ${result.preset.name}.`)) {
      setName('');
    }
  };
  const showCode = preset => {
    if (codeId === preset.id) {
      setCodeId(null);
      setStatus(null);
      return;
    }
    setCodeId(preset.id);
    setStatus(copyText(presetCode(preset))
      ? { color: 'good', text: `Код «${preset.name}» скопирован.` }
      : { color: 'label', text: 'Выделите код ниже и скопируйте (Ctrl+C).' });
  };
  return (
    <Box>
      <Flex align="baseline" mb={0.5}>
        <Flex.Item grow={1} bold>
          Мои пресеты
        </Flex.Item>
        <Flex.Item color="label">
          {presets.length} из {MAX_USER_PRESETS}
        </Flex.Item>
      </Flex>
      <Box color="label" mb={0.5}>
        Пресет запоминает всё, что входит в код оформления, и ставит это одним
        кликом. Подсветку, вкладки и звук не трогает.
      </Box>
      <Flex mb={0.5}>
        <Flex.Item grow={1} basis={0}>
          <Input
            fluid
            placeholder="Название пресета"
            maxLength={MAX_PRESET_NAME}
            value={name}
            onInput={(e, value) => setName(value)}
            onEnter={() => !full && saveCurrent()} />
        </Flex.Item>
        <Flex.Item ml={0.5}>
          <Button
            icon="plus"
            disabled={full}
            tooltip={full
              ? `Не больше ${MAX_USER_PRESETS} пресетов: удалите лишний.`
              : 'Сохранить текущее оформление новым пресетом'}
            onClick={saveCurrent}>
            Сохранить текущее
          </Button>
        </Flex.Item>
      </Flex>
      {presets.length === 0 && (
        <Box color="label" italic mb={0.5}>
          Пока пусто. Настройте чат и сохраните его тут или добавьте
          пресет из кода ниже.
        </Box>
      )}
      {presets.map((preset, i) => (
        <PresetRow
          key={preset.id}
          preset={preset}
          active={presetKeys[i] === currentKey}
          renaming={renamingId === preset.id}
          codeShown={codeId === preset.id}
          onApply={() => {
            dispatch(updateSettings(presetSettings(preset)));
            setStatus({ color: 'good', text: `Применено: ${preset.name}.` });
          }}
          onStartRename={() => setRenamingId(
            renamingId === preset.id ? null : preset.id)}
          onRename={value => {
            setRenamingId(null);
            commit(renamePreset(presets, preset.id, value));
          }}
          onOverwrite={() => commit(
            overwritePreset(presets, preset.id, snapshotAppearance(settings)),
            `Перезаписано: ${preset.name}.`)}
          onCode={() => showCode(preset)}
          onRemove={() => {
            if (codeId === preset.id) {
              setCodeId(null);
            }
            commit(removePreset(presets, preset.id),
              `Удалено: ${preset.name}.`);
          }} />
      ))}
      {status && (
        <Box color={status.color} mt={0.5}>
          {status.text}
        </Box>
      )}
    </Box>
  );
};
