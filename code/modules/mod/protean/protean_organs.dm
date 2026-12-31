/obj/item/organ/heart/protean
	name = "orchestrator module"
	desc = "A small computer, designed for highly parallel workloads."
	icon = PROTEAN_ORGAN_SPRITE
	icon_state = "orchestrator"
	status = ORGAN_ROBOTIC
	organ_flags = ORGAN_SYNTHETIC | ORGAN_NANOMACHINE
	ru_name = "модуль оркестратора"

/datum/body_modification/organ_heart_protean
	item_type = /obj/item/organ/heart/protean
	organ_policy = list(
		"base" = /obj/item/organ/heart/protean,
		"modifications" = list(/datum/organ_modification/reinforced),
	)

/obj/item/organ/eyes/protean
	name = "imaging nanites"
	icon_state = "cybernetic_eyeballs"
	maxHealth = STANDARD_ORGAN_THRESHOLD
	status = ORGAN_ROBOTIC
	custom_materials = list(/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT, /datum/material/glass = HALF_SHEET_MATERIAL_AMOUNT)
	desc = "Nanites designed to collect visual data from the surrounding world."
	organ_flags = ORGAN_SYNTHETIC | ORGAN_NANOMACHINE
	ru_name = "зрительные наниты"

/datum/body_modification/organ_eyes_protean
	item_type = /obj/item/organ/eyes/protean
	organ_policy = list(
		"base" = /obj/item/organ/eyes/protean,
		"modifications" = list(/datum/organ_modification/light_filter, /datum/organ_modification/reinforced),
	)

/obj/item/organ/liver/protean
	name = "reagent catalyst"
	icon_state = "liver-c"
	status = ORGAN_ROBOTIC
	filterToxins = FALSE
	custom_materials = list(/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT, /datum/material/glass = HALF_SHEET_MATERIAL_AMOUNT)
	desc = "A nanite harvester that processes chemicals and distributes them to the nanite swarm."
	organ_flags = ORGAN_SYNTHETIC | ORGAN_NANOMACHINE | ORGAN_UNREMOVABLE
	ru_name = "реагентный катализатор"

/datum/body_modification/organ_liver_protean
	item_type = /obj/item/organ/liver/protean
	organ_policy = list(
		"base" = /obj/item/organ/liver/protean,
		"modifications" = list(/datum/organ_modification/reinforced),
	)

/obj/item/organ/liver/protean/Initialize(mapload)
	. = ..()
	add_atom_colour(COLOR_GRAY, FIXED_COLOUR_PRIORITY)

/obj/item/organ/ears/protean
	name = "sensory nanites"
	icon_state = "ears-c"
	status = ORGAN_ROBOTIC
	damage_multiplier = 1.2
	desc = "Nanites designed to collect audio feedback from the surrounding world."
	organ_flags = ORGAN_SYNTHETIC | ORGAN_NANOMACHINE
	ru_name = "слуховые наниты"

/datum/body_modification/organ_ears_protean
	item_type = /obj/item/organ/ears/protean
	organ_policy = list(
		"base" = /obj/item/organ/ears/protean,
		"modifications" = list(/datum/organ_modification/hearing, /datum/organ_modification/reinforced),
	)

/obj/item/organ/ears/protean/Initialize(mapload)
	. = ..()
	add_atom_colour(COLOR_GRAY, FIXED_COLOUR_PRIORITY)

/obj/item/organ/tongue/cybernetic/protean
	name = "protean audio fabricator"
	desc = "Millions of nanites vibrate in harmony to create the sound you hear."
	organ_flags = ORGAN_SYNTHETIC | ORGAN_NANOMACHINE
	reports_ph = FALSE

/obj/item/organ/tongue/cybernetic/protean/Initialize(mapload)
	. = ..()
	add_atom_colour(COLOR_GRAY, FIXED_COLOUR_PRIORITY)

/obj/item/organ/stomach/protean
	name = "refactory"
	desc = "An extremely fragile factory used to recycle materials and create more nanite mass. Needed to repair a collapsed Protean; it can be installed through the suit's maintenance panel or as an organ."
	icon = PROTEAN_ORGAN_SPRITE
	icon_state = "refactory"
	status = ORGAN_ROBOTIC
	organ_flags = ORGAN_SYNTHETIC | ORGAN_NANOMACHINE
	ru_name = "рефакторий"
	var/metal_max = PROTEAN_METAL_MAX
	var/metal = PROTEAN_METAL_MAX
	var/metabolism_modifier = 1
	var/feeding_time = 1 SECONDS
	var/repair_multiplier = 1
	COOLDOWN_DECLARE(starving_message)
	COOLDOWN_DECLARE(damage_delay)

/datum/body_modification/organ_stomach_protean
	item_type = /obj/item/organ/stomach/protean
	organ_policy = list(
		"base" = /obj/item/organ/stomach/protean,
		"modifications" = list(/datum/organ_modification/refactory/reserve, /datum/organ_modification/refactory/economical),
	)

/obj/item/organ/stomach/protean/Initialize(mapload)
	. = ..()
	metal = rand(metal_max / 2, metal_max)

/obj/item/organ/stomach/protean/Insert(mob/living/carbon/receiver, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(!. || QDELETED(src) || owner != receiver)
		return
	RegisterSignal(receiver, COMSIG_CARBON_SERVICE, PROC_REF(on_feed))
	ADD_TRAIT(receiver, TRAIT_NOHUNGER, REF(src))

/obj/item/organ/stomach/protean/Remove(special = FALSE)
	if(owner)
		UnregisterSignal(owner, COMSIG_CARBON_SERVICE)
		REMOVE_TRAIT(owner, TRAIT_NOHUNGER, REF(src))
		owner.remove_movespeed_modifier(/datum/movespeed_modifier/protean_starvation)
	return ..()

/obj/item/organ/stomach/protean/on_life(seconds_per_tick = SSmobs.wait / (1 SECONDS), times_fired, processed = NONE)
	var/mob/living/carbon/body = owner
	if(!body || body.loc == get_protean_modsuit(body))
		return
	var/datum/species/mammal/protean/form = body.dna?.species
	. = ..()
	if(!. || !istype(form) || !form.is_active_on(body) || !installed_in(body) || !body.client || is_centcom_level(body.z) || istype(get_area(body), /area/centcom/holding))
		return
	handle_metabolism(seconds_per_tick)

/obj/item/organ/stomach/protean/proc/handle_metabolism(seconds_per_tick)
	var/mob/living/carbon/body = owner
	var/datum/species/mammal/protean/form = body?.dna?.species
	if(!istype(form) || !form.is_active_on(body) || !installed_in(body) || seconds_per_tick <= 0)
		return
	if(metal <= PROTEAN_STOMACH_FALTERING)
		body.adjustBruteLoss(PROTEAN_REGEN_AMOUNT, forced = TRUE, only_organic = FALSE)
		if(!installed_in(body) || !form.is_active_on(body) || metal > PROTEAN_STOMACH_FALTERING)
			return
		body.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/protean_starvation, multiplicative_slowdown = PROTEAN_STARVATION_SLOWDOWN)
		if(COOLDOWN_FINISHED(src, starving_message))
			to_chat(body, span_warning("Вы голодаете! Срочно найдите металл!"))
			COOLDOWN_START(src, starving_message, PROTEAN_WARNING_TIME)
		return
	body.remove_movespeed_modifier(/datum/movespeed_modifier/protean_starvation)
	var/hunger = metabolism_modifier * form.get_form_metabolism_factor()
	if(metal > PROTEAN_REGEN_THRESHOLD)
		hunger += PROTEAN_REGEN_COST * regenerate_damage(body, form)
		if(installed_in(body) && form.is_active_on(body))
			var/blood_amount = min(BLOOD_VOLUME_NORMAL - body.blood_volume, PROTEAN_BLOOD_REGEN_RATE * seconds_per_tick)
			if(blood_amount > 0)
				body.blood_volume += blood_amount
				hunger += PROTEAN_BLOOD_COST * blood_amount / (PROTEAN_BLOOD_REGEN_RATE * seconds_per_tick)
	// За уже выполненный ремонт платит исходный рефакторий, даже если его пересадили при updatehealth.
	if(!QDELETED(src))
		metal = max(0, metal - metal_max / PROTEAN_METABOLISM_RATE * hunger * seconds_per_tick)

/obj/item/organ/stomach/protean/proc/regenerate_damage(mob/living/carbon/body, datum/species/form)
	var/factor = COOLDOWN_FINISHED(src, damage_delay) ? 1 : clamp(1 - COOLDOWN_TIMELEFT(src, damage_delay) / PROTEAN_REGEN_TIME, 0, 1)
	var/heal_amount = PROTEAN_REGEN_AMOUNT * factor * repair_multiplier
	if(heal_amount <= 0)
		return 0
	var/brute_before = body.getBruteLoss()
	var/burn_before = body.getFireLoss()
	var/corruption_before = body.getToxLoss(TOX_SYSCORRUPT)
	if(brute_before > 0)
		body.adjustBruteLoss(-heal_amount, updating_health = FALSE, forced = TRUE, only_organic = FALSE)
	if(burn_before > 0 && installed_in(body) && form.is_active_on(body))
		body.adjustFireLoss(-heal_amount, updating_health = FALSE, forced = TRUE, only_organic = FALSE)
	if(corruption_before > 0 && installed_in(body) && form.is_active_on(body))
		body.adjustToxLoss(-heal_amount, updating_health = FALSE, forced = TRUE, toxins_type = TOX_SYSCORRUPT)
	if(QDELETED(body))
		return 0
	var/restored = max(brute_before - body.getBruteLoss(), burn_before - body.getFireLoss(), corruption_before - body.getToxLoss(TOX_SYSCORRUPT))
	if(restored <= 0)
		return 0
	body.updatehealth()
	return restored / PROTEAN_REGEN_AMOUNT

/obj/item/organ/stomach/protean/proc/on_damage(damage, damage_type, sharpness)
	if(damage <= 0)
		return
	// Живые наниты не кровоточат гидравликой: раны на них не накладываются,
	// регенерация просто уходит на восстановление после паузы.
	COOLDOWN_START(src, damage_delay, PROTEAN_REGEN_TIME)

/obj/item/organ/stomach/protean/proc/get_resource_nutrition(obj/item/stack/resource)
	if(!istype(resource) || QDELETED(resource) || resource.is_cyborg || resource.get_amount() <= 0)
		return 0
	if(length(resource.mats_per_unit))
		var/nutrition = 0
		for(var/material_type in resource.mats_per_unit)
			var/datum/material/material = SSmaterials.GetMaterialRef(material_type)
			nutrition += max(0, resource.mats_per_unit[material_type]) / MINERAL_MATERIAL_AMOUNT * get_material_nutrition(material)
		return nutrition
	if(resource.material_type)
		return get_material_nutrition(SSmaterials.GetMaterialRef(resource.material_type))
	if(!istype(resource, /obj/item/stack/sheet) && !istype(resource, /obj/item/stack/ore))
		return 0
	for(var/key in SSmaterials.materials)
		var/datum/material/material = SSmaterials.materials[key]
		if(ispath(material.sheet_type) && istype(resource, material.sheet_type))
			return get_material_nutrition(material)
	return PROTEAN_RESOURCE_FALLBACK_NUTRITION

/obj/item/organ/stomach/protean/proc/get_material_nutrition(datum/material/material)
	if(!material || material.value_per_unit <= 0)
		return PROTEAN_RESOURCE_BASE_NUTRITION
	var/datum/material/iron/iron = SSmaterials.GetMaterialRef(/datum/material/iron)
	return sqrt(material.value_per_unit / iron.value_per_unit) * PROTEAN_RESOURCE_BASE_NUTRITION

// Во время операции инструмент остаётся у хирурга. При ожогах кабель используется для ремонта.
/obj/item/organ/stomach/protean/proc/on_feed(mob/living/carbon/body, obj/item/stack/resource, mob/living/user, datum/body_service/request)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != owner || !isprotean(body) || !istype(resource) || length(body.surgeries) || (user.a_intent == INTENT_HARM && user != body))
		return
	if((istype(resource, /obj/item/stack/cable_coil) && body.getFireLoss() > 0) || !get_resource_nutrition(resource))
		return
	request.offer("Отправить материал в переработчик", CALLBACK(src, PROC_REF(eat_resource), resource, user, body))

/obj/item/organ/stomach/protean/proc/eat_resource(obj/item/stack/resource, mob/living/user, mob/living/carbon/body = owner)
	var/datum/species/mammal/protean/form = body?.dna?.species
	if(!istype(form) || !form.is_active_on(body) || !installed_in(body) || !get_resource_nutrition(resource))
		return FALSE
	if(metal >= metal_max)
		to_chat(user, span_warning("Хранилище материалов заполнено!"))
		return TRUE
	if(!do_after(user, feeding_time, body) || !installed_in(body) || !form.is_active_on(body) || QDELETED(resource) || QDELETED(user) || !user.is_holding(resource) || !user.Adjacent(body))
		return TRUE
	if(length(body.surgeries) || (user.a_intent == INTENT_HARM && user != body) || (istype(resource, /obj/item/stack/cable_coil) && body.getFireLoss() > 0))
		return TRUE
	var/nutrition = min(get_resource_nutrition(resource), metal_max - metal)
	if(nutrition <= 0 || !resource.use(1) || QDELETED(src))
		return TRUE
	metal = min(metal_max, metal + nutrition)
	if(!installed_in(body) || !form.is_active_on(body))
		return TRUE
	if(user != body)
		body.adjustBruteLoss(-PROTEAN_FEED_HEAL * nutrition, forced = TRUE, only_organic = FALSE)
	if(installed_in(body) && form.is_active_on(body))
		to_chat(body, span_notice("Переработчик восстановил [round(nutrition, PROTEAN_RESOURCE_PRECISION)] ед. массы. Запас: [round(metal, PROTEAN_RESOURCE_PRECISION)]/[metal_max]."))
	return TRUE

/datum/movespeed_modifier/protean_starvation
	variable = TRUE


/obj/item/organ/eyes/protean/emp_act(severity)
	. = ..()
	if(!owner || . & EMP_PROTECT_SELF)
		return
	applyOrganDamage(get_protean_emp_damage(severity))

/obj/item/organ/liver/protean/emp_act(severity)
	. = ..()
	if(!owner || . & EMP_PROTECT_SELF)
		return
	applyOrganDamage(get_protean_emp_damage(severity))

/obj/item/organ/ears/protean/emp_act(severity)
	. = ..()
	if(!owner || . & EMP_PROTECT_SELF)
		return
	applyOrganDamage(get_protean_emp_damage(severity))

/proc/get_protean_emp_damage(severity)
	return severity >= PROTEAN_EMP_THRESHOLD ? PROTEAN_EMP_HEAVY_DAMAGE : PROTEAN_EMP_LIGHT_DAMAGE

/obj/item/organ/eyes/ipc/protean
	parent_type = /obj/item/organ/eyes/protean

/obj/item/organ/liver/ipc/protean
	parent_type = /obj/item/organ/liver/protean

/obj/item/organ/ears/cybernetic/protean
	parent_type = /obj/item/organ/ears/protean
