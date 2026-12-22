/obj/item/clothing/neck/tie/cross
	name = "Christian Cross Necklace"
	desc = "Аминь."
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/clothing/misc.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/mob/clothing/misc.dmi'
	icon_state = "cross"

/obj/item/clothing/neck/tie/bandagewraps
	name = "Bandage wraps"
	desc = "Бедный солдат. Возьми аптечку."
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/clothing/misc.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/mob/clothing/misc.dmi'
	icon_state = "head1"
	unique_reskin = list(
		"Head 2" = list("icon_state" = "head2"),
		"Head 3" = list("icon_state" = "head3"),
		"Head Bloody" = list("icon_state" = "head1b"),
		"Head Bloody 2" = list("icon_state" = "headb"),
		"Head Bloody 3" = list("icon_state" = "head3b"),
		"Chest" = list("icon_state" = "chest1"),
		"Chest 2" = list("icon_state" = "chest2"),
		"Chest Bloody" = list("icon_state" = "chest1b"),
		"Chest 2 Bloody" = list("icon_state" = "chestb")
	)

///


/obj/item/clothing/mask/balaclava/breath/redscarf
	name = "Red facescarf"
	desc = "тактично круто"
	icon_state = "red"
	item_state = "red"
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/clothing/misc.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/mob/clothing/misc.dmi'
	flags_inv = HIDEFACE|HIDEFACIALHAIR
	visor_flags_inv = HIDEFACE|HIDEFACIALHAIR
	mutantrace_variation = STYLE_MUZZLE|STYLE_NO_ANTHRO_ICON
	clothing_flags = ALLOWINTERNALS

/obj/item/clothing/mask/balaclava/breath/redscarf/bluescarf
	name = "Blue facescarf"
	icon_state = "blue"
	item_state = "blue"

/obj/item/clothing/mask/balaclava/breath/redscarf/purplescarf
	name = "Purple facescarf"
	icon_state = "purple"
	item_state = "purple"

/obj/item/clothing/mask/balaclava/breath/redscarf/yellowscarf
	name = "Yellow facescarf"
	icon_state = "yellow"
	item_state = "yellow"


/obj/item/clothing/mask/balaclava/breath/redscarf/greenscarf
	name = "Green facescarf"
	icon_state = "green"
	item_state = "green"

/obj/item/clothing/mask/gas/syndicate/ds/wide
	name = "wide shape balaclava"
	desc = "За организацию ваших хитрых тайных операций. Оснащен дополнительными волокнами, позволяющими пользователю нормально дышать."
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/clothing/misc.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/mob/clothing/misc.dmi'
	icon_state = "balaclava_wide"
	flags_inv = HIDEHAIR|HIDEFACE|HIDEEARS|HIDEFACIALHAIR
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/mask/gas/syndicate/ds/mouth
	name = "mouth balaclava"
	desc = "Ложись на пол, сука."
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/clothing/misc.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/mob/clothing/misc.dmi'
	icon_state = "balaclava_mouth"
	flags_inv = HIDEHAIR|HIDEFACE|HIDEEARS|HIDEFACIALHAIR
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/mask/gas/syndicate/ds/coif
	name = "terra gov balaclava"
	desc = "Тактический капюшон Солнечной Федерации"
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/clothing/misc.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/mob/clothing/misc.dmi'
	icon_state = "coif"
	flags_inv = HIDEHAIR|HIDEFACE|HIDEEARS|HIDEFACIALHAIR
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON


///

/obj/item/clothing/under/rank/security/officer/urban_camo
	name = "urban camouflage uniform"
	desc = "городской раскрашенный военный костюм, разработанный Bibis&Co. Обычно ассоциируется с CEHU и ЧВК LonoMith."
	icon_state = "urban_camo"
	item_state = "urban_camo"
	unique_reskin = list(
		"Urban" = list("icon_state" = "urban_camo")
	)

/obj/item/clothing/neck/cloak/cape_blue
	name = "blue cape"
	desc = "Стильный."
	icon_state = "cape_blue"
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/clothing/misc.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/mob/clothing/misc.dmi'

/obj/item/clothing/neck/cloak/armplate_blue
	name = "blue armplate"
	desc = "Стильный."
	icon_state = "armplate_blue"
	item_state = "armplate_blue"
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/clothing/misc.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/mob/clothing/misc.dmi'

// end bluemoon edit - Katana Zero

//// The default nun robe change to uniform slot


/obj/item/clothing/under/rank/civilian/chaplain/nun
	name = "nun robe"
	desc = "Максимальное благочестие в этой звездной системе."
	icon = 'icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'icons/mob/clothing/suit.dmi'
	icon_state = "nun"
	item_state = "nun"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS|HANDS
	//flags_inv = HIDEJUMPSUIT
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	unique_reskin = list(
		"Nun 2" = list("icon_state" = "nun2"),
		"Nun 3" = list("icon_state" = "nun3"),
		"Nun 4" = list("icon_state" = "nun4"),
		"Nun 5" = list("icon_state" = "nun5"),
		"Nun 6" = list("icon_state" = "nun6"),
		"Nun 7" = list("icon_state" = "nun7")
	)
	alternate_worn_layer = DRESS_LAYER

////////////////

/obj/item/clothing/suit/suspenders/suspenders_white
	name = "white suspenders"
	desc = "Они приостанавливают иллюзию живописи."
	icon_state = "suspenders_white"

////////////////////////


/obj/effect/overlay/typing_indicator/lawyer
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	icon = SPEECH_BUBBLE_ICON
	icon_state = "lawyer_typing"
	appearance_flags = RESET_COLOR | TILE_BOUND | PIXEL_SCALE
	layer = ABOVE_FLY_LAYER

/////////////////////////////////////////////////////////////////////////////////////////////////////////////////

/datum/uplink_item/stealthy_weapons/akimbo
	name = "Akimbo Guide"
	desc = "Книга, которая наделяет агента способностью без труда использовать тяжелое двуручное оружие одной рукой, а так же эффективно стрелять по-македонски."
	item = /obj/item/book/granter/trait/akimbo
	cost = 6
	purchasable_from = UPLINK_TRAITORS


/obj/item/book/granter/trait/akimbo
	name = "The Rules of Engagement"
	desc = "После прочтения позволяет эффективнее вести стрельбу из оружия. Точность стрельбы с двух рук вырастет в разы, а так же появится возможность стрелять одной рукой с двурочного оружия."
	oneuse = TRUE
	granted_trait = TRAIT_AKIMBO
	traitname = "akimbo"
	icon_state = "book1"
	remarks = list("One smooth motion...", "Palm the pistol bolt...", "Push up, rotate back, push forward, down...", "Don't slap yourself with the second gun...", "Wait, what's this about shooting firearms?", "Who just scribbled \"Z\" and \"LMB\" on this page?")
