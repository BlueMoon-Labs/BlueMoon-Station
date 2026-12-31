/datum/action/changeling/spiders
	name = "Spread Infestation"
	desc = "Наше тело разделяется, порождая пауков, которые вырастут в смертоносных чудовищ. Стоимость: 45 ед. химикатов."
	helptext = "Пауки неразумны и по достижении зрелости могут напасть на создателя. Требуется поглотить как минимум 3 образца ДНК способностью «Поглощение»; уколы ДНК не учитываются. Применение очень заметно и гарантированно сделает нашу кровь опасно чувствительной к нагреву."
	button_icon_state = "spread_infestation"
	chemical_cost = 45
	dna_cost = 1
	loudness = 4
	req_absorbs = 3
	gamemode_restriction_type = ANTAG_DYNAMIC

//Makes some spiderlings. Good for setting traps and causing general trouble.
/datum/action/changeling/spiders/sting_action(mob/user)
	..()
	spawn_atom_to_turf(/obj/structure/spider/spiderling/hunter, user, 2, FALSE)
	return TRUE
