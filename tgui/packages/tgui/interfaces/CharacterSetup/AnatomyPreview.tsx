import { useState } from 'react';

import { Box, Button, Section, Stack, Table } from '../../components';

export interface AnatomyRow {
  slot: string;
  name: string;
  location: string;
  zone?: string;
  modified: boolean;
}

const REGIONS: Record<string, { label: string; icon: string }> = {
  head: { label: 'Голова', icon: 'head-side-brain' },
  chest: { label: 'Туловище', icon: 'heart-pulse' },
  l_arm: { label: 'Левая рука', icon: 'hand' },
  r_arm: { label: 'Правая рука', icon: 'hand' },
  l_leg: { label: 'Левая нога', icon: 'shoe-prints' },
  r_leg: { label: 'Правая нога', icon: 'shoe-prints' },
};

export const AnatomyPreview = ({ organs }: { organs: AnatomyRow[] }) => {
  const [selected, setSelected] = useState<string | null>(null);
  const zones = [...new Set(organs.map((organ) => organ.zone || 'other'))];
  const active = selected && zones.includes(selected) ? selected : null;
  const visible = active
    ? organs.filter((organ) => (organ.zone || 'other') === active)
    : organs;

  return (
    <Section title="Строение тела">
      <Box color="label" mb={1}>
        Схема выбранной расы с учётом модификаций. Зелёным отмечены выбранные замены
        и дополнительные органы. Выберите область для подробного просмотра.
      </Box>
      <Stack wrap>
        <Stack.Item basis="145px" grow={1}>
          <Button fluid mb={0.5} selected={!active} onClick={() => setSelected(null)}>
            Всё тело ({organs.length})
          </Button>
          {zones.map((zone) => (
            <Button
              key={zone}
              fluid
              mb={0.5}
              icon={REGIONS[zone]?.icon || 'circle-nodes'}
              selected={active === zone}
              onClick={() => setSelected(zone)}
            >
              {REGIONS[zone]?.label || 'Другие области'} ({organs.filter((organ) => (organ.zone || 'other') === zone).length})
            </Button>
          ))}
        </Stack.Item>
        <Stack.Item basis="290px" grow={3}>
          {visible.length > 0 ? (
            <Table>
              <Table.Row header>
                <Table.Cell>Орган или деталь</Table.Cell>
                <Table.Cell>Расположение</Table.Cell>
              </Table.Row>
              {visible.map((organ) => (
                <Table.Row key={organ.slot}>
                  <Table.Cell color={organ.modified ? 'good' : undefined}>{organ.name}</Table.Cell>
                  <Table.Cell color="label">{organ.location}</Table.Cell>
                </Table.Row>
              ))}
            </Table>
          ) : (
            <Box color="label">В схеме этого тела внутренние органы не предусмотрены.</Box>
          )}
        </Stack.Item>
      </Stack>
    </Section>
  );
};
