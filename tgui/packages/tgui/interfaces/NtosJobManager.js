import { useBackend } from '../backend';
import { Box, Button, Icon, NoticeBox, Section, Table } from '../components';
import { NtosWindow } from '../layouts';

const PRIORITY_COLOR = '#ffcc66';

/** Приоритетные роли */
const priorityTitleStyle = {
  fontFamily: 'Georgia, "Times New Roman", serif',
  fontWeight: 700,
};

const badgeStyle = {
  flex: '0 0 auto',
  marginLeft: '6px',
  padding: '0 4px',
  border: `1px solid ${PRIORITY_COLOR}`,
  borderRadius: '3px',
  fontSize: '10px',
  lineHeight: '16px',
  color: PRIORITY_COLOR,
  whiteSpace: 'nowrap',
};

const checkboxStyle = (isPriority) => ({
  display: 'flex',
  alignItems: 'center',
  textAlign: 'left',
  ...(isPriority
    ? { backgroundColor: 'rgba(255, 204, 102, 0.22)', color: PRIORITY_COLOR }
    : null),
});

const contentStyle = {
  display: 'flex',
  alignItems: 'center',
  flex: '1 1 auto',
  minWidth: 0,
};

const titleStyle = (isPriority) => ({
  flex: '1 1 auto',
  minWidth: 0,
  overflow: 'hidden',
  textOverflow: 'ellipsis',
  whiteSpace: 'nowrap',
  color: isPriority ? PRIORITY_COLOR : '#ffffff',
  ...(isPriority ? priorityTitleStyle : null),
});

const priorityRowStyle = { backgroundColor: 'rgba(255, 204, 102, 0.10)' };
const priorityEdgeStyle = {
  ...priorityRowStyle,
  borderLeft: `3px solid ${PRIORITY_COLOR}`,
};

export const NtosJobManager = (props) => {
  return (
    <NtosWindow
      width={520}
      height={640}>
      <NtosWindow.Content overflow="auto">
        <NtosJobManagerContent />
      </NtosWindow.Content>
    </NtosWindow>
  );
};

export const NtosJobManagerContent = (props) => {
  const { act, data } = useBackend();
  const {
    authed,
    cooldown,
    self = {},
    employees = [],
    slots = [],
    prioritized = [],
    priorityLimit = 5,
  } = data;
  if (!authed && !self.name) {
    return (
      <NoticeBox>
        Вставленная ID-карта не даёт прав использовать кадровые функции.
      </NoticeBox>
    );
  }
  return (
    <>
      {!!self.name && (
        <Section
          key={`${self.employment_version}-${self.assigned_role}`}
          title="Моя должность">
          <Box>
            {self.name}: <b>{self.job || 'Без должности'}</b>
          </Box>
          {!!self.return_role && (
            <Box color="#c9d1d9" mt={1}>
              Доступно восстановление: {self.return_role}
            </Box>
          )}
          <Box mt={1}>
            {!!self.can_leave && (
              <>
                <Button.Confirm
                  content={self.is_head ? 'Уволиться с поста' : 'Уйти в отпуск'}
                  confirmContent="Подтвердить"
                  color="bad"
                  onClick={() => act(self.is_head ? 'PRG_self_resign' : 'PRG_self_leave', {
                    employment_version: self.employment_version,
                    assigned_role: self.assigned_role,
                  })} />
                {!self.is_head && (
                  <Button.Confirm
                    content="Уволиться окончательно"
                    confirmContent="Подтвердить"
                    color="bad"
                    onClick={() => act('PRG_self_resign', {
                      employment_version: self.employment_version,
                      assigned_role: self.assigned_role,
                    })} />
                )}
              </>
            )}
            {!!self.can_return && (
              <Button
                content="Вернуться в должность"
                color="good"
                onClick={() => act('PRG_self_return', {
                  employment_version: self.employment_version,
                  assigned_role: self.assigned_role,
                })} />
            )}
          </Box>
          {!!self.is_head && (
            <Box fontSize="11px" color="#ff9b2f" mt={1}>
              После ухода с командного поста вернуться на него в этой смене нельзя.
            </Box>
          )}
        </Section>
      )}
      {!!authed && (
        <>
          <Section title="Сотрудники">
            {!employees.length && <NoticeBox>Подчинённых сотрудников сейчас нет.</NoticeBox>}
            {!!employees.length && (
              <Table>
                <Table.Row header>
                  <Table.Cell>Сотрудник</Table.Cell>
                  <Table.Cell>Должность</Table.Cell>
                  <Table.Cell collapsing>Действие</Table.Cell>
                </Table.Row>
                {employees.map(employee => (
                  <Table.Row
                    key={`${employee.ref}-${employee.employment_version}-${employee.assigned_role}`}
                    className="candystripe">
                    <Table.Cell>{employee.name}</Table.Cell>
                    <Table.Cell>{employee.job}</Table.Cell>
                    <Table.Cell collapsing>
                      {!!employee.can_fire && (
                        <Button.Confirm
                          content="Уволить"
                          confirmContent="Подтвердить"
                          color="bad"
                          onClick={() => act('PRG_fire', {
                            target: employee.ref,
                            employment_version: employee.employment_version,
                            assigned_role: employee.assigned_role,
                          })} />
                      )}
                      {!!employee.can_restore && (
                        <Button
                          content="Восстановить"
                          color="good"
                          onClick={() => act('PRG_restore', {
                            target: employee.ref,
                            employment_version: employee.employment_version,
                            assigned_role: employee.assigned_role,
                          })} />
                      )}
                    </Table.Cell>
                  </Table.Row>
                ))}
              </Table>
            )}
          </Section>
          <Section title="Вакансии">
            <Box fontSize="12px" color="#c9d1d9">
              Отмеченная роль видна игрокам в лобби как «Приоритетная вакансия» и
              приносит <b style={{ color: PRIORITY_COLOR }}>×2 метадоллара</b> за час игры.
            </Box>
            <Box fontSize="12px" color="#c9d1d9" mt={1}>
              Приоритетов: <b style={{ color: PRIORITY_COLOR }}>{prioritized.length}</b> из {priorityLimit}
              {cooldown > 0 && (
                <span style={{ color: '#ff9b2f' }}> · Перезарядка: {cooldown} с</span>
              )}
            </Box>
            <Table mt={1}>
              <Table.Row header>
                <Table.Cell>Приоритет</Table.Cell>
                <Table.Cell collapsing>Слоты</Table.Cell>
                <Table.Cell collapsing>Управление</Table.Cell>
              </Table.Row>
              {slots.map(slot => {
                const isPriority = prioritized.includes(slot.title);
                const closed = slot.total <= 0;
                return (
                  <Table.Row key={slot.title} className="candystripe">
                    <Table.Cell style={isPriority ? priorityEdgeStyle : null}>
                      <Button.Checkbox
                        fluid
                        content={
                          <Box as="span" style={contentStyle}>
                            {isPriority && (
                              <Icon
                                name="star"
                                style={{
                                  flex: '0 0 auto',
                                  color: PRIORITY_COLOR,
                                  marginRight: '5px',
                                }}
                              />
                            )}
                            <Box as="span" style={titleStyle(isPriority)}>
                              {slot.title}
                            </Box>
                            {isPriority && (
                              <Box as="span" style={badgeStyle}>
                                М$ ×2
                              </Box>
                            )}
                          </Box>
                        }
                        style={checkboxStyle(isPriority)}
                        disabled={closed}
                        checked={isPriority}
                        onClick={() => act('PRG_priority', { target: slot.title })} />
                    </Table.Cell>
                    <Table.Cell collapsing style={isPriority ? priorityRowStyle : null}>
                      {slot.current} / {slot.total === -1 ? '∞' : slot.total}
                    </Table.Cell>
                    <Table.Cell collapsing style={isPriority ? priorityRowStyle : null}>
                      <Button
                        content="Открыть"
                        disabled={!slot.status_open}
                        onClick={() => act('PRG_open_job', { target: slot.title })} />
                      <Button
                        content="Закрыть"
                        disabled={!slot.status_close}
                        onClick={() => act('PRG_close_job', { target: slot.title })} />
                    </Table.Cell>
                  </Table.Row>
                );
              })}
            </Table>
            <Box mt={1} fontSize="11px" color="#7e90a7">
              Открытие и закрытие вакансий идёт с паузой между операциями.
            </Box>
          </Section>
        </>
      )}
    </>
  );
};
