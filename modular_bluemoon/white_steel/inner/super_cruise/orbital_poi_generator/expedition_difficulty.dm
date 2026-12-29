// Профили общие для смены и не меняются при генерации отдельной руины.
/datum/expedition_difficulty
	var/level = 1
	var/title = "I — нормальная"
	var/required_completions = 0
	// Точное число начальных противников по тирам T1, T2, T3, T4 на всю миссию.
	var/list/enemy_counts = list(12, 0, 0, 0)
	// Только мусор остаётся вероятностным, независимо от численности противника.
	var/trash_spawn_chance = 45
	// WIP: плотность ловушек зарезервирована, генерация пока не реализована.
	var/trap_density = 1
	var/bonus_chance = 10
	var/reward_description = "Сервисный или хозяйственный ящик"
	var/list/reward_packs = list(
		/datum/supply_pack/service/wrapping_paper,
		/datum/supply_pack/service/cargo_supples,
		/datum/supply_pack/service/lightbulbs,
		/datum/supply_pack/service/janitor/starter,
	)
	var/list/bonus_packs = list(/datum/supply_pack/emergency/medemergencylite, /datum/supply_pack/emergency/mre)
	var/list/reward_crates

/datum/expedition_difficulty/medium
	level = 2
	title = "II — повышенная"
	required_completions = 2
	enemy_counts = list(18, 6, 0, 0)
	trash_spawn_chance = 30
	trap_density = 2
	bonus_chance = 20
	reward_description = "Инженерное или медицинское снабжение"
	reward_packs = list(
		/datum/supply_pack/engineering/engiequipment,
		/datum/supply_pack/engineering/tools,
		/datum/supply_pack/medical/supplies,
		/datum/supply_pack/medical/surgery,
	)
	bonus_packs = list(/datum/supply_pack/service/minerkit, /datum/supply_pack/medical/surgery)

/datum/expedition_difficulty/hard
	level = 3
	title = "III — тяжёлая"
	required_completions = 5
	enemy_counts = list(20, 12, 4, 0)
	trash_spawn_chance = 18
	trap_density = 3
	bonus_chance = 30
	reward_description = "Оружейный ящик или боевое снаряжение"
	reward_packs = list(
		/datum/supply_pack/security/laser,
		/datum/supply_pack/security/ammo,
		/datum/supply_pack/security/armor,
		/datum/supply_pack/security/plate_carriers,
	)
	bonus_packs = list(/datum/supply_pack/security/armor, /datum/supply_pack/security/laser)

/datum/expedition_difficulty/extreme
	level = 4
	title = "IV — экстремальная"
	required_completions = 9
	enemy_counts = list(24, 16, 6, 2)
	trash_spawn_chance = 8
	trap_density = 4
	bonus_chance = 40
	reward_description = "Уникальный экспедиционный ящик IV уровня (пока пустой шаблон)"
	reward_packs = null
	bonus_packs = list(/datum/supply_pack/security/modsuit, /datum/supply_pack/medical/upgraded_surgery_tools)
	reward_crates = list(
		/obj/structure/closet/crate/secure/expedition_elite/assault,
		/obj/structure/closet/crate/secure/expedition_elite/support,
		/obj/structure/closet/crate/secure/expedition_elite/research,
	)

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
