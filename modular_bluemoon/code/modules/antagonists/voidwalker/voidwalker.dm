// Ported from NovaSector/NovaSector, see README.md in this directory.
/datum/antagonist/voidwalker
	name = "Voidwalker"
	antagpanel_category = "Voidwalker"
	roundend_category = "voidwalkers"
	job_rank = ROLE_VOIDWALKER
	show_name_in_check_antagonists = TRUE
	show_to_ghosts = TRUE
	threat = 2
	ui_name = "AntagInfoVoidwalker"
	ui_intro = FALSE

/datum/antagonist/voidwalker/on_gain()
	var/datum/objective/voidwalker/objective = new
	objective.owner = owner
	objectives += objective
	return ..()

/datum/antagonist/voidwalker/greet()
	to_chat(owner.current, span_boldnotice("Вы — скиталец пустоты. Покажите экипажу красоту космоса: похищайте живых, а не убивайте их."))
	owner.announce_objectives()

/datum/antagonist/voidwalker/admin_add(datum/mind/new_owner, mob/admin)
	if(istype(new_owner.current, /mob/living/simple_animal/voidwalker))
		return ..()
	var/turf/location = get_turf(new_owner.current)
	if(!location)
		return
	var/mob/living/simple_animal/voidwalker/body = new(location)
	new_owner.transfer_to(body)
	new_owner.assigned_role = ROLE_VOIDWALKER
	new_owner.special_role = ROLE_VOIDWALKER
	return ..()

/datum/objective/voidwalker
	explanation_text = "Покажите живым красоту пустоты: уводите их в космическую бездну и возвращайте просветлёнными. Мёртвые не смогут увидеть то, что видели вы. Выживите."

/datum/objective/voidwalker/check_completion()
	return owner?.current && owner.current.stat != DEAD

/datum/round_event_control/voidwalker
	name = "Spawn Voidwalker"
	typepath = /datum/round_event/ghost_role/voidwalker
	weight = 5
	max_occurrences = 1
	min_players = 20
	earliest_start = 30 MINUTES
	category = EVENT_CATEGORY_ENTITIES
	severity = DIRECTOR_SEVERITY_GHOST
	cost = 10
	intensity = 15
	family = "voidwalker"
	director_ghost_jobban = ROLE_VOIDWALKER
	director_ghost_preference = ROLE_VOIDWALKER
	required_round_type = list(ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_DYNAMIC_TEAMBASED)
	description = "Создаёт стеклоподобное существо, похищающее живых членов экипажа в космическую пустоту."

/datum/round_event_control/voidwalker/director_preflight()
	if(!length(voidwalker_spawn_turfs()))
		director_preflight_failure = "на карте нет космических точек появления карпов"
		return FALSE
	return ..()

/proc/voidwalker_spawn_turfs()
	var/list/locations = list()
	for(var/obj/effect/landmark/carpspawn/spawnpoint in GLOB.landmarks_list)
		var/turf/location = get_turf(spawnpoint)
		if(isspaceturf(location) && is_station_level(location.z))
			locations |= location
	return locations

/datum/round_event/ghost_role/voidwalker
	minimum_required = 1
	role_name = "voidwalker"

/datum/round_event/ghost_role/voidwalker/spawn_role()
	var/list/locations = voidwalker_spawn_turfs()
	if(!length(locations))
		return MAP_ERROR
	var/list/candidates = get_candidates(ROLE_VOIDWALKER, null, ROLE_VOIDWALKER)
	if(!length(candidates))
		return NOT_ENOUGH_PLAYERS
	var/mob/dead/observer/selected = pick_n_take(candidates)
	var/mob/living/simple_animal/voidwalker/body = new(pick(locations))
	selected.transfer_ckey(body, FALSE)
	body.mind.assigned_role = ROLE_VOIDWALKER
	body.mind.special_role = ROLE_VOIDWALKER
	body.mind.add_antag_datum(/datum/antagonist/voidwalker)
	message_admins("[ADMIN_LOOKUPFLW(body)] становится скитальцем пустоты в результате события.")
	log_game("[key_name(body)] was spawned as a voidwalker by an event.")
	spawned_mobs += body
	return SUCCESSFUL_SPAWN
