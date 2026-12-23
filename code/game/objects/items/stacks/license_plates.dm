/obj/item/stack/license_plates
	name = "invalid plate"
	desc = "кто-то облажался"
	icon = 'icons/obj/machines/prison.dmi'
	icon_state = "empty_plate"
	novariants = FALSE
	max_amount = 50

/obj/item/stack/license_plates/empty
	name = "empty license plate"
	desc = "Вместо регистрационного номера здесь могла бы быть фраза вроде \"Живи, смейся, люби\"."

/obj/item/stack/license_plates/empty/fifty
	amount = 50

/obj/item/stack/license_plates/filled
	name = "license plate"
	desc = "Тюремный труд приносит свои плоды."
	icon_state = "filled_plate_1_1"

///Override to allow for variations
/obj/item/stack/license_plates/filled/update_icon_state()
	if(novariants)
		return
	if(amount <= (max_amount * (1/3)))
		icon_state = "filled_plate_[rand(1,6)]_1"
	else if (amount <= (max_amount * (2/3)))
		icon_state = "filled_plate_[rand(1,6)]_2"
	else
		icon_state = "filled_plate_[rand(1,6)]_3"
