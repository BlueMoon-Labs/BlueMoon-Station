/client/proc/admin_renegade_reputation()
	set category = "Admin.Events"
	set name = "Renegade: выдать репутацию"
	set desc = "Выдать репутацию активному оперативнику Renegade InteQ."

	if(!check_rights(R_ADMIN))
		return
	var/mob/admin_mob = mob
	if(!admin_mob || QDELETED(admin_mob))
		return
	var/list/renegade_choices = list()
	var/list/uplinks_by_label = list()
	for(var/datum/component/uplink/renegade/uplink in GLOB.uplinks)
		if(QDELETED(uplink))
			continue
		var/datum/mind/target_mind = uplink.resolve_mind()
		var/mob/living/target = target_mind?.current
		if(!target || QDELETED(target) || !target_mind.has_antag_datum(/datum/antagonist/renegade))
			continue
		var/target_label = "[target.real_name] ([target_mind.key]) — [uplink.reputation] репутации"
		if(target_label in uplinks_by_label)
			target_label += " ([length(renegade_choices) + 1])"
		renegade_choices += target_label
		uplinks_by_label[target_label] = uplink
	if(!length(renegade_choices))
		to_chat(admin_mob, span_warning("Нет активных оперативников Renegade с доступным аплинком."))
		return
	var/selected_label = tgui_input_list(admin_mob, "Выберите оперативника.", "Репутация Renegade", renegade_choices)
	var/datum/component/uplink/renegade/selected_uplink = uplinks_by_label[selected_label]
	if(!check_rights(R_ADMIN) || !selected_uplink || QDELETED(selected_uplink))
		return
	var/datum/mind/selected_mind = selected_uplink.resolve_mind()
	if(!selected_mind?.current || !selected_mind.has_antag_datum(/datum/antagonist/renegade))
		return
	var/amount = tgui_input_number(admin_mob, "Сколько репутации выдать?", "Репутация Renegade", default = 100, max_value = renegade_get_reputation_cap(), min_value = 1, round_value = TRUE)
	if(!check_rights(R_ADMIN) || !amount || !isnum(amount) || amount < 1 || QDELETED(selected_uplink))
		return
	selected_mind = selected_uplink.resolve_mind()
	if(!selected_mind?.current || !selected_mind.has_antag_datum(/datum/antagonist/renegade))
		return
	var/old_reputation = selected_uplink.reputation
	selected_uplink.add_reputation(amount)
	var/actual_amount = selected_uplink.reputation - old_reputation
	if(!actual_amount)
		to_chat(admin_mob, span_warning("Счёт уже достиг максимума репутации."))
		return
	var/admin_log = "[key_name(src)] выдал [actual_amount] репутации Renegade игроку [key_name(selected_mind.current)] (итого: [selected_uplink.reputation])."
	log_admin(admin_log)
	message_admins(span_adminnotice(admin_log))
	to_chat(admin_mob, span_notice("Выдано [actual_amount] репутации. Текущий счёт: [selected_uplink.reputation]."))
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Renegade Reputation")
