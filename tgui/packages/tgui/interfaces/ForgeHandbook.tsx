import './ForgeHandbook.scss';

import { useState } from 'react';

import { Box, Button, Icon, Section, Stack } from '../components';
import { Window } from '../layouts';
import { GUIDE_TABS, GuidePage, type GuideTab } from './ForgeHandbookContent';

export const ForgeHandbook = () => {
  const [tab, setTab] = useState<GuideTab>('casting');

  return (
    <Window width={960} height={680} theme="ntos">
      <Window.Content fitted scrollable={false}>
        <Stack fill>
          <Stack.Item width="205px">
            <Section fill scrollable fitted className="ForgeHandbook__nav">
              <Stack vertical p={0.5}>
                {GUIDE_TABS.map((item) => (
                  <Stack.Item key={item.id}>
                    <Button
                      fluid
                      color="transparent"
                      selected={tab === item.id}
                      className="ForgeHandbook__navButton"
                      onClick={() => setTab(item.id)}>
                      <Stack align="center">
                        <Stack.Item>
                          <Icon name={item.icon} mr={0.75} />
                        </Stack.Item>
                        <Stack.Item grow basis={0}>
                          <Box bold>{item.title}</Box>
                          <Box fontSize="0.78em" opacity={0.7}>
                            {item.subtitle}
                          </Box>
                        </Stack.Item>
                      </Stack>
                    </Button>
                  </Stack.Item>
                ))}
              </Stack>
            </Section>
          </Stack.Item>
          <Stack.Item grow basis={0}>
            <Section fill scrollable fitted className="ForgeHandbook__page">
              <Box px={1.5} py={1}>
                <GuidePage tab={tab} pass={1} />
              </Box>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
