// Все три формы сохраняют собственных родителей, язык и сопротивления.
/datum/species/proc/on_undead_gain(mob/living/carbon/body, datum/species/gained)
	SIGNAL_HANDLER
	if(gained == src && is_active_on(body))
		body.set_screwyhud(SCREWYHUD_HEALTHY, src)

/datum/species/proc/on_undead_life(mob/living/carbon/human/body, delta_time, times_fired)
	SIGNAL_HANDLER
	if(!is_active_on(body) || body.stat == DEAD)
		return
	spec_life(body)
	if(is_active_on(body) && body.stat != DEAD)
		body.set_screwyhud(SCREWYHUD_HEALTHY, src)
		body.adjustStaminaLoss(-5)

/datum/species/mammal/undead
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/zombie),
			),
			ORGAN_SLOT_ZOMBIE = new /datum/organ_socket/organ(/obj/item/organ/infection/undead/mammal, regenerates = FALSE),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/decayed_heart),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
			),
		),
	)
// takes 30% more damage but doesn't crit
	id = SPECIES_UMAMMAL
	name = "Undead Anthropomorph"
	exotic_bloodtype = "U"
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/zombie
	liked_food = GROSS | MEAT | RAW
	disliked_food = NONE
	blacklisted = 1
	say_mod = "moans"
	speedmod = 1.3
	armor = -0.3
	coldmod = 0.67
	cold_offset = SYNTH_COLD_OFFSET
	wings_icons = SPECIES_WINGS_SKELETAL
	species_traits = list(DRINKSBLOOD,NOZOMBIE,NOTRANSSTING,MUTCOLORS,EYECOLOR,LIPS,HAIR,HORNCOLOR,WINGCOLOR,CAN_SCAR,HAS_FLESH,HAS_BONE)
	inherent_traits = list(TRAIT_NOPULSE,TRAIT_STABLEHEART,TRAIT_NOBREATH,TRAIT_RESISTLOWPRESSURE,TRAIT_RADIMMUNE,TRAIT_EASYDISMEMBER,TRAIT_LIMBATTACHMENT,TRAIT_NOSOFTCRIT,TRAIT_FAKEDEATH)
	inherent_biotypes = MOB_UNDEAD|MOB_HUMANOID|MOB_BEAST


	species_category = SPECIES_CATEGORY_UNDEAD

	species_signals = list(
		COMSIG_SPECIES_GAIN = PROC_REF(on_undead_gain),
		COMSIG_CARBON_POST_BIOLOGY = PROC_REF(on_undead_life),
	)

/datum/species/insect/undead
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/decayed),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/zombie),
			),
			ORGAN_SLOT_ZOMBIE = new /datum/organ_socket/organ(/obj/item/organ/infection/undead/insect, regenerates = FALSE),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/decayed_heart),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/insect),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/insect),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
			),
		),
	)
// Lighter than other zombies. Spaceproofed
	id = SPECIES_UINSECT
	name = "Undead Insect"
	exotic_bloodtype = "U"
	exotic_blood_color = BLOOD_COLOR_BUG
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/zombie
	liked_food = GROSS | MEAT | RAW
	disliked_food = NONE
	blacklisted = 1
	say_mod = "moans"
	speedmod = 1.2
	coldmod = 0.67
	cold_offset = SYNTH_COLD_OFFSET
	species_traits = list(DRINKSBLOOD,NOZOMBIE,NOTRANSSTING,MUTCOLORS,EYECOLOR,LIPS,HAIR,HORNCOLOR,WINGCOLOR,CAN_SCAR,HAS_FLESH,HAS_BONE)
	inherent_traits = list(TRAIT_NOPULSE,TRAIT_STABLEHEART,TRAIT_NOBREATH,TRAIT_RESISTLOWPRESSURE,TRAIT_RADIMMUNE,TRAIT_EASYDISMEMBER,TRAIT_LIMBATTACHMENT,TRAIT_FAKEDEATH)
	inherent_biotypes = MOB_UNDEAD|MOB_HUMANOID|MOB_BUG


	species_category = SPECIES_CATEGORY_UNDEAD

	species_signals = list(
		COMSIG_SPECIES_GAIN = PROC_REF(on_undead_gain),
		COMSIG_CARBON_POST_BIOLOGY = PROC_REF(on_undead_life),
	)

/datum/species/lizard/undead
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/zombie),
			),
			ORGAN_SLOT_ZOMBIE = new /datum/organ_socket/organ(/obj/item/organ/infection/undead/lizard, regenerates = FALSE),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/decayed_heart),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/lizard),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/lizard),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
				ORGAN_SLOT_TAIL = new /datum/organ_socket/organ(/obj/item/organ/tail/lizard),
			),
		),
	)
// heavy and lumbering. 20%less brute/33%less burn. Slow and weak to the cold
	id = SPECIES_GLIZZY
	name = "Undead Lizard"
	exotic_bloodtype = "U"
	exotic_blood_color = BLOOD_COLOR_LIZARD
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/zombie
	liked_food = GROSS | MEAT | RAW
	blacklisted = 1
	say_mod = "moans"
	speedmod = 1.3
	brutemod = 0.8
	burnmod = 0.67 //They are fire retardant... because they can't have fire breath
	species_traits = list(DRINKSBLOOD,NOZOMBIE,NOTRANSSTING,MUTCOLORS,EYECOLOR,LIPS,HAIR,HORNCOLOR,WINGCOLOR,CAN_SCAR,HAS_FLESH,HAS_BONE)
	inherent_traits = list(TRAIT_NOPULSE,TRAIT_STABLEHEART,TRAIT_NOBREATH,TRAIT_RESISTHEAT,TRAIT_RESISTHIGHPRESSURE,TRAIT_RADIMMUNE,TRAIT_EASYDISMEMBER,TRAIT_LIMBATTACHMENT,TRAIT_NOHARDCRIT,TRAIT_FAKEDEATH)
	inherent_biotypes = MOB_UNDEAD|MOB_HUMANOID|MOB_REPTILE


	species_category = SPECIES_CATEGORY_UNDEAD

	species_signals = list(
		COMSIG_SPECIES_GAIN = PROC_REF(on_undead_gain),
		COMSIG_CARBON_POST_BIOLOGY = PROC_REF(on_undead_life),
	)

/obj/item/organ/brain/rotten_brain
	name = "rotten brain"
	desc = "Flies seem to be attracted to it..."
	organ_flags = ORGAN_VITAL|ORGAN_EXTERNAL|ORGAN_NO_SPOIL

/obj/item/organ/eyes/decayed
	name = "shabriri grapes"
	desc = "Delectably tender and sweet, yet searing..."
	organ_flags = ORGAN_EXTERNAL
	//Budget night_vision... Fear the sun, you monster
	lighting_alpha = LIGHTING_PLANE_ALPHA_NV_TRAIT
	see_in_dark = 6
	flash_protect = -2

/obj/item/organ/heart/decayed_heart
	name = "rotten heart"
	desc = "Сплетение разлагающихся сосудов и тканей."
	organ_flags = ORGAN_EXTERNAL
	low_threshold_passed = span_info("В груди слабеет что-то давно забытое.")
	high_threshold_passed = span_warning("Вас преследует могильный холод.")
	now_fixed = span_cult("Вы снова чувствуете покой.")
	high_threshold_cleared = span_info("Могильный холод отступает.")
	beating = FALSE
	var/reviving = FALSE

/datum/body_modification/organ_heart_decayed_heart
	item_type = /obj/item/organ/heart/decayed_heart
	organ_policy = list(
		"base" = /obj/item/organ/heart/decayed_heart,
		"modifications" = list(/datum/organ_modification/reinforced),
	)

/obj/item/organ/heart/decayed_heart/on_find(mob/living/finder)
	to_chat(finder, span_warning("В груди сплетение сосудов и тканей, отдалённо напоминающее сердце."))

/obj/item/organ/heart/decayed_heart/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ORGAN_REMOVED, PROC_REF(stop_revival))

/obj/item/organ/heart/decayed_heart/proc/stop_revival()
	SIGNAL_HANDLER
	reviving = FALSE

/obj/item/organ/heart/decayed_heart/proc/restore_tissue(mob/living/carbon/body, amount, oxygen)
	if(body.getOxyLoss())
		body.adjustOxyLoss(-oxygen)
	if(owner == body && !QDELETED(body) && body.getBruteLoss())
		body.adjustBruteLoss(-amount)
	if(owner == body && !QDELETED(body) && body.getFireLoss())
		body.adjustFireLoss(-amount)
	if(owner == body && !QDELETED(body) && body.getToxLoss())
		body.adjustToxLoss(-1)

/obj/item/organ/heart/decayed_heart/on_life(seconds, times_fired)
	var/mob/living/carbon/body = owner
	. = ..()
	if(QDELETED(body) || owner != body || body.health > HEALTH_THRESHOLD_CRIT)
		return
	if((reviving || islizard(body)) && body.blood_volume >= BLOOD_VOLUME_SURVIVE)
		body.blood_volume -= 3
		restore_tissue(body, 3, 5)
	if(owner == body && !QDELETED(body) && body.health >= HEALTH_THRESHOLD_CRIT)
		reviving = FALSE

/obj/item/organ/heart/decayed_heart/on_death(seconds, times_fired)
	var/mob/living/carbon/body = owner
	. = ..()
	if(QDELETED(body) || owner != body)
		return
	if(reviving && body.blood_volume >= BLOOD_VOLUME_SURVIVE)
		body.blood_volume -= 1.5
		if(body.health <= HEALTH_THRESHOLD_FULLCRIT)
			restore_tissue(body, 1.5, 3)
		if(QDELETED(body) || owner != body)
			return
		if(body.health >= HEALTH_THRESHOLD_FULLCRIT)
			body.revive()
			if(QDELETED(body) || owner != body)
				return
			if(body.stat == CONSCIOUS)
				body.visible_message(span_danger("[body] вздрагивает и возвращается к жизни!"))
			body.update_stat()
			body.update_health_hud()
	if(reviving && body.blood_volume <= BLOOD_VOLUME_SURVIVE)
		reviving = FALSE
		return
	if(!reviving && body.health <= HEALTH_THRESHOLD_DEAD && body.blood_volume >= BLOOD_VOLUME_SURVIVE)
		reviving = TRUE
		to_chat(body, span_alertwarning("Ваша разрушенная оболочка срастается..."))

/obj/item/organ/infection/undead
	name = "festering ooze"
	result_species = /datum/species/zombie

/obj/item/organ/infection/undead/process(seconds_per_tick, times_fired)
	var/mob/living/carbon/body = owner
	// Сохраняем фактическое правило «Плана Z». При ненулевой маске автоматического обращения нет.
	if(!installed_in(body) || body.mob_biotypes)
		return PROCESS_KILL
	if(causes_damage && !iszombie(body) && body.stat != DEAD)
		body.adjustToxLoss(1)
		if(installed_in(body) && prob(10))
			to_chat(body, span_danger("Вас мутит..."))
	prepare_reanimation(body)

/obj/item/organ/infection/undead/can_rise(mob/living/carbon/body, obj/item/organ/brain/brain, allow_living = FALSE)
	return ..() && !body.suiciding && !iszombie(body) && !body.mob_biotypes

/obj/item/organ/infection/undead/warn_host(mob/living/carbon/body)
	REMOVE_TRAIT(body, TRAIT_NODEATH, DISEASE_TRAIT)
	to_chat(body, span_cult("Что-то не так. Ваше сердце остановилось..."))

/obj/item/organ/infection/undead/on_conversion(mob/living/carbon/body)
	REMOVE_TRAIT(body, TRAIT_DEATHCOMA, DISEASE_TRAIT)

/obj/item/organ/infection/undead/on_rise(mob/living/carbon/body)
	body.grab_ghost()
	if(installed_in(body))
		body.visible_message(span_danger("[body] содрогается. В глазах вспыхивает неутолимый голод!"), span_cultlarge("Но смерть отступила."))

/obj/item/organ/infection/undead/mammal
	old_species = /datum/species/mammal
	result_species = /datum/species/mammal/undead

/obj/item/organ/infection/undead/insect
	old_species = /datum/species/insect
	result_species = /datum/species/insect/undead

/obj/item/organ/infection/undead/lizard
	old_species = /datum/species/lizard
	result_species = /datum/species/lizard/undead

/datum/reagent/draughtofundeath
	name = "Essence of Living Death"
	description = "Smells of asphodels and wormwood."
	color = "#89c955" //RGB: 94, 255, 59
	metabolization_rate = INFINITY
	taste_description = "bitter regret"
	value = REAGENT_VALUE_GLORIOUS

/datum/reagent/draughtofundeath/on_mob_life(mob/living/carbon/body)
	. = ..()
	if(!ishuman(body) || QDELETED(body))
		return
	if(iszombie(body))
		metabolization_rate = 0
		return
	// Мнимая смерть от самого препарата исторически срабатывает и при иммунитете к обращению.
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(simulate_undeath), WEAKREF(body)), 60 SECONDS)
	body.ForceContractDisease(new /datum/disease/heart_failure/livingdeath, make_copy = FALSE, del_on_fail = TRUE)
	if(QDELETED(body) || !body.dna?.species || (NOZOMBIE in body.dna.species.species_traits))
		return
	implant_infection(body, /obj/item/organ/infection/undead)
	if(!QDELETED(body))
		to_chat(body, span_cult("Твоя смерть — моя жизнь."))
		body.playsound_local(body, 'sound/effects/singlebeat.ogg', 100, FALSE)

/proc/simulate_undeath(datum/weakref/recipient)
	var/mob/living/carbon/human/body = recipient.resolve()
	if(!istype(body) || body.stat == DEAD)
		return
	body.emote("deathgasp")
	if(QDELETED(body) || body.stat == DEAD)
		return
	body.tod = STATION_TIME_TIMESTAMP("hh:mm:ss", world.time)
	body.fakedeath(DISEASE_TRAIT, TRUE)
	if(!QDELETED(body))
		body.update_stat()

/datum/disease/heart_failure/livingdeath
	visibility_flags = HIDDEN_PANDEMIC
	disease_flags = CAN_CARRY
	spread_flags = DISEASE_SPREAD_NON_CONTAGIOUS

	form = "Anomaly"
	name = "Immortal Ambition"
	desc = "A newly freed soul desperately clinging onto any source of life..."
	cure_text = "404 file not found"

	stage_prob = 10
	severity = DISEASE_SEVERITY_BIOHAZARD
	process_dead = TRUE

/obj/item/reagent_containers/pill/planz
	name = "Plan Z"
	desc = "All out of options, are we?"
	icon_state = "pill5"
	color = "#830000"
	list_reagents = list(/datum/reagent/draughtofundeath = 1)
