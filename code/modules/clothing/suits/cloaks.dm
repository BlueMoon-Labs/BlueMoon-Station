//Cloaks. No, not THAT kind of cloak.

/obj/item/clothing/neck/cloak
	name = "brown cloak"
	desc = "Это накидка, которую можно носить на шее."
	icon = 'icons/obj/clothing/cloaks.dmi'
	icon_state = "qmcloak"
	item_state = "qmcloak"
	w_class = WEIGHT_CLASS_SMALL
	body_parts_covered = CHEST|LEGS|ARMS

/obj/item/clothing/head/cloakhood
	name = "cloak hood"
	icon = 'icons/obj/clothing/hats.dmi'
	icon_state = "golhood"
	desc = "Капюшон для плаща."
	body_parts_covered = HEAD
	flags_inv = HIDEHAIR|HIDEEARS

/obj/item/clothing/neck/cloak/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] is strangling себя with [src]! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	return(OXYLOSS)

/obj/item/clothing/neck/cloak/hos
	name = "head of security's cloak"
	desc = "Носит Секуристан, управляющий станцией железной рукой."
	icon_state = "hoscloak"

/obj/item/clothing/neck/cloak/security
	name = "security officer's cloak"
	desc = "Носят сотрудники службы безопасности."
	icon_state = "seccloak"

/obj/item/clothing/neck/cloak/qm
	name = "quartermaster's cloak"
	desc = "Носит Каргония, снабжающая станцию необходимыми инструментами для выживания."

/obj/item/clothing/neck/cloak/cmo
	name = "chief medical officer's cloak"
	desc = "Его носят представители Медитопии — доблестные мужчины и женщины, сдерживающие болезни."
	icon_state = "cmocloak"
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/neck/cloak/ce
	name = "Chief Engineer's Cloak"
	desc = "Его носят представители Инжитопии, повелевающие безграничной энергией."
	icon_state = "cecloak"
	unique_reskin = list(
		"Basic White" = list(
			RESKIN_ICON_STATE = "cecloak",
			RESKIN_ITEM_STATE = "cecloak"
		),
		"Not Basic Green" = list(
			RESKIN_ICON_STATE = "cecloak_green",
			RESKIN_ITEM_STATE = "cecloak_green"
		),
	)
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/neck/cloak/rd
	name = "research director's cloak"
	desc = "Его носят представители Сциенции — чудотворцы и исследователи Вселенной."
	icon_state = "rdcloak"
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/neck/cloak/cap
	name = "captain's cloak"
	desc = "Носит командир космической станции 13."
	icon_state = "capcloak"
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/neck/cloak/cap/Initialize(mapload)
	. = ..()
	desc = "Носит верховный лидер [station_name()]."

/obj/item/clothing/neck/cloak/nanotrasen_representative
	name = "NanoTrasen Representative's cloak"
	desc = "Его носит представитель НаноТрейзен. Из-под плаща доносится тихий шёпот доносов."
	icon_state = "ntrcloak"
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/neck/cloak/blueshield
	name = "Blueshield's cloak"
	desc = "Его носит офицер «Синего щита», верно защищающий тех, кого ему поручено охранять."
	icon_state = "blueshieldcloak"
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/neck/cloak/healer
	name = "healer's cloak"
	desc = "Его носят лучшие и опытнейшие целители, хранители гипоспреев, таблеток и аптечек."
	icon_state = "healercloak"

/obj/item/clothing/neck/cloak/bishop
	name = "bishop's cloak"
	desc = "Станьте космическим папой."
	icon_state = "bishopcloak"
	item_state = "bishopcloak"
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/neck/cloak/bishopblack
	name = "black bishop cloak"
	desc = "Станьте космическим папой."
	icon_state = "blackbishopcloak"
	item_state = "blackbishopcloak"
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/neck/cloak/syndiecap
	name = "Syndicate Officer's Cloak"
	desc = "Плащ, внушающий страх сотрудникам НаноТрейзен, который носит величайший офицер Синдиката."
	icon_state = "syndcapt"
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/neck/cloak/sencloak
	name = "Senior Commander's Trenchcloak"
	desc = "Темный плащ изготовлен на заказ для старших офицеров. Состоит из очень прочной кожи и бронеткани. На внутренней стороне воротника имеется бирка с надписью «V»."
	icon_state = "sencloak"
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/neck/cloak/syndieadm
	name = "Syndicate Admiral's Cloak"
	desc = "Тёмно-красный плащ, который носят лишь величайшие представители Синдиката. Если вы его видите, любоваться им вам, скорее всего, осталось недолго."
	icon_state = "syndadmiral"
	item_state = "syndadmiral"
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/neck/cloak/hop
	name = "head of personnel's cloak"
	desc = "Его носит глава персонала. От плаща слегка пахнет бюрократией."
	icon_state = "hopcloak"

/obj/item/clothing/suit/hooded/cloak/goliath
	name = "goliath cloak"
	icon_state = "goliath_cloak"
	desc = "Прочная практичная накидка из различных материалов, добытых из чудовищ. Очень ценится изгнанниками и отшельниками."
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/pickaxe, /obj/item/spear, /obj/item/spear/bonespear, /obj/item/organ/regenerative_core/legion, /obj/item/kitchen/knife/combat/bone, /obj/item/kitchen/knife/combat/survival)
	armor_type = /datum/armor/goliath //a fair alternative to bone armor, requiring alternative materials and gaining a suit slot
	hoodtype = /obj/item/clothing/head/hooded/cloakhood/goliath
	body_parts_covered = CHEST|ARMS|GROIN|LEGS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_SNEK_TAURIC //bluemoon add

/obj/item/clothing/head/hooded/cloakhood/goliath
	name = "goliath cloak hood"
	icon_state = "golhood"
	desc = "Защитный и скрывающий капюшон."
	armor_type = /datum/armor/goliath
	flags_inv = HIDEEARS|HIDEEYES|HIDEHAIR|HIDEFACIALHAIR

/obj/item/clothing/suit/hooded/cloak/drake
	name = "drake armour"
	icon_state = "dragon"
	tail_state = "syndicate-winter"
	desc = "Доспехи, сделанные из останков пепельного дракона."
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/resonator, /obj/item/mining_scanner, /obj/item/t_scanner/adv_mining_scanner, /obj/item/gun/energy/kinetic_accelerator, /obj/item/pickaxe, /obj/item/spear, /obj/item/gun/ballistic/bow)
	armor_type = /datum/armor/drake
	hoodtype = /obj/item/clothing/head/hooded/cloakhood/drake
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF | GOLIATH_RESISTANCE
	flags_inv = HIDETAUR|HIDETAIL
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_SNEK_TAURIC|STYLE_PAW_TAURIC //bluemoon add

/obj/item/clothing/head/hooded/cloakhood/drake
	name = "drake helm"
	icon_state = "dragon"
	desc = "Череп дракона."
	armor_type = /datum/armor/drake
	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF | GOLIATH_RESISTANCE

/obj/item/clothing/neck/cloak/polychromic
	name = "polychromic cloak"
	desc = "Для тех случаев, когда хочется показать своё ужасное умение сочетать цвета."
	icon_state = "polyce"
	item_state = "qmcloak"
	var/list/poly_colors = list("#FFFFFF", "#FFFFFF", "#808080")

/obj/item/clothing/neck/cloak/polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 3)

/obj/item/clothing/neck/cloak/cancloak/polychromic
	name = "canvas cloak"
	desc = "Прочный плащ из парусины."
	icon_state = "cancloak"
	item_state = "cloak"
	var/list/poly_colors = list("#585858", "#373737", "#BEBEBE")

/obj/item/clothing/neck/cloak/cancloak/polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 3)

/obj/item/clothing/neck/cloak/alt
	name = "cloak"
	desc = "Порванный белый плащ. Это напоминает вам место недалеко отсюда."
	icon_state = "cloak"
	item_state = "cloak"

/obj/item/clothing/neck/cloak/alt/polychromic
	name = "polychromic cloak"
	desc = "Рваный плащ. Это напоминает вам место недалеко отсюда."
	icon_state = "cloak"
	item_state = "cloak"
	var/list/poly_colors = list("#FFFFFF", "#676767", "#4C4C4C")

/obj/item/clothing/neck/cloak/alt/polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 3)

/obj/item/clothing/neck/cloak/ninjascarf
	name = "Ninja Scarf"
	desc = "Незаметный темный шарф."
	icon_state = "ninja_scarf_classic"
	item_state = "cloak"
	strip_delay = 12
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/neck/cloak/ninjascarf_new
	name = "Newn Ninja Scarf"
	desc = "Незаметный, более модный темный шарф."
	icon_state = "ninja_scarf_new"
	item_state = "cloak"
	strip_delay = 12
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/neck/cloak/regal_cap
	name = "Regal Captain Cloak"
	desc = "Роскошная шаль для знати, изготовленная из высококачественных материалов."
	icon_state = "royalcapcloak"

/obj/item/clothing/neck/cloak/regal_hos
	name = "Regal HOS Cloak"
	desc = "Роскошная шаль для знати, изготовленная из высококачественных материалов."
	icon_state = "royalhoscloak"

/obj/item/clothing/neck/cloak/regal_rd
	name = "Regal RD Cloak"
	desc = "Роскошная шаль для знати, изготовленная из высококачественных материалов."
	icon_state = "royalrdcloak"

/obj/item/clothing/neck/cloak/ranger_poncho
	name = "Polychromatic Ranger Poncho"
	desc = "Цельтесь в сердце, Рамон."
	icon_state = "ranger_poncho"
	item_state = "ranger_poncho"

/obj/item/clothing/neck/cloak/ranger_poncho/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#877251"), 1)

/obj/item/clothing/neck/cloak/ranger_cape
	name = "Polychromatic Ranger Cape"
	desc = "Цельтесь в сердце, Рамон."
	icon_state = "ranger_cape"
	item_state = "ranger_cape"

/obj/item/clothing/neck/cloak/ranger_cape/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#543C2F"), 1)
