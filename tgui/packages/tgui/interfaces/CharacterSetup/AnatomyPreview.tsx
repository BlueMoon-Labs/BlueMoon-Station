import { Fragment, useState } from 'react';

import { Box, Button, Section, Stack, Table } from '../../components';

export interface AnatomyRow {
  slot: string;
  name: string;
  location: string;
  zone?: string;
  modified: boolean;
  position?: string;
  locations?: { id: string; label: string }[];
}

interface AnatomyProps {
  organs: AnatomyRow[];
  relocationLimit?: number;
  onMove?: (slot: string, zone: string) => void;
}

const REGIONS: Record<string, { label: string; icon: string }> = {
  head: { label: 'Голова', icon: 'brain' },
  chest: { label: 'Туловище', icon: 'heart-pulse' },
  l_arm: { label: 'Левая рука', icon: 'hand' },
  r_arm: { label: 'Правая рука', icon: 'hand' },
  l_leg: { label: 'Левая нога', icon: 'shoe-prints' },
  r_leg: { label: 'Правая нога', icon: 'shoe-prints' },
};

const isMoved = (organ: AnatomyRow) => !!organ.position && organ.position !== organ.locations?.[0]?.id;

export const AnatomyPreview = ({ organs, relocationLimit, onMove }: AnatomyProps) => {
  const [selected, setSelected] = useState<string | null>(null);
  const [editing, setEditing] = useState<string | null>(null);
  const moved = organs.filter(isMoved).length;
  const canMove = !!onMove && organs.some((organ) => (organ.locations?.length ?? 0) > 1);
  const limitReached = relocationLimit !== undefined && moved >= relocationLimit;
  const selectRegion = (zone: string | null) => {
    setEditing(null);
    setSelected(zone);
  };
  const zones = [...new Set(organs.map((organ) => organ.zone || 'other'))];
  const active = selected && zones.includes(selected) ? selected : null;
  const visible = active
    ? organs.filter((organ) => (organ.zone || 'other') === active)
    : organs;

  return (
    <Section
      title="Строение тела"
      buttons={canMove && relocationLimit !== undefined ? (
        <Box bold color={limitReached ? 'average' : 'label'} aria-live="polite">
          Переносы: {moved} / {relocationLimit}
        </Box>
      ) : null}
    >
      <Box color="label" mb={1}>
        Зелёным отмечены замены и дополнительные органы.
        {canMove ? ' В каждую область можно перенести один орган. При потере конечности модуль останется в ней.' : null}
      </Box>
      {canMove ? (
        <Box mb={1} color={limitReached ? 'average' : undefined}>
          {limitReached
            ? 'Лимит исчерпан. Чтобы перенести другой орган, верните один на штатное место кнопкой со стрелкой.'
            : 'Нажмите на расположение, чтобы перенести орган. Перенос не расходует очки.'}
        </Box>
      ) : null}
      <Stack wrap>
        <Stack.Item basis="145px" grow={1}>
          <Button fluid mb={0.5} selected={!active} onClick={() => selectRegion(null)}>
            Всё тело ({organs.length})
          </Button>
          {zones.map((zone) => (
            <Button
              key={zone}
              fluid
              mb={0.5}
              icon={REGIONS[zone]?.icon || 'circle-nodes'}
              selected={active === zone}
              onClick={() => selectRegion(zone)}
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
              {visible.map((organ) => {
                const { slot, locations, position } = organ;
                const stock = locations?.[0];
                const expanded = editing === slot;
                const move = (zone: string) => {
                  selectRegion(null);
                  onMove?.(slot, zone);
                };
                return (
                  <Fragment key={slot}>
                    <Table.Row>
                      <Table.Cell color={organ.modified ? 'good' : undefined}>{organ.name}</Table.Cell>
                      <Table.Cell color="label">
                        {onMove && stock && locations && locations.length > 1 ? (
                          <>
                            <Button
                              aria-label={`Место: ${organ.name}, ${organ.location}`}
                              aria-expanded={expanded}
                              icon={expanded ? 'chevron-up' : 'chevron-down'}
                              iconPosition="right"
                              selected={expanded}
                              color={isMoved(organ) ? 'orange' : undefined}
                              onClick={() => setEditing(expanded ? null : slot)}
                            >
                              {organ.location}
                            </Button>
                            {isMoved(organ) ? (
                              <Button
                                icon="undo"
                                aria-label={`Вернуть ${organ.name}: ${stock.label}`}
                                tooltip={`Штатное место: ${stock.label}`}
                                onClick={() => move(stock.id)}
                              />
                            ) : null}
                          </>
                        ) : organ.location}
                      </Table.Cell>
                    </Table.Row>
                    {expanded && onMove && locations && locations.length > 1 ? (
                      <Table.Row>
                        <Table.Cell colSpan={2} py={0.5}>
                          {locations.map(({ id, label }, index) => (
                            <Button
                              key={id}
                              selected={id === position}
                              disabled={id === position}
                              icon={id === position ? 'check' : undefined}
                              onClick={() => move(id)}
                            >
                              {label}{index === 0 ? ' (штатно)' : ''}
                            </Button>
                          ))}
                        </Table.Cell>
                      </Table.Row>
                    ) : null}
                  </Fragment>
                );
              })}
            </Table>
          ) : (
            <Box color="label">В схеме этого тела внутренние органы не предусмотрены.</Box>
          )}
        </Stack.Item>
      </Stack>
    </Section>
  );
};
