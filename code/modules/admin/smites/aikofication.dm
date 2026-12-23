/// Fires an absurd amount of bullets at the target
/datum/smite/aikofication
	name = "Aikofication"

/datum/smite/aikofication/effect(client/user, mob/living/target)
	. = ..()
	if(!ishuman(target))
		tgui_alert(usr, "ОШИБКА: цель не является человеком.", null, list("ОК"))
		return
	var/mob/living/carbon/human/human_target = target
	switch(tgui_input_list(usr, "Что сделать? В глобальном образце сейчас: [GLOB.dna_for_copying ? GLOB.dna_for_copying.real_name : "ничего"].", "Настройка внешности", list("Save", "Load"), localize = TRUE))
		if("Save")
			if(!GLOB.dna_for_copying || !istype(GLOB.dna_for_copying, /datum/dna))
				GLOB.dna_for_copying = new
			human_target.dna.copy_dna(GLOB.dna_for_copying)
			message_admins("[key_name(human_target)]'s dna has been saved into the punishment buffer.")
		if("Load")
			if(!GLOB.dna_for_copying || !istype(GLOB.dna_for_copying, /datum/dna))
				tgui_alert(usr, "ОШИБКА: нет образца для копирования!", null, list("ОК"))
				return
			var/old_name = human_target.real_name
			GLOB.dna_for_copying.transfer_identity(human_target, TRUE)
			human_target.real_name = human_target.dna.real_name
			var/obj/item/modular_computer/pda/worn = human_target.wear_id
			var/obj/item/card/id/W = human_target.wear_id?.GetID()
			if(W)
				W.registered_name = human_target.real_name
				W.update_label()
				if(worn)
					if(istype(worn, /obj/item/modular_computer/pda))
						worn.owner = W.registered_name
						worn.update_label()
			human_target.updateappearance(mutcolor_update=1)
			human_target.domutcheck()
			human_target.visible_message("[old_name] transforms into [human_target.real_name]")
			message_admins("[key_name(human_target)]'s dna has been loaded from the punishment buffer.")
