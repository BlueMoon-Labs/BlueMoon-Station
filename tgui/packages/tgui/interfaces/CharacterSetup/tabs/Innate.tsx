import { useBackend } from '../../../backend';
import { Box, Button, Icon, NoticeBox, Section, Stack } from '../../../components';
import { TabDataMissing } from '../components';

interface InnateFeature {
  id: string;
  name: string;
  desc: string;
  primary: boolean;
  selected: boolean;
  available: boolean;
  requirements: { text: string; met: boolean }[];
}

interface InnateContext {
  innateTab?: {
    balance: number;
    items: InnateFeature[];
    speciesFeatures?: { id: string; name: string; desc: string; selected: boolean }[];
  };
}

export const InnateTab = () => {
  const { act, data } = useBackend<InnateContext>();
  const tab = data.innateTab;
  if (!tab) {
    return <TabDataMissing title="Врожденное" />;
  }
  return (
    <Stack vertical>
      {!!tab.speciesFeatures?.length && (
        <Stack.Item>
          <Section title="Расовые особенности">
            <Box color="label" mb={1}>
              Выберите механики своей расы. Настройки сохраняются для персонажа
              и применяются при создании тела.
            </Box>
            {tab.speciesFeatures.map(feature => (
              <Box key={feature.id} mb={1}>
                <Button.Checkbox
                  checked={!!feature.selected}
                  onClick={() => act('species_feature_toggle', { id: feature.id })}>
                  {feature.name}
                </Button.Checkbox>
                <Box color="label" mt={0.5}>{feature.desc}</Box>
              </Box>
            ))}
          </Section>
        </Stack.Item>
      )}
      <Stack.Item>
        <Section>
          <Box color="label" mb={1}>
            Можно выбрать одну основную особенность и любое число дополнительных.
            Все условия проверяются повторно при создании персонажа.
          </Box>
          <Box inline bold mr={1}>Доступно очков квирков:</Box>
          <Box inline color={tab.balance < 0 ? 'bad' : undefined}>
            {tab.balance}
          </Box>
        </Section>
      </Stack.Item>
      {tab.items.map(feature => (
        <Stack.Item key={feature.id}>
          <Section title={feature.name} buttons={(
            <Button
              icon={feature.selected ? 'check-square' : 'square'}
              selected={feature.selected}
              disabled={!feature.selected && !feature.available}
              onClick={() => act('innate_toggle', { id: feature.id })}>
              {feature.selected ? 'Убрать' : 'Выбрать'}
            </Button>
          )}>
            <Box bold mb={1} color={feature.primary ? 'purple' : 'label'}>
              {feature.primary ? 'Основная' : 'Дополнительная'}
            </Box>
            <Box mb={1}>{feature.desc}</Box>
            {feature.requirements.map((requirement, index) => (
              <Box key={index} color={requirement.met ? 'good' : 'bad'}>
                <Icon name={requirement.met ? 'check' : 'times'} mr={1} />
                {requirement.text}
              </Box>
            ))}
            {!!feature.selected && !feature.available && (
              <NoticeBox danger mt={1}>
                Условия больше не выполнены. Исправьте их или уберите
                особенность перед входом в раунд.
              </NoticeBox>
            )}
          </Section>
        </Stack.Item>
      ))}
    </Stack>
  );
};
