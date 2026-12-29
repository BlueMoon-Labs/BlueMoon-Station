import { useState } from 'react';

import { useBackend } from '../backend';
import { Box, Button, LabeledList, NoticeBox, Section } from '../components';
import { PlanetIcon } from '../components/PlanetIcon';
import { Window } from '../layouts';

export const Objective = () => {
  const { act, data } = useBackend();
  const {
    possible_objectives = [],
    selected_objective = null,
    difficulties = [],
    completions = 0,
    pending_rewards = 0,
  } = data;
  return (
    <Window width={650} height={720} resizable>
      <Window.Content scrollable>
        <Section title="Экспедиции Авангарда">
          <Box mb={1}>Успешных экспедиций за смену: {completions}</Box>
          <Box mb={1}>Ящиков ожидает доставки: {pending_rewards}</Box>
          <NoticeBox>
            За миссии выдаётся снабжение, без кредитов и очков. Награды
            доставляются ближайшим рейсом шаттла карго. Ловушки — в разработке.
          </NoticeBox>
        </Section>
        <Section title="Допуск к сложности">
          {difficulties.map((difficulty) => (
            <Box key={difficulty.level} mb={0.5}>
              {difficulty.title}: {completions >= difficulty.required_completions
                ? 'открыта'
                : `после ${difficulty.required_completions} побед (ещё ${difficulty.required_completions - completions})`}
            </Box>
          ))}
        </Section>
        {!!selected_objective && (
          <MissionCard
            key={`active-${selected_objective.id}`}
            objective={selected_objective}
            difficulties={difficulties}
            completions={completions}
            active
            onRemove={() => act('remove')}
          />
        )}
        {possible_objectives.length === 0 && (
          <NoticeBox>Новые контракты пока не поступили.</NoticeBox>
        )}
        {possible_objectives.map((objective) => (
          <MissionCard
            key={objective.id}
            objective={objective}
            difficulties={difficulties}
            completions={completions}
            busy={!!selected_objective}
            onAssign={(difficulty) => act('assign', {
              id: objective.id,
              difficulty,
            })}
          />
        ))}
      </Window.Content>
    </Window>
  );
};

const MissionCard = (props) => {
  const {
    objective, difficulties, completions, active, busy, onAssign, onRemove,
  } = props;
  const [chosenLevel, setChosenLevel] = useState(1);
  const level = active ? objective.difficulty_level : chosenLevel;
  const difficulty = difficulties.find((entry) => entry.level === level);
  if (!difficulty) {
    return null;
  }
  const enemyCounts = objective.spawned_enemy_counts || difficulty.enemy_counts;
  const enemyProfile = !objective.spawned_enemy_counts
    && objective.enemy_profiles?.[level - 1];
  return (
    <Section title={`${active ? 'Выполняется: ' : 'Миссия: '}${objective.name}`}>
      {!!objective.planet_biome && <PlanetIcon biome={objective.planet_biome} />}
      <LabeledList>
        <LabeledList.Item label="Место высадки">
          {objective.biome_name || 'Космическая руина'}
        </LabeledList.Item>
        <LabeledList.Item label="Тип миссии">
          {objective.mission_type}
        </LabeledList.Item>
        <LabeledList.Item label="Сложность">
          {difficulty.title}
        </LabeledList.Item>
        <LabeledList.Item label="Тип сигнала">
          {objective.signal_type}
        </LabeledList.Item>
        <LabeledList.Item label="Основных целей">
          {objective.target_count}
        </LabeledList.Item>
        <LabeledList.Item label="Задача">
          {objective.target_description}
        </LabeledList.Item>
        <LabeledList.Item label="Начальный состав врага">
          {enemyProfile ? (
            <>
              {enemyProfile.min.map((minimum, index) => {
                const maximum = enemyProfile.max[index];
                const chance = enemyProfile.chance[index];
                const amount = minimum === maximum ? minimum : `${minimum}–${maximum}`;
                return `T${index + 1}: ${amount}${maximum > 0 && chance < 100 ? ` (шанс ${chance}%)` : ''}`;
              }).join(', ')}
              <Box color="label">Точный состав определяется при генерации руины.</Box>
            </>
          ) : (
            <>
              {enemyCounts.reduce((total, count) => total + count, 0)} юнитов
              {' — '}{enemyCounts.map((count, index) => `T${index + 1}: ${count}`).join(', ')}
            </>
          )}
        </LabeledList.Item>
        <LabeledList.Item label="Награда">
          {difficulty.reward}
        </LabeledList.Item>
        <LabeledList.Item label="Бонус Авангарду">
          Отдельный ящик с вероятностью {difficulty.bonus_chance}%
        </LabeledList.Item>
      </LabeledList>
      <Box my={1}>{objective.description}</Box>
      {!active && (
        <Box mb={1}>
          {difficulties.map((entry) => (
            <Button
              key={entry.level}
              selected={entry.level === chosenLevel}
              disabled={busy || completions < entry.required_completions}
              icon={completions < entry.required_completions ? 'lock' : 'signal'}
              onClick={() => setChosenLevel(entry.level)}>
              {entry.title}
            </Button>
          ))}
        </Box>
      )}
      {active ? (
        <Button.Confirm icon="trash" color="bad" onClick={onRemove}>
          Отказаться от миссии
        </Button.Confirm>
      ) : (
        <Button
          icon="check"
          disabled={busy || completions < difficulty.required_completions}
          onClick={() => onAssign(chosenLevel)}>
          Принять миссию
        </Button>
      )}
    </Section>
  );
};
