import { useBackend } from '../backend';
import { Box, Button, Icon, NoticeBox, Section, Stack } from '../components';
import { Window } from '../layouts';

const LanguageCard = ({ language, showCapabilities, children }) => {
  const { name, desc, icon, key, can_speak, can_understand } = language;
  const keys = Array.isArray(key) ? key : key ? [key] : [];

  return (
    <Section
      title={(
        <Stack as="span" inline align="center">
          <Stack.Item as="span" aria-hidden="true">
            {icon ? <span className={icon} /> : <Icon name="language" />}
          </Stack.Item>
          <Stack.Item as="span">{name}</Stack.Item>
        </Stack>
      )}
      buttons={children}>
      <Box>{desc}</Box>
      <Stack align="center" wrap="wrap" mt={0.5}>
        {!!showCapabilities && (
          <>
            <Stack.Item color={can_understand ? 'good' : 'label'}>
              {can_understand ? 'Понимает' : 'Не понимает'}
            </Stack.Item>
            <Stack.Item color={can_speak ? 'good' : 'label'}>
              {can_speak ? 'Может говорить' : 'Не может говорить'}
            </Stack.Item>
          </>
        )}
        {keys.length > 0 && (
          <Stack.Item color="label">
            Префикс: <code>{keys.map(key => `,${key}`).join(' / ')}</code>
          </Stack.Item>
        )}
        {showCapabilities && !!can_speak && !keys.length && (
          <Stack.Item color="label">Префикс недоступен</Stack.Item>
        )}
      </Stack>
    </Section>
  );
};

export const LanguageMenu = () => {
  const { act, data } = useBackend();
  const {
    admin_mode,
    is_living,
    omnitongue,
    languages = [],
    unknown_languages = [],
  } = data;

  return (
    <Window title="Языки персонажа" width={700} height={600}>
      <Window.Content overflow="auto">
        {!!is_living && languages.length > 0 && (
          <NoticeBox info>
            Язык по умолчанию используется для реплик без префикса.
            Чтобы использовать другой доступный язык в одной реплике, поставьте его префикс в начале сообщения.
          </NoticeBox>
        )}
        <Section title="Известные языки">
          {!languages.length && <Box color="label">Персонаж не знает ни одного языка.</Box>}
          {languages.map(language => (
            <LanguageCard key={language.name} language={language} showCapabilities>
              {!!is_living && (
                <Button
                  icon={language.is_default ? 'check' : undefined}
                  content={language.is_default ? 'По умолчанию' : 'Сделать основным'}
                  disabled={!language.can_speak}
                  selected={language.is_default}
                  onClick={() => act('select_default', {
                    language_name: language.name,
                  })} />
              )}
              {!!admin_mode && (
                <>
                  <Button
                    content="Выдать"
                    onClick={() => act('grant_language', {
                      language_name: language.name,
                    })} />
                  <Button
                    content="Забрать"
                    onClick={() => act('remove_language', {
                      language_name: language.name,
                    })} />
                </>
              )}
            </LanguageCard>
          ))}
        </Section>
        {!!admin_mode && (
          <Section
            title="Неизвестные языки"
            buttons={(
              <Button
                content={`Обход ограничений речи: ${omnitongue ? 'вкл.' : 'выкл.'}`}
                selected={omnitongue}
                onClick={() => act('toggle_omnitongue')} />
            )}>
            {!unknown_languages.length && <Box color="label">Все языки уже известны.</Box>}
            {unknown_languages.map(language => (
              <LanguageCard key={language.name} language={language}>
                <Button
                  content="Выдать"
                  onClick={() => act('grant_language', {
                    language_name: language.name,
                  })} />
              </LanguageCard>
            ))}
          </Section>
        )}
      </Window.Content>
    </Window>
  );
};
