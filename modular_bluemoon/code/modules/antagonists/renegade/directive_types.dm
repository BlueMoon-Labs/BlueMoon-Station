// Типы приоритетных директив ренегата.
// Deploy Beacon, Secure Deaddrop, Assassination, Poison —
// портированы из BeeStation (PR #13546/#10745) с адаптацией стыков:
// uplink.owner -> resolve_mind().
// Контракты PR #4659 (item_retrieval, steal_item, injure_zone, knock_out, кража
// generic steal) переписаны на тот же каркас.

/proc/get_renegade_maintenance_turf()
	var/list/turfs = get_area_turfs(/area/maintenance)
	var/list/valid = list()
	for(var/turf/T as anything in turfs)
		if(!is_station_level(T.z) || T.density)
			continue
		var/area/A = get_area(T)
		if(!istype(A, /area/maintenance))
			continue
		valid += T
	if(!length(valid))
		return get_safe_random_station_turf()
	return pick(valid)

/proc/uplink_beacon_channel_to_color(channel)
	var/static/list/colours = list(
		"зелёный",
		"фиолетовый",
		"жёлтый",
		"оранжевый",
		"красный",
		"чёрный",
		"белый",
		"синий",
		"коричневый"
	)
	return colours[channel + 1]

/datum/priority_directive/deploy_beacon
	name = "Deploy Beacon"
	objective_explanation = "Активируйте маяк на канале вашей команды в указанной точке."
	details = "Открылась возможность связи с наземными агентами: установите маяк с кодом вашей организации в указанном месте. Враждебные агенты могут сменить код на свой — не дайте им это сделать. Союзные агенты поддерживают вас, но их личности неизвестны."
	reputation_loss = REPUTATION_LOSS_TEAM_DIRECTIVE
	shared = TRUE
	last_for = 15 MINUTES
	var/obj/structure/renegade_beacon/deployed_beacon
	// Не отслеживаем турф для удаления: позиция должна сохраняться при смене турфа.
	var/turf/center_turf
	// Аплинки, уже получившие маяк.
	var/list/empty_uplinks = list()
	var/last_time_update = INFINITY

/datum/priority_directive/deploy_beacon/allocate_teams(list/uplinks, list/player_minds, force = FALSE)
	empty_uplinks.Cut()
	if(length(uplinks) < 2 && !force)
		reject()
		return
	center_turf = get_renegade_maintenance_turf()
	if(!center_turf)
		reject()
		return
	var/list/valid_codes = list(0, 1, 2, 3, 4, 5, 6, 7, 8)
	var/list/a = list()
	var/list/b = list()
	var/i = 0
	for(var/datum/component/uplink/renegade/antag in uplinks)
		if((i++ % 2) == 0)
			a += antag
		else
			b += antag
	add_antagonist_team(a, list(
		"code" = pick_n_take(valid_codes)
	))
	add_antagonist_team(b, list(
		"code" = pick_n_take(valid_codes)
	))
	last_time_update = INFINITY

/datum/priority_directive/deploy_beacon/late_allocate(datum/component/uplink/renegade/uplink)
	var/smallest_team_size = INFINITY
	var/datum/directive_team/smallest_team
	for(var/datum/directive_team/team in teams)
		if(length(team.uplinks) > smallest_team_size)
			continue
		smallest_team = team
		smallest_team_size = length(team.uplinks)
	smallest_team.uplinks += uplink
	return smallest_team

/datum/priority_directive/deploy_beacon/generate(list/teams)
	return rand(2, 4)

/datum/priority_directive/deploy_beacon/get_track_atom(turf/origin, datum/component/uplink/renegade/tracker)
	return deployed_beacon || center_turf

/datum/priority_directive/deploy_beacon/get_special_action(datum/component/uplink/renegade/uplink)
	return new /datum/directive_special_action("Получить маяк")

/datum/priority_directive/deploy_beacon/perform_special_action(datum/component/uplink/renegade/uplink, mob/living/user)
	if(uplink in empty_uplinks)
		to_chat(user, span_warning("Вы уже получили маяк! Поднимите его или найдите союзника по заданию."))
		return
	var/obj/item/spawned = new /obj/item/renegade_beacon(get_turf(user), src)
	if(!user.put_in_active_hand(spawned))
		qdel(spawned)
		to_chat(user, span_warning("Руки заняты, маяк не помещается."))
		return
	empty_uplinks += uplink
	RegisterSignal(uplink, COMSIG_QDELETING, PROC_REF(component_destroyed))

/datum/priority_directive/deploy_beacon/proc/component_destroyed(datum/component/uplink/renegade/uplink)
	SIGNAL_HANDLER
	empty_uplinks -= uplink

/datum/priority_directive/deploy_beacon/get_explanation(datum/component/uplink/renegade/uplink)
	var/datum/directive_team/team = get_team(uplink)
	return "Активируйте маяк в указанной точке на канале [uplink_beacon_channel_to_color(team.data["code"])]."

/datum/priority_directive/deploy_beacon/get_details(datum/component/uplink/renegade/uplink)
	if(deployed_beacon && !QDELETED(deployed_beacon))
		return "Маяк установлен и передаёт. Осталось: [DisplayTimeText(max(0, deployed_beacon.time_left))]."
	return "Место установки: [get_area_name(center_turf)]. Метка в аплинке покажет точку."

/datum/priority_directive/deploy_beacon/proc/update_time(time_left)
	end_at = world.time + time_left
	var/time_update = floor(time_left / (30 SECONDS))
	if(time_update < last_time_update)
		mission_update("До соединения с маяком осталось [DisplayTimeText(time_left)].")
		last_time_update = time_update

/datum/priority_directive/deploy_beacon/proc/beacon_broken()
	if(deployed_beacon && deployed_beacon.time_left <= 0)
		deployed_beacon = null
		return
	deployed_beacon = null
	end_at = world.time + 2 MINUTES
	can_timeout = TRUE
	mission_update("Маяк уничтожен. Осталось две минуты, чтобы восстановить соединение.")

/datum/priority_directive/deploy_beacon/proc/on_beacon_planted(channel)
	can_timeout = FALSE
	for(var/datum/directive_team/team in teams)
		if(team.data["code"] == channel)
			team.send_message("Маяк теперь передаёт на канале вашей команды.")
		else
			team.send_message("Внимание: маяк установлен на канале враждебной команды. Вы провалитесь, если не смените частоту на [uplink_beacon_channel_to_color(team.data["code"])]!")

/datum/priority_directive/deploy_beacon/proc/beacon_colour_update(old_channel, channel, time_left)
	if(old_channel == channel)
		return
	for(var/datum/directive_team/team in teams)
		if(team.data["code"] == channel)
			team.send_message("Маяк теперь передаёт на вашем канале. Удерживайте его [DisplayTimeText(time_left)], чтобы преуспеть.")
		else if(old_channel == team.data["code"])
			team.send_message("Внимание: маяк теперь передаёт на чужом канале. Смените частоту на [uplink_beacon_channel_to_color(team.data["code"])] за [DisplayTimeText(time_left)]!")

/datum/priority_directive/deploy_beacon/proc/complete(channel)
	deployed_beacon = null
	var/datum/directive_team/winner = null
	for(var/datum/directive_team/team in teams)
		if(team.data["code"] == channel)
			winner = team
			team.send_message("Маяк успешно соединился на канале [uplink_beacon_channel_to_color(channel)].")
		else
			team.send_message("Вы не смогли установить маяк на своём канале. Задание провалено.")
	grant_victory(winner)
	finish()

/// Secure Deaddrop из Bee: трекаемый ящик в плоской сумке, вскрывается в finish().
/datum/priority_directive/deaddrop
	name = "Secure Deaddrop"
	objective_explanation = "Заберите трекаемый тайник, который вскроется по завершении директивы."
	details = "Выявлен тайник конкурирующей разведки, мы ведём его точный трекинг. Отследите и заберите ценности раньше всех. Ящик вскроется автоматически по завершении директивы. Тайник спрятан в плоской сумке под плитками пола."
	last_for = 6 MINUTES
	shared = TRUE
	var/obj/item/storage/deaddrop_box/target
	var/turf/drop_turf

/datum/priority_directive/deaddrop/allocate_teams(list/uplinks, list/player_minds, force = FALSE)
	if(length(uplinks) <= 1 && !force)
		reject()
		return
	drop_turf = find_drop_turf()
	if(!drop_turf)
		reject()
		return
	for(var/datum/component/uplink/renegade/antag in uplinks)
		add_antagonist_team(antag)

/datum/priority_directive/deaddrop/late_allocate(datum/component/uplink/renegade/uplink)
	return add_antagonist_team(uplink)

/datum/priority_directive/deaddrop/proc/find_drop_turf()
	for(var/attempt in 1 to 200)
		var/turf/candidate = get_random_station_turf()
		if(!istype(candidate, /turf/open/floor) || is_blocked_turf(candidate, TRUE))
			continue
		return candidate
	return null

/datum/priority_directive/deaddrop/generate(list/teams)
	var/tc_count = rand(2, 4)
	var/obj/item/storage/backpack/satchel/flat/secret/renegade/secret_bag = new(drop_turf)
	target = new(secret_bag)
	new /obj/item/stack/telecrystal/inteq(target, tc_count)
	secret_bag.hide(TRUE)
	return tc_count

/datum/priority_directive/deaddrop/finish()
	if(target && !QDELETED(target))
		target.unlock()
	return ..()

/datum/priority_directive/deaddrop/get_timeout_winner()
	tc_reward = 0
	if(!target || QDELETED(target))
		return null
	var/atom/current = target
	while(current && !ismob(current) && !isturf(current))
		current = current.loc
	if(!ismob(current))
		return null
	var/mob/living/living_holder = current
	var/datum/component/uplink/renegade/uplink = get_renegade_uplink_for_mind(living_holder.mind)
	return uplink ? get_team(uplink) : null

/datum/priority_directive/deaddrop/get_track_atom(turf/origin, datum/component/uplink/renegade/tracker)
	return target

/datum/priority_directive/deaddrop/Destroy()
	target = null
	drop_turf = null
	return ..()

/// Assassination из Bee: цель по манифесту, завершение по смерти, трекинг тела.
GLOBAL_LIST_EMPTY(renegade_assassination_directives)

/datum/priority_directive/assassination
	name = "Assassination"
	objective_explanation = "Устраните цель."
	details = "Выявлена персона, способная навредить вашему заданию. Устранение заставит её замолчать навсегда, а даже если её оживят — страх выведет её из игры. Выплата начисляется сразу после смерти цели."
	reputation_loss = REPUTATION_LOSS_SOLO_DIRECTIVE
	shared = FALSE
	last_for = 40 MINUTES
	var/mob/living/target = null
	var/datum/mind/target_mind = null

/datum/priority_directive/assassination/allocate_teams(list/uplinks, list/player_minds, force = FALSE)
	if(!length(uplinks) && !force)
		reject()
		return
	var/list/valid_targets = list()
	// Локально манифест — GLOB.data_core.locked с полем mindref вместо weakref_mind.
	for(var/V in GLOB.data_core.locked)
		var/datum/data/record/R = V
		var/datum/mind/mind = R.fields["mindref"]
		if(!mind || !mind.current)
			continue
		if(HAS_TRAIT(mind.current, TRAIT_ASSASSINATION_VICTIM))
			continue
		if(force)
			valid_targets += mind
			continue
		if(mind.current.stat != CONSCIOUS)
			continue
		if(!is_station_level(mind.current.z))
			continue
		if(mind.assigned_role in GLOB.command_positions)
			continue
		valid_targets += mind
	if(!force)
		for(var/datum/component/uplink/renegade/uplink in uplinks)
			var/datum/mind/owner_mind = uplink.resolve_mind()
			if(!owner_mind)
				continue
			valid_targets -= owner_mind
			for(var/datum/antagonist/antagonist in owner_mind.antag_datums)
				var/datum/team/team = antagonist.get_team()
				if(!team)
					continue
				for(var/datum/mind/member in team.members)
					if(member == owner_mind)
						continue
					valid_targets -= member
	if(!length(valid_targets))
		reject()
		return
	var/datum/mind/selected_target = pick(valid_targets)
	set_target(selected_target.current)
	add_antagonist_team(uplinks)

/datum/priority_directive/assassination/generate(list/teams)
	return rand(4, 8)

/datum/priority_directive/assassination/get_track_atom(turf/origin, datum/component/uplink/renegade/tracker)
	return target

/datum/priority_directive/assassination/finish()
	set_target(null)
	return ..()

/datum/priority_directive/assassination/proc/set_target(mob/living/carbon/new_target)
	if(target)
		UnregisterSignal(target, list(COMSIG_QDELETING, COMSIG_LIVING_DEATH))
	if(target_mind)
		UnregisterSignal(target_mind, list(COMSIG_MIND_TRANSFER, COMSIG_QDELETING))
	src.target = new_target
	target_mind = new_target?.mind
	objective_explanation = initial(objective_explanation)
	if(!new_target)
		return
	RegisterSignal(new_target, COMSIG_QDELETING, PROC_REF(target_killed))
	RegisterSignal(new_target, COMSIG_LIVING_DEATH, PROC_REF(target_killed))
	if(target_mind)
		RegisterSignal(target_mind, COMSIG_MIND_TRANSFER, PROC_REF(target_transfer))
		objective_explanation = "Устраните [target_mind.name]"

/datum/priority_directive/assassination/proc/target_transfer(datum/source, mob/new_mob, mob/old_mob)
	SIGNAL_HANDLER
	set_target(new_mob)

/datum/priority_directive/assassination/proc/target_killed()
	SIGNAL_HANDLER
	if(target)
		ADD_TRAIT(target, TRAIT_ASSASSINATION_VICTIM, FROM_DIRECTIVE)
	grant_universal_victory()
	finish()

/// Poison из Bee (steal/poison): цель — предмет из пула кражи, бумага с ядом излучает сигнал применения.
GLOBAL_LIST_EMPTY(renegade_poison_directives)

/datum/priority_directive/poison
	name = "Apply Poison"
	objective_explanation = "Нанесите яд на цель."
	details = "Враждебная разведка выявила предмет интереса и хочет помешать исследованиям. Получите цель и нанесите на неё токсин, который выведет из строя следующего, кто к ней прикоснётся. Надевайте перчатки, если собираетесь касаться предмета напрямую: голые руки гарантируют смерть."
	reputation_loss = REPUTATION_LOSS_SOLO_DIRECTIVE
	shared = FALSE
	last_for = 40 MINUTES
	var/equipment_summoned = FALSE
	var/steal_target_path = null
	var/target_name = "неизвестно"
	var/datum/weakref/target_item_ref
	var/list/tracked_target_candidates = list()
	var/next_candidate_refresh = 0

/datum/priority_directive/poison/allocate_teams(list/uplinks, list/player_minds, force = FALSE)
	if(!length(uplinks) && !force)
		reject()
		return
	var/list/valid_targets = list()
	if(!length(GLOB.possible_items))
		for(var/I in subtypesof(/datum/objective_item/steal))
			new I
	for(var/datum/objective_item/possible_item as anything in GLOB.possible_items)
		if(!possible_item.targetitem || !ispath(possible_item.targetitem, /obj/item))
			continue
		// Локально у objective_item нет objective_flags/is_valid из Bee: фильтр — наличие живого предмета на станции.
		var/has_instance = FALSE
		for(var/obj/item/I in world)
			if(I.type == possible_item.targetitem)
				var/turf/T = get_turf(I)
				if(T && is_station_level(T.z))
					has_instance = TRUE
					break
		if(!has_instance)
			continue
		valid_targets += possible_item
	if(!length(valid_targets))
		reject()
		return
	var/datum/objective_item/target = pick(valid_targets)
	set_target(target)
	add_antagonist_team(uplinks)

/datum/priority_directive/poison/proc/set_target(datum/objective_item/target_item_datum)
	steal_target_path = target_item_datum?.targetitem
	target_name = target_item_datum?.name || "неизвестно"
	objective_explanation = "Нанесите яд на [target_name]"

/datum/priority_directive/poison/generate(list/teams)
	return rand(4, 8)

/datum/priority_directive/poison/get_track_atom(turf/origin, datum/component/uplink/renegade/tracker)
	var/obj/item/target_item = target_item_ref?.resolve()
	if(target_item && !QDELETED(target_item))
		return target_item
	if(!origin)
		return null
	if(world.time >= next_candidate_refresh)
		tracked_target_candidates.Cut()
		for(var/obj/item/target in world)
			if(target.type != steal_target_path || !get_turf(target))
				continue
			tracked_target_candidates += WEAKREF(target)
		next_candidate_refresh = world.time + 10 SECONDS
	// Состав кандидатов обновляется редко; ближайшая цель пересчитывается для позиции аплинка.
	var/closest = INFINITY
	var/atom/tracked = null
	for(var/datum/weakref/target_ref as anything in tracked_target_candidates)
		var/obj/item/target = target_ref?.resolve()
		if(!target || QDELETED(target))
			continue
		var/turf/target_turf = get_turf(target)
		if(!target_turf || target.type != steal_target_path || origin.z != target_turf.z)
			continue
		var/dist = get_dist(target, origin)
		if(dist < closest)
			closest = dist
			tracked = target
	return tracked

/datum/priority_directive/poison/Destroy()
	target_item_ref = null
	tracked_target_candidates.Cut()
	return ..()

/datum/priority_directive/poison/get_special_action(datum/component/uplink/renegade/uplink)
	return new /datum/directive_special_action("Получить оборудование")

/datum/priority_directive/poison/perform_special_action(datum/component/uplink/renegade/uplink, mob/living/user)
	if(equipment_summoned)
		to_chat(user, span_warning("Вы уже получили оборудование для этого задания."))
		return
	equipment_summoned = TRUE
	var/obj/item/spawned = new /obj/item/poison_paper(get_turf(user), src, steal_target_path)
	user.put_in_active_hand(spawned)
	RegisterSignal(spawned, COMSIG_POISON_PAPER_APPLIED, PROC_REF(poison_applied))

/datum/priority_directive/poison/proc/poison_applied(datum/source, atom/target, mob/living/user)
	SIGNAL_HANDLER
	if(!istype(target, steal_target_path))
		mission_update("Яд нанесён на неверную цель, директива провалена.")
		finish()
		return
	if(!istype(target, /obj/item))
		mission_update("Яд нанесён на неверную цель, директива провалена.")
		finish()
		return
	target_item_ref = WEAKREF(target)
	// Эффект: следующий, кто поднимет предмет голыми руками, получит токсин.
	target.AddComponent(/datum/component/renegade_poisoned_item)
	grant_universal_victory()
	finish()

/datum/priority_directive/poison/finish()
	return ..()

/// Кража предмета из пула objective_item/steal: конкретный экземпляр, трекинг, подбор завершает директиву.
GLOBAL_LIST_EMPTY(renegade_steal_directives)

/datum/priority_directive/steal
	name = "Steal Item"
	objective_explanation = "Украдите указанный предмет."
	details = "Добудьте указанный предмет. Метка аплинка покажет положение конкретного экземпляра."
	reputation_loss = REPUTATION_LOSS_SOLO_DIRECTIVE
	shared = FALSE
	last_for = 40 MINUTES
	var/datum/weakref/target_item_ref
	var/target_type
	var/list/alt_types = list()
	var/target_name = "неизвестно"
	var/datum/mind/target_owner_mind

/datum/priority_directive/steal/allocate_teams(list/uplinks, list/player_minds, force = FALSE)
	if(!length(uplinks) && !force)
		reject()
		return
	var/datum/component/uplink/renegade/first_uplink = uplinks[1]
	target_owner_mind = first_uplink.resolve_mind()
	var/obj/item/target = find_target(target_owner_mind)
	if(!target)
		reject()
		return
	target_item_ref = WEAKREF(target)
	RegisterSignal(target, COMSIG_ITEM_EQUIPPED, PROC_REF(on_target_equipped))
	add_antagonist_team(uplinks)

/datum/priority_directive/steal/proc/find_target(datum/mind/owner_mind)
	if(!length(GLOB.possible_items))
		for(var/I in subtypesof(/datum/objective_item/steal))
			new I
	var/list/datum/objective_item/steal/candidates = list()
	for(var/V in GLOB.possible_items)
		var/datum/objective_item/steal/S = V
		if(!S?.targetitem || !ispath(S.targetitem, /obj/item))
			continue
		if(owner_mind && (owner_mind.assigned_role in S.excludefromjob))
			continue
		candidates |= S
	if(!length(candidates))
		return null
	var/list/shuffled = candidates.Copy()
	while(length(shuffled))
		var/datum/objective_item/steal/S = pick_n_take(shuffled)
		var/list/found = list()
		for(var/obj/item/I in world)
			if(I.type != S.targetitem)
				continue
			var/turf/T = get_turf(I)
			if(!T || !is_station_level(T.z))
				continue
			if(owner_mind?.current && (I in owner_mind.current.GetAllContents()))
				continue
			found |= I
		if(length(found))
			target_type = S.targetitem
			alt_types = islist(S.altitems) ? S.altitems.Copy() : S.altitems ? list(S.altitems) : list()
			target_name = S.name
			return pick(found)
	return null

/datum/priority_directive/steal/generate(list/teams)
	return rand(4, 8)

/datum/priority_directive/steal/proc/on_target_equipped(datum/source, mob/equipper, slot)
	SIGNAL_HANDLER
	if(slot != ITEM_SLOT_HANDS || !equipper?.mind)
		return
	if(equipper.mind == target_owner_mind)
		confirm_inventory_pickup(WEAKREF(equipper.mind))

/datum/priority_directive/steal/is_completed()
	// Запасной путь: предмет или альтернатива уже в инвентаре владельца.
	var/obj/item/target_item = target_item_ref?.resolve()
	var/datum/mind/owner_mind = target_owner_mind
	if(!owner_mind?.current)
		return FALSE
	for(var/obj/item/I in owner_mind.current.GetAllContents())
		if(I.type == target_type || (I.type in alt_types))
			return TRUE
		if(target_item && I == target_item)
			return TRUE
	return FALSE

/datum/priority_directive/steal/get_track_atom(turf/origin, datum/component/uplink/renegade/tracker)
	var/obj/item/target_item = target_item_ref?.resolve()
	if(!target_item || QDELETED(target_item))
		return null
	if(target_owner_mind?.current && (target_item in target_owner_mind.current.GetAllContents()))
		return null
	return target_item

/datum/priority_directive/steal/get_details(datum/component/uplink/renegade/uplink)
	return "Украдите предмет: [target_name]. Метка аплинка показывает его координаты."

/datum/priority_directive/steal/finish()
	var/obj/item/target_item = target_item_ref?.resolve()
	if(target_item && !QDELETED(target_item))
		UnregisterSignal(target_item, COMSIG_ITEM_EQUIPPED)
	return ..()

/// Item Retrieval из PR #4659: шаблоны предметов по тирам репутации.
GLOBAL_LIST_EMPTY(renegade_retrieval_directives)

/datum/priority_directive/item_retrieval
	name = "Item Retrieval"
	objective_explanation = "Добудьте указанный предмет."
	details = "Добудьте указанный предмет и удерживайте его."
	reputation_loss = REPUTATION_LOSS_SOLO_DIRECTIVE
	shared = FALSE
	last_for = 40 MINUTES
	var/static/list/retrieval_templates = list(
		// === Низкий риск (min_rep = 0) — у офицеров СБ, в локерах, легко достать ===
		list("title" = "Бронежилет офицера", "description" = "Добудьте служебный бронежилет офицера безопасности и передайте через дроппод.", "location" = "Шкафчик безопасности", "item" = /obj/item/clothing/suit/armor/vest/alt, "tc" = 3, "rep" = 50, "min_rep" = 0),
		list("title" = "Шлем офицера", "description" = "Раздобудьте шлем офицера безопасности и передайте через дроппод.", "location" = "Шкафчик безопасности", "item" = /obj/item/clothing/head/helmet/sec, "tc" = 3, "rep" = 50, "min_rep" = 0),
		list("title" = "Боевой нож", "description" = "Добудьте боевой нож и передайте его InteQ.", "location" = "Пост безопасности", "item" = /obj/item/kitchen/knife/combat, "tc" = 3, "rep" = 50, "min_rep" = 0),
		list("title" = "Наручники", "description" = "Добудьте металлические наручники с поста безопасности и передайте InteQ.", "location" = "Пост безопасности", "item" = /obj/item/restraints/handcuffs, "tc" = 2, "rep" = 40, "min_rep" = 0),
		list("title" = "Скрытый бронежилет детектива", "description" = "Достаньте скрытый бронежилет детектива и передайте его InteQ.", "location" = "Кабинет детектива", "item" = /obj/item/clothing/suit/armor/vest/det_suit, "tc" = 3, "rep" = 50, "min_rep" = 0),
		list("title" = "Револьвер детектива", "description" = "Добудьте служебный револьвер детектива и передайте через дроппод.", "location" = "Кабинет детектива", "item" = /obj/item/gun/ballistic/revolver/detective, "tc" = 3, "rep" = 55, "min_rep" = 0),
		list("title" = "Дизейблер", "description" = "Изъмите дизейблер из поста безопасности и передайте InteQ.", "location" = "Пост безопасности", "item" = /obj/item/gun/energy/disabler, "tc" = 3, "rep" = 55, "min_rep" = 0),
		list("title" = "Пистолет Enforcer", "description" = "Добудьте служебный пистолет Enforcer офицера безопасности и передайте InteQ.", "location" = "Пост безопасности", "item" = /obj/item/gun/ballistic/automatic/pistol/enforcer, "tc" = 3, "rep" = 50, "min_rep" = 0),
		list("title" = "Флэшбанги", "description" = "Добудьте коробку со светошумовыми гранатами из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/storage/box/flashbangs, "tc" = 3, "rep" = 50, "min_rep" = 0),
		list("title" = "Баллистический шлем", "description" = "Добудьте тактический шлем из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/clothing/head/helmet/alt, "tc" = 4, "rep" = 60, "min_rep" = 0),

		// === Средний риск (min_rep = 150) — оружейная (ACCESS_WEAPONS), варден, тейзеры ===
		list("title" = "Дробовик оружейной", "description" = "Изъмите риот-дробовик из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/gun/ballistic/shotgun/riot, "tc" = 4, "rep" = 65, "min_rep" = 150),
		list("title" = "Лазерный карабин", "description" = "Изъмите лазерный карабин из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/gun/energy/laser/carbine, "tc" = 4, "rep" = 65, "min_rep" = 150),
		list("title" = "Энергопистолет охраны", "description" = "Изъмите энергетический пистолет из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/gun/energy/e_gun, "tc" = 4, "rep" = 65, "min_rep" = 150),
		list("title" = "Риот-шлем", "description" = "Раздобудьте противоударный шлем из оружейной и передайте через дроппод.", "location" = "Оружейная", "item" = /obj/item/clothing/head/helmet/riot, "tc" = 4, "rep" = 65, "min_rep" = 150),
		list("title" = "Риот-броня", "description" = "Изъмите полный риот-костюм из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/clothing/suit/armor/riot, "tc" = 5, "rep" = 85, "min_rep" = 150),
		list("title" = "Пуленепробиваемый бронежилет", "description" = "Изъмите усиленный бронежилет из арсенала и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/clothing/suit/armor/bulletproof, "tc" = 6, "rep" = 100, "min_rep" = 150),
		list("title" = "Дробовик-пистолет вардена", "description" = "Изъмите компактный дробовик вардена и передайте InteQ.", "location" = "Кабинет вардена", "item" = /obj/item/gun/energy/pumpaction/defender, "tc" = 5, "rep" = 90, "min_rep" = 150),
		list("title" = "Бронежилет вардена", "description" = "Добудьте бронированный жилет вардена и передайте через дроппод.", "location" = "Кабинет вардена", "item" = /obj/item/clothing/suit/armor/vest/warden/alt, "tc" = 5, "rep" = 90, "min_rep" = 150),
		list("title" = "Продвинутый тазер", "description" = "Добудьте продвинутый тазер офицера и передайте через дроппод.", "location" = "Пост безопасности", "item" = /obj/item/gun/energy/e_gun/advtaser, "tc" = 5, "rep" = 90, "min_rep" = 150),
		list("title" = "Телескопическая дубинка", "description" = "Добудьте телескопическую дубинку у офицера или вардена и передайте InteQ.", "location" = "Пост безопасности", "item" = /obj/item/melee/classic_baton/telescopic, "tc" = 4, "rep" = 75, "min_rep" = 150),

		// === Высокий риск (min_rep = 300) — командиры (HoS, капитан, Blueshield) ===
		list("title" = "Боевые перчатки HoS", "description" = "Добудьте боевые перчатки главы безопасности и передайте InteQ.", "location" = "Кабинет главы безопасности", "item" = /obj/item/clothing/gloves/combat, "tc" = 5, "rep" = 90, "min_rep" = 300),
		list("title" = "Бронежилет главы безопасности", "description" = "Изъмите фирменный тренчкот HoS и передайте через дроппод.", "location" = "Кабинет главы безопасности", "item" = /obj/item/clothing/suit/armor/hos/trenchcoat, "tc" = 8, "rep" = 130, "min_rep" = 300),
		list("title" = "Жилет HoS (стандарт)", "description" = "Изъмите базовый жилет главы безопасности и передайте InteQ.", "location" = "Кабинет главы безопасности", "item" = /obj/item/clothing/suit/armor/hos, "tc" = 7, "rep" = 120, "min_rep" = 300),
		list("title" = "Многофазный пистолет HoS", "description" = "Изымите служебный многофазный пистолет главы безопасности и передайте его InteQ.", "location" = "Кабинет главы безопасности", "item" = /obj/item/gun/energy/e_gun/hos, "tc" = 8, "rep" = 140, "min_rep" = 300),
		list("title" = "Бронежилет Blueshield", "description" = "Добудьте жилет личного охранника командования и передайте InteQ.", "location" = "Мостик", "item" = /obj/item/clothing/suit/armor/vest/blueshield, "tc" = 7, "rep" = 120, "min_rep" = 300),
		list("title" = "Ионная винтовка", "description" = "Добудьте ионную винтовку из оружейной и передайте InteQ.", "location" = "Оружейная", "item" = /obj/item/gun/energy/ionrifle, "tc" = 6, "rep" = 100, "min_rep" = 300),
		list("title" = "Ручной телепортатор", "description" = "Найдите ручной телепортатор и передайте его InteQ.", "location" = "Инженерный отдел", "item" = /obj/item/hand_tele, "tc" = 7, "rep" = 120, "min_rep" = 300),
		list("title" = "Лазерный пистолет капитана", "description" = "Изымите редкий лазерный пистолет капитана и передайте его InteQ.", "location" = "Капитанский мостик", "item" = /obj/item/gun/energy/laser/captain, "tc" = 8, "rep" = 140, "min_rep" = 300),
		list("title" = "Карапас капитана", "description" = "Раздобудьте броневой карапас капитана и передайте через дроппод.", "location" = "Капитанский мостик", "item" = /obj/item/clothing/suit/armor/vest/capcarapace, "tc" = 9, "rep" = 150, "min_rep" = 300),
		list("title" = "Plate carrier главы безопасности", "description" = "Добудьте усиленный plate carrier HoS и передайте InteQ.", "location" = "Кабинет главы безопасности", "item" = /obj/item/clothing/suit/armor/hos/platecarrier, "tc" = 9, "rep" = 150, "min_rep" = 300),

		// === Критический риск (min_rep = 600) — только лично с командиров ===
		list("title" = "Ядерный диск аутентификации", "description" = "Перехватите диск ядерной аутентификации и передайте через дроппод. Работайте незаметно.", "location" = "Капитанский мостик", "item" = /obj/item/disk/nuclear, "tc" = 12, "rep" = 200, "min_rep" = 600),
		list("title" = "Парадный мундир капитана", "description" = "Изъмите парадный мундир капитана с мостика и передайте InteQ.", "location" = "Капитанский мостик", "item" = /obj/item/clothing/suit/toggle/captains_parade, "tc" = 9, "rep" = 160, "min_rep" = 600),
		list("title" = "Шлем-берет HoS", "description" = "Добудьте фирменный берет главы безопасности и передайте InteQ.", "location" = "Кабинет главы безопасности", "item" = /obj/item/clothing/head/HoS/beret, "tc" = 8, "rep" = 150, "min_rep" = 600),
		list("title" = "Шляпа капитана", "description" = "Снимите шляпу капитана и передайте InteQ.", "location" = "Капитанский мостик", "item" = /obj/item/clothing/head/caphat, "tc" = 9, "rep" = 155, "min_rep" = 600),
		list("title" = "Элитный хардсьют инженера", "description" = "Изъмите элитный хардсьют главного инженера и передайте InteQ.", "location" = "Инженерный отдел", "item" = /obj/item/clothing/suit/space/hardsuit/engine/elite, "tc" = 10, "rep" = 170, "min_rep" = 600),
		list("title" = "Хардсьют капитана", "description" = "Добудьте космический хардсьют капитана и передайте InteQ.", "location" = "Капитанский мостик", "item" = /obj/item/clothing/suit/space/hardsuit/captain, "tc" = 11, "rep" = 180, "min_rep" = 600),
		list("title" = "Хардсьют HoS", "description" = "Добудьте боевой хардсьют главы безопасности и передайте InteQ.", "location" = "Кабинет главы безопасности", "item" = /obj/item/clothing/suit/space/hardsuit/security/hos, "tc" = 11, "rep" = 185, "min_rep" = 600),
		list("title" = "Хардсьют медика", "description" = "Добудьте медицинский хардсьют главврача и передайте InteQ.", "location" = "Медицинский отдел", "item" = /obj/item/clothing/suit/space/hardsuit/medical, "tc" = 9, "rep" = 155, "min_rep" = 600),
	)
	var/datum/weakref/target_item_ref
	var/target_type
	var/target_name = "неизвестно"
	var/template_title = ""
	var/template_rep = 50
	var/template_tc = 3
	var/template_location = "станция"
	var/datum/mind/target_owner_mind

/datum/priority_directive/item_retrieval/proc/pick_template(datum/component/uplink/renegade/uplink)
	var/rep = uplink ? uplink.reputation : 0
	// Высокий и критический риски (тиры 300 и 600) открываются только с 600 репутации.
	var/tier_min = 600
	if(rep < 600)
		tier_min = 150
	if(rep < 150)
		tier_min = 0
	var/list/in_tier = list()
	var/list/lower = list()
	for(var/list/template as anything in retrieval_templates)
		var/min_rep = template["min_rep"] || 0
		if(min_rep == tier_min)
			in_tier += list(template)
		else if(min_rep < tier_min)
			lower += list(template)
	if(!length(in_tier))
		in_tier = lower
	if(!length(in_tier))
		return null
	return pick(in_tier)

/datum/priority_directive/item_retrieval/proc/find_item_instance(datum/component/uplink/renegade/uplink, wanted_type)
	var/datum/mind/owner_mind = uplink?.resolve_mind()
	var/list/found = list()
	for(var/obj/item/I in world)
		if(I.type != wanted_type)
			continue
		var/turf/T = get_turf(I)
		if(!T || !is_station_level(T.z))
			continue
		if(owner_mind?.current && (I in owner_mind.current.GetAllContents()))
			continue
		found |= I
	if(!length(found))
		return null
	return pick(found)

/datum/priority_directive/item_retrieval/allocate_teams(list/uplinks, list/player_minds, force = FALSE)
	if(!length(uplinks) && !force)
		reject()
		return
	var/datum/component/uplink/renegade/first_uplink = uplinks[1]
	target_owner_mind = first_uplink.resolve_mind()
	// Один случайный шаблон мог отсутствовать на этой карте: перебираем все доступные по репутации.
	// Высокий и критический риски (тиры 300 и 600) открываются только с 600 репутации.
	var/rep = first_uplink ? first_uplink.reputation : 0
	var/tier_min = 600
	if(rep < 600)
		tier_min = 150
	if(rep < 150)
		tier_min = 0
	var/list/candidates = list()
	for(var/list/template as anything in retrieval_templates)
		if((template["min_rep"] || 0) <= tier_min)
			candidates += list(template)
	shuffle_inplace(candidates)
	var/list/template
	var/obj/item/target
	while(length(candidates))
		template = pick_n_take(candidates)
		target = find_item_instance(first_uplink, template["item"])
		if(target)
			break
	if(!target)
		reject()
		return
	template_title = template["title"]
	template_rep = template["rep"] || reputation_reward
	template_tc = template["tc"] || 3
	template_location = template["location"] || "станция"
	target_type = template["item"]
	target_name = target.name
	target_item_ref = WEAKREF(target)
	RegisterSignal(target, COMSIG_ITEM_EQUIPPED, PROC_REF(on_target_equipped))
	add_antagonist_team(uplinks)

/datum/priority_directive/item_retrieval/generate(list/teams)
	return template_tc

/datum/priority_directive/item_retrieval/proc/on_target_equipped(datum/source, mob/equipper, slot)
	SIGNAL_HANDLER
	if(slot != ITEM_SLOT_HANDS || !equipper?.mind)
		return
	if(equipper.mind == target_owner_mind)
		confirm_inventory_pickup(WEAKREF(equipper.mind))

/datum/priority_directive/item_retrieval/is_completed()
	var/datum/mind/owner_mind = target_owner_mind
	if(!owner_mind?.current)
		return FALSE
	for(var/obj/item/I in owner_mind.current.GetAllContents())
		if(I.type == target_type)
			return TRUE
	return FALSE

/datum/priority_directive/item_retrieval/get_track_atom(turf/origin, datum/component/uplink/renegade/tracker)
	var/obj/item/target_item = target_item_ref?.resolve()
	if(!target_item || QDELETED(target_item))
		return null
	if(target_owner_mind?.current && (target_item in target_owner_mind.current.GetAllContents()))
		return null
	return target_item

/datum/priority_directive/item_retrieval/get_details(datum/component/uplink/renegade/uplink)
	return "[template_title]: добудьте предмет [target_name] ([template_location]). Метка аплинка покажет ближайший экземпляр."

/datum/priority_directive/item_retrieval/finish()
	var/obj/item/target_item = target_item_ref?.resolve()
	if(target_item && !QDELETED(target_item))
		UnregisterSignal(target_item, COMSIG_ITEM_EQUIPPED)
	return ..()

/// Steal Item у человека из PR #4659: забрать конкретный предмет из инвентаря цели.
GLOBAL_LIST_EMPTY(renegade_steal_item_directives)

/datum/priority_directive/steal_item
	name = "Steal Item"
	objective_explanation = "Незаметно заберите предмет у цели."
	details = "Заберите указанный предмет у указанного члена экипажа."
	reputation_loss = REPUTATION_LOSS_SOLO_DIRECTIVE
	shared = FALSE
	last_for = 40 MINUTES
	var/datum/weakref/target_ref
	var/datum/weakref/item_ref
	var/target_name = "неизвестно"
	var/item_name = "неизвестно"
	var/datum/mind/target_mind
	var/datum/mind/target_owner_mind

/datum/priority_directive/steal_item/proc/find_pair(datum/mind/owner_mind)
	var/list/targets = list()
	for(var/mob/living/carbon/human/target as anything in GLOB.human_list)
		if(QDELETED(target) || target.stat == DEAD || !target.mind || !target.client)
			continue
		if(target.mind == owner_mind || LAZYLEN(target.mind.antag_datums))
			continue
		var/turf/T = get_turf(target)
		if(!T || !is_station_level(T.z))
			continue
		for(var/obj/item/I in target.GetAllContents())
			if(QDELETED(I) || istype(I, /obj/item/implant) || istype(I, /obj/item/clothing))
				continue
			targets += list(list("mob" = target, "item" = I))
			break
	if(!length(targets))
		return null
	return pick(targets)

/datum/priority_directive/steal_item/allocate_teams(list/uplinks, list/player_minds, force = FALSE)
	if(!length(uplinks) && !force)
		reject()
		return
	var/datum/component/uplink/renegade/first_uplink = uplinks[1]
	target_owner_mind = first_uplink.resolve_mind()
	var/list/pair = find_pair(target_owner_mind)
	if(!pair)
		reject()
		return
	var/mob/living/carbon/human/target = pair["mob"]
	var/obj/item/item = pair["item"]
	target_mind = target.mind
	target_ref = WEAKREF(target.mind)
	target_name = target.real_name || "неизвестно"
	item_name = item.name
	item_ref = WEAKREF(item)
	RegisterSignal(item, COMSIG_ITEM_EQUIPPED, PROC_REF(on_item_equipped))
	add_antagonist_team(uplinks)

/datum/priority_directive/steal_item/generate(list/teams)
	return 3

/datum/priority_directive/steal_item/proc/on_item_equipped(datum/source, mob/equipper, slot)
	SIGNAL_HANDLER
	if(slot != ITEM_SLOT_HANDS || !equipper?.mind)
		return
	if(equipper.mind == target_owner_mind)
		confirm_inventory_pickup(WEAKREF(equipper.mind))

/datum/priority_directive/steal_item/is_completed()
	var/datum/mind/owner_mind = target_owner_mind
	var/obj/item/item = item_ref?.resolve()
	if(owner_mind?.current && item && !QDELETED(item) && (item in owner_mind.current.GetAllContents()))
		return TRUE
	return FALSE

/datum/priority_directive/steal_item/get_track_atom(turf/origin, datum/component/uplink/renegade/tracker)
	var/obj/item/item = item_ref?.resolve()
	if(!item || QDELETED(item))
		return null
	if(target_owner_mind?.current && (item in target_owner_mind.current.GetAllContents()))
		return null
	return item

/datum/priority_directive/steal_item/get_details(datum/component/uplink/renegade/uplink)
	return "Заберите [item_name] у [target_name]. Метка аплинка покажет предмет."

/datum/priority_directive/steal_item/finish()
	var/obj/item/item = item_ref?.resolve()
	if(item && !QDELETED(item))
		UnregisterSignal(item, COMSIG_ITEM_EQUIPPED)
	return ..()

/// Injure Zone из PR #4659: заданный урон в заданную зону тела цели.
GLOBAL_LIST_EMPTY(renegade_injure_directives)

/datum/priority_directive/injure_zone
	name = "Injure Zone"
	objective_explanation = "Нанесите целевой урон в заданную зону."
	details = "Нанесите указанному члену экипажа заданный урон в заданную часть тела."
	reputation_loss = REPUTATION_LOSS_SOLO_DIRECTIVE
	shared = FALSE
	last_for = 40 MINUTES
	var/datum/weakref/target_ref
	var/target_name = "неизвестно"
	var/datum/mind/target_mind
	var/required_zone
	var/required_zone_name = "груди"
	var/required_damage_type
	var/required_damage_label = "ударного урона"
	var/required_damage = 10
	var/baseline_damage = 0
	var/peak_damage_seen = 0

/datum/priority_directive/injure_zone/proc/current_damage()
	var/datum/mind/T = target_ref?.resolve()
	var/mob/living/carbon/human/body = T?.current
	if(!body || QDELETED(body) || !ishuman(body))
		return null
	if(required_damage_type == STAMINA)
		return body.getStaminaLoss()
	var/obj/item/bodypart/part = body.get_bodypart(check_zone(required_zone))
	if(!part)
		return null
	switch(required_damage_type)
		if(BRUTE)
			return part.brute_dam
		if(BURN)
			return part.burn_dam
	return null

/datum/priority_directive/injure_zone/allocate_teams(list/uplinks, list/player_minds, force = FALSE)
	if(!length(uplinks) && !force)
		reject()
		return
	var/datum/component/uplink/renegade/first_uplink = uplinks[1]
	var/datum/mind/owner_mind = first_uplink.resolve_mind()
	var/list/candidates = get_candidates(owner_mind)
	if(!length(candidates))
		reject()
		return
	target_mind = pick(candidates)
	target_ref = WEAKREF(target_mind)
	target_name = target_mind.current?.real_name || target_mind.name || "неизвестно"
	var/list/zones = list(
		list(BODY_ZONE_HEAD, "головы"),
		list(BODY_ZONE_CHEST, "груди"),
		list(BODY_ZONE_PRECISE_GROIN, "паха"),
		list(BODY_ZONE_L_ARM, "левой руки"),
		list(BODY_ZONE_R_ARM, "правой руки"),
		list(BODY_ZONE_L_LEG, "левой ноги"),
		list(BODY_ZONE_R_LEG, "правой ноги"),
	)
	var/list/zone_pick = pick(zones)
	required_zone = zone_pick[1]
	required_zone_name = zone_pick[2]
	var/list/profiles = list(
		list(BRUTE, "ударного урона"),
		list(BURN, "ожогового урона"),
		list(STAMINA, "урона выносливости"),
	)
	var/list/profile_pick = pick(profiles)
	required_damage_type = profile_pick[1]
	required_damage_label = profile_pick[2]
	required_damage = pick(5, 10, 15)
	baseline_damage = current_damage() || 0
	peak_damage_seen = baseline_damage
	add_antagonist_team(uplinks)

/datum/priority_directive/injure_zone/proc/get_candidates(datum/mind/owner_mind)
	var/list/result = list()
	for(var/V in GLOB.data_core.locked)
		var/datum/data/record/R = V
		var/datum/mind/candidate = R.fields["mindref"]
		if(!candidate || candidate == owner_mind)
			continue
		var/mob/living/carbon/human/body = candidate.current
		if(!ishuman(body) || body.stat == DEAD)
			continue
		var/turf/T = get_turf(body)
		if(!T || !is_station_level(T.z))
			continue
		if(candidate.assigned_role in GLOB.command_positions)
			continue
		if(LAZYLEN(candidate.antag_datums))
			continue
		result |= candidate
	return result

/datum/priority_directive/injure_zone/generate(list/teams)
	return 3 + round(required_damage / 10)

/datum/priority_directive/injure_zone/is_completed()
	var/current = current_damage()
	if(!current)
		return FALSE
	peak_damage_seen = max(peak_damage_seen, current)
	return peak_damage_seen - baseline_damage >= required_damage

/datum/priority_directive/injure_zone/get_track_atom(turf/origin, datum/component/uplink/renegade/tracker)
	var/datum/mind/T = target_ref?.resolve()
	return T?.current

/datum/priority_directive/injure_zone/get_details(datum/component/uplink/renegade/uplink)
	var/dealt = max(0, peak_damage_seen - baseline_damage)
	return "Цель: [target_name]. Нанесите [required_damage] ед. [required_damage_label] в область [required_zone_name]. Засчитано: [dealt]."

/datum/priority_directive/injure_zone/Destroy()
	target_ref = null
	target_mind = null
	return ..()

/// Knock Out из PR #4659: оглушить цель, не убивая.
GLOBAL_LIST_EMPTY(renegade_knockout_directives)

/datum/priority_directive/knock_out
	name = "Knock Out"
	objective_explanation = "Выведите цель из строя, не убивая её."
	details = "Оглушите указанного члена экипажа в прямом столкновении, не убивая цель."
	reputation_loss = REPUTATION_LOSS_SOLO_DIRECTIVE
	shared = FALSE
	last_for = 40 MINUTES
	var/datum/weakref/target_ref
	var/target_name = "неизвестно"
	var/datum/mind/target_mind

/datum/priority_directive/knock_out/allocate_teams(list/uplinks, list/player_minds, force = FALSE)
	if(!length(uplinks) && !force)
		reject()
		return
	var/datum/component/uplink/renegade/first_uplink = uplinks[1]
	var/list/candidates = get_candidates(first_uplink.resolve_mind())
	if(!length(candidates))
		reject()
		return
	target_mind = pick(candidates)
	target_ref = WEAKREF(target_mind)
	target_name = target_mind.current?.real_name || target_mind.name || "неизвестно"
	add_antagonist_team(uplinks)

/datum/priority_directive/knock_out/proc/get_candidates(datum/mind/owner_mind)
	var/list/result = list()
	for(var/V in GLOB.data_core.locked)
		var/datum/data/record/R = V
		var/datum/mind/candidate = R.fields["mindref"]
		if(!candidate || candidate == owner_mind)
			continue
		var/mob/living/carbon/human/body = candidate.current
		if(!ishuman(body) || body.stat != CONSCIOUS)
			continue
		var/turf/T = get_turf(body)
		if(!T || !is_station_level(T.z))
			continue
		if(candidate.assigned_role in GLOB.command_positions)
			continue
		if(LAZYLEN(candidate.antag_datums))
			continue
		result |= candidate
	return result

/datum/priority_directive/knock_out/generate(list/teams)
	return 5

/datum/priority_directive/knock_out/is_completed()
	var/datum/mind/T = target_ref?.resolve()
	if(!T?.current)
		return FALSE
	if(T.current.stat == DEAD)
		return FALSE
	return T.current.stat == UNCONSCIOUS

/datum/priority_directive/knock_out/get_track_atom(turf/origin, datum/component/uplink/renegade/tracker)
	var/datum/mind/T = target_ref?.resolve()
	return T?.current

/datum/priority_directive/knock_out/get_details(datum/component/uplink/renegade/uplink)
	return "Выведите из строя [target_name], не убивая цель."

/datum/priority_directive/knock_out/Destroy()
	target_ref = null
	target_mind = null
	return ..()
