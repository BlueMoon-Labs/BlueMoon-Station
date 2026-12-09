GLOBAL_LIST_EMPTY(roundstart_prisoners)

/datum/job/prisoner
	title = "Prisoner"
	flag = PRISONER
	department_head = list("The Security Team")
	department_flag = CIVILIAN
	faction = "Station"
	total_positions = 6
	spawn_positions = 6
	supervisors = "the security team"
	random_spawns_possible = FALSE
	custom_spawn_text = "если вы НАЧАЛИ смену за заключённого, вы ОБЯЗАНЫ пройти к бригу для проведения процедуры заключения. Вам ЗАПРЕЩЕНО совершать побег без уведомления администрации, только если вашей жизни не угрожает опасность."
	alt_titles = list(
		"Prison Slut", // Сортировка по уровню опасности.
		"Security Slave",
		"Paw-Licking Prisoner",
		"Paw-Slut Prisoner",
		"Paw Slave Prisoner",
		"Protective Custody Prisoner",
		"Minimum Security Prisoner",
		"Low Security Prisoner",
		"High Security Prisoner",
		"Max Security Prisoner",
		"Supermax Security Prisoner"
		)

	outfit = /datum/outfit/job/prisoner
	plasma_outfit = /datum/outfit/plasmaman/prisoner

	display_order = JOB_DISPLAY_ORDER_PRISONER
	departments = DEPARTMENT_BITFLAG_SECURITY

	family_heirlooms = list(
		/obj/item/pen/blue
	)

	exclusive_mail_goodies = TRUE
	mail_goodies = list(
		/obj/effect/spawner/lootdrop/prison_contraband = 1
	)

/datum/job/prisoner/get_roundstart_spawn_point()
	return get_latejoin_spawn_point()

/datum/job/prisoner/after_spawn(mob/living/carbon/human/H, client/player_client, latejoin)
	. = ..()
	var/list/policies = CONFIG_GET(keyed_list/policy)
	var/policy = policies[POLICYCONFIG_JOB_PRISONER]
	if(policy)
		var/mob/found = (H?.client && H)
		to_chat(found, "<br><span class='userdanger'>!!READ THIS!!</span><br><span class='warning'>The following is server-specific policy configuration and overrides anything said above if conflicting.</span>")
		to_chat(found, "<br><br>")
		to_chat(found, "<span class='boldnotice'>[policy]</span>")
	if(!latejoin)
		GLOB.roundstart_prisoners += WEAKREF(H)

/datum/outfit/job/prisoner
	name = "Prisoner"
	jobtype = /datum/job/prisoner

	uniform = /obj/item/clothing/under/rank/prisoner
	shoes = /obj/item/clothing/shoes/sneakers/orange
	id = /obj/item/card/id/prisoner
	ears = /obj/item/radio/headset/headset_prisoner
	box = /obj/item/storage/box/survival/prisoner
	belt = null
