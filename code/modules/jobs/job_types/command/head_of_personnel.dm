/datum/job/hop
	title = "Head of Personnel"
	flag = HOP
	auto_deadmin_role_flags = DEADMIN_POSITION_HEAD
	department_head = list("Captain")
	department_flag = CIVILIAN
	head_announce = list(RADIO_CHANNEL_SERVICE)
	faction = "Station"
	total_positions = 1
	spawn_positions = 1
	supervisors = "the captain"
	selection_color = "#3a8529"
	req_admin_notify = 1
	minimal_player_age = 35
	exp_requirements = 180
	exp_type = EXP_TYPE_CREW
	exp_type_department = EXP_TYPE_SERVICE
	considered_combat_role = TRUE
	custom_spawn_text = "не оставляйте консоль залогиненной! Следите за количеством членов экипажа, открывая и закрывая слоты по необходимости. ВСЕГДА уточняйте у глав отделов о выдаче доступа посторонним. Вы - первый в очереди на пост ВрИО капитана."
	alt_titles = list(
		"Personnel Manager of Syndicate", //Синди выше, для удобства
		"Assistant Site Director",
		"Captain Attachment",
		"Chief of Staff",
		"Chief Resource Officer",
		"Crew Resource Officer",
		"Crew Supervisor",
		"Employment Officer",
		"Executive Officer",
		"Head Hunter",
		"Head of Cumdumps",
		"Head of Paws",
		"Head of Slutty Personnel",
		"Head of Stations Pets",
		"Headgiver to Personnel",
		"Headpat of Personnel",
		"HR Manager",
		"Human Resources Manager",
		"Paw-Licking Head of Personnel",
		"Paw-Slut Head of Personnel",
		"Paw Slave Head of Personnel",
		"Personnel Director",
		"Personnel Manager",
		"Records Administrator",
		"Staff Administrator"
		)

	outfit = /datum/outfit/job/hop
	departments = DEPARTMENT_BITFLAG_COMMAND | DEPARTMENT_BITFLAG_SERVICE
	plasma_outfit = /datum/outfit/plasmaman/hop

	access = list(ACCESS_SECURITY, ACCESS_SEC_DOORS, ACCESS_COURT, ACCESS_WEAPONS,
						ACCESS_MEDICAL, ACCESS_ENGINE, ACCESS_CHANGE_IDS, ACCESS_AI_UPLOAD, ACCESS_EVA, ACCESS_HEADS,
						ACCESS_ALL_PERSONAL_LOCKERS, ACCESS_MAINT_TUNNELS, ACCESS_BAR, ACCESS_JANITOR, ACCESS_CONSTRUCTION, ACCESS_MORGUE,
						ACCESS_CREMATORIUM, ACCESS_KITCHEN, ACCESS_HYDROPONICS, ACCESS_LAWYER,
						ACCESS_THEATRE, ACCESS_CHAPEL_OFFICE, ACCESS_LIBRARY, ACCESS_RESEARCH, ACCESS_VAULT,
						ACCESS_HOP, ACCESS_RC_ANNOUNCE, ACCESS_KEYCARD_AUTH, ACCESS_GATEWAY, ACCESS_PRODUCTION_SERVICE)
	minimal_access = list(ACCESS_SECURITY, ACCESS_SEC_DOORS, ACCESS_COURT, ACCESS_WEAPONS,
						ACCESS_MEDICAL, ACCESS_ENGINE, ACCESS_CHANGE_IDS, ACCESS_AI_UPLOAD, ACCESS_EVA, ACCESS_HEADS,
						ACCESS_ALL_PERSONAL_LOCKERS, ACCESS_MAINT_TUNNELS, ACCESS_BAR, ACCESS_JANITOR, ACCESS_CONSTRUCTION, ACCESS_MORGUE,
						ACCESS_CREMATORIUM, ACCESS_KITCHEN, ACCESS_HYDROPONICS, ACCESS_LAWYER,
						ACCESS_THEATRE, ACCESS_CHAPEL_OFFICE, ACCESS_LIBRARY, ACCESS_RESEARCH, ACCESS_VAULT,
						ACCESS_HOP, ACCESS_RC_ANNOUNCE, ACCESS_KEYCARD_AUTH, ACCESS_GATEWAY, ACCESS_PRODUCTION_SERVICE)
	paycheck = PAYCHECK_COMMAND
	paycheck_department = ACCOUNT_SRV
	bounty_types = CIV_JOB_RANDOM

	display_order = JOB_DISPLAY_ORDER_HEAD_OF_PERSONNEL

	blacklisted_quirks = list(/datum/quirk/mute, /datum/quirk/brainproblems, /datum/quirk/prosopagnosia, /datum/quirk/insanity, /datum/quirk/illiterate)
	threat = 2

	family_heirlooms = list(
		/obj/item/reagent_containers/food/drinks/trophy/silver_cup
	)

	mail_goodies = list(
		/obj/item/card/id/silver = 10,
		/obj/item/stack/sheet/bone = 5
	)

/datum/outfit/job/hop
	name = "Head of Personnel"
	jobtype = /datum/job/hop
	glasses = /obj/item/clothing/glasses/hud/skills
	id = /obj/item/card/id/silver
	belt = /obj/item/modular_computer/pda/heads/hop
	ears = /obj/item/radio/headset/heads/hop
	uniform = /obj/item/clothing/under/rank/civilian/head_of_personnel
	shoes = /obj/item/clothing/shoes/sneakers/brown
	head = /obj/item/clothing/head/hopcap
	backpack_contents = list(/obj/item/storage/box/ids=1, /obj/item/modular_computer/tablet/preset/advanced/command = 1, /obj/item/paper/guides/economy = 1, /obj/item/paper/guides/economy/budget = 1)
	box = /obj/item/storage/box/survival/command
	r_pocket = /obj/item/folder/biscuit/confidential/spare_id_safe_code
	accessory = list(/obj/item/clothing/accessory/permit/special/head_of_personnel)

	chameleon_extras = list(/obj/item/gun/energy/e_gun, /obj/item/stamp/hop)

/datum/outfit/job/hop/syndicate
	name = "Syndicate Head of Personnel"
	jobtype = /datum/job/hop

	//belt = /obj/item/modular_computer/pda/syndicate/no_deto

	neck = /obj/item/clothing/neck/cloak/syndiecap
	ears = /obj/item/radio/headset/heads/hop
	uniform = /obj/item/clothing/under/rank/captain/util
	shoes = /obj/item/clothing/shoes/jackboots/tall_default
	head = /obj/item/clothing/head/hopcap
	glasses = /obj/item/clothing/glasses/hud/skills

	no_custom_backpack = TRUE
	backpack = /obj/item/storage/backpack/duffelbag/syndie
	satchel = /obj/item/storage/backpack/duffelbag/syndie
	duffelbag = /obj/item/storage/backpack/duffelbag/syndie
	box = /obj/item/storage/box/survival/syndie
	pda_slot = ITEM_SLOT_BELT
	backpack_contents = list(/obj/item/storage/box/ids=1,/obj/item/syndicate_uplink/station=1,\
		/obj/item/melee/classic_baton/telescopic=1, /obj/item/modular_computer/tablet/preset/advanced/command = 1)
	accessory = list(/obj/item/clothing/accessory/permit/special/head_of_personnel, /obj/item/clothing/accessory/permit/special/syndie_station)

//only pet worth reviving
/datum/job/hop/get_mail_goodies(mob/recipient)
	. = ..()
	// Strange Reagent if the pet is dead.
	for(var/mob/living/simple_animal/pet/dog/corgi/Ian/staff_pet in GLOB.dead_mob_list)
		. += list(/datum/reagent/medicine/strange_reagent = 20)
		break
