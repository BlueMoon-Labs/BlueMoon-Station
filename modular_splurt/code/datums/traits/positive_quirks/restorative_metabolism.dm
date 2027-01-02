/datum/quirk/restorative_metabolism
	name = "Восстановительный Метаболизм"
	desc = "Ваше органическое тело обладает дифференцированной способностью к восстановлению, что позволяет вам медленно восстанавливаться после травм за счёт сытости. Однако обратите внимание, что критические травмы, ранения или генетические повреждения все равно потребуют медицинской помощи."
	value = 3
	gain_text = span_notice("Вы чувствуете прилив жизненной силы, проходящей через ваше тело...")
	lose_text = span_notice("Вы чувствуете, как ваши улучшенные способности к восстановлению исчезают...")
	organ_grants = list(ORGAN_SLOT_RESTORATIVE_GLAND = /obj/item/organ/accessory/periodic/restorative)

/obj/item/organ/accessory/periodic/restorative
	name = "regenerative gland"
	desc = "Железа расходует питательные вещества для восстановления повреждённых тканей."
	icon_state = "stomach-p"
	slot = ORGAN_SLOT_RESTORATIVE_GLAND
	granted_traits = list(TRAIT_RESTORATIVE_METABOLISM)

/obj/item/organ/accessory/periodic/restorative/process_body(mob/living/carbon/body)
	if(body.nutrition <= 100 || !(body.getBruteLoss_nonProsthetic() + body.getFireLoss_nonProsthetic() + body.getToxLoss()))
		return
	var/heal_multiplier = body.getMaxHealth() / 100
	// Протезы не запускают лечение, но по-прежнему учитываются при оценке тяжести ранения.
	if(body.getFireLoss() * 2 + body.getBruteLoss() > 50 * heal_multiplier)
		heal_multiplier *= 0.5
	body.adjustBruteLoss(-0.6 * heal_multiplier, forced = TRUE)
	if(!QDELETED(body) && owner == body && effects_applied)
		body.adjustFireLoss(-0.2 * heal_multiplier, forced = TRUE)
	if(!QDELETED(body) && owner == body && effects_applied)
		body.adjustToxLoss(-0.2 * heal_multiplier, forced = TRUE)
	// Уже начатый цикл оплачивает прежнее тело, даже если реакция на лечение сняла железу.
	if(!QDELETED(body))
		body.adjust_nutrition(-0.5)
