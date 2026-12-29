/datum/quirk/arachnid
	name = "Арахнид"
	desc = "Ваша анатомия позволяет плести паутину и коконы, будучи не арахнидом! (Учтите, что этот навык ничего не даёт расе арахнидов)"
	value = 1
	medical_record_text = "Пациент попытался покрыть комнату паутиной, заявляя, что \"делает гнездо\"."
	mob_trait = TRAIT_ARACHNID
	flavor_quirk = TRUE
	gain_text = "<span class='notice'>У вас появляется странное ощущение рядом с анусом...</span>"
	lose_text = "<span class='notice'>Вы чувствуете, что больше не можете вить паутину...</span>"
	processing_quirk = TRUE
	var/list/weaving_actions

/datum/quirk/arachnid/add()
	. = ..()
	var/mob/living/carbon/human/body = quirk_holder
	if(!istype(body) || length(weaving_actions))
		return
	if(is_species(body, /datum/species/arachnid))
		to_chat(body, span_warning("Этот навык ничего не даёт арахнидам, так как является встроенным для расы."))
		return
	weaving_actions = body.grant_arachnid_actions(src)

/datum/quirk/arachnid/remove()
	. = ..()
	QDEL_LAZYLIST(weaving_actions)

/datum/quirk/arachnid/transfer_mob(mob/living/to_mob, defer_organs = FALSE)
	remove()
	. = ..()
	add()
