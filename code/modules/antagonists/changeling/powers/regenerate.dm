/datum/action/changeling/regenerate
	name = "Regenerate"
	desc = "Позволяет отрастить утраченные конечности и жизненно важные органы, удалить осколки и восстановить объём крови. Стоимость: 10 ед. химикатов."
	helptext = "Если отращиваем конечности, об этом узнают находящиеся поблизости члены экипажа. Можно использовать без сознания."
	button_icon_state = "regenerate"
	chemical_cost = 10
	dna_cost = 0
	req_stat = UNCONSCIOUS

/datum/action/changeling/regenerate/sting_action(mob/living/user)
	to_chat(user, "<span class='notice'>You feel an itching, both inside and \
		outside as your tissues knit and reknit.</span>")
	if(iscarbon(user))
		var/mob/living/carbon/C = user
		var/list/missing = C.get_missing_limbs()
		if(missing.len)
			playsound(user, 'sound/magic/demon_consume.ogg', 50, 1)
			C.visible_message("<span class='warning'>[user]'s missing limbs \
				reform, making a loud, grotesque sound!</span>",
				"<span class='userdanger'>Your limbs regrow, making a \
				loud, crunchy sound and giving you great pain!</span>",
				"<span class='italics'>You hear organic matter ripping \
				and tearing!</span>")
			C.emote("realagony")
			C.regenerate_limbs(1)
		C.regenerate_organs()
		for(var/i in C.all_wounds)
			var/datum/wound/iter_wound = i
			iter_wound.remove_wound()
		var/datum/species/species = C.dna?.species
		var/brain_type = species ? species.resolve_organ_type(ORGAN_SLOT_BRAIN) : /obj/item/organ/brain
		if(!C.get_anatomy_item(ORGAN_SLOT_BRAIN) && brain_type && (!species || species.can_grow_organ(C, ORGAN_SLOT_BRAIN, brain_type)))
			var/obj/item/organ/brain/B = new brain_type()
			B.Insert(C)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		H.restore_blood()
		H.remove_all_embedded_objects()
	return TRUE
