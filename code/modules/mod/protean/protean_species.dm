/datum/species/mammal/protean
	name = "Protean"
	id = SPECIES_PROTEAN
	limbs_id = SPECIES_MAMMAL
	species_category = SPECIES_CATEGORY_ROBOT
	species_language_holder = /datum/language_holder/protean
	languagewhitelist = list("Encoded Audio Language")
	siemens_coeff = 1.5
	exotic_bloodtype = "FE"
	exotic_blood = /datum/reagent/iron
	exotic_blood_color = BLOOD_COLOR_IRON
	meat = /obj/item/stack/sheet/metal
	blacklisted_quirks = list(/datum/quirk/biogenerator)
	inherent_biotypes = MOB_ROBOTIC | MOB_HUMANOID
	inherent_traits = list(TRAIT_NOBREATH, TRAIT_NOHUNGER, TRAIT_NOTHIRST, TRAIT_STABLEHEART, TRAIT_LIMBATTACHMENT,
		TRAIT_GENELESS, TRAIT_TOXIMMUNE, TRAIT_NEVER_WOUNDED, TRAIT_VIRUSIMMUNE, TRAIT_RADIMMUNE,
		TRAIT_EASYDISMEMBER, TRAIT_NODEATH, TRAIT_NO_PROCESS_FOOD, TRAIT_SUPERMATTER_MADNESS_IMMUNE, TRAIT_RDS_SUPPRESSED,
		CAN_BE_OPERATED_WITHOUT_PAIN)
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/protean),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears/protean),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/cybernetic/protean),
			),
			ORGAN_SLOT_SYNTH_RADIO = new /datum/organ_socket/organ(/obj/item/organ/synthetic_radio, regenerates = FALSE),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/protean),
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/protean),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/protean),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/protean),
		),
	)
	var/list/abilities = list()
	var/list/form_abilities = list()
	// Косметика: скин встроенного МОДа под профессию (темы suit storage юнитов), без изменения темы и характеристик.
	var/static/list/job_skins = list(
		"Captain" = "corporate",
		"Head of Personnel" = "magnate",
		"Blueshield" = "praetorian",
		"Chief Engineer" = "advanced",
		"Research Director" = "research",
		"Chief Medical Officer" = "rescue",
		"Head of Security" = "safeguard",
		"Quartermaster" = "loader",
		"Station Engineer" = "engineering",
		"Atmospheric Technician" = "atmospheric",
		"Medical Doctor" = "medical",
		"Paramedic" = "medical",
		"Chemist" = "medical",
		"Virologist" = "medical",
		"Psychologist" = "medical",
		"Brig Physician" = "medical",
		"Security Officer" = "security",
		"Warden" = "security",
		"Detective" = "security",
		"Peacekeeper" = "security",
		"Scientist" = "research",
		"Geneticist" = "research",
		"Roboticist" = "research",
		"Vanguard Operative" = "vanguard",
		"Cargo Technician" = "loader",
		"Shaft Miner" = "mining",
	)
	var/datum/action/protean/busy_action
	var/static/list/protean_verbs = list(
		/mob/living/carbon/proc/protean_ui,
		/mob/living/carbon/proc/protean_pda,
		/mob/living/carbon/proc/protean_heal,
		/mob/living/carbon/proc/protean_lock,
		/mob/living/carbon/proc/protean_transform,
		/mob/living/carbon/proc/protean_low_power,
		/mob/living/carbon/proc/protean_remove_suit,
		/mob/living/carbon/proc/protean_remove_plating)
	var/tmp/obj/item/organ/assimilating
	var/static/list/assimilated_roles = list(ORGAN_SLOT_HEART, ORGAN_SLOT_STOMACH, ORGAN_SLOT_BRAIN, ORGAN_SLOT_EYES)

/datum/species/mammal/protean/on_species_gain(mob/living/carbon/human/human, datum/species/old_species, pref_load)
	RegisterSignal(human, COMSIG_CARBON_PHYSIOLOGY_HUD, PROC_REF(on_physiology_hud))
	. = ..()
	if(!is_active_on(human))
		return
	for(var/obj/item/bodypart/limb in human.bodyparts)
		limb.AddComponent(/datum/component/protean_limb)
	equip_modsuit(human)
	if(!is_active_on(human))
		return
	RegisterSignal(human, COMSIG_MOB_ORGAN_ADD, PROC_REF(on_organ_inserted))
	RegisterSignal(human, COMSIG_CARBON_POWER_DEVICE, PROC_REF(power_device))
	add_verb(human, protean_verbs)
	grant_abilities(human)
	grant_forms(human)
	// Встроенное радио Protean управляется через системный монитор синтетиков.
	give_synth_system(human)

/datum/species/mammal/protean/on_species_loss(mob/living/carbon/human/human, datum/species/new_species, pref_load)
	UnregisterSignal(human, list(COMSIG_MOB_ORGAN_ADD, COMSIG_CARBON_POWER_DEVICE, COMSIG_CARBON_PHYSIOLOGY_HUD))
	remove_verb(human, protean_verbs)
	clear_abilities()
	clear_forms()
	clear_synth_system(human)
	human.remove_status_effect(/datum/status_effect/protean_low_power_mode/low_power)
	human.remove_status_effect(/datum/status_effect/protean_low_power_mode/reform)
	human.remove_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown)
	human.remove_movespeed_modifier(/datum/movespeed_modifier/protean_starvation)
	human.remove_movespeed_modifier(/datum/movespeed_modifier/protean_beastform)
	if(human.remote_control == get_protean_modsuit(human))
		human.remote_control = null
	var/obj/item/organ/brain/protean/brain = human.getorganslot(ORGAN_SLOT_BRAIN)
	if(istype(brain))
		brain.set_transform_traits(FALSE)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(human)
	if(suit)
		if(human.loc == suit)
			human.forceMove(get_turf(suit))
			human.SetStun(0)
		suit.unassimilate_modsuit(human, TRUE)
		suit.drop_suit()
		var/obj/item/mod/core/protean/protean_core = suit.core
		protean_core?.set_linked_protean(null)
		qdel(suit)
	for(var/obj/item/bodypart/limb in human.bodyparts)
		qdel(limb.GetComponent(/datum/component/protean_limb))
	return ..()

/datum/species/mammal/protean/proc/equip_modsuit(mob/living/carbon/human/human)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(human)
	if(!suit)
		// Встроенный MOD создаётся до выбора стартовой точки, поэтому не кладём его на тайл лобби.
		suit = new()
		set_protean_modsuit(human, suit)
	var/obj/item/mod/core/protean/core = suit.core
	core.set_linked_protean(human)
	var/obj/item/backpack = human.get_item_by_slot(ITEM_SLOT_BACK)
	if(backpack && backpack != suit)
		human.dropItemToGround(backpack, TRUE)
	return human.equip_to_slot_if_possible(suit, ITEM_SLOT_BACK, disable_warning = TRUE)

/datum/species/mammal/protean/on_limb_attached(mob/living/carbon/human/human, obj/item/bodypart/limb)
	..()
	if(!is_active_on(human) || QDELETED(limb) || limb.owner != human)
		return
	limb.AddComponent(/datum/component/protean_limb)
	if(limb.body_zone == BODY_ZONE_CHEST && !get_protean_modsuit(human))
		var/obj/item/mod/control/pre_equipped/protean/back_suit = human.get_item_by_slot(ITEM_SLOT_BACK)
		if(istype(back_suit))
			set_protean_modsuit(human, back_suit)

/datum/species/mammal/protean/proc/on_organ_inserted(mob/living/carbon/human/human, obj/item/organ/organ, special)
	SIGNAL_HANDLER
	// При откате тот же предмет повторно посылает сигнал установки.
	if(organ != assimilating && can_assimilate(human, organ))
		organ.while_installed(CALLBACK(src, PROC_REF(assimilate_organ), human, organ), special ? 0 : 1 SECONDS, src)

/datum/species/mammal/protean/proc/can_assimilate(mob/living/carbon/human/human, obj/item/organ/organ)
	if(!is_active_on(human) || QDELETED(organ) || organ.owner != human || human.getorganslot(organ.slot) != organ)
		return FALSE
	if(!(organ.slot in assimilated_roles) || organ.organ_flags & (ORGAN_SYNTHETIC | ORGAN_NANOMACHINE | ORGAN_UNREMOVABLE) || organ.contains_identity())
		return FALSE
	var/organ_type = resolve_organ_type(organ.slot)
	return organ.type != organ_type && can_grow_organ(human, organ.slot, organ_type)

/datum/species/mammal/protean/proc/assimilate_organ(mob/living/carbon/human/human, obj/item/organ/organ)
	if(assimilating || !can_assimilate(human, organ))
		return FALSE
	var/slot = organ.slot
	var/obj/item/organ/replacement
	if(slot == ORGAN_SLOT_BRAIN)
		// При смене оболочки личность уже находится в теле. Занятый мозг генокрада оставляем на месте.
		var/obj/item/organ/brain/brain = organ
		if(!istype(brain) || brain.decoy_override || brain.brainmob || brain.loc)
			return FALSE
		var/datum/mind/person = human.mind
		var/previous_key = human.key
		var/datum/organ_placement/position = new(brain)
		var/atom/fallback = human.drop_location() || human
		assimilating = brain
		brain.remove_for_transformation()
		if(is_active_on(human) && !QDELETED(brain) && !brain.owner && !brain.loc && !brain.contains_identity() && human.mind == person && human.key == previous_key && (!person || person.current == human))
			replacement = grant_species_organ(human, slot, special = TRUE)
		position.finish(human, src, fallback, !!replacement, FALSE)
		qdel(position)
	else
		assimilating = organ
		replacement = human.grow_organ_in_slot(slot, resolve_organ_type(slot), organ, special = TRUE)
	assimilating = null
	if(QDELETED(replacement) || !is_active_on(human) || replacement.owner != human)
		return FALSE
	to_chat(human, span_notice("Ваша наномасса поглощает чужеродный орган."))
	return TRUE

/datum/species/mammal/protean/apply_damage(damage, damagetype = BRUTE, def_zone, blocked, mob/living/carbon/human/H, forced = FALSE, spread_damage = FALSE, wound_bonus = 0, bare_wound_bonus = 0, sharpness = SHARP_NONE, can_dismember = TRUE)
	if(H && !forced && H.loc == get_protean_modsuit(H))
		return FALSE
	. = ..()
	if(!. || !H)
		return
	var/obj/item/organ/stomach/protean/stomach = H.getorganslot(ORGAN_SLOT_STOMACH)
	if(istype(stomach))
		stomach.on_damage(damage, damagetype, sharpness)

// Встроенный вычислитель питается от наномассы по тем же правилам, что и встроенный ПДА.
/datum/species/mammal/protean/proc/power_device(mob/living/carbon/body, datum/consumer)
	SIGNAL_HANDLER
	if(is_active_on(body))
		return COMPONENT_POWER_TRANSFERRED

/mob/living/carbon/human/protean/Initialize(mapload)
	. = ..()
	set_species(/datum/species/mammal/protean)

GLOBAL_LIST_EMPTY(protean_listeners)

/datum/species/mammal/protean/proc/grant_abilities(mob/living/carbon/human/human)
	clear_abilities()
	for(var/ability_type in subtypesof(/datum/action/protean))
		var/datum/action/protean/ability = new ability_type(src)
		abilities += ability
		ability.Grant(human)
	START_PROCESSING(SSobj, src)

/datum/species/mammal/protean/proc/clear_abilities()
	STOP_PROCESSING(SSobj, src)
	busy_action = null
	QDEL_LIST(abilities)

/datum/species/mammal/protean/proc/update_buttons()
	for(var/datum/action/ability as anything in abilities + form_abilities)
		ability.UpdateButtons(status_only = TRUE)

/datum/species/mammal/protean/process(delta_time)
	update_buttons()

/datum/species/mammal/protean/Destroy()
	assimilating = null
	clear_abilities()
	clear_forms()
	return ..()
