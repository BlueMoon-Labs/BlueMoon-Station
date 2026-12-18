/obj/item/coin/antagtoken/metashop
	name = "Token"
	desc = "Пластиковая безделушка.."
	icon_state = "coin_valid"
	var/antag_type = null
	var/metashop_refund_amount = 0
	var/metashop_purchaser_ckey
	var/activation_verb_text = "получить особую роль"
	var/metashop_round_limit_key = null
	/// Типы геймодов, в которых жетон метамагазина нельзя активировать.
	/// istype() ловит и /datum/game_mode/extended, и announced (config_tag "Extended" с большой буквы).
	var/list/disallowed_game_modes = list(/datum/game_mode/extended)
	/// Типы раундов, в которых жетон метамагазина нельзя активировать.
	/// Нужно отдельно от disallowed_game_modes: у динамика нет отдельных датумов на вариацию round_type.
	var/list/disallowed_round_types = list(ROUNDTYPE_EXTENDED, ROUNDTYPE_DYNAMIC_LIGHT)

/obj/item/coin/antagtoken/metashop/examine(mob/user)
	. = ..()

/obj/item/coin/antagtoken/metashop/AltClick(mob/user)
	try_activate(user)

/obj/item/coin/antagtoken/metashop/CtrlClick(mob/user)
	if(try_metashop_refund(user))
		return
	. = ..()

/obj/item/coin/antagtoken/metashop/proc/try_metashop_refund(mob/user)
	if(metashop_refund_amount <= 0)
		return FALSE
	if(!isliving(user))
		return FALSE
	if(!user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		return FALSE
	if(!user.client?.ckey)
		return FALSE
	var/mob/living/L = user
	if(L.incapacitated())
		to_chat(L, span_warning("Сейчас вы не можете сделать это."))
		return TRUE
	if(src.loc != L && !L.is_holding(src))
		to_chat(L, span_warning("Держите жетон при себе."))
		return TRUE
	if(metashop_purchaser_ckey && L.client.ckey != metashop_purchaser_ckey)
		to_chat(L, span_warning("Вернуть жетон в казначейство может только тот, кто его купил."))
		return TRUE
	var/refund_ckey = metashop_purchaser_ckey || L.client.ckey
	SSmetadollars.metadollar_adjust(metashop_refund_amount, refund_ckey, L.client.key)
	if(metashop_round_limit_key)
		SSmetadollars.unregister_round_limited_purchase(metashop_round_limit_key)
	playsound(L, 'sound/items/coinflip.ogg', 50, TRUE)
	to_chat(L, span_notice("Жетон обменян на [metashop_refund_amount] М$."))
	qdel(src)
	return TRUE

/obj/item/coin/antagtoken/metashop/proc/try_activate(mob/user)
	if(!isliving(user))
		return FALSE
	if(!user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		return FALSE
	if(!ishuman(user))
		to_chat(user, span_warning("Жетон не реагирует на вас."))
		return FALSE
	var/mob/living/carbon/human/H = user
	if(!H.mind)
		to_chat(H, span_warning("У вас нет разума — странно."))
		return FALSE
	if(H.stat != CONSCIOUS)
		to_chat(H, span_warning("Сейчас вы не в состоянии сосредоточиться на жетоне."))
		return FALSE
	if(SSticker.current_state != GAME_STATE_PLAYING || !SSticker.mode)
		to_chat(H, span_warning("Сейчас нельзя активировать жетон."))
		return FALSE
	var/mode_block = game_mode_blocked_reason()
	if(mode_block)
		to_chat(H, span_warning(mode_block))
		return FALSE
	if(!ispath(antag_type, /datum/antagonist))
		to_chat(H, span_warning("Жетон мёртвый — тип роли не задан."))
		return FALSE
	if(H.mind.has_antag_datum(antag_type))
		to_chat(H, span_warning(already_has_antag_message()))
		return FALSE
	if(LAZYLEN(H.mind.antag_datums))
		to_chat(H, span_warning(already_has_any_antag_message()))
		return FALSE
	var/extra_block = activation_extra_block_reason(H)
	if(extra_block)
		to_chat(H, span_warning(extra_block))
		return FALSE
	var/datum/antagonist/T = H.mind.add_antag_datum(antag_type)
	if(!T)
		to_chat(H, span_warning(role_unavailable_message()))
		return FALSE
	playsound(H, 'sound/items/coinflip.ogg', 50, TRUE)
	on_activation_success(H, T)
	qdel(src)
	return TRUE

/obj/item/coin/antagtoken/metashop/proc/already_has_antag_message()
	return "Вы уже связаны с силами, с которыми хотел бы связаться жетон."

/// Текст отказа, если у персонажа уже есть любой антагонизм, а не только тот, что даёт жетон.
/obj/item/coin/antagtoken/metashop/proc/already_has_any_antag_message()
	return "Вы уже связаны с силами, которые не позволят жетону дать вам ещё одну роль."

/// Текст причины, по которой жетон нельзя активировать в текущем режиме игры, либо null.
/// Проверяются и тип геймода, и round_type: не каждый режим, помеченный как Extended, выставляется в SSticker.mode.
/obj/item/coin/antagtoken/metashop/proc/game_mode_blocked_reason()
	if(disallowed_game_modes)
		for(var/mode_type in disallowed_game_modes)
			if(ispath(mode_type) && istype(SSticker?.mode, mode_type))
				return game_mode_block_message()
	if(disallowed_round_types && (GLOB.round_type in disallowed_round_types))
		return game_mode_block_message()
	return null

/obj/item/coin/antagtoken/metashop/proc/game_mode_block_message()
	return "Жетон метамагазина недоступен в режимах Extended и Dynamic Light."

/obj/item/coin/antagtoken/metashop/proc/role_unavailable_message()
	return "Жетон нагревается и остывает — роль недоступна."

/obj/item/coin/antagtoken/metashop/proc/on_activation_success(mob/living/carbon/human/H, datum/antagonist/T)

/obj/item/coin/antagtoken/metashop/proc/activation_extra_block_reason(mob/living/carbon/human/H)
	return null

/obj/item/coin/antagtoken/metashop/proc/metashop_protected_roles_block_message()
	return "Жетон недоступен для командования и службы безопасности."

/obj/item/coin/antagtoken/metashop/proc/metashop_traitor_mode_restricted_jobs()
	var/datum/game_mode/traitor/checker = new
	. = checker.restricted_jobs.Copy()
	metashop_append_traitor_protected_jobs(., checker)
	qdel(checker)

/obj/item/coin/antagtoken/metashop/proc/metashop_append_traitor_protected_jobs(list/jobs, datum/game_mode/traitor/checker)
	if(CONFIG_GET(flag/protect_roles_from_antagonist))
		jobs += checker.protected_jobs
	if(CONFIG_GET(flag/protect_assistant_from_antagonist))
		jobs += "Assistant"

/obj/item/coin/antagtoken/metashop/traitor
	name = "Traitor Radio"
	desc = "Пластиковая безделушка с отметиной InteQ. Одноразовая."
	antag_type = /datum/antagonist/traitor
	metashop_refund_amount = METASHOP_TRAITOR_TOKEN_REFUND_COST
	activation_verb_text = "получить роль предателя"
	metashop_round_limit_key = METASHOP_ANTAG_TOKEN_TRAITOR_LIMIT_KEY
	icon = 'modular_bluemoon/krashly/icons/obj/inteq-uplink.dmi'
	icon_state = "inteq-uplink"

/obj/item/coin/antagtoken/metashop/traitor/examine(mob/user)
	. = ..()
	. += span_notice("Активация: <b>Alt+ЛКМ</b> — [activation_verb_text].")
	. += span_notice("Возврат: <b>Ctrl+ЛКМ</b> — обменять на [metashop_refund_amount] М$ (пока не активирован).")

/obj/item/coin/antagtoken/metashop/traitor/activation_extra_block_reason(mob/living/carbon/human/H)
	if(jobban_isbanned(H, ROLE_TRAITOR) || jobban_isbanned(H, ROLE_INTEQ))
		return "Вам запрещена роль предателя."
	var/list/jobs = metashop_traitor_mode_restricted_jobs()
	if(H.job in jobs)
		return metashop_protected_roles_block_message()
	return null

/obj/item/coin/antagtoken/metashop/traitor/on_activation_success(mob/living/carbon/human/H, datum/antagonist/T)
	to_chat(H, span_bolddanger("Вы чувствуете холодок по спине. Система отмечает вас как угрозу экипажу."))
	message_admins("[key_name_admin(H)] активировал метамагазинный жетон предателя.")
	log_game("Metashop antag token: [key_name(H)] became traitor via coin.")

/obj/item/coin/antagtoken/metashop/traitor/attack_self(mob/user)
	return TRUE

/obj/item/coin/antagtoken/metashop/changeling
	name = "Changeling Biomass"
	desc = "Странный биополимерный жетон. Он слегка шевелится в руке."
	antag_type = /datum/antagonist/changeling
	metashop_refund_amount = METASHOP_TRAITOR_TOKEN_REFUND_COST
	activation_verb_text = "стать генокрадом"
	icon = 'icons/obj/chemical.dmi'
	icon_state = "blob"

/obj/item/coin/antagtoken/metashop/changeling/examine(mob/user)
	. = ..()
	. += span_notice("Активация: <b>Alt+ЛКМ</b> — [activation_verb_text].")
	. += span_notice("Возврат: <b>Ctrl+ЛКМ</b> — обменять на [metashop_refund_amount] М$ (пока не активирован).")

/obj/item/coin/antagtoken/metashop/changeling/activation_extra_block_reason(mob/living/carbon/human/H)
	if(jobban_isbanned(H, ROLE_CHANGELING) || jobban_isbanned(H, ROLE_INTEQ))
		return "Вам запрещена роль генокрада."
	return null

/obj/item/coin/antagtoken/metashop/changeling/on_activation_success(mob/living/carbon/human/H, datum/antagonist/T)
	to_chat(H, span_bolddanger("Вы ощущаете, как ваше тело перестраивается и жаждет новой плоти."))
	message_admins("[key_name_admin(H)] активировал метамагазинный жетон генокрада.")
	log_game("Metashop antag token: [key_name(H)] became changeling via coin.")

/obj/item/coin/antagtoken/metashop/changeling/attack_self(mob/user)
	return TRUE

/obj/item/coin/antagtoken/metashop/heretic
	name = "Heretic Token"
	desc = "Пластиковая монета с запретным знаком. Если прислушаться, из неё доносится едва различимый шёпот."
	antag_type = /datum/antagonist/heretic
	metashop_refund_amount = METASHOP_TRAITOR_TOKEN_REFUND_COST
	activation_verb_text = "стать еретиком"
	/// Игрок видит нейтральный отказ, точная причина уходит в лог один раз, пока не сменится.
	var/last_logged_block

/obj/item/coin/antagtoken/metashop/heretic/examine(mob/user)
	. = ..()
	. += span_notice("Активация: <b>Alt+ЛКМ</b> — [activation_verb_text].")
	. += span_notice("Возврат: <b>Ctrl+ЛКМ</b> — обменять на [metashop_refund_amount] М$ (пока не активирован).")
	. += span_notice("Не сработает после вызова эвакуации, при живом вознёсшемся и если еретиков уже хватает: на станции допускается один на каждые [HERETIC_CREW_PER_HERETIC] живого экипажа, но хотя бы один.")
	. += span_notice("От полученной роли можно отказаться в кодексе в первые минуты, но М$ за активированный жетон не возвращаются.")

/obj/item/coin/antagtoken/metashop/heretic/activation_extra_block_reason(mob/living/carbon/human/user)
	if(jobban_isbanned(user, ROLE_HERETIC) || jobban_isbanned(user, ROLE_INTEQ))
		return "Вам запрещена роль еретика."
	if(istype(SSticker.mode, /datum/game_mode/extended))
		return "Жетон «Еретик» недоступен в Extended."
	var/datum/dynamic_ruleset/roundstart/heretics/heretic_rule = new
	SSdirector.apply_role_protection(heretic_rule)
	var/is_restricted = (user.job in heretic_rule.restricted_roles)
	qdel(heretic_rule)
	if(is_restricted)
		return "Ваша должность не позволяет активировать жетон еретика."
	if(HAS_TRAIT(user, TRAIT_MINDSHIELD))
		return "Щит разума не пускает зов Мансуса: с имплантом защиты разума жетон еретика не активировать."
	var/limit_reason = heretic_injection_block_reason(heretic_limit_living_crew())
	if(limit_reason)
		if(limit_reason != last_logged_block)
			last_logged_block = limit_reason
			log_game("Metashop antag token: [key_name(user)] не активировал жетон еретика: [limit_reason].")
		return "Монета молчит: Мансус сейчас никого не зовёт. Жетон можно вернуть в казначейство (Ctrl+ЛКМ) или попробовать позже."
	return null

/obj/item/coin/antagtoken/metashop/heretic/on_activation_success(mob/living/carbon/human/user, datum/antagonist/antagonist)
	var/datum/antagonist/heretic/heretic = antagonist
	heretic.granted_by_token = TRUE
	to_chat(user, span_bolddanger("Шёпот монеты складывается в слова. Запретное знание открывается вам."))
	message_admins("[key_name_admin(user)] активировал метамагазинный жетон еретика.")
	log_game("Metashop antag token: [key_name(user)] became heretic via coin.")

/obj/item/coin/antagtoken/metashop/heretic/attack_self(mob/user)
	return TRUE
