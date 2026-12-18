import { useDispatch, useSelector } from 'common/redux';
import { Button, Dropdown, Section, Tooltip } from 'tgui/components';

import { COMBINE_DEFAULT_SCOPE, COMBINE_MAX_TIME_WINDOW, COMBINE_SCOPES, COMBINE_WINDOWS } from '../chat/constants';
import { updateSettings } from './actions';
import { selectSettings } from './selectors';

export const SettingsCombine = (props) => {
  const { combineMessages, combineScope, combineWindow }
    = useSelector(selectSettings);
  const dispatch = useDispatch();
  const enabled = combineMessages !== false;
  const scope = COMBINE_SCOPES.find(item => item.id === combineScope)
    || COMBINE_SCOPES.find(item => item.id === COMBINE_DEFAULT_SCOPE);
  const timeWindow = COMBINE_WINDOWS.find(item => item.id === combineWindow)
    || COMBINE_WINDOWS.find(item => item.id === COMBINE_MAX_TIME_WINDOW);
  return (
    <Section title="Повторы">
      <div className="SettingsGrid">
        <Button.Checkbox
          className="SettingsGrid__wide"
          checked={enabled}
          tooltipPosition="bottom-start"
          tooltip={'Одинаковое сообщение не дублируется строкой, а прибавляет'
            + ' счётчик к уже показанному. Касается только новых сообщений.'}
          onClick={() => dispatch(updateSettings({
            combineMessages: !enabled,
          }))}>
          Склеивать повторы
        </Button.Checkbox>
        {enabled && (
          <>
            <div className="SettingsGrid__label SettingsGrid__label--sub">
              Где искать
            </div>
            <div className="SettingsGrid__control">
              <Tooltip
                content={'Среди скольких последних сообщений вкладки искать'
                  + ' такое же. «Только подряд» - склеивается, лишь если'
                  + ' повтор идёт сразу за ним.'}>
                <Dropdown
                  width="11em"
                  selected={scope.name}
                  options={COMBINE_SCOPES.map(item => item.name)}
                  onSelected={value => dispatch(updateSettings({
                    combineScope: COMBINE_SCOPES.find(
                      item => item.name === value).id,
                  }))} />
              </Tooltip>
            </div>
            <div className="SettingsGrid__label SettingsGrid__label--sub">
              Окно
            </div>
            <div className="SettingsGrid__control">
              <Tooltip
                content={'Сколько времени после первого такого сообщения'
                  + ' повтор ещё склеивается с ним. Позже - новая строка.'}>
                <Dropdown
                  width="11em"
                  selected={timeWindow.name}
                  options={COMBINE_WINDOWS.map(item => item.name)}
                  onSelected={value => dispatch(updateSettings({
                    combineWindow: COMBINE_WINDOWS.find(
                      item => item.name === value).id,
                  }))} />
              </Tooltip>
            </div>
          </>
        )}
      </div>
    </Section>
  );
};
