#define HEALER_IMPLANT_HEAL_AMOUNT 0.4

/obj/item/organ/internal/cyberimp/chest/scanner // Перенесено из Skyrat.
	name = "internal health analyzer"
	desc = "Продвинутый анализатор-имплант, который отслеживает показатели организма и передаёт их непосредственно в мозг носителя."
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "internal_HA"
	slot = ORGAN_SLOT_ANALYZER
	actions_types = list(/datum/action/item_action/organ_action/use)
	w_class = WEIGHT_CLASS_SMALL

/obj/item/organ/internal/cyberimp/chest/scanner/ui_action_click(mob/user, datum/action/action)
	if(!istype(action, /datum/action/item_action/organ_action/use) || !activate_allowed(action, user))
		return
	healthscan(user, owner, advanced = TRUE, live_source = src, include_chemistry = TRUE)

/obj/item/organ/internal/cyberimp/chest/scanner/activate_allowed(datum/action/action, mob/user, silent = FALSE)
	if(!..())
		return FALSE
	if(QDELETED(owner) || (user && user != owner) || (organ_flags & ORGAN_FAILING))
		if(!silent)
			to_chat(user || owner, span_warning("Анализатор сообщает об ошибке: он не может подключиться к вашему организму!"))
		return FALSE
	return TRUE

/obj/item/organ/internal/cyberimp/chest/scanner/can_monitor_medical_scan(mob/user, mob/living/patient, scan_kind)
	return patient == user && activate_allowed(user = user, silent = TRUE)

//Custom Content. New N-pump, and 3 'rehealer' augments
/obj/item/organ/cyberimp/chest/nutrimentextreme
	name = "Nutriment pump implant EXTREME"
	desc = "Этот имплант будет синтезировать и перекачивать в ваш кровоток небольшое количество питательных веществ, когда вы голодны. Эта версия насоса также обеспечивает правильную подачу воды."
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "pumpextreme"
	slot = ORGAN_SLOT_STOMACH_AID
	var/poison_amount = 5
	var/thrist_threshold = THIRST_LEVEL_BIT_THIRSTY
	var/hunger_threshold = NUTRITION_LEVEL_HUNGRY

/obj/item/organ/cyberimp/chest/nutrimentextreme/on_life(seconds, times_fired)	// Check if this user can process thrist/hunger at all. Yes this is a total mess, but works fine, doesn't cause any runtimes.
	. = ..()
	if(!. || HAS_TRAIT(owner, TRAIT_NO_PROCESS_FOOD))
		return

	if(owner.thirst <= thrist_threshold)
		to_chat(owner, "<span class='notice'>You feel less thirsty...</span>")
		owner.adjust_thirst(owner.thirst, THIRST_LEVEL_VERY_QUENCHED)

	if(owner.nutrition <= hunger_threshold)
		to_chat(owner, "<span class='notice'>You feel less hungry...</span>")
		owner.adjust_nutrition(owner.nutrition, NUTRITION_LEVEL_FULL)

/obj/item/organ/cyberimp/chest/nutrimentextreme/emp_act(severity)
	. = ..()
	if(!owner || . & EMP_PROTECT_SELF)
		return
	owner.reagents.add_reagent(/datum/reagent/toxin/bad_food, poison_amount * severity/100)
	to_chat(owner, "<span class='warning'>You feel like your insides are burning.</span>")

/obj/item/organ/cyberimp/chest/healer
	name = "Broken Healer implant"
	desc = "Имплантат сломан и бесполезен."
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "healerbrute"
	slot = ORGAN_SLOT_HEART_AID
	var/brute_heal = 0
	var/fire_heal = 0
	var/tox_heal = 0
	var/oxy_heal = 0

/obj/item/organ/cyberimp/chest/healer/on_life()
	. = ..()
	if(!.)
		return
	heal(FALSE)

#define HEAL_FORMULA(amount) round((kill ? amount : -amount)*multiplier, 0.1)

/obj/item/organ/cyberimp/chest/healer/proc/heal(kill = FALSE, multiplier = 1)
	if(brute_heal)
		owner.adjustBruteLoss(HEAL_FORMULA(brute_heal), FALSE)
	if(fire_heal)
		owner.adjustFireLoss(HEAL_FORMULA(fire_heal), FALSE)
	if(tox_heal)
		owner.adjustToxLoss(HEAL_FORMULA(tox_heal), FALSE, TRUE) // don't kill slimes
	if(oxy_heal)
		owner.adjustOxyLoss(HEAL_FORMULA(oxy_heal), FALSE)

#undef HEAL_FORMULA

/obj/item/organ/cyberimp/chest/healer/emp_act(severity)
	. = ..()
	if(!owner || (. & EMP_PROTECT_SELF))
		return
	to_chat(owner, span_warning("Вы чувствуете жжение от [src] в вашей груди!"))
	heal(TRUE, severity*0.2)

/obj/item/organ/cyberimp/chest/healer/bruteburn
	name = "Healer-BB implant"
	desc = "Этот имплантат будет медленно устранять локализованные повреждения, которые он сможет обнаружить. Эта версия лечит только грубые и огненные раны!"
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "healerbrute"
	brute_heal = HEALER_IMPLANT_HEAL_AMOUNT
	fire_heal = HEALER_IMPLANT_HEAL_AMOUNT

/obj/item/organ/cyberimp/chest/healer/toxoxy
	name = "Healer-TO implant"
	desc = "Этот имплантат будет медленно устранять локализованные повреждения, которые он сможет обнаружить. Эта версия отфильтровывает токсины, а также учитывает недостаток кислорода в крови!"
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "healertox"
	slot = ORGAN_SLOT_HEART_AID
	tox_heal = HEALER_IMPLANT_HEAL_AMOUNT
	oxy_heal = HEALER_IMPLANT_HEAL_AMOUNT

//Ultimate version of healer
/obj/item/organ/cyberimp/chest/healer/revitilzer
	name = "Revitalizing Cortex"
	desc = "Этот прикрепляемый к коре туловища оптимизирует процессы организма, чтобы сохранить тело. Обеспечивает общий базовый ремонт."
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "revitilizer"
	slot = ORGAN_SLOT_HEART_AID
	brute_heal = HEALER_IMPLANT_HEAL_AMOUNT
	fire_heal = HEALER_IMPLANT_HEAL_AMOUNT
	tox_heal = HEALER_IMPLANT_HEAL_AMOUNT
	oxy_heal = HEALER_IMPLANT_HEAL_AMOUNT

#undef HEALER_IMPLANT_HEAL_AMOUNT
