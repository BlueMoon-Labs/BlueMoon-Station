/datum/skill_modifier/job/affinity/blacksmithing
	target_skills = FORGE_SKILL

/datum/skill_modifier/job/level/dwarfy/blacksmithing/blacksmith
	level_mod = 3

/datum/skill_modifier/job/level/dwarfy/blacksmithing/blacksmith/New(id, register = FALSE)
	..(id, register)
	var/datum/skill/level/skill_datum = GLOB.skill_datums[FORGE_SKILL]
	if(skill_datum)
		value_mod = skill_datum.get_skill_level_value(level_mod)

/datum/job/blacksmith
	title = "Blacksmith"
	flag = BLACKSMITHING_JOB
	department_head = list("Quartermaster")
	department_flag = CIVILIAN
	faction = "Station"
	total_positions = 2
	spawn_positions = 2
	supervisors = "квартирмейстера"
	selection_color = "#ca8f55"
	exp_type_department = EXP_TYPE_SUPPLY

	outfit = /datum/outfit/job/blacksmith
	plasma_outfit = /datum/outfit/plasmaman/cargo

	access = list(
		ACCESS_MAINT_TUNNELS,
		ACCESS_CARGO,
		ACCESS_MAILSORTING,
		ACCESS_MINING,
		ACCESS_MINERAL_STOREROOM,
		ACCESS_PRODUCTION_CARGO,
	)
	minimal_access = list(
		ACCESS_MAINT_TUNNELS,
		ACCESS_CARGO,
		ACCESS_MAILSORTING,
		ACCESS_MINING,
		ACCESS_MINERAL_STOREROOM,
		ACCESS_PRODUCTION_CARGO,
	)
	paycheck = PAYCHECK_MEDIUM
	paycheck_department = ACCOUNT_CAR
	bounty_types = CIV_JOB_RANDOM
	departments = DEPARTMENT_BITFLAG_SUPPLY
	display_order = JOB_DISPLAY_ORDER_BLACKSMITH
	threat = 0.8

	starting_modifiers = list(
		/datum/skill_modifier/job/level/dwarfy/blacksmithing/blacksmith,
		/datum/skill_modifier/job/affinity/blacksmithing,
	)

	alt_titles = list(
		"Universal Machine Operator",
		"Forge Master",
		"CNC Operator",
		"Foundry Operator",
	)

	custom_spawn_text = "Вы — кузнец Карго. Ваша печь варит слитки, а станок превращает их в оружие, броню и товар на экспорт. \
	Не забывайте про другие отделы: шахтёры дают руду, инженеры — газ и плазму, РНД и медицина — редкие компоненты, \
	а события — уникальные трофеи. Ваша задача — не просто ковать, а строить производственную цепочку станции. \
	Справочник Forge Handbook лежит в рюкзаке — возьмите его в руку и используйте."

	family_heirlooms = list(
		/obj/item/weldingtool/mini,
		/obj/item/clothing/glasses/welding,
		/obj/item/wrench,
	)

	mail_goodies = list(
		/obj/item/stack/sheet/metal/ten = 10,
		/obj/item/stack/sheet/plasteel/twenty = 5,
		/obj/item/stack/sheet/mineral/plasma = 4,
		/obj/item/stack/sheet/mineral/diamond = 2,
	)

/datum/outfit/job/blacksmith
	name = "Blacksmith"
	jobtype = /datum/job/blacksmith

	belt = /obj/item/storage/belt/utility/full
	ears = /obj/item/radio/headset/headset_cargo
	uniform = /obj/item/clothing/under/rank/cargo/blacksmith
	suit = /obj/item/clothing/suit/apron/blacksmith
	gloves = /obj/item/clothing/gloves/color/black
	shoes = /obj/item/clothing/shoes/workboots
	glasses = /obj/item/clothing/glasses/welding
	l_pocket = /obj/item/modular_computer/pda/cargo/blacksmith
	backpack = /obj/item/storage/backpack/industrial/blacksmith
	satchel = /obj/item/storage/backpack/satchel/eng
	duffelbag = /obj/item/storage/backpack/duffelbag/engineering
	box = /obj/item/storage/box/survival/engineer
	backpack_contents = list(
		/obj/item/stack/sheet/metal/twenty = 1,
		/obj/item/stack/sheet/mineral/coal/fifteen = 1,
		/obj/item/stack/sheet/plastic/twenty = 1,
		/obj/item/forge_handbook = 1,
		/obj/item/reagent_containers/glass/beaker = 1,
		/obj/item/weldingtool/mini = 1,
		/obj/item/choice_beacon/forge_machine/forge_vendor = 1,
		/obj/item/choice_beacon/forge_machine/grindstone = 1,
		/obj/item/choice_beacon/forge_machine/universal_forge = 1,
		/obj/item/choice_beacon/forge_machine/wash_vat = 1,
		/obj/item/choice_beacon/forge_machine/forge_furnace = 1,
	)


/obj/effect/landmark/start/blacksmith
	name = "Blacksmith"
	icon_state = "Cargo Technician"
