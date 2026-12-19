#define CARDCON_DEPARTMENT_SERVICE "Service"
#define CARDCON_DEPARTMENT_SECURITY "Security"
#define CARDCON_DEPARTMENT_MEDICAL "Medical"
#define CARDCON_DEPARTMENT_SUPPLY "Supply"
#define CARDCON_DEPARTMENT_SCIENCE "Science"
#define CARDCON_DEPARTMENT_LAW "Law"
#define CARDCON_DEPARTMENT_ENGINEERING "Engineering"
#define CARDCON_DEPARTMENT_COMMAND "Command"

/// The time since the last job opening was created
GLOBAL_VAR_INIT(time_last_changed_position, 0)

#define MAX_PRIORITY_JOB 5

/datum/mind
	var/dismissed_role
	var/dismissed_role_rehire_blocked = FALSE

/datum/computer_file/program/job_management
	filename = "plexagoncore"
	filedesc = "Кадровая служба Plexagon"
	category = PROGRAM_CATEGORY_CREW
	program_icon_state = "id"
	extended_desc = "Управление вакансиями, должностями и временным снятием сотрудников с постов."
	transfer_access = ACCESS_HEADS
	requires_ntnet = TRUE
	size = 4
	tgui_id = "NtosJobManager"
	program_icon = "address-book"
	usage_flags = PROGRAM_ON_COMPUTERS | PROGRAM_ON_TABLETS

	var/change_position_cooldown = 30
	//Jobs you cannot open new positions for
	var/list/blacklisted = list(
		"AI",
		"Assistant",
		"Prisoner",
		"Stowaway",
		"Cyborg",
		"Captain",
		"Head of Personnel",
		"Head of Security",
		"NanoTrasen Representative",
		"Chief Engineer",
		"Research Director",
		"Chief Medical Officer",
		"Quartermaster")

	//The scaling factor of max total positions in relation to the total amount of people on board the station in %
	var/max_relative_positions = 75

	//This is used to keep track of opened positions for jobs to allow instant closing
	//Assoc array: "JobName" = (int)<Opened Positions>
	var/list/opened_positions = list()

	var/list/sub_managers
	var/authed = FALSE
	var/minor = FALSE
	var/list/head_subordinates

/datum/computer_file/program/job_management/New()
	. = ..()
	change_position_cooldown = CONFIG_GET(number/id_console_jobslot_delay)
	// same logic in /datum/computer_file/program/card_mod
	sub_managers = list(
		"[ACCESS_HOP]" = list(
			"department" = list(CARDCON_DEPARTMENT_SERVICE, CARDCON_DEPARTMENT_COMMAND),
			"region" = 1,
			"head" = "Head of Personnel"
		),
		"[ACCESS_HOS]" = list(
			"department" = CARDCON_DEPARTMENT_SECURITY,
			"region" = 2,
			"head" = "Head of Security"
		),
		"[ACCESS_CMO]" = list(
			"department" = CARDCON_DEPARTMENT_MEDICAL,
			"region" = 3,
			"head" = "Chief Medical Officer"
		),
		"[ACCESS_RD]" = list(
			"department" = CARDCON_DEPARTMENT_SCIENCE,
			"region" = 4,
			"head" = "Research Director"
		),
		"[ACCESS_CE]" = list(
			"department" = CARDCON_DEPARTMENT_ENGINEERING,
			"region" = 5,
			"head" = "Chief Engineer"
		),
		"[ACCESS_QM]" = list(
			"department" = CARDCON_DEPARTMENT_SUPPLY,
			"region" = 6,
			"head" = "Quartermaster"
		)
	)

/datum/computer_file/program/job_management/proc/can_open_job(datum/job/job)
	if(job?.title in blacklisted)
		return FALSE
	if((job.total_positions <= length(GLOB.player_list) * (max_relative_positions / 100)))
		var/delta = (world.time / 10) - GLOB.time_last_changed_position
		if((change_position_cooldown < delta) || (opened_positions[job.title] < 0))
			return TRUE
	return FALSE


/datum/computer_file/program/job_management/proc/can_close_job(datum/job/job)
	if(job?.title in blacklisted)
		return FALSE
	if(job.total_positions > job.current_positions)
		var/delta = (world.time / 10) - GLOB.time_last_changed_position
		if((change_position_cooldown < delta) || (opened_positions[job.title] > 0))
			return TRUE
	return FALSE


/datum/computer_file/program/job_management/proc/update_authentication()
	authed = FALSE
	minor = FALSE
	head_subordinates = list()

	var/obj/item/card/id/user_id = computer?.GetID()
	if(!user_id)
		return

	if((ACCESS_CHANGE_IDS in user_id.access) || (ACCESS_CAPTAIN in user_id.access))
		authed = TRUE
		return

	var/list/head_types = list()
	for(var/access_text in sub_managers)
		var/list/info = sub_managers[access_text]
		var/access = text2num(access_text)
		if(access in user_id.access)
			head_types += info["head"]

	if(!length(head_types))
		return

	for(var/datum/job/job in SSjob.occupations)
		for(var/head in head_types)
			if(head in job.department_head)
				head_subordinates += job.title
				break

	authed = length(head_subordinates) > 0
	minor = authed

/datum/computer_file/program/job_management/proc/can_manage_job(job_title)
	if(!authed || !job_title || job_title == "Assistant")
		return FALSE
	if(!minor)
		return TRUE
	return job_title in head_subordinates

/datum/computer_file/program/job_management/proc/get_employee_id(mob/living/carbon/human/employee)
	if(!istype(employee))
		return
	return employee.get_idcard(FALSE)

/datum/computer_file/program/job_management/proc/set_employee_id_job(mob/living/carbon/human/employee, job_title)
	var/obj/item/card/id/employee_id = get_employee_id(employee)
	var/datum/job/job = SSjob.GetJob(job_title)
	if(!employee_id || !job)
		return FALSE

	employee_id.access -= get_all_centcom_access() + get_all_accesses()
	employee_id.access |= job.get_access()
	employee_id.assignment = job_title
	employee_id.custom_job = ""
	if(employee_id.registered_account)
		employee_id.registered_account.set_job(job)
	employee_id.update_label()
	employee_id.update_manifest()

	if(istype(employee.wear_id, /obj/item/modular_computer/pda))
		var/obj/item/modular_computer/pda/pda = employee.wear_id
		if(pda.stored_id == employee_id)
			pda.update_label(employee_id.registered_name, employee_id.get_assignment_name())
	return TRUE

/datum/computer_file/program/job_management/proc/change_employee_role(mob/living/carbon/human/employee, new_role)
	var/datum/job/new_job = SSjob.GetJob(new_role)
	if(!istype(employee) || !employee.mind || !new_job)
		return FALSE

	var/old_role = employee.mind.assigned_role
	if(old_role == new_role)
		set_employee_id_job(employee, new_role)
		return TRUE

	if(old_role)
		SSjob.FreeRole(old_role)
	new_job.current_positions++
	employee.mind.assigned_role = new_role
	employee.job = new_role
	set_employee_id_job(employee, new_role)
	return TRUE

/datum/computer_file/program/job_management/proc/put_employee_on_leave(mob/living/carbon/human/employee, permanent = FALSE)
	if(!istype(employee) || !employee.mind)
		return FALSE

	var/old_role = employee.mind.assigned_role
	var/datum/job/old_job = SSjob.GetJob(old_role)
	if(!old_job || old_role == "Assistant")
		return FALSE

	var/is_head = (old_role in GLOB.command_positions)
	if(is_head)
		permanent = TRUE

	employee.mind.dismissed_role = permanent ? null : old_role
	employee.mind.dismissed_role_rehire_blocked = is_head || permanent
	if(!change_employee_role(employee, "Assistant"))
		return FALSE

	var/message = is_head ? "Вы больше не занимаете командную должность и не сможете вернуться на неё в этой смене." : (permanent ? "Вы уволены с должности [old_role]." : "Вы временно сняты с должности [old_role]. Должность можно восстановить, пока на неё есть свободный слот.")
	to_chat(employee, span_warning(message))
	return TRUE

/datum/computer_file/program/job_management/proc/restore_employee(mob/living/carbon/human/employee)
	if(!istype(employee) || !employee.mind || !employee.mind.dismissed_role || employee.mind.dismissed_role_rehire_blocked)
		return FALSE

	var/old_role = employee.mind.dismissed_role
	var/datum/job/old_job = SSjob.GetJob(old_role)
	if(!old_job || !old_job.is_position_available())
		return FALSE

	employee.mind.dismissed_role = null
	employee.mind.dismissed_role_rehire_blocked = FALSE
	return change_employee_role(employee, old_role)

/datum/computer_file/program/job_management/proc/get_employee_by_ref(target_ref)
	var/mob/living/carbon/human/employee = locate(target_ref)
	if(!istype(employee) || !(employee in GLOB.player_list))
		return
	return employee

/datum/computer_file/program/job_management/proc/is_self_user(mob/user, obj/item/card/id/user_id)
	return istype(user, /mob/living/carbon/human) && user.mind && user_id?.registered_name == user.real_name

/datum/computer_file/program/job_management/ui_act(action, params, datum/tgui/ui)
	. = ..()
	if(.)
		return

	update_authentication()
	var/mob/user = usr
	var/obj/item/card/id/user_id = computer?.GetID()

	switch(action)
		if("PRG_self_leave", "PRG_self_resign")
			if(!is_self_user(user, user_id) || !user.mind || !GLOB.all_jobs_lookup[user.mind.assigned_role])
				return
			var/old_role = user.mind.assigned_role
			if(!put_employee_on_leave(user, action == "PRG_self_resign"))
				playsound(computer, 'sound/machines/terminal_error.ogg', 50, FALSE)
				return
			log_game("[key_name(user)] освободил должность [old_role] через кадровое приложение.")
			playsound(computer, 'sound/machines/terminal_prompt_deny.ogg', 50, FALSE)
			return TRUE
		if("PRG_self_return")
			if(!is_self_user(user, user_id) || !restore_employee(user))
				playsound(computer, 'sound/machines/terminal_error.ogg', 50, FALSE)
				return
			log_game("[key_name(user)] восстановил должность [user.mind.assigned_role] через кадровое приложение.")
			to_chat(user, span_notice("Вы восстановлены в должности [user.mind.assigned_role]."))
			playsound(computer, 'sound/machines/terminal_prompt_confirm.ogg', 50, FALSE)
			return TRUE
		if("PRG_fire", "PRG_restore")
			if(!authed)
				return
			var/mob/living/carbon/human/employee = get_employee_by_ref(params["target"])
			if(!employee || employee == user || !employee.mind)
				return
			var/target_role = employee.mind.dismissed_role || employee.mind.assigned_role
			if(!can_manage_job(target_role))
				playsound(computer, 'sound/machines/terminal_error.ogg', 50, FALSE)
				return
			if(action == "PRG_fire")
				if(!put_employee_on_leave(employee))
					return
				log_game("[key_name(user)] временно снял [key_name(employee)] с должности [target_role] через кадровое приложение.")
				playsound(computer, 'sound/machines/terminal_prompt_deny.ogg', 50, FALSE)
				return TRUE
			if(!employee.mind.dismissed_role || !restore_employee(employee))
				playsound(computer, 'sound/machines/terminal_error.ogg', 50, FALSE)
				return
			log_game("[key_name(user)] восстановил [key_name(employee)] в должности [employee.mind.assigned_role] через кадровое приложение.")
			to_chat(employee, span_notice("[key_name(user)] восстановил вас в должности [employee.mind.assigned_role]."))
			playsound(computer, 'sound/machines/terminal_prompt_confirm.ogg', 50, FALSE)
			return TRUE
		if("PRG_open_job")
			if(!authed)
				return
			var/edit_job_target = params["target"]
			var/datum/job/j = SSjob.GetJob(edit_job_target)
			if(!j || !can_open_job(j))
				return
			if(opened_positions[edit_job_target] >= 0)
				GLOB.time_last_changed_position = world.time / 10
			j.total_positions++
			opened_positions[edit_job_target]++
			log_game("[key_name(usr)] opened a [j.title] job position, for a total of [j.total_positions] open job slots.")
			playsound(computer, 'sound/machines/terminal_prompt_confirm.ogg', 50, FALSE)
			return TRUE
		if("PRG_close_job")
			if(!authed)
				return
			var/edit_job_target = params["target"]
			var/datum/job/j = SSjob.GetJob(edit_job_target)
			if(!j || !can_close_job(j))
				return
			//Allow instant closing without cooldown if a position has been opened before
			if(opened_positions[edit_job_target] <= 0)
				GLOB.time_last_changed_position = world.time / 10
			j.total_positions--
			opened_positions[edit_job_target]--
			log_game("[key_name(usr)] closed a [j.title] job position, leaving [j.total_positions] open job slots.")
			playsound(computer, 'sound/machines/terminal_prompt_confirm.ogg', 50, FALSE)
			return TRUE
		if("PRG_priority")
			if(!authed)
				return
			var/priority_target = params["target"]
			var/datum/job/j = SSjob.GetJob(priority_target)
			if(!j || (j?.title in blacklisted))
				return
			if(j.total_positions <= j.current_positions)
				return
			if(j in SSjob.prioritized_jobs)
				SSjob.prioritized_jobs -= j
			else
				if(length(SSjob.prioritized_jobs) < MAX_PRIORITY_JOB)
					SSjob.prioritized_jobs += j
				else
					computer.say("Ошибка: по протоколам ЦК нельзя держать больше [MAX_PRIORITY_JOB] приоритетных вакансий.")
			playsound(computer, 'sound/machines/terminal_prompt_confirm.ogg', 50, FALSE)
			return TRUE


/datum/computer_file/program/job_management/ui_data(mob/user)
	var/list/data = get_header_data()
	. = data

	update_authentication()

	data["authed"] = authed
	data["self"] = list()
	if(istype(user, /mob/living/carbon/human) && user.mind)
		var/obj/item/card/id/user_id = computer?.GetID()
		if(is_self_user(user, user_id))
			data["self"] = list(
				"name" = user.real_name,
				"job" = user.mind.assigned_role,
				"return_role" = user.mind.dismissed_role,
				"is_head" = (user.mind.assigned_role in GLOB.command_positions),
				"can_leave" = !!GLOB.all_jobs_lookup[user.mind.assigned_role] && user.mind.assigned_role != "Assistant",
				"can_return" = !!user.mind.dismissed_role && !user.mind.dismissed_role_rehire_blocked,
			)

	data["employees"] = list()
	if(!authed)
		return

	for(var/mob/living/carbon/human/employee in GLOB.player_list)
		if(employee == user || !employee.mind || employee.mind.has_antag_datum(/datum/antagonist))
			continue
		var/employee_role = employee.mind.dismissed_role || employee.mind.assigned_role
		if(!can_manage_job(employee_role))
			continue
		data["employees"] += list(list(
			"ref" = REF(employee),
			"name" = employee.real_name,
			"job" = employee.mind.dismissed_role ? "Уволен: [employee.mind.dismissed_role]" : employee.mind.assigned_role,
			"can_fire" = !employee.mind.dismissed_role,
			"can_restore" = !!employee.mind.dismissed_role && !employee.mind.dismissed_role_rehire_blocked,
		))

	var/list/pos = list()
	for(var/j in SSjob.occupations)
		var/datum/job/job = j
		if(job.title in blacklisted)
			continue
		if(minor && !(job.title in head_subordinates))
			continue

		pos += list(list(
			"title" = job.title,
			"current" = job.current_positions,
			"total" = job.total_positions,
			"status_open" = authed ? can_open_job(job) : FALSE,
			"status_close" = authed ? can_close_job(job) : FALSE,
		))
	data["slots"] = pos
	var/delta = round(change_position_cooldown - ((world.time / 10) - GLOB.time_last_changed_position), 1)
	data["cooldown"] = delta < 0 ? 0 : delta
	var/list/priority = list()
	for(var/j in SSjob.prioritized_jobs)
		var/datum/job/job = j
		priority += job.title
	data["prioritized"] = priority
	data["priorityLimit"] = MAX_PRIORITY_JOB

#undef CARDCON_DEPARTMENT_SERVICE
#undef CARDCON_DEPARTMENT_SECURITY
#undef CARDCON_DEPARTMENT_MEDICAL
#undef CARDCON_DEPARTMENT_SCIENCE
#undef CARDCON_DEPARTMENT_LAW
#undef CARDCON_DEPARTMENT_SUPPLY
#undef CARDCON_DEPARTMENT_ENGINEERING
#undef CARDCON_DEPARTMENT_COMMAND

#undef MAX_PRIORITY_JOB
