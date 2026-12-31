/datum/quirk/crocin_poisonous
	name = "Кроциновая токсичность"
	desc = "Ваше тело выделяет кроцин, легко проникающий в чужой организм при близком контакте. Особую эффективность имеют в этом поцелуи. Выделение можно включать и выключать кнопкой способности; по умолчанию оно включено."
	value = 0
	medical_record_text = "Пациент имеет токсичность с выделением кроцина на своём теле."
	mob_trait = TRAIT_BLUEMOON_CROCIN_POISONOUS
	gain_text = span_notice("Вы ощущаете свою токсичность")
	lose_text = span_notice("Вы стали менее токсичны. Как минимум физически.")
	var/enabled = TRUE
	var/datum/action/toggle_crocin_poisonous/toggle_action

/datum/quirk/crocin_poisonous/add()
	RegisterSignal(quirk_holder, COMSIG_INTERACTION_ADJACENT, PROC_REF(pois), TRUE)
	RegisterSignal(quirk_holder, COMSIG_INTERACTION_KISS, PROC_REF(kiss_pois), TRUE)
	toggle_action = new(src)
	toggle_action.button_icon_state = enabled ? "crocin_on" : "crocin_off"
	toggle_action.Grant(quirk_holder)

/datum/quirk/crocin_poisonous/remove()
	UnregisterSignal(quirk_holder, list(COMSIG_INTERACTION_ADJACENT, COMSIG_INTERACTION_KISS))
	QDEL_NULL(toggle_action)

/datum/quirk/crocin_poisonous/transfer_mob(mob/living/to_mob)
	remove()
	. = ..()
	add()

/datum/quirk/crocin_poisonous/proc/kiss_pois(mob/living/user, mob/living/target)
	SIGNAL_HANDLER
	pois(user, target, /datum/reagent/drug/aphrodisiacplus)

/datum/quirk/crocin_poisonous/proc/pois(mob/living/user, mob/living/target, datum/reagent/used_reagent = /datum/reagent/drug/aphrodisiac)
	SIGNAL_HANDLER
	if(!enabled || QDELETED(target) || !target.reagents)
		return
	var/reagent_amount = target.reagents.get_reagent_amount(used_reagent)
	if(reagent_amount < 2)
		var/add_volume = 2 - reagent_amount
		target.reagents.add_reagent(used_reagent, add_volume)

		var/reagent_name = initial(used_reagent.name)
		user.log_message("add reagent [reagent_name] ([add_volume]u) in [key_name(target)] by quirk «[name]».", LOG_ATTACK)
		target.log_message("received reagent [reagent_name] ([add_volume]u) from [key_name(user)] by quirk «[name]».", LOG_VICTIM, log_globally=FALSE)

/datum/action/toggle_crocin_poisonous
	name = "Переключить кроциновую токсичность"
	desc = "Включает или выключает передачу реагентов при близком контакте и поцелуях."
	icon_icon = 'icons/mob/actions/crocin_poisonous.dmi'
	button_icon_state = "crocin_on"
	check_flags = AB_CHECK_CONSCIOUS
	required_mobility_flags = NONE

/datum/action/toggle_crocin_poisonous/Trigger(trigger_flags)
	if(!..())
		return FALSE
	var/datum/quirk/crocin_poisonous/quirk = target
	if(QDELETED(quirk) || quirk.quirk_holder != owner)
		return FALSE
	quirk.enabled = !quirk.enabled
	button_icon_state = quirk.enabled ? "crocin_on" : "crocin_off"
	to_chat(owner, span_notice(quirk.enabled ? "Кроциновая токсичность включена." : "Кроциновая токсичность выключена."))
	UpdateButtons()
	return TRUE
