import { useBackend } from '../backend';
import { Box, Button, LabeledList, NoticeBox, Section } from '../components';
import { Window } from '../layouts';

type MenuButton = {
  label: string;
  action: string;
  params?: Record<string, unknown> | null;
  disabled?: boolean | number;
  selected?: boolean | number;
};

type MenuRow = {
  label: string;
  value?: string | number | null;
  buttons?: MenuButton[] | null;
};

export type SimpleMenuData = {
  sections: {
    title: string;
    text?: string | null;
    rows: MenuRow[];
  }[];
};

export const SimpleMenu = () => {
  const { act, data } = useBackend<SimpleMenuData>();

  return (
    <Window width={640} height={560}>
      <Window.Content scrollable>
        {data.sections.map((section, sectionIndex) => (
          <Section key={sectionIndex} title={section.title}>
            {!!section.text && (
              <Box mb={1} style={{ whiteSpace: 'pre-wrap' }}>
                {section.text}
              </Box>
            )}
            {section.rows.length === 0 && !section.text ? (
              <NoticeBox>Нет записей.</NoticeBox>
            ) : (
              <LabeledList>
                {section.rows.map((row, rowIndex) => (
                  <LabeledList.Item
                    key={rowIndex}
                    label={row.label ? (
                      <Box
                        as="span"
                        style={{
                          display: 'inline-block',
                          width: 'clamp(8em, 28vw, 16em)',
                          overflowWrap: 'anywhere',
                          whiteSpace: 'normal',
                        }}>
                        {row.label}
                      </Box>
                    ) : null}>
                    {row.value !== null && row.value !== undefined && (
                      <Box
                        mb={row.buttons?.length ? 0.5 : 0}
                        style={{ whiteSpace: 'pre-wrap', overflowWrap: 'anywhere' }}>
                        {row.value}
                      </Box>
                    )}
                    {row.buttons?.map((button, buttonIndex) => (
                      <Button
                        key={buttonIndex}
                        disabled={!!button.disabled}
                        selected={!!button.selected}
                        style={{ maxWidth: '100%', whiteSpace: 'normal' }}
                        onClick={() => act(button.action, button.params || {})}>
                        {button.label}
                      </Button>
                    ))}
                  </LabeledList.Item>
                ))}
              </LabeledList>
            )}
          </Section>
        ))}
      </Window.Content>
    </Window>
  );
};
