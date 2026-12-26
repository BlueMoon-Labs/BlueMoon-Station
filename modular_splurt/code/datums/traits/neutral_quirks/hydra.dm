//hydra code below
/datum/quirk/hydra
	name = "Головы Гидры"
	desc = "Вы трёхглавое создание. Оформите имя, как (Ваня-Саня-Даня)."
	value = 0
	mob_trait = TRAIT_HYDRA_HEADS
	flavor_quirk = TRUE
	gain_text = span_notice("Вы слышите два других голоса внутри головы(ов).")
	lose_text = span_danger(" становится единым.")
	medical_record_text = "Пациент имеет несколько голов и личностей, присоединенных к телу."

/datum/quirk/hydra/on_spawn()
	var/mob/living/carbon/human/hydra = quirk_holder
	var/datum/action/innate/hydra/spell = new
	var/datum/action/innate/hydrareset/resetspell = new
	spell.Grant(hydra)
	spell.owner = hydra
	resetspell.Grant(hydra)
	resetspell.owner = hydra
	hydra.name_archive = hydra.real_name

//
// Quirk actions: Hydra Heads
//

/datum/action/innate/hydra
	name = "Switch head"
	desc = "Переключайтесь между головами на вашем теле."
	icon_icon = 'icons/mob/actions/actions_minor_antag.dmi'
	button_icon_state = "art_summon"

/datum/action/innate/hydrareset
	name = "Reset speech"
	desc = "Снова говорите от лица всех голов сразу."
	icon_icon = 'icons/mob/actions/actions_minor_antag.dmi'
	button_icon_state = "art_summon"

/datum/action/innate/hydrareset/Activate()
	var/mob/living/carbon/human/hydra = owner
	hydra.real_name = hydra.name_archive
	hydra.visible_message(span_notice("[hydra.name] pushes all three heads forwards; they seem to be talking as a collective."), \
							span_notice("You are now talking as [hydra.name_archive]!"), ignored_mobs=owner)

/datum/action/innate/hydra/Activate() //I hate this but its needed
	var/mob/living/carbon/human/hydra = owner
	var/list/names = splittext(hydra.name_archive,"-")
	var/selhead = tgui_input_list(usr, "От чьего лица вы хотите говорить?", "Головы", names)
	if(isnull(selhead))
		return
	hydra.real_name = selhead
	hydra.visible_message(span_notice("[hydra.name] pulls the rest of their heads back; and puts [selhead]'s forward."), \
							span_notice("You are now talking as [selhead]!"), ignored_mobs=owner)

