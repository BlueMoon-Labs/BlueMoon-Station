/datum/config_entry/number_list/repeated_mode_adjust

/datum/config_entry/flag/weigh_by_recent_chaos

/datum/config_entry/number/chaos_exponent
	default = 1

/// Accept configuration casing while preserving registered tags such as "Extended".
/datum/config_entry/keyed_list/game_mode
	abstract_type = /datum/config_entry/keyed_list/game_mode
	key_mode = KEY_MODE_TEXT
	lowercase_key = FALSE

/datum/config_entry/keyed_list/game_mode/ValidateAndSet(str_val)
	str_val = trim(str_val)
	var/key_pos = findtext(str_val, splitter)
	var/key_name = lowertext(copytext(str_val, 1, key_pos))
	for(var/mode in config.modes)
		if(lowertext(mode) == key_name)
			return ..("[mode][key_pos ? copytext(str_val, key_pos) : ""]")
	return FALSE

/datum/config_entry/keyed_list/probability
	parent_type = /datum/config_entry/keyed_list/game_mode
	value_mode = VALUE_MODE_NUM

/datum/config_entry/keyed_list/probability/ValidateListEntry(key_name)
	return key_name in config.modes

/datum/config_entry/keyed_list/chaos_level
	parent_type = /datum/config_entry/keyed_list/game_mode
	value_mode = VALUE_MODE_NUM

/datum/config_entry/keyed_list/chaos_level/ValidateListEntry(key_name)
	return key_name in config.modes

/datum/config_entry/keyed_list/max_pop
	parent_type = /datum/config_entry/keyed_list/game_mode
	value_mode = VALUE_MODE_NUM

/datum/config_entry/keyed_list/max_pop/ValidateListEntry(key_name)
	return key_name in config.modes

/datum/config_entry/keyed_list/min_pop
	parent_type = /datum/config_entry/keyed_list/game_mode
	value_mode = VALUE_MODE_NUM

/datum/config_entry/keyed_list/min_pop/ValidateListEntry(key_name, key_value)
	return key_name in config.modes

/datum/config_entry/keyed_list/continuous	// which roundtypes continue if all antagonists die
	parent_type = /datum/config_entry/keyed_list/game_mode
	value_mode = VALUE_MODE_FLAG

/datum/config_entry/keyed_list/continuous/ValidateListEntry(key_name, key_value)
	return key_name in config.modes

/datum/config_entry/keyed_list/midround_antag	// which roundtypes use the midround antagonist system
	parent_type = /datum/config_entry/keyed_list/game_mode
	value_mode = VALUE_MODE_FLAG

/datum/config_entry/keyed_list/midround_antag/ValidateListEntry(key_name, key_value)
	return key_name in config.modes

/datum/config_entry/keyed_list/force_antag_count
	parent_type = /datum/config_entry/keyed_list/game_mode
	value_mode = VALUE_MODE_FLAG

/datum/config_entry/keyed_list/force_antag_count/ValidateListEntry(key_name, key_value)
	return key_name in config.modes

/datum/config_entry/number/traitor_scaling_coeff	//how much does the amount of players get divided by to determine traitors
	default = 6
	min_val = 1

/datum/config_entry/number/changeling_scaling_coeff	//how much does the amount of players get divided by to determine changelings
	default = 6
	min_val = 1

/datum/config_entry/number/ecult_scaling_coeff		//how much does the amount of players get divided by to determine e_cult
	default = 6
	integer = FALSE
	min_val = 1

/datum/config_entry/number/security_scaling_coeff	//how much does the amount of players get divided by to determine open security officer positions
	default = 8
	min_val = 1

/datum/config_entry/number/abductor_scaling_coeff	//how many players per abductor team
	default = 15
	min_val = 1

/datum/config_entry/number/traitor_objectives_amount
	default = 2
	min_val = 0

/datum/config_entry/number/inteq_renegade_objectives_amount
	default = 4
	min_val = 4

/datum/config_entry/flag/protect_roles_from_antagonist	//If security and such can be traitor/cult/other

/datum/config_entry/flag/protect_assistant_from_antagonist	//If assistants can be traitor/cult/other

/datum/config_entry/flag/allow_latejoin_antagonists	// If late-joining players can be traitor/changeling
