/datum/quirk/powersharing
	name = "Двусторонняя Зарядка"
	desc = "ТОЛЬКО ДЛЯ СИНТЕТИКОВ! Вы можете использовать в руке свой имплант зарядки, чтобы переключить его в режим раздачи энергии, чтобы заряжать ЛКП и батареи из своего аккумулятора. Если другой синтетик держит в руке зарядник, вы можете поделиться с ним зарядкой. К сожалению, эта модификация увеличивает постоянное потребление энергии на 5%."
	value = 0
	gain_text = span_danger("Я могу делиться энергией с другими!")
	lose_text = span_notice("Я вам что, павербанк? Катитесь к чёрту!")
	on_spawn_immediate = FALSE // иначе on_spawn из-за потенциального удаления квирка ломается
	organ_grants = list(ORGAN_SLOT_POWER_SHARING = /obj/item/organ/power_sharing)
	character_setup_available = FALSE

/datum/quirk/powersharing/can_grant_organs(mob/living/carbon/body)
	return ishuman(body) && isrobotic(body)

/datum/quirk/powersharing/on_spawn()
	. = ..()
	if(QDELETED(quirk_holder))
		return
	if(!can_grant_organs(quirk_holder))
		to_chat(quirk_holder, span_warning("Все квирки были сброшены, т.к. квирк [src] не подходит виду персонажа."))
		var/list/user_quirks = quirk_holder.roundstart_quirks
		user_quirks -= src
		for(var/datum/quirk/Q as anything in user_quirks)
			qdel(Q)
		qdel(src)

// Модуль отвечает за отдачу энергии. Разъём и накопитель предоставляют другие части тела.
/obj/item/organ/power_sharing
	name = "bidirectional charging module"
	desc = "Модуль обратной подачи энергии через зарядный кабель. Увеличивает постоянный расход энергии на 5%."
	icon_state = "brain_implant"
	zone = BODY_ZONE_CHEST
	slot = ORGAN_SLOT_POWER_SHARING
	status = ORGAN_ROBOTIC
	organ_flags = ORGAN_SYNTHETIC
	ru_name = "модуль двусторонней зарядки"
	ru_name_capital = "Модуль двусторонней зарядки"
	var/power_cost_multiplier = 1.05
	var/datum/physiology/modified_physiology

/datum/body_modification/organ_power_sharing
	item_type = /obj/item/organ/power_sharing
	placement_zones = ORGAN_PLACEMENT_COMPACT
	implant = list("id" = "power_sharing", "label" = "Двусторонняя зарядка", "desc" = "Позволяет отдавать энергию через зарядный кабель; повышает расход на 5%.", "cost" = 1, "path" = /obj/item/organ/power_sharing, "requires" = list(ORGAN_SLOT_POWER_CELL = /datum/organ_socket/item/cell))

/obj/item/organ/power_sharing/Insert(mob/living/carbon/body, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(!. || QDELETED(src) || owner != body || !ishuman(body))
		return
	RegisterSignal(body, COMSIG_SPECIES_GAIN, PROC_REF(connect_module))
	RegisterSignal(body, COMSIG_SPECIES_LOSS, PROC_REF(disconnect_module))
	connect_module(body)

/obj/item/organ/power_sharing/Remove(special = FALSE)
	if(ishuman(owner))
		UnregisterSignal(owner, list(COMSIG_SPECIES_GAIN, COMSIG_SPECIES_LOSS))
		disconnect_module(owner)
	return ..()

/obj/item/organ/power_sharing/proc/connect_module(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	if(QDELETED(src) || QDELETED(body) || owner != body || modified_physiology || QDELETED(body.physiology))
		return
	var/has_socket = SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SOCKET
	if(!has_socket && !isrobotic(body))
		return
	modified_physiology = body.physiology
	modified_physiology.set_modifier(src, "power_sharing", list("hunger_mod" = power_cost_multiplier))
	if(has_socket)
		RegisterSignal(body, COMSIG_LIVING_POWER_CAPABILITIES, PROC_REF(on_power_query))
	ADD_TRAIT(body, TRAIT_BLUEMOON_POWERSHARING, REF(src))

/obj/item/organ/power_sharing/proc/disconnect_module(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	if(owner != body || !modified_physiology)
		return
	UnregisterSignal(body, COMSIG_LIVING_POWER_CAPABILITIES)
	if(!QDELETED(modified_physiology))
		modified_physiology.remove_modifier(src, "power_sharing")
	modified_physiology = null
	REMOVE_TRAIT(body, TRAIT_BLUEMOON_POWERSHARING, REF(src))

/obj/item/organ/power_sharing/proc/on_power_query(mob/living/carbon/body, datum/power_connection/connection)
	SIGNAL_HANDLER
	if(!QDELETED(src) && owner == body && modified_physiology)
		return POWER_CAP_SHARING
