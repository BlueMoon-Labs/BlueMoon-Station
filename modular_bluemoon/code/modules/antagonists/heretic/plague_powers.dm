#define HERETIC_PLAGUE_BEAK_REFRESH (2 SECONDS)
/// Шаги еретика двигают значки клюва не чаще этого.
#define HERETIC_PLAGUE_BEAK_MOVE_REFRESH (0.2 SECONDS)
/// Значок, который давно не пересчитывали (мёртвый еретик, сорванный клюв), гаснет сам.
#define HERETIC_PLAGUE_BEACON_TIME (5 SECONDS)
/// Стрелка стоит за рамкой значка на столько пикселей; в screen_gen.dmi она нарисована на 12 выше центра.
#define HERETIC_PLAGUE_BEACON_ARROW_GAP 6
#define HERETIC_PLAGUE_BEACON_ARROW_DRAWN 12
/// Стрелка дальше этого от центра клетки вылезла бы за край экрана: значок отходит на клетку внутрь.
#define HERETIC_PLAGUE_BEACON_ARROW_EDGE 11

/datum/eldritch_knowledge/plague_relic
	var/datum/weakref/beak_plague_ref
	/// Носители, на осмотр которых подписан клюв.
	var/list/mob/living/carbon/human/beak_watched = list()
	/// Носитель -> его значок на экране еретика.
	var/list/beak_beacons = list()
	var/datum/weakref/beak_viewer_ref
	/// Тело, на шаги которого подписан клюв.
	var/mob/living/beak_walker
	COOLDOWN_DECLARE(beak_refresh)

/datum/eldritch_knowledge/plague_relic/on_gain(mob/user)
	. = ..()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_plague/plague = heretic?.get_knowledge(/datum/eldritch_knowledge/base_plague)
	if(!plague)
		return
	beak_plague_ref = WEAKREF(plague)
	RegisterSignal(plague, COMSIG_HERETIC_PLAGUE_HOST_ADDED, PROC_REF(on_beak_host_added))
	for(var/mob/living/carbon/human/host as anything in plague.hosts)
		beak_watch(host)

/datum/eldritch_knowledge/plague_relic/on_lose(mob/user)
	. = ..()
	beak_cleanup()

/datum/eldritch_knowledge/plague_relic/Destroy()
	beak_cleanup()
	return ..()

/datum/eldritch_knowledge/plague_relic/proc/beak_cleanup()
	var/datum/eldritch_knowledge/base_plague/plague = beak_plague_ref?.resolve()
	if(plague)
		UnregisterSignal(plague, COMSIG_HERETIC_PLAGUE_HOST_ADDED)
	beak_plague_ref = null
	for(var/mob/living/carbon/human/host as anything in beak_watched)
		UnregisterSignal(host, list(COMSIG_PARENT_EXAMINE, COMSIG_PARENT_QDELETING))
	beak_watched.Cut()
	var/obj/item/beak = new_path_relic_ref?.resolve()
	if(beak)
		UnregisterSignal(beak, list(COMSIG_ITEM_EQUIPPED, COMSIG_PARENT_QDELETING))
	clear_beak_beacons()
	on_body_lose(beak_walker)

/datum/eldritch_knowledge/plague_relic/on_body_gain(mob/living/user)
	if(!user || beak_walker == user)
		return
	on_body_lose(beak_walker)
	beak_walker = user
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_walker_moved))
	RegisterSignal(user, COMSIG_PARENT_QDELETING, PROC_REF(on_walker_deleted))

/datum/eldritch_knowledge/plague_relic/on_body_lose(mob/living/user)
	if(!beak_walker)
		return
	UnregisterSignal(beak_walker, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING))
	beak_walker = null
	clear_beak_beacons()

/datum/eldritch_knowledge/plague_relic/proc/on_walker_deleted(datum/source)
	SIGNAL_HANDLER
	on_body_lose(beak_walker)

/// Значки едут вместе с экраном: после шага - пересчёт, не чаще HERETIC_PLAGUE_BEAK_MOVE_REFRESH.
/datum/eldritch_knowledge/plague_relic/proc/on_walker_moved(datum/source)
	SIGNAL_HANDLER
	if(beak_worn())
		addtimer(CALLBACK(src, PROC_REF(refresh_beak)), HERETIC_PLAGUE_BEAK_MOVE_REFRESH, TIMER_UNIQUE)

/datum/eldritch_knowledge/plague_relic/proc/beak_plague()
	RETURN_TYPE(/datum/eldritch_knowledge/base_plague)
	var/datum/eldritch_knowledge/base_plague/plague = beak_plague_ref?.resolve()
	return QDELETED(plague) ? null : plague

/datum/eldritch_knowledge/plague_relic/recipe_snowflake_check(list/atoms, loc, list/selected_atoms, mob/living/user)
	for(var/obj/item/clothing/mask/gas/heretic_plague/other_beak in atoms)
		atoms -= other_beak
	return new_path_relic_available()

/datum/eldritch_knowledge/plague_relic/on_finished_recipe(mob/living/user, list/atoms, loc)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!new_path_relic_available() || heretic?.get_knowledge(type) != src)
		return FALSE
	bind_beak(new /obj/item/clothing/mask/gas/heretic_plague(get_turf(loc)))
	return TRUE

/// Клюв становится реликвией знания: один на еретика, заражает чужого, кто его наденет.
/datum/eldritch_knowledge/plague_relic/proc/bind_beak(obj/item/clothing/mask/gas/heretic_plague/beak)
	new_path_relic_ref = WEAKREF(beak)
	RegisterSignal(beak, COMSIG_ITEM_EQUIPPED, PROC_REF(on_beak_equipped))
	RegisterSignal(beak, COMSIG_PARENT_QDELETING, PROC_REF(on_beak_deleted))

/datum/eldritch_knowledge/plague_relic/training_result_available(mob/living/user)
	return ..() && new_path_relic_available()

/datum/eldritch_knowledge/plague_relic/configure_training_result(obj/result, mob/living/user)
	. = ..()
	if(istype(result, /obj/item/clothing/mask/gas/heretic_plague))
		bind_beak(result)

/datum/eldritch_knowledge/plague_relic/proc/on_beak_deleted(obj/item/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, list(COMSIG_ITEM_EQUIPPED, COMSIG_PARENT_QDELETING))
	clear_beak_beacons()

/// Клюв на лице еретика Мора, а не у кого-то другого.
/datum/eldritch_knowledge/plague_relic/proc/beak_worn()
	var/datum/eldritch_knowledge/base_plague/plague = beak_plague()
	var/mob/living/carbon/human/body = plague?.plague_body
	var/obj/item/beak = new_path_relic_ref?.resolve()
	return beak && ishuman(body) && body.stat != DEAD && body.wear_mask == beak

/// Чужой, надевший клюв, вдыхает мор из-под него.
/datum/eldritch_knowledge/plague_relic/proc/on_beak_equipped(obj/item/source, mob/equipper, slot)
	SIGNAL_HANDLER
	if(slot != ITEM_SLOT_MASK)
		return
	var/datum/eldritch_knowledge/base_plague/plague = beak_plague()
	if(!plague || equipper == plague.plague_body || !ishuman(equipper))
		return
	if(plague.infection_block_reason(equipper) || !plague.infect_host(equipper))
		return
	to_chat(equipper, span_warning("Изнутри клюв пахнет сладковатой гнилью и камфорой."))
	log_game("[key_name(equipper)] надевает клюв чумного доктора еретика и заражается мором в [AREACOORD(equipper)].")

/datum/eldritch_knowledge/plague_relic/proc/on_beak_host_added(datum/source, mob/living/carbon/human/host, datum/disease/heretic_plague/sick)
	SIGNAL_HANDLER
	beak_watch(host)

/datum/eldritch_knowledge/plague_relic/proc/beak_watch(mob/living/carbon/human/host)
	if(QDELETED(host) || (host in beak_watched))
		return
	beak_watched += host
	RegisterSignal(host, COMSIG_PARENT_EXAMINE, PROC_REF(on_beak_host_examine))
	RegisterSignal(host, COMSIG_PARENT_QDELETING, PROC_REF(on_beak_host_deleted))

/datum/eldritch_knowledge/plague_relic/proc/beak_unwatch(mob/living/carbon/human/host)
	beak_watched -= host
	UnregisterSignal(host, list(COMSIG_PARENT_EXAMINE, COMSIG_PARENT_QDELETING))

/datum/eldritch_knowledge/plague_relic/proc/on_beak_host_deleted(mob/living/carbon/human/source)
	SIGNAL_HANDLER
	beak_unwatch(source)

/datum/eldritch_knowledge/plague_relic/proc/on_beak_host_examine(mob/living/carbon/human/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	var/datum/eldritch_knowledge/base_plague/plague = beak_plague()
	if(!plague || user != plague.plague_body || !beak_worn())
		return
	var/datum/disease/heretic_plague/sick = plague.strain_of(source)
	if(sick)
		examine_list += span_notice("Клюв чует мор: стадия [sick.stage] из [sick.max_stages], медбей лечит его так: [sick.cure_text].")

/// Носители, которых клюв показывает прямо сейчас: носитель -> стадия.
/datum/eldritch_knowledge/plague_relic/proc/beak_visible_hosts()
	. = list()
	var/datum/eldritch_knowledge/base_plague/plague = beak_plague()
	if(!plague || !beak_worn())
		return
	var/mob/living/body = plague.plague_body
	for(var/mob/living/carbon/human/host as anything in plague.hosts)
		if(QDELETED(host) || host.stat == DEAD || host.z != body.z || get_dist(host, body) > HERETIC_PLAGUE_MASK_SIGHT)
			continue
		var/datum/disease/heretic_plague/sick = plague.strain_of(host)
		if(sick)
			.[host] = sick.stage

/datum/eldritch_knowledge/plague_relic/on_life(mob/user)
	if(!COOLDOWN_FINISHED(src, beak_refresh))
		return
	COOLDOWN_START(src, beak_refresh, HERETIC_PLAGUE_BEAK_REFRESH)
	refresh_beak()

/datum/eldritch_knowledge/plague_relic/proc/refresh_beak()
	var/datum/eldritch_knowledge/base_plague/plague = beak_plague()
	for(var/mob/living/carbon/human/host as anything in beak_watched.Copy())
		if(!plague || !(host in plague.hosts))
			beak_unwatch(host)
	var/mob/living/body = plague?.plague_body
	var/list/seen = body?.client ? beak_visible_hosts() : list()
	if(!length(seen) || beak_viewer_ref?.resolve() != body)
		clear_beak_beacons()
	if(!length(seen))
		return
	beak_viewer_ref = WEAKREF(body)
	for(var/mob/living/carbon/human/host as anything in beak_beacons.Copy())
		if(!(host in seen))
			qdel(beak_beacons[host])
	for(var/mob/living/carbon/human/host as anything in seen)
		var/atom/movable/screen/heretic_plague_beacon/beacon = beak_beacons[host]
		if(QDELETED(beacon))
			beacon = new(null, src, host, body, seen[host])
			beak_beacons[host] = beacon
		else
			beacon.place(host, body, seen[host])
		body.client.screen |= beacon

/datum/eldritch_knowledge/plague_relic/proc/clear_beak_beacons()
	for(var/host in beak_beacons.Copy())
		qdel(beak_beacons[host])
	beak_beacons.Cut()

/// Значок стадии над клеткой носителя на экране еретика; виден сквозь стены. За краем экрана - у края со стрелкой к носителю.
/atom/movable/screen/heretic_plague_beacon
	name = "plague host"
	icon = HERETIC_PLAGUE_FX_ICON
	icon_state = "host_stage_1"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	plane = ABOVE_LIGHTING_PLANE
	layer = ABOVE_LIGHTING_LAYER
	appearance_flags = RESET_COLOR | RESET_TRANSFORM | KEEP_APART | TILE_BOUND
	alpha = 210
	var/datum/eldritch_knowledge/plague_relic/relic
	var/mob/living/carbon/human/host
	/// Стрелка к носителю за краем экрана или null.
	var/mutable_appearance/arrow
	var/expire_timer

/atom/movable/screen/heretic_plague_beacon/Initialize(mapload, datum/eldritch_knowledge/plague_relic/relic, mob/living/target, mob/living/viewer, stage)
	. = ..(mapload)
	src.relic = relic
	place(target, viewer, stage)

/atom/movable/screen/heretic_plague_beacon/proc/place(mob/living/target, mob/living/viewer, stage)
	host = target
	icon_state = "host_stage_[clamp(stage, 1, HERETIC_PLAGUE_MAX_STAGE)]"
	var/turf/eye = get_turf(viewer?.client?.eye || viewer)
	var/turf/spot = get_turf(target)
	var/dx = eye && spot ? spot.x - eye.x : 0
	var/dy = eye && spot ? spot.y - eye.y : 0
	var/list/view_size = getviewsize(viewer?.client ? viewer.client.view : world.view)
	var/half_x = round((view_size[1] - 1) / 2)
	var/half_y = round((view_size[2] - 1) / 2)
	var/raise = 0
	if(arrow)
		cut_overlay(arrow)
		arrow = null
	if(abs(dx) > half_x || abs(dy) > half_y)
		var/angle = Get_Angle(eye, spot)
		var/scale = min(abs(dx) ? half_x / abs(dx) : 1, abs(dy) ? half_y / abs(dy) : 1)
		dx = clamp(round(dx * scale), -half_x, half_x)
		dy = clamp(round(dy * scale), -half_y, half_y)
		var/list/offset = arrow_offset(angle)
		arrow = mutable_appearance('icons/mob/screen_gen.dmi', "arrow")
		arrow.transform = matrix().Turn(angle - 180)
		arrow.pixel_x = offset[1]
		arrow.pixel_y = offset[2]
		add_overlay(arrow)
		dx = clamp(dx, -half_x + (offset[3] < -HERETIC_PLAGUE_BEACON_ARROW_EDGE), half_x - (offset[3] > HERETIC_PLAGUE_BEACON_ARROW_EDGE))
		dy = clamp(dy, -half_y + (offset[4] < -HERETIC_PLAGUE_BEACON_ARROW_EDGE), half_y - (offset[4] > HERETIC_PLAGUE_BEACON_ARROW_EDGE))
	else if(dy < half_y)
		raise = HERETIC_PLAGUE_BEACON_RAISE
	screen_loc = "CENTER[dx >= 0 ? "+[dx]" : "[dx]"],CENTER[dy >= 0 ? "+[dy]" : "[dy]"][raise ? ":[raise]" : ""]"
	deltimer(expire_timer)
	expire_timer = QDEL_IN_STOPPABLE(src, HERETIC_PLAGUE_BEACON_TIME)

/// Сдвиг стрелки к носителю за рамку значка: pixel_x, pixel_y оверлея и центр стрелки от центра клетки.
/atom/movable/screen/heretic_plague_beacon/proc/arrow_offset(angle)
	var/along_x = sin(angle)
	var/along_y = cos(angle)
	var/reach = min(abs(along_x) > 0.01 ? HERETIC_PLAGUE_BEACON_ICON_HALF_W / abs(along_x) : INFINITY, abs(along_y) > 0.01 ? HERETIC_PLAGUE_BEACON_ICON_HALF_H / abs(along_y) : INFINITY) + HERETIC_PLAGUE_BEACON_ARROW_GAP
	var/center_x = round(HERETIC_PLAGUE_BEACON_ICON_X + along_x * reach)
	var/center_y = round(HERETIC_PLAGUE_BEACON_ICON_Y + along_y * reach)
	return list(round(center_x + along_x * HERETIC_PLAGUE_BEACON_ARROW_DRAWN), round(center_y + along_y * HERETIC_PLAGUE_BEACON_ARROW_DRAWN), center_x, center_y)

/atom/movable/screen/heretic_plague_beacon/Destroy()
	deltimer(expire_timer)
	if(relic)
		var/mob/viewer = relic.beak_viewer_ref?.resolve()
		viewer?.client?.screen -= src
		if(relic.beak_beacons[host] == src)
			relic.beak_beacons -= host
		relic = null
	host = null
	arrow = null
	return ..()

/datum/eldritch_knowledge/base_plague/proc/mutation_block_reason(mob/living/user)
	if(!can_use(user))
		return "Способность недоступна вашему пути или текущему телу."
	if(combat_resource < HERETIC_PLAGUE_MUTATION_COST)
		return "Нужно [HERETIC_PLAGUE_MUTATION_COST] Миазмы, сейчас [combat_resource]."
	return null

/// Мутация: новое поколение штамма, рецепт еретику, вспышка над носителями в поле зрения.
/datum/eldritch_knowledge/base_plague/proc/cast_mutation(mob/living/user)
	if(mutation_block_reason(user) || !spend_combat_resource(HERETIC_PLAGUE_MUTATION_COST))
		return FALSE
	var/generation = mutate()
	var/list/seen = mutation_seen_hosts(user)
	for(var/mob/living/carbon/human/host as anything in seen)
		if(user.client)
			flick_overlay(image(HERETIC_PLAGUE_FX_ICON, host, "mutation_flash", ABOVE_MOB_LAYER), list(user.client), HERETIC_PLAGUE_MUTATION_FLASH_TIME)
	for(var/mob/living/carbon/human/host as anything in hosts)
		if(!QDELETED(host) && host.stat != DEAD)
			to_chat(host, span_warning("Жар накатывает по-новому, и прежнее лекарство его больше не берёт."))
	user.playsound_local(get_turf(user), pick(GLOB.heretic_plague_sounds["mutation"]), 50, TRUE)
	to_chat(user, span_eldritch("Штамм мутирует: теперь это «[strain.name]». Медбей лечит его так: [strain.cure_text]. Прежние иммунитеты и вакцины больше не действуют."))
	log_game("[key_name(user)] мутирует штамм Мора до поколения [generation] ([strain.cure_text]) в [AREACOORD(user)], носителей [living_host_count()].")
	lesson_event("mutation", user, length(seen))
	return TRUE

/// Живые носители в поле зрения еретика, даже в темноте: над ними видна вспышка Мутации.
/datum/eldritch_knowledge/base_plague/proc/mutation_seen_hosts(mob/living/user)
	. = list()
	var/list/seen = heretic_field_view(world.view, user)
	for(var/mob/living/carbon/human/host as anything in hosts)
		if(!QDELETED(host) && host.stat != DEAD && (host in seen))
			. += host

/obj/effect/proc_holder/spell/self/heretic_plague/mutation/can_cast(mob/user, skipcharge, silent)
	if(!..())
		return FALSE
	var/datum/eldritch_knowledge/base_plague/plague = plague_of(user)
	var/reason = plague.mutation_block_reason(user)
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/self/heretic_plague/mutation/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/base_plague/plague = plague_of(user)
	if(!plague?.cast_mutation(user))
		heretic_revert_cast(user, plague?.mutation_block_reason(user))

/datum/eldritch_knowledge/plague_flesh
	var/mob/living/flesh_body
	/// Множитель ушибов, который знание сейчас держит на физиологии тела.
	var/flesh_brute_mult = 1
	var/flesh_shortening = FALSE

/datum/eldritch_knowledge/plague_flesh/proc/flesh_cut()
	return passive_values[clamp(passive_level, 1, length(passive_values))]

/datum/eldritch_knowledge/plague_flesh/on_body_gain(mob/living/user)
	if(!user || flesh_body == user)
		return
	if(flesh_body)
		on_body_lose(flesh_body)
	flesh_body = user
	RegisterSignal(user, COMSIG_LIVING_STATUS_KNOCKDOWN, PROC_REF(on_flesh_knockdown))
	RegisterSignal(user, COMSIG_LIVING_STATUS_PARALYZE, PROC_REF(on_flesh_paralyze))
	RegisterSignal(user, COMSIG_ATOM_ATTACK_HAND, PROC_REF(on_flesh_touched))
	RegisterSignal(user, COMSIG_PARENT_QDELETING, PROC_REF(on_flesh_body_deleted))
	RegisterSignal(user, COMSIG_LIVING_LIFE, PROC_REF(on_flesh_life))
	apply_flesh_armor()

/datum/eldritch_knowledge/plague_flesh/on_body_lose(mob/living/user)
	if(!flesh_body)
		return
	remove_flesh_armor()
	UnregisterSignal(flesh_body, list(COMSIG_LIVING_STATUS_KNOCKDOWN, COMSIG_LIVING_STATUS_PARALYZE, COMSIG_ATOM_ATTACK_HAND, COMSIG_PARENT_QDELETING, COMSIG_LIVING_LIFE))
	flesh_body = null

/datum/eldritch_knowledge/plague_flesh/Destroy()
	on_body_lose(flesh_body)
	return ..()

/datum/eldritch_knowledge/plague_flesh/proc/on_flesh_body_deleted(datum/source)
	SIGNAL_HANDLER
	on_body_lose(flesh_body)

/datum/eldritch_knowledge/plague_flesh/on_passive_upgrade(mob/living/user)
	remove_flesh_armor()
	apply_flesh_armor()
	if(passive_level == HERETIC_PLAGUE_FLESH_BLOOD_FLOOR_LEVEL)
		to_chat(user, span_notice("Гной в жилах густеет: малокровие больше не свалит вас, хотя раны по-прежнему кровоточат."))
	else if(passive_level == 2)
		to_chat(user, span_notice("Гной быстрее заполняет жилы: потерянная кровь возвращается скорее."))

/// Гной вместо крови. Сигнал жизни приходит раньше handle_blood, так что малокровие считается уже по пополненной крови.
/datum/eldritch_knowledge/plague_flesh/proc/on_flesh_life(mob/living/carbon/source, seconds, times_fired)
	SIGNAL_HANDLER
	if(!iscarbon(source) || source.stat == DEAD || HAS_TRAIT(source, TRAIT_NOBLOOD) || HAS_TRAIT(source, TRAIT_NOMARROW))
		return
	if(NOBLOOD in source.dna?.species?.species_traits)
		return
	var/full = BLOOD_VOLUME_NORMAL * source.blood_ratio
	if(source.blood_volume < full)
		var/rate = passive_level >= 2 ? HERETIC_PLAGUE_FLESH_BLOOD_REGEN_HIGH : HERETIC_PLAGUE_FLESH_BLOOD_REGEN
		source.blood_volume = min(full, source.blood_volume + rate * seconds)
	if(passive_level >= HERETIC_PLAGUE_FLESH_BLOOD_FLOOR_LEVEL)
		source.blood_volume = max(source.blood_volume, HERETIC_PLAGUE_FLESH_BLOOD_FLOOR)

/datum/eldritch_knowledge/plague_flesh/proc/apply_flesh_armor()
	var/mob/living/carbon/human/body = flesh_body
	if(!ishuman(body) || !body.physiology || flesh_brute_mult != 1)
		return
	flesh_brute_mult = 1 - flesh_cut() / 100
	body.physiology.set_modifier(src, "plague_flesh", list("brute_mod" = flesh_brute_mult))

/datum/eldritch_knowledge/plague_flesh/proc/remove_flesh_armor()
	var/mob/living/carbon/human/body = flesh_body
	if(flesh_brute_mult != 1 && ishuman(body) && body.physiology)
		body.physiology.remove_modifier(src, "plague_flesh")
	flesh_brute_mult = 1

/datum/eldritch_knowledge/plague_flesh/proc/on_flesh_knockdown(mob/living/source, amount, updating, ignore_canstun)
	SIGNAL_HANDLER
	if(flesh_shortening || amount <= HERETIC_PLAGUE_FLESH_STUN_THRESHOLD)
		return NONE
	flesh_shortening = TRUE
	source.Knockdown(amount * (1 - HERETIC_PLAGUE_FLESH_STUN_CUT / 100), updating, ignore_canstun)
	flesh_shortening = FALSE
	return COMPONENT_NO_STUN

/datum/eldritch_knowledge/plague_flesh/proc/on_flesh_paralyze(mob/living/source, amount, updating, ignore_canstun)
	SIGNAL_HANDLER
	if(flesh_shortening || amount <= HERETIC_PLAGUE_FLESH_STUN_THRESHOLD)
		return NONE
	flesh_shortening = TRUE
	source.Paralyze(amount * (1 - HERETIC_PLAGUE_FLESH_STUN_CUT / 100), updating, ignore_canstun)
	flesh_shortening = FALSE
	return COMPONENT_NO_STUN

/// Кто бьёт или хватает еретика голой рукой, рискует заразиться касанием.
/datum/eldritch_knowledge/plague_flesh/proc/on_flesh_touched(mob/living/source, mob/living/carbon/human/toucher)
	SIGNAL_HANDLER
	if(!ishuman(toucher) || toucher == source || toucher.a_intent == INTENT_HELP || toucher.gloves)
		return
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_flesh_owner(source)
	if(!plague || plague.infection_block_reason(toucher))
		return
	toucher.ContactContractDisease(plague.strain, BODY_ZONE_L_ARM)

/// Знание Мора еретика, чья кровь заразна по Гнилой плоти, или null.
/proc/heretic_plague_flesh_owner(mob/living/bleeder)
	RETURN_TYPE(/datum/eldritch_knowledge/base_plague)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(bleeder)
	var/datum/eldritch_knowledge/plague_flesh/flesh = heretic?.get_knowledge(/datum/eldritch_knowledge/plague_flesh)
	if(QDELETED(flesh) || flesh.flesh_body != bleeder || heretic.role_removed)
		return null
	var/datum/eldritch_knowledge/base_plague/plague = heretic.get_knowledge(/datum/eldritch_knowledge/base_plague)
	if(QDELETED(plague) || plague.plague_body != bleeder)
		return null
	plague.ensure_strain()
	return plague

/// Кровь, рвота и брызги еретика с Гнилой плотью несут его штамм, хотя сам он не болеет.
/mob/living/carbon/human/get_static_viruses()
	. = ..()
	var/datum/eldritch_knowledge/base_plague/plague = heretic_plague_flesh_owner(src)
	if(!plague)
		return
	if(!.)
		. = list()
	. += plague.strain.Copy()

/// Гнилая плоть: труп носителя, умершего со штаммом, становится рассадником; у каждого штамма свой.
/datum/eldritch_knowledge/base_plague/proc/on_host_died(mob/living/carbon/human/host, datum/disease/heretic_plague/sick)
	if(!ishuman(host) || !knows(/datum/eldritch_knowledge/plague_flesh))
		return
	for(var/datum/component/heretic_plague_corpse/corpse in host.GetComponents(/datum/component/heretic_plague_corpse))
		if(corpse.strain_serial == strain?.strain_serial)
			return
	host.AddComponent(/datum/component/heretic_plague_corpse, src)

/datum/eldritch_knowledge/base_plague
	COOLDOWN_DECLARE(corpse_report_gap)

/// Биомонитор сообщает медбею отсек трупа, заразившего живого: без имён, не чаще раза в HERETIC_PLAGUE_CORPSE_REPORT_GAP.
/datum/eldritch_knowledge/base_plague/proc/report_corpse(turf/place)
	if(!place || !is_station_level(place.z) || !COOLDOWN_FINISHED(src, corpse_report_gap) || !heretic_plague_medical_ears())
		return FALSE
	var/area_name = get_area_name(place, TRUE)
	if(!paperwork_radio("Биомонитор: в отсеке «[area_name]» от тела умершего заражаются живые. Тело - в мешок, морг или огонь.", RADIO_CHANNEL_MEDICAL))
		return FALSE
	COOLDOWN_START(src, corpse_report_gap, HERETIC_PLAGUE_CORPSE_REPORT_GAP)
	log_game("Биомонитор сообщает медбею о трупе-рассаднике штамма мора [strain?.strain_serial] в [AREACOORD(place)].")
	return TRUE

/// Труп носителя через HERETIC_PLAGUE_CORPSE_DELAY вздувается и раз в HERETIC_PLAGUE_CORPSE_PULSE заражает живых рядом, пока его не сожгут, не освятят, не отмоют или он не догниёт.
/datum/component/heretic_plague_corpse
	dupe_mode = COMPONENT_DUPE_ALLOWED
	var/datum/weakref/plague_ref
	var/strain_serial
	var/bloated = FALSE
	/// Вздутый труп хоть раз выпустил мор наружу: мешок и морг держат его взаперти.
	var/released = FALSE
	var/reported = FALSE
	var/rotten_at = 0
	var/pulse_timer
	var/turf/watched_floor

/datum/component/heretic_plague_corpse/Initialize(datum/eldritch_knowledge/base_plague/plague)
	if(!ishuman(parent) || QDELETED(plague) || !plague.strain)
		return COMPONENT_INCOMPATIBLE
	plague_ref = WEAKREF(plague)
	strain_serial = plague.strain.strain_serial
	pulse_timer = addtimer(CALLBACK(src, PROC_REF(bloat)), HERETIC_PLAGUE_CORPSE_DELAY, TIMER_STOPPABLE)

/datum/component/heretic_plague_corpse/RegisterWithParent()
	RegisterSignal(parent, COMSIG_LIVING_REVIVE, PROC_REF(on_revived))
	RegisterSignal(parent, COMSIG_LIVING_IGNITED, PROC_REF(on_ignited))
	RegisterSignal(parent, COMSIG_ATOM_EXPOSE_REAGENTS, PROC_REF(on_exposed))
	RegisterSignal(parent, COMSIG_COMPONENT_CLEAN_ACT, PROC_REF(on_cleaned))
	RegisterSignal(parent, COMSIG_PARENT_ATTACKBY, PROC_REF(on_attackby))
	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(watch_floor))
	RegisterSignal(parent, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(on_overlays))
	RegisterSignal(parent, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))
	watch_floor()

/datum/component/heretic_plague_corpse/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_LIVING_REVIVE, COMSIG_LIVING_IGNITED, COMSIG_ATOM_EXPOSE_REAGENTS, COMSIG_COMPONENT_CLEAN_ACT, COMSIG_PARENT_ATTACKBY, COMSIG_MOVABLE_MOVED, COMSIG_ATOM_UPDATE_OVERLAYS, COMSIG_PARENT_EXAMINE))
	if(watched_floor)
		UnregisterSignal(watched_floor, list(COMSIG_COMPONENT_CLEAN_ACT, COMSIG_TURF_CHANGE))
		watched_floor = null
	var/atom/body = parent
	if(bloated && !QDELETED(body))
		body.update_icon()

/datum/component/heretic_plague_corpse/Destroy()
	deltimer(pulse_timer)
	pulse_timer = null
	return ..()

/datum/component/heretic_plague_corpse/proc/plague()
	RETURN_TYPE(/datum/eldritch_knowledge/base_plague)
	var/datum/eldritch_knowledge/base_plague/plague = plague_ref?.resolve()
	return QDELETED(plague) ? null : plague

/// Почему труп больше не рассадник, или null.
/datum/component/heretic_plague_corpse/proc/spent_reason()
	var/mob/living/carbon/human/body = parent
	var/datum/eldritch_knowledge/base_plague/plague = plague()
	if(body.stat != DEAD)
		return "ожил"
	if(plague?.strain?.strain_serial != strain_serial || !heretic_plague_of_serial(body, strain_serial) || !plague.knows(/datum/eldritch_knowledge/plague_flesh))
		return "мор ушёл"
	if(body.on_fire || HAS_TRAIT(body, TRAIT_HUSK))
		return "выжжен"
	if(!(body.mob_biotypes & MOB_ORGANIC) || (bloated && world.time >= rotten_at))
		return "догнил"
	return null

/// Как у штатного гниения: в мешке, ящике морга или другом ящике, с бальзамом в крови или промёрзший труп мор не выпускает.
/datum/component/heretic_plague_corpse/proc/contained()
	var/mob/living/carbon/human/body = parent
	return !isturf(body.loc) || body.reagents?.has_reagent(/datum/reagent/toxin/formaldehyde, 1) || body.reagents?.has_reagent(/datum/reagent/preservahyde, 1) || body.bodytemperature <= T0C - 10

/datum/component/heretic_plague_corpse/proc/bloat()
	pulse_timer = null
	if(spent_reason())
		qdel(src)
		return
	bloated = TRUE
	rotten_at = world.time + HERETIC_PLAGUE_CORPSE_LIFETIME
	var/mob/living/carbon/human/body = parent
	body.update_icon()
	if(contained())
		var/turf/place = get_turf(body)
		log_game("Труп [key_name(body)] вздулся рассадником штамма мора [strain_serial], но заперт в [AREACOORD(place)].")
		tell_heretic("Труп носителя вздулся, но мешок, морг, бальзам или холод держат мор внутри - [place ? get_area_name(place, TRUE) : "неизвестно где"].")
	pulse()

/datum/component/heretic_plague_corpse/proc/tell_heretic(message)
	var/mob/living/heretic_body = plague()?.plague_body
	if(heretic_body && heretic_body.stat != DEAD)
		to_chat(heretic_body, span_notice(message))

/datum/component/heretic_plague_corpse/proc/pulse()
	pulse_timer = null
	if(spent_reason())
		qdel(src)
		return
	if(!contained())
		if(!released)
			released = TRUE
			var/turf/place = get_turf(parent)
			log_game("Труп [key_name(parent)] выпускает мор штамма [strain_serial] в [AREACOORD(place)].")
			tell_heretic("Труп носителя вздулся и сам разносит мор - [place ? get_area_name(place, TRUE) : "неизвестно где"].")
		if(emit() && !reported)
			reported = plague().report_corpse(get_turf(parent))
	pulse_timer = addtimer(CALLBACK(src, PROC_REF(pulse)), HERETIC_PLAGUE_CORPSE_PULSE, TIMER_STOPPABLE)

/// Мор из трупа заражает живых в соседних клетках на стадии 1; возвращает, скольких.
/datum/component/heretic_plague_corpse/proc/emit()
	var/mob/living/carbon/human/body = parent
	var/datum/eldritch_knowledge/base_plague/plague = plague()
	var/datum/disease/heretic_plague/strain = plague.ensure_strain()
	var/turf/center = body.loc
	new /obj/effect/temp_visual/heretic_plague/cough(center)
	. = 0
	for(var/turf/open/spot in range(1, center))
		if(!disease_air_spread_walk(center, spot))
			continue
		for(var/mob/living/carbon/human/neighbor as anything in heretic_plague_breathers_on(spot))
			if(neighbor != body && neighbor.stat != DEAD && !plague.infection_block_reason(neighbor) && heretic_plague_breathe_in(neighbor, strain))
				.++

/datum/component/heretic_plague_corpse/proc/spend(what, mob/cleaner)
	var/mob/living/body = parent
	if(bloated)
		body.visible_message(span_notice("[what] - и вздутый труп [body] опадает, мухи разлетаются."))
	log_game("Рассадник штамма мора [strain_serial] на трупе [key_name(body)] погашен: [what][cleaner ? ", [key_name(cleaner)]" : ""] в [AREACOORD(body)].")
	qdel(src)

/datum/component/heretic_plague_corpse/proc/on_revived(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/component/heretic_plague_corpse/proc/on_ignited(datum/source)
	SIGNAL_HANDLER
	spend("Огонь выжигает гной")

/datum/component/heretic_plague_corpse/proc/on_exposed(atom/source, list/reagents, datum/reagents/holder, method, volume_modifier, show_message, from_gas)
	SIGNAL_HANDLER
	if(from_gas || (method != TOUCH && method != VAPOR))
		return
	for(var/datum/reagent/reagent as anything in reagents)
		if(istype(reagent, /datum/reagent/water/holywater))
			spend("Святая вода шипит на язвах", ismob(usr) ? usr : null)
			return
		if(istype(reagent, /datum/reagent/space_cleaner))
			spend("Чистящая химия смывает гной", ismob(usr) ? usr : null)
			return

/// Мыло, швабра, душ и уборщик моют тело или пол под ним.
/datum/component/heretic_plague_corpse/proc/on_cleaned(datum/source, strength)
	SIGNAL_HANDLER
	spend("Вода и мыло смывают гной", ismob(usr) ? usr : null)

/datum/component/heretic_plague_corpse/proc/on_attackby(datum/source, obj/item/item, mob/living/user, params)
	SIGNAL_HANDLER
	if(istype(item, /obj/item/nullrod))
		spend("Нулевой жезл гасит мор", user)
		return COMPONENT_NO_AFTERATTACK
	if(istype(item, /obj/item/storage/book/bible))
		spend("Молитва над телом гасит мор", user)
		return COMPONENT_NO_AFTERATTACK
	return NONE

/datum/component/heretic_plague_corpse/proc/watch_floor(datum/source)
	SIGNAL_HANDLER
	if(watched_floor)
		UnregisterSignal(watched_floor, list(COMSIG_COMPONENT_CLEAN_ACT, COMSIG_TURF_CHANGE))
	var/atom/movable/body = parent
	watched_floor = isturf(body.loc) ? body.loc : null
	if(watched_floor)
		RegisterSignal(watched_floor, COMSIG_COMPONENT_CLEAN_ACT, PROC_REF(on_cleaned))
		RegisterSignal(watched_floor, COMSIG_TURF_CHANGE, PROC_REF(on_floor_changed))

/// ChangeTurf стирает подписки старого пола: подписываемся на новый, когда он встанет.
/datum/component/heretic_plague_corpse/proc/on_floor_changed(turf/source)
	SIGNAL_HANDLER
	addtimer(CALLBACK(src, PROC_REF(watch_floor)), 0)

/datum/component/heretic_plague_corpse/proc/on_overlays(atom/source, list/overlays)
	SIGNAL_HANDLER
	var/static/mutable_appearance/flies
	if(!bloated)
		return
	if(!flies)
		flies = mutable_appearance(HERETIC_PLAGUE_FX_ICON, "host_flies", ABOVE_MOB_LAYER)
	overlays += flies

/datum/component/heretic_plague_corpse/proc/on_examine(atom/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(bloated)
		examine_list += span_warning("Тело вздулось и сочится гноем, над ним вьются мухи: от него тянет мором.")

/obj/effect/proc_holder/spell/pointed/heretic_plague/miasma
	aim_assist_turf = TRUE
	self_castable = TRUE

/obj/effect/proc_holder/spell/pointed/heretic_plague/miasma/can_target(atom/target, mob/user, silent)
	var/datum/eldritch_knowledge/base_plague/plague = plague_of(user)
	var/reason = plague ? plague.miasma_block_reason(user, target) : "Способность недоступна вашему пути или текущему телу."
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/pointed/heretic_plague/miasma/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/base_plague/plague = plague_of(user)
	var/atom/target = length(targets) ? targets[1] : null
	if(!plague?.cast_miasma(user, target))
		heretic_revert_cast(user, plague?.miasma_block_reason(user, target))

/datum/eldritch_knowledge/base_plague/proc/miasma_block_reason(mob/living/user, atom/target)
	if(!can_use(user))
		return "Способность недоступна вашему пути или текущему телу."
	var/turf/place = get_turf(target)
	if(!isopenturf(place))
		return "Укажите открытую клетку."
	if(place.z != user.z || get_dist(user, place) > HERETIC_PLAGUE_MIASMA_RANGE)
		return "Поветрие ложится не дальше [HERETIC_PLAGUE_MIASMA_RANGE] клеток."
	if(!(place in heretic_field_view(HERETIC_PLAGUE_MIASMA_RANGE, user)))
		return "Клетку надо видеть: стены и закрытые двери заслоняют её."
	if(combat_resource < HERETIC_PLAGUE_MIASMA_COST)
		return "Нужно [HERETIC_PLAGUE_MIASMA_COST] Миазмы, сейчас [combat_resource]."
	return null

/// Моровое поветрие: секунду вздувается пузырь, затем облако.
/datum/eldritch_knowledge/base_plague/proc/cast_miasma(mob/living/user, atom/target)
	if(miasma_block_reason(user, target) || !spend_combat_resource(HERETIC_PLAGUE_MIASMA_COST))
		return FALSE
	ensure_strain()
	var/turf/place = get_turf(target)
	new /obj/effect/temp_visual/heretic_plague/miasma_swell(place)
	heretic_plague_sound(place, "miasma_swell", 50, TRUE)
	addtimer(CALLBACK(src, PROC_REF(miasma_burst), WEAKREF(user), place), HERETIC_PLAGUE_MIASMA_TELEGRAPH)
	place.visible_message(span_danger("Над полом вздувается мутный зелёный пузырь."))
	to_chat(user, span_notice("Вы зовёте моровое поветрие."))
	log_combat(user, user, "зовёт Моровое поветрие в [AREACOORD(place)]")
	lesson_event("miasma_cast", place)
	return TRUE

/datum/eldritch_knowledge/base_plague/proc/miasma_burst(datum/weakref/user_ref, turf/place)
	RETURN_TYPE(/obj/effect/heretic_plague_miasma)
	if(QDELETED(src) || !place)
		return null
	var/obj/effect/heretic_plague_miasma/cloud = new(place, src, user_ref?.resolve())
	if(!QDELETED(cloud))
		cloud.strike()
	return cloud

/obj/effect/temp_visual/heretic_plague/miasma_swell
	icon_state = "miasma_swell"
	duration = HERETIC_PLAGUE_MIASMA_TELEGRAPH
	layer = BELOW_MOB_LAYER

/// Облако Поветрия: один контроллер держит клетки и пульсы и удаляет всё разом.
/obj/effect/heretic_plague_miasma
	name = "miasma"
	anchored = TRUE
	density = FALSE
	invisibility = INVISIBILITY_ABSTRACT
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/datum/weakref/plague_ref
	var/datum/weakref/user_ref
	/// Клетка -> её дымка.
	var/list/turf/cells = list()
	var/pulses_left = 0
	var/timer_id

/obj/effect/heretic_plague_miasma/Initialize(mapload, datum/eldritch_knowledge/base_plague/plague, mob/living/user)
	. = ..()
	plague_ref = WEAKREF(plague)
	user_ref = WEAKREF(user)
	var/turf/center = get_turf(src)
	for(var/turf/open/spot in heretic_field_view(HERETIC_PLAGUE_MIASMA_RADIUS, center))
		if(!disease_air_spread_walk(center, spot))
			continue
		cells[spot] = new /obj/effect/heretic_plague_miasma_cell(spot)
		RegisterSignal(spot, COMSIG_ATOM_EXPOSE_REAGENTS, PROC_REF(on_cell_exposed))
		RegisterSignal(spot, COMSIG_ATOM_ENTERED, PROC_REF(on_cell_entered))
	pulses_left = round(HERETIC_PLAGUE_MIASMA_TIME / HERETIC_PLAGUE_MIASMA_PULSE)
	heretic_plague_sound(center, "miasma_burst", 60, TRUE, 2)
	var/reason = douse_reason()
	if(reason)
		announce_douse(reason)
		return INITIALIZE_HINT_QDEL
	timer_id = addtimer(CALLBACK(src, PROC_REF(pulse)), HERETIC_PLAGUE_MIASMA_PULSE, TIMER_STOPPABLE)

/obj/effect/heretic_plague_miasma/Destroy()
	deltimer(timer_id)
	for(var/turf/spot as anything in cells)
		UnregisterSignal(spot, list(COMSIG_ATOM_EXPOSE_REAGENTS, COMSIG_ATOM_ENTERED))
		qdel(cells[spot])
	cells.Cut()
	return ..()

/obj/effect/heretic_plague_miasma/proc/plague()
	RETURN_TYPE(/datum/eldritch_knowledge/base_plague)
	var/datum/eldritch_knowledge/base_plague/plague = plague_ref?.resolve()
	return QDELETED(plague) ? null : plague

/obj/effect/heretic_plague_miasma/proc/affects(mob/living/carbon/human/victim, mob/living/user)
	if(victim == user || victim.stat == DEAD)
		return FALSE
	if(user)
		return heretic_can_affect(user, victim, chargecost = 0, notify = FALSE)
	return !IS_HERETIC(victim) && !IS_HERETIC_MONSTER(victim)

/// Здорового в облаке берегут включённый баллон, отсутствие дыхания, противогаз, стерильная маска или биокапюшон.
/proc/heretic_plague_air_guarded(mob/living/carbon/human/victim)
	return victim.internal || HAS_TRAIT(victim, TRAIT_NOBREATH) || !victim.CanSpreadAirborneDisease()

/obj/effect/heretic_plague_miasma/proc/victims()
	. = list()
	for(var/turf/spot as anything in cells)
		. += heretic_plague_breathers_on(spot)

/// Мехи в облаке забивают фильтры, пока стоят в нём, и ещё HERETIC_PLAGUE_MECH_CLOG_LINGER после.
/obj/effect/heretic_plague_miasma/proc/clog_mechs()
	var/mob/living/user = user_ref?.resolve()
	for(var/turf/spot as anything in cells)
		for(var/obj/vehicle/sealed/mecha/mech in spot)
			heretic_plague_clog_mech(mech, user)

/obj/effect/heretic_plague_miasma/proc/on_cell_entered(turf/source, atom/movable/arrived)
	SIGNAL_HANDLER
	if(istype(arrived, /obj/vehicle/sealed/mecha))
		heretic_plague_clog_mech(arrived, user_ref?.resolve())

/// Миг удара: носителя рвёт по стадии мимо порога болезни, здоровый травится и вдыхает мор.
/obj/effect/heretic_plague_miasma/proc/strike()
	var/datum/eldritch_knowledge/base_plague/plague = plague()
	var/mob/living/user = user_ref?.resolve()
	if(!plague)
		return
	clog_mechs()
	for(var/mob/living/carbon/human/victim as anything in victims())
		if(!affects(victim, user))
			continue
		var/datum/disease/heretic_plague/sick = plague.strain_of(victim)
		if(sick)
			victim.apply_damage(HERETIC_PLAGUE_MIASMA_BASE_DAMAGE + HERETIC_PLAGUE_MIASMA_STAGE_DAMAGE * sick.stage, BRUTE, BODY_ZONE_CHEST)
			victim.visible_message(span_danger("Язвы [victim] лопаются в зелёном облаке!"), span_userdanger("Мор внутри вас отзывается на облако - язвы рвутся разом!"))
		else
			var/guarded = heretic_plague_air_guarded(victim)
			if(!guarded)
				heretic_plague_poison(victim, HERETIC_PLAGUE_MIASMA_CLEAN_TOX)
			var/infected = !plague.infection_block_reason(victim) && heretic_plague_breathe_in(victim, plague.strain)
			if(!guarded)
				to_chat(victim, span_userdanger("Густая гнилая взвесь лезет в горло."))
			else if(infected)
				to_chat(victim, span_userdanger("Зелёная взвесь липнет к маске, и сквозь неё всё же тянет гнилью - в горле запершило."))
			else
				to_chat(victim, span_warning("Зелёная взвесь липнет к маске, но в горло не лезет."))
		if(user)
			log_combat(user, victim, "накрывает Моровым поветрием", addition = sick ? "носитель, стадия [sick.stage]" : "не носитель")

/obj/effect/heretic_plague_miasma/proc/pulse()
	deltimer(timer_id)
	timer_id = null
	var/reason = douse_reason()
	if(reason)
		dissipate(reason)
		return
	var/datum/eldritch_knowledge/base_plague/plague = plague()
	var/mob/living/user = user_ref?.resolve()
	if(!plague)
		qdel(src)
		return
	clog_mechs()
	for(var/mob/living/carbon/human/victim as anything in victims())
		if(victim == user)
			if(victim.stat != DEAD)
				var/healed = heretic_heal_damage(victim, HERETIC_PLAGUE_MIASMA_HEAL, 0)
				if(healed < HERETIC_PLAGUE_MIASMA_HEAL)
					heretic_heal_damage(victim, 0, HERETIC_PLAGUE_MIASMA_HEAL - healed)
			continue
		if(!affects(victim, user))
			continue
		var/datum/disease/heretic_plague/sick = plague.strain_of(victim)
		if(!sick && heretic_plague_air_guarded(victim))
			continue
		victim.adjustStaminaLoss(HERETIC_PLAGUE_MIASMA_STAMINA)
		if(!sick)
			victim.emote("cough")
			continue
		if(prob(HERETIC_PLAGUE_MIASMA_RAISE_CHANCE))
			sick.raise_stage(1)
		sick.fit(HERETIC_PLAGUE_FIT_COUGH)
	if(QDELETED(src))
		return
	if(--pulses_left <= 0)
		qdel(src)
		return
	timer_id = addtimer(CALLBACK(src, PROC_REF(pulse)), HERETIC_PLAGUE_MIASMA_PULSE, TIMER_STOPPABLE)

/// Чем облако гасят: огонь, пена или горящий человек в нём.
/obj/effect/heretic_plague_miasma/proc/douse_reason()
	for(var/turf/spot as anything in cells)
		if(locate(/obj/effect/hotspot) in spot)
			return "огонь"
		if(locate(/obj/effect/particle_effect/foam) in spot)
			return "пена"
		for(var/mob/living/burning in spot)
			if(burning.on_fire)
				return "огонь"
	return null

/obj/effect/heretic_plague_miasma/proc/on_cell_exposed(turf/source, list/reagents, datum/reagents/holder, method, volume_modifier, show_message, from_gas)
	SIGNAL_HANDLER
	for(var/datum/reagent/reagent as anything in reagents)
		if(istype(reagent, /datum/reagent/space_cleaner))
			dissipate("чистящая химия")
			return

/obj/effect/heretic_plague_miasma/proc/dissipate(what)
	if(QDELETED(src))
		return
	announce_douse(what)
	qdel(src)

/obj/effect/heretic_plague_miasma/proc/announce_douse(what)
	var/turf/center = get_turf(src)
	center?.visible_message(span_notice("Зелёное облако шипит и опадает: [what] выжигает мор из воздуха."))
	heretic_plague_sound(center, "sterilize", 50, TRUE)
	var/mob/living/user = user_ref?.resolve()
	if(user)
		to_chat(user, span_warning("Поветрие погашено: [what] выжигает мор из воздуха."))

/obj/effect/heretic_plague_miasma_cell
	name = "miasma"
	desc = "Густая зеленоватая взвесь, пахнет гнилью."
	icon = HERETIC_PLAGUE_FX_ICON
	icon_state = "miasma_cloud"
	anchored = TRUE
	density = FALSE
	layer = ABOVE_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/// Кабина меха дышит воздухом отсека, если она открыта или без воздуха из баллона меха.
/proc/heretic_plague_open_cabin(obj/vehicle/sealed/mecha/mech)
	return !(mech.mecha_flags & IS_ENCLOSED) || !mech.use_internal_tank

/// Люди на клетке и пилоты мехов с открытой кабиной: зараза по воздуху берёт их как пеших.
/proc/heretic_plague_breathers_on(turf/spot)
	. = list()
	for(var/mob/living/carbon/human/walker in spot)
		. += walker
	for(var/obj/vehicle/sealed/mecha/mech in spot)
		if(!heretic_plague_open_cabin(mech))
			continue
		for(var/mob/living/carbon/human/pilot in mech.occupants)
			if(pilot.loc == mech)
				. += pilot

/// Мор забивает фильтры меха с экипажем, если за рычагами не сам еретик; duration - сколько держится засор без нового облака.
/proc/heretic_plague_clog_mech(obj/vehicle/sealed/mecha/mech, mob/living/user, duration = HERETIC_PLAGUE_MECH_CLOG_LINGER)
	if(QDELETED(mech) || !length(mech.occupants) || (user && (user in mech.occupants)))
		return FALSE
	mech.AddComponent(/datum/component/heretic_plague_clog, duration)
	return TRUE

/// Засор фильтров: шаг меха, перезарядка оборудования и удары манипуляторами в HERETIC_PLAGUE_MECH_CLOG_MULT раза дольше.
/datum/component/heretic_plague_clog
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS
	var/clogged_until = 0
	var/expire_timer
	/// Когда засорённый мех пустил оборудование: по концу его перезарядки засор добавляет столько же, но не больше самой долгой перезарядки оборудования.
	var/fired_at
	var/equipment_ready_at = 0
	var/melee_at
	var/melee_ready_at = 0
	COOLDOWN_DECLARE(warn_gap)

/datum/component/heretic_plague_clog/Initialize(duration = HERETIC_PLAGUE_MECH_CLOG_LINGER)
	if(!istype(parent, /obj/vehicle/sealed/mecha))
		return COMPONENT_INCOMPATIBLE
	var/obj/vehicle/sealed/mecha/mech = parent
	var/air_hint = ""
	if(!(mech.mecha_flags & IS_ENCLOSED))
		air_hint = " Кабина открыта: вы дышите облаком."
	else if(!mech.use_internal_tank)
		air_hint = " Включите воздух меха, иначе дышите облаком."
	to_chat(mech.occupants, span_userdanger("Фильтры меха забивает гнилая взвесь и мухи: ход, оборудование и манипуляторы вдвое медленнее![air_hint]"))
	refresh(duration)

/datum/component/heretic_plague_clog/InheritComponent(datum/component/new_component, i_am_original, duration = HERETIC_PLAGUE_MECH_CLOG_LINGER)
	refresh(duration)

/datum/component/heretic_plague_clog/RegisterWithParent()
	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(parent, COMSIG_MECHA_EQUIPMENT_CLICK, PROC_REF(on_equipment_click))
	RegisterSignal(parent, COMSIG_CD_STOP(COOLDOWN_MECHA_EQUIPMENT), PROC_REF(on_equipment_ready))
	RegisterSignal(parent, COMSIG_MECHA_MELEE_CLICK, PROC_REF(on_melee_click))
	RegisterSignal(parent, COMSIG_CD_STOP(COOLDOWN_MECHA_MELEE_ATTACK), PROC_REF(on_melee_ready))
	RegisterSignal(parent, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))

/datum/component/heretic_plague_clog/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_MOVABLE_MOVED, COMSIG_MECHA_EQUIPMENT_CLICK, COMSIG_CD_STOP(COOLDOWN_MECHA_EQUIPMENT), COMSIG_MECHA_MELEE_CLICK, COMSIG_CD_STOP(COOLDOWN_MECHA_MELEE_ATTACK), COMSIG_PARENT_EXAMINE))

/datum/component/heretic_plague_clog/Destroy()
	deltimer(expire_timer)
	expire_timer = null
	return ..()

/datum/component/heretic_plague_clog/proc/refresh(duration)
	if(world.time + duration <= clogged_until)
		return
	clogged_until = world.time + duration
	deltimer(expire_timer)
	expire_timer = addtimer(CALLBACK(src, PROC_REF(expire)), duration, TIMER_STOPPABLE)

/datum/component/heretic_plague_clog/proc/expire()
	expire_timer = null
	var/obj/vehicle/sealed/mecha/mech = parent
	to_chat(mech.occupants, span_notice("Фильтры меха прочистились: ход, оборудование и манипуляторы снова в норме."))
	qdel(src)

/// Шаг меха уже взял штатную перезарядку хода: засор растягивает её и скольжение спрайта.
/datum/component/heretic_plague_clog/proc/on_moved(obj/vehicle/sealed/mecha/source, atom/old_loc, direction, forced)
	SIGNAL_HANDLER
	if(forced || COOLDOWN_FINISHED(source, cooldown_vehicle_move))
		return
	var/step_cost = movement_quantize_delay(source.movedelay, world.tick_lag) * HERETIC_PLAGUE_MECH_CLOG_MULT
	COOLDOWN_START(source, cooldown_vehicle_move, step_cost)
	source.set_glide_size(DELAY_TO_GLIDE_SIZE(step_cost))

/datum/component/heretic_plague_clog/proc/refuse(mob/user, ready_at, what)
	if(COOLDOWN_FINISHED(src, warn_gap))
		COOLDOWN_START(src, warn_gap, 1 SECONDS)
		to_chat(user, span_warning("Фильтры забиты мором: [what] ещё [DisplayTimeText(ready_at - world.time)]."))

/datum/component/heretic_plague_clog/proc/on_equipment_click(obj/vehicle/sealed/mecha/source, mob/living/user, atom/target)
	SIGNAL_HANDLER
	if(world.time < equipment_ready_at)
		refuse(user, equipment_ready_at, "оборудование перезаряжается")
		return COMPONENT_CANCEL_EQUIPMENT_CLICK
	if(!TIMER_COOLDOWN_CHECK(source, COOLDOWN_MECHA_EQUIPMENT))
		fired_at = world.time
	return NONE

/// Бур берёт перезарядку только после бурения: добавка не длиннее самой долгой перезарядки оборудования меха.
/datum/component/heretic_plague_clog/proc/on_equipment_ready(obj/vehicle/sealed/mecha/source)
	SIGNAL_HANDLER
	if(isnull(fired_at))
		return
	var/longest = 0
	for(var/obj/item/mecha_parts/mecha_equipment/gear as anything in source.equipment)
		longest = max(longest, gear.equip_cooldown)
	equipment_ready_at = world.time + min(world.time - fired_at, longest) * (HERETIC_PLAGUE_MECH_CLOG_MULT - 1)
	fired_at = null

/datum/component/heretic_plague_clog/proc/on_melee_click(obj/vehicle/sealed/mecha/source, mob/living/user, atom/target, on_cooldown, adjacent)
	SIGNAL_HANDLER
	if(adjacent && world.time < melee_ready_at)
		refuse(user, melee_ready_at, "манипуляторы замахиваются")
		return COMPONENT_CANCEL_MELEE_CLICK
	if(!on_cooldown && adjacent)
		melee_at = world.time
	return NONE

/datum/component/heretic_plague_clog/proc/on_melee_ready(obj/vehicle/sealed/mecha/source)
	SIGNAL_HANDLER
	if(isnull(melee_at))
		return
	melee_ready_at = world.time + min(world.time - melee_at, source.melee_cooldown) * (HERETIC_PLAGUE_MECH_CLOG_MULT - 1)
	melee_at = null

/datum/component/heretic_plague_clog/proc/on_examine(atom/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_warning("Решётки фильтров забиты жирными мухами и зелёной слизью, мех двигается рывками.")

#undef HERETIC_PLAGUE_BEAK_REFRESH
#undef HERETIC_PLAGUE_BEAK_MOVE_REFRESH
#undef HERETIC_PLAGUE_BEACON_TIME
#undef HERETIC_PLAGUE_BEACON_ARROW_GAP
#undef HERETIC_PLAGUE_BEACON_ARROW_DRAWN
#undef HERETIC_PLAGUE_BEACON_ARROW_EDGE
