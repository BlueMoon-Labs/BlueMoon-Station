#define ESTROUS_CYCLE_LENGTH 32
#define ESTROUS_CYCLE_OFFSET 11

/datum/species/lizard/New()
	mutant_bodyparts += list("ears" = "None")
	. = ..()

/datum/component/ash_age/proc/grant_ashwalker_quirk(quirk_type)
	if(human_target.has_quirk(quirk_type) || !human_target.add_quirk(quirk_type, spawn_effects = TRUE))
		return
	var/datum/quirk/granted_quirk = locate(quirk_type) in human_target.roundstart_quirks
	if(granted_quirk)
		LAZYADD(granted_quirks, WEAKREF(granted_quirk))

/datum/component/ash_age/proc/grant_ashwalker_quirks()
	grant_ashwalker_quirk(/datum/quirk/estrous_detection)
	var/round_id = text2num(GLOB.round_id) || null
	var/round_season = ((round_id + (ESTROUS_CYCLE_OFFSET + 2)) % ESTROUS_CYCLE_LENGTH)

	// Без номера раунда сезон по умолчанию активен.
	if((!round_id) || round_season <= 2 && round_season >= 0)
		to_chat(human_target, span_userlove("Снова наступил брачный сезон. Вас охватывает желание найти партнёра."))
		grant_ashwalker_quirk(/datum/quirk/estrous_active)

#undef ESTROUS_CYCLE_LENGTH
#undef ESTROUS_CYCLE_OFFSET
