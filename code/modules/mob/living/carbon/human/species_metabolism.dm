/datum/species
	// Точное совпадение важнее семейства. Порядок семейств задаёт сам вид.
	var/list/reagent_reactions
	var/list/reagent_family_reactions

/datum/species/proc/bind_reagent_reactions(mob/living/carbon/human/body)
	if(!is_active_on(body) || life_functions?[COMSIG_CARBON_REAGENT_METABOLISM] || species_signals?[COMSIG_CARBON_REAGENT_METABOLISM])
		return
	if(signal_procs?[body]?[COMSIG_CARBON_REAGENT_METABOLISM])
		return
	if(exotic_blood || length(reagent_reactions) || length(reagent_family_reactions))
		RegisterSignal(body, COMSIG_CARBON_REAGENT_METABOLISM, PROC_REF(on_reagent_metabolism))

/datum/species/proc/on_reagent_metabolism(mob/living/carbon/human/body, delta_time, times_fired, function_signal, datum/life_function/request, datum/reagent/chem)
	SIGNAL_HANDLER
	if(!is_active_on(body) || QDELETED(chem))
		return
	var/reaction = reagent_reactions?[chem.type]
	if(!reaction)
		for(var/family in reagent_family_reactions)
			if(istype(chem, family))
				reaction = reagent_family_reactions[family]
				break
	if(!reaction && chem.type == exotic_blood && !istype(exotic_blood, /datum/reagent/blood))
		reaction = PROC_REF(integrate_exotic_blood)
	if(reaction)
		request.offer(src, reaction, id, LIFE_PRIORITY_SPECIES, PROC_REF(can_metabolize_reagent))

/datum/species/proc/can_metabolize_reagent(mob/living/carbon/human/body, function_signal, datum/reagent/chem)
	return is_active_on(body) && !QDELETED(chem) && !QDELETED(body.reagents) && chem.holder == body.reagents

// Урон и лечение могут вызвать удаление реагента. Не списываем дозу из нового экземпляра.
/datum/species/proc/consume_reagent_dose(mob/living/carbon/human/body, datum/reagent/chem)
	if(!QDELETED(body) && !QDELETED(chem) && !QDELETED(body.reagents) && body.reagents == chem.holder)
		chem.holder.remove_reagent(chem.type, REAGENTS_METABOLISM)
	return TRUE

/datum/species/proc/integrate_exotic_blood(mob/living/carbon/human/body, delta_time, times_fired, function_signal, datum/reagent/chem)
	body.adjust_integration_blood(round(chem.volume, 0.1))
	if(!QDELETED(body) && !QDELETED(chem) && !QDELETED(body.reagents) && body.reagents == chem.holder)
		chem.holder.del_reagent(chem.type)
	return TRUE

/datum/species/proc/metabolize_pesticide(mob/living/carbon/human/body, delta_time, times_fired, function_signal, datum/reagent/chem)
	body.adjustToxLoss(3)
	return consume_reagent_dose(body, chem)

#define OVEREATING_THRESHOLD 100
#define OVEREATING_LIMIT 600

/datum/species/proc/on_stomach_digestion(mob/living/carbon/human/body, obj/item/organ/stomach/stomach)
	SIGNAL_HANDLER
	if(!is_active_on(body) || !stomach?.installed_in(body))
		return
	handle_digestion(body)
	if(is_active_on(body) && !QDELETED(stomach) && stomach.installed_in(body))
		handle_thirst(body)

/datum/species/proc/handle_thirst(mob/living/carbon/human/body)
	if(body.thirst > 0 && body.stat != DEAD && !body.insanelycomfy && !HAS_TRAIT(body, TRAIT_NOTHIRST))
		body.adjust_thirst(-THIRST_FACTOR * body.physiology.thirst_mod)

/datum/species/proc/handle_digestion(mob/living/carbon/human/body)
	SHOULD_CALL_PARENT(TRUE)
	if(HAS_TRAIT(body, TRAIT_NOHUNGER))
		return
	var/rules = SEND_SIGNAL(body, COMSIG_CARBON_NUTRITION_RULES)
	if(!is_active_on(body) || (rules & NUTRITION_SKIP_DIGESTION))
		return
	if(HAS_TRAIT(body, TRAIT_FAT))
		if(body.overeatduration < OVEREATING_THRESHOLD || body.nutrition < NUTRITION_LEVEL_WELL_FED)
			set_obesity(body, FALSE)
	else if(body.overeatduration >= OVEREATING_THRESHOLD && !HAS_TRAIT(body, TRAIT_BLUEMOON_DEVOURER))
		set_obesity(body, TRUE)
	if(!is_active_on(body))
		return

	var/resting = !!body.client && world.time - body.client.last_move > 5 MINUTES
	if(resting != body.insanelycomfy)
		body.insanelycomfy = resting
		to_chat(body, span_notice(resting ? "Вы расслабляетесь." : "Вы больше не чувствуете себя так уютно."))

	if(body.nutrition > 0 && body.stat != DEAD && !resting && !HAS_TRAIT(body, TRAIT_NOHUNGER))
		consume_nutrition(body)
		if(!is_active_on(body) || body.stat == DEAD)
			return

	if(body.nutrition > NUTRITION_LEVEL_FULL)
		if(body.overeatduration < OVEREATING_LIMIT)
			body.overeatduration++
	else if(body.overeatduration > 1)
		body.overeatduration -= 2

	if(body.nutrition > NUTRITION_LEVEL_FAT)
		body.metabolism_efficiency = 1
	else if(body.nutrition > NUTRITION_LEVEL_FED && body.satiety > 80)
		if(body.metabolism_efficiency != 1.25 && !HAS_TRAIT(body, TRAIT_NOHUNGER))
			to_chat(body, span_notice("Вы чувствуете прилив сил."))
			body.metabolism_efficiency = 1.25
	else if(body.nutrition < NUTRITION_LEVEL_STARVING + 50)
		if(body.metabolism_efficiency != 0.8)
			to_chat(body, span_notice("Вы чувствуете вялость."))
		body.metabolism_efficiency = 0.8
	else
		if(body.metabolism_efficiency == 1.25)
			to_chat(body, span_notice("Прилив сил проходит."))
		body.metabolism_efficiency = 1

	if(CONFIG_GET(flag/disable_human_mood) && !HAS_TRAIT(body, TRAIT_NOHUNGER))
		var/hungry = (500 - body.nutrition) / 5
		if(hungry >= 70)
			body.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/hunger, multiplicative_slowdown = hungry / 50)
		else
			on_hunger_satisfied(body)

/datum/species/proc/set_obesity(mob/living/carbon/human/body, enable)
	if(enable)
		to_chat(body, span_danger("Кажется, вы объелись!"))
		ADD_TRAIT(body, TRAIT_FAT, OBESITY)
		if(!is_active_on(body))
			return
		body.add_movespeed_modifier(/datum/movespeed_modifier/obesity)
	else
		to_chat(body, span_notice("Я чувствую себя гораздо лучше!"))
		REMOVE_TRAIT(body, TRAIT_FAT, OBESITY)
		if(!is_active_on(body))
			return
		body.remove_movespeed_modifier(/datum/movespeed_modifier/obesity)
	body.update_inv_w_uniform()
	body.update_inv_w_underwear()
	body.update_inv_w_socks()
	body.update_inv_w_shirt()
	body.update_inv_wear_suit()

// Базовый расход выбирает физиология тела. Настроение и личные модификаторы действуют один раз.
/datum/species/proc/consume_nutrition(mob/living/carbon/human/body)
	var/base_rate = HUNGER_FACTOR
	if(body.comp_lookup?[COMSIG_CARBON_HUNGER_RATE])
		var/rate = body.dispatch_life_function(COMSIG_CARBON_HUNGER_RATE, 0, 0, LIFE_FUNCTION_QUERY)
		if(!is_active_on(body) || body.stat == DEAD)
			return
		if(isnum(rate) && rate >= 0)
			base_rate = rate
	var/hunger_rate = base_rate
	var/datum/component/mood/mood = body.GetComponent(/datum/component/mood)
	if(mood && mood.sanity > SANITY_DISTURBED)
		hunger_rate *= max(0.5, 1 - 0.002 * mood.sanity)
	if(body.satiety > MAX_SATIETY)
		body.satiety = MAX_SATIETY
	else if(body.satiety > 0)
		body.satiety--
	else if(body.satiety < -MAX_SATIETY)
		body.satiety = -MAX_SATIETY
	else if(body.satiety < 0)
		body.satiety++
		if(prob(round(-body.satiety / 40)))
			body.Jitter(5)
		hunger_rate = 3 * base_rate
	if(is_active_on(body) && body.stat != DEAD)
		body.adjust_nutrition(-hunger_rate * body.physiology.hunger_mod)

/datum/species/proc/on_hunger_satisfied(mob/living/carbon/human/body)
	body.remove_movespeed_modifier(/datum/movespeed_modifier/hunger)

#undef OVEREATING_THRESHOLD
#undef OVEREATING_LIMIT
