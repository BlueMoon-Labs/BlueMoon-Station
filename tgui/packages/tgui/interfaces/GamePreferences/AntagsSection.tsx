import { useBackend } from '../../backend';
import {
  Box,
  Button,
  Dropdown,
  NumberInput,
  Section,
  Stack,
  Tooltip,
} from '../../components';

const DISABLED = -1;
const HIGH = 0;
const LOW = 1;

type AntagRole = {
  name: string;
  description: string | null;
  sprite: string;
  priority: number;
  banned: boolean;
};

type AntagData = {
  antag_roles: Record<string, AntagRole>;
  antag_groups: { name: string; roles: string[] }[];
  no_antag: boolean;
  midround_antag: boolean;
  preferred_chaos_level: number;
  antag_objective_style: string;
  antag_objective_styles: { value: string; name: string; description: string }[];
};

type AntagCardProps = {
  role: AntagRole;
  onToggle: (enabled: boolean) => void;
  onPriority: (value: number) => void;
};

function AntagCard({ role, onToggle, onPriority }: AntagCardProps) {
  const enabled = role.priority !== DISABLED;
  const state = role.banned ? 'banned' : enabled ? 'on' : 'off';
  const priorityLabel = role.priority === HIGH ? 'Высокий' : 'Низкий';

  return (
    <div className="GamePreferences__antag-card">
      <div className="GamePreferences__antag-name">{role.name}</div>
      <Tooltip content={role.banned ? 'На эту роль действует бан.' : role.description}>
        <span>
          <button
            type="button"
            className={`GamePreferences__antag-portrait GamePreferences__antag-portrait--${state}`}
            aria-label={role.name}
            aria-pressed={enabled}
            disabled={role.banned}
            onClick={() => onToggle(!enabled)}>
            <span className={`antagprefs96x96 ${role.sprite}`} aria-hidden="true" />
          </button>
        </span>
      </Tooltip>
      {enabled && !role.banned ? (
        <Button
          aria-label={`Приоритет: ${role.name}`}
          tooltip="Нажмите, чтобы сменить приоритет выдачи"
          onClick={() => onPriority(role.priority === HIGH ? LOW : HIGH)}>
          {priorityLabel}
        </Button>
      ) : (
        <Box color="label">{role.banned ? 'Заблокировано' : 'Отключено'}</Box>
      )}
    </div>
  );
}

export function AntagsSection() {
  const { act, data } = useBackend<AntagData>();
  const { antag_groups, antag_roles, no_antag, midround_antag } = data;
  const objectiveStyles = data.antag_objective_styles || [];
  const currentStyle = objectiveStyles.find((style) => style.value === data.antag_objective_style);

  if (!antag_groups || !antag_roles) {
    return null;
  }

  function setRoles(roles: string[], enabled: boolean) {
    act('set_antags', { roles, enabled });
  }

  return (
    <Stack vertical fill>
      <Stack.Item grow basis={0}>
        <Section fill scrollable>
          <Box color="label" mb={1}>
            Нажмите на портрет, чтобы включить или выключить роль. Роли,
            показанные в нескольких группах, используют общий приоритет.
          </Box>
          {!!no_antag && (
            <Box color="average" mb={1}>
              Выдача антагонистов отключена в общих настройках ниже.
            </Box>
          )}
          {antag_groups.map(({ name, roles }) => (
            <Section
              key={name}
              title={name}
              mb={1}
              buttons={(
                <>
                  <Button
                    color="good"
                    disabled={!roles.some((key) => !antag_roles[key].banned && antag_roles[key].priority === DISABLED)}
                    onClick={() => setRoles(roles, true)}>
                    Включить все
                  </Button>
                  <Button
                    color="bad"
                    disabled={!roles.some((key) => antag_roles[key].priority !== DISABLED)}
                    onClick={() => setRoles(roles, false)}>
                    Выключить все
                  </Button>
                </>
              )}>
              <div className="GamePreferences__antag-grid">
                {roles.map((key) => (
                  <AntagCard
                    key={key}
                    role={antag_roles[key]}
                    onToggle={(enabled) => setRoles([key], enabled)}
                    onPriority={(value) => act('set_antag_priority', { role: key, value })}
                  />
                ))}
              </div>
            </Section>
          ))}
        </Section>
      </Stack.Item>
      <Stack.Item>
        <Section title="Общие настройки антагонистов">
          <Box mb={1}>
            <Button.Checkbox
              checked={!no_antag}
              tooltip="Разрешить получение ролей антагонистов"
              onClick={() => act('toggle_gameplay', { flag: 'no_antag' })}>
              Разрешить роли антагонистов
            </Button.Checkbox>
            <Button.Checkbox
              checked={midround_antag}
              tooltip="Разрешить выдачу антагониста после начала раунда"
              onClick={() => act('toggle_gameplay', { flag: 'midround_antag' })}>
              Антагонисты в ходе раунда
            </Button.Checkbox>
          </Box>
          <Stack vertical>
            <Stack.Item>
              <Stack align="center" fill>
                <Stack.Item grow>
                  <Box>Предпочитаемый уровень хаоса</Box>
                  <Box color="label">0 — минимальный, 3 — максимальный хаос</Box>
                </Stack.Item>
                <Stack.Item>
                  <NumberInput
                    width="80px"
                    minValue={0}
                    maxValue={3}
                    step={1}
                    value={Number(data.preferred_chaos_level ?? 2)}
                    onChange={(e, value) => act('set_gfx_val', { flag: 'preferred_chaos_level', value })}
                  />
                </Stack.Item>
              </Stack>
            </Stack.Item>
            {objectiveStyles.length > 0 && (
              <Stack.Item>
                <Stack align="center" fill>
                  <Stack.Item grow>
                    <Box>Стиль заданий</Box>
                    <Box color="label">{currentStyle?.description}</Box>
                  </Stack.Item>
                  <Stack.Item>
                    <Dropdown
                      width="150px"
                      options={objectiveStyles.map((style) => style.name)}
                      selected={currentStyle?.name}
                      onSelected={(name) => {
                        const style = objectiveStyles.find((option) => option.name === name);
                        if (style) act('set_antag_objective_style', { value: style.value });
                      }}
                    />
                  </Stack.Item>
                </Stack>
              </Stack.Item>
            )}
          </Stack>
        </Section>
      </Stack.Item>
    </Stack>
  );
}
