/// Docks the target's pay
/datum/smite/dock_pay
	name = "Dock Pay"

/datum/smite/dock_pay/effect(client/user, mob/living/target)
	. = ..()
	if (!iscarbon(target))
		to_chat(user, span_warning("This must be used on a carbon mob."), confidential = TRUE)
		return
	var/mob/living/carbon/dude = target
	var/obj/item/card/id/card = dude.get_idcard(TRUE)
	if (!card)
		to_chat(user, span_warning("[dude] does not have an ID card on!"), confidential = TRUE)
		return
	if (!card.registered_account)
		to_chat(user, span_warning("[dude] does not have an ID card with an account!"), confidential = TRUE)
		return
	if (card.registered_account.account_balance == 0)
		to_chat(user,  span_warning("ID Card lacks any funds. No pay to dock."))
		return
	var/new_cost = tgui_input_number(usr, "Сколько удержать из зарплаты? Баланс: [card.registered_account.account_balance] кредитов.", "СОКРАЩЕНИЕ БЮДЖЕТА")
	if (!new_cost)
		return
	var/datum/bank_account/account = card.registered_account
	if (!account.has_money(new_cost))
		to_chat(user,  span_warning("ID Card lacked funds. Emptying account."))
		new_cost = account.account_balance
	if (!account.debit(new_cost, ECON_ADMIN, memo = "Удержание по итогам аттестации"))
		return
	account.bank_card_talk("[new_cost] credits deducted from your account based on performance review.")
	SEND_SOUND(target, 'sound/machines/buzz-sigh.ogg')
