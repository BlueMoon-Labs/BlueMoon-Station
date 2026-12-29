/datum/quirk/biogenerator
	name = "Биогенератор"
	desc = "Для синтетиков, кроме протеанов. При создании персонажа биогенератор заменяет штатный зарядный кабель и позволяет получать энергию из пищи. Снятие квирка не возвращает кабель."
	value = 0
	gain_text = span_notice("Установлен биогенератор.")
	lose_text = span_notice("Квирк «Биогенератор» снят.")
	on_spawn_immediate = FALSE
	organ_layout = list(ORGAN_SLOT_BIOGENERATOR = /obj/item/organ/biogenerator)
	character_setup_available = FALSE

/datum/quirk/biogenerator/can_grant_organs(mob/living/carbon/body)
	return ishuman(body) && (SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SOCKET) && !isprotean(body)

/datum/quirk/biogenerator/on_spawn()
	. = ..()
	if(QDELETED(quirk_holder))
		return
	if(isprotean(quirk_holder))
		to_chat(quirk_holder, span_warning("Квирк «[name]» несовместим с протеанами: им необходима фабрика нанитов. Квирк удалён."))
		lose_text = null
		qdel(src)
		return
	if(!iscarbon(quirk_holder) || !can_grant_organs(quirk_holder))
		to_chat(quirk_holder, span_warning("Все квирки были сброшены, т.к. квирк [src] не подходит виду персонажа."))
		var/list/user_quirks = quirk_holder.roundstart_quirks
		user_quirks -= src
		for(var/datum/quirk/Q as anything in user_quirks)
			qdel(Q)
		qdel(src)
		return
