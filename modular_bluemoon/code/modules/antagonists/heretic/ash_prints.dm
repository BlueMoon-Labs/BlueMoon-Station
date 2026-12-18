#define HERETIC_ASH_PRINT_CLUE "Угли под отпечатком тлеют без всякого топлива. Тряпка, швабра или нулевой жезл их погасят."
#define HERETIC_ASH_PRINT_FLARE_RANGE 1
#define HERETIC_ASH_PRINT_FLARE_POWER 1
#define HERETIC_ASH_PRINT_FLARE_TIME (0.5 SECONDS)
#define HERETIC_ASH_PRINT_FLARE_VOLUME 25
#define HERETIC_ASH_POST_CLUE "В щели извещателя тлеет уголёк без всякого топлива. Мыло, нулевой жезл или разборка его погасят."

/datum/eldritch_knowledge/base_ash
	/// Тлеющие отпечатки и посты Дозора в извещателях, старые первыми.
	var/list/atom/ember_prints = list()
	/// Пост Дозора -> таймер, когда он угаснет.
	var/list/post_timers = list()
	/// Пост Дозора -> когда он снова может подать весть о прохожем.
	var/list/post_notices = list()
	/// Свой огонь засчитывается в дело и оставляет отпечаток один раз за раунд.
	var/own_flame_spent = FALSE
	COOLDOWN_DECLARE(print_harvest)

/datum/eldritch_knowledge/base_ash/Destroy()
	QDEL_LIST(shrouds)
	for(var/atom/print as anything in ember_prints.Copy())
		cool_print(print)
	return ..()

/datum/eldritch_knowledge/base_ash/proc/print_limit()
	return subpath_is(HERETIC_SUBPATH_ASH_POST) ? HERETIC_ASH_POST_PRINT_LIMIT : HERETIC_ASH_PRINT_LIMIT

/datum/eldritch_knowledge/base_ash/proc/print_lifetime()
	return subpath_is(HERETIC_SUBPATH_ASH_POST) ? HERETIC_ASH_POST_PRINT_LIFETIME : HERETIC_ASH_PRINT_LIFETIME

/// Отпечаток остывает, пост в извещателе гаснет.
/datum/eldritch_knowledge/base_ash/proc/cool_print(atom/print)
	ember_prints -= print
	if(istype(print, /obj/effect/decal/cleanable/heretic_trace/ash_print))
		var/obj/effect/decal/cleanable/heretic_trace/ash_print/ember = print
		ember.cool_down()
		return
	qdel(heretic_craft_on(print, HERETIC_ASH_POST_CRAFT))

/// Огонь у ног последним трогал сам еретик: свою зажигалку, свечу или спичку он принёс сам.
/datum/eldritch_knowledge/base_ash/proc/own_flame(mob/living/user, atom/target)
	return isitem(target) && user?.ckey && target.fingerprintslast == user.ckey

/// Погашенный огонь на полу идёт в дело и оставляет тлеющий отпечаток; свой огонь - только первый раз за раунд.
/datum/eldritch_knowledge/base_ash/proc/floor_flame_put_out(mob/living/user, turf/place, own)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(own && own_flame_spent)
		to_chat(user, span_notice("Свой огонь Мансус уже видел: для дела и отпечатков гасите огонь станции. Уголёк вы всё равно получаете."))
		return FALSE
	var/counted = heretic.advance_deed(heretic.deed_key_for(place), place)
	if(own)
		if(!counted)
			return FALSE
		own_flame_spent = TRUE
		to_chat(user, span_notice("Свой огонь засчитан один раз за раунд: дальше дело продвигает только огонь станции."))
	leave_print(place)
	return counted

/datum/eldritch_knowledge/base_ash/proc/leave_print(turf/place)
	if(!isopenturf(place) || isgroundlessturf(place))
		return null
	for(var/obj/effect/decal/cleanable/heretic_trace/trace in place)
		if(trace.type == /obj/effect/decal/cleanable/heretic_trace && trace.icon_state == "trace_ash")
			qdel(trace)
	var/obj/effect/decal/cleanable/heretic_trace/ash_print/print = locate() in place
	if(print?.smouldering && (print in ember_prints))
		print.rekindle(print_lifetime())
		return print
	if(print)
		qdel(print)
	print = new(place, src)
	return QDELETED(print) ? null : print

/datum/eldritch_knowledge/base_ash/proc/add_print(atom/print)
	ember_prints += print
	while(length(ember_prints) > print_limit())
		cool_print(ember_prints[1])
	notify_resource_changed()

/datum/eldritch_knowledge/base_ash/on_craft_removed(atom/crafted, craft_id)
	if(craft_id == HERETIC_ASH_POST_CRAFT)
		drop_post(crafted)
		return
	if(craft_id != HERETIC_ASH_PRINT_CRAFT)
		return
	ember_prints -= crafted
	var/obj/effect/decal/cleanable/heretic_trace/ash_print/print = crafted
	if(!QDELETED(print) && print.smouldering)
		qdel(print)
	notify_resource_changed()

/datum/eldritch_knowledge/base_ash/combat_resource_state()
	return length(ember_prints) ? "Тлеющих отпечатков: [length(ember_prints)] из [print_limit()]." : ""

/datum/eldritch_knowledge/base_ash/pocket_exits(mob/living/user)
	for(var/atom/print as anything in ember_prints)
		if(!.)
			. = list()
		heretic_add_pocket_exit(., "[(print in post_timers) ? "Пост" : "Угли"] - [get_area_name(print, TRUE)]", heretic_pocket_landing(get_turf(print)))

/// Еретик на своём тлеющем отпечатке раздувает угли быстрее, чем хваткой.
/datum/eldritch_knowledge/base_ash/on_life(mob/user)
	watch_posts(user)
	if(combat_resource >= combat_resource_max || !COOLDOWN_FINISHED(src, print_harvest) || !isturf(user?.loc))
		return
	var/obj/effect/decal/cleanable/heretic_trace/ash_print/print = locate() in user.loc
	if(print?.smouldering && (print in ember_prints))
		COOLDOWN_START(src, print_harvest, HERETIC_ASH_PRINT_HARVEST)
		gain_combat_resource()
		print.flare()
		return
	for(var/obj/machinery/firealarm/alarm as anything in post_timers)
		if(alarm.z != user.z || get_dist(alarm, user) > 1)
			continue
		COOLDOWN_START(src, print_harvest, HERETIC_ASH_PRINT_HARVEST)
		gain_combat_resource()
		heretic_vfx_flash(alarm, LIGHT_COLOR_FIRE, HERETIC_ASH_PRINT_FLARE_RANGE, HERETIC_ASH_PRINT_FLARE_POWER, HERETIC_ASH_PRINT_FLARE_TIME)
		playsound(alarm, HERETIC_ASH_PRINT_FLARE_SFX, HERETIC_ASH_PRINT_FLARE_VOLUME, TRUE, SILENCED_SOUND_EXTRARANGE)
		return

/// Дозор: Хватка зажигает в пожарном извещателе пост - выход из изнанки и весть о прохожих; повторная Хватка его раздувает.
/datum/eldritch_knowledge/base_ash/proc/light_post(mob/living/user, obj/machinery/firealarm/alarm)
	if(!isturf(alarm.loc))
		return FALSE
	if(alarm in post_timers)
		deltimer(post_timers[alarm])
		post_timers[alarm] = addtimer(CALLBACK(src, PROC_REF(post_burnt_out), WEAKREF(alarm)), print_lifetime(), TIMER_STOPPABLE)
		ember_prints -= alarm
		ember_prints += alarm
		to_chat(user, span_notice("Уголёк в извещателе разгорается заново: пост продержится ещё [DisplayTimeText(print_lifetime())]."))
		playsound(alarm, HERETIC_ASH_REKINDLE_SOUND, 40, TRUE, SILENCED_SOUND_EXTRARANGE)
		return TRUE
	if(alarm.GetComponent(/datum/component/heretic_craft))
		to_chat(user, span_warning("В этом извещателе уже тлеет чужое ремесло."))
		return FALSE
	var/mutable_appearance/ember = mutable_appearance('modular_bluemoon/icons/obj/heretic_ash_fx.dmi', "ember_print")
	ember.transform = matrix(0.4, 0, 0, 0, 0.4, 0)
	alarm.AddComponent(/datum/component/heretic_craft, src, HERETIC_ASH_POST_CRAFT, HERETIC_ASH_POST_CLUE, ember)
	if(!heretic_craft_on(alarm, HERETIC_ASH_POST_CRAFT))
		return FALSE
	post_timers[alarm] = addtimer(CALLBACK(src, PROC_REF(post_burnt_out), WEAKREF(alarm)), print_lifetime(), TIMER_STOPPABLE)
	post_notices[alarm] = 0
	RegisterSignal(alarm, COMSIG_COMPONENT_CLEAN_ACT, PROC_REF(on_post_cleaned))
	add_print(alarm)
	if(heretic_vfx_watched(alarm))
		heretic_vfx_burst(alarm, /particles/heretic_ascension/ash, HERETIC_VFX_BURST_TIME / 2)
	playsound(alarm, HERETIC_ASH_REKINDLE_SOUND, 40, TRUE, SILENCED_SOUND_EXTRARANGE)
	to_chat(user, span_notice("В извещателе затлел пост: выход из изнанки и весть о прохожих в [HERETIC_ASH_POST_RANGE] клетках на [DisplayTimeText(print_lifetime())]. Отпечатков и постов: [length(ember_prints)] из [print_limit()]."))
	log_game("[key_name(user)] зажигает пост Дозора в пожарном извещателе в [AREACOORD(alarm)].")
	return TRUE

/datum/eldritch_knowledge/base_ash/proc/post_burnt_out(datum/weakref/alarm_ref)
	var/atom/alarm = alarm_ref.resolve()
	if(alarm)
		cool_print(alarm)

/datum/eldritch_knowledge/base_ash/proc/on_post_cleaned(atom/source, strength)
	SIGNAL_HANDLER
	qdel(heretic_craft_on(source, HERETIC_ASH_POST_CRAFT))

/datum/eldritch_knowledge/base_ash/proc/drop_post(atom/alarm)
	ember_prints -= alarm
	deltimer(post_timers[alarm])
	post_timers -= alarm
	post_notices -= alarm
	UnregisterSignal(alarm, COMSIG_COMPONENT_CLEAN_ACT)
	notify_resource_changed()

/// Пост подаёт весть о живом чужаке рядом не чаще раза в HERETIC_ASH_POST_NOTICE_GAP.
/datum/eldritch_knowledge/base_ash/proc/watch_posts(mob/living/user)
	if(!length(post_timers) || !isliving(user) || user.stat == DEAD)
		return
	for(var/obj/machinery/firealarm/alarm as anything in post_timers)
		if(world.time < post_notices[alarm])
			continue
		for(var/mob/living/carbon/human/passerby in range(HERETIC_ASH_POST_RANGE, alarm))
			if(!passerby.mind || passerby.stat == DEAD || IS_HERETIC(passerby) || IS_HERETIC_MONSTER(passerby))
				continue
			post_notices[alarm] = world.time + HERETIC_ASH_POST_NOTICE_GAP
			to_chat(user, span_notice("Пост в извещателе вспыхивает: рядом [passerby.name] - [get_area_name(alarm, TRUE)]."))
			break

/obj/effect/decal/cleanable/heretic_trace/ash_print
	name = "smouldering handprint"
	desc = "На полу выжжен отпечаток ладони, в нём тлеют угли."
	icon = 'modular_bluemoon/icons/obj/heretic_ash_fx.dmi'
	icon_state = "ember_print"
	alpha = 255
	var/smouldering = FALSE
	var/cool_timer
	var/mutable_appearance/glow

/obj/effect/decal/cleanable/heretic_trace/ash_print/Initialize(mapload, datum/eldritch_knowledge/base_ash/ash)
	. = ..(mapload)
	if(. == INITIALIZE_HINT_QDEL)
		return
	if(!istype(ash))
		cool_down()
		return
	smouldering = TRUE
	glow = emissive_appearance(icon, "ember_print_glow", offset_spokesman = src)
	add_overlay(glow)
	ash.add_print(src)
	AddComponent(/datum/component/heretic_craft, ash, HERETIC_ASH_PRINT_CRAFT, HERETIC_ASH_PRINT_CLUE)
	cool_timer = addtimer(CALLBACK(src, PROC_REF(cool_down)), ash.print_lifetime(), TIMER_STOPPABLE)

/obj/effect/decal/cleanable/heretic_trace/ash_print/Destroy()
	deltimer(cool_timer)
	cool_timer = null
	return ..()

/obj/effect/decal/cleanable/heretic_trace/ash_print/proc/rekindle(lifetime = HERETIC_ASH_PRINT_LIFETIME)
	deltimer(cool_timer)
	cool_timer = addtimer(CALLBACK(src, PROC_REF(cool_down)), lifetime, TIMER_STOPPABLE)
	flare()

/// Угли гаснут: остаётся холодный выжженный след, уже не выход и не запас.
/obj/effect/decal/cleanable/heretic_trace/ash_print/proc/cool_down()
	smouldering = FALSE
	deltimer(cool_timer)
	cool_timer = null
	if(glow)
		cut_overlay(glow)
		glow = null
	icon_state = "ember_print_cold"
	name = "scorched handprint"
	desc = "На полу выжжен отпечаток ладони. Металл вокруг него давно остыл."
	qdel(GetComponent(/datum/component/heretic_craft))

/obj/effect/decal/cleanable/heretic_trace/ash_print/proc/flare()
	if(!smouldering)
		return
	heretic_vfx_flash(src, LIGHT_COLOR_FIRE, HERETIC_ASH_PRINT_FLARE_RANGE, HERETIC_ASH_PRINT_FLARE_POWER, HERETIC_ASH_PRINT_FLARE_TIME)
	if(heretic_vfx_watched(src))
		heretic_vfx_burst(src, /particles/heretic_ascension/ash, HERETIC_VFX_BURST_TIME / 2)
	playsound(src, HERETIC_ASH_PRINT_FLARE_SFX, HERETIC_ASH_PRINT_FLARE_VOLUME, TRUE, SILENCED_SOUND_EXTRARANGE)

#undef HERETIC_ASH_PRINT_CLUE
#undef HERETIC_ASH_PRINT_FLARE_RANGE
#undef HERETIC_ASH_PRINT_FLARE_POWER
#undef HERETIC_ASH_PRINT_FLARE_TIME
#undef HERETIC_ASH_PRINT_FLARE_VOLUME
#undef HERETIC_ASH_POST_CLUE
