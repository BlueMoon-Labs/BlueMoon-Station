import { useBackend } from '../backend';
import { Box, Button, LabeledList, NoticeBox, Section, Table } from '../components';
import { Window } from '../layouts';

type Gene = {
  id: string;
  name: string;
  can_extract: boolean;
  can_remove: boolean;
  can_replace: boolean;
};

type Operation = {
  id: number;
  type: 'extract' | 'remove' | 'replace' | 'insert';
  gene: string;
  degraded_value?: number;
};

type PlantDnaData = {
  seed: string | null;
  disk: string | null;
  disk_read_only: boolean;
  disk_has_gene: boolean;
  disk_gene_type: 'reagent' | 'trait' | null;
  can_insert: boolean;
  has_products: boolean;
  core_genes: Gene[];
  reagent_genes: Gene[];
  trait_genes: Gene[];
  operation: Operation | null;
  operation_error: string | null;
};

export const PlantDnaManipulator = () => {
  const { act, data } = useBackend<PlantDnaData>();
  const { seed, disk, disk_read_only, has_products, operation } = data;

  return (
    <Window width={700} height={650}>
      <Window.Content scrollable>
        <Section title="Загруженные материалы">
          <LabeledList>
            <LabeledList.Item
              label="Образец растения"
              buttons={
                <Button
                  icon={seed ? 'eject' : 'sign-in-alt'}
                  disabled={!!operation}
                  onClick={() => act('eject_seed')}>
                  {seed ? 'Извлечь' : 'Вставить из руки'}
                </Button>
              }>
              {seed || 'Нет образца'}
            </LabeledList.Item>
            <LabeledList.Item
              label="Диск данных"
              buttons={
                <Button
                  icon={disk ? 'eject' : 'sign-in-alt'}
                  disabled={!!operation}
                  onClick={() => act('eject_disk')}>
                  {disk ? 'Извлечь / заменить' : 'Вставить из руки'}
                </Button>
              }>
              {disk || 'Нет диска'}
              {!!disk_read_only && (
                <Box color="average">Защита от записи</Box>
              )}
            </LabeledList.Item>
          </LabeledList>
        </Section>
        {data.operation_error && (
          <NoticeBox danger>{data.operation_error}</NoticeBox>
        )}
        {operation ? (
          <OperationConfirmation operation={operation} />
        ) : seed ? (
          <>
            {!disk && (
              <NoticeBox info>
                Вставьте диск данных, чтобы извлечь ген из образца или добавить
                записанный ген.
              </NoticeBox>
            )}
            {!!disk_read_only && (
              <NoticeBox info>
                Диск защищён от записи: извлечение генов на него недоступно.
                Записанные гены можно использовать для изменения образца.
              </NoticeBox>
            )}
            <GeneSection
              title="Основные гены"
              genes={data.core_genes}
              emptyText="Основные гены не обнаружены."
            />
            {!!has_products && (
              <>
                <GeneSection
                  title="Гены синтеза реагентов"
                  genes={data.reagent_genes}
                  emptyText="Гены синтеза реагентов не обнаружены."
                  insert={data.can_insert && data.disk_gene_type === 'reagent'}
                />
                <GeneSection
                  title="Гены свойств"
                  genes={data.trait_genes}
                  emptyText="Гены свойств не обнаружены."
                  insert={data.can_insert && data.disk_gene_type === 'trait'}
                />
              </>
            )}
          </>
        ) : (
          <NoticeBox>
            Образец не найден. Вставьте семена или образец растения для работы с
            устройством.
          </NoticeBox>
        )}
      </Window.Content>
    </Window>
  );
};

const GeneSection = (props: {
  title: string;
  genes: Gene[];
  emptyText: string;
  insert?: boolean;
}) => {
  const { act, data } = useBackend<PlantDnaData>();
  const { title, genes, emptyText, insert } = props;

  return (
    <Section title={title}>
      {genes.length ? (
        <Table>
          {genes.map((gene) => (
            <Table.Row key={gene.id}>
              <Table.Cell py={0.5}>{gene.name}</Table.Cell>
              <Table.Cell collapsing textAlign="right">
                {!!gene.can_extract && (
                  <Button
                    icon="save"
                    tooltip="Записать ген на диск. Образец будет уничтожен."
                    onClick={() => act('extract', { gene: gene.id })}>
                    Извлечь
                  </Button>
                )}
                {!!gene.can_replace && (
                  <Button
                    icon="exchange-alt"
                    onClick={() => act('replace', { gene: gene.id })}>
                    Заменить
                  </Button>
                )}
                {!!gene.can_remove && (
                  <Button
                    icon="trash"
                    color="bad"
                    onClick={() => act('remove', { gene: gene.id })}>
                    Удалить
                  </Button>
                )}
              </Table.Cell>
            </Table.Row>
          ))}
        </Table>
      ) : (
        <Box color="label">{emptyText}</Box>
      )}
      {!!insert && (
        <Button mt={1} icon="plus" onClick={() => act('insert')}>
          Добавить ген: {data.disk}
        </Button>
      )}
    </Section>
  );
};

const OperationConfirmation = ({ operation }: { operation: Operation }) => {
  const { act, data } = useBackend<PlantDnaData>();
  const { type, gene, degraded_value } = operation;
  const descriptions = {
    extract: `Извлечь ген «${gene}» из образца «${data.seed}» на диск?`,
    remove: `Удалить ген «${gene}» из образца «${data.seed}»?`,
    replace: `Заменить ген «${gene}» на «${data.disk}» в образце «${data.seed}»?`,
    insert: `Добавить ген «${gene}» в образец «${data.seed}»?`,
  };

  return (
    <Section title="Подтверждение операции">
      <Box mb={1}>{descriptions[type]}</Box>
      {type === 'extract' && (
        <NoticeBox danger>Образец будет уничтожен при извлечении гена!</NoticeBox>
      )}
      {degraded_value !== undefined && (
        <NoticeBox>
          Возможности устройства ограничены установленными деталями. При
          извлечении значение характеристики ухудшится до {degraded_value}.
        </NoticeBox>
      )}
      {type === 'extract' && !!data.disk_has_gene && (
        <NoticeBox>Ген на диске «{data.disk}» будет перезаписан.</NoticeBox>
      )}
      <Button
        icon="check"
        color={type === 'extract' || type === 'remove' ? 'bad' : 'good'}
        onClick={() => act('confirm', { operation_id: operation.id })}>
        Подтвердить
      </Button>
      <Button
        icon="times"
        onClick={() => act('abort', { operation_id: operation.id })}>
        Отмена
      </Button>
    </Section>
  );
};
