// Adapted from NovaSector's MCR-01 maintenance panel.
import { useBackend } from '../backend';
import { Button, LabeledList, NoticeBox, ProgressBar, Section } from '../components';
import { Window } from '../layouts';

const PowerCell = ({ act, cell }) => (
  <Section
    title="Power Cell"
    buttons={
      <Button icon="eject" disabled={!cell} onClick={() => act('eject_cell')}>
        Eject cell
      </Button>
    }
  >
    {cell ? (
      <LabeledList>
        <LabeledList.Item label="Type">{cell.name}</LabeledList.Item>
        <LabeledList.Item label="Status">
          {cell.meltdown ? 'Malfunction' : cell.charge ? 'Nominal' : 'Depleted'}
        </LabeledList.Item>
        <LabeledList.Item label="Charge">
          <ProgressBar
            value={cell.charge}
            maxValue={cell.max_charge}
            ranges={{
              good: [cell.max_charge * 0.85, cell.max_charge],
              average: [cell.max_charge * 0.25, cell.max_charge * 0.85],
              bad: [0, cell.max_charge * 0.25],
            }}
          >
            {cell.charge} / {cell.max_charge} MF
          </ProgressBar>
        </LabeledList.Item>
        <LabeledList.Item label="Upgrades">
          {cell.attachments?.join(', ') || 'None'}
        </LabeledList.Item>
      </LabeledList>
    ) : (
      <NoticeBox color="bad">No cell installed.</NoticeBox>
    )}
  </Section>
);

const PhaseEmitter = ({ act, emitter, hasCell, heatBonus }) => (
  <Section
    title="Phase Emitter"
    buttons={
      <Button icon="eject" disabled={!emitter} onClick={() => act('eject_emitter')}>
        Eject emitter
      </Button>
    }
  >
    {emitter ? (
      <>
        <LabeledList>
          <LabeledList.Item label="Type">{emitter.name}</LabeledList.Item>
          <LabeledList.Item label="Temperature">
            <ProgressBar
              value={emitter.heat_percent}
              maxValue={100}
              ranges={{ good: [0, 40], average: [40, 70], bad: [70, Infinity] }}
            >
              {emitter.current_heat} / {emitter.max_heat} C ({emitter.heat_percent}%)
            </ProgressBar>
          </LabeledList.Item>
          <LabeledList.Item label="Integrity">
            <ProgressBar value={emitter.integrity} maxValue={emitter.max_integrity}>
              {emitter.integrity} / {emitter.max_integrity}
            </ProgressBar>
          </LabeledList.Item>
          <LabeledList.Item label="Thermal throttle">
            {emitter.throttle_percentage}%{' '}
            <Button
              icon="wrench"
              color="bad"
              disabled={!emitter.hacked || emitter.damaged}
              onClick={() => act('overclock_emitter')}
            >
              Overclock
            </Button>
          </LabeledList.Item>
          <LabeledList.Item label="Passive cooling">
            {emitter.heat_dissipation + heatBonus} C/s
          </LabeledList.Item>
          <LabeledList.Item label="Active cooling">
            <Button
              icon="snowflake"
              selected={!!emitter.cooling_system}
              disabled={emitter.damaged || (!hasCell && !emitter.cooling_system)}
              onClick={() => act('toggle_cooling')}
            >
              {emitter.cooling_system ? 'Online' : 'Offline'}
            </Button>{' '}
            {emitter.cooling_system_rate} C/s
          </LabeledList.Item>
          <LabeledList.Item label="Extra firing delay">
            {emitter.process_time / 10} s
          </LabeledList.Item>
        </LabeledList>
        {!!emitter.damaged && <NoticeBox color="bad">Phase emitter damaged.</NoticeBox>}
        {!emitter.damaged && emitter.heat_percent >= emitter.throttle_percentage && (
          <NoticeBox color="average">Thermal throttle active.</NoticeBox>
        )}
        {emitter.heat_percent > 100 && <NoticeBox color="bad">Overheating!</NoticeBox>}
      </>
    ) : (
      <NoticeBox color="bad">No phase emitter installed.</NoticeBox>
    )}
  </Section>
);

export const MicrofusionGunControl = () => {
  const { act, data } = useBackend();
  const { gun_name, gun_desc, gun_heat_dissipation, cell, emitter, attachments = [] } = data;
  return (
    <Window title={'Micron Control Systems: ' + gun_name} width={500} height={640}>
      <Window.Content scrollable>
        <Section title={gun_name}>{gun_desc}</Section>
        <PowerCell act={act} cell={cell} />
        <PhaseEmitter
          act={act}
          emitter={emitter}
          hasCell={!!cell}
          heatBonus={gun_heat_dissipation}
        />
        <Section title="Attachments">
          {attachments.length ? (
            attachments.map(attachment => (
              <Section
                key={attachment.ref}
                title={`${attachment.name} (${attachment.slot})`}
                buttons={
                  <>
                    {!!attachment.can_set_color && (
                      <Button
                        icon="palette"
                        onClick={() => act('set_color', { attachment_ref: attachment.ref })}
                      >
                        Beam colour
                      </Button>
                    )}
                    <Button
                      icon="eject"
                      onClick={() => act('remove_attachment', { attachment_ref: attachment.ref })}
                    >
                      Eject
                    </Button>
                  </>
                }
              >
                {attachment.desc}
              </Section>
            ))
          ) : (
            <NoticeBox>No attachments installed.</NoticeBox>
          )}
        </Section>
      </Window.Content>
    </Window>
  );
};
