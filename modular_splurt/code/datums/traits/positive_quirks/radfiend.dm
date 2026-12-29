/datum/quirk/rad_fiend
	name = "Рад Фьенд"
	desc = "Вас благословил согревающий свет Атома, заставляющий вас постоянно излучать едва заметное свечение. Только особо интенсивное излучение способно проникнуть через ваш защитный барьер."
	value = 2
	organ_layout = list(ORGAN_SLOT_RADIOPROTECTIVE_GLAND = /obj/item/organ/accessory/radioprotective)
	gain_text = span_notice("Вы чувствуете в себе силы благодаря свечению Атома.")
	lose_text = span_notice("Вы понимаете, что радиация не такая уж безопасная.")

/obj/item/organ/accessory/radioprotective
	name = "radioprotective gland"
	desc = "Подавляет обычные последствия накопленного излучения и придаёт телу слабое свечение."
	slot = ORGAN_SLOT_RADIOPROTECTIVE_GLAND
	granted_traits = list(TRAIT_RAD_FIEND)
	installed_signals = list(COMSIG_CARBON_RADIATION_SYMPTOMS = PROC_REF(protect_body))
	var/datum/action/body_glow/radioactive/glow

/obj/item/organ/accessory/radioprotective/apply_effects(mob/living/carbon/body)
	. = ..()
	if(!effects_applied || !installed_in(body))
		return
	if(QDELETED(glow))
		glow = new(src)
	glow.Grant(body)

/obj/item/organ/accessory/radioprotective/remove_effects(mob/living/carbon/body)
	if(!QDELETED(glow) && glow.owner == body)
		glow.Remove(body)
	return ..()

/obj/item/organ/accessory/radioprotective/Destroy()
	QDEL_NULL(glow)
	return ..()

/obj/item/organ/accessory/radioprotective/proc/protect_body(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(effects_applied && installed_in(body))
		return COMPONENT_BLOCK_RADIATION_PROCESSING

/datum/action/body_glow/radioactive
	desc = "Настроить цвет радиоактивного свечения."
	glow_color = "#39ff14"
	glow_range = 2
	min_range = 1
