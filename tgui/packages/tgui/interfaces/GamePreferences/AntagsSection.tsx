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
  antag_ban_status: 'ready' | 'loading' | 'unavailable';
  no_antag: boolean;
  midround_antag: boolean;
  preferred_chaos_level: number;
  antag_objective_style: string;
  antag_objective_styles: { value: string; name: string; description: string }[];
};

type AntagCardProps = {
  role: AntagRole;
  bansReady: boolean;
  onToggle: (enabled: boolean) => void;
  onPriority: (value: number) => void;
};

function AntagCard({ role, bansReady, onToggle, onPriority }: AntagCardProps) {
  const enabled = role.priority !== DISABLED;
  const state = role.banned ? 'banned' : enabled ? 'on' : 'off';
  const priorityLabel = role.priority === HIGH ? 'Высокий' : 'Низкий';

  return (
    <div className="GamePreferences__antag-card">
      <div className="GamePreferences__antag-name">{role.name}</div>
      <Tooltip content={role.banned ? 'На эту роль действует бан. Сохранённое согласие можно отозвать.' : role.description}>
        <span>
          <button
            type="button"
            className={`GamePreferences__antag-portrait GamePreferences__antag-portrait--${state}`}
            aria-label={role.name}
            aria-pressed={enabled}
            disabled={!enabled && (role.banned || !bansReady)}
            onClick={() => onToggle(!enabled)}>
            <span className={`antagprefs96x96 ${role.sprite}`} aria-hidden="true" />
          </button>
        </span>
      </Tooltip>
      {enabled && !role.banned ? (
        <Button
          aria-label={`Приоритет: ${role.name}`}
          disabled={!bansReady}
          tooltip="Нажмите, чтобы сменить приоритет выдачи"
          onClick={() => onPriority(role.priority === HIGH ? LOW : HIGH)}>
          {priorityLabel}
        </Button>
      ) : (
        <Box color="label">
          {role.banned ? (enabled ? 'Заблокировано · выбрано' : 'Заблокировано') : 'Отключено'}
        </Box>
      )}
    </div>
  );
}

export function AntagsSection() {
  const { act, data } = useBackend<AntagData>();
  const { antag_ban_status, antag_groups, antag_roles, no_antag, midround_antag } = data;
  const bansReady = antag_ban_status === 'ready';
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
            Нажмите на портрет, чтобы включить или выключить роль.
            Если роль есть в нескольких группах, изменение применяется во всех её карточках.
          </Box>
          {!!no_antag && (
            <Box color="average" mb={1}>
              Обычное назначение по предпочтениям отключено. У отдельных событий
              и опросов призраков свои условия участия.
            </Box>
          )}
          <Box role="status">
            {antag_ban_status === 'loading' && (
              <Box color="label" mb={1}>Проверяются ограничения ролей. Пока можно только отключать роли.</Box>
            )}
            {antag_ban_status === 'unavailable' && (
              <Box color="average" mb={1}>
                Не удалось проверить ограничения ролей. Пока можно только отключать роли.{' '}
                <Button onClick={() => act('retry_antag_bans')}>Повторить проверку</Button>
              </Box>
            )}
          </Box>
          {antag_groups.map(({ name, roles }) => (
            <Section
              key={name}
              title={name}
              mb={1}
              buttons={(
                <>
                  <Button
                    color="good"
                    disabled={!bansReady || !roles.some((key) => !antag_roles[key].banned && antag_roles[key].priority === DISABLED)}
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
                    bansReady={bansReady}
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
              tooltip="Участвовать в обычном назначении антагонистов по предпочтениям. Отдельные события и опросы призраков используют свои условия."
              onClick={() => act('toggle_gameplay', { flag: 'no_antag' })}>
              Разрешить роли антагонистов
            </Button.Checkbox>
            <Button.Checkbox
              checked={midround_antag}
              tooltip="Участвовать в подборе после начала раунда, если этот режим учитывает переключатель"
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
