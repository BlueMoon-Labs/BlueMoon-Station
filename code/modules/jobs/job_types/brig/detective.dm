/datum/job/detective
	title = "Detective"
	flag = DETECTIVE
	auto_deadmin_role_flags = DEADMIN_POSITION_SECURITY
	department_head = list("Head of Security")
	department_flag = ENGSEC
	faction = "Station"
	total_positions = 1
	spawn_positions = 1
	supervisors = "the head of security"
	selection_color = "#c02f2f"
	minimal_player_age = 7
	exp_requirements = 3000
	exp_type = EXP_TYPE_CREW
	alt_titles = list(
		"AC Recon Agent",
		"Cinder Dick",
		"Cooperate Auditor",
		"Forensic Investigator",
		"Forensics Scientist",
		"Forensics Technician",
		"Gumshoe",
		"Paw-Licking Detective",
		"Paw-Slut Detective",
		"Paw Slave Detective",
		"Private Eye",
		"Private Investigator",
		"Prosecutor",
		"SAARE Inspector",
		"Survey Specialist",
		"Safeguard Investigator",
		"Slutective",
		"Stalker",
		"Studective"
		)

	outfit = /datum/outfit/job/detective
	departments = DEPARTMENT_BITFLAG_SECURITY
	plasma_outfit = /datum/outfit/plasmaman/detective
	considered_combat_role = TRUE

	access = list(ACCESS_SECURITY, ACCESS_SEC_DOORS, ACCESS_FORENSICS_LOCKERS, ACCESS_MORGUE, ACCESS_MAINT_TUNNELS, ACCESS_COURT, ACCESS_BRIG, ACCESS_WEAPONS, ACCESS_MINERAL_STOREROOM, ACCESS_PRODUCTION_SECURITY)
	minimal_access = list(ACCESS_SECURITY, ACCESS_SEC_DOORS, ACCESS_FORENSICS_LOCKERS, ACCESS_MORGUE, ACCESS_MAINT_TUNNELS, ACCESS_COURT, ACCESS_BRIG, ACCESS_WEAPONS, ACCESS_MINERAL_STOREROOM, ACCESS_PRODUCTION_SECURITY)
	paycheck = PAYCHECK_MEDIUM
	paycheck_department = ACCOUNT_SEC

	mind_traits = list(TRAIT_LAW_ENFORCEMENT_METABOLISM)

	display_order = JOB_DISPLAY_ORDER_DETECTIVE
	blacklisted_quirks = list(/datum/quirk/mute, /datum/quirk/brainproblems, /datum/quirk/nonviolent, /datum/quirk/blindness, /datum/quirk/monophobia, /datum/quirk/onelife)
	threat = 1

	family_heirlooms = list(
		/obj/item/reagent_containers/food/drinks/flask/det
	)

	mail_goodies = list(
		/obj/item/storage/fancy/cigarettes = 25,
		/obj/item/ammo_box/c38 = 25,
		/obj/item/ammo_box/c38/dumdum = 5,
		/obj/item/ammo_box/c38/hotshot = 5,
		/obj/item/ammo_box/c38/iceblox = 5,
		/obj/item/ammo_box/c38/match = 5,
		/obj/item/ammo_box/c38/trac = 5,
		/obj/item/storage/belt/holster/full = 1 // detective/full
	)

/datum/outfit/job/detective
	name = "Detective"
	jobtype = /datum/job/detective

	belt = /obj/item/modular_computer/pda/detective
	ears = /obj/item/radio/headset/headset_sec/alt
	glasses = /obj/item/clothing/glasses/hud/security/sunglasses/aviators
	uniform = /obj/item/clothing/under/rank/security/detective
	neck = /obj/item/clothing/neck/tie/black
	shoes = /obj/item/clothing/shoes/laceup
	suit = /obj/item/clothing/suit/det_suit
	gloves = /obj/item/clothing/gloves/color/black/forensic
	head = /obj/item/clothing/head/fedora/det_hat
	l_pocket = /obj/item/toy/crayon/white
	r_pocket = /obj/item/lighter
	backpack_contents = list(
		/obj/item/storage/box/evidence,
		/obj/item/detective_scanner,
		/obj/item/storage/ifak,
		/obj/item/storage/box/sec_kit,
		/obj/item/melee/classic_baton,
		/obj/item/stamp/security)
	mask = /obj/item/clothing/mask/cigarette

	backpack = /obj/item/storage/backpack/detective //BLUEMOON add
	satchel = /obj/item/storage/backpack/satchel/detective //BLUEMOON add
	duffelbag = /obj/item/storage/backpack/duffelbag/detective //BLUEMOON add

	implants = list(/obj/item/implant/mindshield)
	accessory = list(/obj/item/clothing/accessory/permit/special/security)

	chameleon_extras = list(/obj/item/gun/ballistic/revolver/detective, /obj/item/clothing/glasses/sunglasses)

/datum/outfit/job/detective/syndicate
	name = "Syndicate Detective"
	jobtype = /datum/job/detective

	//belt = /obj/item/modular_computer/pda/syndicate/no_deto

	ears = /obj/item/radio/headset/headset_sec/alt
	uniform = /obj/item/clothing/under/rank/security/officer/util
	neck = /obj/item/clothing/neck/tie/black
	shoes = /obj/item/clothing/shoes/jackboots/tall_default
	suit = /obj/item/clothing/suit/det_suit
	gloves = /obj/item/clothing/gloves/combat
	head = /obj/item/clothing/head/fedora/det_hat
	l_pocket = /obj/item/toy/crayon/white
	r_pocket = /obj/item/lighter
	backpack_contents = list(
		/obj/item/storage/box/evidence,
		/obj/item/detective_scanner,
		/obj/item/storage/ifak,
		/obj/item/storage/box/sec_kit,
		/obj/item/melee/classic_baton,
		/obj/item/stamp/security,
		/obj/item/syndicate_uplink/station
		)
	mask = /obj/item/clothing/mask/cigarette/cigar/havana

	no_custom_backpack = TRUE
	backpack = /obj/item/storage/backpack/duffelbag/syndie/ammo
	satchel = /obj/item/storage/backpack/duffelbag/syndie/ammo
	duffelbag = /obj/item/storage/backpack/duffelbag/syndie/ammo
	box = /obj/item/storage/box/survival/syndie
	accessory = list(/obj/item/clothing/accessory/permit/special/security, /obj/item/clothing/accessory/permit/special/syndie_station)
	pda_slot = ITEM_SLOT_BELT

/datum/outfit/job/detective/post_equip(mob/living/carbon/human/H, visualsOnly = FALSE, client/preference_source)
	..()
	var/obj/item/clothing/mask/cigarette/cig = H.wear_mask
	if(istype(cig)) //Some species specfic changes can mess this up (plasmamen)
		cig.light("")

	if(visualsOnly)
		return

