/obj/effect/eldritch
	name = "transmutation rune"
	desc = "Круг неизвестных знаков, заполненный густой чёрной смолой."
	anchored = TRUE
	icon_state = ""
	resistance_flags = FIRE_PROOF | UNACIDABLE | ACID_PROOF
	layer = SIGIL_LAYER
	var/is_in_use = FALSE
	var/ritual_interrupted = FALSE
	var/ritual_interrupt_reason
	var/mob/living/ritual_user
	var/ritual_user_walked = FALSE
	var/obj/effect/temp_visual/heretic_ritual/ritual_visual
	var/obj/effect/heretic_ritual_crescendo/ascension_crescendo
	var/list/reserved_atoms = list()
	var/list/reserved_locations = list()
	var/list/reserved_stack_amounts = list()
	var/list/ascension_body_images = list()
	var/client/ascension_preview_client
	var/datum/mind/ascension_preview_mind
	var/mob/living/carbon/human/stasis_target
	var/datum/status_effect/incapacitating/paralyzed/heretic_ritual/stasis_restraint

/obj/effect/eldritch/Initialize(mapload)
	. = ..()
	var/image/silicon_image = image(icon = 'icons/effects/eldritch.dmi', icon_state = null, loc = src)
	silicon_image.override = TRUE
	add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/silicons, "heretic_rune", silicon_image)
	GLOB.heretic_runes += src

/obj/effect/eldritch/Destroy()
	GLOB.heretic_runes -= src
	ritual_interrupt_reason ||= "Руна разрушена."
	if(isturf(loc))
		new /obj/effect/temp_visual/heretic_ritual/erase(loc, rune_path, null, HERETIC_RUNE_VISUAL_ERASE, src)
	release_atoms()
	return ..()

/obj/effect/eldritch/examine(mob/user)
	. = ..()
	if(IS_HERETIC(user))
		. += span_notice("Положите компоненты на руну или рядом с ней и коснитесь круга, чтобы выбрать изученный ритуал. Перемещение компонентов прервёт обряд; тела, которые вы тащили, на старте отпускаются.")
		. += span_notice("Поверженную цель охоты на своей руне или рядом можно увести в изнанку, подальше от свидетелей: коснитесь руны с намерением «Помощь» и выберите «[HERETIC_POCKET_RUNE_CHOICE]».")
		var/preparation = preparation_hint(user)
		if(preparation)
			. += span_notice(preparation)
	else if(!IS_HERETIC_MONSTER(user))
		. += span_notice("Это знак еретика, о нём стоит сообщить службе безопасности. Нулевой жезл сотрёт круг одним касанием, Библия - тоже, но если по кругу уже бежит обряд, её придётся держать на нём [DisplayTimeText(HERETIC_RUNE_BIBLE_ERASE_TIME)]. Стёртый круг срывает обряд.")

/obj/effect/eldritch/proc/preparation_hint(mob/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_void/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_void)
	return knowledge?.rune_hint(user, get_turf(src))

/obj/effect/eldritch/attack_hand(mob/living/user, list/modifiers)
	. = ..()
	if(!.)
		try_activate(user)

/obj/effect/eldritch/proc/try_activate(mob/living/user)
	if(!IS_HERETIC(user) || heretic_incapacitated(user) || !Adjacent(user) || is_in_use)
		return
	is_in_use = TRUE
	INVOKE_ASYNC(src, PROC_REF(activate), user)

/obj/effect/eldritch/attackby(obj/item/item, mob/living/user)
	. = ..()
	var/bible = istype(item, /obj/item/storage/book/bible)
	if(!bible && !istype(item, /obj/item/nullrod))
		return
	if(bible && ritual_user)
		user.visible_message(span_warning("[user] прижимает [item] к кругу, по которому бежит обряд."), span_notice("По кругу бежит обряд: держите [item] на нём [DisplayTimeText(HERETIC_RUNE_BIBLE_ERASE_TIME)], чтобы стереть его."))
		if(!do_after(user, HERETIC_RUNE_BIBLE_ERASE_TIME, target = src) || QDELETED(src))
			return
	to_chat(user, span_notice("Вы разрушаете ритуальный круг с помощью [item]."))
	log_game("[key_name(user)] разрушает руну трансмутации с помощью [item] в [AREACOORD(src)].")
	qdel(src)

/obj/effect/eldritch/proc/erase_by(mob/living/user, obj/item/tool)
	if(is_in_use)
		to_chat(user, span_warning("Сейчас руна проводит ритуал."))
		return FALSE
	if(!do_after(user, 2 SECONDS, target = src) || QDELETED(src) || is_in_use || !IS_HERETIC(user) || !user.is_holding(tool))
		return FALSE
	log_game("[key_name(user)] стирает руну трансмутации в [AREACOORD(src)].")
	qdel(src)
	return TRUE

/obj/effect/eldritch/proc/activate(mob/living/user)
	var/datum/antagonist/heretic/heretic = user.mind?.has_antag_datum(/datum/antagonist/heretic)
	if(!heretic)
		is_in_use = FALSE
		return
	var/list/rituals = list()
	var/mob/living/carbon/human/pocket_victim = pocket_door_victim(user)
	if(pocket_victim)
		rituals[HERETIC_POCKET_RUNE_CHOICE] = pocket_victim
	for(var/knowledge_type in heretic.researched_knowledge)
		var/datum/eldritch_knowledge/knowledge = heretic.researched_knowledge[knowledge_type]
		if(length(knowledge.required_atoms))
			rituals[knowledge.ritual_menu_name()] = knowledge
	var/choice = prompt_ritual(user, rituals)
	if(pocket_victim && choice == HERETIC_POCKET_RUNE_CHOICE)
		if(!QDELETED(src) && !QDELETED(user) && !heretic_incapacitated(user) && Adjacent(user))
			pull_behind_rune(user, pocket_victim)
	else if(!QDELETED(src) && !QDELETED(user) && IS_HERETIC(user) && !heretic_incapacitated(user) && Adjacent(user) && rituals[choice])
		var/datum/eldritch_knowledge/ritual = rituals[choice]
		if(ritual.type == /datum/eldritch_knowledge/spell/basic && !heretic.hunt_target_available(heretic.hunt_target))
			reject_ritual(user, ritual, heretic.hunt_target_unavailable_reason(heretic.hunt_target))
			log_game("Отказ подношения [key_name(user)] в [AREACOORD(src)]: [heretic.hunt_target_unavailable_reason(heretic.hunt_target)]")
		else
			if(ritual.type == /datum/eldritch_knowledge/spell/basic)
				release_petrified_hunt_target(user, heretic)
			do_ritual(user, ritual)
	if(!QDELETED(src))
		release_atoms()
		is_in_use = FALSE

/// Разбитая статуя горгульи рассыпает тело в пыль, поэтому цель из камня выпускает сама руна.
/obj/effect/eldritch/proc/release_petrified_hunt_target(mob/living/user, datum/antagonist/heretic/heretic)
	var/mob/living/carbon/human/target = heretic.hunt_target?.current
	var/obj/structure/statue/gargoyle/statue = target?.loc
	if(!istype(statue) || statue.petrified_mob != target || !isturf(statue.loc) || get_dist(statue, src) > 1)
		return FALSE
	statue.visible_message(span_warning("Знаки руны раскалывают камень, и [target] падает из статуи."))
	qdel(statue)
	target.Paralyze(HERETIC_PETRIFIED_RELEASE_PARALYZE)
	log_game("Руна [key_name(user)] выпускает цель [key_name(target)] из каменной формы в [AREACOORD(src)].")
	return TRUE

/obj/effect/eldritch/proc/prompt_ritual(mob/living/user, list/rituals)
	// Открытый список выбора держит руну в памяти; без таймаута она не собирается после удаления.
	return tgui_input_list(user, "Какой обряд провести? Компоненты должны лежать на руне или в одной клетке от неё. [preparation_hint(user)]", "Трансмутация", rituals, timeout = HERETIC_RITUAL_CHOICE_TIMEOUT)

/obj/effect/eldritch/proc/collect_ritual_atoms(mob/living/user)
	. = list()
	for(var/atom/movable/nearby in range(1, src))
		if(nearby == src || nearby == user || !isturf(nearby.loc) || nearby.invisibility || GLOB.heretic_ritual_reservations[nearby])
			continue
		if(isitem(nearby))
			var/obj/item/item = nearby
			if(item.item_flags & ABSTRACT)
				continue
		. += nearby

/// Подбор с возвратом: нож не должен занимать общее требование «предмет», если он нужен отдельному требованию.
/obj/effect/eldritch/proc/match_recipe_requirements(list/requirements, index, list/candidates, list/usage)
	if(index > length(requirements))
		return TRUE
	var/required_type = requirements[index]
	for(var/atom/movable/candidate in candidates)
		if(!istype(candidate, required_type))
			continue
		var/available = 1
		if(isstack(candidate))
			var/obj/item/stack/stack = candidate
			if(stack.is_cyborg)
				continue
			available = stack.amount
		var/used = usage[candidate] || 0
		if(used >= available)
			continue
		usage[candidate] = used + 1
		if(match_recipe_requirements(requirements, index + 1, candidates, usage))
			return TRUE
		if(used)
			usage[candidate] = used
		else
			usage -= candidate
	return FALSE

/obj/effect/eldritch/proc/select_recipe_atoms(datum/eldritch_knowledge/ritual, list/atoms, list/selected_atoms, list/stack_usage, mob/living/user)
	if(ritual.blade_limit_reason(user) || !ritual.recipe_snowflake_check(atoms, get_turf(src), selected_atoms, user))
		return FALSE
	if(istype(ritual, /datum/eldritch_knowledge/final_eldritch))
		for(var/mob/living/carbon/human/body in atoms.Copy())
			if(!(body in selected_atoms))
				atoms -= body
	for(var/mob/living/living_ingredient in atoms.Copy())
		if(living_ingredient.stat != DEAD && !(ritual.type == /datum/eldritch_knowledge/spell/basic && (living_ingredient in selected_atoms)))
			atoms -= living_ingredient
	var/list/usage = list()
	if(!match_recipe_requirements(ritual.required_atoms, 1, atoms, usage))
		return FALSE
	for(var/atom/movable/ingredient in usage)
		selected_atoms |= ingredient
		if(isstack(ingredient))
			stack_usage[ingredient] = usage[ingredient]
	return TRUE

/obj/effect/eldritch/proc/reserve_atoms(list/selected_atoms, mob/living/user)
	for(var/atom/movable/ingredient in selected_atoms)
		if(QDELETED(ingredient) || GLOB.heretic_ritual_reservations[ingredient])
			return FALSE
	ritual_interrupted = FALSE
	ritual_interrupt_reason = null
	for(var/atom/movable/ingredient in selected_atoms)
		reserved_atoms |= ingredient
		reserved_locations[ingredient] = ingredient.loc
		GLOB.heretic_ritual_reservations[ingredient] = src
		if(isstack(ingredient))
			var/obj/item/stack/stack = ingredient
			reserved_stack_amounts[stack] = stack.amount
		// Тело на буксире у исполнителя уехало бы за его шагом и сорвало обряд; чужой буксир не трогаем.
		var/mob/living/body = ingredient
		if(user && (ingredient.pulledby == user || (isliving(body) && body.buckled?.pulledby == user)))
			user.stop_pulling()
		RegisterSignal(ingredient, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING), PROC_REF(on_ingredient_changed))
	return TRUE

/obj/effect/eldritch/proc/on_ingredient_changed(datum/source)
	SIGNAL_HANDLER
	ritual_interrupted = TRUE
	if(source && (source == ritual_user || source == ascension_preview_mind))
		ritual_interrupt_reason ||= "Исполнитель вышел из игры, пропал или сменил тело."
	else if(!ritual_interrupt_reason)
		ritual_interrupt_reason = ingredient_change_reason(source)
	clear_hunt_stasis()
	clear_ascension_body_preview()

/obj/effect/eldritch/proc/ingredient_change_reason(atom/movable/ingredient)
	if(!istype(ingredient))
		return "Компонент обряда исчез."
	if(QDELETED(ingredient))
		return "Компонент «[ingredient.name]» исчез."
	var/mob/living/body = ingredient
	var/atom/movable/puller = ingredient.pulledby || (isliving(body) && body.buckled?.pulledby)
	if(puller)
		log_game("Компонент обряда «[ingredient.name]» у руны в [AREACOORD(src)] сдвинут: его тащит [key_name(puller)].")
		return "Компонент «[ingredient.name]» сдвинут: его тащит [ritual_user_sees(puller) ? puller : "кто-то"]."
	if(ismob(ingredient.loc))
		log_game("Компонент обряда «[ingredient.name]» у руны в [AREACOORD(src)] поднят: его взял [key_name(ingredient.loc)].")
		return "Компонент «[ingredient.name]» поднят: его взял [ritual_user_sees(ingredient.loc) ? ingredient.loc : "кто-то"]."
	if(!ingredient.loc)
		return "Компонент «[ingredient.name]» исчез."
	if(!isturf(ingredient.loc))
		return "Компонент «[ingredient.name]» убран в [ingredient.loc]."
	return "Компонент «[ingredient.name]» сдвинут с места."

/obj/effect/eldritch/proc/ritual_user_sees(atom/movable/someone)
	return ritual_user && !ritual_user.is_blind() && can_see(ritual_user, someone, 7)

/// Moved приходит раньше COMSIG_MOB_CLIENT_MOVE, поэтому решение о сдвиге принимает ritual_valid на следующем тике.
/obj/effect/eldritch/proc/on_ritual_user_moved(datum/source)
	SIGNAL_HANDLER
	ritual_user_walked = FALSE

/obj/effect/eldritch/proc/on_ritual_user_stepped(datum/source)
	SIGNAL_HANDLER
	ritual_user_walked = TRUE

/obj/effect/eldritch/proc/protect_ritual_user(mob/living/user)
	ritual_user_walked = FALSE
	RegisterSignal(user, COMSIG_PARENT_QDELETING, PROC_REF(on_ingredient_changed))
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_ritual_user_moved))
	RegisterSignal(user, COMSIG_MOB_CLIENT_MOVE, PROC_REF(on_ritual_user_stepped))
	ADD_TRAIT(user, TRAIT_NOMOBSWAP, REF(src))

/obj/effect/eldritch/proc/apply_hunt_stasis(datum/eldritch_knowledge/ritual, mob/living/user)
	if(ritual.type != /datum/eldritch_knowledge/spell/basic)
		return
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/mob/living/carbon/human/target = heretic?.hunt_target?.current
	if(!heretic?.hunt_target_ready(target) || target.stat == DEAD || !(target in reserved_atoms))
		return
	stasis_target = target
	// Отдельный экземпляр не продлевает и не снимает чужой паралич.
	stasis_restraint = new(list(target, -1, TRUE))
	target.apply_status_effect(/datum/status_effect/grouped/stasis, REF(src))
	target.visible_message(span_warning("Знаки руны обвивают [target] и удерживают на месте."), span_userdanger("Руна удерживает вас! Обряд прекратится, если вас утащат из круга или помешают еретику."))

/obj/effect/eldritch/proc/clear_hunt_stasis()
	QDEL_NULL(stasis_restraint)
	if(!QDELETED(stasis_target))
		stasis_target.remove_status_effect(/datum/status_effect/grouped/stasis, REF(src))
	stasis_target = null

/// Подсвечивается только зарезервированная тройка. Appearance тел остаётся нетронутым для остальных игроков.
/obj/effect/eldritch/proc/show_ascension_body_preview(mob/living/user)
	clear_ascension_body_preview()
	if(user != ritual_user || !IS_HERETIC(user))
		return FALSE
	for(var/mob/living/carbon/human/body in reserved_atoms)
		if(!heretic_ascension_body_valid(body, user))
			continue
		var/image/body_image = image(loc = body)
		body_image.appearance = body.appearance
		body_image.appearance_flags |= KEEP_TOGETHER
		body_image.filters += filter(arglist(outline_filter(1, "#54ff73")))
		ascension_body_images += body_image
	if(length(ascension_body_images) != HERETIC_ASCENSION_BODIES)
		clear_ascension_body_preview()
		return FALSE
	ascension_preview_client = user.client
	if(ascension_preview_client)
		ascension_preview_client.images |= ascension_body_images
	ascension_preview_mind = user.mind
	RegisterSignal(user, COMSIG_MOB_CLIENT_LOGOUT, PROC_REF(on_ingredient_changed))
	RegisterSignal(ascension_preview_mind, list(COMSIG_MIND_TRANSFER, COMSIG_PARENT_QDELETING), PROC_REF(on_ingredient_changed))
	return TRUE

/obj/effect/eldritch/proc/clear_ascension_body_preview()
	if(ascension_preview_client)
		ascension_preview_client.images -= ascension_body_images
	ascension_preview_client = null
	if(!QDELETED(ritual_user))
		UnregisterSignal(ritual_user, COMSIG_MOB_CLIENT_LOGOUT)
	if(!QDELETED(ascension_preview_mind))
		UnregisterSignal(ascension_preview_mind, list(COMSIG_MIND_TRANSFER, COMSIG_PARENT_QDELETING))
	ascension_preview_mind = null
	for(var/image/body_image as anything in ascension_body_images)
		body_image.loc = null
	QDEL_LIST(ascension_body_images)

/obj/effect/eldritch/proc/release_atoms()
	clear_hunt_stasis()
	QDEL_NULL(ritual_visual)
	if(!QDELETED(ascension_crescendo))
		ascension_crescendo.dissipate()
	ascension_crescendo = null
	clear_ascension_body_preview()
	if(!QDELETED(ritual_user))
		UnregisterSignal(ritual_user, list(COMSIG_MOVABLE_MOVED, COMSIG_MOB_CLIENT_MOVE, COMSIG_PARENT_QDELETING))
		REMOVE_TRAIT(ritual_user, TRAIT_NOMOBSWAP, REF(src))
	for(var/atom/movable/ingredient in reserved_atoms)
		if(GLOB.heretic_ritual_reservations[ingredient] == src)
			GLOB.heretic_ritual_reservations -= ingredient
		if(!QDELETED(ingredient))
			UnregisterSignal(ingredient, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING))
	reserved_atoms.Cut()
	reserved_locations.Cut()
	reserved_stack_amounts.Cut()
	ritual_user = null

/obj/effect/eldritch/proc/ritual_valid(mob/living/user, datum/eldritch_knowledge/ritual)
	if(ritual_interrupted)
		return FALSE
	if(QDELETED(src) || QDELETED(user))
		ritual_interrupt_reason ||= "Руна или исполнитель больше недоступны."
		return FALSE
	if(heretic_incapacitated(user))
		ritual_interrupt_reason ||= heretic_incapacitated_reason(user)
		return FALSE
	var/containment_reason = heretic_containment_reason(user)
	if(containment_reason)
		ritual_interrupt_reason ||= containment_reason
		return FALSE
	if(!Adjacent(user))
		ritual_interrupt_reason ||= ritual_user_walked ? "Вы отошли от руны." : "Вас оттащили или оттолкнули от руны."
		return FALSE
	var/datum/eldritch_knowledge/final_eldritch/finale = ritual
	if(istype(finale))
		var/finale_reason = finale.ascension_block_reason(user, get_turf(src))
		if(finale_reason)
			ritual_interrupt_reason ||= finale_reason
			return FALSE
	if(ritual_user && ritual_user != user)
		ritual_interrupt_reason ||= "Исполнитель обряда сменился."
		return FALSE
	var/datum/antagonist/heretic/heretic = user.mind?.has_antag_datum(/datum/antagonist/heretic)
	if(!heretic || heretic.get_knowledge(ritual.type) != ritual)
		ritual_interrupt_reason ||= "Знание обряда больше недоступно."
		return FALSE
	for(var/atom/movable/ingredient in reserved_atoms)
		if(QDELETED(ingredient) || ingredient.loc != reserved_locations[ingredient] || !isturf(ingredient.loc) || get_dist(ingredient, src) > 1)
			ritual_interrupt_reason ||= ingredient_change_reason(ingredient)
			return FALSE
		if(GLOB.heretic_ritual_reservations[ingredient] != src)
			ritual_interrupt_reason ||= "Компонент больше не закреплён за этой руной."
			return FALSE
		if(isstack(ingredient))
			var/obj/item/stack/stack = ingredient
			if(stack.amount != reserved_stack_amounts[stack])
				ritual_interrupt_reason ||= "Количество материала в стопке изменилось."
				return FALSE
	var/blade_reason = ritual.blade_limit_reason(user)
	if(blade_reason)
		ritual_interrupt_reason ||= blade_reason
		return FALSE
	var/list/recheck_atoms = reserved_atoms.Copy()
	var/list/recheck_selected = list()
	if(!ritual.recipe_snowflake_check(recheck_atoms, get_turf(src), recheck_selected, user))
		ritual_interrupt_reason ||= ritual.recipe_block_reason(user) || "Особые условия обряда больше не выполнены."
		return FALSE
	return TRUE

/obj/effect/eldritch/proc/reject_ritual(mob/living/user, datum/eldritch_knowledge/ritual, reason)
	to_chat(user, span_warning("Ритуал «[ritual.name]» не готов. [reason]"))
	log_game("[key_name(user)] не начинает ритуал «[ritual.name]» ([ritual.type]) в [AREACOORD(src)]: [reason]")
	return FALSE

/obj/effect/eldritch/proc/do_ritual(mob/living/user, datum/eldritch_knowledge/ritual)
	var/containment_reason = heretic_containment_reason(user)
	if(containment_reason)
		return reject_ritual(user, ritual, containment_reason)
	var/datum/eldritch_knowledge/final_eldritch/finale = ritual
	if(istype(finale))
		var/finale_reason = finale.ascension_block_reason(user, get_turf(src))
		if(finale_reason)
			return reject_ritual(user, ritual, finale_reason)
	var/list/atoms = collect_ritual_atoms(user)
	var/list/selected_atoms = list()
	var/list/stack_usage = list()
	if(!select_recipe_atoms(ritual, atoms, selected_atoms, stack_usage, user))
		return reject_ritual(user, ritual, recipe_failure_reason(ritual, user))
	if(!istype(finale))
		var/start_reason = ritual.ritual_start_reason(user, get_turf(src), ritual.ritual_time * heretic_ritual_speed_multiplier(user, src) * user.cached_multiplicative_actions_slowdown)
		if(start_reason)
			return reject_ritual(user, ritual, start_reason)
	if(!reserve_atoms(selected_atoms, user))
		return reject_ritual(user, ritual, "Компоненты уже заняты другим обрядом или исчезли. Дождитесь его окончания либо принесите другие.")
	ritual_user = user
	apply_hunt_stasis(ritual, user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/final_eldritch/ascension_ritual = ritual
	var/area/ascension_area = get_area(src)
	var/ascension_announced = istype(ascension_ritual) && ascension_ritual.begin_ascension_ritual(user, src)
	if(istype(ascension_ritual) && !ascension_announced)
		release_atoms()
		return reject_ritual(user, ritual, ascension_ritual.ascension_retry_reason(heretic))
	var/ascension_started_at = world.time
	if(ascension_announced)
		show_ascension_body_preview(user)
	inscribe_path(heretic.selected_path)
	var/ritual_time = istype(ascension_ritual) ? ritual.ritual_time : ritual.ritual_time * heretic_ritual_speed_multiplier(user, src)
	// do_after растягивает ritual_time на замедление действий исполнителя; печать и нарастание идут по тому же времени.
	var/ritual_duration = ritual_time * user.cached_multiplicative_actions_slowdown
	ritual_visual = new(get_turf(src), heretic.selected_path, ritual_duration + 1 SECONDS, HERETIC_RUNE_VISUAL_RITUAL, src)
	if(ascension_announced)
		ascension_crescendo = new(get_turf(src), heretic.selected_path, ritual_duration, src, user)
	protect_ritual_user(user)
	var/bodies_note = (locate(/mob/living) in reserved_atoms) ? ", тела-компоненты отпущены, не берите их снова" : ""
	to_chat(user, span_notice("Вы начинаете ритуал «[ritual.name]». Не отходите от руны и не трогайте компоненты на ней[bodies_note]; руки свободны, предметы в них можно менять. Пока идёт обряд, с вами нельзя поменяться местами."))
	log_game("[key_name(user)] начинает ритуал «[ritual.name]» в [AREACOORD(src)].")
	flick("[icon_state]_active", src)
	playsound(src, 'modular_bluemoon/sound/heretic/ritual_begin.ogg', 50, TRUE, extrarange = SILENCED_SOUND_EXTRARANGE, falloff_exponent = 10, ignore_walls = FALSE)
	// Компоненты берутся только с пола, поэтому предмет в руке обряду не важен; поднятый компонент срывает его через резерв.
	if(!do_after(user, ritual_time, src, timed_action_flags = IGNORE_USER_LOC_CHANGE | IGNORE_HELD_ITEM | IGNORE_INCAPACITATED, extra_checks = CALLBACK(src, PROC_REF(ritual_valid), user, ritual)) || !ritual_valid(user, ritual))
		ritual_valid(user, ritual)
		var/reason = ritual_interrupt_reason || "Подготовка действия отменена."
		if(ascension_announced && !QDELETED(ascension_ritual))
			ascension_ritual.abort_ascension_ritual(ascension_area, world.time - ascension_started_at)
		release_atoms()
		to_chat(user, span_warning("Ритуал прерван. [reason] Компоненты не израсходованы."))
		log_game("[key_name(user)] прерывает ритуал «[ritual.name]» в [AREACOORD(src)] через [(world.time - ascension_started_at) / (1 SECONDS)] сек.: [reason]")
		return FALSE
	// Стопки расходуются поштучно только после успешного завершения обряда.
	ritual.finish_failure_reason = null
	var/succeeded = ritual.on_finished_recipe(user, selected_atoms, get_turf(src))
	if(!succeeded && ritual.finish_failure_reason)
		to_chat(user, span_warning("Ритуал «[ritual.name]» не завершён. [ritual.finish_failure_reason] Компоненты не израсходованы."))
	if(succeeded)
		if(istype(ascension_ritual))
			heretic.update_combat_resource_alert()
		ritual_visual?.finish()
		ritual_visual = null
		new /obj/effect/temp_visual/heretic_cast(get_turf(src), heretic.selected_path, src)
		new /obj/effect/temp_visual/heretic_script(get_turf(src), heretic.selected_path)
		for(var/obj/item/stack/stack in stack_usage)
			if(stack in selected_atoms)
				selected_atoms -= stack
				if(!QDELETED(stack))
					stack.use(stack_usage[stack])
		ritual.cleanup_atoms(selected_atoms)
		to_chat(user, span_notice("Ритуал «[ritual.name]» завершён."))
	log_game("[key_name(user)] [succeeded ? "завершает" : "не завершает"] ритуал «[ritual.name]» в [AREACOORD(src)].[!succeeded && ritual.finish_failure_reason ? " [ritual.finish_failure_reason]" : ""]")
	release_atoms()
	return succeeded

/obj/effect/eldritch/proc/recipe_failure_reason(datum/eldritch_knowledge/ritual, mob/living/user)
	var/list/available_atoms = collect_ritual_atoms(user)
	if(ritual.type == /datum/eldritch_knowledge/spell/basic)
		var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
		if(!heretic)
			return "Обряд доступен только еретику."
		var/unavailable_reason = heretic.hunt_target_unavailable_reason(heretic.hunt_target)
		if(unavailable_reason)
			return unavailable_reason
		var/mob/living/carbon/human/victim = heretic.hunt_target.current
		if(istype(victim.loc, /obj/structure/statue/gargoyle))
			return "Цель [victim.real_name] застыла в камне. Начертите руну вплотную к статуе: руна сама расколет камень. Разбитая оружием статуя рассыпается в пыль вместе с телом."
		if(!(victim in available_atoms))
			return "Назначенная цель [victim.real_name] должна находиться на руне или рядом с ней, вне шкафов и других контейнеров."
		if(!heretic.hunt_target_ready(victim))
			return "Цель [victim.real_name] ещё сопротивляется: свяжите её наручниками, оглушите или сбейте с ног. Цель в крите принимается без наручников."
		var/has_own_heart = FALSE
		for(var/obj/item/living_heart/heart in available_atoms)
			if(!heart.owner_mind || heart.owner_mind == user.mind)
				has_own_heart = TRUE
				break
		if(!has_own_heart)
			return "Рядом с назначенной целью нужно выложить ваше живое сердце. Чужое сердце не подходит."
	if(istype(ritual, /datum/eldritch_knowledge/final_eldritch))
		var/datum/eldritch_knowledge/final_eldritch/finale = ritual
		var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
		if(finale.finished || heretic?.ascended)
			return "Вы уже вознеслись: второго вознесения не бывает."
	var/list/missing = list()
	var/list/missing_types = list()
	var/list/requirements = list()
	for(var/required_type in ritual.required_atoms)
		requirements[required_type]++
	for(var/required_type in requirements)
		var/available = 0
		for(var/atom/movable/candidate in available_atoms)
			if(!istype(candidate, required_type))
				continue
			if(isliving(candidate))
				var/mob/living/body = candidate
				if(body.stat != DEAD && ritual.type != /datum/eldritch_knowledge/spell/basic)
					continue
				if(istype(ritual, /datum/eldritch_knowledge/final_eldritch) && !heretic_ascension_body_valid(body, user))
					continue
			if(isstack(candidate))
				var/obj/item/stack/stack = candidate
				if(!stack.is_cyborg)
					available += stack.amount
			else
				available++
		var/shortfall = requirements[required_type] - available
		if(shortfall > 0)
			var/near_miss = ""
			for(var/obj/item/candidate in available_atoms)
				if(candidate.type != required_type && ispath(required_type, candidate.type))
					near_miss = " ([heretic_ritual_ingredient_name(candidate.type)] не подходит)"
					break
			missing += "[heretic_ritual_ingredient_name(required_type)] ×[shortfall][near_miss]"
			missing_types += required_type
	if(length(missing))
		var/summon_hint = ""
		if(ritual.type == /datum/eldritch_knowledge/living_heart)
			summon_hint = " Это изготовление запасного сердца. Для своего сердца используйте «Призвать живое сердце»; потерянное вернётся после 5 секунд неподвижности."
		else if(istype(ritual, /datum/eldritch_knowledge/base_rust))
			var/datum/eldritch_knowledge/base_rust/rust = ritual
			summon_hint = rust.trash_hint(available_atoms)
		else if(ritual.type == /datum/eldritch_knowledge/codex_cicatrix)
			summon_hint = " Это изготовление запасной книги. Уже выданный кодекс можно получить способностью «Призвать кодекс»."
		else if(istype(ritual, /datum/eldritch_knowledge/final_eldritch))
			summon_hint = " [heretic_ascension_body_hint(available_atoms, user)][distant_ascension_body_hint(available_atoms, user)]"
		var/foreign_note = foreign_reserved_candidate(missing_types) ? " Компоненты другого незавершённого обряда недоступны." : ""
		return "Не хватает свободных компонентов: [jointext(missing, ", ")].[foreign_note][summon_hint]"
	var/block_reason = ritual.recipe_block_reason(user)
	if(block_reason)
		return block_reason
	if(ritual.type == /datum/eldritch_knowledge/base_void)
		var/datum/eldritch_knowledge/base_void/void = ritual
		return void.rune_cold_reason(get_turf(src))
	if(ritual.type == /datum/eldritch_knowledge/spell/basic)
		return "Нужны ваше живое сердце и назначенная цель: живая в крите, без сознания, в наручниках, оглушённая или сбитая с ног, либо её труп за меньшую награду. Цель, которая сама легла или уснула, не считается."
	if(istype(ritual, /datum/eldritch_knowledge/final_eldritch))
		var/datum/eldritch_knowledge/final_eldritch/finale = ritual
		var/place_reason = finale.ascension_block_reason(user, get_turf(src))
		if(place_reason)
			return place_reason
		return "Нужны [HERETIC_ASCENSION_SACRIFICES] назначенных душ и [HERETIC_ASCENSION_BODIES] трупа на руне или рядом. [heretic_ascension_body_hint(available_atoms, user)]"
	return "Особые условия обряда не выполнены. Проверьте требования выбранного ритуала в кодексе."

/obj/effect/eldritch/proc/foreign_reserved_candidate(list/required_types)
	for(var/atom/movable/nearby in range(1, src))
		var/owner = GLOB.heretic_ritual_reservations[nearby]
		if(!owner || owner == src)
			continue
		for(var/required_type in required_types)
			if(istype(nearby, required_type))
				return TRUE
	return FALSE

#define HERETIC_ASCENSION_BODY_SEARCH_RANGE 5

/// Учебному еретику руна подсказывает ближайшее подходящее тело, лежащее чуть дальше круга.
/obj/effect/eldritch/proc/distant_ascension_body_hint(list/available_atoms, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!heretic?.simulated)
		return ""
	var/valid = 0
	for(var/mob/living/carbon/human/body in available_atoms)
		if(heretic_ascension_body_valid(body, user))
			valid++
	if(valid >= HERETIC_ASCENSION_BODIES)
		return ""
	var/nearest
	for(var/mob/living/carbon/human/body in range(HERETIC_ASCENSION_BODY_SEARCH_RANGE, src))
		var/distance = get_dist(body, src)
		if(distance <= 1 || !isturf(body.loc) || GLOB.heretic_ritual_reservations[body] || !heretic_ascension_body_valid(body, user))
			continue
		if(!nearest || distance < nearest)
			nearest = distance
	return nearest ? " Ещё одно подходящее тело лежит в [nearest] клетках: положите его на руну или вплотную." : ""

#undef HERETIC_ASCENSION_BODY_SEARCH_RANGE

/obj/effect/eldritch/big
	icon = 'modular_bluemoon/icons/obj/heretic_rune.dmi'
	icon_state = "rune"
	pixel_x = -32
	pixel_y = -32

/obj/effect/eldritch/huge
	icon = 'modular_bluemoon/icons/obj/heretic_rune.dmi'
	icon_state = "rune"
	pixel_x = -32
	pixel_y = -32

/obj/effect/eldritch/huge/Initialize(mapload)
	. = ..()
	transform = matrix() * (1 / HERETIC_RUNE_SCALE)

#define HERETIC_NETWORK_INFLUENCE_LIMIT 12
#define HERETIC_BRIG_INFLUENCE_CHANCE 20
#define HERETIC_PUBLIC_INITIAL_INFLUENCES 2
#define HERETIC_INFLUENCE_SPACING 12
#define HERETIC_INFLUENCE_AREA_LIMIT 2
#define HERETIC_INFLUENCE_SPAWN_ATTEMPTS 30
#define HERETIC_INFLUENCE_UNIQUE_AREA_ATTEMPTS 20

/// Смена тела или повторная выдача роли не сбрасывает личную историю разломов за раунд.
/datum/reality_smash_tracker
	var/list/smashes = list()
	var/list/targets = list()
	var/list/tracked_bodies = list()
	var/list/harvest_counts = list()
	var/list/history_minds = list()
	var/initial_influences_seeded = FALSE
	var/next_influence_at = 0
	var/influence_timer

/datum/reality_smash_tracker/Destroy(force, ...)
	cancel_influence_timer()
	for(var/datum/mind/mind in targets.Copy())
		RemoveMind(mind)
	for(var/datum/mind/mind in history_minds)
		UnregisterSignal(mind, COMSIG_PARENT_QDELETING)
	history_minds.Cut()
	harvest_counts.Cut()
	QDEL_LIST(smashes)
	return ..()

/datum/reality_smash_tracker/proc/ReworkNetwork()
	SIGNAL_HANDLER
	for(var/datum/mind/mind in targets.Copy())
		if(QDELETED(mind))
			RemoveMind(mind)
			continue
		var/mob/old_body = tracked_bodies[mind]
		if(old_body != mind.current)
			if(!QDELETED(old_body))
				UnregisterSignal(old_body, list(COMSIG_MOB_CLIENT_LOGIN, COMSIG_MOB_CLIENT_LOGOUT))
			tracked_bodies[mind] = mind.current
			if(mind.current)
				RegisterSignal(mind.current, COMSIG_MOB_CLIENT_LOGIN, PROC_REF(ReworkNetwork))
				RegisterSignal(mind.current, COMSIG_MOB_CLIENT_LOGOUT, PROC_REF(on_body_logout))
		for(var/obj/effect/reality_smash/influence in smashes)
			influence.AddMind(mind)

/datum/reality_smash_tracker/proc/on_body_logout(mob/source)
	SIGNAL_HANDLER
	for(var/datum/mind/mind in targets)
		if(tracked_bodies[mind] != source)
			continue
		for(var/obj/effect/reality_smash/influence in smashes)
			influence.RemoveMind(mind)

/datum/reality_smash_tracker/proc/Generate(mob/caller, fake_count = 0)
	if(fake_count)
		for(var/index in 1 to min(fake_count, HERETIC_NETWORK_INFLUENCE_LIMIT))
			var/turf/location = find_spawn_turf()
			if(location)
				var/obj/effect/broken_illusion/trace = new(location)
				trace.fake = TRUE
		return
	if(!length(targets))
		return
	if(!initial_influences_seeded)
		if(length(smashes) < HERETIC_INFLUENCE_INITIAL_COUNT)
			for(var/index in length(smashes) + 1 to HERETIC_INFLUENCE_INITIAL_COUNT)
				if(!RandomSpawnSmash(TRUE, index <= HERETIC_PUBLIC_INITIAL_INFLUENCES))
					break
		// Если станция ещё не готова, первый успешный запуск сохранит стартовый запас.
		initial_influences_seeded = length(smashes) >= HERETIC_INFLUENCE_INITIAL_COUNT
		ReworkNetwork()
	if(!next_influence_at)
		next_influence_at = world.time + HERETIC_INFLUENCE_INTERVAL
	schedule_next_influence()

/datum/reality_smash_tracker/proc/network_influence_limit()
	return min(6 + 2 * length(targets), HERETIC_NETWORK_INFLUENCE_LIMIT)

/datum/reality_smash_tracker/proc/cancel_influence_timer()
	if(influence_timer)
		deltimer(influence_timer)
		influence_timer = null

/// Поздний еретик не получает новую стартовую пачку и не отодвигает существующий срок.
/datum/reality_smash_tracker/proc/schedule_next_influence()
	if(QDELETED(src) || !length(targets) || length(smashes) >= network_influence_limit())
		cancel_influence_timer()
		return
	if(influence_timer)
		return
	influence_timer = addtimer(CALLBACK(src, PROC_REF(spawn_scheduled_influence)), max(1, next_influence_at - world.time), TIMER_STOPPABLE)

/datum/reality_smash_tracker/proc/spawn_scheduled_influence()
	cancel_influence_timer()
	if(QDELETED(src) || !length(targets) || length(smashes) >= network_influence_limit())
		return FALSE
	if(world.time < next_influence_at)
		schedule_next_influence()
		return FALSE
	if(!initial_influences_seeded)
		// Generate мог прийти до готовности карты; первый запас всё ещё ограничен тремя.
		next_influence_at = world.time + HERETIC_INFLUENCE_INTERVAL
		Generate()
		return FALSE
	var/spawned = RandomSpawnSmash(TRUE)
	// После простоя появляется максимум один разлом, пропущенные интервалы не копятся.
	next_influence_at = world.time + HERETIC_INFLUENCE_INTERVAL
	if(spawned)
		ReworkNetwork()
		for(var/datum/mind/mind in targets)
			var/datum/antagonist/heretic/heretic = mind.has_antag_datum(/datum/antagonist/heretic)
			if(!heretic || heretic.role_removed || heretic.influences_harvested >= HERETIC_INFLUENCE_LIMIT || !mind.current || mind.current.stat == DEAD)
				continue
			to_chat(mind.current, span_eldritch("На станции приоткрылся новый разлом. За завесой снова шепчут."))
	schedule_next_influence()
	return spawned

/datum/reality_smash_tracker/proc/find_spawn_turf(public_only = FALSE)
	var/static/list/brig_areas = typecacheof(list(
		/area/security/office,
		/area/security/brig,
		/area/security/brig_cells,
		/area/security/brig_briefing,
		/area/security/prison,
		/area/security/processing,
		/area/security/warden,
		/area/security/range,
		/area/security/execution,
		/area/ai_monitored/security/armory,
		/area/command/heads_quarters/hos,
	))
	if(!length(GLOB.the_station_areas))
		return null
	var/list/allowed_areas = list()
	var/list/unused_areas = list()
	for(var/station_area_type in GLOB.the_station_areas)
		if(public_only && !ispath(station_area_type, /area/hallway/primary))
			continue
		var/influence_count = 0
		for(var/obj/effect/reality_smash/influence as anything in smashes)
			var/area/influence_area = get_area(influence)
			if(influence_area?.type == station_area_type)
				influence_count++
		if(influence_count >= HERETIC_INFLUENCE_AREA_LIMIT)
			continue
		allowed_areas += station_area_type
		if(!influence_count)
			unused_areas += station_area_type
	if(!length(allowed_areas))
		return null
	for(var/attempt in 1 to HERETIC_INFLUENCE_SPAWN_ATTEMPTS)
		var/turf/location = get_safe_random_station_turf(attempt <= HERETIC_INFLUENCE_UNIQUE_AREA_ATTEMPTS && length(unused_areas) ? unused_areas : allowed_areas)
		if(!istype(location, /turf/open/floor) || !is_station_level(location.z) || !is_safe_turf(location))
			continue
		var/area/spawn_area = get_area(location)
		if(is_type_in_typecache(spawn_area, brig_areas) && !prob(HERETIC_BRIG_INFLUENCE_CHANCE))
			continue
		var/too_close = FALSE
		for(var/obj/effect/reality_smash/influence as anything in smashes)
			if(influence.z == location.z && get_dist(influence, location) < HERETIC_INFLUENCE_SPACING)
				too_close = TRUE
				break
		if(too_close)
			continue
		var/list/nearby = range(1, location)
		if(locate(/obj/effect/reality_smash) in nearby)
			continue
		if(locate(/obj/effect/broken_illusion) in nearby)
			continue
		return location
	return null

/datum/reality_smash_tracker/proc/RandomSpawnSmash(deferred = FALSE, public_only = FALSE)
	if(length(smashes) >= HERETIC_NETWORK_INFLUENCE_LIMIT)
		return FALSE
	var/turf/location = find_spawn_turf(public_only)
	if(!location)
		return FALSE
	new /obj/effect/reality_smash(location, src)
	log_game("Появился разлом в [AREACOORD(location)] (общедоступный стартовый: [public_only]).")
	if(!deferred)
		ReworkNetwork()
	return TRUE

/datum/reality_smash_tracker/proc/AddMind(datum/mind/heretic)
	if(QDELETED(heretic))
		return
	var/datum/antagonist/heretic/heretic_datum = heretic.has_antag_datum(/datum/antagonist/heretic)
	if(heretic_datum)
		heretic_datum.influences_harvested = max(heretic_datum.influences_harvested, harvest_counts[heretic] || 0)
	track_history_mind(heretic)
	if(!(heretic in targets))
		targets |= heretic
		RegisterSignal(heretic, COMSIG_MIND_TRANSFER, PROC_REF(ReworkNetwork))
	Generate()
	ReworkNetwork()

/datum/reality_smash_tracker/proc/on_mind_deleted(datum/mind/source)
	SIGNAL_HANDLER
	RemoveMind(source)
	UnregisterSignal(source, COMSIG_PARENT_QDELETING)
	history_minds -= source
	harvest_counts -= source
	GLOB.heretic_sacrificed_minds -= source
	for(var/obj/effect/reality_smash/influence in smashes)
		influence.harvested_minds -= source
		influence.harvesting_minds -= source
	for(var/datum/antagonist/heretic/heretic in GLOB.antagonists + GLOB.antag_training_unlisted_antagonists)
		heretic.sacrificed_minds -= source
		if(heretic.hunt_target == source)
			heretic.set_hunt_target(null)

/// История живёт до удаления разума, даже если роль уже снята.
/datum/reality_smash_tracker/proc/track_history_mind(datum/mind/mind)
	if(QDELETED(mind) || (mind in history_minds))
		return
	history_minds |= mind
	RegisterSignal(mind, COMSIG_PARENT_QDELETING, PROC_REF(on_mind_deleted))

/datum/reality_smash_tracker/proc/RemoveMind(datum/mind/heretic)
	if(!heretic)
		return
	UnregisterSignal(heretic, COMSIG_MIND_TRANSFER)
	var/mob/old_body = tracked_bodies[heretic]
	if(!QDELETED(old_body))
		UnregisterSignal(old_body, list(COMSIG_MOB_CLIENT_LOGIN, COMSIG_MOB_CLIENT_LOGOUT))
	tracked_bodies -= heretic
	targets -= heretic
	for(var/obj/effect/reality_smash/influence in smashes)
		influence.RemoveMind(heretic)
	schedule_next_influence()

/datum/reality_smash_tracker/proc/RandomRiftName(obj/rift, set_name = "", use_afteruse = FALSE)
	var/static/list/prefixes = list("unsettling", "fleeting", "whispering", "hidden", "forgotten", "distant")
	var/static/list/suffixes = list("presence", "memory", "vision", "flicker", "echo", "delusion")
	var/base = set_name || "[pick(prefixes)] [pick(suffixes)]"
	rift.name = use_afteruse ? "faded [base]" : base

/obj/effect/broken_illusion
	name = "pierced reality"
	desc = "В воздухе дрожит тёмный след. При взгляде на него трудно вспомнить, о чём вы только что думали."
	icon = 'modular_bluemoon/icons/obj/heretic_rift.dmi'
	icon_state = "rift"
	pixel_x = -16
	pixel_y = -16
	layer = BELOW_OBJ_LAYER
	anchored = TRUE
	resistance_flags = FIRE_PROOF | UNACIDABLE | ACID_PROOF
	alpha = 0
	var/fake = FALSE
	var/neutralizing = FALSE

/obj/effect/broken_illusion/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(show_presence)), 5 SECONDS)
	QDEL_IN(src, 3 MINUTES)
	var/image/silicon_image = image('icons/effects/eldritch.dmi', src, null, OBJ_LAYER)
	silicon_image.override = TRUE
	add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/silicons, "pierced_reality", silicon_image)
	add_overlay(emissive_appearance(icon, "rift_glow", offset_spokesman = src))

/obj/effect/broken_illusion/proc/show_presence()
	animate(src, alpha = 255, time = 5 SECONDS)

/obj/effect/broken_illusion/proc/remove_presence()
	qdel(src)

/obj/effect/broken_illusion/attack_hand(mob/living/user, list/modifiers)
	. = ..()
	if(. || !ishuman(user) || IS_HERETIC(user) || IS_HERETIC_MONSTER(user))
		return
	touch_mansus(user)

/obj/effect/broken_illusion/attack_tk(mob/user)
	if(isliving(user) && !IS_HERETIC(user) && !IS_HERETIC_MONSTER(user))
		touch_mansus(user, telekinetic = TRUE)

/obj/effect/broken_illusion/examine(mob/user)
	. = ..()
	if(!IS_HERETIC(user))
		. += span_warning("Кто-то недавно потревожил завесу в этом месте. Не касайтесь разрыва: он запоминает прикосновение и ранит тех, кто тянется к нему снова. Запечатать его можно нейтрализатором аномалий из научного отдела: настоящий разрыв схлопнется в кристалл, который учёные разберут на очки исследований.")

/obj/effect/reality_smash
	name = "reality rift"
	icon = 'modular_bluemoon/icons/obj/heretic_rift.dmi'
	anchored = TRUE
	resistance_flags = FIRE_PROOF | UNACIDABLE | ACID_PROOF
	invisibility = INVISIBILITY_OBSERVER
	var/image_state = "influence"
	var/list/minds = list()
	var/list/harvested_minds = list()
	var/list/harvesting_minds = list()
	var/list/visible_clients = list()
	var/image/img
	var/datum/weakref/trace_ref
	var/datum/weakref/network_ref

/obj/effect/reality_smash/Initialize(mapload, datum/reality_smash_tracker/network)
	. = ..()
	network ||= GLOB.reality_smash_track
	network_ref = WEAKREF(network)
	network.smashes |= src
	img = image(icon, src, image_state, OBJ_LAYER)
	img.pixel_x = -16
	img.pixel_y = -16
	network.RandomRiftName(src)

/obj/effect/reality_smash/Destroy()
	var/datum/reality_smash_tracker/network = network_ref?.resolve()
	if(!QDELETED(network))
		network.smashes -= src
		network.schedule_next_influence()
	network_ref = null
	on_destroy()
	return ..()

/obj/effect/reality_smash/proc/on_destroy()
	for(var/datum/mind/mind in minds.Copy())
		RemoveMind(mind)
	harvested_minds.Cut()
	harvesting_minds.Cut()
	img = null

/obj/effect/reality_smash/proc/AddMind(datum/mind/heretic)
	var/client/old_client = visible_clients[heretic]
	if(old_client)
		old_client.images -= img
	visible_clients -= heretic
	minds |= heretic
	var/datum/antagonist/heretic/heretic_datum = heretic?.has_antag_datum(/datum/antagonist/heretic)
	if(!heretic_datum || heretic_datum.influences_harvested >= HERETIC_INFLUENCE_LIMIT || (heretic in harvested_minds))
		return
	show_to_viewer(heretic, heretic.current?.client)

/// Разломы живут весь раунд: ушедший клиент еретика в visible_clients стоил бы обхода мира на его логауте.
/obj/effect/reality_smash/proc/show_to_viewer(datum/mind/heretic, client/viewer)
	if(!viewer)
		return
	viewer.images |= img
	visible_clients[heretic] = viewer
	RegisterSignal(viewer, COMSIG_PARENT_QDELETING, PROC_REF(on_viewer_deleted), override = TRUE)

/obj/effect/reality_smash/proc/on_viewer_deleted(client/source)
	SIGNAL_HANDLER
	for(var/datum/mind/heretic as anything in visible_clients.Copy())
		if(visible_clients[heretic] == source)
			visible_clients -= heretic

/obj/effect/reality_smash/proc/RemoveMind(datum/mind/heretic)
	var/client/old_client = visible_clients[heretic]
	if(old_client)
		old_client.images -= img
	visible_clients -= heretic
	minds -= heretic

/obj/effect/reality_smash/proc/can_harvest(mob/living/user, obj/item/forbidden_book/book)
	return !harvest_failure_reason(user, book)

/obj/effect/reality_smash/proc/harvest_failure_reason(mob/living/user, obj/item/forbidden_book/book)
	if(QDELETED(src) || QDELETED(user))
		return "Разлом закрылся."
	var/datum/antagonist/heretic/heretic = user.mind?.has_antag_datum(/datum/antagonist/heretic)
	if(!heretic)
		return "Разлом отвечает только еретику."
	if(user.mind in harvested_minds)
		return "Этот разлом вы уже исследовали."
	if(heretic.influences_harvested >= HERETIC_INFLUENCE_LIMIT)
		return "Исследовано разломов: [heretic.influences_harvested]/[HERETIC_INFLUENCE_LIMIT]. Дальше знания дают только подношения."
	if(QDELETED(book) || !(book in user.GetAllContents()))
		return "Кодекс должен быть при вас."
	if(!Adjacent(user))
		return "Подойдите к разлому вплотную."
	if(heretic_incapacitated(user))
		return heretic_incapacitated_reason(user)

/obj/effect/reality_smash/proc/perceived_by(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return heretic && (user.mind in minds) && !(user.mind in harvested_minds) && heretic.influences_harvested < HERETIC_INFLUENCE_LIMIT

/obj/effect/reality_smash/proc/touch_by(mob/living/user)
	var/obj/item/forbidden_book/book = locate() in user.GetAllContents()
	if(!book)
		to_chat(user, span_warning("Разлом шепчет, но без кодекса при себе его слова не записать."))
		return FALSE
	INVOKE_ASYNC(src, PROC_REF(harvest), user, book)
	return TRUE

/// Спрайт разлома тонкий, поэтому клик по его клетке тоже считается касанием разлома.
/proc/heretic_rift_at(atom/target, mob/living/user)
	var/obj/effect/reality_smash/rift = target
	if(!istype(rift))
		if(!isturf(target))
			return null
		rift = locate() in target
	if(rift?.perceived_by(user))
		return rift

/obj/effect/reality_smash/proc/harvest(mob/living/user, obj/item/forbidden_book/book)
	var/reason = harvest_failure_reason(user, book)
	if(reason)
		to_chat(user, span_warning(reason))
		return FALSE
	if(user.mind in harvesting_minds)
		return FALSE
	var/datum/mind/researcher = user.mind
	var/datum/antagonist/heretic/original_heretic = IS_HERETIC(user)
	harvesting_minds |= researcher
	to_chat(user, span_notice("Вы вслушиваетесь в шёпот разлома..."))
	var/completed = do_after(user, 10 SECONDS, src, timed_action_flags = IGNORE_INCAPACITATED, extra_checks = CALLBACK(src, PROC_REF(can_harvest), user, book))
	harvesting_minds -= researcher
	if(QDELETED(src) || !completed || user.mind != researcher || IS_HERETIC(user) != original_heretic || !can_harvest(user, book))
		reason = harvest_failure_reason(user, book)
		if(reason && !QDELETED(user))
			to_chat(user, span_warning(reason))
		return FALSE
	var/datum/antagonist/heretic/heretic = researcher.has_antag_datum(/datum/antagonist/heretic)
	harvested_minds |= researcher
	heretic.influences_harvested++
	var/datum/reality_smash_tracker/network = network_ref?.resolve()
	if(!QDELETED(network))
		network.harvest_counts[researcher] = heretic.influences_harvested
	heretic.knowledge_points++
	heretic.refresh_book_ui()
	if(!trace_ref?.resolve())
		var/obj/effect/broken_illusion/trace = new(get_turf(src))
		trace_ref = WEAKREF(trace)
	if(!QDELETED(network))
		network.ReworkNetwork()
	to_chat(user, span_notice("Вы получили 1 очко знаний. Исследовано разломов: [heretic.influences_harvested]/[HERETIC_INFLUENCE_LIMIT]. Дальнейший путь требует подношений."))
	log_game("[key_name(user)] исследует разлом в [AREACOORD(src)] ([heretic.influences_harvested]/[HERETIC_INFLUENCE_LIMIT]).")
	return TRUE

#undef HERETIC_NETWORK_INFLUENCE_LIMIT
#undef HERETIC_BRIG_INFLUENCE_CHANCE
#undef HERETIC_PUBLIC_INITIAL_INFLUENCES
#undef HERETIC_INFLUENCE_SPACING
#undef HERETIC_INFLUENCE_AREA_LIMIT
#undef HERETIC_INFLUENCE_SPAWN_ATTEMPTS
#undef HERETIC_INFLUENCE_UNIQUE_AREA_ATTEMPTS
