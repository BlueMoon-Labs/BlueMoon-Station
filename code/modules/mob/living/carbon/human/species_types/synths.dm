/datum/species/synth
	name = "Synthetic" //inherited from the real species, for health scanners and things
	id = SPECIES_SYNTH
	say_mod = "beep boops" //inherited from a user's real species
	sexes = 0
	species_traits = list(NOTRANSSTING,NOGENITALS,NOAROUSAL) //all of these + whatever we inherit from the real species
	inherent_traits = list(TRAIT_VIRUSIMMUNE,TRAIT_NODISMEMBER,TRAIT_NOLIMBDISABLE,TRAIT_NOHUNGER,TRAIT_NOTHIRST,TRAIT_NOBREATH)
	inherent_biotypes = MOB_ROBOTIC|MOB_HUMANOID
	dangerous_existence = 1
	blacklisted = 1
	meat = null
	gib_types = /obj/effect/gibspawner/robot
	damage_overlay_type = "synth"
	limbs_id = SPECIES_SYNTH
	mutant_bodyparts = list("mcolor" = "FFFFFF","mcolor2" = "FFFFFF","mcolor3" = "FFFFFF", "mam_snouts" = "Husky", "mam_tail" = "Husky", "mam_ears" = "Husky", "deco_wings" = "None",
						"mam_body_markings" = list(), "taur" = "None", "horns" = "None", "legs" = "Plantigrade", "meat_type" = "Mammalian")
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach),
		),
	)
	var/list/initial_species_traits = list(NOTRANSSTING) //for getting these values back for assume_disguise()
	var/disguise_fail_health = 75 //When their health gets to this level their synthflesh partially falls off
	var/datum/species/fake_species = null //a species to do most of our work for us, unless we're damaged
	species_language_holder = /datum/language_holder/synthetic
	species_category = SPECIES_CATEGORY_ROBOT
	wings_icons = SPECIES_WINGS_ROBOT
	reagent_reactions = list(/datum/reagent/medicine/synthflesh = PROC_REF(repair_disguise))
	species_signals = list(COMSIG_MOB_SAY = PROC_REF(handle_speech))

/datum/species/synth/military
	name = "Military Synth"
	id = SPECIES_SYNTH_MIL
	armor = 25
	punchdamagelow = 10
	punchdamagehigh = 19
	punchstunthreshold = 14
	disguise_fail_health = 50

/datum/species/synth/on_species_gain(mob/living/carbon/human/H, datum/species/old_species)
	..()
	if(!is_active_on(H))
		return
	assume_disguise(old_species, H)
	if(!is_active_on(H))
		return
	attach_synth_interface(H)

/datum/species/synth/on_species_loss(mob/living/carbon/human/H)
	. = ..()
	QDEL_NULL(fake_species)
	detach_synth_interface(H)

/datum/species/synth/Destroy(force)
	QDEL_NULL(fake_species)
	return ..()

/datum/species/synth/proc/repair_disguise(mob/living/carbon/human/body, delta_time, times_fired, function_signal, datum/reagent/chem)
	chem.reaction_mob(body, TOUCH, 2, 0)
	return consume_reagent_dose(body, chem)

/datum/species/synth/proc/assume_disguise(datum/species/S, mob/living/carbon/human/H)
	if(!is_active_on(H) || (S && QDELETED(S)))
		return FALSE
	var/datum/species/previous = fake_species
	if(S && !istype(S, type))
		name = S.name
		say_mod = S.say_mod
		sexes = S.sexes
		species_traits = initial_species_traits.Copy()
		species_traits |= S.species_traits
		attack_verb = S.attack_verb
		attack_sound = S.attack_sound
		miss_sound = S.miss_sound
		meat = S.meat
		mutant_bodyparts = S.mutant_bodyparts.Copy()
		nojumpsuit = S.nojumpsuit
		no_equip = S.no_equip.Copy()
		limbs_id = S.mutant_bodyparts["limbs_id"]
		use_skintones = S.use_skintones
		fixed_mut_color = S.fixed_mut_color
		hair_color = S.hair_color
		fake_species = new S.type
	else
		name = initial(name)
		say_mod = initial(say_mod)
		species_traits = initial_species_traits.Copy()
		attack_verb = initial(attack_verb)
		attack_sound = initial(attack_sound)
		miss_sound = initial(miss_sound)
		mutant_bodyparts = list()
		nojumpsuit = initial(nojumpsuit)
		no_equip = list()
		fake_species = null
		meat = initial(meat)
		limbs_id = SPECIES_SYNTH
		use_skintones = FALSE
		sexes = 0
		fixed_mut_color = ""
		hair_color = ""

	qdel(previous)
	if(!is_active_on(H))
		return FALSE
	for(var/obj/item/bodypart/part as anything in H.bodyparts)
		part.update_limb()
	H.update_body_parts()
	return TRUE

/datum/species/synth/get_hair_overlays(mob/living/carbon/human/H, forced_colour, list/editable, facial = FALSE, hardlight_projection = FALSE)
	if(fake_species)
		return fake_species.get_hair_overlays(H, forced_colour, editable, facial, hardlight_projection)
	return ..()

/datum/species/synth/handle_body(mob/living/carbon/human/H, block_recursive_calls = FALSE)
	if(fake_species)
		return fake_species.handle_body(H, block_recursive_calls)
	return ..()

/datum/species/synth/handle_mutant_bodyparts(mob/living/carbon/human/H, forced_colour, block_recursive_calls = FALSE, edit_part, list/editable)
	if(fake_species)
		return fake_species.handle_mutant_bodyparts(H, forced_colour, block_recursive_calls, edit_part, editable)
	return ..()

/datum/species/synth/proc/handle_speech(mob/living/carbon/source, list/speech_args)
	SIGNAL_HANDLER
	if(!is_active_on(source) || !fake_species || source.health <= disguise_fail_health)
		return
	fake_species.style_speech(speech_args, imitated = TRUE)
