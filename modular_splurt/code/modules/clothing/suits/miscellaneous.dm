//Main code edits
/obj/item/clothing/suit/toggle/jacket
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/toggle/wbreakpoly
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

//Own stuff

/* Already exists
/obj/item/clothing/under/wedding_dress
	name = "wedding dress"
	desc = "A luxurious gown for once-in-a-lifetime occasions."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	icon_state = "wedding_dress"
	body_parts_covered = CHEST|GROIN|LEGS
	flags_cover = HIDESHOES
	mutantrace_variation = NONE
	can_adjust = FALSE
*/

/obj/item/clothing/suit/hooded/wintercoat/security/pink
	name = "pink security winter coat"
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/clothing_righthand.dmi'
	icon_state = "coatsecuritypink"
	item_state = "coatsecuritypink"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/security/pink

/obj/item/clothing/head/hooded/winterhood/security/pink
	icon = 'modular_splurt/icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/head.dmi'
	icon_state = "winterhood_securitypink"

/obj/item/clothing/suit/toggle/rp_jacket
	name = "Yellow Jacket"
	desc = "Желтая куртка с пушистым воротником."
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'
	icon_state = "jacket_yellow"
	item_state = "jacket_yellow"
	body_parts_covered = CHEST|ARMS
	cold_protection = CHEST|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT

/obj/item/clothing/suit/toggle/rp_jacket/orange
	name = "Orange Jacket"
	desc = "Оранжевая куртка с пушистым воротником."
	icon_state = "jacket_orange"
	item_state = "jacket_orange"

/obj/item/clothing/suit/toggle/rp_jacket/red
	name = "Red Jacket"
	desc = "Красная куртка с пушистым воротником."
	icon_state = "jacket_red"
	item_state = "jacket_red"

/obj/item/clothing/suit/toggle/rp_jacket/purple
	name = "Purple Jacket"
	desc = "Фиолетовая куртка с пушистым воротником."
	icon_state = "jacket_purple"
	item_state = "jacket_purple"

/obj/item/clothing/suit/toggle/rp_jacket/white
	name = "White Jacket"
	desc = "Белая куртка с пушистым воротником."
	icon_state = "jacket_white"
	item_state = "jacket_white"

/obj/item/clothing/suit/baroness
	name = "Baroness Dress"
	desc = "Это платье окрашено в красный цвет из-за кровавой истории его предыдущего владельца."
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi' // BLUEMOON EDIT Обновлены спрайты
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi' // BLUEMOON EDIT Обновлены спрайты
	icon_state = "baroness"
	item_state = "baroness"
	body_parts_covered = CHEST|GROIN|LEGS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	flags_inv = HIDESHOES|HIDEUNDERWEAR
	//BLUEMOON ADD Рескин с рукавами
	unique_reskin = list(
		"Sleeves" = list(
			RESKIN_ICON_STATE = "baroness_sleeves",
			RESKIN_ITEM_STATE = "baroness_sleeves"
		),
		"Sleeves clear" = list(
			RESKIN_ICON_STATE = "baroness_sleeves_clear",
			RESKIN_ITEM_STATE = "baroness_sleeves_clear"
		)
	)
	//BLUEMOON ADD END

/obj/item/clothing/suit/baroness/ladyballat
	name = "Green Ball Dress"
	desc = "Это платье похоже на то, которое могла бы носить тётя, с которой вы давно не общаетесь."
	icon_state = "ladyballat"
	item_state = "ladyballat"
	//BLUEMOON ADD Рескин с рукавами
	unique_reskin = list(
		"Sleeves" = list(
			RESKIN_ICON_STATE = "ladyballat_sleeves",
			RESKIN_ITEM_STATE = "ladyballat_sleeves"
		),
		"Sleeves clear" = list(
			RESKIN_ICON_STATE = "ladyballat_sleeves_clear",
			RESKIN_ITEM_STATE = "ladyballat_sleeves_clear"
		)
	)
	//BLUEMOON ADD END

/obj/item/clothing/suit/flatwoods
	name = "Flatwoods Dress"
	desc = "Несмотря на довольно простой и уютный вид, это платье, похоже, сшито для кого-то ростом не менее 10 футов."
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'
	icon_state = "flatwoods"
	item_state = "flatwoods"
	body_parts_covered = CHEST|GROIN|LEGS|FEET
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	flags_inv = HIDESHOES|HIDEUNDERWEAR

/obj/item/clothing/suit/jacket/runner
	name = "Runner Jacket"
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'
	item_state = null

/obj/item/clothing/suit/jacket/runner/engi
	name = "Engineer Runner Jacket"
	icon_state = "runner_engi"

/obj/item/clothing/suit/jacket/runner/syndicate
	name = "Syndicate Runner Jacket"
	icon_state = "runner_syndi"

/obj/item/clothing/suit/jacket/runner/winter
	name = "Winter Runner Jacket"
	icon_state = "runner_winter"

/*
 * Posshim's Corpus atire
 */
/obj/item/clothing/suit/hooded/corpus
	name = "Standard Voidsuit"
	desc = "Стандартный космический костюм во имя Грофита!"
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'
	icon_state = "corpus"
	item_state = "armor"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS|FEET|HANDS
	hoodtype = /obj/item/clothing/head/hooded/corpus
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT //"Hide shoes" but digi shoes don't get hidden, too bad!
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	mutantrace_variation = NONE //There is no need for a digi variant, it's a costume
	brc_mitigation_bonus = 0  // BLUEMOON ADD

/obj/item/clothing/suit/hooded/corpus/equipped(mob/user, slot)  // BLUEMOON ADD
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/hooded/corpus/dropped(mob/user)  // BLUEMOON ADD
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE

/obj/item/clothing/suit/hooded/corpus/s //sec
	name = "Enforcer Voidsuit"
	desc = "Бронированный космический костюм класса люкс. Пусть средний класс купается в лучах вашего Грофита!"
	icon_state = "corpuss"
	armor_type = /datum/armor/s
	brc_mitigation_bonus = BRC_MITIGATION_10  // BLUEMOON ADD
	hoodtype = /obj/item/clothing/head/hooded/corpus/s //Enjoy this nice red outfit Nanotrasen! There is NO NEED for a pink one! xoxo -VivI Fanteriso

/obj/item/clothing/suit/hooded/corpus/s/Initialize(mapload)
	. = ..()
	allowed = GLOB.security_wintercoat_allowed

/obj/item/clothing/suit/hooded/corpus/c //command
	name = "Commander Voidsuit"
	desc = "Одежда сотрудника исправительного учреждения премиум-класса. Смажьте шестерёнки производства."
	icon_state = "corpusc"
	hoodtype = /obj/item/clothing/head/hooded/corpus/c

/obj/item/clothing/head/hooded/corpus
	name = "Voidsuit helmet"
	desc = "оцинкованный усиленный шлем для защиты от непогоды"
	icon = 'modular_splurt/icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/head.dmi'
	icon_state = "corpus"
	body_parts_covered = HEAD
	flags_inv = HIDEHAIR|HIDEEARS|HIDEFACIALHAIR|HIDEFACE|HIDEMASK|HIDESNOUT|HIDENECK //hide your ugly face with this one simple trick!
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT

/obj/item/clothing/head/hooded/corpus/s //sec
	icon_state = "corpuss"

/obj/item/clothing/head/hooded/corpus/c //command
	icon_state = "corpusc"

/obj/item/clothing/suit/maid
	name = "Formal maid uniform"
	desc = "Уютная униформа горничной для ведения домашнего хозяйства."
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'
	icon_state = "maiddress"
	item_state = "maiddress"
	body_parts_covered = CHEST|GROIN|LEGS|FEET
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	flags_inv = HIDESHOES|HIDEUNDERWEAR

/obj/item/clothing/suit/hooded/pyramidhead
	name = "Pyramid Head apron"
	desc = "Вероятно, это было украдено с кухни и превращено в чей-то косплей-проект."
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'
	icon_state = "pyramidhead"
	item_state = "apron"
	hoodtype = /obj/item/clothing/head/hooded/pyramidhead
	body_parts_covered = CHEST|GROIN|LEGS
	mutantrace_variation = NONE
	no_t = TRUE

/obj/item/clothing/head/hooded/pyramidhead
	name = "Pyramid Head"
	desc = "Похоже, кто-то украл несколько облицовочных плиток и оставил их некоторое время ржаветь."
	icon = 'modular_splurt/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/head.dmi'
	icon_state = "pyramidhead"
	item_state = "pyramidhead"
	flags_inv = HIDEHAIR|HIDEEARS|HIDEFACIALHAIR|HIDEFACE|HIDEMASK|HIDESNOUT|HIDENECK

// GWTB-inspired stuff wooo
/obj/item/clothing/suit/goner
	name = "trencher coat"
	desc = "Типичный плащ скучных войн. У этого фиолетовые корпоративные знаки отличия."
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/suit_digi.dmi'
	icon_state = "goner_suit"
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	cold_protection = CHEST|GROIN|LEGS|ARMS
	heat_protection = CHEST|GROIN|LEGS|ARMS
	armor_type = /datum/armor/suit_goner // Det's armor value + 5 BOMB&BIO&RAD&FIRE

/obj/item/clothing/suit/goner/Initialize(mapload)
	. = ..()
	allowed = GLOB.detective_vest_allowed + typecacheof(/obj/item/toy) // As per suggestion 1913 (06/07/2022). Now able to hold toys!

/obj/item/clothing/suit/goner/fake
	name = "trencher coat replica"
	desc = "90% копия пальто типа No Man's Land."
	armor_type = /datum/armor/none

/obj/item/clothing/suit/goner/fake/poly
	name = "polychromic trencher coat"
	desc = "Обычный плащ тускло-оливкового цвета с полихромными вставками."
	var/list/poly_colors = list("#E6E6E6", "#D6D6D6", "#D6D6D6")

/obj/item/clothing/suit/goner/fake/poly/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 3)

/obj/item/clothing/suit/goner/fake/poly/classic
	name = "classic trencher coat"
	icon_state = "goner_suit_classic"
	desc = "Обычное серое пальто с полихромными вставками."

/obj/item/clothing/suit/goner/red
	name = "red trencher coat"
	desc = "Тренч скучных войн. У этого есть красные знаки различия."
	icon_state = "goner_suit_r"

/obj/item/clothing/suit/goner/green
	name = "green trencher coat"
	desc = "Тренч скучных войн. У этого есть зеленые знаки различия."
	icon_state = "goner_suit_g"

/obj/item/clothing/suit/goner/blue
	name = "blue trencher coat"
	desc = "Тренч скучных войн. У этого есть синие знаки различия."
	icon_state = "goner_suit_b"

/obj/item/clothing/suit/goner/yellow
	name = "yellow trencher coat"
	desc = "Тренч скучных войн. У этого есть желтые знаки различия."
	icon_state = "goner_suit_y"

/obj/item/clothing/suit/hooded/corpus/jp //It's him! John Prodman!
	name = "Strange Voidsuit"
	desc = "Необычный космический костюм, который выглядит до странности знакомым. На нём по трафарету нанесено имя «Джон». Модуль щита тоже цел!"
	icon_state = "corpus_jp"
	armor_type = /datum/armor/jp
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	hoodtype = /obj/item/clothing/head/hooded/corpus/jp

/obj/item/clothing/head/hooded/corpus/jp //sec
	icon_state = "corpus_jp"

/obj/item/clothing/suit/invisijacket
	name = "invisifiber jacket"
	desc = "Куртка из прозрачных волокон, часто используется с комплектами усиления."
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'
	// No overlay, because they're invisible!
	icon_state = "jacket_transparent"
	// I feel REALLY bad about doing this, but the default overlay is not transparent (null does not work either).
	item_state = "jacket_transparent"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	// Куртка невидима, поэтому не должна считаться закрывающей тело даже после усиления бронепластинами.
	transparent = TRUE
