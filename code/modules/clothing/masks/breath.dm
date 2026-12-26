/obj/item/clothing/mask/breath
	desc = "Плотно прилегающая маска, которую можно подключить к источнику воздуха."
	name = "breath mask"
	icon_state = "breath"
	item_state = "m_mask"
	body_parts_covered = 0
	clothing_flags = ALLOWINTERNALS
	visor_flags = ALLOWINTERNALS
	w_class = WEIGHT_CLASS_SMALL
	gas_transfer_coefficient = 0.1
	permeability_coefficient = 0.5
	actions_types = list(/datum/action/item_action/adjust)
	flags_cover = MASKCOVERSMOUTH
	visor_flags_cover = MASKCOVERSMOUTH
	resistance_flags = NONE
	mutantrace_variation = STYLE_MUZZLE

/obj/item/clothing/mask/breath/suicide_act(mob/living/carbon/user)
	user.visible_message("<span class='suicide'>[user] is wrapping \the [src]'s tube around [user.ru_ego()] neck! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	return OXYLOSS

/obj/item/clothing/mask/breath/attack_self(mob/user)
	adjustmask(user)

/obj/item/clothing/mask/breath/AltClick(mob/user)
	. = ..()
	if(!user.canUseTopic(src, BE_CLOSE, ismonkey(user)))
		return
	adjustmask(user)
	return TRUE

/obj/item/clothing/mask/breath/examine(mob/user)
	. = ..()
	. += "<span class='notice'>Alt-click [src] to adjust it.</span>"

/obj/item/clothing/mask/breath/medical
	desc = "Плотно прилегающая стерильная маска, которую можно подключить к источнику подачи воздуха."
	name = "medical mask"
	icon_state = "medical"
	item_state = "m_mask"
	permeability_coefficient = 0.01
	equip_delay_other = 10
