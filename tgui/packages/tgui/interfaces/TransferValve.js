import { useBackend } from '../backend';
import { Box, Button, LabeledList, Section } from '../components';
import { Window } from '../layouts';

export const TransferValve = (props) => {
  const { act, data } = useBackend();
  const {
    tank_one,
    tank_two,
    attached_device,
    valve,
  } = data;
  return (
    <Window
      width={310}
      height={300}>
      <Window.Content>
        <Section>
          <LabeledList>
            <LabeledList.Item label="Состояние клапана">
              <Button
                icon={valve ? "unlock" : "lock"}
                content={valve ? "Открыт" : "Закрыт"}
                disabled={!tank_one || !tank_two}
                onClick={() => act('toggle')} />
            </LabeledList.Item>
          </LabeledList>
        </Section>
        <Section
          title="Устройство управления"
          buttons={(
            <Button
              content="Настроить"
              icon={"cog"}
              disabled={!attached_device}
              onClick={() => act('device')} />
          )}>
          <LabeledList>
            <LabeledList.Item label="Устройство">
              {attached_device ? (
                <Button
                  icon={"eject"}
                  content={attached_device}
                  disabled={!attached_device}
                  onClick={() => act('remove_device')} />
              ) : (
                <Box color="average">
                  Не установлено
                </Box>
              )}
            </LabeledList.Item>
          </LabeledList>
        </Section>
        <Section title="Первый баллон">
          <LabeledList>
            <LabeledList.Item label="Баллон">
              {tank_one ? (
                <Button
                  icon={"eject"}
                  content={tank_one}
                  disabled={!tank_one}
                  onClick={() => act('tankone')} />
              ) : (
                <Box color="average">
                  Не установлен
                </Box>
              )}
            </LabeledList.Item>
          </LabeledList>
        </Section>
        <Section title="Второй баллон">
          <LabeledList>
            <LabeledList.Item label="Баллон">
              {tank_two ? (
                <Button
                  icon={"eject"}
                  content={tank_two}
                  disabled={!tank_two}
                  onClick={() => act('tanktwo')} />
              ) : (
                <Box color="average">
                  Не установлен
                </Box>
              )}
            </LabeledList.Item>
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};
