/datum/job/expeditor
	title = "Vanguard Operative"
	flag = EXPEDITOR
	department_head = list("Captain", "Research Director")
	department_flag = MEDSCI
	faction = "Station"
	total_positions = 4
	spawn_positions = 4
	supervisors = "The captain and the research director"
	selection_color = "#9574cd"
	req_admin_notify = 0
	minimal_player_age = 18
	exp_requirements = 360
	exp_type = EXP_TYPE_CREW
	exp_type_department = EXP_TYPE_SCIENCE
	considered_combat_role = FALSE
	outfit = /datum/outfit/job/expeditor
	custom_spawn_text = "вы — боец подразделения Авангард, работающий в тандеме с иследовательским отделом станции. Вы здесь, чтобы исследовать космос и пространство гейтвэя — на станции вы не имеете никакой власти. Беспрекословно выполняйте приказы капитана и РД. \n<p class='warning'>Не ломайте стреляющие отбойники на табельном оружии без причины, иначе вы будете наказаны.</p>"
	access = list(ACCESS_RESEARCH, ACCESS_MINERAL_STOREROOM, ACCESS_TECH_STORAGE, ACCESS_GATEWAY, ACCESS_EVA, ACCESS_PRODUCTION_SCIENCE)
	minimal_access = list(ACCESS_RESEARCH, ACCESS_MINERAL_STOREROOM, ACCESS_TECH_STORAGE, ACCESS_GATEWAY, ACCESS_EVA, ACCESS_PRODUCTION_SCIENCE)
	paycheck = PAYCHECK_HARD
	paycheck_department = ACCOUNT_SCI
	display_order = JOB_DISPLAY_ORDER_EXPEDITOR
	departments = DEPARTMENT_BITFLAG_SCIENCE
	blacklisted_quirks = list(/datum/quirk/mute, /datum/quirk/brainproblems, /datum/quirk/prosopagnosia, /datum/quirk/insanity)
	threat = 2
	alt_titles = list(
		"Junior Vanguard Operative", //Стажер выше, для удобства
		"Vanguard Trainee", //Стажер выше, для удобства
		"Space Diver",
		"Gateway Diver",
		"Exploration Mercenary",
		"Paw-Licking Vanguard Operative",
		"Paw-Slut Vanguard Operative",
		"Paw Slave Vanguard Operative",
		"Vanguard Recruit",
		"Ranger",
		"Expeditor"
		)

/datum/outfit/job/expeditor
	name = "Expeditor"
	jobtype = /datum/job/expeditor
	id = /obj/item/card/id
//	belt = /obj/item/storage/belt/military/assault
	ears = /obj/item/radio/headset/headset_exp
	uniform = /obj/item/clothing/under/syndicate/combat/exp
//	suit = /obj/item/clothing/suit/armor/vest/exp
//	head = /obj/item/clothing/head/helmet/exp
//	gloves = /obj/item/clothing/gloves/combat // раундстартовые горилки ВСЁ
//	glasses = /obj/item/clothing/glasses/sunglasses
	shoes = /obj/item/clothing/shoes/jackboots/tall_default
//	suit_store = /obj/item/gun/energy/e_gun/mini/expeditor
	r_pocket = /obj/item/kitchen/knife/combat
	accessory = list(/obj/item/clothing/accessory/permit/special/explorer)
	backpack_contents = list(/obj/item/storage/firstaid/regular = 1, /obj/item/vanguard_voucher_class = 1, /obj/item/vanguard_voucher_suit = 1)

/datum/outfit/job/expeditor/syndicate
	name = "Syndicate Expeditor"
	jobtype = /datum/job/expeditor

	//l_pocket = /obj/item/modular_computer/pda/syndicate/no_deto

	ears = /obj/item/radio/headset/headset_exp/bowman
	uniform = /obj/item/clothing/under/syndicate/combat/exp
//	suit = /obj/item/clothing/suit/armor/vest/exp
//	head = /obj/item/clothing/head/helmet/exp
	gloves = /obj/item/clothing/gloves/combat
	glasses = /obj/item/clothing/glasses/sunglasses
	shoes = /obj/item/clothing/shoes/combat
//	suit_store = /obj/item/gun/energy/e_gun/mini/expeditor
	r_pocket = /obj/item/kitchen/knife/combat

	no_custom_backpack = TRUE
	backpack = /obj/item/storage/backpack/duffelbag/syndie
	satchel = /obj/item/storage/backpack/duffelbag/syndie
	duffelbag = /obj/item/storage/backpack/duffelbag/syndie
	box = /obj/item/storage/box/survival/syndie
	pda_slot = ITEM_SLOT_BELT
	accessory = list(/obj/item/clothing/accessory/permit/special/explorer, /obj/item/clothing/accessory/permit/special/syndie_station)
	backpack_contents = list(/obj/item/syndicate_uplink/station=1, /obj/item/storage/firstaid/regular = 1, /obj/item/vanguard_voucher_class = 1, /obj/item/vanguard_voucher_suit = 1)

/obj/item/radio/headset/headset_exp
	name = "expeditor's headset"
	desc = "Этим пользуются экспедиторы."
	icon = 'modular_bluemoon/phenyamomota/icon/obj/radio.dmi'
	//mob_overlay_icon = 'modular_bluemoon/phenyamomota/icon/mob/ears.dmi'
	icon_state = "exp_headset"
	item_state = "exp_headset"
	keyslot = new /obj/item/encryptionkey/headset_sci

/obj/item/radio/headset/headset_exp/bowman
	name = "expeditor's bowman headset"
	desc = "Этим пользуются экспедиторы. Защищает от светошумовых гранат"
	icon_state = "exp_headset_alt"
	item_state = "exp_headset_alt"
	bowman = TRUE

/obj/item/clothing/under/syndicate/combat/exp
	name = "expeditionary turtleneck"
	desc = "Стандартная боевая водолазка с нанесенными экспедиционными знаками."
	icon_state = "exp_corps"
	item_state = "exp_corps"
	has_sensor = HAS_SENSORS //BLUEMOON CHANGE они являются станционным персоналом
	mutantrace_variation = STYLE_DIGITIGRADE|USE_SNEK_CLIP_MASK|USE_QUADRUPED_CLIP_MASK

/obj/item/clothing/shoes/combat/exp
	icon = 'modular_bluemoon/phenyamomota/icon/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_bluemoon/phenyamomota/icon/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/phenyamomota/icon/mob/clothing/shoes_digi.dmi'
	name = "expeditionary boots"
	desc = "Черные жесткие ботинки на твердой подошве."
	icon_state = "combat_exp"
	item_state = "combat_exp"

/obj/item/clothing/suit/armor/vest/exp
	icon = 'modular_bluemoon/phenyamomota/icon/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/phenyamomota/icon/mob/clothing/suits.dmi'
	name = "expeditionary armor vest"
	desc = "Базовый бронежилет предназначен для рядовых экспедиторов. С прохладной быстрой фиолетовой вертикальной линией."
	icon_state = "vest_exp"
	item_state = "vest_exp"
	armor_type = /datum/armor/exp
	brc_mitigation_bonus = 15  // BLUEMOON ADD
	unique_reskin = list(
		"Standart" = list(
			"icon_state" = "vest_exp",
			"item_state" = "vest_exp",
			"name" = "expeditionary armor vest"
		),
		"Forest" = list(
			"icon_state" = "vest_exp_forest",
			"item_state" = "vest_exp_forest",
			"name" = "forest expeditionary armor vest"
		),
		"Desert" = list(
			"icon_state" = "vest_exp_desert",
			"item_state" = "vest_exp_desert",
			"name" = "desert expeditionary armor vest"
		)
	)

/obj/item/clothing/head/helmet/exp
	icon = 'modular_bluemoon/phenyamomota/icon/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_bluemoon/phenyamomota/icon/mob/clothing/head.dmi'
	name = "expeditionary helmet"
	desc = "Прочный баллистический шлем с фиолетовым защитным стеклом."
	icon_state = "helmet_exp"
	item_state = "helmet_exp"
	armor_type = /datum/armor/exp
	unique_reskin = list(
		"Standart" = list(
			"icon_state" = "helmet_exp",
			"item_state" = "helmet_exp",
			"name" = "expeditionary helmet"
		),
		"Forest" = list(
			"icon_state" = "helmet_exp_forest",
			"item_state" = "helmet_exp_forest",
			"name" = "forest expeditionary helmet"
		),
		"Desert" = list(
			"icon_state" = "helmet_exp_desert",
			"item_state" = "helmet_exp_desert",
			"name" = "desert expeditionary helmet"
		)
	)
