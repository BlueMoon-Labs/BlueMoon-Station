import { useBackend } from '../backend';
import { Box, Section } from '../components';
import { Window } from '../layouts';
import { FlavorText } from './common/FlavorText';

export const CharacterBackgroundPreview = () => {
  const { data } = useBackend<{ label: string; html: string }>();
  return (
    <Window title={`Предпросмотр — ${data.label}`} width={480} height={420} resizable>
      <Window.Content scrollable key={data.label}>
        <Section>
          {data.html ? (
            <FlavorText html={data.html} />
          ) : (
            <Box color="label">Введите текст для предпросмотра.</Box>
          )}
        </Section>
      </Window.Content>
    </Window>
  );
};
