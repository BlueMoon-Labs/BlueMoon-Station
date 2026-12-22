
/obj/item/clothing/under/suit/white_on_white
	name = "white suit"
	desc = "Белый костюм, подойдет отличному хозяину."
	icon_state = "scratch"
	item_state = "scratch"
	can_adjust = FALSE

/obj/item/clothing/under/suit/white_on_white/skirt
	name = "white suitskirt"
	desc = "Белая костюмная юбка подойдет отличной хозяйке."
	icon_state = "white_suit_skirt"
	item_state = "scratch"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/suit/sl
	desc = "Это очень амивовидный костюм."
	name = "amish suit"
	icon_state = "sl_suit"
	can_adjust = FALSE

/obj/item/clothing/under/suit/waiter
	name = "waiter's outfit"
	desc = "Это очень нарядная униформа со специальным карманом для чаевых."
	icon_state = "waiter"
	item_state = "waiter"
	can_adjust = FALSE

/obj/item/clothing/under/suit/black
	name = "black suit"
	desc = "Черный костюм и красный галстук. Очень формально."
	icon_state = "black_suit"
	item_state = "bl_suit"
	can_adjust = FALSE

/obj/item/clothing/under/suit/black_really
	name = "executive suit"
	desc = "Формальный черный костюм и красный галстук, предназначенный для лучших представителей радиостанции."
	icon_state = "really_black_suit"
	item_state = "bl_suit"

/obj/item/clothing/under/suit/black/skirt
	name = "executive suit"
	desc = "Официальный брючный костюм для женщин, предназначенный для лучших представителей радиостанции."
	icon_state = "black_suit_fem"
	item_state = "black_suit_fem"
	body_parts_covered = CHEST|GROIN|ARMS

/obj/item/clothing/under/suit/green
	name = "green suit"
	desc = "Зеленый костюм и желтый галстук. Баллер."
	icon_state = "green_suit"
	item_state = "dg_suit"
	can_adjust = FALSE

/obj/item/clothing/under/suit/red
	name = "red suit"
	desc = "Красный костюм и синий галстук. Несколько формально."
	icon_state = "red_suit"
	item_state = "r_suit"

/obj/item/clothing/under/suit/charcoal
	name = "charcoal suit"
	desc = "Темно-серый костюм и красный галстук. Очень профессионально."
	icon_state = "charcoal_suit"
	item_state = "charcoal_suit"

/obj/item/clothing/under/suit/navy
	name = "navy suit"
	desc = "Темно-синий костюм и красный галстук, предназначенные для лучших на станции."
	icon_state = "navy_suit"
	item_state = "navy_suit"

/obj/item/clothing/under/suit/burgundy
	name = "burgundy suit"
	desc = "Бордовый костюм и черный галстук. Несколько формально."
	icon_state = "burgundy_suit"
	item_state = "burgundy_suit"

/obj/item/clothing/under/suit/checkered
	name = "checkered suit"
	desc = "У вас очень красивый костюм. Жалко, если с ним что-нибудь случится, а?"
	icon_state = "checkered_suit"
	item_state = "checkered_suit"

/obj/item/clothing/under/suit/tan
	name = "tan suit"
	desc = "Светло-коричневый костюм с желтым галстуком. Умный, но случайный."
	icon_state = "tan_suit"
	item_state = "tan_suit"

/obj/item/clothing/under/suit/charismatic_suit
	name = "charismatic suit"
	desc = "Удача сопутствует неудачникам, детка."
	icon_state = "charismatic_suit"
	item_state = "charismatic_suit"

/obj/item/clothing/under/suit/white
	name = "white suit"
	desc = "Белый костюм и пиджак с синей рубашкой. Хочешь сыграть грубо? ХОРОШО!"
	icon_state = "white_suit"
	item_state = "white_suit"

/obj/item/clothing/under/suit/telegram
	name = "telegram suit"
	desc = "Яркий и красный, его трудно не заметить. В основном предупреждают сотрудники отеля или поют телеграммы."
	icon_state = "telegram"
	item_state = "telegram"
	body_parts_covered = CHEST|GROIN
	can_adjust = FALSE


/obj/item/clothing/under/suit/beige
	name = "beige suit"
	desc = "Превосходный светлый костюм, эксперты в этой области подчеркивают, что его не следует путать с некачественным коричневым костюмом."
	icon_state = "beige_suit"
	item_state = "beige_suit"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/suit/henchmen
	name = "henchmen jumpsuit"
	desc = "Очень яркий комбинезон для настоящего Хенчмена. Правила гильдии, как вы понимаете."
	icon = 'icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'icons/mob/clothing/uniform.dmi'
	icon_state = "henchmen"
	item_state = "henchmen"
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS|HANDS|HEAD
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEEARS|HIDEEYES|HIDEHAIR|HIDETAUR|HIDETAIL
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/uniform_digi.dmi'

/obj/item/clothing/under/suit/polychromic	//enables all three overlays to reduce copypasta and defines basic stuff
	name = "polychromic suit"
	desc = "Для тех случаев, когда вы хотите продемонстрировать свои ужасные навыки координации цветов."
	icon_state = "polysuit"
	item_state = "sl_suit"
	can_adjust = FALSE
	mutantrace_variation = NONE

/obj/item/clothing/under/suit/polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFFFFF", "#FFFFFF", "#808080"), 3)

/obj/item/clothing/under/suit/turtle
	desc = "спорно стильная водолазка."
	can_adjust = FALSE

/obj/item/clothing/under/suit/turtle/teal
	name = "green turtleneck"
	icon_state = "centcom_t"
	item_state = "centcom_t"
	can_adjust = FALSE

/obj/item/clothing/under/suit/turtle/grey
	name = "grey turtleneck"
	icon_state = "greyturtle"
	item_state = "greyturtle"
	can_adjust = FALSE

/obj/item/clothing/under/suit/turtle/purple
	name = "purple turtleneck"
	icon_state = "rdturtle"
	item_state = "rdturtle"
	can_adjust = TRUE

/obj/item/clothing/under/suit/turtle/orange
	name = "yellow turtleneck"
	icon_state = "turtleneck_cargo"
	item_state = "turtleneck_cargo"
	can_adjust = TRUE

/obj/item/clothing/under/suit/turtle/blue
	name = "blue turtleneck"
	icon_state = "cmoturtle"
	item_state = "cmoturtle"
	can_adjust = TRUE
