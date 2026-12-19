/// Подключает заряжаемые программы к штатному перехвату кликов ИИ.
/datum/action/innate/ai/ranged/neural_project
	linked_ability_type = /obj/effect/proc_holder/ranged_ai/neural_project
	var/enable_text
	var/disable_text

/datum/action/innate/ai/ranged/neural_project/New()
	. = ..()
	linked_ability.enable_text = enable_text
	linked_ability.disable_text = disable_text

/datum/action/innate/ai/ranged/neural_project/proc/do_ability(mob/living/user, atom/clicked_on)
	return FALSE

/obj/effect/proc_holder/ranged_ai/neural_project/InterceptClickOn(mob/living/caller, params, atom/A)
	if(..())
		return TRUE
	var/datum/action/innate/ai/ranged/neural_project/ability = attached_action
	if(ability.do_ability(caller, A))
		remove_ranged_ability()
	return TRUE
