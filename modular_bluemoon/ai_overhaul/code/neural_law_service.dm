/// Проверяет физический доступ и принадлежность цели обслуживаемой нейросети.
/datum/computer_file/program/neural_service/proc/can_upload_law(mob/user, datum/ai_network/network, mob/living/silicon/ai/ai, obj/machinery/computer/upload/ai/console)
	return can_transfer(user) && !QDELETED(network) && local_network() == network && !QDELETED(ai) && ai.ai_network == network && !QDELETED(console) && user.Adjacent(console) && console.neural_law_target_valid(ai)

/datum/computer_file/program/neural_service/proc/law_upload_action(list/params, mob/user, datum/ai_network/network)
	var/obj/item/ai_module/module = user.get_active_held_item()
	var/mob/living/silicon/ai/ai = locate(params["host"]) in GLOB.ai_list
	var/obj/machinery/computer/upload/ai/console = locate(params["console"]) in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/upload/ai)
	if(!istype(module) || module.loc != user || params["module"] != REF(module) || !can_upload_law(user, network, ai, console) || console.check_implant_block(user))
		return FALSE
	if(istype(module, /obj/item/ai_module/syndicate))
		var/obj/item/ai_module/syndicate/hacked = module
		return hacked.start_law_intrusion(user, console, ai, params["law_signature"], CALLBACK(src, PROC_REF(can_upload_law), user, network, ai, console))
	if(console.check_upload_cooldown(user))
		return FALSE
	console.apply_law_module(module, ai, user)
	return TRUE

/datum/computer_file/program/neural_service/proc/law_upload_data(mob/user, datum/ai_network/network)
	var/list/data = list("intrusions" = list(), "law_upload_targets" = list())
	for(var/mob/living/silicon/ai/ai in GLOB.ai_list)
		if(ai.ai_network != network || !ai.neural_intrusion)
			continue
		var/list/status = ai.neural_intrusion.status_data()
		status["name"] = ai.name
		status["ref"] = REF(ai)
		data["intrusions"] += list(status)
	var/obj/item/ai_module/module = user.get_active_held_item()
	if(!istype(module) || !can_transfer(user))
		return data
	var/hacked = istype(module, /obj/item/ai_module/syndicate)
	if(hacked && (!length(module.laws) || !length(trim(module.laws[1]))))
		return data
	data["law_module"] = list("ref" = REF(module), "name" = module.name, "hacked" = hacked, "signature" = hacked ? json_encode(module.laws) : null)
	for(var/obj/machinery/computer/upload/ai/console as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/upload/ai))
		var/mob/living/silicon/ai/ai = console.current
		if(!isAI(ai) || !can_upload_law(user, network, ai, console) || (hacked && (console.neural_intrusion || ai.neural_intrusion)))
			continue
		data["law_upload_targets"] += list(list("host" = REF(ai), "name" = ai.name, "console" = REF(console)))
	return data
