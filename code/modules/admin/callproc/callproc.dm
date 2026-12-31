/client/proc/callproc()
	set category = "Debug.6) Tweak"
	set name = "Advanced ProcCall"
	set waitfor = FALSE
	callproc_blocking()

/client/proc/callproc_blocking(list/get_retval)
	if(!check_rights(R_DEBUG))
		return
	var/datum/admins/action_holder = holder

	var/datum/target
	var/targetselected = FALSE
	var/returnval

	switch(tgui_alert(usr, "Процедура принадлежит объекту?", null, list("Да", "Нет")))
		if(null)
			return
		if("Да")
			targetselected = TRUE
			var/list/value = vv_get_value(default_class = VV_ATOM_REFERENCE, classes = list(VV_ATOM_REFERENCE, VV_DATUM_REFERENCE, VV_MOB_REFERENCE, VV_CLIENT, VV_MARKED_DATUM, VV_TEXT_LOCATE, VV_PROCCALL_RETVAL))
			if (!value["class"] || !value["value"])
				return
			target = value["value"]
			if(!istype(target))
				to_chat(usr, "<span class='danger'>Invalid target.</span>", confidential = TRUE)
				return
		if("Нет")
			target = null
			targetselected = FALSE

	var/procpath = tgui_input_text(usr, "Путь процедуры, например /proc/fake_blood:", "Путь", null, trim_input = FALSE)
	if(!procpath)
		return

	//strip away everything but the proc name
	var/list/proclist = splittext(procpath, "/")
	if (!length(proclist))
		return

	var/procname = proclist[proclist.len]
	var/proctype = ("verb" in proclist) ? "verb" :"proc"

	if(targetselected)
		if(!hascall(target, procname))
			to_chat(usr, "<span class='warning'>Error: callproc(): type [target.type] has no [proctype] named [procpath].</span>", confidential = TRUE)
			return
	else
		procpath = "/[proctype]/[procname]"
		if(!text2path(procpath))
			to_chat(usr, "<span class='warning'>Error: callproc(): [procpath] does not exist.</span>", confidential = TRUE)
			return

	var/list/lst = get_callproc_args()
	if(!lst || !action_holder?.can_continue_admin_action(src, R_DEBUG))
		return

	if(targetselected)
		if(!target)
			to_chat(usr, "<font color='red'>Error: callproc(): owner of proc no longer exists.</font>", confidential = TRUE)
			return
		var/msg = "[key_name(src)] called [target]'s [procname]() with [lst.len ? "the arguments [list2params(lst)]":"no arguments"]."
		log_admin(msg)
		message_admins(msg) //Proccall announce removed.
		admin_ticket_log(target, msg)
		returnval = WrapAdminProcCall(target, procname, lst) // Pass the lst as an argument list to the proc
	else
		//this currently has no hascall protection. wasn't able to get it working.
		log_admin("[key_name(src)] called [procname]() with [lst.len ? "the arguments [list2params(lst)]":"no arguments"].")
		message_admins("[key_name(src)] called [procname]() with [lst.len ? "the arguments [list2params(lst)]":"no arguments"].") //Proccall announce removed.
		returnval = WrapAdminProcCall(GLOBAL_PROC, procname, lst) // Pass the lst as an argument list to the proc
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Advanced ProcCall") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
	if(get_retval)
		get_retval += returnval
	. = get_callproc_returnval(returnval, procname)
	if(.)
		to_chat(usr, ., confidential = TRUE)

GLOBAL_VAR(AdminProcCaller)
GLOBAL_PROTECT(AdminProcCaller)
GLOBAL_VAR_INIT(AdminProcCallCount, 0)
GLOBAL_PROTECT(AdminProcCallCount)
GLOBAL_VAR(LastAdminCalledTargetRef)
GLOBAL_PROTECT(LastAdminCalledTargetRef)
GLOBAL_VAR(LastAdminCalledTarget)
GLOBAL_PROTECT(LastAdminCalledTarget)
GLOBAL_VAR(LastAdminCalledProc)
GLOBAL_PROTECT(LastAdminCalledProc)

// Проверяет аргументы, которые вызываемый прок может сохранить для отложенного запуска.
/proc/admin_proc_arguments_have_callback(list/arguments)
	if(!length(arguments))
		return FALSE
	var/list/pending = list(arguments)
	var/list/seen = list()
	seen[arguments] = TRUE
	for(var/index = 1; index <= length(pending); index++)
		var/list/current = pending[index]
		for(var/key in current)
			var/value = IS_VALID_ASSOC_KEY(key) ? current[key] : null
			if(istype(key, /datum/callback) || istype(value, /datum/callback))
				return TRUE
			if(islist(key) && !seen[key])
				seen[key] = TRUE
				pending += list(key)
			if(islist(value) && !seen[value])
				seen[value] = TRUE
				pending += list(value)
	return FALSE

// Проверяет права перед динамическим вызовом административной процедуры.
/proc/WrapAdminProcCall(datum/target, procname, list/arguments)
	var/static/list/restricted_global_procs = list(
		"callasync", "___callbacknew", "___callbackvarset",
		"gear_crypto", "gear_ckey_id", "gear_ckey_from_id", "initialize_global_whitelist_cache",
	)
	var/proc_text = "[procname]"
	var/proc_name = copytext(proc_text, findlasttext(proc_text, "/") + 1)
	var/lower_proc_name = lowertext(proc_name)
	if(target == GLOBAL_PROC && (lower_proc_name in restricted_global_procs))
		to_chat(usr, span_warning("Прямой вызов [html_encode(proc_name)]() через административные инструменты запрещён."), confidential = TRUE)
		return
	if(target && lower_proc_name == "del")
		to_chat(usr, span_warning("Вызов Del() через административные инструменты запрещён."), confidential = TRUE)
		return

	if(target != GLOBAL_PROC && !target.CanProcCall(proc_name))
		to_chat(usr, span_warning("Вызов [target.type]/proc/[html_encode(proc_name)] запрещён."), confidential = TRUE)
		return
	if(admin_proc_arguments_have_callback(arguments))
		to_chat(usr, span_warning("Нельзя передавать колбэки в аргументах административного вызова."), confidential = TRUE)
		return
	var/current_caller = GLOB.AdminProcCaller
	var/ckey = usr?.client?.ckey || current_caller
	if(!ckey)
		return

	if(current_caller && current_caller != ckey)
		// hey kev i removed the sleep here because it blocks this proc
		to_chat(usr, "<span class='adminnotice'>Another set of admin called procs are still running. Try again later.</span>", confidential = TRUE)
		return

	GLOB.LastAdminCalledProc = proc_name
	if(target != GLOBAL_PROC)
		GLOB.LastAdminCalledTargetRef = REF(target)
	GLOB.AdminProcCaller = ckey
	++GLOB.AdminProcCallCount
	var/exception/call_error
	try
		var/call_proc = target == GLOBAL_PROC ? proc_name : procname
		. = world.WrapAdminProcCall(target, call_proc, arguments)
	catch(var/exception/error)
		call_error = error
	if(--GLOB.AdminProcCallCount == 0)
		GLOB.AdminProcCaller = null
	if(call_error)
		throw call_error

//adv proc call this, ya nerds
/world/proc/WrapAdminProcCall(datum/target, procname, list/arguments)
	if(target == GLOBAL_PROC)
		return call("/proc/[procname]")(arglist(arguments))
	else if(target != world)
		return call(target, procname)(arglist(arguments))
	else
		log_admin("[key_name(usr)] attempted to call world/proc/[procname] with arguments: [english_list(arguments)]")

/proc/IsAdminAdvancedProcCall(include_unattributed = FALSE)
	// Some background callbacks inherit a numeric usr; ?. only guards null.
	if(ismob(usr) && usr.client)
		return GLOB.AdminProcCaller == usr.client.ckey
	return include_unattributed && GLOB.AdminProcCallCount > 0

/client/proc/callproc_datum(datum/A as null|area|mob|obj|turf)
	set category = "Debug.6) Tweak"
	set name = "Atom ProcCall"
	set waitfor = FALSE

	if(!check_rights(R_DEBUG))
		return
	var/datum/admins/action_holder = holder

	var/procname = tgui_input_text(usr, "Имя процедуры, например fake_blood:", "Процедура", null, trim_input = FALSE)
	if(!procname)
		return
	if(!hascall(A,procname))
		to_chat(usr, "<font color='red'>Error: callproc_datum(): type [A.type] has no proc named [procname].</font>", confidential = TRUE)
		return
	var/list/lst = get_callproc_args()
	if(!lst || !action_holder?.can_continue_admin_action(src, R_DEBUG))
		return

	if(!A || !IsValidSrc(A))
		to_chat(usr, "<span class='warning'>Error: callproc_datum(): owner of proc no longer exists.</span>", confidential = TRUE)
		return
	log_admin("[key_name(src)] called [A]'s [procname]() with [lst.len ? "the arguments [list2params(lst)]":"no arguments"].")
	var/msg = "[key_name(src)] called [A]'s [procname]() with [lst.len ? "the arguments [list2params(lst)]":"no arguments"]."
	message_admins(msg)
	admin_ticket_log(A, msg)
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Atom ProcCall") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

	var/returnval = WrapAdminProcCall(A, procname, lst) // Pass the lst as an argument list to the proc
	. = get_callproc_returnval(returnval,procname)
	if(.)
		to_chat(usr, ., confidential = TRUE)

/client/proc/get_callproc_args()
	var/argnum = tgui_input_number(usr, "Количество аргументов:", "Количество", 0)
	if(isnull(argnum))
		return

	. = list()
	var/list/named_args = list()
	while(argnum--)
		var/named_arg = tgui_input_text(usr, "Оставьте поле пустым для позиционного аргумента. Позиционные аргументы обрабатываются перед именованными.", "Именованный аргумент", trim_input = FALSE)
		var/value = vv_get_value(restricted_classes = list(VV_RESTORE_DEFAULT))
		if (!value["class"])
			return
		if(named_arg)
			named_args[named_arg] = value["value"]
		else
			. += value["value"]
	if(LAZYLEN(named_args))
		. += named_args

/client/proc/get_callproc_returnval(returnval,procname)
	. = ""
	if(islist(returnval))
		var/list/returnedlist = returnval
		. = "<font color='blue'>"
		if(returnedlist.len)
			var/assoc_check = returnedlist[1]
			if(istext(assoc_check) && (returnedlist[assoc_check] != null))
				. += "[procname] returned an associative list:"
				for(var/key in returnedlist)
					. += "\n[key] = [returnedlist[key]]"

			else
				. += "[procname] returned a list:"
				for(var/elem in returnedlist)
					. += "\n[elem]"
		else
			. = "[procname] returned an empty list"
		. += "</font>"

	else
		. = "<font color='blue'>[procname] returned: [!isnull(returnval) ? html_encode(returnval) : "null"]</font>"
