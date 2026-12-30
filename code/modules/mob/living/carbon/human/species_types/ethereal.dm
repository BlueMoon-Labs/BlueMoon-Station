#define ETHEREAL_COLORS list("#00ffff", "#ffc0cb", "#9400D3", "#4B0082", "#0000FF", "#00FF00", "#FFFF00", "#FF7F00", "#FF0000")

/datum/species/ethereal
	name = "Ethereal"
	id = SPECIES_ETHEREAL
	attack_verb = "burn"
	attack_sound = 'sound/weapons/etherealhit.ogg'
	miss_sound = 'sound/weapons/etherealmiss.ogg'
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/ethereal
	exotic_blood = /datum/reagent/consumable/liquidelectricity //Liquid Electricity. fuck you think of something better gamer
	siemens_coeff = 0.5 //They thrive on energy
	brutemod = 1.25 //They're weak to punches
	attack_type = BURN //burn bish
	damage_overlay_type = "" //We are too cool for regular damage overlays
	species_traits = list(MUTCOLORS, HAIR, HAS_FLESH, HAS_BONE) // i mean i guess they have blood so they can have wounds too
	species_language_holder = /datum/language_holder/ethereal
	inherent_traits = list(TRAIT_NOHUNGER, TRAIT_NOTHIRST)
	sexes = FALSE
	toxic_food = NONE
	hair_color = "mutcolor"
	hair_alpha = 140
	species_signals = list(
		COMSIG_ATOM_EMAG_ACT = PROC_REF(on_emag_act),
		COMSIG_LIVING_LIGHT_DISRUPTION = PROC_REF(on_light_disruption),
		COMSIG_CARBON_REAGENT_SHOCK = PROC_REF(on_reagent_shock),
		COMSIG_ATOM_EMP_ACT = PROC_REF(on_emp_act),
		COMSIG_LIVING_POWER_CAPABILITIES = PROC_REF(on_power_query),
		COMSIG_CARBON_NUTRITION_MOOD = PROC_REF(on_nutrition_mood),
		COMSIG_MOB_ORGAN_REMOVE = PROC_REF(on_storage_removed),
	)
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/ethereal),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/ethereal),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs/ethereal),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/ethereal),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/ethereal),
		),
	)
	var/current_color
	var/r1
	var/g1
	var/b1
	var/static/r2 = 237
	var/static/g2 = 164
	var/static/b2 = 149
	// У импульсов разной силы независимые сроки восстановления света.
	var/list/emp_timers
	var/emag_timer
	var/color_timer
	var/tmp/datum/body_store/discharging
	var/tmp/mutable_appearance/discharge_sparks

/datum/species/ethereal/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	. = ..()
	if(!ishuman(C) || !is_active_on(C))
		return
	var/mob/living/carbon/human/body = C
	// Неполный или повторно экранированный цвет может прийти и из предпросмотра.
	default_color = "#" + sanitize_hexcolor(body.dna.features["mcolor"], 6, FALSE)
	r1 = GETREDPART(default_color)
	g1 = GETGREENPART(default_color)
	b1 = GETBLUEPART(default_color)
	spec_updatehealth(body)

/datum/species/ethereal/on_species_loss(mob/living/carbon/human/C, datum/species/new_species, pref_load)
	. = ..()
	for(var/strength in emp_timers)
		deltimer(emp_timers[strength])
	emp_timers = null
	deltimer(emag_timer)
	emag_timer = null
	deltimer(color_timer)
	color_timer = null
	cancel_discharge(C)
	if(!QDELETED(C))
		C.clear_alert("ethereal_charge")
		C.clear_alert("ethereal_overcharge")
		SEND_SIGNAL(C, COMSIG_CLEAR_MOOD_EVENT, "charge")

/datum/species/ethereal/random_name(gender, unique, lastname)
	return unique ? random_unique_ethereal_name() : ethereal_name()

/datum/species/ethereal/spec_updatehealth(mob/living/carbon/human/H)
	. = ..()
	if(!is_active_on(H))
		return
	if(H.stat != DEAD && !length(emp_timers))
		var/healthpercent = max(H.health, 0) / 100
		if(!emag_timer)
			current_color = rgb(r2 + ((r1-r2)*healthpercent), g2 + ((g1-g2)*healthpercent), b2 + ((b1-b2)*healthpercent))
		fixed_mut_color = copytext_char(current_color, 2)
		set_species_glow(H, 1 + (2 * healthpercent), 1 + healthpercent, current_color)
	else
		fixed_mut_color = rgb(128,128,128)
		set_species_glow(H, 0, 0, current_color)
	if(is_active_on(H))
		H.update_body()

/datum/species/ethereal/proc/on_light_disruption(mob/living/carbon/body, atom/source)
	SIGNAL_HANDLER
	if(is_active_on(body))
		return COMPONENT_LIGHT_TRIGGERS_EMP

/datum/species/ethereal/proc/on_reagent_shock(mob/living/carbon/body, datum/reagent/chem)
	SIGNAL_HANDLER
	if(is_active_on(body) && istype(chem, /datum/reagent/consumable/liquidelectricity))
		return COMPONENT_BLOCK_REAGENT_SHOCK

/datum/species/ethereal/proc/on_emp_act(mob/living/carbon/human/H, severity)
	SIGNAL_HANDLER
	if(!is_active_on(H))
		return
	var/strength = "[severity]"
	var/timer_id = addtimer(CALLBACK(src, PROC_REF(stop_emp), H, strength), (severity / 5) SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE | TIMER_STOPPABLE)
	LAZYSET(emp_timers, strength, timer_id)
	spec_updatehealth(H)
	if(is_active_on(H))
		to_chat(H, span_notice("Сияние вашего тела гаснет."))

/datum/species/ethereal/proc/stop_emp(mob/living/carbon/human/H, strength)
	if(!emp_timers?[strength])
		return
	LAZYREMOVE(emp_timers, strength)
	if(length(emp_timers) || !is_active_on(H))
		return
	spec_updatehealth(H)
	if(is_active_on(H) && H.stat != DEAD)
		to_chat(H, span_notice("Ваше тело снова сияет. Вы чувствуете прилив сил."))

/datum/species/ethereal/proc/on_emag_act(mob/living/carbon/human/H, mob/user)
	SIGNAL_HANDLER
	if(emag_timer || !is_active_on(H))
		return
	emag_timer = addtimer(CALLBACK(src, PROC_REF(stop_emag), H), 30 SECONDS, TIMER_STOPPABLE)
	if(user)
		to_chat(user, span_notice("Вы касаетесь картой спины [H]."))
	H.visible_message(span_danger("[H] начинает переливаться всеми цветами радуги!"))
	handle_emag(H)

/datum/species/ethereal/proc/handle_emag(mob/living/carbon/human/H)
	color_timer = null
	if(!emag_timer || !is_active_on(H))
		return
	current_color = pick(ETHEREAL_COLORS)
	spec_updatehealth(H)
	if(emag_timer && is_active_on(H))
		color_timer = addtimer(CALLBACK(src, PROC_REF(handle_emag), H), 0.5 SECONDS, TIMER_STOPPABLE)

/datum/species/ethereal/proc/stop_emag(mob/living/carbon/human/H)
	emag_timer = null
	deltimer(color_timer)
	color_timer = null
	if(!is_active_on(H))
		return
	spec_updatehealth(H)
	if(is_active_on(H))
		H.visible_message(span_notice("[H] перестаёт мерцать и возвращается к обычному цвету."))

/datum/species/ethereal/proc/on_power_query(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(is_active_on(body))
		return POWER_CAP_CHANNEL

/datum/species/ethereal/proc/on_nutrition_mood(mob/living/carbon/body, datum/component/mood/mood)
	SIGNAL_HANDLER
	var/datum/body_store/storage = find_body_store(body, COMSIG_CARBON_BIOELECTRIC_STORAGE)
	if(!is_active_on(body) || QDELETED(mood))
		return
	switch(storage?.amount || ETHEREAL_CHARGE_NONE)
		if(ETHEREAL_CHARGE_NONE to ETHEREAL_CHARGE_LOWPOWER)
			mood.add_event(null, "charge", /datum/mood_event/decharged)
		if(ETHEREAL_CHARGE_LOWPOWER to ETHEREAL_CHARGE_NORMAL)
			mood.add_event(null, "charge", /datum/mood_event/lowpower)
		if(ETHEREAL_CHARGE_NORMAL to ETHEREAL_CHARGE_ALMOSTFULL)
			mood.clear_event(null, "charge")
		if(ETHEREAL_CHARGE_ALMOSTFULL to ETHEREAL_CHARGE_FULL)
			mood.add_event(null, "charge", /datum/mood_event/charged)
		if(ETHEREAL_CHARGE_FULL to ETHEREAL_CHARGE_OVERLOAD)
			mood.add_event(null, "charge", /datum/mood_event/overcharged)
		if(ETHEREAL_CHARGE_OVERLOAD to ETHEREAL_CHARGE_DANGEROUS)
			mood.add_event(null, "charge", /datum/mood_event/supercharged)

// При обычном TRAIT_NOHUNGER эта ветвь недоступна.
/datum/species/ethereal/on_hunger_satisfied(mob/living/carbon/human/body)
	var/datum/body_store/storage = find_body_store(body, COMSIG_CARBON_BIOELECTRIC_STORAGE)
	var/charge = storage?.amount || ETHEREAL_CHARGE_NONE
	if(is_active_on(body) && charge <= ETHEREAL_CHARGE_NORMAL)
		body.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/hunger, multiplicative_slowdown = 1.5 * (1 - charge / ETHEREAL_CHARGE_FULL))

/datum/species/ethereal/spec_life(mob/living/carbon/human/H)
	. = ..()
	if(!is_active_on(H) || H.stat == DEAD)
		return
	var/datum/body_store/storage = find_body_store(H, COMSIG_CARBON_BIOELECTRIC_STORAGE)
	if(!is_active_on(H) || H.stat == DEAD)
		return
	var/charge = storage?.amount || ETHEREAL_CHARGE_NONE
	brutemod = initial(brutemod)
	if(charge > ETHEREAL_CHARGE_NORMAL)
		H.clear_alert("ethereal_charge")
	if(charge < ETHEREAL_CHARGE_FULL)
		H.clear_alert("ethereal_overcharge")
	switch(charge)
		if(ETHEREAL_CHARGE_NONE)
			H.throw_alert("ethereal_charge", /atom/movable/screen/alert/etherealcharge, 3)
		if(ETHEREAL_CHARGE_NONE to ETHEREAL_CHARGE_LOWPOWER)
			H.throw_alert("ethereal_charge", /atom/movable/screen/alert/etherealcharge, 2)
			if(H.health > 10.5)
				apply_damage(0.65, TOX, null, null, H)
			brutemod = 1.75
		if(ETHEREAL_CHARGE_LOWPOWER to ETHEREAL_CHARGE_NORMAL)
			H.throw_alert("ethereal_charge", /atom/movable/screen/alert/etherealcharge, 1)
			brutemod = 1.5
		if(ETHEREAL_CHARGE_FULL to ETHEREAL_CHARGE_OVERLOAD)
			H.throw_alert("ethereal_overcharge", /atom/movable/screen/alert/ethereal_overcharge, 1)
			apply_damage(0.2, TOX, null, null, H)
			brutemod = 1.5
		if(ETHEREAL_CHARGE_OVERLOAD to ETHEREAL_CHARGE_DANGEROUS)
			H.throw_alert("ethereal_overcharge", /atom/movable/screen/alert/ethereal_overcharge, 2)
			apply_damage(0.65, TOX, null, null, H)
			brutemod = 1.75
			if(!discharge_sparks && prob(10) && is_active_on(H))
				INVOKE_ASYNC(src, PROC_REF(discharge_process), H, storage)

/datum/species/ethereal/proc/on_storage_removed(mob/living/carbon/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(discharging && (QDELETED(discharging) || discharging.provider == organ))
		cancel_discharge(body)

/datum/species/ethereal/proc/cancel_discharge(mob/living/carbon/body)
	var/mutable_appearance/sparks = discharge_sparks
	discharge_sparks = null
	discharging = null
	if(sparks && !QDELETED(body))
		body.cut_overlay(sparks)

/datum/species/ethereal/proc/discharge_process(mob/living/carbon/human/H, datum/body_store/storage)
	if(discharge_sparks || !is_active_on(H) || QDELETED(storage) || !storage.connected_to(H))
		return
	var/mutable_appearance/sparks = mutable_appearance('icons/effects/effects.dmi', "electricity", EFFECTS_LAYER)
	discharging = storage
	discharge_sparks = sparks
	H.add_overlay(sparks)
	to_chat(H, span_warning("Вы начинаете терять контроль над зарядом!"))
	H.visible_message(span_danger("Вокруг [H] начинают сыпаться искры!"))
	var/completed = do_after(H, 5 SECONDS, timed_action_flags = IGNORE_USER_LOC_CHANGE | IGNORE_HELD_ITEM | IGNORE_INCAPACITATED)
	// При повторной установке того же предмета новый разряд уже владеет своим эффектом.
	if(discharge_sparks != sparks)
		return
	cancel_discharge(H)
	if(!completed || !is_active_on(H) || QDELETED(storage) || storage != find_body_store(H, COMSIG_CARBON_BIOELECTRIC_STORAGE) || !is_active_on(H))
		return
	H.flash_lighting_fx(5, 7, current_color)
	playsound(H, 'sound/magic/lightningshock.ogg', 100, TRUE, extrarange = 5)
	tesla_zap(H, 2, storage.amount * 50, ZAP_OBJ_DAMAGE | ZAP_ALLOW_DUPLICATES)
	if(!is_active_on(H) || QDELETED(storage) || !storage.connected_to(H))
		return
	storage.adjust(H, ETHEREAL_CHARGE_FULL - storage.amount)
	to_chat(H, span_warning("Вы с силой сбрасываете накопленный заряд!"))
	H.visible_message(span_danger("От [H] во все стороны бьют молнии!"))
	if(prob(10))
		H.ForceContractDisease(new /datum/disease/heart_failure)
		if(!is_active_on(H))
			return
		to_chat(H, span_userdanger("Кажется, ваше сердце на секунду остановилось…"))
		H.playsound_local(H, 'sound/effects/singlebeat.ogg', 100, FALSE)
	if(is_active_on(H))
		H.Paralyze(10 SECONDS)

#undef ETHEREAL_COLORS
