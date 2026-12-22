//From Hyper
/obj/item/clothing/gloves/latexsleeves
	name = "latex sleeves"
	desc = "Пара блестящих латексных рукавов, закрывающих руки."
	icon_state = "latex"
	item_state = "latex"
	icon = 'modular_splurt/icons/obj/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mobs/gloves.dmi'
	mutantrace_variation = NONE

/obj/item/clothing/gloves/latexsleeves/Initialize()
	. = ..()
	AddComponent(/datum/component/latex_lockable)

/obj/item/clothing/gloves/latexsleeves/security
	name = "security sleeves"
	desc = "Пара латексных рукавов с красной полосой над локтями, обозначающей, что владелец является сотрудником службы безопасности."
	icon_state = "latexsec"
	item_state = "latexsec"

/obj/item/clothing/head/dominatrixcap
	name = "dominatrix cap"
	desc = "Знак власти над телом."
	icon_state = "dominatrix"
	item_state = "dominatrix"
	icon = 'modular_splurt/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mobs/head.dmi'
	mutantrace_variation = NONE

/obj/item/clothing/shoes/highheels
	name = "high heels"
	desc = "Они заставляют владельца казаться выше и шумнее!"
	icon_state = "highheels"
	item_state = "highheels"
	icon = 'modular_splurt/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mobs/feet.dmi'


/obj/item/clothing/shoes/highheels/Initialize()
	. = ..()
	AddComponent(/datum/component/squeak, list('modular_splurt/sound/lewd/highheel1.ogg' = 1,'modular_splurt/sound/lewd/highheel2.ogg' = 1), 20)
//the classic click clack

/obj/item/clothing/neck/stole
	name = "white boa"
	desc = "Пушистая одежда на шее согреет вас и привлечет внимание окружающих."
	icon = 'modular_splurt/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/neck.dmi'
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "stole"
	item_state = ""	//no inhands

/obj/item/clothing/neck/stole/black
	name = "black boa"
	desc = "Пушистая одежда на шее согреет вас и привлечет внимание окружающих."
	icon = 'modular_splurt/icons/obj/clothing/neck.dmi'
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "stole"
	item_state = ""	//no inhands
	color = "#3d3d3d"

/obj/item/clothing/suit/fluffyhalfcrop
	name = "fluffy half-crop jacket"
	desc = "Пушистая полуукороченная куртка из синтетического меха – не столько о тепле, сколько о стиле!"
	icon_state = "fluffy"
	item_state = "fluffy"
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mobs/suits.dmi'
	body_parts_covered = CHEST|LEGS|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	mutantrace_variation = NONE

/obj/item/clothing/under/centcomdress
	name = "CentCom Dress Uniform"
	desc = "Стильная, но откровенная парадная форма экстравагантного черного и золотого цветов, достойная тех, кто весь день сидит и смотрит в камеры в офисе."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	icon_state = "ccdress"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform_digi.dmi'
	item_state = "r_suit"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	//We will never know why CC can make their skimpy outfits tough as nails
	body_parts_covered = CHEST|GROIN|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	cold_protection = CHEST|GROIN|ARMS
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	heat_protection = CHEST|GROIN|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/centcomdress/vk
	name = "Virginkiller CentCom Dress Uniform"
	desc = "Эта черно-золотая красавица, похоже, не помогает в оформлении документов."
	icon_state = "ccdressvk"

/obj/item/clothing/under/raccveralls
	name = "Form Fitting Overalls"
	desc = "Облегающий комбинезон по фигуре."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	icon_state = "raccveralls"
	item_state = "raccveralls"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/raccveralls/flush_shirt
	name = "Flushed Shirt"
	desc = "Покрасневшая рубашка."
	icon_state = "flushshirt"
	item_state = "y_suit"
	body_parts_covered = CHEST|ARMS

/obj/item/clothing/under/officesexy
	name = "Revealing office uniform"
	desc = "Сексуальная офисная униформа с низкой укороченной передней частью, позволяющей продемонстрировать грудь или бюстгальтер. И высокое платье, прикрывающее живот, в комплекте с набором пуговиц."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	icon_state = "office_revealing"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	item_state = "office_revealing"
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	unique_reskin = list(
		"Standart" = list(
			"icon_state" = "office_revealing",
			"item_state" = "office_revealing",
			"name" = "Revealing office uniform"
		),
		"Slutty" = list(
			"icon_state" = "office_revealing_slut",
			"item_state" = "office_revealing_slut",
			"name" = "Revealing slutty uniform"
		)
	)
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/vaultsuit
	name = "vault suit"
	desc = "Плотно облегающий стандартный комбинезон Vault-Tec! Шикарно!"
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	icon_state = "vaultsuit"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	item_state = "b_suit"
	item_state = "b_suit"
	can_adjust = FALSE
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform_digi.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_ALL_TAURIC
	var/firstpickup = TRUE
	var/pickupsound = TRUE

/obj/item/clothing/under/vaultsuit/no_sound
	pickupsound = FALSE

/obj/item/clothing/under/vaultsuit/equipped(mob/user, slot)
	. = ..()
	if(!pickupsound)
		return
	if(!ishuman(user))
		return
	if(slot == ITEM_SLOT_ICLOTHING)
		if(!firstpickup)
			SEND_SOUND(user, sound('modular_splurt/sound/effects/vaultsuit/FalloutEXPUp.ogg', volume = 50))
		else
			firstpickup = FALSE
			SEND_SOUND(user, sound('modular_splurt/sound/effects/vaultsuit/FalloutLevelUp.ogg', volume = 50))
			SEND_SOUND(user, sound('modular_splurt/sound/effects/vaultsuit/InkSpotsSting.ogg', volume = 60))
	return

/obj/item/clothing/suit/toggle/tunnelfox
	name = "tunnel fox jacket"
	desc = "Правило туннельных лисиц!"
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	icon_state = "tunnelfox"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'
	item_state = "tunnelfox"
	body_parts_covered = CHEST|LEGS|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	togglename = "пуговицы"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

