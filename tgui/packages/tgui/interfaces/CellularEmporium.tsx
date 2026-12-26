import { useBackend } from '../backend';
import { Box, Button, Icon, LabeledList, NoticeBox, Section, Stack } from '../components';
import { Window } from '../layouts';

type CellularEmporiumContext = {
  abilities: Ability[];
  can_readapt: boolean;
  genetic_points_remaining: number;
  evolution_active?: boolean;
  evolution_biomass?: number;
  evolution_next_biomass?: number | null;
  evolution_stage_name?: string | null;
};

type Ability = {
  name: string;
  desc: string;
  path: string;
  dna_cost: number;
  helptext: string;
  owned: boolean;
  can_purchase: boolean;
};

export const CellularEmporium = (props) => {
  const { act, data } = useBackend<CellularEmporiumContext>();
  const {
    can_readapt,
    evolution_active,
    evolution_biomass,
    evolution_next_biomass,
    evolution_stage_name,
    genetic_points_remaining,
  } = data;
  return (
    <Window width={900} height={480}>
      <Window.Content>
        <Stack fill vertical>
          {!!evolution_active && (
            <Stack.Item>
              <Section title={'Эволюция'}>
                <LabeledList>
                  <LabeledList.Item label="Стадия">
                    {evolution_stage_name || 'Личинка'}
                  </LabeledList.Item>
                  <LabeledList.Item label="Биомасса">
                    {evolution_biomass ?? 0}
                    {evolution_next_biomass !== null &&
                      evolution_next_biomass !== undefined &&
                      ` / ${evolution_next_biomass} до следующего уровня`}
                  </LabeledList.Item>
                </LabeledList>
              </Section>
            </Stack.Item>
          )}
          <Stack.Item grow>
            <Section
              fill
              scrollable
              title={'Genetic Points'}
              buttons={
                <Stack>
                  <Stack.Item fontSize="16px">
                    {genetic_points_remaining && genetic_points_remaining}{' '}
                    <Icon name="dna" color="#DD66DD" />
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      icon="undo"
                      content="Readapt"
                      disabled={!can_readapt}
                      onClick={() => act('readapt')}
                    />
                  </Stack.Item>
                </Stack>
              }>
              <AbilityList />
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const AbilityList = (props) => {
  const { act, data } = useBackend<CellularEmporiumContext>();
  const { abilities, genetic_points_remaining } = data;

  if (!abilities) {
    return <NoticeBox>None</NoticeBox>;
  } else {
    return (
      <LabeledList>
        {abilities.map((ability) => (
          <LabeledList.Item
            key={ability.name}
            className="candystripe"
            label={ability.name}
            buttons={
              <Stack>
                <Stack.Item>{ability.dna_cost}</Stack.Item>
                <Stack.Item>
                  <Icon name="dna" color={ability.owned ? '#DD66DD' : 'gray'} />
                </Stack.Item>
                <Stack.Item>
                  <Button
                    content={'Evolve'}
                    disabled={
                      ability.owned
                      || ability.dna_cost > genetic_points_remaining
                      || !ability.can_purchase
                    }
                    onClick={() =>
                      act('evolve', {
                        name: ability.name,
                      })}
                  />
                </Stack.Item>
              </Stack>
            }>
            {ability.desc}
            <Box color="good">{ability.helptext}</Box>
          </LabeledList.Item>
        ))}
      </LabeledList>
    );
  }
};
