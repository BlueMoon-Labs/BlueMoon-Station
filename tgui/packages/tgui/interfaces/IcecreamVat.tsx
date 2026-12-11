import { BooleanLike } from 'common/react';

import { useBackend } from '../backend';
import { Box, Button, ColorBox, LabeledList, NoticeBox, Section, Table } from '../components';
import { Window } from '../layouts';
import { getKitchenReagentName } from './common/KitchenReagents';

type Product = {
  id: number;
  name: string;
  is_cone: BooleanLike;
  amount: number;
  ingredients: string;
  available_batches: number;
};

type Reagent = {
  id: string;
  name: string;
  volume: number;
};

type IcecreamVatData = {
  products: Product[];
  selected: number;
  flavour: string;
  max_batch: number;
  custom_taste: string | null;
  custom_color: string | null;
  vat_contents: Reagent[];
  vat_volume: number;
  vat_capacity: number;
  beaker_loaded: BooleanLike;
  beaker_contents: Reagent[];
  beaker_volume: number;
  beaker_capacity: number;
};

export const IcecreamVat = () => {
  const { act, data } = useBackend<IcecreamVatData>();
  return (
    <Window title="Чан для мороженого" width={740} height={760}>
      <Window.Content scrollable>
        <Section title="Мороженое">
          <NoticeBox>
            Выбрано мороженое: {data.flavour.toLowerCase()}. Используйте пустой рожок на чане, чтобы наполнить его.
          </NoticeBox>
          <Products products={data.products.filter((product) => !product.is_cone)} />
        </Section>
        <Section
          title="Авторское мороженое"
          buttons={<Button icon="undo" content="Сбросить" onClick={() => act('reset_custom')} />}>
          <LabeledList>
            <LabeledList.Item label="Вкус">
              <Button icon="pen" content={data.custom_taste || 'По умолчанию'} onClick={() => act('custom_taste')} />
            </LabeledList.Item>
            <LabeledList.Item label="Цвет">
              {!!data.custom_color && <ColorBox color={data.custom_color} mr={1} />}
              <Button icon="palette" content={data.custom_color || 'По умолчанию'} onClick={() => act('custom_color')} />
            </LabeledList.Item>
          </LabeledList>
        </Section>
        <Section title="Рожки">
          <Products products={data.products.filter((product) => !!product.is_cone)} />
        </Section>
        <Section
          title="Ёмкость"
          buttons={!!data.beaker_loaded && (
            <>
              <Button
                icon="arrow-down"
                content="Пополнить чан"
                disabled={!data.beaker_volume || data.vat_volume >= data.vat_capacity}
                onClick={() => act('refill')}
              />
              <Button icon="eject" content="Извлечь" onClick={() => act('eject')} />
            </>
          )}>
          {data.beaker_loaded ? (
            <>
              <Box mb={1} color="label">{data.beaker_volume} / {data.beaker_capacity} ед.</Box>
              <Contents contents={data.beaker_contents} />
            </>
          ) : (
            <Box color="label">Вставьте открытую ёмкость с реагентами, чтобы пополнить чан или придать вкус авторскому мороженому.</Box>
          )}
        </Section>
        <Section title={`Содержимое чана (${data.vat_volume} / ${data.vat_capacity} ед.)`}>
          <Contents contents={data.vat_contents} purge />
        </Section>
      </Window.Content>
    </Window>
  );
};

const Products = (props: { products: Product[] }) => {
  const { act, data } = useBackend<IcecreamVatData>();
  return (
    <Table>
      {props.products.map((product) => (
        <Table.Row key={product.id}>
          <Table.Cell pb={1}>
            <Box bold>{product.name}</Box>
            <Box color="label" fontSize="0.9em">{product.ingredients.split(', ').map(getKitchenReagentName).join(', ')}</Box>
          </Table.Cell>
          <Table.Cell collapsing textAlign="right" pr={1} color={product.amount ? 'good' : 'bad'}>
            Осталось: {product.amount}
          </Table.Cell>
          <Table.Cell collapsing>
            <Button
              width={8}
              icon={product.is_cone ? 'arrow-down' : 'check'}
              content={product.is_cone ? 'Выдать' : 'Выбрать'}
              selected={!product.is_cone && data.selected === product.id}
              disabled={!!product.is_cone && !product.amount}
              onClick={() => act(product.is_cone ? 'cone' : 'select', { id: product.id })}
            />
            <Button
              icon="plus"
              content="Сделать"
              disabled={product.available_batches < 1}
              tooltip="Приготовить 1 шт. (по 3 ед. каждого ингредиента)"
              onClick={() => act('make', { id: product.id, amount: 1 })}
            />
            <Button
              content={`x${data.max_batch}`}
              disabled={product.available_batches < data.max_batch}
              tooltip={`Приготовить ${data.max_batch} шт. (по ${data.max_batch * 3} ед. каждого ингредиента)`}
              onClick={() => act('make', { id: product.id, amount: data.max_batch })}
            />
          </Table.Cell>
        </Table.Row>
      ))}
    </Table>
  );
};

const Contents = (props: { contents: Reagent[]; purge?: boolean }) => {
  const { act } = useBackend<IcecreamVatData>();
  if (!props.contents.length) {
    return <Box color="label">Пусто.</Box>;
  }
  return (
    <LabeledList>
      {props.contents.map((reagent) => (
        <LabeledList.Item
          key={reagent.id}
          label={getKitchenReagentName(reagent.name)}
          buttons={props.purge && (
            <Button icon="trash" color="bad" content="Удалить" onClick={() => act('purge', { id: reagent.id })} />
          )}>
          {reagent.volume} ед.
        </LabeledList.Item>
      ))}
    </LabeledList>
  );
};
