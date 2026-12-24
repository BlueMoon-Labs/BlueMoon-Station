import { useBackend } from '../backend';
import { Box, Button, LabeledList, NoticeBox, Section, Stack } from '../components';
import { Window } from '../layouts';

type ReplayAccessData = {
  ckey: string;
  error: string | null;
  code: string;
};

export const ReplayAccess = () => {
  const { act, data } = useBackend<ReplayAccessData>();
  const { ckey, error, code } = data;

  return (
    <Window width={650} height={510} title="Доступ к ReplaySystem">
      <Window.Content scrollable>
        <Stack vertical>
          <Stack.Item>
            <Section title="Личный доступ">
              <LabeledList>
                <LabeledList.Item label="Администратор">
                  {ckey}
                </LabeledList.Item>
                <LabeledList.Item label="Просмотр записей">
                  Автономно, после сохранения личного ключа
                </LabeledList.Item>
              </LabeledList>
            </Section>
          </Stack.Item>
          <Stack.Item>
            <NoticeBox warning>
              Код открывает доступ к закрытым записям. Никому его не передавайте.
              Открытие окна и получение кода фиксируются в журнале администрации.
            </NoticeBox>
          </Stack.Item>
          {!!error && (
            <Stack.Item>
              <NoticeBox danger>{error}</NoticeBox>
            </Stack.Item>
          )}
          <Stack.Item>
            <Section
              title="Код доступа"
              buttons={
                code ? (
                  <Button icon="eye-slash" onClick={() => act('hide')}>
                    Скрыть код
                  </Button>
                ) : (
                  <Button
                    icon="key"
                    color="good"
                    disabled={!!error}
                    onClick={() => act('reveal')}>
                    Получить код
                  </Button>
                )
              }>
              {code ? (
                <>
                  <Box mb={1}>Нажмите на поле и скопируйте код: Ctrl+C.</Box>
                  <Box className="TextArea" height={7}>
                    <textarea
                      aria-label="Личный код доступа"
                      className="TextArea__textarea TextArea__textarea--scrollable"
                      readOnly
                      value={code}
                      onFocus={(event) => event.currentTarget.select()}
                    />
                  </Box>
                </>
              ) : (
                <Box color="label">
                  Нажмите «Получить код», чтобы подготовить доступ для своего
                  аккаунта.
                </Box>
              )}
            </Section>
          </Stack.Item>
          <Stack.Item>
            <Section title="Как сохранить доступ">
              <Box mb={1}>
                1. В ReplaySystem выберите «Первый вход: сохранить доступ с
                сервера» и вставьте код.
              </Box>
              <Box mb={1}>
                2. Задайте пароль и сохраните личный файл .bmrkey.
              </Box>
              <Box>
                3. Очистите буфер обмена и закройте это окно.
              </Box>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
