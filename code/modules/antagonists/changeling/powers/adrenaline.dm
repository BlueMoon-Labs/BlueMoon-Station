/datum/action/changeling/adrenaline
	name = "Adrenaline Sacs"
	desc = "Выращиваем дополнительные железы, вырабатывающие адреналин. Стоимость: 30 ед. химикатов."
	helptext = "Мгновенно снимает оглушение и ненадолго снижает эффект последующих оглушений. Можно использовать без сознания. Частое применение отравляет организм. Способность заметна окружающим и может сделать нашу кровь опасно чувствительной к нагреву."
	button_icon_state = "adrenaline"
	chemical_cost = 30
	loudness = 2
	dna_cost = 2
	req_human = TRUE
	req_stat = UNCONSCIOUS
	gamemode_restriction_type = ANTAG_DYNAMIC

//Recover from stuns.
/datum/action/changeling/adrenaline/sting_action(mob/living/user)
	user.do_adrenaline(0, FALSE, 70, 0, TRUE, list(/datum/reagent/medicine/epinephrine = 3, /datum/reagent/medicine/changelinghaste = 10, /datum/reagent/medicine/changelingadrenaline = 5), "<span class='notice'>Energy rushes through us.</span>", 0, 0.75, 0)
	return TRUE
