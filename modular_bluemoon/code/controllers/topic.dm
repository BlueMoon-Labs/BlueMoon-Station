GLOBAL_LIST_EMPTY(topic_tokens)
GLOBAL_PROTECT(topic_tokens)

GLOBAL_LIST_EMPTY(topic_commands)
GLOBAL_PROTECT(topic_commands)

/// Completed requests expire; active reservations stay pinned until Run finishes.
/datum/topic_request_cache
	var/list/requests = list()
	var/list/pending = list()
	var/max_entries = TOPIC_CACHE_MAX_ENTRIES
	var/lifetime = TOPIC_CACHE_LIFETIME

/datum/topic_request_cache/proc/reserve(addr, auth, request_id)
	while(length(requests) && requests[requests[1]] <= world.time)
		requests.Cut(1, 2)
	var/cache_key = json_encode(list(addr, auth, request_id))
	if(pending[cache_key] || requests[cache_key])
		return TOPIC_REQUEST_DUPLICATE
	if(length(requests) + length(pending) >= max_entries)
		if(!length(requests))
			return TOPIC_REQUEST_CACHE_FULL
		requests.Cut(1, 2)
	pending[cache_key] = TRUE
	return TOPIC_REQUEST_RESERVED

/datum/topic_request_cache/proc/finish(addr, auth, request_id, retry_safe = FALSE)
	var/cache_key = json_encode(list(addr, auth, request_id))
	if(!pending[cache_key])
		return
	pending -= cache_key
	if(!retry_safe)
		requests[cache_key] = world.time + lifetime

/// Retain failed/partial mutations; only explicitly safe failures may be retried.
/datum/topic_request_cache/proc/finish_command(addr, auth, request_id, datum/world_topic/command)
	finish(addr, auth, request_id, command.retry_safe && command.statuscode != 200)

SUBSYSTEM_DEF(topic)
	name = "Topic"
	init_order = INIT_ORDER_FAIL2TOPIC
	flags = SS_NO_FIRE

/datum/controller/subsystem/topic/Initialize(timeofday)
	// Initialize topic datums
	var/list/anonymous_functions = list()
	for(var/path in subtypesof(/datum/world_topic))
		var/datum/world_topic/T = new path()
		if(T.anonymous)
			anonymous_functions[T.key] = TRUE
		GLOB.topic_commands[T.key] = T

	// Setup the anonymous access token
	GLOB.topic_tokens["anonymous"] = anonymous_functions
	// Parse and setup authed tokens from config
	var/list/tokens = CONFIG_GET(keyed_list/topic_tokens)
	for(var/token in tokens)
		var/list/keys = list()
		if(tokens[token] == "all")
			for(var/key in GLOB.topic_commands)
				keys[key] = TRUE
		else
			for(var/key in splittext(tokens[token], ","))
				keys[trim(key)] = TRUE
			// Grant access to anonymous topic calls (version, authed functions etc.) by default
			keys |= anonymous_functions
		GLOB.topic_tokens[token] = keys

	return ..()

/datum/config_entry/keyed_list/topic_tokens
	key_mode = KEY_MODE_TEXT
	value_mode = VALUE_MODE_TEXT
	protection = CONFIG_ENTRY_HIDDEN|CONFIG_ENTRY_LOCKED

/datum/config_entry/keyed_list/topic_tokens/ValidateListEntry(key_name, key_value)
	return key_value != "topic_token" && ..()
