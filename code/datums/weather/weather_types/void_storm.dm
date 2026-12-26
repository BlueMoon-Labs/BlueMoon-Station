/datum/weather/void_storm
	parallax_profile = "void"
	name = "void storm"
	desc = "Редкое и весьма аномальное событие, часто сопровождающееся появлением неизвестных сущностей, разрывающих пространственно-временной континуум. Советуем вам спасаться бегством."

	telegraph_duration = 2 SECONDS
	telegraph_overlay = "void"

	weather_message = "<span class='danger'><i>Воздух вокруг стынет на глазах... и пустота мягко обнимает вас за плечи.</i></span>"
	weather_overlay = "void_storm"
	weather_duration_lower = 60 SECONDS
	weather_duration_upper = 120 SECONDS


	end_duration = 10 SECONDS

	area_type = /area
	protect_indoors = FALSE
	target_trait = ZTRAIT_VOIDSTORM

	immunity_type = TRAIT_VOIDSTORM_IMMUNE

	barometer_predictable = FALSE
	perpetual = TRUE

/datum/weather/void_storm/can_weather_act(mob/living/mob_to_check)
	. = ..()
	if(IS_HERETIC(mob_to_check) || IS_HERETIC_MONSTER(mob_to_check))
		return FALSE

/datum/weather/void_storm/weather_act(mob/living/victim)
	victim.adjustOxyLoss(rand(1,3))
	victim.adjustFireLoss(rand(1,3))
	victim.adjust_blurriness(rand(0,1))
	victim.adjust_bodytemperature(-rand(5,15))
