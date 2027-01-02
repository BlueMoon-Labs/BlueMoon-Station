#define EXPEDITION_TIER_REQUIRED_COMPLETIONS 3

// Профили и счётчики побед общие для смены и не меняются при генерации отдельной руины.
/datum/expedition_difficulty
	var/level = 1
	var/title = "I — нормальная"
	// Требуемое число побед в предыдущем тире, а не общее число экспедиций.
	var/required_completions = 0
	// Точное число начальных противников по тирам T1, T2, T3, T4 на всю миссию.
	var/list/enemy_counts = list(12, 0, 0, 0)
	// Только мусор остаётся вероятностным, независимо от численности противника.
	var/trash_spawn_chance = 45
	// WIP: плотность ловушек зарезервирована, генерация пока не реализована.
	var/trap_density = 1
	var/reward_description = "Выбор одной из трёх карточек отделов; наполнение пулов пока не задано"
	// Каждый тир задаёт собственные пулы: тип supply_pack или ящика = вес.
	// Пустой пул выдаёт явно обозначенный шаблон, а не награду другого отдела.
	var/list/department_reward_pools = list(
		ACCOUNT_SRV = list(),
		ACCOUNT_MED = list(),
		ACCOUNT_SCI = list(),
		ACCOUNT_ENG = list(),
		ACCOUNT_CAR = list(),
	)
	var/list/bonus_rewards = list(
		/obj/structure/closet/crate/secure/expedition_vanguard/research = 30,
		/obj/structure/closet/crate/secure/expedition_vanguard/trophies = 40,
		/obj/structure/closet/crate/secure/expedition_vanguard/resources = 20,
		/obj/structure/closet/crate/secure/expedition_vanguard/weapons = 10,
	)
	var/bonus_description = "30%: 3–7 дисков неизученных технологий; 40%: 5–8 трофеев противников миссии; 20%: по 100 ресурсов и 10 БС-кристаллов; 10%: оружие классов Авангарда"
	var/static/list/department_details = list(
		ACCOUNT_SRV = list("title" = "Сервис", "icon" = "utensils"),
		ACCOUNT_MED = list("title" = "Медицинский отсек", "icon" = "briefcase-medical"),
		ACCOUNT_SCI = list("title" = "РНД", "icon" = "flask"),
		ACCOUNT_ENG = list("title" = "Инженерия", "icon" = "wrench"),
		ACCOUNT_CAR = list("title" = "Карго", "icon" = "boxes-stacked"),
		ACCOUNT_SEC = list("title" = "Служба безопасности", "icon" = "shield-halved"),
	)
	// Успешные миссии именно этого тира открывают следующий.
	var/completions = 0

/datum/expedition_difficulty/medium
	level = 2
	title = "II — повышенная"
	required_completions = EXPEDITION_TIER_REQUIRED_COMPLETIONS
	enemy_counts = list(18, 6, 0, 0)
	trash_spawn_chance = 30
	trap_density = 2
	department_reward_pools = list(
		ACCOUNT_SRV = list(),
		ACCOUNT_MED = list(),
		ACCOUNT_SCI = list(),
		ACCOUNT_ENG = list(),
		ACCOUNT_CAR = list(),
	)
	bonus_rewards = null
	bonus_description = "Таблица бонусов II тира ещё не задана: выдаётся пустой шаблон"

/datum/expedition_difficulty/hard
	level = 3
	title = "III — тяжёлая"
	required_completions = EXPEDITION_TIER_REQUIRED_COMPLETIONS
	enemy_counts = list(20, 12, 4, 0)
	trash_spawn_chance = 18
	trap_density = 3
	department_reward_pools = list(
		ACCOUNT_SRV = list(),
		ACCOUNT_MED = list(),
		ACCOUNT_SCI = list(),
		ACCOUNT_ENG = list(),
		ACCOUNT_CAR = list(),
		ACCOUNT_SEC = list(),
	)
	bonus_rewards = null
	bonus_description = "Таблица бонусов III тира ещё не задана: выдаётся пустой шаблон"

/datum/expedition_difficulty/extreme
	level = 4
	title = "IV — экстремальная"
	required_completions = EXPEDITION_TIER_REQUIRED_COMPLETIONS
	enemy_counts = list(24, 16, 6, 2)
	trash_spawn_chance = 8
	trap_density = 4
	department_reward_pools = list(
		ACCOUNT_SRV = list(),
		ACCOUNT_MED = list(),
		ACCOUNT_SCI = list(),
		ACCOUNT_ENG = list(),
		ACCOUNT_CAR = list(),
		ACCOUNT_SEC = list(),
	)
	bonus_rewards = null
	bonus_description = "Таблица бонусов IV тира ещё не задана: выдаётся пустой шаблон"

/datum/expedition_difficulty/proc/is_unlocked()
	if(level == 1)
		return TRUE
	var/datum/expedition_difficulty/previous_tier = SSorbits.expedition_difficulties[level - 1]
	return previous_tier.completions >= required_completions

// Таблицы тем не изменяем: немиссионные сигналы продолжают пользоваться старой генерацией.
/datum/expedition_difficulty/proc/filter_floor_trash(list/floor_spawns, list/excluded_types)
	var/list/trash = list()
	for(var/spawn_type in floor_spawns)
		if(!ispath(spawn_type) || ispath(spawn_type, /mob/living) || (spawn_type in excluded_types))
			continue
		trash[spawn_type] = floor_spawns[spawn_type]
	return trash

// Сначала резервируем весь состав. Если места или таблицы нет, не выдаём частичный спавн за полный.
/datum/expedition_difficulty/proc/spawn_enemies(datum/generator_settings/settings, list/candidate_turfs, datum/orbital_objective/objective)
	if(QDELETED(objective) || QDELETED(settings) || objective.spawned_enemy_counts)
		return FALSE
	if(!objective.planned_enemy_counts)
		objective.planned_enemy_counts = settings.roll_expedition_composition(src)
	var/list/counts = objective.planned_enemy_counts
	if(!islist(counts) || length(counts) != length(settings.expedition_enemy_tiers))
		return FALSE
	var/list/spawn_plan = list()
	for(var/tier in 1 to length(counts))
		var/count = counts[tier]
		if(!isnum(count) || count < 0 || count != round(count))
			return FALSE
		if(!count)
			continue
		var/list/enemy_types = settings.expedition_enemy_tiers[tier]
		if(!length(enemy_types))
			return FALSE
		for(var/enemy_type in enemy_types)
			if(!ispath(enemy_type, /mob/living) || !isnum(enemy_types[enemy_type]) || enemy_types[enemy_type] <= 0)
				return FALSE
		var/list/remaining_types = settings.expedition_diverse_enemies ? enemy_types.Copy() : null
		for(var/index in 1 to count)
			if(settings.expedition_diverse_enemies && !length(remaining_types))
				remaining_types = enemy_types.Copy()
			var/chosen_enemy_type = pickweight(settings.expedition_diverse_enemies ? remaining_types : enemy_types)
			if(settings.expedition_diverse_enemies)
				remaining_types -= chosen_enemy_type
			spawn_plan += list(list("type" = chosen_enemy_type, "tier" = tier))
	var/list/free_turfs = list()
	for(var/turf/open/floor/floor as anything in candidate_turfs)
		if(!floor.is_blocked_turf())
			free_turfs |= floor
	if(length(free_turfs) < length(spawn_plan))
		return FALSE
	settings.customize_expedition_spawn_plan(spawn_plan, src)
	for(var/list/entry as anything in spawn_plan)
		var/mob_type = entry["type"]
		var/mob/living/enemy = new mob_type(pick_n_take(free_turfs))
		enemy.AddComponent(/datum/component/expedition_unit_tier, entry["tier"])
		objective.record_reward_trophies(enemy)
	objective.spawned_enemy_counts = counts.Copy()
	SSorbits.update_objective_computers()
	return TRUE

/datum/component/expedition_unit_tier
	var/tier

/datum/component/expedition_unit_tier/Initialize(unit_tier)
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE
	tier = unit_tier
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))

/datum/component/expedition_unit_tier/proc/on_examine(datum/source, mob/examiner, list/examine_text)
	SIGNAL_HANDLER
	examine_text += span_notice("Классификация противника экспедиции: T[tier].")

#undef EXPEDITION_TIER_REQUIRED_COMPLETIONS
