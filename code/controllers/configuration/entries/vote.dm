/datum/config_entry/flag/allow_vote_restart	// allow votes to restart

/datum/config_entry/flag/allow_vote_mode	// allow votes to change mode

/datum/config_entry/number/vote_delay	// minimum time between voting sessions (deciseconds, 10 minute default)
	default = 6000
	min_val = 0

/datum/config_entry/number/vote_period  // length of voting period (deciseconds, default 1 minute)
	default = 600
	min_val = 0

/datum/config_entry/number/dynamic_light_roundtype_vote_start_hour // server hour when roundtype voting starts offering Dynamic Light instead of Extended
	default = 18
	min_val = 0
	max_val = 24

/datum/config_entry/number/dynamic_light_roundtype_vote_end_hour // server hour when roundtype voting stops offering Dynamic Light instead of Extended
	default = 0
	min_val = 0
	max_val = 24

/datum/config_entry/number/roundtype_rotation_min_players // online at round end needed for the roundtype to count in rotation; the next-mode rotation itself still applies from the online at mode selection
	default = 60
	min_val = 0

/datum/config_entry/number/roundtype_rotation_night_start_hour // first server hour (0-23) of the night window without roundtype rotation; equal start and end make the whole day night
	default = 22
	min_val = 0
	max_val = 23

/datum/config_entry/number/roundtype_rotation_night_end_hour // exclusive end hour of the night window; 24 is the same as 0, the window then runs through hour 23
	default = 7
	min_val = 0
	max_val = 24

/datum/config_entry/number/dynamic_light_vote_multiplier
	default = 1
	min_val = 0
	integer = FALSE

/datum/config_entry/number/dynamic_teambased_vote_multiplier
	default = 1
	min_val = 0
	integer = FALSE

/// Length of time before the first autotransfer vote is called (deciseconds, default 2 hours)
/// Set to 0 to disable the subsystem altogether.
/datum/config_entry/number/vote_autotransfer_initial
	default = 72000
	min_val = 0

///length of time to wait before subsequent autotransfer votes (deciseconds, default 30 minutes)
/datum/config_entry/number/vote_autotransfer_interval
	default = 18000
	min_val = 0

/// maximum extensions until the round autoends.
/// Set to 0 to force automatic crew transfer after the 'vote_autotransfer_initial' elapsed.
/// Set to -1 to disable the maximum extensions cap.
/datum/config_entry/number/vote_autotransfer_maximum
	default = 4
	min_val = -1

/datum/config_entry/flag/default_no_vote	// vote does not default to nochange/norestart

/datum/config_entry/flag/no_dead_vote	// dead people can't vote

/datum/config_entry/flag/maprotation

/datum/config_entry/flag/tgstyle_maprotation

/datum/config_entry/string/map_vote_type
	default = APPROVAL_VOTING

/datum/config_entry/number/maprotatechancedelta
	default = 0.75
	min_val = 0
	max_val = 1
	integer = FALSE

/datum/config_entry/flag/allow_map_voting

/datum/config_entry/flag/modetier_voting

/datum/config_entry/number/dropped_modes
	default = 3

/datum/config_entry/flag/must_be_readied_to_vote_gamemode
