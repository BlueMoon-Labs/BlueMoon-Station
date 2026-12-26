/datum/brain_trauma/severe/dark_passenger
	name = "Severe intrusive thoughts"
	desc = "Пациент демонстрирует беспорядочное и опасное поведение по неизвестным мотивам."
	gain_text = ""
	lose_text = span_warning("You've won the battle against your intrusive thoughts!")
	random_gain = TRUE

/datum/brain_trauma/severe/dark_passenger/on_gain()
	owner.mind?.add_antag_datum(/datum/antagonist/dark_passenger)
	. = ..()

/datum/brain_trauma/severe/dark_passenger/on_lose(silent)
	owner.mind?.remove_antag_datum(/datum/antagonist/dark_passenger)
	. = ..()
