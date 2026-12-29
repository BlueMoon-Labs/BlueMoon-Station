import { useState } from 'react';

import { useBackend } from '../backend';
import { Box, Button, Section, Stack } from '../components';
import { Window } from '../layouts';
import { Loader } from './common/Loader';

type CheckboxInputData = {
  items: string[];
  min_checked: number;
  max_checked: number;
  large_buttons: boolean | number;
  swapped_buttons: boolean | number;
  message: string;
  title: string;
  timeout?: number;
};

export const CheckboxInput = () => {
  const { act, data } = useBackend<CheckboxInputData>();
  const {
    items,
    min_checked,
    max_checked,
    large_buttons,
    swapped_buttons,
    message,
    title,
    timeout,
  } = data;
  const [selected, setSelected] = useState<string[]>([]);
  const canSubmit = selected.length >= min_checked && selected.length <= max_checked;

  return (
    <Window title={title} width={420} height={420}>
      {!!timeout && <Loader value={timeout} />}
      <Window.Content
        onKeyDown={(event) => {
          if (event.key === 'Escape') {
            act('cancel');
          } else if (event.key === 'Enter' && !event.defaultPrevented && canSubmit) {
            act('submit', { entry: selected });
          }
        }}>
        <Stack fill vertical>
          <Stack.Item>
            <Box preserveWhitespace>{message}</Box>
          </Stack.Item>
          <Stack.Item grow minHeight={0}>
            <Section fill scrollable>
              {items.map((item) => {
                const checked = selected.includes(item);
                return (
                  <Button.Checkbox
                    key={item}
                    role="checkbox"
                    aria-checked={checked}
                    checked={checked}
                    disabled={!checked && selected.length >= max_checked}
                    fluid
                    onClick={() => setSelected((previous) => previous.includes(item)
                      ? previous.filter((entry) => entry !== item)
                      : [...previous, item])}>
                    {item}
                  </Button.Checkbox>
                );
              })}
            </Section>
          </Stack.Item>
          <Stack.Item>
            <Box color="label">
              Выбрано: {selected.length}. Допустимо: {min_checked}–{max_checked}.
            </Box>
          </Stack.Item>
          <Stack.Item>
            <Stack direction={swapped_buttons ? 'row-reverse' : 'row'}>
              <Stack.Item grow>
                <Button
                  color="bad"
                  fluid
                  height={large_buttons ? 2 : undefined}
                  onClick={() => act('cancel')}>
                  Отмена
                </Button>
              </Stack.Item>
              <Stack.Item grow>
                <Button
                  color="good"
                  disabled={!canSubmit}
                  fluid
                  height={large_buttons ? 2 : undefined}
                  onClick={() => act('submit', { entry: selected })}>
                  ОК
                </Button>
              </Stack.Item>
            </Stack>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
