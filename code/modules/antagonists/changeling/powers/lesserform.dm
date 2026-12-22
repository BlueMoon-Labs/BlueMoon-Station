/datum/action/changeling/lesserform
	name = "Lesser Form"
	desc = "Мы умаляем себя, превращаясь в обезьяну. Превращение заметно окружающим и может вызвать опасную реакцию нашей крови на нагрев. Стоимость: 5 ед. химикатов."
	helptext = "Мы значительно уменьшаемся, чтобы выскользнуть из наручников и пробраться в вентиляцию."
	button_icon_state = "lesser_form"
	chemical_cost = 5
	dna_cost = 1
	loudness = 2
	req_human = TRUE
	gamemode_restriction_type = ANTAG_DYNAMIC

//Transform into a monkey.
/datum/action/changeling/lesserform/sting_action(mob/living/carbon/human/user)
	if(!user || user.mob_transforming)
		return FALSE
	to_chat(user, "<span class='warning'>Our genes cry out!</span>")

	user.monkeyize(TR_KEEPITEMS | TR_KEEPIMPLANTS | TR_KEEPORGANS | TR_KEEPDAMAGE | TR_KEEPVIRUS | TR_KEEPSE)
	return TRUE
