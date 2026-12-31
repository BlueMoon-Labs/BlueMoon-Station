/mob/living/simple_animal/voidwalker
	name = "voidwalker"
	desc = "Стеклоподобное существо из пустоты между звёздами. Лучше не смотреть ему в глаза."
	icon = 'modular_bluemoon/icons/mob/simple/voidwalker.dmi'
	icon_state = "voidwalker"
	icon_living = "voidwalker"
	mob_biotypes = MOB_SPIRIT
	maxHealth = 150
	health = 150
	damage_coeff = list(BRUTE = 1, BURN = 0.66, TOX = 0, CLONE = 0, STAMINA = 0, OXY = 0)
	pressure_resistance = 200
	atmos_requirements = list("min_oxy" = 0, "max_oxy" = 0, "min_tox" = 0, "max_tox" = 0, "min_co2" = 0, "max_co2" = 0, "min_n2" = 0, "max_n2" = 0)
	minbodytemp = 0
	maxbodytemp = 1500
	unsuitable_atmos_damage = 0
	blood_volume = 0
	obj_damage = 15
	melee_damage_lower = 12
	melee_damage_upper = 15
	melee_damage_type = OXY
	attack_verb_continuous = "пронзает"
	attack_verb_simple = "пронзил"
	attack_sound = 'sound/effects/Glasshit.ogg'
	faction = list("carp")
	speed = 0
	movement_type = FLYING
	spacewalk = TRUE
	pass_flags = PASSGLASS | PASSGRILLE
	generic_canpass = FALSE
	status_flags = CANPUSH
	del_on_death = TRUE
	death_sound = 'sound/effects/Glassbr1.ogg'
	loot = list(/obj/item/clothing/head/helmet/skull/cosmic)
	AIStatus = AI_OFF
	can_have_ai = FALSE
	wander = FALSE
	dextrous = TRUE
	dextrous_hud_type = /datum/hud/dextrous/voidwalker
	a_intent = INTENT_HARM
	possible_a_intents = list(INTENT_HELP, INTENT_HARM)
	see_in_dark = 8
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
	var/kidnap_time = 6 SECONDS
	var/kidnapping = FALSE
	var/conversions_remaining = 2
	var/converting_wall = FALSE
	var/camo_enabled = TRUE
	var/reveal_until = 0
	var/image/self_image
	/// Changes whenever we attack or take damage, interrupting Unsettle.
	var/combat_serial = 0
	var/list/void_actions = list()
	COOLDOWN_DECLARE(wall_conversion)

/mob/living/simple_animal/voidwalker/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_MUTE, INNATE_TRAIT)
	var/obj/item/radio/internal_radio = new(src)
	internal_radio.keyslot = new /obj/item/encryptionkey/heads/captain(internal_radio)
	internal_radio.subspace_transmission = TRUE
	internal_radio.canhear_range = 0
	internal_radio.recalculateChannels()
	for(var/action_type in list(/datum/action/cooldown/voidwalker/unsettle, /datum/action/cooldown/voidwalker/dash, /datum/action/cooldown/voidwalker/telepathy, /datum/action/cooldown/voidwalker/dive, /datum/action/cooldown/voidwalker/vomit_jump))
		var/datum/action/cooldown/voidwalker/ability = new action_type(src)
		ability.Grant(src)
		void_actions += ability
	self_image = image(icon, src, "voidwalker_stealthed", ABOVE_LIGHTING_LAYER)
	self_image.appearance_flags |= RESET_ALPHA
	self_image.alpha = 0
	fully_replace_character_name(null, "[pick("Тихий", "Забытый", "Далёкий", "Последний")] [pick("Свет", "Отголосок", "Странник", "Взгляд")]")
	update_void_environment()

/mob/living/simple_animal/voidwalker/Login()
	. = ..()
	client.images |= self_image
	if(istype(loc, /obj/effect/dummy/phased_mob/spell_jaunt/voidwalker))
		var/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker/holder = loc
		client.images |= holder.position_image

/mob/living/simple_animal/voidwalker/Logout()
	client?.images -= self_image
	if(istype(loc, /obj/effect/dummy/phased_mob/spell_jaunt/voidwalker))
		var/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker/holder = loc
		client?.images -= holder.position_image
	return ..()

/mob/living/simple_animal/voidwalker/Destroy()
	client?.images -= self_image
	self_image = null
	QDEL_LIST(void_actions)
	return ..()

/mob/living/simple_animal/voidwalker/adjustHealth(amount, updating_health = TRUE, forced = FALSE)
	if(amount > 0)
		reveal()
	return ..()

/mob/living/simple_animal/voidwalker/BiologicalLife(delta_time, times_fired)
	. = ..()
	if(stat == DEAD)
		return
	if(isspaceturf(get_turf(src)))
		adjustHealth(-2 * delta_time)
	else if(is_mining_level(z))
		adjustBruteLoss(delta_time)
	update_void_environment()

/mob/living/simple_animal/voidwalker/Moved(atom/old_loc, movement_dir, forced, list/old_locs)
	. = ..()
	update_void_environment()
	if(!isturf(old_loc))
		return
	for(var/obj/structure/window/window in old_loc)
		window.AddComponent(/datum/component/voidwalker_glass, 5 SECONDS)
	for(var/obj/structure/grille/grille in old_loc)
		grille.AddComponent(/datum/component/voidwalker_glass, 5 SECONDS)

/mob/living/simple_animal/voidwalker/proc/update_void_environment()
	var/turf/location = get_turf(src)
	if(location?.has_gravity())
		add_movespeed_modifier(/datum/movespeed_modifier/grounded_voidwalker)
	else
		remove_movespeed_modifier(/datum/movespeed_modifier/grounded_voidwalker)
	var/hidden = camo_enabled && isspaceturf(location) && world.time >= reveal_until
	alpha = hidden ? 0 : 255
	if(self_image)
		self_image.alpha = hidden ? 255 : 0

/mob/living/simple_animal/voidwalker/proc/reveal()
	combat_serial++
	reveal_until = world.time + 5 SECONDS
	update_void_environment()

/mob/living/simple_animal/voidwalker/CanPassThrough(atom/blocker, turf/target, blocker_opinion)
	if(istype(blocker, /obj/structure/grille))
		var/obj/structure/grille/grille = blocker
		var/turf/location = get_turf(grille)
		var/obj/structure/cable/cable = location.get_cable_node()
		if(grille.anchored && !grille.broken && cable?.powernet?.avail > 0)
			return FALSE
	return ..()

/obj/machinery/door/firedoor/window/CanAllowThrough(atom/movable/mover, turf/target)
	. = ..()
	// Пропускаем тело только при шаге вслед за Войдом. Сам по себе захват не даёт пройти сквозь заслонку.
	if(!. && isliving(mover) && istype(mover.moving_from_pull, /mob/living/simple_animal/voidwalker))
		return TRUE

/mob/living/simple_animal/voidwalker/UnarmedAttack(atom/target, proximity, intent = a_intent, flags = NONE)
	if(!proximity || !isturf(loc) || kidnapping || converting_wall)
		return
	if(istype(target, /obj/structure/window))
		visible_message(span_notice("[src] нежно прижимается к [target]."))
		return
	if(istype(target, /obj/effect/decal/cleanable/vomit/nebula))
		INVOKE_ASYNC(src, PROC_REF(enter_dive), target)
		return
	if(isitem(target) && intent == INTENT_HELP)
		var/obj/item/item = target
		if(!item.anchored)
			put_in_hands(item)
		return
	reveal()
	if(ishuman(target))
		var/mob/living/carbon/human/victim = target
		if(!try_kidnap(victim))
			return
		victim.apply_status_effect(/datum/status_effect/void_chomped)
	melee_damage_type = ishuman(target) ? OXY : BRUTE
	return target.attack_animal(src)

/mob/living/simple_animal/voidwalker/AltUnarmedAttack(atom/target, proximity_flag)
	if(!proximity_flag || !isturf(loc) || kidnapping || converting_wall)
		return TRUE
	if(istype(target, /turf/closed/wall))
		INVOKE_ASYNC(src, PROC_REF(try_convert_wall), target)
		return TRUE
	if(istype(target, /obj/structure/window))
		return TRUE
	reveal()
	if(ishuman(target))
		var/mob/living/carbon/human/victim = target
		if(!try_kidnap(victim))
			return TRUE
		victim.apply_status_effect(/datum/status_effect/void_chomped)
	melee_damage_type = BRUTE
	target.attack_animal(src)
	DelayNextAction(CLICK_CD_MELEE)
	return TRUE

/// Returns TRUE only when the normal melee attack should proceed.
/mob/living/simple_animal/voidwalker/proc/try_kidnap(mob/living/carbon/human/victim)
	if(victim.stat == DEAD)
		to_chat(src, span_warning("Мёртвые не увидят пустоту."))
		return FALSE
	if(victim.has_trauma_type(/datum/brain_trauma/voided))
		victim.SetSleeping(30 SECONDS)
		return FALSE
	if(victim.stat == CONSCIOUS && victim.health > HEALTH_THRESHOLD_CRIT)
		return TRUE
	var/turf/location = get_turf(victim)
	if(!isspaceturf(location) && !(locate(/obj/effect/decal/cleanable/vomit/nebula) in location))
		to_chat(src, span_warning("Для похищения жертва должна находиться в космосе или на следе туманности."))
		return FALSE
	kidnapping = TRUE
	INVOKE_ASYNC(src, PROC_REF(kidnap), victim)
	return FALSE

/mob/living/simple_animal/voidwalker/proc/kidnap(mob/living/carbon/human/victim)
	victim.apply_status_effect(/datum/status_effect/void_chomped)
	victim.Paralyze(kidnap_time)
	var/obj/effect/voidwalker_particles/visual = new(get_turf(victim))
	victim.add_filter("voidwalker_kidnap", 3, list("type" = "wave", "x" = 2, "size" = 4))
	animate(victim.get_filter("voidwalker_kidnap"), offset = 32, time = kidnap_time)
	if(do_after(src, kidnap_time, victim, extra_checks = CALLBACK(src, PROC_REF(can_finish_kidnap), victim)))
		var/datum/voidwalker_abduction/abduction = new
		if(abduction.prepare() && can_finish_kidnap(victim) && Adjacent(victim))
			if(abduction.take(victim))
				conversions_remaining++
				log_combat(src, victim, "abducted into the void")
			else
				qdel(abduction)
		else
			qdel(abduction)
	qdel(visual)
	if(!QDELETED(victim))
		victim.remove_filter("voidwalker_kidnap")
	kidnapping = FALSE

/mob/living/simple_animal/voidwalker/proc/can_finish_kidnap(mob/living/carbon/human/victim)
	if(QDELETED(src) || QDELETED(victim) || stat || victim.stat == DEAD || victim.has_trauma_type(/datum/brain_trauma/voided))
		return FALSE
	var/turf/location = get_turf(victim)
	return (victim.stat != CONSCIOUS || victim.health <= HEALTH_THRESHOLD_CRIT || victim.IsParalyzed()) && (isspaceturf(location) || (locate(/obj/effect/decal/cleanable/vomit/nebula) in location))

/mob/living/simple_animal/voidwalker/proc/try_convert_wall(turf/closed/wall/target)
	if(converting_wall || !conversions_remaining || !COOLDOWN_FINISHED(src, wall_conversion) || target.hardness < 40 || !Adjacent(target))
		to_chat(src, span_warning("Нельзя открыть окно: нужна обычная стена, заряд похищения и готовая способность."))
		return FALSE
	converting_wall = TRUE
	reveal()
	var/obj/effect/voidwalker_particles/visual = new(target)
	if(!do_after(src, 8 SECONDS, target) || !istype(target) || target.hardness < 40 || !conversions_remaining)
		qdel(visual)
		converting_wall = FALSE
		return FALSE
	qdel(visual)
	var/list/walls = list(target)
	for(var/turf/closed/wall/nearby in orange(1, target))
		if(nearby.hardness >= 40)
			walls += nearby
	for(var/turf/closed/wall/wall as anything in walls)
		var/turf/floor = wall.ScrapeAway()
		new /obj/structure/window/fulltile/voidwalker(floor)
		new /obj/structure/grille(floor)
	conversions_remaining--
	COOLDOWN_START(src, wall_conversion, 60 SECONDS)
	converting_wall = FALSE
	return TRUE

/mob/living/simple_animal/voidwalker/IsAdvancedToolUser()
	return FALSE

/// Hands carry objects, but do not operate weapons or tools.
/mob/living/simple_animal/voidwalker/ClickOn(atom/target, params)
	if(get_active_held_item() && !click_intercept && !istype(target, /atom/movable/screen))
		var/list/modifiers = params2list(params)
		if(!modifiers["shift"] && !modifiers["ctrl"] && !modifiers["alt"] && !modifiers["middle"])
			to_chat(src, span_warning("Вы можете только поднимать и бросать предметы на пол. Освободите руку для атаки."))
			return
	return ..()

/mob/living/simple_animal/voidwalker/mode()
	return FALSE

/mob/living/simple_animal/voidwalker/throw_item(atom/target)
	return FALSE

/mob/living/simple_animal/voidwalker/death(gibbed)
	if(stat != DEAD)
		for(var/i in 1 to rand(4, 6))
			new /obj/item/shard(get_turf(src))
	return ..()

/datum/movespeed_modifier/grounded_voidwalker
	multiplicative_slowdown = 1.1

/datum/status_effect/void_chomped
	id = "void_chomped"
	duration = 15 SECONDS
	tick_interval = -1
	status_type = STATUS_EFFECT_REFRESH
	alert_type = null

/datum/status_effect/void_chomped/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_NODEATH, id)

/datum/status_effect/void_chomped/on_remove()
	REMOVE_TRAIT(owner, TRAIT_NODEATH, id)
	return ..()
