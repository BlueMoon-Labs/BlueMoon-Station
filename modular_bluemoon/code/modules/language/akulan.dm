// Слоги и ритм речи из SPLURT (Skyrat, te_velu_akko.dm).
/datum/language/modular_bluemoon/akulan
	name = LANGUAGE_SHARKS
	desc = "Ритмичный язык акул, по звучанию напоминающий земной язык маори. Старую знать легко узнать по плавной, певучей речи. В современном диалекте слова звучат быстрее и резче."
	icon = 'modular_bluemoon/icons/misc/language.dmi'
	icon_state = "akulan"
	key = "Z"
	flags = TONGUELESS_SPEECH
	space_chance = 70
	default_priority = 94
	restricted = FALSE
	syllables = list(
		"ā", "ē", "ī", "ō", "a", "e", "i", "o", "u", "ha", "he", "hi", "ho", "hu", "ka", "ke", "ki", "ko", "ku",
		"ma", "me", "mi", "mo", "mu", "na", "ne", "ni", "no", "nu", "nga", "nge", "ngi", "ngo", "ngu",
		"pa", "pe", "pi", "po", "pu", "ra", "re", "ri", "ro", "ru", "ta", "te", "ti", "to", "tu",
		"wa", "we", "wi", "wo", "wu", "wha", "whe", "whi",
	)
