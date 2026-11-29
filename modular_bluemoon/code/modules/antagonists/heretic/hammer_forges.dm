/// Кузни Молота по id в порядке радиального меню.
GLOBAL_LIST_INIT(heretic_hammer_forges, list(
	HERETIC_HAMMER_FORGE_BELLOWS = new /datum/heretic_hammer_forge/bellows,
	HERETIC_HAMMER_FORGE_TONGS = new /datum/heretic_hammer_forge/tongs,
	HERETIC_HAMMER_FORGE_BULWARK = new /datum/heretic_hammer_forge/bulwark,
))

/// Кузня Молота: выбирается один раз на шестой ступени и даёт свой приём.
/datum/heretic_hammer_forge
	var/id
	var/name
	/// Подпись варианта в радиальном меню выбора.
	var/choice_text
	var/choice_state
	var/spell_type
	var/chosen_text
	/// Звук выбора из набора Молота.
	var/choose_sound

/datum/heretic_hammer_forge/bellows
	id = HERETIC_HAMMER_FORGE_BELLOWS
	name = "Горн"
	choice_text = "Горн: Сокрушающий удар, Сотрясение и Раскол поджигают, огонь рядом копит Накал до половины запаса, а вас ранит вдвое слабее"
	choice_state = "hammer_forge_bellows"
	spell_type = /obj/effect/proc_holder/spell/self/heretic_hammer/bellows
	chosen_text = "Вы выбираете Горн. Сокрушающий удар, Сотрясение рядом с вами и Раскол поджигают задетых, огонь ранит вас вдвое слабее, а пока вы горите или стоите у огня, пламени, горящего живого или горячей наковальни вознесения, Накал растёт сам до половины запаса. Кнопка «Раздуть горн» осыпает соседей искрами."
	choose_sound = "heat"

/datum/heretic_hammer_forge/tongs
	id = HERETIC_HAMMER_FORGE_TONGS
	name = "Клещи"
	choice_text = "Клещи: цепь с рукояти подтягивает стрелка в 5 клетках к вам и держит секунду; мех - на 2 клетки"
	choice_state = "hammer_forge_tongs"
	spell_type = /obj/effect/proc_holder/spell/pointed/heretic_hammer/tongs
	chosen_text = "Вы выбираете Клещи. Цепь на рукояти Молота теперь достаёт того, кто держится поодаль: кнопка «Клещи» подтягивает цель к вам и на секунду держит, а мех тянет на две клетки."
	choose_sound = "chain"

/datum/heretic_hammer_forge/bulwark
	id = HERETIC_HAMMER_FORGE_BULWARK
	name = "Наковальня"
	choice_text = "Наковальня: в двух руках пули и лучи ранят ещё на 20% слабее (со стойкой 36%), урон выносливости - нет; Кованый заслон гасит пули спереди и даёт за них Накал"
	choice_state = "hammer_forge_bulwark"
	spell_type = /obj/effect/proc_holder/spell/self/heretic_hammer/bulwark
	chosen_text = "Вы выбираете Наковальню. Пока Молот в двух руках, пули и лучи ранят вас ещё на 20% слабее (со стойкой 36%), урон выносливости - нет, а кнопка «Кованый заслон» на 3 секунды поднимает Молот щитом: всё, что летит спереди, гаснет о боёк, выстрелы врагов дают Накал. Сбоку и сзади заслон не держит, удар или приём Молота его опускает."
	choose_sound = "mark_ring"

/datum/eldritch_knowledge/base_hammer
	var/forge
	/// Горн ослабил огонь по телу: снять со сменой тела.
	var/fire_guarded = FALSE
	COOLDOWN_DECLARE(forge_heat)

/datum/eldritch_knowledge/base_hammer/proc/forge_datum()
	RETURN_TYPE(/datum/heretic_hammer_forge)
	return forge ? GLOB.heretic_hammer_forges[forge] : null

/datum/eldritch_knowledge/base_hammer/proc/forge_block_reason(mob/living/user)
	if(!can_use(user, TRUE))
		return "Способность недоступна вашему пути или текущему телу."
	if(!knows(/datum/eldritch_knowledge/hammer_mark))
		return "Кузня открывается на шестой ступени пути, вместе со Звоном наковальни."
	var/datum/heretic_hammer_forge/chosen = forge_datum()
	if(chosen)
		return "Кузня «[chosen.name]» уже выбрана: сменить её можно только сбросом пути."
	return null

/datum/eldritch_knowledge/base_hammer/proc/open_forge_menu(mob/living/user)
	hammer_failure = forge_block_reason(user)
	if(hammer_failure)
		return FALSE
	var/list/choices = list()
	var/list/ids = list()
	for(var/forge_id in GLOB.heretic_hammer_forges)
		var/datum/heretic_hammer_forge/option = GLOB.heretic_hammer_forges[forge_id]
		choices[option.choice_text] = image(icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi', icon_state = option.choice_state)
		ids[option.choice_text] = forge_id
	var/choice = show_radial_menu(user, user, choices, tooltips = TRUE)
	var/datum/heretic_hammer_forge/picked = choice ? GLOB.heretic_hammer_forges[ids[choice]] : null
	if(!picked || tgui_alert(user, "Кузня «[picked.name]» выбирается один раз: сменить её можно только сбросом пути. Выбрать?", "Кузня Молота", list("Выбрать", "Подумать")) != "Выбрать")
		hammer_failure = "Кузня не выбрана: кнопка «Выбрать кузню» подождёт."
		return FALSE
	return choose_forge(user, picked.id)

/// Кузня выбирается один раз и держится до сброса пути.
/datum/eldritch_knowledge/base_hammer/proc/choose_forge(mob/living/user, forge_id)
	hammer_failure = forge_block_reason(user)
	if(hammer_failure)
		return FALSE
	var/datum/heretic_hammer_forge/chosen = GLOB.heretic_hammer_forges[forge_id]
	if(!chosen)
		hammer_failure = "Такой кузни нет."
		return FALSE
	forge = forge_id
	apply_forge_passives()
	var/datum/eldritch_knowledge/hammer_mark/mark = owner_heretic()?.get_knowledge(/datum/eldritch_knowledge/hammer_mark)
	mark?.refresh_forge_powers(user)
	heretic_hammer_sound(user, chosen.choose_sound, 55, TRUE)
	new /obj/effect/temp_visual/heretic_hammer/rage(get_turf(user))
	user.visible_message(span_warning("[user] бьёт молотом в пустоту, и где-то под полом отзывается кузня."), span_eldritch(chosen.chosen_text))
	log_game("[key_name(user)] выбирает кузню Молота «[chosen.name]» в [AREACOORD(user)].")
	notify_resource_changed()
	return TRUE

/datum/eldritch_knowledge/base_hammer/proc/forge_state()
	var/datum/heretic_hammer_forge/chosen = forge_datum()
	if(chosen)
		return " Кузня: [chosen.name]."
	return knows(/datum/eldritch_knowledge/hammer_mark) ? " Кузня ещё не выбрана: кнопка «Выбрать кузню»." : ""

/datum/eldritch_knowledge/base_hammer/proc/apply_forge_passives()
	if(forge != HERETIC_HAMMER_FORGE_BELLOWS || fire_guarded || !ishuman(hammer_body))
		return
	var/mob/living/carbon/human/body = hammer_body
	body.physiology.heat_mod *= 1 - HERETIC_HAMMER_FORGE_FIRE_CUT / 100
	fire_guarded = TRUE

/datum/eldritch_knowledge/base_hammer/proc/drop_forge_passives()
	if(!fire_guarded)
		return
	fire_guarded = FALSE
	if(ishuman(hammer_body))
		var/mob/living/carbon/human/body = hammer_body
		body.physiology.heat_mod /= 1 - HERETIC_HAMMER_FORGE_FIRE_CUT / 100

/// Еретик горит или рядом огонь: пламя, живой горящий, горячая наковальня вознесения.
/proc/heretic_hammer_fire_near(mob/living/user)
	if(user.on_fire)
		return TRUE
	for(var/atom/movable/thing in range(1, user))
		if(istype(thing, /obj/effect/hotspot))
			return TRUE
		if(istype(thing, /obj/structure/heretic_hammer_hot_anvil))
			var/obj/structure/heretic_hammer_hot_anvil/anvil = thing
			if(anvil.hot)
				return TRUE
		if(isliving(thing))
			var/mob/living/other = thing
			if(other.on_fire && other.stat != DEAD)
				return TRUE
	return FALSE

/// Горн: у огня Накал растёт сам, единица раз в HERETIC_HAMMER_FORGE_HEAT_GAP, но не выше половины запаса.
/datum/eldritch_knowledge/base_hammer/proc/forge_fire_tick(mob/living/user)
	var/half = (ascension_active ? HERETIC_HAMMER_ASCENDED_CAPACITY : HERETIC_HAMMER_CAPACITY) / 2
	if(forge != HERETIC_HAMMER_FORGE_BELLOWS || user.stat == DEAD || combat_resource >= half || quenched_until > world.time || !COOLDOWN_FINISHED(src, forge_heat) || !heretic_hammer_fire_near(user))
		return FALSE
	COOLDOWN_START(src, forge_heat, HERETIC_HAMMER_FORGE_HEAT_GAP)
	cool_at = world.time + HERETIC_HAMMER_COOL_TIME
	gain_combat_resource()
	return TRUE

/// Горн поджигает задетого ударом.
/datum/eldritch_knowledge/base_hammer/proc/forge_ignite(mob/living/victim)
	if(forge != HERETIC_HAMMER_FORGE_BELLOWS || QDELETED(victim) || victim.stat == DEAD)
		return FALSE
	victim.adjust_fire_stacks(HERETIC_HAMMER_FORGE_FIRE_STACKS)
	victim.IgniteMob()
	return victim.on_fire

/datum/eldritch_knowledge/base_hammer/proc/forge_cost_reason(mob/living/user, forge_id, cost, what)
	if(!can_use(user))
		return "Способность недоступна вашему пути или текущему телу."
	if(forge != forge_id)
		var/datum/heretic_hammer_forge/needed = GLOB.heretic_hammer_forges[forge_id]
		return "[what] - приём кузни «[needed.name]»."
	if(combat_resource < cost)
		return "Нужно [cost] Накала, сейчас [combat_resource]."
	return null

/datum/eldritch_knowledge/base_hammer/proc/bellows(mob/living/user)
	hammer_failure = forge_cost_reason(user, HERETIC_HAMMER_FORGE_BELLOWS, HERETIC_HAMMER_BELLOWS_COST, "Раздуть горн")
	if(hammer_failure || !spend_combat_resource(HERETIC_HAMMER_BELLOWS_COST))
		return FALSE
	var/turf/center = get_turf(user)
	heretic_hammer_sound(center, "heat", 70, TRUE, 2)
	heretic_vfx_burst(user, /particles/heretic_ascension/hammer)
	heretic_vfx_flash(user, LIGHT_COLOR_FIRE, 2, 1.5)
	do_sparks(3, FALSE, user)
	var/burnt = 0
	for(var/mob/living/victim in range(1, center))
		if(victim == user || victim.stat == DEAD || !heretic_hammer_reaches(center, victim) || !heretic_can_affect(user, victim, chargecost = 0, notify = FALSE))
			continue
		victim.apply_damage(HERETIC_HAMMER_BELLOWS_BURN, BURN)
		forge_ignite(victim)
		shake_camera(victim, 2, 1)
		log_combat(user, victim, "обжигает искрами Раздутого горна")
		burnt++
	cool_at = world.time + HERETIC_HAMMER_COOL_TIME
	user.visible_message(span_danger("[user] раздувает горн: вокруг брызжут раскалённые искры!"), span_notice("Горн вспыхивает: искры задели [burnt]."))
	return TRUE

/proc/heretic_hammer_tongs_target(atom/target)
	return isliving(target) || istype(target, /obj/vehicle/sealed/mecha)

/// Можно ли зацепить цель цепью Клещей; slack - запас дальности, пока цепь летит.
/datum/eldritch_knowledge/base_hammer/proc/tongs_target_reason(mob/living/user, atom/movable/target, slack = 0, notify = FALSE)
	if(QDELETED(target) || !heretic_hammer_tongs_target(target) || target == user)
		return "Клещи цепляют только живую цель или мех."
	var/turf/place = get_turf(target)
	if(!place || place.z != user.z || get_dist(user, place) > HERETIC_HAMMER_TONGS_RANGE + slack)
		return "Клещи достают не дальше [HERETIC_HAMMER_TONGS_RANGE] клеток."
	if(!(target in view(HERETIC_HAMMER_TONGS_RANGE + slack, user)))
		return "Цель надо видеть."
	if(isliving(target))
		var/mob/living/victim = target
		if(victim.stat == DEAD)
			return "Мёртвого тянуть незачем."
		if(IS_HERETIC(victim) || IS_HERETIC_MONSTER(victim))
			return "Своих Клещи не тянут."
		if(!heretic_hammer_movable(victim) || victim.has_status_effect(/datum/status_effect/heretic_hammer_nailed))
			return "[victim] не сдвинуть: пристёгнут, вбит в пол или слишком тяжёл."
		if(heretic_magic_ward(user, victim, 0, FALSE, notify))
			return "[victim] под защитой от магии."
		return null
	var/obj/vehicle/sealed/mecha/mech = target
	if(mech.resistance_flags & INDESTRUCTIBLE)
		return "Этот мех не сдвинуть."
	if(heretic_hammer_mech_allied(mech))
		return "Своих Клещи не тянут."
	return null

/// В мехе сидит еретик или слуга пути.
/proc/heretic_hammer_mech_allied(obj/vehicle/sealed/mecha/mech)
	for(var/mob/living/pilot in mech.occupants)
		if(IS_HERETIC(pilot) || IS_HERETIC_MONSTER(pilot))
			return TRUE
	return FALSE

/datum/eldritch_knowledge/base_hammer/proc/tongs_block_reason(mob/living/user, atom/target)
	var/reason = forge_cost_reason(user, HERETIC_HAMMER_FORGE_TONGS, HERETIC_HAMMER_TONGS_COST, "Клещи")
	if(reason)
		return reason
	if(!heretic_hammer_held(user))
		return "Клещи - только с Молотом изнанки в руке: цепь намотана на его рукоять."
	reason = tongs_target_reason(user, target)
	if(reason)
		return reason
	if(get_dist(user, target) <= 1)
		return "Цель и так рядом."
	return null

/datum/eldritch_knowledge/base_hammer/proc/tongs(mob/living/user, atom/movable/target)
	hammer_failure = tongs_block_reason(user, target)
	if(hammer_failure || !spend_combat_resource(HERETIC_HAMMER_TONGS_COST))
		return FALSE
	heretic_hammer_sound(user, "chain", 60, TRUE)
	user.Beam(target, icon_state = "chain", time = HERETIC_HAMMER_TONGS_DELAY + 0.2 SECONDS, maxdistance = HERETIC_HAMMER_TONGS_RANGE + 2)
	user.visible_message(span_danger("[user] швыряет цепь с рукояти молота в [target]!"), span_notice("Цепь летит в [target]."))
	cool_at = world.time + HERETIC_HAMMER_COOL_TIME
	log_combat(user, target, "бросает цепь Клещей в")
	addtimer(CALLBACK(src, PROC_REF(tongs_pull), WEAKREF(user), WEAKREF(target)), HERETIC_HAMMER_TONGS_DELAY)
	return TRUE

/// Цепь долетела: цель ещё в досягаемости, видна и не защищена - подтянуть.
/datum/eldritch_knowledge/base_hammer/proc/tongs_pull(datum/weakref/user_ref, datum/weakref/target_ref)
	var/mob/living/user = user_ref?.resolve()
	var/atom/movable/target = target_ref?.resolve()
	if(!user || QDELETED(src))
		return FALSE
	var/reason = can_use(user) ? tongs_target_reason(user, target, 1, TRUE) : "Сила пути недоступна этому телу."
	if(!reason && !heretic_hammer_held(user))
		reason = "Молот выпал из рук."
	if(reason)
		to_chat(user, span_warning("Клещи сорвались. [reason]"))
		return FALSE
	var/turf/user_turf = get_turf(user)
	var/steps = isliving(target) ? HERETIC_HAMMER_TONGS_RANGE + 1 : HERETIC_HAMMER_TONGS_MECH_PULL
	for(var/step in 1 to steps)
		var/turf/current = get_turf(target)
		if(get_dist(current, user_turf) <= 1)
			break
		var/turf/next = get_step_towards(current, user_turf)
		if(!next || next == user_turf)
			break
		if(isliving(target))
			if(!target.Move(next, get_dir(current, next)) || get_turf(target) != next)
				break
		else
			if(next.is_blocked_turf(source_atom = target) || !current.Adjacent(next))
				break
			target.forceMove(next)
	heretic_hammer_sound(target, "catch", 60, TRUE)
	new /obj/effect/temp_visual/heretic_hammer/grasp(get_turf(target))
	if(isliving(target))
		var/mob/living/victim = target
		victim.Immobilize(HERETIC_HAMMER_TONGS_IMMOBILIZE)
		shake_camera(victim, 2, 2)
		victim.visible_message(span_danger("Цепь [user] подтягивает [victim] вплотную!"), span_userdanger("Цепь рвёт вас к [user]!"))
	else
		target.visible_message(span_danger("Цепь [user] волочёт [target] по полу!"))
	log_combat(user, target, "подтягивает Клещами")
	return TRUE

/datum/eldritch_knowledge/base_hammer/proc/bulwark_block_reason(mob/living/user)
	var/reason = forge_cost_reason(user, HERETIC_HAMMER_FORGE_BULWARK, HERETIC_HAMMER_BULWARK_COST, "Кованый заслон")
	if(reason)
		return reason
	if(!heretic_hammer_held(user, TRUE))
		return heretic_hammer_wield_reason(user, "Кованый заслон")
	if(user.has_status_effect(/datum/status_effect/heretic_hammer_bulwark))
		return "Заслон уже поднят."
	return null

/datum/eldritch_knowledge/base_hammer/proc/bulwark(mob/living/user)
	hammer_failure = bulwark_block_reason(user)
	if(hammer_failure || !spend_combat_resource(HERETIC_HAMMER_BULWARK_COST))
		return FALSE
	if(!user.apply_status_effect(/datum/status_effect/heretic_hammer_bulwark, src))
		gain_combat_resource(HERETIC_HAMMER_BULWARK_COST)
		hammer_failure = "Заслон не поднялся."
		return FALSE
	cool_at = world.time + HERETIC_HAMMER_COOL_TIME
	return TRUE

/// Заслон держит снаряд, летящий в еретика спереди: полукруг по направлению взгляда, без боков.
/proc/heretic_hammer_bulwark_faces(mob/living/holder, atom/object)
	var/obj/item/projectile/shot = object
	if(!istype(shot) || !isnum(shot.Angle))
		return FALSE
	return abs(closer_angle_difference(SIMPLIFY_DEGREES(shot.Angle + 180), dir2angle(holder.dir))) < 90

/// Снаряд спереди гаснет о поднятый Молот и даёт Накал.
/datum/eldritch_knowledge/base_hammer/proc/bulwark_catch(mob/living/source, atom/object, list/return_list)
	var/datum/status_effect/heretic_hammer_bulwark/shield = source.has_status_effect(/datum/status_effect/heretic_hammer_bulwark)
	if(!shield || !heretic_hammer_bulwark_faces(source, object))
		return FALSE
	return_list[BLOCK_RETURN_PROJECTILE_BLOCK_PERCENTAGE] = 100
	return_list[HERETIC_BLOCK_ABSORBED] = TRUE
	shield.blocked++
	cool_at = world.time + HERETIC_HAMMER_COOL_TIME
	var/obj/item/projectile/shot = object
	var/mob/shooter = ismob(shot.firer) ? shot.firer : null
	var/friendly = shooter && (IS_HERETIC(shooter) || IS_HERETIC_MONSTER(shooter))
	var/heat_before = combat_resource
	if((shot.damage > 0 || shot.stamina > 0) && !friendly && shield.heat_given < HERETIC_HAMMER_BULWARK_HEAT_LIMIT)
		shield.heat_given += HERETIC_HAMMER_BULWARK_HEAT
		gain_combat_resource(HERETIC_HAMMER_BULWARK_HEAT)
	heretic_hammer_sound(source, "brand_strike", 50, TRUE)
	new /obj/effect/temp_visual/heretic_hammer/wall_impact(get_turf(source))
	if(shield.blocked == 1)
		var/self_text = combat_resource > heat_before ? "Заслон держит: снаряд погас, Накал растёт." : "Заслон держит: снаряд погас."
		source.visible_message(span_danger("[object] гаснет о боёк поднятого молота!"), ignored_mobs = source)
		to_chat(source, span_notice(self_text))
	return TRUE

/// Удар Молотом и любой приём Молота опускают заслон.
/proc/heretic_hammer_drop_bulwark(mob/living/user)
	var/datum/status_effect/heretic_hammer_bulwark/shield = user?.has_status_effect(/datum/status_effect/heretic_hammer_bulwark)
	shield?.lower("Вы опускаете заслон для удара.")

/// Кованый заслон: Молот поднят щитом, снаряды спереди гаснут.
/datum/status_effect/heretic_hammer_bulwark
	id = "heretic_hammer_bulwark"
	duration = HERETIC_HAMMER_BULWARK_TIME
	status_type = STATUS_EFFECT_UNIQUE
	on_remove_on_mob_delete = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/heretic_hammer_bulwark
	examine_text = span_warning("SUBJECTPRONOUN держит молот перед собой щитом: пули спереди гаснут о боёк, заходите сбоку или сзади.")
	var/datum/weakref/hammer_ref
	var/blocked = 0
	var/heat_given = 0

/datum/status_effect/heretic_hammer_bulwark/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_hammer/hammer)
	hammer_ref = WEAKREF(hammer)
	return ..()

/datum/status_effect/heretic_hammer_bulwark/on_apply()
	. = ..()
	if(!. || !hammer_ref?.resolve())
		return FALSE
	owner.add_filter("heretic_hammer_bulwark", 2, list("type" = "outline", "color" = "#e8742a", "size" = 1))
	heretic_hammer_sound(owner, "wield", 60, TRUE)
	owner.visible_message(span_warning("[owner] поднимает молот перед собой, как щит!"), span_notice("Кованый заслон поднят на [HERETIC_HAMMER_BULWARK_TIME / (1 SECONDS)] секунды: снаряды спереди гаснут, удар или приём Молота опустит заслон."))
	return TRUE

/datum/status_effect/heretic_hammer_bulwark/proc/lower(reason)
	if(reason)
		to_chat(owner, span_notice(reason))
	qdel(src)

/datum/status_effect/heretic_hammer_bulwark/on_remove()
	owner.remove_filter("heretic_hammer_bulwark")
	if(blocked)
		log_game("[key_name(owner)] гасит Кованым заслоном Молота снарядов: [blocked] в [AREACOORD(owner)].")
	hammer_ref = null
	return ..()

/atom/movable/screen/alert/status_effect/heretic_hammer_bulwark
	name = "Кованый заслон"
	desc = "Молот поднят щитом: снаряды спереди гаснут, выстрелы врагов дают Накал, до 3 за заслон. Удар Молотом, любой приём Молота или опущенный Молот снимают заслон."
	icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	icon_state = "hammer_bulwark"

/datum/eldritch_knowledge/hammer_mark
	var/obj/effect/proc_holder/spell/self/heretic_hammer/forge/choice_power
	var/obj/effect/proc_holder/spell/forge_power

/datum/eldritch_knowledge/hammer_mark/on_body_gain(mob/living/user)
	. = ..()
	refresh_forge_powers(user)

/// До выбора - кнопка «Выбрать кузню», после - приём выбранной кузни на её горячей клавише.
/datum/eldritch_knowledge/hammer_mark/proc/refresh_forge_powers(mob/living/user)
	if(!user?.mind)
		return
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_hammer/hammer = heretic?.get_knowledge(/datum/eldritch_knowledge/base_hammer)
	var/datum/heretic_hammer_forge/chosen = hammer?.forge_datum()
	if(!chosen)
		if(QDELETED(choice_power))
			choice_power = new
			user.mind.AddSpell(choice_power)
		return
	if(choice_power)
		heretic.swap_ability_hotkey(choice_power.type, chosen.spell_type)
	QDEL_NULL(choice_power)
	if(!QDELETED(forge_power) && forge_power.type == chosen.spell_type)
		return
	QDEL_NULL(forge_power)
	forge_power = new chosen.spell_type
	user.mind.AddSpell(forge_power)

/datum/eldritch_knowledge/hammer_mark/extra_combat_spells()
	return list(choice_power, forge_power)

/datum/eldritch_knowledge/hammer_mark/Destroy()
	QDEL_NULL(choice_power)
	QDEL_NULL(forge_power)
	return ..()

/obj/effect/proc_holder/spell/self/heretic_hammer/forge
	name = "Выбрать кузню"
	desc = "Выберите одну из трёх кузен Молота. Выбор один: сменить кузню можно только сбросом пути. Горн: Сокрушающий удар, Сотрясение по соседним клеткам и Раскол поджигают задетых, огонь ранит вас вдвое слабее, пока вы горите или стоите у огня, Накал растёт на единицу раз в 3 секунды до половины запаса, а «Раздуть горн» за 2 Накала поджигает соседей. Клещи: за 3 Накала цепь подтягивает цель в 5 клетках к вам и на секунду держит, мех - на 2 клетки. Наковальня: пока Молот в двух руках, пули и лучи ранят ещё на 20% слабее (со стойкой 36%), урон выносливости - нет, а «Кованый заслон» за 3 Накала на 3 секунды гасит снаряды спереди."
	summary = "Один раз и до сброса пути: Горн поджигает, Клещи подтягивают стрелка, Наковальня гасит пули."
	charge_max = 1 SECONDS
	usable_while_grabbed = TRUE
	action_icon_state = "hammer_forge_choose"

/obj/effect/proc_holder/spell/self/heretic_hammer/forge/can_cast(mob/user, skipcharge, silent)
	if(!..())
		return FALSE
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(user)
	var/reason = hammer.forge_block_reason(user)
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/self/heretic_hammer/forge/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(user)
	if(!hammer?.open_forge_menu(user))
		heretic_revert_cast(user, hammer?.hammer_failure)

/obj/effect/proc_holder/spell/self/heretic_hammer/bellows
	name = "Раздуть горн"
	desc = "Приём Горна. За 2 Накала вокруг вас вспыхивают искры горна: враги на соседних клетках получают 8 ожогов и загораются, если их не прикрыла стена или закрытая дверь. Молот в руках не нужен. Пока вы горите или рядом пламя, горящий живой или горячая наковальня вознесения, Накал растёт на единицу раз в 3 секунды, но сам не выше половины запаса, а вода и пена по-прежнему гасят его в ноль. Перезарядка 20 секунд."
	summary = "За 2 Накала искры вокруг: соседи загораются и получают 8 ожогов."
	charge_max = HERETIC_HAMMER_BELLOWS_COOLDOWN
	action_icon_state = "hammer_bellows"

/obj/effect/proc_holder/spell/self/heretic_hammer/bellows/can_cast(mob/user, skipcharge, silent)
	if(!..())
		return FALSE
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(user)
	var/reason = hammer.forge_cost_reason(user, HERETIC_HAMMER_FORGE_BELLOWS, HERETIC_HAMMER_BELLOWS_COST, "Раздуть горн")
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/self/heretic_hammer/bellows/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(user)
	if(!hammer?.bellows(user))
		heretic_revert_cast(user, hammer?.hammer_failure)

/obj/effect/proc_holder/spell/self/heretic_hammer/bulwark
	name = "Кованый заслон"
	desc = "Приём Наковальни, только Молотом в двух руках. За 3 Накала на 3 секунды Молот поднят щитом: пули, лучи и прочие снаряды, летящие спереди, гаснут: урон и оглушение не проходят. Каждый погашенный выстрел врага даёт единицу Накала, но не больше 3 за заслон; пустые снаряды и выстрелы своих Накала не дают. Сбоку и сзади заслон не держит. Бить в заслоне нельзя: удар Молотом, любой приём Молота или опущенный Молот снимают его. Пассивно, пока Молот в двух руках, пули и лучи ранят вас ещё на 20% слабее (со стойкой 36%), урон выносливости - нет. Перезарядка 25 секунд."
	summary = "За 3 Накала Молот щитом на 3 секунды: снаряды спереди гаснут и дают Накал."
	charge_max = HERETIC_HAMMER_BULWARK_COOLDOWN
	action_icon_state = "hammer_bulwark"

/obj/effect/proc_holder/spell/self/heretic_hammer/bulwark/can_cast(mob/user, skipcharge, silent)
	if(!..())
		return FALSE
	if(!silent)
		heretic_hammer_auto_wield(user)
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(user)
	var/reason = hammer.bulwark_block_reason(user)
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/self/heretic_hammer/bulwark/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(user)
	if(!hammer?.bulwark(user))
		heretic_revert_cast(user, hammer?.hammer_failure)

/obj/effect/proc_holder/spell/pointed/heretic_hammer/tongs
	name = "Клещи"
	desc = "Приём Клещей, нужен Молот изнанки в руке, можно одной. За 3 Накала укажите живую цель или мех на виду не дальше 5 клеток: цепь с рукояти летит 0,4 секунды, затем подтягивает человека на клетку перед вами и на секунду не даёт ему сойти с места. Мех цепь тянет на 2 клетки, пилот остаётся внутри. Стены, окна, столы и другие люди на пути останавливают рывок. Пристёгнутых, вбитых в пол, слишком крупных и неразрушимые мехи цепь не берёт, своих Клещи не тянут. Защита от магии рвёт цепь, и выпавший из рук Молот тоже. Перезарядка 15 секунд."
	summary = "За 3 Накала цепь подтягивает цель в 5 клетках к вам и держит секунду; мех - на 2 клетки."
	charge_max = HERETIC_HAMMER_TONGS_COOLDOWN
	range = HERETIC_HAMMER_TONGS_RANGE
	aim_assist = TRUE
	aim_assist_radius = 1
	action_icon_state = "hammer_tongs"

/obj/effect/proc_holder/spell/pointed/heretic_hammer/tongs/can_target(atom/target, mob/user, silent)
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(user)
	var/reason = hammer ? hammer.tongs_block_reason(user, target) : "Способность недоступна вашему пути или текущему телу."
	return heretic_check(user, !reason, silent, reason, target)

/obj/effect/proc_holder/spell/pointed/heretic_hammer/tongs/cast(list/targets, mob/living/user)
	var/datum/eldritch_knowledge/base_hammer/hammer = hammer_of(user)
	if(!length(targets) || !hammer?.tongs(user, targets[1]))
		heretic_revert_cast(user, hammer?.hammer_failure)
