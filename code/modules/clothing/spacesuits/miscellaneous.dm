//miscellaneous spacesuits
/*
Contains:
 - Captain's spacesuit
 - Death squad's hardsuit
 - SWAT suit
 - Officer's beret/spacesuit
 - NASA Voidsuit
 - Father Christmas' magical clothes
 - Pirate's spacesuit
 - ERT hardsuit: Command, Sec, Engi, Med
 - ERT High Alarm - Command, Sec, Engi, Med
 - EVA spacesuit
 - Radiation Spacesuit
 - Freedom's spacesuit (freedom from vacuum's oppression)
 - Carp hardsuit
*/

	//Death squad armored space suits, not hardsuits!
/obj/item/clothing/head/helmet/space/hardsuit/deathsquad
	name = "MK.III SWAT Helmet"
	desc = "Усовершенствованный тактический космический шлем."
	icon_state = "deathsquad"
	item_state = "deathsquad"
	armor_type = /datum/armor/deathsquad_and_officer
	strip_delay = 130
	actions_types = list()

	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/head/helmet/space/hardsuit/deathsquad/attack_self(mob/user)
	return

/obj/item/clothing/suit/space/hardsuit/deathsquad
	name = "MK.III SWAT Suit"
	desc = "Прототип, предназначенный для замены устаревшего костюма SWAT MK.II. На основе обтекаемой модели MK.II традиционная конструкция из керамических и графеновых пластин была заменена на пласталь, что обеспечивает превосходную броню против большинства угроз. Сзади есть место для какого-то устройства проецирования энергии."
	icon_state = "deathsquad"
	item_state = "swat_suit"
	tail_state = "deathsquad"
	allowed = list(/obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/tank/internals, /obj/item/kitchen/knife/combat)
	armor_type = /datum/armor/deathsquad_and_officer
	brc_mitigation_bonus = BRC_MITIGATION_25  // BLUEMOON ADD
	strip_delay = 130
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/deathsquad
	dog_fashion = /datum/dog_fashion/back/deathsquad
	jetpack = /obj/item/tank/jetpack/suit

	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF

//NEW SWAT suit
/obj/item/clothing/suit/space/swat
	name = "MK.I SWAT Suit"
	desc = "Тактический скафандр, впервые разработанный совместными усилиями несуществующей IS-ERI и НаноТрейзен в 20XX году для военных космических операций. Это проверенная и верная рабочая лошадка, с ней очень сложно передвигаться, но она обеспечивает надежную защиту от всех угроз!"
	icon_state = "heavy"
	item_state = "swat_suit"
	tail_state = "atmos"
	allowed = list(/obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/tank/internals, /obj/item/kitchen/knife/combat)
	armor_type = /datum/armor/spacesuit_swat
	brc_mitigation_bonus = 10  // BLUEMOON ADD
	strip_delay = 120
	resistance_flags = FIRE_PROOF | ACID_PROOF
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/suit/space/swat/equipped(mob/user, slot)  // BLUEMOON ADD
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/space/swat/dropped(mob/user)  // BLUEMOON ADD
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE

//Commander
/obj/item/clothing/suit/space/swat/command
	name = "Emergency Response Team commander Armor"
	desc = "Комплект брони командира отряда экстренного реагирования НаноТрейзен. Имеет синие блики."
	icon_state = "ertarmor_cmd"
	item_state = "armor"
	slowdown = 0
	flags_inv = HIDEGLOVES|HIDESHOES|HIDETAIL
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

//Security
/obj/item/clothing/suit/space/swat/security
	name = "Emergency Response Team security Armor"
	desc = "Комплект брони сотрудников службы экстренного реагирования НаноТрейзен. Имеет красные блики."
	icon_state = "ertarmor_sec"
	slowdown = 0
	flags_inv = HIDEGLOVES|HIDESHOES|HIDETAIL
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

//Engineer
/obj/item/clothing/suit/space/swat/engineer
	name = "Emergency Response Team engineer Armor"
	desc = "Комплект брони инженеров отряда экстренного реагирования НаноТрейзен. Имеет оранжевые блики."
	icon_state = "ertarmor_eng"
	slowdown = 0
	flags_inv = HIDEGLOVES|HIDESHOES|HIDETAIL
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

//Medical
/obj/item/clothing/suit/space/swat/medical
	name = "Emergency Response Team medical Armor"
	desc = "Комплект брони, который носят медики бригады экстренного реагирования НаноТрейзен. Имеет красные и белые блики."
	icon_state = "ertarmor_med"
	slowdown = 0
	flags_inv = HIDEGLOVES|HIDESHOES|HIDETAIL
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	allowed = list(/obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/tank/internals, /obj/item/kitchen/knife/combat, /obj/item/gun/medbeam, /obj/item/healthanalyzer, /obj/item/stack/medical, /obj/item/storage/firstaid)

//Janitorial
/obj/item/clothing/suit/space/swat/janitor
	name = "Emergency Response Team janitor Armor"
	desc = "Комплект брони, который носят санитары отряда экстренного реагирования НаноТрейзен. Имеет красные и белые блики."
	icon_state = "ertarmor_jan"
	slowdown = 0
	flags_inv = HIDEGLOVES|HIDESHOES|HIDETAIL
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON

/obj/item/clothing/head/helmet/space/beret
	name = "officer's beret"
	desc = "Бронированный берет, обычно используемый офицерами специальных операций. Использует передовую технологию силового поля для защиты головы от космического пространства."
	icon_state = "beret_centcom_officer"
	dynamic_hair_suffix = "+generic"
	dynamic_fhair_suffix = "+generic"
	flags_inv = 0
	armor_type = /datum/armor/deathsquad_and_officer
	strip_delay = 130
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	mutantrace_variation = NONE

/obj/item/clothing/suit/space/officer
	name = "officer's jacket"
	desc = "Бронированная непромокаемая куртка, используемая в специальных операциях."
	icon_state = "greydet"
	item_state = "greydet"
	blood_overlay_type = "coat"
	slowdown = 0
	flags_inv = 0
	w_class = WEIGHT_CLASS_NORMAL
	allowed = list(/obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/tank/internals)
	armor_type = /datum/armor/deathsquad_and_officer
	brc_mitigation_bonus = 25  // BLUEMOON ADD
	strip_delay = 130
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	tail_state = ""

/obj/item/clothing/suit/space/officer/equipped(mob/user, slot)  // BLUEMOON ADD
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/space/officer/dropped(mob/user)  // BLUEMOON ADD
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE

	//NASA Voidsuit
/obj/item/clothing/head/helmet/space/nasavoid
	name = "NASA Void Helmet"
	desc = "Старый темно-красный шлем скафандра, разработанный отделением ЦентКома НАСА."
	icon_state = "void"
	item_state = "void"

/obj/item/clothing/suit/space/nasavoid
	name = "NASA Voidsuit"
	icon_state = "void"
	item_state = "void"
	tail_state = "ert-security"
	desc = "Старый темно-красный скафандр, разработанный филиалом ЦентКома НАСА."
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/multitool)
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/head/helmet/space/nasavoid/old
	name = "Engineering Void Helmet"
	desc = "Инженерный темно-красный шлем скафандра «ЦентКом». Несмотря на то, что он старый и пыльный, он все равно выполняет свою работу."
	icon_state = "void"
	item_state = "void"

/obj/item/clothing/suit/space/nasavoid/old
	name = "Engineering Voidsuit"
	icon_state = "void"
	item_state = "void"
	tail_state = "ert-security"
	desc = "Инженерный темно-красный скафандр «ЦентКом». Возраст ухудшил качество костюма, в котором трудно передвигаться."
	slowdown = 4
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/multitool)

	//Space santa outfit suit
/obj/item/clothing/head/helmet/space/santahat
	name = "Santa's hat"
	desc = "Хо-хо-хо. Счастливого Рождества!"
	icon_state = "santahat"
	flags_cover = HEADCOVERSEYES
	mutantrace_variation = NONE

	dog_fashion = /datum/dog_fashion/head/santa

/obj/item/clothing/suit/space/santa
	name = "Santa's suit"
	desc = "Празднично!"
	icon_state = "santa"
	item_state = "santa"
	slowdown = 0
	allowed = list(/obj/item) //for stuffing exta special presents
	mutantrace_variation = STYLE_DIGITIGRADE


	//Space pirate outfit
/obj/item/clothing/head/helmet/space/pirate
	name = "royal tricorne"
	desc = "Толстый, защищенный от космоса треуголка от королевской космической королевы. Он покрыт слоем светоотражающего кевлара."
	icon_state = "pirate"
	item_state = "pirate"
	armor_type = /datum/armor/pirate
	flags_inv = HIDEHAIR
	strip_delay = 40
	equip_delay_other = 20
	flags_cover = HEADCOVERSEYES
	mutantrace_variation = NONE

/obj/item/clothing/head/helmet/space/pirate/bandana
	name = "royal bandana"
	desc = "Непроницаемая бандана из светоотражающего кевлара."
	icon_state = "bandana"
	item_state = "bandana"
	mutantrace_variation = NONE

/obj/item/clothing/suit/space/pirate
	name = "royal waistcoat "
	desc = "Королевский непромокаемый жилет. Внутри он покрыт светоотражающим кевларом."
	icon_state = "pirate"
	item_state = "pirate"
	w_class = WEIGHT_CLASS_NORMAL
	flags_inv = 0
	allowed = list(/obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/tank/internals, /obj/item/melee/transforming/energy/sword/pirate, /obj/item/clothing/glasses/cover/eyepatch, /obj/item/reagent_containers/food/drinks/bottle/rum)
	slowdown = 0
	armor_type = /datum/armor/pirate
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	strip_delay = 40
	equip_delay_other = 20
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/suit/space/pirate/equipped(mob/user, slot)  // BLUEMOON ADD
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/space/pirate/dropped(mob/user)  // BLUEMOON ADD
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE
	tail_state = ""

	//Emergency Response Team suits
/obj/item/clothing/head/helmet/space/hardsuit/ert
	name = "Emergency Response Unit Helmet"
	desc = "Стандартный командный шлем для ERT."
	icon_state = "hardsuit0-ert_commander"
	item_state = "hardsuit0-ert_commander"
	hardsuit_type = "ert_commander"
	armor_type = /datum/armor/hardsuit_ert_and_hos
	strip_delay = 130
	brightness_on = 16

	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/head/helmet/space/hardsuit/ert/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, LOCKED_HELMET_TRAIT)

/obj/item/clothing/suit/space/hardsuit/ert
	rig_superheavy_pull_slowdown = 0.75
	name = "Emergency Response Team suit"
	desc = "Стандартный командный костюм для ERT. Усиленная рама помогает перемещать тяжелые раненые и оборудование."
	icon_state = "ert_command"
	item_state = "ert_command"
	tail_state = "ert-commander"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert
	allowed = list(/obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/tank/internals)
	armor_type = /datum/armor/hardsuit_ert_and_hos
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	slowdown = 0
	strip_delay = 130

	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	jetpack = /obj/item/tank/jetpack/suit

	//ERT Security
/obj/item/clothing/head/helmet/space/hardsuit/ert/sec
	desc = "Стандартный защитный шлем для ERT."
	icon_state = "hardsuit0-ert_security"
	item_state = "hardsuit0-ert_security"
	hardsuit_type = "ert_security"

/obj/item/clothing/suit/space/hardsuit/ert/sec
	rig_superheavy_pull_slowdown = 1.5
	rig_bulwark = TRUE
	desc = "Стандартный охранный костюм для ERT. Стабилизирующая рама удерживает владельца во время физических столкновений и помогает перемещать тяжелых задержанных."
	icon_state = "ert_security"
	item_state = "ert_security"
	tail_state = "ert-security"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/sec

	//ERT Engineering
/obj/item/clothing/head/helmet/space/hardsuit/ert/engi
	desc = "Стандартный шлем инженера для ERT."
	icon_state = "hardsuit0-ert_engineer"
	item_state = "hardsuit0-ert_engineer"
	hardsuit_type = "ert_engineer"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT // BLUEMOON CHANGE rig rebalance

/obj/item/clothing/suit/space/hardsuit/ert/engi
	rig_water_grip = TRUE
	rig_superheavy_pull_slowdown = 0.75
	desc = "Стандартный костюм инженера для ERT. Усиленные шарниры, захватывающие подошвы и крепления для инструментов помогают при экстренном ремонте."
	icon_state = "ert_engineer"
	item_state = "ert_engineer"
	tail_state = "ert-engineer"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/engi
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT // BLUEMOON CHANGE rig rebalance
	allowed = list(/obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/tank/internals, /obj/item/construction/rcd, /obj/item/pipe_dispenser, /obj/item/t_scanner, /obj/item/flashlight, /obj/item/wrench, /obj/item/crowbar, /obj/item/wirecutters, /obj/item/screwdriver, /obj/item/weldingtool, /obj/item/multitool)

	//ERT Medical
/obj/item/clothing/head/helmet/space/hardsuit/ert/med
	equip_delay_other = 30
	desc = "Стандартный медицинский шлем для скорой медицинской помощи."
	icon_state = "hardsuit0-ert_medical"
	item_state = "hardsuit0-ert_medical"
	hardsuit_type = "ert_medical"

/obj/item/clothing/suit/space/hardsuit/ert/med
	equip_delay_other = 30
	rig_patient_transport = TRUE
	rig_superheavy_pull_slowdown = 0
	desc = "Стандартный медицинский костюм для скорой медицинской помощи. Несущие нагрузку сервоприводы и быстроразъемные фитинги облегчают эвакуацию пострадавших."
	icon_state = "ert_medical"
	item_state = "ert_medical"
	tail_state = "ert-medical"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/med
	allowed = list(/obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/tank/internals, /obj/item/gun/medbeam, /obj/item/healthanalyzer, /obj/item/stack/medical, /obj/item/storage/firstaid)

// BLUEMOOD ADD medhuds for medical ERT hardhelmet
/obj/item/clothing/head/helmet/space/hardsuit/ert/med/equipped(mob/living/carbon/human/user, slot)
	..()
	if (slot == ITEM_SLOT_HEAD)
		var/datum/atom_hud/DHUD = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
		DHUD.add_hud_to(user)

/obj/item/clothing/head/helmet/space/hardsuit/ert/med/dropped(mob/living/carbon/human/user)
	..()
	if (user.head == src)
		var/datum/atom_hud/DHUD = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
		DHUD.remove_hud_from(user)
// BLUEMOON ADD end

	//Red alert ERT

/obj/item/clothing/head/helmet/space/hardsuit/ert/alert
	name = "Emergency Response Unit Helmet"
	desc = "Командирский шлем красного цвета для ERT. Этот более бронирован, чем его стандартная версия."
	icon_state = "hardsuit0-ert_commander-alert"
	item_state = "hardsuit0-ert_commander-alert"
	hardsuit_type = "ert_commander-alert"
	armor_type = /datum/armor/ert_alert
	brightness_on = 12

	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/suit/space/hardsuit/ert/alert
	rig_superheavy_pull_slowdown = 0.75
	name = "Emergency Response Team suit"
	desc = "Командный костюм красного цвета для ERT. Этот более бронирован, чем его стандартная версия. Усиленная рама помогает перемещать тяжелые раненые и оборудование."
	icon_state = "ert_command-alert"
	item_state = "ert_command-alert"
	tail_state = "ert-alert"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/alert
	armor_type = /datum/armor/ert_alert
	brc_mitigation_bonus = 20  // BLUEMOON ADD
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_SNEK_TAURIC|STYLE_PAW_TAURIC

	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF

	//ERT Security
/obj/item/clothing/head/helmet/space/hardsuit/ert/alert/sec
	desc = "Шлем безопасности Red Alert для ERT. Этот более бронирован, чем его стандартная версия."
	icon_state = "hardsuit0-ert_security-alert"
	item_state = "hardsuit0-ert_security-alert"
	hardsuit_type = "ert_security-alert"

/obj/item/clothing/suit/space/hardsuit/ert/alert/sec
	rig_superheavy_pull_slowdown = 0.75
	rig_bulwark = TRUE
	desc = "Костюм безопасности Red Alert для ERT. Этот более бронирован, чем его стандартная версия. Стабилизирующая рама удерживает владельца во время физических столкновений и помогает перемещать тяжелых задержанных."
	icon_state = "ert_security-alert"
	item_state = "ert_security-alert"
	tail_state = "ert-alert"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/alert/sec

	//ERT Engineering
/obj/item/clothing/head/helmet/space/hardsuit/ert/alert/engi
	desc = "Шлем инженера Red Alert для ERT. Этот более бронирован, чем его стандартная версия."
	icon_state = "hardsuit0-ert_engineer-alert"
	item_state = "hardsuit0-ert_engineer-alert"
	hardsuit_type = "ert_engineer-alert"

/obj/item/clothing/suit/space/hardsuit/ert/alert/engi
	rig_water_grip = TRUE
	rig_superheavy_pull_slowdown = 0.75
	desc = "Костюм инженера красного цвета для ERT. Этот более бронирован, чем его стандартная версия. Усиленные шарниры, захватывающие подошвы и крепления для инструментов помогают при экстренном ремонте."
	icon_state = "ert_engineer-alert"
	item_state = "ert_engineer-alert"
	tail_state = "ert-alert"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/alert/engi
	allowed = list(/obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/tank/internals, /obj/item/construction/rcd, /obj/item/pipe_dispenser, /obj/item/t_scanner, /obj/item/flashlight, /obj/item/wrench, /obj/item/crowbar, /obj/item/wirecutters, /obj/item/screwdriver, /obj/item/weldingtool, /obj/item/multitool)

	//ERT Medical
/obj/item/clothing/head/helmet/space/hardsuit/ert/alert/med
	equip_delay_other = 30
	desc = "Медицинский шлем Red Alert для скорой помощи. Этот более бронирован, чем его стандартная версия."
	icon_state = "hardsuit0-ert_medical-alert"
	item_state = "hardsuit0-ert_medical-alert"
	hardsuit_type = "ert_medical-alert"

/obj/item/clothing/suit/space/hardsuit/ert/alert/med
	equip_delay_other = 30
	rig_patient_transport = TRUE
	rig_superheavy_pull_slowdown = 0
	desc = "Медицинский костюм Red Alert для скорой помощи. Этот более бронирован, чем его стандартная версия. Несущие нагрузку сервоприводы и быстроразъемные фитинги облегчают эвакуацию пострадавших."
	icon_state = "ert_medical-alert"
	item_state = "ert_medical-alert"
	tail_state = "ert-alert"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/alert/med
	allowed = list(/obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/tank/internals, /obj/item/gun/medbeam, /obj/item/healthanalyzer, /obj/item/stack/medical, /obj/item/storage/firstaid)

/obj/item/clothing/suit/space/eva
	name = "EVA suit"
	icon_state = "space"
	item_state = "s_suit"
	tail_state = "syndicate-winter"
	desc = "Легкий скафандр с базовой способностью защищать владельца от космического вакуума во время чрезвычайных ситуаций."
	armor_type = /datum/armor/space_spacesuit_eva

/obj/item/clothing/head/helmet/space/eva
	name = "EVA helmet"
	icon_state = "space"
	item_state = "space"
	desc = "Легкий космический шлем с базовой способностью защищать владельца от космического вакуума во время чрезвычайных ситуаций."
	flash_protect = 0
	armor_type = /datum/armor/space_spacesuit_eva

//Radiation
/obj/item/clothing/head/helmet/space/rad
	name = "radiation voidsuit helmet"
	desc = "Специальный шлем, защищающий от радиации и космоса. Больше ничего, к сожалению."
	icon_state = "cespace_helmet"
	item_state = "nothing"
	armor_type = /datum/armor/rad
	resistance_flags = FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE
	actions_types = list()

/obj/item/clothing/suit/space/rad
	name = "radiation voidsuit"
	desc = "Специальный костюм, защищающий от радиации и космоса. Больше ничего, к сожалению."
	icon_state = "hardsuit-rad"
	item_state = "nothing"
	tail_state = "ert-engineer"
	armor_type = /datum/armor/rad
	resistance_flags = FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE
	mutantrace_variation = NONE

/obj/item/clothing/head/helmet/space/freedom
	name = "eagle helmet"
	desc = "Усовершенствованный шлем, защищенный от космоса. Похоже, он создан по образцу орла Старого Света."
	icon_state = "griffinhat"
	item_state = "griffinhat"
	armor_type = /datum/armor/freedom
	strip_delay = 130
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = ACID_PROOF | FIRE_PROOF
	mutantrace_variation = NONE

/obj/item/clothing/suit/space/freedom
	name = "eagle suit"
	desc = "Усовершенствованный легкий костюм, изготовленный из смеси синтетических перьев и устойчивого к космосу материала. Кобура для пистолета, кажется, встроена в костюм, а крылья застряли в режиме «свободы»."
	icon_state = "freedom"
	item_state = "freedom"
	tail_state = "ert-commander"
	allowed = list(/obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/tank/internals)
	armor_type = /datum/armor/freedom
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	strip_delay = 130
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = ACID_PROOF | FIRE_PROOF
	slowdown = 0
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_SNEK_TAURIC //bluemoon add

/obj/item/clothing/suit/space/freedom/equipped(mob/user, slot)  // BLUEMOON ADD
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/space/freedom/dropped(mob/user)  // BLUEMOON ADD
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE

//Carpsuit, bestsuit, lovesuit
/obj/item/clothing/head/helmet/space/hardsuit/carp
	name = "carp helmet"
	desc = "Подходит для космического полета, выглядит как голова космического карпа и пахнет так же."
	icon_state = "carp_helm"
	item_state = "syndicate"
	armor_type = /datum/armor/hardsuit_syndi
	brightness_on = 0 //luminosity when on
	actions_types = list()
	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	mutantrace_variation = NONE
	flags_inv = HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	var/datum/action/innate/lesser_carp_rift/teleport
	/// Only remove the carp faction if this helmet added it.
	var/carp_faction_added = FALSE

/obj/item/clothing/head/helmet/space/hardsuit/carp/Initialize(mapload)
	. = ..()
	teleport = new()

/obj/item/clothing/head/helmet/space/hardsuit/carp/Destroy()
	remove_carp_effects(teleport?.owner)
	. = ..()
	QDEL_NULL(teleport)

/obj/item/clothing/head/helmet/space/hardsuit/carp/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(slot != ITEM_SLOT_HEAD || QDELETED(src))
		return
	ADD_TRAIT(user, TRAIT_HEALS_FROM_CARP_RIFTS, REF(src))
	teleport.Grant(user)

	if(!("carp" in user.faction))
		user.faction += "carp"
		carp_faction_added = TRUE

/obj/item/clothing/head/helmet/space/hardsuit/carp/dropped(mob/living/carbon/human/user)
	. = ..()
	remove_carp_effects(user)

/obj/item/clothing/head/helmet/space/hardsuit/carp/proc/remove_carp_effects(mob/living/carbon/human/user)
	if(!user || teleport?.owner != user)
		return
	REMOVE_TRAIT(user, TRAIT_HEALS_FROM_CARP_RIFTS, REF(src))
	// Keep the action and its cooldown for the next time the helmet is deployed.
	teleport.Remove(user)
	if(carp_faction_added)
		user.faction -= "carp"
	carp_faction_added = FALSE

/obj/item/clothing/suit/space/hardsuit/carp
	name = "carp space suit"
	desc = "Утончающий образец сомнительной космической карповой технологии. Магия карпа позволяет вам свободно перемещаться в пустоте."
	icon_state = "carp_suit"
	item_state = "space_suit_syndicate"
	tail_state = "carp"
	slowdown = 0	//Space carp magic, never stop believing
	armor_type = /datum/armor/hardsuit_syndi
	brc_mitigation_bonus = 20  // BLUEMOON ADD
	allowed = list(/obj/item/tank/internals, /obj/item/gun/ballistic/automatic/speargun)	//I'm giving you a hint here
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/carp
	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/suit/space/hardsuit/carp/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING)
		ADD_TRAIT(user, TRAIT_SPACEWALK, CLOTHING_TRAIT)

/obj/item/clothing/suit/space/hardsuit/carp/dropped(mob/living/carbon/human/user)
	. = ..()
	REMOVE_TRAIT(user, TRAIT_SPACEWALK, CLOTHING_TRAIT)

/obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal
	name = "paranormal response unit helmet"
	desc = "Шлем, который носят те, кто зарабатывает на жизнь борьбой с паранормальными угрозами."
	icon_state = "hardsuit0-prt"
	item_state = "hardsuit0-prt"
	hardsuit_type = "knight_grey"
	actions_types = list()
	armor_type = /datum/armor/paranormal
	mutantrace_variation = STYLE_MUZZLE
	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	var/charges = INFINITY

/obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/anti_magic, FALSE, FALSE, TRUE, ITEM_SLOT_HEAD, charges, TRUE, null, CALLBACK(src, PROC_REF(anti_magic_gone)))

/obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/proc/anti_magic_gone()
	var/mob/M = loc
	if(!istype(M))
		return
	do_sparks(2, TRUE, M)
	M.show_message("<span class='warning'>\The [src] sparks and fizzles as its psychic wards wane away at last...</span>", MSG_VISUAL)

/obj/item/clothing/suit/space/hardsuit/ert/paranormal
	rig_superheavy_pull_slowdown = -1
	name = "paranormal response team suit"
	desc = "В этот скафандр встроены мощные обереги, защищающие пользователя от всевозможных паранормальных угроз."
	icon_state = "knight_grey"
	item_state = "knight_grey"
	tail_state = "syndicate-winter"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal
	armor_type = /datum/armor/paranormal
	brc_mitigation_bonus = 20  // BLUEMOON ADD
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_SNEK_TAURIC|STYLE_PAW_TAURIC

	heat_protection = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	var/charges = INFINITY

/obj/item/clothing/suit/space/hardsuit/ert/paranormal/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/anti_magic, TRUE, TRUE, FALSE, ITEM_SLOT_OCLOTHING, charges, TRUE, null, CALLBACK(src, PROC_REF(anti_magic_gone)))

/obj/item/clothing/suit/space/hardsuit/ert/paranormal/proc/anti_magic_gone()
	var/mob/M = loc
	if(!istype(M))
		return
	do_sparks(2, TRUE, M)
	M.show_message("<span class='warning'>\The [src] sparks and fizzles as its anti magic wards wane away at last...</span>", MSG_VISUAL)

/obj/item/clothing/suit/space/hardsuit/ert/paranormal/inquisitor
	desc = "В этот скафандр встроены мощные обереги, защищающие пользователя от всевозможных паранормальных угроз. Подошва с глубокими бороздками обеспечивает устойчивость на мокром полу."
	rig_water_grip = TRUE
	name = "inquisitor's hardsuit"
	icon_state = "hardsuit-inq"
	item_state = "hardsuit-inq"
	tail_state = "inq"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/inquisitor

/obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/inquisitor
	name = "inquisitor's helmet"
	icon_state = "hardsuit0-inq"
	item_state = "hardsuit0-inq"

/obj/item/clothing/suit/space/hardsuit/ert/paranormal/inquisitor/old
	desc = "В этот скафандр встроены мощные обереги, защищающие пользователя от всевозможных паранормальных угроз. Увы, этот выглядит довольно изношенным и ржавым. Его подошвы все еще цепляются за влажную поверхность."
	armor_type = /datum/armor/paranormal_damaged
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	slowdown = 0.5
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/inquisitor/old
	charges = 12

/obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/inquisitor/old
	desc = "Шлем, который носят те, кто зарабатывает на жизнь борьбой с паранормальными угрозами. Увы, этот выглядит довольно изношенным и ржавым."
	armor_type = /datum/armor/paranormal_damaged
	charges = 12

/obj/item/clothing/suit/space/hardsuit/ert/paranormal/beserker
	rig_bulwark = TRUE
	rig_superheavy_pull_slowdown = 1.5
	name = "champion's hardsuit"
	desc = "Голоса эхом доносятся из скафандра, сводя пользователя с ума. Жесткий зачарованный каркас удерживает владельца и придает силы при переноске тяжелых грузов."
	icon_state = "hardsuit-beserker"
	item_state = "hardsuit-beserker"
	tail_state = "syndicate-blood"
	alternate_screams = SPASEMAR_SCREAMS // BLUEMOON CHANGE
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/beserker

/obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/beserker
	name = "champion's helmet"
	desc = "Достаточно взглянуть в глаза шлема, чтобы запечатлеть проклятие."
	icon_state = "hardsuit0-beserker"
	item_state = "hardsuit0-beserker"

/obj/item/clothing/suit/space/hardsuit/ert/paranormal/beserker/old
	rig_bulwark = FALSE
	desc = "Голоса эхом доносятся из скафандра, сводя пользователя с ума. Этот изрядно потрепан в боях, но все равно внушает страх. Его потрепанная рама до сих пор помогает перевозить тяжелые грузы."
	armor_type = /datum/armor/paranormal_damaged
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	slowdown = 0.5
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/beserker/old
	charges = 6

/obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/beserker/old
	desc = "Достаточно взглянуть в глаза шлема, чтобы запечатлеть проклятие. Этот изрядно потрепан в боях, но все равно внушает страх."
	armor_type = /datum/armor/paranormal_damaged
	charges = 6

/obj/item/clothing/head/helmet/space/fragile
	name = "emergency space helmet"
	desc = "Громоздкий воздухонепроницаемый шлем, предназначенный для защиты пользователя в чрезвычайных ситуациях. Выглядит не очень долговечно."
	icon_state = "syndicate-helm-orange"
	item_state = "syndicate-helm-orange"
	armor_type = /datum/armor/fragile
	strip_delay = 65

/obj/item/clothing/suit/space/fragile
	name = "emergency space suit"
	desc = "Громоздкий воздухонепроницаемый костюм, предназначенный для защиты пользователя в чрезвычайных ситуациях. Выглядит не очень долговечно."
	var/torn = FALSE
	icon_state = "syndicate-orange"
	item_state = "syndicate-orange"
	tail_state = "orange"
	slowdown = 2
	armor_type = /datum/armor/fragile
	strip_delay = 65

/obj/item/clothing/suit/space/fragile/run_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return)
	. = ..()
	if(!torn && prob(50) && damage >= 5)
		to_chat(owner, "<span class='warning'>[src] tears from the damage, breaking the air-tight seal!</span>")
		clothing_flags &= ~STOPSPRESSUREDAMAGE
		name = "torn [src]."
		desc = "Громоздкий костюм, предназначенный для защиты пользователя в чрезвычайных ситуациях, по крайней мере, до тех пор, пока кто-то не проделает дыру в костюме."
		torn = TRUE
		playsound(loc, 'sound/weapons/slashmiss.ogg', 50, 1)
		playsound(loc, 'sound/effects/refill.ogg', 50, 1)

/obj/item/clothing/suit/space/eva/paramedic
	name = "paramedic EVA suit"
	icon_state = "paramedic-eva"
	item_state = "paramedic-eva"
	tail_state = "paramed"
	desc = "Темно-синий скафандр, украшенный медицинскими знаками, обозначающими, что его владелец является обученным персоналом скорой медицинской помощи."
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/roller, /obj/item/gun/medbeam, /obj/item/healthanalyzer, /obj/item/stack/medical, /obj/item/storage/firstaid)

/obj/item/clothing/head/helmet/space/eva/paramedic
	name = "paramedic EVA helmet"
	desc = "Темно-синий космический шлем, украшенный медицинскими знаками, обозначающими владельца как обученного сотрудника скорой медицинской помощи."
	icon_state = "paramedic-eva-helmet"
	item_state = "paramedic-eva-helmet"

/obj/item/clothing/suit/space/hunter
	name = "bounty hunting suit"
	desc = "Специальная версия костюма SWAT MK.II, модифицированная так, чтобы выглядеть прочной и прочной. Работает как скафандр, если удастся найти шлем."
	icon_state = "hunter"
	item_state = "swat_suit"
	tail_state = "contractor"
	allowed = list(/obj/item/gun, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/tank/internals, /obj/item/kitchen/knife/combat)
	armor_type = /datum/armor/spacesuit_hunter
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	strip_delay = 130
	resistance_flags = FIRE_PROOF | ACID_PROOF
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/space/hunter/equipped(mob/user, slot)  // BLUEMOON ADD
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/space/hunter/dropped(mob/user)  // BLUEMOON ADD
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE
