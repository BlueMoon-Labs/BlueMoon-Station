#define HUNTER_SCREECH_RANGE 50
#define HUNTER_ECHO_RANGE 20
#define HUNTER_ECHO_DURATION 3 SECONDS
#define HUNTER_POUNCE_RANGE 6
#define HUNTER_POUNCE_COOLDOWN 30 SECONDS
#define HUNTER_POUNCE_DAMAGE 50
#define HUNTER_POUNCE_STUN (0.5 SECONDS)
#define HUNTER_FINISH_TIME (2 SECONDS)
#define HUNTER_FINISH_CHANCE 20
#define HUNTER_SCENT_RANGE 12
#define HUNTER_SLAM_DISTANCE 3
#define HUNTER_SLAM_STUN (1.5 SECONDS)
#define HUNTER_SPIT_RANGE 7
#define HUNTER_TIER_BASE 1
#define HUNTER_TIER_PREDATOR 2
#define HUNTER_TIER_APEX 3

/datum/action/changeling/hunter_form
	name = "Hunter Form"
	desc = "Сбрасываем всё, что на нас надето, и выпускаем когти. Кожа твердеет, превращаясь в хитиновый панцирь."
	helptext = "Наш крик слышно за полсотни шагов. Запах крови ведёт нас к раненым, а эхо воя выдаёт тех, кто прячется за стенами. Мы можем настичь добычу в прыжке или отбросить её ударом по земле. Наша слюна способна отравить жертву, затуманить ей зрение или усыпить. По мере роста панцирь крепнет, а когти становятся длиннее. Стоит беречься огня. Сбросить панцирь можно через полторы минуты. Если нас убьют, человеческое тело вырвется наружу само."
	button_icon_state = "lesser_form"
	chemical_cost = 25
	dna_cost = 3
	loudness = 2
	req_human = TRUE
	gamemode_restriction_type = ANTAG_DYNAMIC

/datum/action/changeling/hunter_form/sting_action(mob/user)
	var/mob/living/carbon/human/host = user
	if(!istype(host))
		return FALSE
	var/datum/antagonist/changeling/ling = host.mind?.has_antag_datum(/datum/antagonist/changeling)
	if(!ling || istype(ling, /datum/antagonist/changeling/xenobio) || (ling.evolution_active && ling.evolution_stage < HUNTER_TIER_BASE))
		return FALSE
	host.visible_message(span_warning("[host] сгибается пополам. Под кожей проступают острые края хитиновых пластин!"), span_danger("Кожа трещит по швам. Мы выпускаем когти."))
	if(!do_after(host, 2 SECONDS, host))
		to_chat(host, span_warning("Превращение прервано."))
		return FALSE
	if(QDELETED(host) || QDELETED(src) || owner != host || QDELETED(ling) || host.mind?.has_antag_datum(/datum/antagonist/changeling) != ling || !can_sting(host))
		return FALSE
	var/turf/host_turf = get_turf(host)
	if(!host_turf || istype(ling, /datum/antagonist/changeling/xenobio) || (ling.evolution_active && ling.evolution_stage < HUNTER_TIER_BASE))
		return FALSE
	host.unequip_everything()
	var/mob/living/simple_animal/hostile/changeling_hunter/hunter = new(host_turf)
	hunter.stored_changeling = host
	hunter.setDir(host.dir)
	hunter.upgrade_hunter(ling.evolution_active ? ling.evolution_stage : HUNTER_TIER_PREDATOR)
	var/changeling_name = "Mx."
	switch(host.gender)
		if(MALE)
			changeling_name = "Mr."
		if(FEMALE)
			changeling_name = "Ms."
	changeling_name += pick(GLOB.greek_letters)
	hunter.real_name = changeling_name
	hunter.name = hunter.real_name
	host.status_flags |= GODMODE
	host.forceMove(hunter)
	host.mind.transfer_to(hunter)
	playsound(host_turf, 'sound/effects/lingscreech.ogg', 100, TRUE, extrarange = HUNTER_SCREECH_RANGE - SOUND_RANGE, falloff_exponent = 0.5, distance_multiplier = 1)
	to_chat(hunter, span_notice("[hunter.tier_description] Через полторы минуты мы сможем вернуть человеческий облик."))
	host.spawn_gibs()
	return TRUE

#undef HUNTER_SCREECH_RANGE

/mob/living/simple_animal/hostile/changeling_hunter
	name = "hunter changeling"
	real_name = "hunter changeling"
	desc = "По шее под хитиновыми пластинами пульсируют багровые вены. Из-за спины тянутся щупальца с костяными крючьями."
	icon = 'modular_bluemoon/icons/mob/hunter_shell.dmi'
	icon_state = "core"
	icon_living = "core"
	icon_dead = "dead_1"
	mob_biotypes = MOB_ORGANIC
	maxHealth = 140
	health = 140
	melee_damage_lower = 12
	melee_damage_upper = 16
	armour_penetration = MELEE_AP_COMBAT
	attack_verb_continuous = "rends"
	attack_verb_simple = "rend"
	attack_sound = 'sound/weapons/bladeslice.ogg'
	move_to_delay = 3
	charge_distance = HUNTER_POUNCE_RANGE
	charge_frequency = HUNTER_POUNCE_COOLDOWN
	charge_shake_strength = 3
	knockdown_time = 1 SECONDS
	speed = 0
	environment_smash = ENVIRONMENT_SMASH_NONE
	gold_core_spawnable = FALSE
	can_aim_melee = TRUE
	var/mob/living/carbon/human/stored_changeling
	var/transformed_time = 0
	var/revert_delay = 90 SECONDS
	var/heal_per_second = 0
	var/hunter_tier = 0
	var/tier_description = "Охотник. Хитин покрывает грудь и руки."

/mob/living/simple_animal/hostile/changeling_hunter/Initialize(mapload)
	. = ..()
	transformed_time = world.time
	AddComponent(/datum/component/footstep, FOOTSTEP_MOB_HEAVY, 1, 0)
	AddElement(/datum/element/ventcrawling, given_tier = VENTCRAWLER_ALWAYS)
	ADD_TRAIT(src, TRAIT_VENTCRAWLER_ALWAYS, INNATE_TRAIT)
	for(var/action_type in list(
		/datum/action/cooldown/changeling_hunter/scent,
		/datum/action/cooldown/changeling_hunter/echo,
		/datum/action/cooldown/changeling_hunter/pounce,
		/datum/action/cooldown/changeling_hunter/slam,
		/datum/action/cooldown/changeling_hunter/spit/toxic,
		/datum/action/cooldown/changeling_hunter/spit/blinding,
		/datum/action/cooldown/changeling_hunter/spit/sedative,
		/datum/action/innate/changeling_hunter_revert,
	))
		var/datum/action/ability = new action_type(src)
		ability.Grant(src)

/mob/living/simple_animal/hostile/changeling_hunter/update_overlays()
	. = ..()
	if(stat == DEAD)
		return
	var/tier = hunter_tier || HUNTER_TIER_BASE
	var/mutable_appearance/tendrils = mutable_appearance('modular_bluemoon/icons/mob/hunter_tendrils.dmi', "tendrils_[tier]", -BODY_BEHIND_LAYER)
	// Центрируем щупальца шириной 48 пикселей за куклой 32×32.
	tendrils.pixel_x = -8
	. += tendrils
	if(!QDELETED(stored_changeling))
		for(var/body_layer in list(BODYPARTS_LAYER, BODY_LAYER, HAIR_LAYER))
			var/body_overlay = stored_changeling.overlays_standing[body_layer]
			if(body_overlay)
				. += body_overlay
	. += mutable_appearance(icon, "shell_[tier]", -HEAD_LAYER)

/mob/living/simple_animal/hostile/changeling_hunter/proc/upgrade_hunter(new_tier)
	if(stat == DEAD || new_tier <= hunter_tier || new_tier > HUNTER_TIER_APEX)
		return
	var/old_max_health = maxHealth
	if(hunter_tier < HUNTER_TIER_PREDATOR && new_tier >= HUNTER_TIER_PREDATOR)
		maxHealth = 220
		melee_damage_lower = 20
		melee_damage_upper = 24
		heal_per_second = 0.5
		environment_smash = ENVIRONMENT_SMASH_STRUCTURES
		tier_description = "Хищник. Хитин закрывает челюсть, раны начинают затягиваться."
	if(new_tier == HUNTER_TIER_APEX)
		maxHealth = 320
		melee_damage_lower = 35
		melee_damage_upper = 40
		heal_per_second = 1
		tier_description = "Апекс. Хитин полностью скрывает лицо, когти становятся длиннее."
	hunter_tier = new_tier
	icon_dead = "dead_[hunter_tier]"
	update_appearance(UPDATE_OVERLAYS)
	health += maxHealth - old_max_health
	updatehealth()
	if(client)
		to_chat(src, span_boldnotice(tier_description))

#undef HUNTER_TIER_BASE
#undef HUNTER_TIER_PREDATOR
#undef HUNTER_TIER_APEX

/datum/action/cooldown/changeling_hunter
	icon_icon = 'icons/mob/actions/actions_changeling.dmi'
	background_icon_state = "bg_changeling"
	check_flags = AB_CHECK_ALIVE | AB_CHECK_CONSCIOUS | AB_CHECK_STUN

/datum/action/cooldown/changeling_hunter/IsAvailable()
	return ..() && istype(owner, /mob/living/simple_animal/hostile/changeling_hunter) && isturf(owner.loc)

/datum/action/cooldown/changeling_hunter/Remove(mob/remove_from)
	if(remove_from?.click_intercept == src)
		remove_from.click_intercept = null
	STOP_PROCESSING(SSfastprocess, src)
	return ..()

/datum/action/cooldown/changeling_hunter/scent
	name = "Blood Scent"
	desc = "Втягиваем воздух. За двенадцать шагов мы чуем свежую кровь даже сквозь стены и знаем, куда идти за ближайшим раненым."
	button_icon_state = "augmented_eyesight"
	cooldown_time = 8 SECONDS

/datum/action/cooldown/changeling_hunter/scent/Activate(atom/target)
	StartCooldown()
	var/mob/living/carbon/human/prey
	var/nearest = HUNTER_SCENT_RANGE + 1
	for(var/mob/living/carbon/human/candidate in range(HUNTER_SCENT_RANGE, owner))
		if(!isturf(candidate.loc) || candidate.stat == DEAD || !candidate.blood_volume || candidate.getBruteLoss() <= 0)
			continue
		var/distance = get_dist(owner, candidate)
		if(distance < nearest)
			prey = candidate
			nearest = distance
	if(!prey)
		to_chat(owner, span_notice("Мы не чуем свежей крови."))
	else if(!nearest)
		to_chat(owner, span_boldnotice("Добыча прямо под нами!"))
	else
		to_chat(owner, span_boldnotice("След ведёт на [dir2text_ru(get_dir(owner, prey))]. До добычи [nearest] [ru_plural(nearest, "шаг", "шага", "шагов")]."))
	return TRUE

/datum/action/cooldown/changeling_hunter/echo
	name = "Hunter's Howl"
	desc = "Наш вой слышно за двадцать шагов. На три секунды эхо выдаёт нам, где прячется добыча, даже за толстыми стенами."
	button_icon_state = "resonant_shriek"
	cooldown_time = 30 SECONDS

/datum/action/cooldown/changeling_hunter/echo/Activate(atom/target)
	var/mob/living/simple_animal/hostile/changeling_hunter/hunter = owner
	if(!hunter.client)
		return FALSE
	StartCooldown()
	var/turf/origin = hunter.loc
	// На предельной дистанции обычное затухание снижает громкость до нуля.
	playsound(origin, 'modular_bluemoon/sound/creatures/hunter_echo.ogg', 90, FALSE, extrarange = HUNTER_ECHO_RANGE - SOUND_RANGE, falloff_exponent = 0.5, distance_multiplier = 0.9, local_only = TRUE)
	var/list/nearby = SSspatial_grid.orthogonal_range_search(origin, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS, HUNTER_ECHO_RANGE)
	var/list/markers = list()
	var/list/directions = list()
	for(var/mob/living/prey in nearby)
		if(prey == hunter || !prey.client || prey.stat == DEAD || prey.invisibility > hunter.see_invisible)
			continue
		var/turf/location = get_turf(prey)
		if(!location || location.z != origin.z || get_dist(origin, location) > HUNTER_ECHO_RANGE)
			continue
		var/bearing = dir2text_ru(get_dir(origin, location)) || "рядом"
		directions[bearing]++
		// Привязка к исходной клетке показывает разовый отклик за стеной, не отслеживая цель.
		var/image/marker = image('modular_bluemoon/icons/obj/heretic_echo_effects.dmi', origin, "echo_wave", ABOVE_LIGHTING_LAYER)
		marker.plane = ABOVE_LIGHTING_PLANE
		marker.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
		marker.pixel_x = (location.x - origin.x) * world.icon_size
		marker.pixel_y = (location.y - origin.y) * world.icon_size
		markers += marker
	if(!length(markers))
		to_chat(hunter, span_notice("Вой стихает. Мы никого не слышим."))
		return TRUE
	flick_overlay(markers, list(hunter.client), HUNTER_ECHO_DURATION)
	var/list/report = list()
	for(var/bearing in directions)
		report += "[bearing]: [directions[bearing]]"
	to_chat(hunter, span_boldnotice("Мы различаем [length(markers)] [ru_plural(length(markers), "отклик", "отклика", "откликов")] ([jointext(report, "; ")])."))
	return TRUE

#undef HUNTER_ECHO_RANGE
#undef HUNTER_ECHO_DURATION

/datum/action/cooldown/changeling_hunter/pounce
	name = "Predatory Pounce"
	desc = "С шести шагов бросаемся на добычу и сбиваем её с ног. На полсекунды теряем равновесие, затем впиваемся когтями и оглушаем жертву. Если не разжать хватку две секунды, можем разорвать её на части."
	button_icon_state = "strained_muscles"
	click_to_activate = TRUE
	cooldown_time = HUNTER_POUNCE_COOLDOWN

/datum/action/cooldown/changeling_hunter/pounce/Activate(atom/target)
	var/mob/living/simple_animal/hostile/changeling_hunter/hunter = owner
	var/turf/destination = get_turf(target)
	if(!destination || destination == hunter.loc || destination.z != hunter.z || !(destination in view(HUNTER_POUNCE_RANGE, hunter)))
		to_chat(hunter, span_warning("Нам нужно видеть, куда прыгать. Дальше шести шагов мы не прыгнем."))
		return FALSE
	if(!hunter.enter_charge(destination))
		to_chat(hunter, span_warning("Сейчас мы не можем оттолкнуться."))
		return FALSE
	StartCooldown()
	hunter.visible_message(span_warning("[hunter] напрягает мышцы перед броском!"), span_notice("Мы готовимся к броску."))
	return TRUE

/mob/living/simple_animal/hostile/changeling_hunter/handle_charge_target(atom/target)
	. = ..()
	if(. && !QDELETED(src))
		playsound(src, 'modular_bluemoon/sound/creatures/hunter_pounce.ogg', 80, FALSE)

/mob/living/simple_animal/hostile/changeling_hunter/on_charge_hit(mob/living/victim)
	. = ..()
	if(QDELETED(victim) || victim.stat == DEAD || (victim.status_flags & GODMODE))
		return
	Stun(HUNTER_POUNCE_STUN, ignore_canstun = TRUE)
	addtimer(CALLBACK(src, PROC_REF(finish_pounce), WEAKREF(victim)), HUNTER_POUNCE_STUN)
	log_combat(src, victim, "атаковал в прыжке")
	victim.apply_damage(HUNTER_POUNCE_DAMAGE, BRUTE)

/mob/living/simple_animal/hostile/changeling_hunter/proc/can_finish_pounce(mob/living/victim)
	if(QDELETED(src) || incapacitated() || !isturf(loc))
		return FALSE
	return !QDELETED(victim) && victim.stat != DEAD && !(victim.status_flags & GODMODE) && isturf(victim.loc) && Adjacent(victim)

/mob/living/simple_animal/hostile/changeling_hunter/proc/finish_pounce(datum/weakref/victim_ref)
	// Подсистема статусов может снять истёкший стан позже таймера. Продлённый стан не трогаем.
	var/datum/status_effect/incapacitating/stun/stun_effect = IsStun()
	if(stun_effect && stun_effect.duration != -1 && stun_effect.duration <= world.time)
		SetStun(0, ignore_canstun = TRUE)
	var/mob/living/victim = victim_ref.resolve()
	if(!can_finish_pounce(victim))
		return
	victim.visible_message(span_danger("[src] вонзает когти в [victim], пытаясь разорвать добычу!"), span_userdanger("[src] впивается в нас когтями и тянет в разные стороны!"))
	playsound(victim, 'sound/weapons/bladeslice.ogg', 65, TRUE)
	playsound(victim, pick('sound/misc/desceration-01.ogg', 'sound/misc/desceration-02.ogg'), 80, TRUE)
	var/datum/status_effect/incapacitating/stun/previous_stun = victim.IsStun()
	var/previous_end = previous_stun?.duration
	var/datum/status_effect/incapacitating/stun/grip
	if(previous_end != -1)
		grip = victim.Stun(HUNTER_FINISH_TIME * cached_multiplicative_actions_slowdown)
	var/grip_end = grip?.duration
	var/completed = do_after(src, HUNTER_FINISH_TIME, victim, extra_checks = CALLBACK(src, PROC_REF(can_finish_pounce), victim))
	// Восстанавливаем прежний срок, только если за время захвата стан не продлили и не заменили.
	if(!QDELETED(victim) && !QDELETED(grip) && victim.IsStun() == grip && grip.duration == grip_end && grip_end != previous_end)
		if(previous_end > world.time)
			grip.duration = previous_end
		else
			qdel(grip)
	if(!completed || !can_finish_pounce(victim))
		return
	if(!prob(HUNTER_FINISH_CHANCE))
		to_chat(src, span_warning("Добыча выскальзывает из наших когтей."))
		return
	victim.visible_message(span_danger("[src] разрывает [victim] на части!"), span_userdanger("Когти разрывают нас на части!"))
	log_combat(src, victim, "разорвал на части после броска")
	victim.gib()

#undef HUNTER_POUNCE_DAMAGE
#undef HUNTER_POUNCE_STUN
#undef HUNTER_FINISH_TIME
#undef HUNTER_FINISH_CHANCE

/datum/action/cooldown/changeling_hunter/slam
	name = "Ground Slam"
	desc = "Со всей силы бьём по полу. Тех, кто стоит вплотную к нам, оглушает на полторы секунды и отбрасывает на три шага."
	button_icon_state = "gauntlets"
	cooldown_time = 18 SECONDS

/datum/action/cooldown/changeling_hunter/slam/Activate(atom/target)
	var/mob/living/simple_animal/hostile/changeling_hunter/hunter = owner
	if(!hunter.has_gravity() || hunter.throwing || hunter.charge_windup_timer || isspaceturf(hunter.loc))
		to_chat(hunter, span_warning("Для удара нужно твёрдо стоять на земле."))
		return FALSE
	StartCooldown()
	hunter.visible_message(span_danger("[hunter] с грохотом бьёт по земле!"), span_notice("Мы отбрасываем всех вокруг!"))
	playsound(hunter, 'sound/weapons/slam.ogg', 90, TRUE)
	for(var/mob/living/victim in oview(1, hunter))
		if(!isturf(victim.loc) || victim.anchored || victim.buckled || victim.stat == DEAD || !hunter.Adjacent(victim))
			continue
		victim.Stun(HUNTER_SLAM_STUN)
		var/turf/destination = get_edge_target_turf(victim, get_dir(hunter, victim))
		if(destination && victim.safe_throw_at(destination, HUNTER_SLAM_DISTANCE, 1, hunter, spin = FALSE, gentle = TRUE))
			log_combat(hunter, victim, "отбросил ударом по земле")
	return TRUE

/datum/action/cooldown/changeling_hunter/spit
	click_to_activate = TRUE
	var/projectile_path

/datum/action/cooldown/changeling_hunter/spit/toxic
	name = "Toxic Spit"
	desc = "Набираем в пасть густой яд. Одним плевком мы можем отравить добычу за семь шагов от нас."
	button_icon_state = "biodegrade"
	cooldown_time = 30 SECONDS
	projectile_path = /obj/item/projectile/hunter_spit/toxic

/datum/action/cooldown/changeling_hunter/spit/blinding
	name = "Blinding Spit"
	desc = "Плюём едкой слюной в добычу с семи шагов. На время у неё всё расплывается перед глазами."
	button_icon_state = "sting_blind"
	cooldown_time = 35 SECONDS
	projectile_path = /obj/item/projectile/hunter_spit/blinding

/datum/action/cooldown/changeling_hunter/spit/sedative
	name = "Sedative Spit"
	desc = "Подпускаем добычу на семь шагов и плюём в неё снотворным. Сон длится не дольше четырёх секунд."
	button_icon_state = "sting_cryo"
	cooldown_time = 45 SECONDS
	projectile_path = /obj/item/projectile/hunter_spit/sedative

/datum/action/cooldown/changeling_hunter/spit/Activate(atom/target)
	var/mob/living/simple_animal/hostile/changeling_hunter/hunter = owner
	var/turf/destination = get_turf(target)
	if(!destination || destination == hunter.loc || destination.z != hunter.z || !(destination in view(HUNTER_SPIT_RANGE, hunter)))
		to_chat(hunter, span_warning("Нам нужно видеть цель и подобраться к ней хотя бы на семь шагов."))
		return FALSE
	if(!hunter.CheckActionCooldown(CLICK_CD_CLICK_ABILITY))
		return FALSE
	hunter.DelayNextAction(CLICK_CD_CLICK_ABILITY)
	StartCooldown()
	hunter.setDir(get_dir(hunter, destination))
	playsound(hunter, 'sound/creatures/terrorspiders/spit2.ogg', 60, TRUE)
	var/obj/item/projectile/hunter_spit/spit = new projectile_path(hunter.loc)
	spit.firer = hunter
	spit.preparePixelProjectile(target, hunter)
	spit.fire()
	return TRUE

/obj/item/projectile/hunter_spit
	icon_state = "neurotoxin"
	damage = 0
	damage_type = TOX
	flag = BIO
	range = HUNTER_SPIT_RANGE
	wound_bonus = CANT_WOUND
	bare_wound_bonus = CANT_WOUND
	hitsound = 'sound/effects/splat.ogg'
	hitsound_wall = 'sound/effects/splat.ogg'

/obj/item/projectile/hunter_spit/toxic
	name = "toxic spit"
	damage = 25

/obj/item/projectile/hunter_spit/blinding
	name = "blinding spit"
	eyeblur = 12

/obj/item/projectile/hunter_spit/sedative
	name = "sedative spit"

/obj/item/projectile/hunter_spit/sedative/on_hit(atom/target, blocked = FALSE, pierce_hit)
	. = ..()
	if(. == BULLET_ACT_HIT && iscarbon(target) && blocked < 100)
		var/mob/living/carbon/victim = target
		victim.Sleeping(4 SECONDS * (1 - blocked / 100))

#undef HUNTER_SPIT_RANGE
#undef HUNTER_POUNCE_RANGE
#undef HUNTER_POUNCE_COOLDOWN
#undef HUNTER_SCENT_RANGE
#undef HUNTER_SLAM_DISTANCE
#undef HUNTER_SLAM_STUN

// У обычных животных поджог заглушён в simple_animal, поэтому охотник горит как живой моб:
// без этого on_fire никогда не поднимается, и регенерация Апекса не блокируется огнём.
/mob/living/simple_animal/hostile/changeling_hunter/IgniteMob()
	if(fire_stacks > 0 && !on_fire)
		on_fire = 1
		wake_life()
		visible_message(span_warning("[src] вспыхивает!"), span_userdanger("Вы горите!"))
		new/obj/effect/dummy/lighting_obj/moblight/fire(src)
		throw_alert(FIRE, /atom/movable/screen/alert/fire)
		update_fire()
		SEND_SIGNAL(src, COMSIG_LIVING_IGNITED, src)
		return TRUE
	return FALSE

/mob/living/simple_animal/hostile/changeling_hunter/ExtinguishMob()
	if(on_fire)
		on_fire = 0
		fire_stacks = 0
		for(var/obj/effect/dummy/lighting_obj/moblight/fire/fire_effect in src)
			qdel(fire_effect)
		clear_alert("fire")
		SEND_SIGNAL(src, COMSIG_CLEAR_MOOD_EVENT, "on_fire")
		SEND_SIGNAL(src, COMSIG_LIVING_EXTINGUISHED, src)
		update_fire()

/mob/living/simple_animal/hostile/changeling_hunter/handle_fire()
	if(fire_stacks < 0)
		fire_stacks = min(0, fire_stacks + 1)
	if(!on_fire)
		return TRUE
	if(fire_stacks > 0)
		adjust_fire_stacks(-0.1)
	else
		ExtinguishMob()
		return
	var/datum/gas_mixture/air = loc.return_air()
	if(!air || !air.get_moles(GAS_O2, 1))
		ExtinguishMob()
		return
	var/turf/location = get_turf(src)
	location.hotspot_expose(700, 10, 1)

/mob/living/simple_animal/hostile/changeling_hunter/BiologicalLife(seconds, times_fired)
	. = ..()
	if(stat == DEAD || !heal_per_second || health >= maxHealth)
		return
	var/datum/antagonist/changeling/ling = mind?.has_antag_datum(/datum/antagonist/changeling)
	if(ling?.evolution_fire_blocks_healing(src))
		return
	adjustBruteLoss(-heal_per_second * seconds)

/mob/living/simple_animal/hostile/changeling_hunter/proc/release_stored_changeling(apply_penalty)
	if(QDELETED(stored_changeling) || !mind)
		return FALSE
	var/mob/living/carbon/human/host = stored_changeling
	host.forceMove(get_turf(src))
	host.status_flags &= ~GODMODE
	if(apply_penalty)
		host.adjustBruteLoss(25)
	mind.transfer_to(host)
	stored_changeling = null
	return TRUE

/mob/living/simple_animal/hostile/changeling_hunter/gib(no_brain, no_organs, no_bodyparts, datum/explosion/was_explosion, drop_items = FALSE)
	release_stored_changeling(TRUE)
	return ..()

/mob/living/simple_animal/hostile/changeling_hunter/death(gibbed)
	. = ..()
	update_appearance(UPDATE_OVERLAYS)
	addtimer(CALLBACK(src, PROC_REF(final_burst)), 3 SECONDS)

/mob/living/simple_animal/hostile/changeling_hunter/proc/final_burst()
	if(QDELETED(src))
		return
	var/mob/living/carbon/human/host = stored_changeling
	if(release_stored_changeling(TRUE))
		host.Paralyze(2 SECONDS)
		host.visible_message(span_warning("Из расколотого панциря вырывается [host]!"))
		spawn_gibs()
		qdel(src)
	else
		spawn_gibs()
		qdel(src)

/datum/action/innate/changeling_hunter_revert
	name = "Re-form Hunter Shell"
	desc = "Втягиваем когти и сбрасываем хитин, чтобы снова сойти за человека."
	icon_icon = 'icons/mob/actions/actions_changeling.dmi'
	button_icon_state = "human_form"

/datum/action/innate/changeling_hunter_revert/Trigger()
	if(!IsAvailable())
		return FALSE
	return Activate()

/datum/action/innate/changeling_hunter_revert/Activate()
	var/mob/living/simple_animal/hostile/changeling_hunter/hunter = owner
	if(!istype(hunter) || !hunter.stored_changeling)
		return FALSE
	if(hunter.stat == DEAD)
		to_chat(owner, span_warning("Панцирь мёртв. Человеческое тело вырвется само."))
		return FALSE
	if(hunter.stored_changeling.stat == DEAD)
		to_chat(owner, span_warning("Человеческое тело мертво. Нам некуда возвращаться."))
		return FALSE
	if(world.time < hunter.transformed_time + hunter.revert_delay)
		var/seconds_left = round((hunter.transformed_time + hunter.revert_delay - world.time) / (1 SECONDS))
		to_chat(owner, span_warning("Панцирь ещё не поддаётся. Нужно подождать [seconds_left] [ru_plural(seconds_left, "секунду", "секунды", "секунд")]."))
		return FALSE
	hunter.visible_message(span_warning("[hunter] втягивает когти. Хитин лопается и осыпается на пол!"))
	var/mob/living/carbon/human/host = hunter.stored_changeling
	if(!hunter.release_stored_changeling(FALSE))
		return FALSE
	host.Stun(10)
	qdel(hunter)
	return TRUE
