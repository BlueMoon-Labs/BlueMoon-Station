import { useBackend } from '../backend';
import { Box, Button, LabeledList, NumberInput, Section, Table } from '../components';
import { Window } from '../layouts';
import { getKitchenReagentName } from './common/KitchenReagents';

type Reagent = {
  id: string;
  name: string;
  volume: number;
};

type FoodCartData = {
  glasses: number;
  portion: number;
  max_portion: number;
  ingredients: Reagent[];
  volume: number;
  capacity: number;
  mixer_contents: Reagent[];
  mixer_volume: number;
  mixer_capacity: number;
  food: { id: string; name: string; amount: number }[];
};

export const FoodCart = () => {
  const { act, data } = useBackend<FoodCartData>();
  return (
    <Window title="Тележка с едой" width={700} height={600}>
      <Window.Content scrollable>
        <Section title="Подача">
          <LabeledList>
            <LabeledList.Item label="Осталось стаканов" color={data.glasses ? 'good' : 'bad'}>
              {data.glasses}
            </LabeledList.Item>
            <LabeledList.Item label="Порция">
              <NumberInput
                value={data.portion}
                minValue={0}
                maxValue={data.max_portion}
                step={1}
                unit="ед."
                width={6}
                onChange={(_event, amount) => act('portion', { amount })}
              />
            </LabeledList.Item>
          </LabeledList>
        </Section>
        <Section title={`Ингредиенты и напитки (${data.volume} / ${data.capacity} ед.)`}>
          <ReagentContents contents={data.ingredients} />
        </Section>
        <Section title={`Содержимое миксера (${data.mixer_volume} / ${data.mixer_capacity} ед.)`}>
          <ReagentContents contents={data.mixer_contents} mixer />
        </Section>
        <Section title="Запасы еды">
          {!data.food.length && <Box color="label">Еды нет.</Box>}
          <LabeledList>
            {data.food.map((food) => (
              <LabeledList.Item
                key={food.id}
                label={food.name}
                buttons={<Button icon="arrow-down" content="Выдать" onClick={() => act('dispense', { id: food.id })} />}>
                {food.amount}
              </LabeledList.Item>
            ))}
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};

const ReagentContents = (props: { contents: Reagent[]; mixer?: boolean }) => {
  const { act, data } = useBackend<FoodCartData>();
  const { contents, mixer } = props;
  if (!contents.length) {
    return <Box color="label">Пусто.</Box>;
  }
  return (
    <Table>
      {contents.map((reagent) => (
        <Table.Row key={reagent.id}>
          <Table.Cell pb={0.5}>
            <Box bold>{getKitchenReagentName(reagent.name)}</Box>
            <Box color="label">{reagent.volume} ед.</Box>
          </Table.Cell>
          <Table.Cell collapsing textAlign="right">
            {!mixer && (
              <Button icon="trash" color="bad" content="Удалить" onClick={() => act('purge', { id: reagent.id })} />
            )}
            <Button
              icon="glass-whiskey"
              content="Налить в стакан"
              disabled={!data.glasses || !data.portion}
              onClick={() => act(mixer ? 'm_pour' : 'pour', { id: reagent.id })}
            />
            <Button
              icon={mixer ? 'arrow-up' : 'arrow-down'}
              content={mixer ? 'Вернуть' : 'В миксер'}
              disabled={!data.portion || (mixer ? data.volume >= data.capacity : data.mixer_volume >= data.mixer_capacity)}
              onClick={() => act(mixer ? 'transfer' : 'mix', { id: reagent.id })}
            />
          </Table.Cell>
        </Table.Row>
      ))}
    </Table>
  );
};
