import { Fragment } from 'react';

import { useBackend } from '../backend';
import { Box, Button, LabeledList, NumberInput, ProgressBar, Section } from '../components';
import { Window } from '../layouts';

export const SpaceHeater = (props) => {
  const { act, data } = useBackend();
  return (
    <Window
      title="Обогреватель"
      width={500}
      height={305}>
      <Window.Content>
        <Section
          title="Питание"
          buttons={(
            <>
              <Button
                icon="eject"
                content="Извлечь батарею"
                disabled={!data.hasPowercell || !data.open}
                onClick={() => act('eject')} />
              <Button
                icon={data.on ? 'power-off' : 'times'}
                content={data.on ? 'Включено' : 'Выключено'}
                selected={data.on}
                disabled={!data.hasPowercell}
                onClick={() => act('power')} />
            </>
          )}>
          <LabeledList>
            <LabeledList.Item
              label="Батарея"
              color={!data.hasPowercell && 'bad'}>
              {data.hasPowercell && (
                <ProgressBar
                  value={data.powerLevel / 100}
                  ranges={{
                    good: [0.6, Infinity],
                    average: [0.3, 0.6],
                    bad: [-Infinity, 0.3],
                  }}>
                  {data.powerLevel + '%'}
                </ProgressBar>
              ) || 'Нет'}
            </LabeledList.Item>
          </LabeledList>
        </Section>
        <Section title="Термостат">
          <LabeledList>
            <LabeledList.Item label="Текущая температура">
              <Box
                fontSize="18px"
                color={Math.abs(data.targetTemp - data.currentTemp) > 50
                  ? 'bad'
                  : Math.abs(data.targetTemp - data.currentTemp) > 20
                    ? 'average'
                    : 'good'}>
                {data.currentTemp === 'N/A' ? 'Нет данных' : `${data.currentTemp}°C`}
              </Box>
            </LabeledList.Item>
            <LabeledList.Item label="Целевая температура">
              {data.open && (
                <NumberInput
                  animated
                  value={parseFloat(data.targetTemp)}
                  width="65px"
                  unit="°C"
                  minValue={data.minTemp}
                  maxValue={data.maxTemp}
                  onChange={(e, value) => act('target', {
                    target: value,
                  })} />
              ) || (
                data.targetTemp + '°C'
              )}
            </LabeledList.Item>
            <LabeledList.Item label="Режим">
              {!data.open && 'Авто' || (
                <>
                  <Button
                    icon="thermometer-half"
                    content="Авто"
                    selected={data.mode === 'auto'}
                    onClick={() => act('mode', {
                      mode: "auto",
                    })} />
                  <Button
                    icon="fire-alt"
                    content="Нагрев"
                    selected={data.mode === 'heat'}
                    onClick={() => act('mode', {
                      mode: "heat",
                    })} />
                  <Button
                    icon="fan"
                    content="Охлаждение"
                    selected={data.mode === 'cool'}
                    onClick={() => act('mode', {
                      mode: 'cool',
                    })} />
                </>
              )}
            </LabeledList.Item>
            <LabeledList.Divider />
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};
