/datum/job/geneticist
	title = "Geneticist"
	flag = GENETICIST
	department_head = list("Research Director")
	department_flag = MEDSCI
	faction = "Station"
	total_positions = 2
	spawn_positions = 2
	supervisors = "the research director"
	selection_color = "#74b5e0"
	exp_type = EXP_TYPE_CREW
	exp_requirements = 60
	alt_titles = list(
		"Geneticist Intern", //Стажер выше, для удобства
		"Bioengineer",
		"Gene Tailor",
		"Gene Therapist",
		"Gene-Slut",
		"Gene-Stud",
		"Genemancer",
		"Genetics Researcher",
		"Paw-Licking Geneticist",
		"Paw Slave Geneticist",
		"Paw-Slut Geneticist"
		)

	outfit = /datum/outfit/job/geneticist
	departments = DEPARTMENT_BITFLAG_SCIENCE
	plasma_outfit = /datum/outfit/plasmaman/genetics

	access = list(ACCESS_MEDICAL, ACCESS_MORGUE, ACCESS_GENETICS, ACCESS_CLONING, ACCESS_RESEARCH, ACCESS_XENOBIOLOGY, ACCESS_ROBOTICS, ACCESS_MINERAL_STOREROOM, ACCESS_TECH_STORAGE, ACCESS_PRODUCTION_SCIENCE)
	minimal_access = list(ACCESS_MEDICAL, ACCESS_MORGUE, ACCESS_GENETICS, ACCESS_CLONING, ACCESS_RESEARCH, ACCESS_MINERAL_STOREROOM, ACCESS_PRODUCTION_SCIENCE)
	paycheck = PAYCHECK_MEDIUM
	paycheck_department = ACCOUNT_SCI
	bounty_types = CIV_JOB_SCI

	mind_traits = list(TRAIT_MEDICAL_DEVICE_INTERFACE)

	display_order = JOB_DISPLAY_ORDER_GENETICIST
	threat = 1.5

	starting_modifiers = list(/datum/skill_modifier/job/surgery, /datum/skill_modifier/job/affinity/surgery)

	family_heirlooms = list(
		/obj/item/clothing/under/shorts/purple
	)

	mail_goodies = list(
		/obj/item/storage/box/monkeycubes = 10
	)

/datum/outfit/job/geneticist
	name = "Geneticist"
	jobtype = /datum/job/geneticist

	belt = /obj/item/modular_computer/pda/geneticist
	ears = /obj/item/radio/headset/headset_medsci
	uniform = /obj/item/clothing/under/rank/rnd/geneticist
	shoes = /obj/item/clothing/shoes/sneakers/white
	suit =  /obj/item/clothing/suit/toggle/labcoat/genetics
	suit_store =  /obj/item/flashlight/pen

	backpack = /obj/item/storage/backpack/genetics
	satchel = /obj/item/storage/backpack/satchel/gen
	duffelbag = /obj/item/storage/backpack/duffelbag/med
	l_pocket = /obj/item/sequence_scanner
	r_hand = /obj/item/storage/lockbox/geneticist

/datum/outfit/job/geneticist/syndicate
	name = "Syndicate Geneticist"
	jobtype = /datum/job/geneticist

	//belt = /obj/item/modular_computer/pda/syndicate/no_deto

	ears = /obj/item/radio/headset/headset_medsci
	gloves = /obj/item/clothing/gloves/color/latex/nitrile/hsc
	uniform = /obj/item/clothing/under/rank/medical/doctor/util
	shoes = /obj/item/clothing/shoes/jackboots/tall_default
	suit =  /obj/item/clothing/suit/toggle/labcoat/genetics
	suit_store =  /obj/item/flashlight/pen
	l_pocket = /obj/item/sequence_scanner
	r_hand = /obj/item/storage/lockbox/geneticist

	no_custom_backpack = TRUE
	backpack = /obj/item/storage/backpack/duffelbag/syndie/med
	satchel = /obj/item/storage/backpack/duffelbag/syndie/med
	duffelbag = /obj/item/storage/backpack/duffelbag/syndie/med
	box = /obj/item/storage/box/survival/syndie
	pda_slot = ITEM_SLOT_BELT
	backpack_contents = list(/obj/item/syndicate_uplink/station=1)
	accessory = list(/obj/item/clothing/accessory/permit/special/syndie_station)


