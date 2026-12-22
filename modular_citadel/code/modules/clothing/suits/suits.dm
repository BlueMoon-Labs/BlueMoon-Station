/*/////////////////////////////////////////////////////////////////////////////////
///////																		///////
///////			Cit's exclusive suits, armor, etc. go here			///////
///////																		///////
*//////////////////////////////////////////////////////////////////////////////////


/obj/item/clothing/suit/armor/hos/trenchcoat/cloak
	name = "armored trenchcloak"
	desc = "Тренч, украшенный специальным легким кевларом. Похоже, этот вариант предназначен для ношения на плечах, а не для обычного ношения."
	mob_overlay_icon = 'modular_citadel/icons/mob/citadel/suit.dmi'
	icon_state = "hostrench"
	item_state = "hostrench"
	mutantrace_variation = STYLE_DIGITIGRADE
	body_parts_covered = CHEST|GROIN|ARMS|LEGS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON // BLUEMOON ADD - фикс отсутствия спрайта для персонажей с альтернативными ногами

/obj/item/clothing/suit/hooded/cloak/david
	name = "red cloak"
	icon_state = "goliath_cloak"
	desc = "Вам когда-нибудь хотелось выглядеть крутым без каких-либо усилий? Попробуйте этот красный плащ бренда НаноТрейзен, идеально подходящий для детей."
	hoodtype = /obj/item/clothing/head/hooded/cloakhood/david
	body_parts_covered = CHEST|ARMS
	mob_overlay_icon = 'icons/mob/clothing/suit.dmi' //BLUEMOON ADD мы хотим чтобы даже когда оно на шее оно смотрело именно сюда, а не в файл одежды шеи
	slot_flags = ITEM_SLOT_OCLOTHING
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_SNEK_TAURIC //bluemoon add

/obj/item/clothing/head/hooded/cloakhood/david
	name = "red cloak hood"
	icon_state = "golhood"
	desc = "скрой свое лицо от стыда с помощью этого фирменного капюшона НаноТрейзен"
	flags_inv = HIDEEARS|HIDEEYES|HIDEHAIR|HIDEFACIALHAIR
	mutantrace_variation = NONE
