/obj/item/mod/control/proc/can_transfer_card(mob/user, obj/item/aicard/card, mob/living/silicon/ai/pilot, to_card, datum/mind/person)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || !is_open() || QDELETED(pilot) || QDELETED(card) || card.flush || QDELETED(user) || user.incapacitated() || !user.Adjacent(src) || card.loc != user || !user.is_holding(card))
		return FALSE
	var/mob/living/silicon/operator_body = pilot.deployed_shell || pilot
	if(QDELETED(operator_body) || operator_body.mind != person || (person && (QDELETED(person) || person.current != operator_body)))
		return FALSE
	if(to_card)
		return ai == pilot && pilot.loc == src && !card.AI
	return !ai && card.AI == pilot && pilot.loc == card && !pilot.stat && operator_body.client

/obj/item/mod/control/transfer_ai(interaction, mob/user, mob/living/silicon/ai/intAI, obj/item/aicard/card)
	if(!..() || QDELETED(card) || QDELETED(user) || !user.is_holding(card))
		return FALSE
	if(!is_open())
		balloon_alert(user, "откройте панель костюма!")
		return FALSE
	var/to_card = interaction == AI_TRANS_TO_CARD
	if(to_card)
		if(!isAI(ai))
			balloon_alert(user, ai ? "этот ИИ несовместим с картой!" : "в костюме нет ИИ!")
			return FALSE
		intAI = ai
	else if(interaction == AI_TRANS_FROM_CARD)
		if(ai || !card.AI || intAI != card.AI)
			balloon_alert(user, ai ? "в костюме уже есть ИИ!" : "на карте нет ИИ!")
			return FALSE
	else
		return FALSE
	var/mob/living/silicon/operator_body = intAI.deployed_shell || intAI
	var/datum/callback/check = CALLBACK(src, PROC_REF(can_transfer_card), user, card, intAI, to_card, operator_body.mind)
	if(!check.Invoke())
		balloon_alert(user, "перенос ИИ недоступен!")
		return FALSE
	balloon_alert(user, to_card ? "начат перенос на карту…" : "начат перенос в костюм…")
	if(!do_after(user, 5 SECONDS, target = src, extra_checks = check) || !check.Invoke() || !intAI.disconnect_shell() || !check.Invoke())
		if(!QDELETED(user) && !QDELETED(src))
			balloon_alert(user, "перенос прерван!")
		return FALSE
	if(to_card)
		intAI.forceMove(card)
		if(QDELETED(intAI) || QDELETED(card) || intAI.loc != card || card.AI)
			return FALSE
		card.AI = intAI
		intAI.ai_restore_power()
		intAI.set_control_disabled(TRUE)
		intAI.radio_enabled = FALSE
		for(var/datum/action/action as anything in actions)
			action.Remove(intAI)
		intAI.controlled_equipment = null
		intAI.remote_control = null
		if(ai == intAI)
			ai = null
		balloon_alert(intAI, "вы перенесены на карту")
		balloon_alert(user, "ИИ перенесён на карту")
		return TRUE
	if(!ai_enter_mod(intAI))
		return FALSE
	if(!QDELETED(card) && card.AI == intAI)
		card.AI = null
	balloon_alert(user, "ИИ перенесён в костюм")
	return TRUE

/obj/item/mod/control/proc/ai_enter_mod(mob/living/silicon/ai/new_ai)
	new_ai.forceMove(src)
	if(QDELETED(src) || QDELETED(new_ai) || new_ai.loc != src || ai)
		return FALSE
	ai = new_ai
	new_ai.set_control_disabled(FALSE)
	new_ai.radio_enabled = TRUE
	new_ai.ai_restore_power()
	new_ai.cancel_camera()
	new_ai.controlled_equipment = src
	new_ai.remote_control = src
	balloon_alert(new_ai, "вы перенесены в костюм")
	for(var/datum/action/action as anything in actions)
		action.Grant(ai)
	return TRUE

/**
 * Simple proc to insert the pAI into the MODsuit.
 *
 * user - The person trying to put the pAI into the MODsuit.
 * card - The pAI card we're slotting in the MODsuit.
 */

/obj/item/mod/control/proc/insert_pai(mob/user, obj/item/paicard/card)
	if(!can_insert_pai(card, user))
		return FALSE
	balloon_alert(user, "transferring to suit...")
	if(!do_after(user, 5 SECONDS, target = src))
		return FALSE
	if(!can_insert_pai(card, user) || !user.transferItemToLoc(card, src))
		return FALSE
	return connect_pai(card)

/obj/item/mod/control/proc/can_insert_pai(obj/item/paicard/card, mob/user)
	if(ai || !can_install_pai || QDELETED(card) || QDELETED(user) || !user.Adjacent(src) || !user.is_holding(card))
		return FALSE
	if(!card.pai?.mind || card.pai.holoform || card.pai.loc != card)
		balloon_alert(user, "pAI must be folded and responsive!")
		return FALSE
	return user.is_holding(card)

/obj/item/mod/control/proc/connect_pai(obj/item/paicard/card)
	if(ai || !can_install_pai || QDELETED(card?.pai) || card.loc != src)
		return FALSE
	var/mob/living/silicon/pai/pai = card.pai
	card.moveToNullspace()
	ai = pai
	pai.canholo = FALSE
	pai.remote_control = src
	RegisterSignal(pai, COMSIG_PARENT_QDELETING, PROC_REF(on_pai_deleted))
	RegisterSignal(pai, COMSIG_MOB_ALTCLICKON, PROC_REF(on_ai_click))
	pai.forceMove(src)
	pai.reset_perspective()
	for(var/datum/action/item_action/mod/action in actions)
		action.Grant(pai)
	balloon_alert(pai, "transferred to a suit")
	return TRUE

/obj/item/mod/control/proc/extract_pai(mob/user, forced = FALSE, feedback = TRUE)
	if(!ispAI(ai))
		return FALSE
	var/mob/living/silicon/pai/current_pai = ai
	if(!forced)
		if(!user || !user.Adjacent(src) || !is_open())
			if(user && feedback)
				balloon_alert(user, "open the suit panel!")
			return FALSE
		if(!do_after(user, 5 SECONDS, target = src))
			return FALSE
		if(ai != current_pai || !is_open() || !user.Adjacent(src))
			return FALSE
	remove_pai(feedback)
	if(feedback && user)
		balloon_alert(user, "pAI removed from the suit")
	return TRUE

/obj/item/mod/control/proc/remove_pai(feedback = FALSE)
	if(!ispAI(ai))
		return FALSE
	var/mob/living/silicon/pai/pai = ai
	disconnect_pai(pai)
	var/obj/item/paicard/card = pai.card
	if(!QDELETED(card))
		card.forceMove(drop_location())
		pai.forceMove(card)
	pai.reset_perspective()
	if(feedback)
		balloon_alert(pai, "removed from a suit")
	return TRUE

/obj/item/mod/control/proc/disconnect_pai(mob/living/silicon/pai/pai)
	UnregisterSignal(pai, list(COMSIG_PARENT_QDELETING, COMSIG_MOB_ALTCLICKON))
	for(var/datum/action/item_action/mod/action in actions)
		if(action.owner == pai)
			action.Remove(pai)
	remove_module_actions(pai)
	SStgui.close_user_uis(pai, src)
	pai.remote_control = null
	pai.canholo = TRUE
	ai = null

/obj/item/mod/control/proc/on_pai_deleted(mob/living/silicon/pai/source)
	SIGNAL_HANDLER
	disconnect_pai(source)

/obj/item/mod/control/proc/on_ai_click(mob/source, atom/target)
	SIGNAL_HANDLER
	if(source != ai || source.incapacitated() || !selected_module?.active || !selected_module.have_shortcut_activation)
		return
	INVOKE_ASYNC(src, PROC_REF(use_ai_module), source, target)
	return COMSIG_MOB_CANCEL_CLICKON

/obj/item/mod/control/proc/use_ai_module(mob/user, atom/target)
	if(user != ai || user.incapacitated() || !selected_module?.active || !selected_module.have_shortcut_activation)
		return FALSE
	return selected_module.on_select_use(target)

#define MOVE_DELAY 2
#define WEARER_DELAY 1
#define LONE_DELAY 5
#define CELL_PER_STEP (DEFAULT_CHARGE_DRAIN * 2.5)
#define AI_FALL_TIME (1 SECONDS)

/obj/item/mod/control/relaymove(mob/user, direction)
	if((!is_active() && wearer) || !check_charge(CELL_PER_STEP)  || user != ai || !COOLDOWN_FINISHED(src, cooldown_mod_move) || (wearer?.pulledby?.grab_state > GRAB_PASSIVE))
		return FALSE
	var/timemodifier = MOVE_DELAY * (ISDIAGONALDIR(direction) ? SQRT_2 : 1) * (wearer ? WEARER_DELAY : LONE_DELAY)
	if(wearer && !wearer.Process_Spacemove(direction))
		return FALSE
	else if(!wearer && (!has_gravity() || !isturf(loc)))
		return FALSE
	COOLDOWN_START(src, cooldown_mod_move, movedelay * timemodifier + slowdown)
	subtract_charge(CELL_PER_STEP)
	playsound(src, 'sound/mecha/mechmove01.ogg', 25, TRUE)
	if(ismovable(wearer?.loc))
		return wearer.loc.relaymove(wearer, direction)
	else if(wearer)
		ADD_TRAIT(wearer, TRAIT_MOBILITY_NOREST, MOD_TRAIT)
		addtimer(CALLBACK(src, PROC_REF(ai_fall)), AI_FALL_TIME, TIMER_UNIQUE | TIMER_OVERRIDE)
	var/atom/movable/mover = wearer || src
	return step(mover, direction)

#undef MOVE_DELAY
#undef WEARER_DELAY
#undef LONE_DELAY
#undef CELL_PER_STEP
#undef AI_FALL_TIME

/obj/item/mod/control/proc/ai_fall()
	if(!wearer)
		return
	REMOVE_TRAIT(wearer, TRAIT_MOBILITY_NOREST, MOD_TRAIT)

/obj/item/mod/control/ui_state(mob/user)
	if(user == ai)
		return GLOB.contained_state
	return ..()
