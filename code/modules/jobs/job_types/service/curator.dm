/datum/job/curator
	title = "Curator"
	flag = CURATOR
	department_head = list("Head of Personnel")
	department_flag = CIVILIAN
	faction = "Station"
	total_positions = 3
	spawn_positions = 3
	supervisors = "the head of personnel"
	selection_color = "#dddddd"
	alt_titles = list(
		"Assistant Curator", //Стажер выше, для удобства
		"Adventurer",
		"Archaeologist",
		"Archivist",
		"Artist",
		"Conservator",
		"Correspondent",
		"Game Master",
		"Hentai Artist",
		"Historian",
		"Journalist",
		"Keeper",
		"Librarian",
		"Museologist",
		"Newsman",
		"Painter",
		"Paw-Licking Curator",
		"Paw-Slut Curator",
		"Paw Slave Curator",
		"Professor",
		"Questioner",
		"Reporter",
		"Scholar",
		"Teacher",
		"Translator",
		"Veteran Adventurer"
		)

	outfit = /datum/outfit/job/curator
	plasma_outfit = /datum/outfit/plasmaman/curator

	access = list(ACCESS_LIBRARY, ACCESS_MINERAL_STOREROOM, ACCESS_PRODUCTION_SERVICE)
	minimal_access = list(ACCESS_LIBRARY, ACCESS_CONSTRUCTION, ACCESS_MINING_STATION, ACCESS_MINERAL_STOREROOM, ACCESS_PRODUCTION_SERVICE)
	paycheck = PAYCHECK_EASY
	paycheck_department = ACCOUNT_CIV

	display_order = JOB_DISPLAY_ORDER_CURATOR
	departments = DEPARTMENT_BITFLAG_SERVICE
	threat = 0.3

	family_heirlooms = list(
		/obj/item/pen/fountain,
		/obj/item/storage/dice
	)

/datum/outfit/job/curator
	name = "Curator"
	jobtype = /datum/job/curator

	shoes = /obj/item/clothing/shoes/laceup
	belt = /obj/item/modular_computer/pda/curator
	ears = /obj/item/radio/headset/headset_srv
	uniform = /obj/item/clothing/under/rank/civilian/curator
	l_hand = /obj/item/storage/bag/books
	r_pocket = /obj/item/key/displaycase
	l_pocket = /obj/item/laser_pointer
	accessory = list(/obj/item/clothing/accessory/pocketprotector/full)
	backpack_contents = list(
		/obj/item/choice_beacon/hero = 1,
		/obj/item/soapstone = 1,
		/obj/item/barcodescanner = 1
	)

/datum/outfit/job/curator/syndicate
	name = "Syndicate Curator"
	jobtype = /datum/job/curator

	//belt = /obj/item/modular_computer/pda/syndicate/no_deto

	shoes = /obj/item/clothing/shoes/jackboots/tall_default
	ears = /obj/item/radio/headset/headset_srv
	uniform = /obj/item/clothing/under/rank/civilian/util
	l_hand = /obj/item/storage/bag/books
	r_pocket = /obj/item/key/displaycase
	l_pocket = /obj/item/laser_pointer
	accessory = list(/obj/item/clothing/accessory/pocketprotector/full, /obj/item/clothing/accessory/permit/special/syndie_station)

	no_custom_backpack = TRUE
	backpack = /obj/item/storage/backpack/duffelbag/syndie
	satchel = /obj/item/storage/backpack/duffelbag/syndie
	duffelbag = /obj/item/storage/backpack/duffelbag/syndie
	box = /obj/item/storage/box/survival/syndie
	pda_slot = ITEM_SLOT_BELT
	backpack_contents = list(
		/obj/item/choice_beacon/hero = 1,
		/obj/item/soapstone = 1,
		/obj/item/barcodescanner = 1,
		/obj/item/syndicate_uplink/station=1
	)

/datum/outfit/job/curator/post_equip(mob/living/carbon/human/H, visualsOnly = FALSE, client/preference_source)
	..()

	if(visualsOnly)
		return

	H.grant_all_languages(source = LANGUAGE_CURATOR)
	H.remove_blocked_language(GLOB.all_languages, source=LANGUAGE_ALL)
