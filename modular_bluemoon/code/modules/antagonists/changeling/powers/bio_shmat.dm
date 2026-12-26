/datum/action/changeling/bio_shmat
	name = "Bio-Shmat"
	desc = "Мы выращиваем живой сгусток плоти, который взрывается кусками плоти и кислотой. Стоимость: 30 химикатов."
	helptext = "Сгусток взрывается через несколько секунд после выдернутой чеки, раня и отбрасывая всех рядом. Это громкая способность, кровь может стать чувствительной к жару."
	button_icon_state = "sting_extract"
	chemical_cost = 30
	dna_cost = 2
	loudness = 2
	req_human = TRUE
	gamemode_restriction_type = ANTAG_DYNAMIC

/datum/action/changeling/bio_shmat/sting_action(mob/living/user)
	var/obj/item/grenade/bio_shmat/shmat = new(user.drop_location())
	if(user.put_in_hands(shmat))
		to_chat(user, span_notice("Живой сгусток плоти вырастает в вашей руке."))
		return TRUE
	qdel(shmat)
	return FALSE

/obj/item/grenade/bio_shmat
	name = "bio-shmat"
	desc = "Живой сгусток плоти генокрада. Внутри что-то извивается."
	icon_state = "grenade"
	item_state = "flashbang"
	det_time = 30
	ex_heavy = 1
	ex_light = 2
	ex_flame = 1
	clumsy_check = GRENADE_CLUMSY_FUMBLE

/obj/item/grenade/bio_shmat/prime(mob/living/lanced_by)
	playsound(get_turf(src), 'sound/effects/splat.ogg', 70, TRUE)
	. = ..()
	update_mob()
	qdel(src)
