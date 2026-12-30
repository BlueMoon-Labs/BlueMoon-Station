/datum/species/jelly
	// Entirely alien beings that seem to be made entirely out of gel. They have three eyes and a skeleton visible within them.
	name = "Xenobiological Jelly Entity"
	id = SPECIES_JELLY
	default_color = "00FF90"
	say_mod = "chirps"
	species_traits = list(MUTCOLORS,EYECOLOR,HAIR,FACEHAIR,WINGCOLOR,HAS_FLESH)
	life_functions = list(COMSIG_CARBON_BLOOD_RECOVERY = PROC_REF(recover_jelly))
	//Маркинги (а вместе с ними и татуировки-маркинги) и вторичные цвета обязаны
	//быть у ВСЕЙ семьи желе, а не только у раундстартового подвида. Зелёный
	//экстракт перекидывает игрока между подвидами (slime/luminescent/stargazer),
	//и без этих ключей update_limb() просто переставал собирать body_markings_list,
	//то есть смена подвида стирала с тела всю кастомизацию.
	mutant_bodyparts = list("mcolor" = "FFFFFF", "mcolor2" = "FFFFFF", "mcolor3" = "FFFFFF", "mam_tail" = "None", "mam_ears" = "None", "mam_body_markings" = "Plain", "mam_snouts" = "None", "taur" = "None", "deco_wings" = "None", "legs" = "Plantigrade", "horns" = "None", "spines" = "None", "frills" = "None")
	inherent_traits = list(TRAIT_TOXINLOVER, TRAIT_EASYDISMEMBER, TRAIT_HYDROPHILIC)
	hair_alpha = 160
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/slime
	gib_types = list(/obj/effect/gibspawner/slime, /obj/effect/gibspawner/slime/bodypartless)
	exotic_blood = /datum/reagent/blood/jellyblood
	exotic_bloodtype = "GEL"
	exotic_blood_color = "BLOOD_COLOR_SLIME"
	exotic_blood_blend_mode = BLEND_DEFAULT
	damage_overlay_type = ""
	liked_food = TOXIC | MEAT
	disliked_food = GROSS
	toxic_food = NONE
	coldmod = 6   // = 3x cold damage
	heatmod = 0.5 // = 1/4x heat damage
	burnmod = 1
	languagewhitelist = list("Slime") //Skyrat change - species language whitelist
	species_language_holder = /datum/language_holder/jelly

	tail_type = "mam_tail"
	wagging_type = "mam_waggingtail"
	species_category = SPECIES_CATEGORY_JELLY
	wings_icons = SPECIES_WINGS_JELLY
	ass_image = 'icons/ass/assslime.png'
	blacklisted_quirks = list(/datum/quirk/glass_bones)

	family_heirlooms = list(
		/obj/item/toy/plush/slimeplushie
	)
	inherent_factions = list("slime")
	inherent_elements = list(list(/datum/element/stackable/soft_landing))
	organ_layout = list(
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/slime),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs/slime),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/slime),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/slime),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
			),
			ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/jelly),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears/jelly),
			ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/jelly),
		),
	)
	var/tmp/jelly_effects_active = FALSE

/datum/species/jelly/New()
	. = ..()
	LAZYSET(species_signals, COMSIG_CARBON_ENERGIZED_JELLY, PROC_REF(on_energized_jelly))

/datum/species/jelly/proc/on_energized_jelly(mob/living/carbon/body, datum/reagent/chem)
	SIGNAL_HANDLER
	if(!ishuman(body) || !is_active_on(body))
		return
	body.AdjustAllImmobility(-4 SECONDS, FALSE)
	body.AdjustUnconscious(-4 SECONDS, FALSE)
	body.adjustStaminaLoss(-2, FALSE)
	return COMPONENT_JELLY_ABSORBED

/datum/species/jelly/on_species_loss(mob/living/carbon/human/C, datum/species/new_species, pref_load)
	if(!jelly_effects_active)
		return ..()
	jelly_effects_active = FALSE
	if(ishuman(C))
		var/mob/living/carbon/human/H = C
		H.remove_ability_from_source(list(INNATE_ABILITY_SLIME_BLOBFORM, INNATE_ABILITY_LIMB_REGROWTH), ABILITY_SOURCE_SPECIES)
		H.remove_status_effect(/datum/status_effect/slime_hydrophobia)
		H.remove_status_effect(/datum/status_effect/slime_washing)
	return ..()

/datum/species/jelly/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	. = ..()
	// Обработчик COMSIG_SPECIES_GAIN может сменить вид до выдачи действий.
	if(!is_active_on(C) || jelly_effects_active)
		return
	jelly_effects_active = TRUE
	if(ishuman(C))
		var/mob/living/carbon/human/H = C
		H.grant_ability_from_source(list(INNATE_ABILITY_SLIME_BLOBFORM, INNATE_ABILITY_LIMB_REGROWTH), ABILITY_SOURCE_SPECIES)
		H.set_ability_property(INNATE_ABILITY_LIMB_REGROWTH, PROPERTY_LIMB_REGROWTH_USAGE_TYPE, REGROWTH_USES_BLOOD)
		grant_species_action(H, /datum/action/innate/alter_form)
		grant_species_action(H, /datum/action/innate/slime_washing)
		grant_species_action(H, /datum/action/innate/slime_hydrophobia)
		grant_species_action(H, /datum/action/innate/core_signal)

/datum/species/jelly/on_body_form_changed(mob/living/carbon/human/body, apply_legs = FALSE)
	..()
	if(!is_active_on(body))
		return
	var/independent_hair = body.dna.features["slime_independent_hair"]
	hair_color = isnull(independent_hair) || independent_hair ? null : "mutcolor"

// Цвет желе зависит от текущей палитры, в том числе после действия реагентов и маскировки.
/datum/species/jelly/resolve_blood_color(datum/dna/genetics)
	var/color = genetics.features["mcolor"]
	return color ? "#[color]" : ..()

#define SLIME_JELLY_REGEN_RATE 1.5
#define SLIME_JELLY_REGEN_RATE_EMPTY 2.5
#define SLIME_JELLY_FREE_REGEN_THRESHOLD (BLOOD_VOLUME_NORMAL - 10)

/datum/species/jelly/proc/recover_jelly(mob/living/carbon/human/H, delta_time, times_fired)
	SHOULD_NOT_SLEEP(TRUE)
	var/available_volume = H.functional_blood()
	if(available_volume <= 0)
		H.blood_volume += SLIME_JELLY_REGEN_RATE_EMPTY * delta_time
		H.adjustBruteLoss(2.5 * delta_time)
		to_chat(H, span_danger("Внутри совсем не осталось желе!"))

	if(H.blood_volume < BLOOD_VOLUME_NORMAL)
		if(H.nutrition >= NUTRITION_LEVEL_STARVING)
			H.blood_volume += SLIME_JELLY_REGEN_RATE * delta_time
			// Раствор глюкозы и соли оставляет 10 единиц до полного объёма.
			if(H.blood_volume <= SLIME_JELLY_FREE_REGEN_THRESHOLD)
				H.adjust_nutrition(-1.25 * delta_time)

	// В BlueMoon малокровие не обрабатывается SSquirks. Учитываем его в тике регенерации.
	if(H.has_quirk(/datum/quirk/blooddeficiency))
		H.blood_volume = max(0, H.blood_volume - (SLIME_JELLY_REGEN_RATE + 0.025) * delta_time)

	available_volume = H.functional_blood()
	if(available_volume < BLOOD_VOLUME_OKAY)
		if(DT_PROB(2.5, delta_time))
			to_chat(H, span_danger("Вы чувствуете, как иссякает запас желе!"))

	if(available_volume < BLOOD_VOLUME_BAD)
		consume_limb(H)
		if(!is_active_on(H))
			return

	var/datum/action/innate/ability/regrowth = H.ability_actions[INNATE_ABILITY_LIMB_REGROWTH]
	if(regrowth)
		regrowth.UpdateButtons()

#undef SLIME_JELLY_REGEN_RATE
#undef SLIME_JELLY_REGEN_RATE_EMPTY
#undef SLIME_JELLY_FREE_REGEN_THRESHOLD

/datum/species/jelly/spec_life(mob/living/carbon/human/H)
	. = ..()
	var/wetness = H.wet_stacks
	if(H.has_status_effect(/datum/status_effect/shower_wet))
		wetness = max(wetness, 6)
	// Влага должна высыхать и во время защиты от воды, и без сознания.
	if(wetness > 0)
		H.adjust_wet_stacks(-1)

	if(H.stat != CONSCIOUS)
		return

	if(HAS_TRAIT(H, TRAIT_SLIME_HYDROPHOBIA))
		return

	var/healing = TRUE
	if(wetness > 5)
		H.blood_volume = max(0, H.blood_volume - 2)
	if(prob(25) && wetness > 5)
		H.visible_message(span_danger("[H] начинает терять форму, словно вода разжижает [H.ru_ego()] тело!"), span_warning("Вода начинает разжижать ваше тело — вытритесь!"))
	if(wetness > 1)
		healing = FALSE
		if(prob(1))
			to_chat(H, span_warning("Вы не можете собрать тело и восстановиться, пока внутри вода!"))
			H.blood_volume = max(0, H.blood_volume - 1)

	if(H.blood_volume >= BLOOD_VOLUME_NORMAL && healing)
		H.heal_overall_damage(brute = 0.25, burn = 0.25)
		H.adjustOxyLoss(-0.5)
		if(H.health < H.maxHealth)
			new /obj/effect/temp_visual/heal(get_turf(H), "#FF0000")

#define JELLY_LIMB_MASS 20

/datum/species/jelly/proc/consume_limb(mob/living/carbon/human/body)
	if(!is_active_on(body))
		return FALSE
	var/list/candidates = list()
	var/found_support = FALSE
	for(var/id in body.limb_slots)
		var/datum/limb_slot/place = body.limb_slots[id]
		if(!place.support && (found_support || !place.hand_index))
			continue
		var/obj/item/bodypart/part = body.limbs_by_id[id]
		if(QDELETED(part) || part.owner != body || part.detaching || part.is_pseudopart || body.has_brain_in_bodypart(id))
			continue
		// Одна опора может обслуживать несколько зон. В физическом индексе она встречается один раз.
		if(place.support && !found_support)
			found_support = TRUE
			candidates.Cut()
		candidates += part
	if(!length(candidates))
		body.losebreath++
		return FALSE
	var/obj/item/bodypart/limb = pick(candidates)
	var/atom/fallback = body.drop_location()
	var/turf/floor = get_turf(fallback)
	if(!floor || !limb.drop_limb(voluntary = TRUE))
		return FALSE
	if(!is_active_on(body) || QDELETED(limb) || limb.owner || limb.loc != fallback)
		return FALSE
	var/spilled = FALSE
	for(var/obj/item/item in limb.contents.Copy())
		if(QDELETED(item) || item.loc != limb)
			continue
		item.forceMove(floor)
		if(!is_active_on(body) || QDELETED(limb) || limb.owner || limb.loc != fallback)
			return FALSE
		if(!QDELETED(item) && item.loc == floor)
			spilled = TRUE
			item.randomize_pixel_position(body)
	// При отказе перемещения не удаляем часть вместе с содержимым.
	if(length(limb.contents))
		return FALSE
	var/limb_name = limb.ru_name || limb.name
	qdel(limb)
	if(!is_active_on(body) || !QDELETED(limb))
		return FALSE
	body.blood_volume = min(BLOOD_VOLUME_MAXIMUM, body.blood_volume + JELLY_LIMB_MASS)
	to_chat(body, span_userdanger("Вы теряете форму! Ваше тело втягивает конечность ([limb_name])."))
	if(spilled)
		body.visible_message(span_warning("Из втянувшейся конечности [body] выпадают предметы!"), span_warning("Из вашей втянувшейся конечности выпадают предметы!"))
	return TRUE

#undef JELLY_LIMB_MASS

////////////////////////////////////////////////////////SLIMEPEOPLE///////////////////////////////////////////////////////////////////

/datum/species/jelly/slime
	name = "Xenobiological Slime Entity"
	id = SPECIES_SLIME
	default_color = "00FFFF"
	species_traits = list(MUTCOLORS,EYECOLOR,HAIR,FACEHAIR,HAS_FLESH)
	say_mod = "says"
	hair_color = "mutcolor"
	hair_alpha = 150
	ignored_by = list(/mob/living/simple_animal/slime)
	species_signals = list(COMSIG_CARBON_CLONE_MIND_RESTORED = PROC_REF(on_clone_restored))
	var/datum/action/innate/split_body/slime_split
	var/datum/action/innate/swap_body/swap_body
	var/datum/slime_body_group/body_group
	// Запись сканера может пережить тело, но не должна удерживать другие тела от удаления.
	var/datum/weakref/recorded_group

/datum/species/jelly/slime/on_species_loss(mob/living/carbon/human/C, datum/species/new_species, pref_load)
	if(body_group && !C.dna?.delete_species)
		recorded_group = WEAKREF(body_group)
	leave_group(C)
	QDEL_NULL(slime_split)
	QDEL_NULL(swap_body)
	C.blood_volume = min(C.blood_volume, BLOOD_VOLUME_NORMAL * C.blood_ratio)
	return ..()

/datum/species/jelly/slime/Destroy(force)
	if(body_group)
		for(var/mob/member as anything in body_group.bodies)
			if(body_group.bodies[member] == src)
				leave_group(member)
				break
	recorded_group = null
	QDEL_NULL(slime_split)
	QDEL_NULL(swap_body)
	return ..()

/datum/species/jelly/slime/proc/leave_group(mob/body)
	var/datum/slime_body_group/previous = body_group
	body_group = null
	if(QDELETED(previous) || previous.bodies[body] != src)
		return
	previous.bodies -= body
	if(!length(previous.bodies))
		qdel(previous)
	else
		previous.ui_update()

/datum/species/jelly/slime/proc/join_group(mob/living/carbon/human/body, datum/slime_body_group/destination)
	if(!is_active_on(body) || QDELETED(destination) || body_group == destination || length(body_group?.bodies) > 1 || !destination.accepts_mind(body.mind))
		return FALSE
	leave_group(body)
	if(length(destination.bodies) && !destination.controller && body.mind)
		destination.controller = WEAKREF(body.mind)
	body_group = destination
	body_group.bodies[body] = src
	body_group.ui_update()
	return TRUE

/datum/species/jelly/slime/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	. = ..()
	if(!ishuman(C) || !is_active_on(C) || body_group)
		return
	recorded_group = null
	join_group(C, new /datum/slime_body_group)
	slime_split = new(src)
	slime_split.Grant(C)
	if(!is_active_on(C))
		return
	swap_body = new(src)
	swap_body.Grant(C)

// Сама по себе копия ДНК (например, заготовка для выращивания конечности) не даёт доступа к группе.
/datum/species/jelly/slime/proc/on_clone_restored(mob/living/carbon/human/body, datum/mind/person, datum/species/jelly/slime/record)
	SIGNAL_HANDLER
	if(!istype(record) || QDELETED(record) || !is_active_on(body) || QDELETED(person) || body.mind != person || person.current != body)
		return
	var/datum/slime_body_group/original = record.body_group || record.recorded_group?.resolve()
	if(!QDELETED(original) && original.accepts_mind(person))
		join_group(body, original)

/datum/species/jelly/slime/spec_death(gibbed, mob/living/carbon/human/H)
	if(H.stat != DEAD || !H.mind?.active || H.mind.current != H || QDELETED(body_group) || !body_group.accepts_mind(H.mind))
		return
	var/list/available = list()
	for(var/mob/living/carbon/human/body as anything in body_group.bodies)
		if(body_group.can_receive(body))
			available += body
	if(length(available))
		body_group.move_mind(H, pick(available))

/datum/species/jelly/slime/spec_life(mob/living/carbon/human/H)
	if((HAS_TRAIT(H, TRAIT_NOMARROW)))
		return
	if(H.blood_volume >= BLOOD_VOLUME_SLIME_SPLIT)
		if(prob(5))
			to_chat(H, span_notice("Вас распирает от избытка желе!"))
	else if(H.nutrition >= NUTRITION_LEVEL_WELL_FED)
		H.adjust_integration_blood(3)
		H.adjust_nutrition(-2.5)

	..()

// Интерфейс принадлежит группе. При переносе разума SStgui меняет только пользователя окна.
/datum/slime_body_group
	// Тело → конкретный экземпляр формы, с которым оно вошло в группу.
	var/list/bodies = list()
	var/transferring = FALSE
	// Первое подтверждённое объединение закрепляет группу за одной личностью.
	var/datum/weakref/controller

/datum/slime_body_group/Destroy(force)
	controller = null
	bodies = null
	return ..()

/datum/slime_body_group/proc/accepts_mind(datum/mind/person)
	return !controller || (!QDELETED(person) && controller.resolve() == person)

/datum/slime_body_group/proc/contains_body(mob/living/carbon/human/body)
	if(QDELETED(src) || !istype(body) || QDELETED(body))
		return FALSE
	var/datum/species/jelly/slime/form = bodies[body]
	return form?.is_active_on(body) && form.body_group == src && !QDELETED(form.swap_body) && form.swap_body.owner == body && form.swap_body.target == form

/datum/slime_body_group/proc/can_receive(mob/living/carbon/human/body)
	return contains_body(body) && body.stat == CONSCIOUS && !body.mob_transforming && !body.mind && !body.key && !body.client

/datum/slime_body_group/proc/can_transfer(mob/living/carbon/human/source, mob/living/carbon/human/destination, datum/mind/person, datum/species/jelly/slime/origin, datum/species/jelly/slime/other, datum/slime_body_group/receiving, splitting)
	if(!contains_body(source) || bodies[source] != origin || QDELETED(person) || !accepts_mind(person) || !person.active || source.mind != person || person.current != source)
		return FALSE
	if(QDELETED(receiving) || !receiving.can_receive(destination) || receiving.bodies[destination] != other)
		return FALSE
	if(!splitting)
		return receiving == src && (!source.mob_transforming || source.stat == DEAD)
	return receiving != src && !receiving.controller && length(receiving.bodies) == 1 && source.stat == CONSCIOUS && source.blood_volume >= BLOOD_VOLUME_SLIME_SPLIT \
		&& !QDELETED(origin.slime_split) && origin.slime_split.owner == source && origin.slime_split.target == origin && origin.slime_split.prepared_body == destination

#define SLIME_SPLIT_REMAINING_MASS 0.45

/datum/slime_body_group/proc/move_mind(mob/living/carbon/human/source, mob/living/carbon/human/destination)
	if(transferring || !contains_body(source) || !istype(destination) || QDELETED(destination))
		return FALSE
	var/datum/mind/person = source.mind
	var/datum/species/jelly/slime/origin = bodies[source]
	var/datum/species/jelly/slime/other = destination.dna?.species
	if(!istype(other))
		return FALSE
	var/datum/slime_body_group/receiving = other.body_group
	var/splitting = origin.slime_split?.prepared_body == destination
	var/datum/callback/validate = CALLBACK(src, PROC_REF(can_transfer), source, destination, person, origin, other, receiving, splitting)
	if(!validate.Invoke())
		return FALSE
	transferring = TRUE
	var/accepted = person.try_transfer_from(source, destination, validate = validate)
	transferring = FALSE
	if(!accepted)
		return FALSE
	// Сигналы уже состоявшегося перехода могут удалить прежнее тело или сменить одну из форм.
	if(!contains_body(source) || bodies[source] != origin || source.mind || source.key || source.client || QDELETED(receiving) || !receiving.contains_body(destination) || receiving.bodies[destination] != other)
		return TRUE
	if(splitting)
		if(!other.join_group(destination, src))
			return TRUE
		source.blood_volume *= SLIME_SPLIT_REMAINING_MASS
	source.transfer_trait_datums(destination)
	if(!contains_body(destination) || destination.mind != person || QDELETED(person) || person.current != destination)
		return TRUE
	if(splitting)
		destination.visible_message(span_warning("От [source] отделяется новое тело!"), span_notice("Голова на миг кружится, и вот вы стоите рядом с собой!"))
	else
		if(!QDELETED(source) && source.stat == CONSCIOUS)
			source.visible_message(span_notice("[source] замирает и смотрит в пустоту."))
		destination.visible_message(span_notice("[destination] моргает и оглядывается."), span_notice("Вы переместились в другое тело."))
	ui_update()
	return TRUE

#undef SLIME_SPLIT_REMAINING_MASS

/datum/action/innate/split_body
	name = "Split Body"
	check_flags = AB_CHECK_CONSCIOUS
	button_icon_state = "slimesplit"
	icon_icon = 'icons/mob/actions/actions_slime.dmi'
	background_icon_state = "bg_alien"
	var/mob/living/carbon/human/prepared_body

/datum/action/innate/split_body/Destroy()
	prepared_body = null
	return ..()

/datum/action/innate/split_body/IsAvailable(silent = FALSE)
	var/mob/living/carbon/human/body = owner
	return ..() && istype(body) && !body.mob_transforming && body.blood_volume >= BLOOD_VOLUME_SLIME_SPLIT

/datum/action/innate/split_body/proc/can_continue(mob/living/carbon/human/body, datum/dna/original_dna, datum/mind/person, client/player, original_key)
	var/datum/species/jelly/slime/form = target
	if(QDELETED(src) || !istype(form) || !form.is_active_on(body) || owner != body || form.slime_split != src || !form.body_group?.contains_body(body))
		return FALSE
	return form.body_group.accepts_mind(person) && body.stat == CONSCIOUS && body.dna == original_dna && body.mind == person && body.client == player && body.key == original_key && (!person || (!QDELETED(person) && person.current == body))

/datum/action/innate/split_body/Activate()
	var/mob/living/carbon/human/body = owner
	if(!IsAvailable() || QDELETED(body))
		return FALSE
	var/datum/callback/validate = CALLBACK(src, PROC_REF(can_continue), body, body.dna, body.mind, body.client, body.key)
	if(!validate.Invoke())
		return FALSE
	body.visible_message(span_notice("[body] сосредоточенно замирает."), span_notice("Вы сосредотачиваетесь на делении и стараетесь не двигаться…"))
	body.mob_transforming = TRUE
	var/completed = do_after(body, 6 SECONDS, target = body, extra_checks = validate)
	if(QDELETED(body))
		return FALSE
	if(!QDELETED(src) && validate.Invoke())
		if(!completed)
			to_chat(body, span_warning("Вам не удалось сохранить неподвижность!"))
		else if(body.blood_volume < BLOOD_VOLUME_SLIME_SPLIT)
			to_chat(body, span_warning("Для деления не хватает массы!"))
		else
			. = make_dupe()
	if(!QDELETED(body))
		body.mob_transforming = FALSE

/datum/action/innate/split_body/proc/prepare_copy(mob/living/carbon/human/body, mob/living/carbon/human/spare, datum/callback/validate)
	if(QDELETED(spare) || spare.mind || spare.key || spare.client || !validate.Invoke() || !body.dna.transfer_identity(spare, transfer_SE = TRUE))
		return FALSE
	if(QDELETED(spare) || spare.mind || spare.key || spare.client || !validate.Invoke() || !istype(spare.dna?.species, /datum/species/jelly/slime))
		return FALSE
	var/datum/species/jelly/slime/copy = spare.dna.species
	spare.underwear = "Nude"
	spare.undershirt = "Nude"
	spare.socks = "Nude"
	spare.dna.features["mcolor"] = pick("FFFFFF", "7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F")
	spare.real_name = spare.dna.real_name
	spare.name = spare.real_name
	spare.updateappearance(mutcolor_update = TRUE)
	if(!copy.is_active_on(spare) || !copy.body_group?.can_receive(spare))
		return FALSE
	spare.domutcheck()
	if(!copy.is_active_on(spare) || !copy.body_group?.can_receive(spare) || !validate.Invoke())
		return FALSE
	spare.Move(get_step(body.loc, pick(GLOB.cardinals)))
	return copy.is_active_on(spare) && copy.body_group?.can_receive(spare) && validate.Invoke()

/datum/action/innate/split_body/proc/make_dupe()
	var/mob/living/carbon/human/body = owner
	var/datum/species/jelly/slime/form = target
	if(prepared_body || !istype(body) || QDELETED(body) || !body.mind?.active || body.blood_volume < BLOOD_VOLUME_SLIME_SPLIT)
		return FALSE
	var/datum/callback/validate = CALLBACK(src, PROC_REF(can_continue), body, body.dna, body.mind, body.client, body.key)
	if(!validate.Invoke())
		return FALSE
	var/mob/living/carbon/human/spare = new(body.loc)
	prepared_body = spare
	if(prepare_copy(body, spare, validate))
		. = form.body_group.move_mind(body, spare)
	prepared_body = null
	// Временное тело может уже принадлежать другому игроку.
	if(!. && !QDELETED(spare) && !spare.mind && !spare.key && !spare.client)
		qdel(spare)

/datum/action/innate/swap_body
	name = "Swap Body"
	check_flags = NONE
	button_icon_state = "slimeswap"
	icon_icon = 'icons/mob/actions/actions_slime.dmi'
	background_icon_state = "bg_alien"

/datum/action/innate/swap_body/Activate()
	var/datum/species/jelly/slime/form = target
	if(istype(form) && form.swap_body == src && form.is_active_on(owner))
		form.body_group?.ui_interact(owner)

/datum/slime_body_group/ui_host(mob/user)
	if(contains_body(user) && user.mind?.active && user.mind.current == user && accepts_mind(user.mind))
		return user

/datum/slime_body_group/ui_interact(mob/user, datum/tgui/ui)
	if(!ui_host(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		var/datum/species/jelly/slime/form = bodies[user]
		ui = new(user, src, "SlimeBodySwapper", form.swap_body.name)
		ui.open()

/datum/slime_body_group/ui_data(mob/user)
	var/list/entries = list()
	. = list("bodies" = entries)
	if(!ui_host(user))
		return
	var/mob/living/carbon/human/current = user
	for(var/mob/living/carbon/human/body as anything in bodies)
		if(!contains_body(body))
			continue
		var/status = "error"
		switch(body.stat)
			if(CONSCIOUS)
				status = "Conscious"
			if(UNCONSCIOUS)
				status = "Unconscious"
			if(SOFT_CRIT)
				status = "Barely Conscious"
			if(DEAD)
				status = "Dead"
		var/occupied = "available"
		if(body == user)
			occupied = "owner"
		else if(body.mind || body.key || body.client)
			occupied = "stranger"
		entries += list(list(
			"htmlcolor" = "#[body.dna.features["mcolor"]]",
			"area" = get_area_name(body, TRUE),
			"status" = status,
			"exoticblood" = body.blood_volume,
			"name" = body.name,
			"ref" = REF(body),
			"occupied" = occupied,
			"swappable" = !transferring && !current.mob_transforming && can_receive(body),
		))

/datum/slime_body_group/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(action != "swap" || !islist(params) || !istext(params["ref"]) || QDELETED(ui) || ui.src_object != src || ui.user != usr || !ui_host(usr))
		return FALSE
	var/mob/living/carbon/human/body = ui.user
	if(body.mob_transforming || body.stat == DEAD)
		return FALSE
	// Сравниваем только ссылки участников группы. Имена всех копий могут совпадать.
	for(var/mob/living/carbon/human/selected as anything in bodies)
		if(REF(selected) == params["ref"])
			return move_mind(body, selected)
	return FALSE

////////////////////////////////////////////////////////Round Start Slimes///////////////////////////////////////////////////////////////////

/datum/species/jelly/roundstartslime
	name = "Slimepeople"
	id = SPECIES_SLIME_HYBRID
	species_signals = list(COMSIG_CARBON_REMOVE_LIMB = PROC_REF(on_limb_loss))
	limbs_id = SPECIES_SLIME
	default_color = "00FFFF"
	species_traits = list(MUTCOLORS,EYECOLOR,HAIR,FACEHAIR,HORNCOLOR,WINGCOLOR,HAS_FLESH)
	//mutant_bodyparts наследуется от /datum/species/jelly - список там ровно тот же.
	//Дублировать его здесь нельзя: именно расхождение этих двух списков и стирало
	//маркинги при смене подвида зелёным экстрактом.
	say_mod = "says"
	hair_color = "mutcolor"
	hair_alpha = 160
	coldmod = 3
	heatmod = 1
	burnmod = 0.8
	balance_point_values = TRUE
	allowed_limb_ids = list(SPECIES_SLIME,SPECIES_STARGAZER,SPECIES_SLIME_LUMI)

	organ_layout = list(
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/slime),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs/slime),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/slime),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/slime),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
			),
			ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/roundstartslime),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears/jelly),
			ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/jelly),
		),
	)
/datum/species/jelly/roundstartslime/proc/on_limb_loss(mob/living/carbon/body, obj/item/bodypart/part, special, dismembered, id, voluntary)
	SIGNAL_HANDLER
	if(special || voluntary || !is_active_on(body) || QDELETED(part) || part.owner != body || part.body_zone == BODY_ZONE_CHEST)
		return
	to_chat(body, span_warning("Ваша [part.ru_name || part.name] разлетается с тошнотворным хлюпаньем!"))
	playsound(body, 'sound/effects/blobattack.ogg', 60, TRUE)
	body.blood_volume = max(0, body.blood_volume - 60)

///////////////////////////////////LUMINESCENTS//////////////////////////////////////////

/datum/component/organ_socket/slime_extract
	supported_item_type = /obj/item/slime_extract

/datum/component/organ_socket/slime_extract/accepts(obj/item/slime_extract/candidate)
	return ..() && candidate.Uses > 0

#define LUMINESCENT_GLOW_DURATION (1 MINUTES)
#define LUMINESCENT_ARMOR_BONUS 25
#define LUMINESCENT_MITIGATION_BONUS 30

/datum/species/jelly/luminescent
	name = "Luminescent Slime Entity"
	id = SPECIES_SLIME_LUMI
	say_mod = "says"
	organ_layout = list(
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/slime),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs/slime),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/slime),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/slime),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
			),
			ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/jelly),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears/jelly),
			ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/jelly),
			ORGAN_SLOT_SLIME_EXTRACT = new /datum/organ_socket/item/slime_extract,
		),
	)
	species_signals = list(COMSIG_CARBON_SOCKET_CHANGED = PROC_REF(on_extract_changed))
	var/glow_intensity = LUMINESCENT_DEFAULT_GLOW
	var/datum/action/innate/integrate_extract/integrate_extract
	var/datum/action/innate/use_extract/extract_minor
	var/datum/action/innate/use_extract/major/extract_major
	var/extract_cooldown = 0
	var/datum/callback/extract_check
	var/glow_timer
	var/armor_timer
	var/datum/weakref/hardened_body

/datum/species/jelly/luminescent/Destroy(force)
	remove_luminescent_actions()
	return ..()

/datum/species/jelly/luminescent/proc/remove_luminescent_actions()
	extract_check = null
	extract_cooldown = 0
	if(glow_timer)
		deltimer(glow_timer)
		glow_timer = null
	glow_intensity = LUMINESCENT_DEFAULT_GLOW
	if(armor_timer)
		deltimer(armor_timer)
	reset_armor()
	QDEL_NULL(extract_major)
	QDEL_NULL(integrate_extract)
	QDEL_NULL(extract_minor)

/datum/species/jelly/luminescent/on_species_loss(mob/living/carbon/human/C, datum/species/new_species, pref_load)
	remove_luminescent_actions()
	return ..()

/datum/species/jelly/luminescent/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	. = ..()
	if(!is_active_on(C) || !ishuman(C) || !QDELETED(integrate_extract))
		return
	update_glow(C)
	if(!is_active_on(C))
		return
	integrate_extract = new(src)
	integrate_extract.Grant(C)
	if(!is_active_on(C))
		return
	extract_minor = new(src)
	extract_minor.Grant(C)
	if(!is_active_on(C))
		return
	extract_major = new(src)
	extract_major.Grant(C)
	update_slime_actions(C)

/datum/species/jelly/luminescent/on_energized_jelly(mob/living/carbon/body, datum/reagent/chem)
	. = ..()
	if((. & COMPONENT_JELLY_ABSORBED) && is_active_on(body))
		extract_cooldown = max(0, extract_cooldown - 2 SECONDS)

/datum/species/jelly/luminescent/proc/on_extract_changed(mob/living/carbon/body, slot, obj/item/previous, obj/item/current)
	SIGNAL_HANDLER
	if(slot != ORGAN_SLOT_SLIME_EXTRACT || !is_active_on(body))
		return
	extract_check = null
	update_slime_actions(body)

/datum/species/jelly/luminescent/proc/update_slime_actions(mob/living/carbon/body)
	if(!is_active_on(body) || QDELETED(integrate_extract))
		return
	integrate_extract.update_name(body.get_anatomy_item(ORGAN_SLOT_SLIME_EXTRACT))
	integrate_extract.UpdateButtons()
	extract_minor?.UpdateButtons()
	extract_major?.UpdateButtons()

/datum/species/jelly/luminescent/proc/update_glow(mob/living/carbon/body)
	if(is_active_on(body))
		set_species_glow(body, glow_intensity, glow_intensity, body.dna.features["mcolor"])

/datum/species/jelly/luminescent/proc/boost_glow(mob/living/carbon/body)
	if(!is_active_on(body) || glow_timer || QDELETED(glow))
		return FALSE
	glow_intensity = 5
	update_glow(body)
	if(!is_active_on(body) || QDELETED(glow))
		glow_intensity = LUMINESCENT_DEFAULT_GLOW
		return FALSE
	glow_timer = addtimer(CALLBACK(src, PROC_REF(reset_glow), WEAKREF(body)), LUMINESCENT_GLOW_DURATION, TIMER_STOPPABLE)
	return LUMINESCENT_GLOW_DURATION

/datum/species/jelly/luminescent/proc/reset_glow(datum/weakref/owner_ref)
	glow_timer = null
	glow_intensity = LUMINESCENT_DEFAULT_GLOW
	update_glow(owner_ref.resolve())

// Временная защита относится к форме. После извлечения или удаления экстракта её срок сохраняется.
/datum/species/jelly/luminescent/proc/harden(mob/living/carbon/body)
	if(!is_active_on(body) || armor > 0 || hardened_body)
		return FALSE
	hardened_body = WEAKREF(body)
	armor += LUMINESCENT_ARMOR_BONUS
	body.brc_mitigation += LUMINESCENT_MITIGATION_BONUS
	armor_timer = addtimer(CALLBACK(src, PROC_REF(reset_armor)), 2 MINUTES, TIMER_STOPPABLE)
	return TRUE

/datum/species/jelly/luminescent/proc/reset_armor()
	armor_timer = null
	if(!hardened_body)
		return
	var/mob/living/carbon/body = hardened_body.resolve()
	hardened_body = null
	armor -= LUMINESCENT_ARMOR_BONUS
	if(body)
		body.brc_mitigation = max(0, body.brc_mitigation - LUMINESCENT_MITIGATION_BONUS)

#undef LUMINESCENT_GLOW_DURATION
#undef LUMINESCENT_ARMOR_BONUS
#undef LUMINESCENT_MITIGATION_BONUS

/datum/species/jelly/luminescent/proc/can_use_extract(mob/living/carbon/human/body, obj/item/slime_extract/extract, datum/action/innate/use_extract/action, datum/mind/person, client/player, original_key)
	if(!is_active_on(body) || body.stat != CONSCIOUS || QDELETED(action) || action.owner != body || action.target != src || (action != extract_minor && action != extract_major))
		return FALSE
	if(QDELETED(extract) || extract.loc != body || extract.Uses <= 0 || body.get_anatomy_item(ORGAN_SLOT_SLIME_EXTRACT) != extract)
		return FALSE
	return body.mind == person && body.client == player && body.key == original_key && (!person || (!QDELETED(person) && person.current == body))

/datum/species/jelly/luminescent/proc/activate_extract(mob/living/carbon/human/body, datum/action/innate/use_extract/action)
	if(extract_check || world.time < extract_cooldown || !is_active_on(body))
		return FALSE
	var/obj/item/slime_extract/extract = body.get_anatomy_item(ORGAN_SLOT_SLIME_EXTRACT)
	var/datum/callback/check = CALLBACK(src, PROC_REF(can_use_extract), body, extract, action, body.mind, body.client, body.key)
	if(!check.Invoke())
		return FALSE
	extract_check = check
	extract_cooldown = world.time + 10 SECONDS
	var/delay = extract.activate(body, src, action.activation_type)
	if(extract_check != check)
		return FALSE
	extract_check = null
	if(delay && check.Invoke())
		extract_cooldown = world.time + delay
	return TRUE

/datum/species/jelly/luminescent/proc/wait_for_extract(mob/living/carbon/human/body, obj/item/slime_extract/extract, delay)
	var/datum/callback/check = extract_check
	if(!check || !check.Invoke() || body.get_anatomy_item(ORGAN_SLOT_SLIME_EXTRACT) != extract)
		return FALSE
	var/datum/callback/pending = CALLBACK(src, PROC_REF(extract_pending), check)
	return do_after(body, delay, target = body, extra_checks = pending) && pending.Invoke()

/datum/species/jelly/luminescent/proc/extract_pending(datum/callback/check)
	return extract_check == check && check.Invoke()


/datum/action/innate/integrate_extract
	name = "Integrate Extract"
	desc = "Встройте экстракт слайма из активной руки, чтобы использовать его свойства."
	button_icon_state = "slimeconsume"
	icon_icon = 'icons/mob/actions/actions_slime.dmi'
	background_icon_state = "bg_alien"
	check_flags = AB_CHECK_CONSCIOUS

/datum/action/innate/integrate_extract/proc/update_name(obj/item/slime_extract/extract)
	name = extract ? "Eject Extract" : initial(name)
	desc = extract ? "Извлеките встроенный экстракт слайма." : initial(desc)
	button_icon_state = extract ? "slimeeject" : initial(button_icon_state)

/datum/action/innate/integrate_extract/ApplyIcon(atom/movable/screen/movable/action_button/current_button, force)
	..(current_button, TRUE)
	var/mob/living/carbon/human/body = owner
	var/obj/item/slime_extract/extract = body?.get_anatomy_item(ORGAN_SLOT_SLIME_EXTRACT)
	if(!QDELETED(extract))
		current_button.add_overlay(mutable_appearance(extract.icon, extract.icon_state))

/datum/action/innate/integrate_extract/Activate()
	var/mob/living/carbon/human/body = owner
	var/datum/species/jelly/luminescent/form = target
	if(!IsAvailable() || !istype(body) || !istype(form) || !form.is_active_on(body) || form.integrate_extract != src)
		return FALSE
	var/datum/component/organ_socket/socket = body.get_organ_socket(ORGAN_SLOT_SLIME_EXTRACT)
	if(QDELETED(socket))
		return FALSE
	if(socket.item)
		var/obj/item/slime_extract/installed = socket.disconnect()
		if(!installed?.is_unclaimed_in(body) || QDELETED(body))
			return FALSE
		if(!body.put_in_active_hand(installed) && installed.is_unclaimed_in(body))
			installed.forceMove(body.drop_location())
		to_chat(body, span_notice("Вы извлекаете [installed]."))
		return TRUE
	var/obj/item/slime_extract/extract = body.get_active_held_item()
	if(!istype(extract) || extract.Uses <= 0)
		to_chat(body, span_warning("Возьмите в активную руку экстракт слайма с оставшимися зарядами."))
		return FALSE
	if(!socket.install(extract, body))
		return FALSE
	to_chat(body, span_notice("Вы поглощаете [extract] и чувствуете, как он пульсирует внутри вас."))
	return TRUE

/datum/action/innate/use_extract
	name = "Extract Minor Activation"
	desc = "Активируйте экстракт с помощью заряженного желе."
	button_icon_state = "slimeuse1"
	icon_icon = 'icons/mob/actions/actions_slime.dmi'
	background_icon_state = "bg_alien"
	check_flags = AB_CHECK_CONSCIOUS
	var/activation_type = SLIME_ACTIVATE_MINOR

/datum/action/innate/use_extract/IsAvailable(silent = FALSE)
	var/mob/living/carbon/human/body = owner
	var/datum/species/jelly/luminescent/form = target
	if(!..() || !istype(body) || !istype(form) || !form.is_active_on(body) || form.extract_check || world.time < form.extract_cooldown)
		return FALSE
	var/obj/item/slime_extract/extract = body.get_anatomy_item(ORGAN_SLOT_SLIME_EXTRACT)
	return !QDELETED(extract) && extract.loc == body && extract.Uses > 0

/datum/action/innate/use_extract/ApplyIcon(atom/movable/screen/movable/action_button/current_button, force)
	..(current_button, TRUE)
	var/mob/living/carbon/human/body = owner
	var/obj/item/slime_extract/extract = body?.get_anatomy_item(ORGAN_SLOT_SLIME_EXTRACT)
	if(!QDELETED(extract))
		current_button.add_overlay(mutable_appearance(extract.icon, extract.icon_state))

/datum/action/innate/use_extract/Activate()
	if(!IsAvailable())
		return FALSE
	var/datum/species/jelly/luminescent/form = target
	return form.activate_extract(owner, src)

/datum/action/innate/use_extract/major
	name = "Extract Major Activation"
	desc = "Активируйте экстракт с помощью плазменного желе."
	button_icon_state = "slimeuse2"
	activation_type = SLIME_ACTIVATE_MAJOR

///////////////////////////////////STARGAZERS//////////////////////////////////////////

/datum/species/jelly/stargazer
	name = "Stargazer Slime Entity"
	id = SPECIES_STARGAZER
	species_signals = list(
		COMSIG_MOB_STATCHANGE = PROC_REF(on_link_status),
		COMSIG_PARENT_QDELETING = PROC_REF(close_network),
	)
	// Каждому участнику принадлежит отдельное действие в каждой из его сетей.
	var/tmp/list/linked_mobs = list()
	var/tmp/mob/living/carbon/human/slimelink_owner

/datum/species/jelly/stargazer/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	. = ..()
	if(!ishuman(C) || !is_active_on(C) || slimelink_owner)
		return
	slimelink_owner = C
	grant_species_action(C, /datum/action/innate/project_thought, src)
	grant_species_action(C, /datum/action/innate/link_minds, src)
	link_mob(C)

/datum/species/jelly/stargazer/on_species_loss(mob/living/carbon/human/C, datum/species/new_species, pref_load)
	close_network()
	return ..()

/datum/species/jelly/stargazer/Destroy()
	close_network()
	return ..()

/datum/species/jelly/stargazer/proc/close_network()
	SIGNAL_HANDLER
	unlink_all()
	slimelink_owner = null

/datum/species/jelly/stargazer/proc/unlink_all()
	for(var/mob/living/member as anything in linked_mobs.Copy())
		unlink_mob(member)

/datum/species/jelly/stargazer/proc/on_link_status(mob/living/member, new_stat, old_stat)
	SIGNAL_HANDLER
	if(member != slimelink_owner)
		if(new_stat == DEAD)
			unlink_mob(member)
		return
	if(new_stat == DEAD)
		unlink_all()
	else if(old_stat == DEAD)
		link_mob(member)

/datum/species/jelly/stargazer/proc/network_active()
	return is_active_on(slimelink_owner) && slimelink_owner.stat != DEAD

/datum/species/jelly/stargazer/proc/link_mob(mob/living/member)
	if(!network_active() || QDELETED(member) || member.stat == DEAD || linked_mobs[member])
		return FALSE
	if(member != slimelink_owner)
		if(HAS_TRAIT(member, TRAIT_MINDSHIELD) || member.anti_magic_check(FALSE, FALSE, TRUE, 0))
			return FALSE
		if(!network_active() || QDELETED(member) || member.stat == DEAD || linked_mobs[member])
			return FALSE
		RegisterSignal(member, COMSIG_MOB_STATCHANGE, PROC_REF(on_link_status))
	var/datum/action/innate/linked_speech/action = new(src)
	linked_mobs[member] = action
	action.Grant(member)
	if(QDELETED(action) || !action.can_send(member))
		if(linked_mobs[member] == action)
			unlink_mob(member)
		return FALSE
	if(member != slimelink_owner)
		to_chat(member, span_notice("Вы подключились к телепатической сети [slimelink_owner.real_name]."))
	return TRUE

/datum/species/jelly/stargazer/proc/unlink_mob(mob/living/member)
	var/datum/action/innate/linked_speech/action = linked_mobs[member]
	if(!action)
		return
	linked_mobs -= member
	if(member != slimelink_owner)
		UnregisterSignal(member, COMSIG_MOB_STATCHANGE)
	if(!QDELETED(action))
		qdel(action)
	if(member != slimelink_owner && !QDELETED(member) && !QDELETED(slimelink_owner))
		to_chat(member, span_notice("Ваша телепатическая связь с [slimelink_owner.real_name] разорвана."))

/datum/action/innate/linked_speech
	name = "Slimelink"
	desc = "Передать мысль всем участникам телепатической сети слайма."
	button_icon_state = "link_speech"
	icon_icon = 'icons/mob/actions/actions_slime.dmi'
	background_icon_state = "bg_alien"

/datum/action/innate/linked_speech/Grant(mob/grant_to)
	var/datum/species/jelly/stargazer/network = target
	if(grant_to && (QDELETED(network) || network.linked_mobs[grant_to] != src))
		return
	return ..()

/datum/action/innate/linked_speech/Remove(mob/remove_from)
	var/datum/species/jelly/stargazer/network = target
	var/mob/living/member = owner
	. = ..()
	if(member && member == remove_from && network?.linked_mobs[member] == src)
		network.unlink_mob(member)

/datum/action/innate/linked_speech/proc/can_send(mob/living/user)
	var/datum/species/jelly/stargazer/network = target
	return !QDELETED(src) && !QDELETED(user) && owner == user && user.stat != DEAD && !QDELETED(network) && network.linked_mobs[user] == src && network.network_active()

/datum/action/innate/linked_speech/Activate()
	var/mob/living/user = owner
	if(!can_send(user))
		return
	var/datum/mind/sender = user.mind
	var/sender_key = user.key
	var/message = sanitize(tgui_input_text(user, "Сообщение", "Телепатия слайма", trim_input = FALSE))
	if(message && !QDELETED(user) && user.mind == sender && user.key == sender_key)
		send_linked_message(user, message)

/datum/action/innate/linked_speech/proc/send_linked_message(mob/living/user, message)
	if(!can_send(user))
		return
	var/datum/species/jelly/stargazer/network = target
	var/msg = "<i><font color=#008CA2>\[Сеть [network.slimelink_owner.real_name]\] <b>[user]:</b> [message]</font></i>"
	log_directed_talk(user, network.slimelink_owner, msg, LOG_SAY, "slime link")
	for(var/mob/living/member as anything in network.linked_mobs)
		if(!QDELETED(member) && member.stat != DEAD)
			to_chat(member, msg)
	for(var/mob/dead as anything in GLOB.dead_mob_list)
		if(!antag_training_observer_hears(dead, user))
			continue
		var/link = FOLLOW_LINK(dead, user)
		to_chat(dead, "[link] [msg]")

/datum/action/innate/project_thought
	name = "Send Thought"
	desc = "Передать личное телепатическое сообщение тому, кого вы видите."
	button_icon_state = "send_mind"
	icon_icon = 'icons/mob/actions/actions_slime.dmi'
	background_icon_state = "bg_alien"

/datum/action/innate/project_thought/proc/can_project(mob/living/carbon/human/user)
	var/datum/species/jelly/stargazer/network = target
	return !QDELETED(src) && !QDELETED(network) && owner == user && network.slimelink_owner == user && network.network_active()

/datum/action/innate/project_thought/proc/can_reach(mob/living/carbon/human/user, mob/living/recipient)
	if(!can_project(user) || QDELETED(recipient) || !(recipient in oview(user)))
		return FALSE
	if(recipient.anti_magic_check(FALSE, FALSE, TRUE, 0))
		to_chat(user, span_notice("На пути к сознанию [recipient] встаёт бесконечная стена из фольги. Мысль не проходит."))
		return FALSE
	return TRUE

/datum/action/innate/project_thought/Activate()
	var/mob/living/carbon/human/user = owner
	if(!can_project(user))
		return
	var/datum/mind/sender = user.mind
	var/sender_key = user.key
	var/list/options = list()
	for(var/mob/living/candidate in oview(user))
		options += candidate
	var/mob/living/recipient = tgui_input_list(user, "Выберите получателя сообщения", "Передача мысли", options)
	if(QDELETED(user) || user.mind != sender || user.key != sender_key || !can_reach(user, recipient))
		return
	var/datum/mind/receiver = recipient.mind
	var/receiver_key = recipient.key
	var/msg = sanitize(tgui_input_text(user, "Сообщение", "Телепатия", trim_input = FALSE))
	if(!msg || QDELETED(user) || user.mind != sender || user.key != sender_key || QDELETED(recipient) || recipient.mind != receiver || recipient.key != receiver_key)
		return
	send_thought(user, recipient, msg)

/datum/action/innate/project_thought/proc/send_thought(mob/living/carbon/human/user, mob/living/recipient, msg)
	if(!can_reach(user, recipient))
		return
	log_directed_talk(user, recipient, msg, LOG_SAY, "slime telepathy")
	to_chat(recipient, "[span_notice("Вы слышите в голове чужой голос…")] <font color=#008CA2>[msg]</font>")
	to_chat(user, span_notice("Вы передали мысль «[msg]» персонажу [recipient]."))
	for(var/mob/dead as anything in GLOB.dead_mob_list)
		if(!isobserver(dead) || !antag_training_observer_hears(dead, user))
			continue
		var/follow_link_user = FOLLOW_LINK(dead, user)
		var/follow_link_target = FOLLOW_LINK(dead, recipient)
		to_chat(dead, "[follow_link_user] [span_name("[user]")] [span_alertalien("Телепатия слайма →")] [follow_link_target] [span_name("[recipient]")] [span_noticealien(msg)]")

/datum/action/innate/link_minds
	name = "Link Minds"
	desc = "Подключить чужой разум к своей сети, чтобы её участники могли общаться телепатически."
	button_icon_state = "mindlink"
	icon_icon = 'icons/mob/actions/actions_slime.dmi'
	background_icon_state = "bg_alien"

/datum/action/innate/link_minds/proc/can_continue(mob/living/carbon/human/user, mob/living/recipient, datum/mind/sender, sender_key, datum/mind/receiver, receiver_key)
	var/datum/species/jelly/stargazer/network = target
	if(QDELETED(src) || QDELETED(network) || QDELETED(user) || QDELETED(recipient) || owner != user || network.slimelink_owner != user || !network.network_active())
		return FALSE
	if(user.mind != sender || user.key != sender_key || recipient.mind != receiver || recipient.key != receiver_key)
		return FALSE
	return recipient.stat != DEAD && user.pulling == recipient && user.grab_state >= GRAB_AGGRESSIVE

/datum/action/innate/link_minds/Activate()
	var/mob/living/carbon/human/user = owner
	var/datum/species/jelly/stargazer/network = target
	if(QDELETED(user) || QDELETED(network) || network.slimelink_owner != user || !network.network_active())
		return
	if(!isliving(user.pulling) || user.grab_state < GRAB_AGGRESSIVE)
		to_chat(user, span_warning("Чтобы установить связь, крепко схватите собеседника!"))
		return
	var/mob/living/recipient = user.pulling
	var/datum/callback/check_link = CALLBACK(src, PROC_REF(can_continue), user, recipient, user.mind, user.key, recipient.mind, recipient.key)
	if(!check_link.Invoke())
		return
	to_chat(user, span_notice("Вы начинаете устанавливать телепатическую связь с [recipient]…"))
	to_chat(recipient, span_warning("Вы чувствуете чужое присутствие в своём сознании…"))
	if(!do_after(user, 6 SECONDS, target = recipient, extra_checks = check_link) || !check_link.Invoke())
		return
	if(network.link_mob(recipient))
		to_chat(user, span_notice("Вы подключили [recipient] к своей телепатической сети!"))
	else
		to_chat(user, span_warning("Не удаётся установить связь с [recipient]."))
		to_chat(recipient, span_warning("Чужое присутствие покидает ваше сознание."))
