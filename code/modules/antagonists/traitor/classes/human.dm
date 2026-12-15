/datum/traitor_class/human
	name = "InteQ Agent"
	chaos = 0

/datum/traitor_class/human/forge_objectives(datum/antagonist/traitor/T)
	var/objective_count = 0 			//Hijacking counts towards number of objectives
	if(!SSticker.mode.exchange_blue && SSticker.mode.traitors.len >= 8) 	//Set up an exchange if there are enough traitors
		if(!SSticker.mode.exchange_red)
			SSticker.mode.exchange_red = T.owner
		else
			SSticker.mode.exchange_blue = T.owner
			T.assign_exchange_role(SSticker.mode.exchange_red)
			T.assign_exchange_role(SSticker.mode.exchange_blue)
		objective_count += 1					//Exchange counts towards number of objectives
	var/objective_slots = max(CONFIG_GET(number/traitor_objectives_amount), 4) - objective_count
	var/list/required_objectives = list(
		/datum/objective/inteq/recruit_agent,
		/datum/objective/inteq/complete_contracts,
	)
	for(var/required_type in required_objectives)
		if(objective_slots <= 0)
			break
		var/datum/objective/required_objective = new required_type()
		required_objective.owner = T.owner
		required_objective.update_explanation_text()
		T.add_objective(required_objective)
		objective_slots--
	var/list/optional_objectives = list(
		/datum/objective/inteq/item_deliveries,
		/datum/objective/inteq/theft_contract,
		/datum/objective/inteq/action_contracts,
		/datum/objective/inteq/reputation,
		/datum/objective/inteq/quality,
	)
	if(GLOB.round_type in list(ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_DYNAMIC_TEAMBASED) && traitor_reputation_has_pvp_dossier_slot())
		optional_objectives += /datum/objective/inteq/pvp_contract
	while(objective_slots > 0 && length(optional_objectives))
		var/optional_type = pick_n_take(optional_objectives)
		var/datum/objective/optional_objective = new optional_type()
		if(istype(optional_objective, /datum/objective/inteq/pvp_contract))
			var/datum/objective/inteq/pvp_contract/pvp_objective = optional_objective
			if(!pvp_objective.reserve_dossier())
				qdel(optional_objective)
				continue
		optional_objective.owner = T.owner
		optional_objective.update_explanation_text()
		T.add_objective(optional_objective)
		objective_slots--
	if(!(locate(/datum/objective/escape) in T.objectives))
		var/datum/objective/escape/escape_objective = new
		escape_objective.owner = T.owner
		T.add_objective(escape_objective)
		return

/datum/traitor_class/human/forge_single_objective(datum/antagonist/traitor/T)
	.=1
	var/datum/game_mode/dynamic/mode
	if(istype(SSticker.mode,/datum/game_mode/dynamic))
		mode = SSticker.mode
	if(try_forge_assassinate_objective(T, mode) || try_forge_economy_objective(T))
		return TRUE
	else
		if(prob(14) && GLOB.round_type != ROUNDTYPE_DYNAMIC_LIGHT)	// BLUEMOON CHANGE - в Лайт-Динамик протекта не даём: защищать не от кого, пусть предатель занимается чем-то другим
			var/datum/objective/protect/protect_objective = new
			protect_objective.owner = T.owner
			// BLUEMOON CHANGE - протект даётся только если цель уже является чьей-то целью на убийство
			if(protect_objective.find_kill_target())
				T.add_objective(protect_objective)
			else
				qdel(protect_objective)
				return FALSE
		else if(prob(15) && !(locate(/datum/objective/download) in T.objectives) && !(T.owner.assigned_role in list("Research Director", "Scientist", "Roboticist")))
			var/datum/objective/download/download_objective = new
			download_objective.owner = T.owner
			download_objective.gen_amount_goal()
			T.add_objective(download_objective)
		else if(prob(TRAITOR_FRAME_PROB) && !(locate(/datum/objective/frame) in T.objectives) && add_targeted_objective(T, new /datum/objective/frame))
			return TRUE
		else if(prob(30) && GLOB.roundstart_prisoners.len)
			if(!add_targeted_objective(T, new /datum/objective/rescue_prisoner))
				return FALSE
		else if(prob(18) && has_manifest_prisoner())
			var/datum/objective/breakout/breakout_obj = new
			breakout_obj.owner = T.owner
			if(!breakout_obj.find_target())
				qdel(breakout_obj)
				return FALSE
			T.add_objective(breakout_obj)
		else if(prob(40)) // cum. not counting download: 40%.
			var/datum/objective/steal/steal_objective = new
			steal_objective.owner = T.owner
			steal_objective.find_target()
			T.add_objective(steal_objective)
		else if(prob(100/3)) // cum. not counting download: 20%.
			var/datum/objective/sabotage/sabotage_objective = new
			sabotage_objective.owner = T.owner
			if(!sabotage_objective.find_target())
				qdel(sabotage_objective)
				return FALSE
			T.add_objective(sabotage_objective)
		else  // cum. not counting download: 40%
			var/datum/objective/flavor/traitor/flavor_objective = new
			flavor_objective.owner = T.owner
			flavor_objective.forge_objective()
			T.add_objective(flavor_objective)

/datum/traitor_class/human/greet(datum/antagonist/traitor/T)
	to_chat(T.owner.current, "<B><font size=2 color=red>You are under contract with [employer]. They have given you your objectives.</font></B>")
