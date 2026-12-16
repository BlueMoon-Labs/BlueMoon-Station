import { decodeHtmlEntities } from 'common/string';
import { useState } from 'react';

import { useBackend } from '../backend';
import { Box, Button, Icon, Input, NoticeBox, Section, Stack } from '../components';
import { Window } from '../layouts';

export const AgentChat = () => {
  const { act, data } = useBackend();
  const {
    can_send,
    member_ckey,
    members = [],
    messages = [],
  } = data;
  const [message, setMessage] = useState('');
  const recentMessages = [...messages].reverse();
  const sendMessage = () => {
    if (!message.trim() || !can_send) {
      return;
    }
    act('send_message', { message });
    setMessage('');
  };

  return (
    <Window width={460} height={520} theme="syndicate">
      <Window.Content scrollable>
        <Section
          title="Группа агентуры"
          buttons={
            <Box color="teal">
              <Icon name="users" mr={0.5} />
              {members.length}
            </Box>
          }>
          {members.length ? (
            <Box style={{ display: 'flex', flexWrap: 'wrap', gap: '4px' }}>
              {members.map((ckey) => (
                <Box
                  key={ckey}
                  px={1}
                  py={0.5}
                  style={{
                    background: ckey === member_ckey
                      ? 'rgba(47, 145, 190, 0.22)'
                      : 'rgba(255, 255, 255, 0.05)',
                    border: '1px solid rgba(91, 170, 216, 0.25)',
                    borderRadius: '3px',
                  }}>
                  <Icon name="user-secret" mr={0.5} color="teal" />
                  {ckey}
                </Box>
              ))}
            </Box>
          ) : (
            <Box color="label">Агентов в группе пока нет.</Box>
          )}
        </Section>
        <Section title="Защищённый канал">
          <Box
            p={1}
            style={{
              minHeight: '180px',
              maxHeight: '260px',
              overflowY: 'auto',
              background: 'rgba(0, 0, 0, 0.2)',
              border: '1px solid rgba(91, 170, 216, 0.25)',
              borderRadius: '3px',
            }}>
            {recentMessages.length ? recentMessages.map((entry, index) => (
              <Box
                key={`${entry.sender_ckey}-${index}`}
                mb={1}
                pl={1}
                style={{ borderLeft: '2px solid rgba(91, 170, 216, 0.7)' }}>
                <Box bold color="teal">{entry.sender_ckey}</Box>
                <Box>{decodeHtmlEntities(entry.message)}</Box>
              </Box>
            )) : (
              <Box color="label">Сообщений пока нет.</Box>
            )}
          </Box>
          {can_send ? (
            <Stack mt={1}>
              <Stack.Item grow>
                <Input
                  fluid
                  value={message}
                  maxLength={200}
                  placeholder="Написать сообщение"
                  onInput={(event, value) => setMessage(value)}
                  onEnter={sendMessage} />
              </Stack.Item>
              <Stack.Item>
                <Button
                  icon="paper-plane"
                  color="teal"
                  disabled={!message.trim()}
                  onClick={sendMessage}
                  content="Отправить" />
              </Stack.Item>
            </Stack>
          ) : (
            <NoticeBox mt={1}>
              Отправка сообщений откроется при репутации 150. Читать канал можно уже сейчас.
            </NoticeBox>
          )}
        </Section>
      </Window.Content>
    </Window>
  );
};
