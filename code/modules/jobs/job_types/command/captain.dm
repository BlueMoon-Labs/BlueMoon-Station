/datum/job/captain
	title = "Captain"
	flag = CAPTAIN
	auto_deadmin_role_flags = DEADMIN_POSITION_HEAD|DEADMIN_POSITION_SECURITY //:eyes:
	department_head = list("CentCom")
	department_flag = ENGSEC
	faction = "Station"
	total_positions = 1
	spawn_positions = 1
	supervisors = "Nanotrasen officials and Space law"
	selection_color = "#aac1ee"
	req_admin_notify = 1
	minimal_player_age = 36
	exp_requirements = 300
	exp_type = EXP_TYPE_COMMAND
	exp_type_department = EXP_TYPE_COMMAND
	considered_combat_role = TRUE
	custom_spawn_text = "не забывайте о том, что ваша запасная карта должна находиться на территории мостика. И <b>прошу</b>, не переименовывайте станцию во что-нибудь похабное..."
	alt_titles = list(
		"Admiral",
		"Cap-Slut",
		"Catpain",
		"Chief Command",
		"Chief Executive Officer",
		"Chief Paw Licker",
		"Chief Paw-Slut",
		"Chief Paw Slave",
		"Cockpitain",
		"Colony Overseer",
		"Commanding Officer",
		"Condom",
		"Consul",
		"Cuntpitain",
		"Facility Director",
		"Grey Cardinals",
		"Head of Command",
		"Master of Paws",
		"Sectorial Commander",
		"Senator",
		"Site Director",
		"Site Manager",
		"Station Commander",
		"Station Director",
		"Station Leader",
		"Station Master",
		"Station Mistress",
		"Station Overseer",
		"Stationmaster",
		"Gubernator"
		)

	outfit = /datum/outfit/job/captain
	plasma_outfit = /datum/outfit/plasmaman/captain

	access = list() 			//See get_access()
	minimal_access = list() 	//See get_access()

	paycheck = PAYCHECK_COMMAND
	paycheck_department = ACCOUNT_SEC

	display_order = JOB_DISPLAY_ORDER_CAPTAIN
	departments = DEPARTMENT_BITFLAG_COMMAND

	mind_traits = list(TRAIT_FENCER, TRAIT_CAPTAIN_METABOLISM, TRAIT_DISK_VERIFIER)

	blacklisted_quirks = list(/datum/quirk/mute, /datum/quirk/brainproblems, /datum/quirk/insanity, /datum/quirk/blindness, /datum/quirk/illiterate, /datum/quirk/onelife)
	threat = 5

	family_heirlooms = list(
		/obj/item/reagent_containers/food/drinks/flask/gold,
		/obj/item/toy/figure/captain
	)

	mail_goodies = list(
		/obj/item/clothing/mask/cigarette/cigar/havana = 20,
		/obj/item/storage/fancy/cigarettes/cigars/havana = 15,
		/obj/item/reagent_containers/food/drinks/bottle/champagne = 10
	)

/datum/job/captain/after_spawn(mob/living/spawned, client/player_client, latejoin = FALSE)
	. = ..()
	if(!latejoin && ishuman(spawned))
		var/obj/item/book/manual/ai_handbook/guide = new(spawned)
		if(!spawned.equip_to_slot_if_possible(guide, ITEM_SLOT_BACKPACK, disable_warning = TRUE))
			spawned.put_in_hands(guide)

/datum/job/captain/get_access()
	return get_all_accesses()

/datum/job/captain/announce(mob/living/carbon/human/H)
	..()
	var/displayed_rank = H.client?.prefs?.alt_titles_preferences[title]
	if(!displayed_rank)	//Default to Captain
		displayed_rank = "Капитан"
	SSticker.OnRoundstart(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(announce_captain_arrival), displayed_rank, H.nameless ? null : H.real_name))

/datum/outfit/job/captain
	name = "Captain"
	jobtype = /datum/job/captain

	id = /obj/item/card/id/gold
	belt = /obj/item/modular_computer/pda/heads/captain
	glasses = /obj/item/clothing/glasses/hud/security/sunglasses
	ears = /obj/item/radio/headset/heads/captain/alt
	gloves = /obj/item/clothing/gloves/color/captain
	uniform =  /obj/item/clothing/under/rank/captain
	suit = /obj/item/clothing/suit/armor/vest/capcarapace
	shoes = /obj/item/clothing/shoes/laceup
	head = /obj/item/clothing/head/caphat

	backpack_contents = list( /obj/item/station_charter=1, /obj/item/modular_computer/tablet/preset/advanced/command=1, /obj/item/stamp/command=1)
	box = /obj/item/storage/box/survival/command

	backpack = /obj/item/storage/backpack/captain
	satchel = /obj/item/storage/backpack/satchel/cap
	duffelbag = /obj/item/storage/backpack/duffelbag/captain

	implants = list(/obj/item/implant/mindshield)
	accessory = list(/obj/item/clothing/accessory/medal/gold/captain, /obj/item/clothing/accessory/permit/special/captain)

	chameleon_extras = list(/obj/item/gun/energy/e_gun, /obj/item/stamp/captain)

/datum/outfit/job/captain/syndicate
	name = "Syndicate Captain"
	jobtype = /datum/job/captain

	belt = /obj/item/modular_computer/pda/syndicate/no_deto

	glasses = /obj/item/clothing/glasses/hud/security/sunglasses
	ears = /obj/item/radio/headset/heads/captain/alt
	neck = /obj/item/clothing/neck/cloak/syndieadm
	gloves = /obj/item/clothing/gloves/color/captain
	uniform = /obj/item/clothing/under/rank/captain/util
	suit = /obj/item/clothing/suit/toggle/captains_parade/syndicate
	shoes = /obj/item/clothing/shoes/jackboots/tall_default
	head = /obj/item/clothing/head/HoS/syndicate

	no_custom_backpack = TRUE
	backpack = /obj/item/storage/backpack/duffelbag/syndie
	satchel = /obj/item/storage/backpack/duffelbag/syndie
	duffelbag = /obj/item/storage/backpack/duffelbag/syndie
	box = /obj/item/storage/box/survival/syndie
	pda_slot = ITEM_SLOT_BELT
	backpack_contents = list(/obj/item/melee/classic_baton/telescopic=1, /obj/item/station_charter=1,/obj/item/syndicate_uplink/station=1)
	accessory = list(/obj/item/clothing/accessory/medal/gold/captain, /obj/item/clothing/accessory/permit/special/captain, /obj/item/clothing/accessory/permit/special/syndie_station)

/datum/outfit/job/captain/hardsuit
	name = "Captain (Hardsuit)"

	mask = /obj/item/clothing/mask/gas/sechailer
	suit = /obj/item/clothing/suit/space/hardsuit/captain
	suit_store = /obj/item/tank/internals/oxygen
