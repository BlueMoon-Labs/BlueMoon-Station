/datum/quirk/bluemoon_devourer
	name = "Пожиратель"
	desc = "Ваши размеры огромны, а голод неутолим. Всё, что съедобно, для вас еда, а ожирение не помеха. Особенности вашей физиологии позволяют вам \
	передвигаться на порядок быстрее, однако тело более восприимчиво к повреждениям. Вы не можете быть лёгким или сверхтяжёлым, а нормалазер на вас не действует."
	value = 3
	mob_trait = TRAIT_BLUEMOON_DEVOURER
	medical_record_text = "Субъект проявляет признаки гигантизма и аномальной прожорливости, а также способность усваивать любую пищу."
	gain_text = span_notice("Вы чувствуете неумалимый голод.")
	lose_text = span_notice("Ваш голод проходит.")
	processing_quirk = TRUE
	var/datum/action/innate/vomit/vomit_action
	var/datum/action/innate/secrete_chemicals/secrete_action
	var/previous_weight

#define DEVOURER_HEALTH_MULTIPLIER 0.75

/datum/quirk/bluemoon_devourer/on_body_gain(mob/living/body)
	var/mob/living/carbon/human/human = body
	if(!istype(human))
		return
	human.physiology?.set_modifier(src, "devourer", list("hunger_mod" = 2))
	if(human.mob_weight != MOB_WEIGHT_NORMAL)
		previous_weight = human.mob_weight
		human.mob_weight = MOB_WEIGHT_NORMAL
		human.update_weight(human.mob_weight)
	human.maxHealth *= DEVOURER_HEALTH_MULTIPLIER
	vomit_action = new
	vomit_action.Grant(human)
	secrete_action = new
	secrete_action.Grant(human)
	RegisterSignal(human, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine_holder))
	ADD_TRAIT(human, TRAIT_BLUEMOON_ANTI_NORMALIZER, REF(src))

/datum/quirk/bluemoon_devourer/on_body_loss(mob/living/body)
	var/mob/living/carbon/human/human = body
	if(!istype(human))
		return
	UnregisterSignal(human, COMSIG_PARENT_EXAMINE)
	QDEL_NULL(vomit_action)
	QDEL_NULL(secrete_action)
	human.physiology?.remove_modifier(src, "devourer")
	human.maxHealth /= DEVOURER_HEALTH_MULTIPLIER
	if(!isnull(previous_weight) && human.mob_weight == MOB_WEIGHT_NORMAL)
		human.mob_weight = previous_weight
	previous_weight = null
	if(!QDELETED(human))
		human.update_weight(human.mob_weight)
	REMOVE_TRAIT(human, TRAIT_BLUEMOON_ANTI_NORMALIZER, REF(src))

#undef DEVOURER_HEALTH_MULTIPLIER

/datum/quirk/bluemoon_devourer/proc/on_examine_holder(atom/examine_target, mob/living/carbon/human/examiner, list/examine_list, anonymous = FALSE)
	SIGNAL_HANDLER
	examine_list += "[anonymous ? "Его" : quirk_holder.ru_ego(TRUE)] явно мучает голод."

/datum/quirk/bluemoon_devourer/proc/check_mob_size()
	if(!isliving(quirk_holder))
		return FALSE

	var/mob/living/owner = quirk_holder

	if(get_size(owner) < 2)
		to_chat(owner, "Ваш размер невозможно изменить")
		owner.update_size(2)
		return FALSE
	return TRUE

/datum/quirk/bluemoon_devourer/on_spawn()
	. = ..()
	var/mob/living/H = quirk_holder
	// Этот участок фиксит проблемы, когда надевается нормалайзер раундстартом (из лодаута) и перк пожирателя. Они наслаиваются и по итогу ломается скорость и размер
	var/datum/component/size_normalized/comp = H.GetComponent(/datum/component/size_normalized)
	if(comp)
		qdel(comp)
	// конец участка
	check_mob_size()

/*
Действия
*/

/datum/action/innate/vomit
	name = "Vomit"
	desc = "Vomit some digested food from your body."
	icon_icon = 'icons/mob/actions/actions_xeno.dmi'
	button_icon_state = "alien_barf"

/datum/action/innate/vomit/Activate()
	var/mob/living/carbon/human/H = owner
	H.vomit(lost_nutrition = 50, stun = FALSE)
	H.adjustToxLoss(-10)

/datum/action/innate/secrete_chemicals
	name = "Screte Chemicals"
	desc = "Screte some chemicals into your blood."
	icon_icon = 'icons/mob/actions/actions_xeno.dmi'
	button_icon_state = "alien_acid"

/datum/action/innate/secrete_chemicals/Activate()
	var/mob/living/carbon/human/H = owner
	if(H.nutrition >= NUTRITION_LEVEL_WELL_FED)
		H.reagents.add_reagent(/datum/reagent/medicine/salglu_solution, 10)
		H.reagents.add_reagent(/datum/reagent/drug/aphrodisiac, 5)
		H.add_lust(20)
		H.adjust_nutrition(100)
		to_chat(owner, "<span class='notice'>Вы разлагаете часть ваших пищевых запасов, выпуская в кровь смесь реагентов.</span>")
	else
		to_chat(owner, "<span class='notice'>Вы слишком голодны для этого.</span>")
