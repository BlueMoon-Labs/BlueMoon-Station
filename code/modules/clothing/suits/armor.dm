/obj/item/clothing/suit/armor
	allowed = null
	cold_protection = CHEST|GROIN|ARMS
	body_parts_covered = CHEST|GROIN|ARMS
	heat_protection = CHEST|GROIN|ARMS
	min_cold_protection_temperature = ARMOR_MIN_TEMP_PROTECT
	max_heat_protection_temperature = ARMOR_MAX_TEMP_PROTECT
	strip_delay = 60
	equip_delay_other = 40
	max_integrity = 250
	resistance_flags = NONE
	tail_state = "none"
	armor_type = /datum/armor/security_and_syndicate_basic
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	brc_mitigation_bonus = BRC_MITIGATION_10  // BLUEMOON ADD - BRC бонус брони

/obj/item/clothing/suit/armor/equipped(mob/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/armor/dropped(mob/user)
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE
// BLUEMOON ADD END

/obj/item/clothing/suit/armor/Initialize(mapload)
	. = ..()
	if(!allowed)
		allowed = GLOB.security_vest_allowed

/obj/item/clothing/suit/armor/secjacket
	name = "Black Security Jacket"
	desc = "Прочная черная куртка из усиленной ткани. Имеет знак корпоративной безопасности NT."
	icon_state = "secjacket"
	item_state = "hos"
	togglename = "пуговицы"
	body_parts_covered = CHEST|GROIN|ARMS
	cold_protection = CHEST|GROIN|ARMS
	heat_protection = CHEST|GROIN|ARMS
	armor_type = /datum/armor/secjacket_and_vest_dragoncora
	brc_mitigation_bonus = 10  // BLUEMOON ADD

/obj/item/clothing/suit/armor/secjacket
	name = "security officer's jacket"
	desc = "Эта куртка предназначена для тех особых случаев, когда сотруднику службы безопасности не обязательно носить броню."
	icon_state = "officerbluejacket"
	item_state = "officerbluejacket"
	body_parts_covered = CHEST|ARMS

/obj/item/clothing/suit/armor/vest
	name = "armor vest"
	desc = "Тонкий бронежилет I типа, обеспечивающий достойную защиту от большинства типов повреждений."
	icon_state = "armoralt"
	item_state = "armoralt"
	blood_overlay_type = "armor"
	clothing_flags = THICKMATERIAL
	dog_fashion = /datum/dog_fashion/back
	brc_mitigation_bonus = 10  // BLUEMOON ADD - стандартная броня СБ лучше держит свой калибр

/obj/item/clothing/suit/armor/vest/alt
	desc = "Бронежилет I типа, обеспечивающий достойную защиту от большинства типов повреждений."
	icon_state = "armor"
	item_state = "armor"
	unique_reskin = list(
		"Basic" = list(
			RESKIN_ICON_STATE = "armor",
			RESKIN_ITEM_STATE = "armor"
		),
		"Old" = list(
			RESKIN_ICON_STATE = "armorold",
			RESKIN_ITEM_STATE = "armorold"
		),
		"Alternative" = list(
			RESKIN_ICON_STATE = "armoralt",
			RESKIN_ITEM_STATE = "armoralt"
		),
		"Bloody" = list(
			RESKIN_ICON_STATE = "bloody_armor",
			RESKIN_ITEM_STATE = "bloody_armor"
		),
	)

/obj/item/clothing/suit/armor/vest/old
	name = "degrading armor vest"
	desc = "Бронежилет Тип 1 старшего поколения. Из-за износа с течением времени жилет становится гораздо менее маневренным для перемещения."
	icon_state = "armor"
	item_state = "armor"
	slowdown = 1

/obj/item/clothing/suit/armor/vest/blueshirt
	name = "large armor vest"
	desc = "Большой, но удобный доспех, защищающий вас от некоторых угроз."
	icon_state = "blueshift"
	item_state = "blueshift"
	custom_premium_price = PRICE_ABOVE_EXPENSIVE

/obj/item/clothing/suit/armor/hos
	name = "armored greatcoat"
	desc = "Шинель, усиленная специальным сплавом для дополнительной защиты и стиля для тех, кто обладает властным внешним видом."
	icon_state = "hos"
	item_state = "greatcoat"
	tail_state = "none"
	body_parts_covered = CHEST|GROIN|ARMS|LEGS
	armor_type = /datum/armor/hos_coats
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	cold_protection = CHEST|GROIN|LEGS|ARMS
	heat_protection = CHEST|GROIN|LEGS|ARMS
	clothing_flags = THICKMATERIAL
	strip_delay = 80

/obj/item/clothing/suit/armor/hos/navyblue
	name = "head of security's jacket"
	desc = "Этот предмет одежды был специально создан для утверждения высшей власти."
	icon_state = "hosbluejacket"
	item_state = "hosbluejacket"
	body_parts_covered = CHEST|ARMS
	cold_protection = CHEST|ARMS
	heat_protection = CHEST|ARMS

/obj/item/clothing/suit/armor/hos/trenchcoat
	name = "armored trenchcoat"
	desc = "Тренч, усиленный специальным легким кевларом. Воплощение тактической гражданской одежды."
	icon_state = "hostrench"
	item_state = "hostrench"
	flags_inv = 0
	strip_delay = 80
	unique_reskin = list(
		"Coat" = list("icon_state" = "hostrench"),
		"Cloak" = list("icon_state" = "trenchcloak")
	)

/obj/item/clothing/suit/armor/hos/platecarrier
	name = "plate carrier"
	desc = "Бронежилет с прикрепленными карманами для хранения и сортировки снаряжения или боеприпасов."
	icon_state = "platecarrier"
	item_state = "platecarrier"
	body_parts_covered = CHEST|GROIN|ARMS
	cold_protection = CHEST|ARMS
	heat_protection = CHEST|ARMS
	strip_delay = 80
	armor_type = /datum/armor/platecarrier
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	unique_reskin = list(
		"Black" = list("icon_state" = "platecarrier"),
		"Blue" = list("icon_state" = "pcarrier_blue"),
		"Navy" = list("icon_state" = "pcarrier_navy"),
		"Green" = list("icon_state" = "pcarrier_green"),
		"Tan" = list("icon_state" = "pcarrier_tan"),
		"Flektarn" = list("icon_state" = "pcarrier_flektarn"),
		"Harness" = list("icon_state" = "pcarrier_harness"),
		"Harness White" = list("icon_state" = "pcarrier_harness_w")
	)

/obj/item/clothing/suit/armor/hos/platecarrier/ComponentInitialize()
	. = ..()
	var/datum/component/storage/concrete/storage = AddComponent(/datum/component/storage/concrete)
	storage.max_items = 5

/obj/item/clothing/suit/armor/hos/platecarrier/makeshift
	name = "makeshift plate carrier"
	desc = "Боевое снаряжение, сшитое вручную из бронежилетов и ремней безопасности. Меняет некоторую защиту на полезность."
	body_parts_covered = CHEST|GROIN|ARMS
	armor_type = /datum/armor/security_and_syndicate_basic
	brc_mitigation_bonus = 10  // BLUEMOON ADD
	strip_delay = 60

/obj/item/clothing/suit/armor/vest/warden
	name = "Warden's Jacket"
	desc = "Темно-синий бронежилет с синими обозначениями на плечах и надписью «/Warden/», вышитой на одном из нагрудных карманов."
	icon_state = "warden_alt"
	item_state = "armor"
	body_parts_covered = CHEST|GROIN|ARMS
	cold_protection = CHEST|GROIN|ARMS|HANDS
	heat_protection = CHEST|GROIN|ARMS|HANDS
	strip_delay = 70
	resistance_flags = FLAMMABLE
	dog_fashion = null
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/suit/armor/vest/warden/alt
	name = "warden's armored jacket"
	desc = "Красная куртка с серебряными значками и бронежилетом, закрепленным сверху."
	icon_state = "warden_jacket"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	unique_reskin = list(
		"Jacket" = list("icon_state" = "warden_jacket"),
		"Vest" = list("icon_state" = "warden_jacket_newtg"),
		"Syndie Warden Jacket" = list("icon_state" = "warden_syndie")
	)

/obj/item/clothing/suit/armor/vest/warden/navyblue
	name = "warden's jacket"
	desc = "Идеально подходит для начальника тюрьмы, который хочет произвести впечатление стиля на тех, кто посещает гауптвахту."
	icon_state = "wardenbluejacket"
	item_state = "wardenbluejacket"
	body_parts_covered = CHEST|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/armor/vest/warden/syndicate
	name = "Master at Arms' Vest"
	desc = "Потрясающе. Угрожающий. Идеально подходит для человека, над которым издеваются за то, что он покинул гауптвахту."
	icon_state = "warden_syndie"

/obj/item/clothing/suit/armor/vest/leather
	name = "security overcoat"
	desc = "Легкобронированная кожаная шинель, предназначенная для повседневной одежды высокопоставленных офицеров. Имеет герб НаноТрейзен Секьюрити."
	icon_state = "leathercoat-sec"
	item_state = "hostrench"
	body_parts_covered = CHEST|GROIN|ARMS|LEGS
	cold_protection = CHEST|GROIN|LEGS|ARMS
	heat_protection = CHEST|GROIN|LEGS|ARMS
	dog_fashion = null

/obj/item/clothing/suit/armor/vest/capcarapace
	name = "captain's carapace"
	desc = "Огнеупорный бронированный нагрудник, усиленный керамическими пластинами и пластальными наплечниками, обеспечивающими дополнительную защиту, сохраняя при этом максимальную мобильность и гибкость. Выдается только лучшим на станции, хотя соски раздражает."
	icon_state = "capcarapace"
	item_state = "armor"
	body_parts_covered = CHEST|GROIN
	armor_type = /datum/armor/command
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	dog_fashion = null
	resistance_flags = FIRE_PROOF

/obj/item/clothing/suit/armor/vest/capcarapace/centcom
	name = "CentCom Officer Vest"
	desc = "Зловещий жилет из усовершенствованной брони, надеваемый поверх зелено-черной огнестойкой куртки. Золотой воротник и плечи означают, что он принадлежит высокопоставленному офицеру."
	icon_state = "centcom_vest"

/obj/item/clothing/suit/toggle/captains_parade
	name = "captain's parade jacket"
	desc = "Для тех случаев, когда бронежилет недостаточно моден."
	icon_state = "capformal"
	item_state = "capspacesuit"
	body_parts_covered = CHEST|GROIN|ARMS
	armor_type = /datum/armor/command
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	togglename = "пуговицы"

/obj/item/clothing/suit/toggle/captains_parade/equipped(mob/user, slot)  // BLUEMOON ADD
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus

/obj/item/clothing/suit/toggle/captains_parade/dropped(mob/user)  // BLUEMOON ADD
	. = ..()
	if(brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)

/obj/item/clothing/suit/toggle/captains_parade/Initialize(mapload)
	. = ..()
	allowed = GLOB.security_wintercoat_allowed

/obj/item/clothing/suit/toggle/captains_parade/centcom_formal
	name = "\improper CentCom formal coat"
	desc = "Стильное пальто, подаренное командирам ЦентКома. Идеально подходит для стильной отправки ERT на самоубийственные миссии!"
	icon_state = "centcom_formal"
	item_state = "centcom"

/obj/item/clothing/suit/toggle/captains_parade/hos_formal
	name = "\improper Head of Security's Parade Jacket"
	desc = "Для тех случаев, когда бронежилет недостаточно моден."
	icon_state = "hosformal"
	item_state = "hostrench"

/obj/item/clothing/suit/armor/riot
	name = "riot suit"
	desc = "Полугибкий бронежилет из поликарбоната с толстой подкладкой для защиты от атак в ближнем бою. Помогает владельцу противостоять толчкам в тесном пространстве."
	icon_state = "riot"
	item_state = "riot"
	tail_state = "inq"
	flags_inv = HIDETAIL
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	cold_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	armor_type = /datum/armor/suit_riot
	brc_mitigation_bonus = 5  // BLUEMOON ADD
	blocks_shove_knockdown = TRUE
	mutantrace_variation = STYLE_DIGITIGRADE
	strip_delay = 80
	equip_delay_other = 60
	unique_reskin = list(
		"Basic" = list(
			RESKIN_ICON_STATE = "riot",
			RESKIN_ITEM_STATE = "riot"
		),
		"Without Any Mark" = list(
			RESKIN_ICON_STATE = "riot-wm",
			RESKIN_ITEM_STATE = "riot",
			tail_state = "hos"
		),
	)
	taur_types_icon_whitelist = alist(	"_canine" = list("Canine", "Feline", "Eevee", "Virgo - Synthetic Feline",\
																"Virgo - Synthetic Feline (Inverted)", "Virgo - Synthetic Wolf", "Virgo - Synthetic Wolf (Inverted)"),
									)

/obj/item/clothing/suit/armor/riot/wm
	icon_state = "riot-wm"
	tail_state = "hos"

/obj/item/clothing/suit/armor/bone
	name = "bone armor"
	desc = "Племенной доспех, изготовленный из костей животных."
	icon_state = "bonearmor"
	item_state = "bonearmor"
	tail_state = ""
	blood_overlay_type = "armor"
	armor_type = /datum/armor/bone
	brc_mitigation_bonus = 10  // BLUEMOON ADD
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS

/obj/item/clothing/suit/armor/bulletproof
	name = "bulletproof armor"
	desc = "Тяжелый бронежилет типа III, который в незначительной степени превосходно защищает владельца от традиционного метательного оружия и взрывчатых веществ."
	icon_state = "bulletproof"
	item_state = "armor"
	blood_overlay_type = "armor"
	tail_state = "inq"
	armor_type = /datum/armor/bulletproof
	brc_mitigation_bonus = 20  // BLUEMOON ADD
	flags_inv = HIDETAIL
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	cold_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	strip_delay = 70
	equip_delay_other = 50
	clothing_flags = THICKMATERIAL
	mutantrace_variation = STYLE_DIGITIGRADE
	unique_reskin = list(
		"Basic" = list(
			RESKIN_ICON_STATE = "bulletproof",
			RESKIN_ITEM_STATE = "armor"
		),
		"Without Any Mark" = list(
			RESKIN_ICON_STATE = "bulletproof-wm",
			RESKIN_ITEM_STATE = "armor",
			tail_state = "hos"
		),
	)
	taur_types_icon_whitelist = alist(	"_canine" = list("Canine", "Feline", "Eevee", "Virgo - Synthetic Feline",\
																"Virgo - Synthetic Feline (Inverted)", "Virgo - Synthetic Wolf", "Virgo - Synthetic Wolf (Inverted)"),
									)

/obj/item/clothing/suit/armor/bulletproof/wm
	icon_state = "bulletproof-wm"
	tail_state = "hos"

/obj/item/clothing/suit/armor/vest/det_suit
	name = "detective's armor vest"
	desc = "Бронежилет со значком детектива."
	icon_state = "detective-armor"
	resistance_flags = FLAMMABLE
	dog_fashion = null

/obj/item/clothing/suit/armor/vest/det_suit/Initialize(mapload)
	. = ..()
	allowed = GLOB.detective_vest_allowed

/obj/item/clothing/suit/armor/vest/infiltrator
	name = "insidious combat vest"
	desc = "Коварный боевой жилет, созданный с использованием нановолокон Syndicate и поглощающий большую часть кинетических ударов. Хотя не похоже, что это принесет слишком много пользы для энергетических воздействий."
	icon_state = "infiltrator"
	item_state = "infiltrator"
	armor_type = /datum/armor/suit_infiltrator
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	resistance_flags = FIRE_PROOF | ACID_PROOF
	strip_delay = 80

//All of the armor below is mostly unused

/obj/item/clothing/suit/armor/centcom
	name = "\improper CentCom armor"
	desc = "Костюм, защищающий от некоторых повреждений."
	icon_state = "centcom"
	item_state = "centcom"
	w_class = WEIGHT_CLASS_BULKY
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	allowed = list(/obj/item/gun/energy, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman)
	clothing_flags = THICKMATERIAL
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT
	cold_protection = CHEST | GROIN | LEGS | FEET | ARMS | HANDS
	min_cold_protection_temperature = SPACE_SUIT_MIN_TEMP_PROTECT
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = SPACE_SUIT_MAX_TEMP_PROTECT
	armor_type = /datum/armor/centcom
	brc_mitigation_bonus = 25  // BLUEMOON ADD

/obj/item/clothing/suit/armor/heavy
	name = "heavy armor"
	desc = "Тяжелобронированный костюм, защищающий от умеренных повреждений."
	icon_state = "heavy"
	item_state = "swat_suit"
	w_class = WEIGHT_CLASS_BULKY
	gas_transfer_coefficient = 0.9
	clothing_flags = THICKMATERIAL
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	slowdown = 3
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT
	armor_type = /datum/armor/heavy
	brc_mitigation_bonus = 25  // BLUEMOON ADD

/obj/item/clothing/suit/armor/tdome
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT|HIDETAUR|HIDETAIL
	clothing_flags = THICKMATERIAL
	cold_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	armor_type = /datum/armor/tdome
	brc_mitigation_bonus = 25  // BLUEMOON ADD

/obj/item/clothing/suit/armor/tdome/red
	name = "thunderdome suit"
	desc = "Красноватая броня."
	icon_state = "tdred"
	item_state = "tdred"
	tail_state = "syndicate-blood"

/obj/item/clothing/suit/armor/tdome/green
	name = "thunderdome suit"
	desc = "Пукишские доспехи."	//classy.
	icon_state = "tdgreen"
	item_state = "tdgreen"
	tail_state = "syndicate-elite"

/obj/item/clothing/suit/armor/riot/knight
	name = "plate armour"
	desc = "Классический комплект латных доспехов, очень эффективный для отражения атак ближнего боя."
	icon_state = "knight_green"
	item_state = "knight_green"
	tail_state = ""
	unique_reskin = null
	taur_types_icon_whitelist = alist()
	armor_type = /datum/armor/suit_riot
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	slowdown = 0.5
	flags_inv = HIDEGLOVES|HIDESHOES
	allowed = list(
		/obj/item/banner,
		/obj/item/claymore/shortsword,
		/obj/item/nullrod,
		/obj/item/spear,
		/obj/item/gun/ballistic/bow,
		/obj/item/gun/magic
	)

/obj/item/clothing/suit/armor/riot/knight/Initialize(mapload)
	allowed = GLOB.security_vest_allowed.Copy()
	for(var/type in typecacheof(list(/obj/item/claymore, /obj/item/nullrod/claymore)))
		allowed[type] = TRUE
	. = ..()

/obj/item/clothing/suit/armor/riot/knight/yellow
	icon_state = "knight_yellow"
	item_state = "knight_yellow"

/obj/item/clothing/suit/armor/riot/knight/blue
	icon_state = "knight_blue"
	item_state = "knight_blue"

/obj/item/clothing/suit/armor/riot/knight/red
	icon_state = "knight_red"
	item_state = "knight_red"

/obj/item/clothing/suit/armor/riot/knight/greyscale
	name = "knight armour"
	desc = "Классический доспех, который может быть изготовлен из самых разных материалов."
	icon_state = "knight_greyscale"
	item_state = "knight_greyscale"
	material_flags = MATERIAL_ADD_PREFIX | MATERIAL_COLOR | MATERIAL_AFFECT_STATISTICS //Can change color and add prefix

/obj/item/clothing/suit/armor/vest/knight/military
	name = "Fluted Plate Armor"
	desc = "Комплект богато украшенных латных доспехов, благородный как по внешнему виду, так и по защите. Такая великолепная кольчуга \
	традиционно предназначена для высших эшелонов знати; опытные рыцари, почитаемые короли и пузатые члены совета \
	, желающие выставить напоказ свое богатство перед немытыми массами."
	icon_state = "military"
	dog_fashion = null
	armor_type = /datum/armor/military
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	allowed = list(
		/obj/item/banner,
		/obj/item/claymore/shortsword,
		/obj/item/nullrod,
		/obj/item/spear,
		/obj/item/gun/ballistic/bow
	)
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/armor/riot/knight/warlord
	name = "Golden Plate Armor"
	desc = "Этот громоздкий комплект доспехов покрыт блестящим слоем золота. Кажется, что он почти отражает все источники света."
	icon_state = "warlord"
	armor_type = /datum/armor/knight_warlord
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	w_class = WEIGHT_CLASS_BULKY
	clothing_flags = THICKMATERIAL
	slowdown = 0.5
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/armor/vest/durathread
	name = "makeshift vest"
	desc = "Жилет из дюратрида с полосками кожи, выполняющими роль травматологических пластин."
	icon_state = "durathread"
	item_state = "durathread"
	strip_delay = 60
	equip_delay_other = 40
	max_integrity = 200
	resistance_flags = FLAMMABLE
	clothing_flags = null
	armor_type = /datum/armor/vest_suit_durathread
	brc_mitigation_bonus = 5  // BLUEMOON ADD

/obj/item/clothing/suit/armor/vest/russian
	name = "russian vest"
	desc = "Бронежилет лесного камуфляжа. Хорошо, что здесь полно лесов, где можно спрятаться, правда?"
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "rus_armor"
	item_state = "rus_armor"

/obj/item/clothing/suit/armor/vest/russian_winter_coat
	name = "Russian Winter Coat"
	desc = "Используется в экстремально холодных фронтах, сделан из настоящих медведей."
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "rus_winter_vsr93"
	item_state = "rus_winter_vsr93"
	clothing_flags = THICKMATERIAL
	body_parts_covered = CHEST|LEGS|FEET|ARMS|HANDS
	cold_protection = CHEST|LEGS|FEET|ARMS|HANDS
	min_cold_protection_temperature = SPACE_SUIT_MIN_TEMP_PROTECT
	unique_reskin = list(
		"Default" = list("icon_state" = "rus_winter_vsr93"),
		"Unbuttoned" = list("icon_state" = "rus_winter_vsr93_t")
	)

/obj/item/clothing/suit/armor/vest/russian_coat
	name = "Russian Battle Coat"
	desc = "Используется в экстремально холодных фронтах, сделан из настоящих медведей."
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "rus_coat"
	item_state = "rus_coat"
	clothing_flags = THICKMATERIAL
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	cold_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	min_cold_protection_temperature = SPACE_SUIT_MIN_TEMP_PROTECT

/obj/item/clothing/suit/armor/vest/russian_coat/liquidator
	name = "Liquidator Suit"
	desc = "Костюм, используемый для борьбы со всяким дерьмом."
	icon_state = "sov_offcoat"
	item_state = "sov_offcoat"

/obj/item/clothing/suit/armor/vest/russian_coat/liquidator/Initialize(mapload)
	. = ..()
	allowed += list(/obj/item/broom/liquidator)

// Elder Atmosian — риг легендарного атмос-теха
/obj/item/clothing/suit/armor/elder_atmosian
	name = "\improper Elder Atmosian Armor"
	desc = "Вершина атмос-экипировки: дорогая огнезащитная броня, усиленная металлическим водородом. Полная защита от огня и газов без тяжёлого замедления. В слот костюма можно повесить металл-водородный топор."
	icon = 'modular_bluemoon/icons/obj/clothing/suits/armor.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suits/armor.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/suits/armor_digi.dmi'
	taur_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/suits/armor_teshari.dmi'
	icon_state = "h2armor"
	item_state = null
	material_flags = MATERIAL_ADD_PREFIX | MATERIAL_COLOR | MATERIAL_AFFECT_STATISTICS
	armor_type = /datum/armor/elder_atmosian
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	cold_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	min_cold_protection_temperature = SPACE_SUIT_MIN_TEMP_PROTECT
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	gas_transfer_coefficient = 0.01
	permeability_coefficient = 0.01
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT|HIDETAUR|HIDETAIL
	clothing_flags = STOPSPRESSUREDAMAGE | THICKMATERIAL
	strip_delay = 60
	equip_delay_other = 60
	resistance_flags = FIRE_PROOF

/obj/item/clothing/suit/armor/elder_atmosian/Initialize(mapload)
	. = ..()
	allowed = islist(allowed) ? allowed.Copy() : list()
	allowed += list(
		/obj/item/fireaxe,
		/obj/item/tank,
	)
