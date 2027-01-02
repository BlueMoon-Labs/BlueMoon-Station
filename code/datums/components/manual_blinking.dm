/datum/component/manual_blinking
	dupe_mode = COMPONENT_DUPE_UNIQUE

	var/obj/item/organ/eyes/E
	var/warn_grace = FALSE
	var/warn_dying = FALSE
	var/last_blink
	var/check_every = 20 SECONDS
	var/grace_period = 6 SECONDS
	var/damage_rate = 1 // organ damage taken per tick
	var/list/valid_emotes = list(/datum/emote/sound/human/carbon/blink, /datum/emote/sound/human/carbon/blink_r)

/datum/component/manual_blinking/Initialize()
	if(!iscarbon(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/manual_blinking/Destroy(force, silent)
	if(!silent && !QDELETED(parent))
		to_chat(parent, span_notice("Вы снова моргаете автоматически."))
	if(force && iscarbon(parent))
		UnregisterFromParent()
	return ..()

/datum/component/manual_blinking/RegisterWithParent()
	ADD_TRAIT(parent, TRAIT_PREVENT_BLINK_LOOPS, REF(src))
	RegisterSignal(parent, COMSIG_MOB_EMOTE, PROC_REF(check_emote))
	RegisterSignals(parent, list(COMSIG_MOB_ORGAN_ADD, COMSIG_MOB_ORGAN_REMOVE, COMSIG_MOB_STATCHANGE), PROC_REF(sync_eyes))
	sync_eyes(parent)
	if(E)
		to_chat(parent, span_notice("Вы внезапно осознаёте, что теперь вам нужно моргать вручную."))

/datum/component/manual_blinking/UnregisterFromParent()
	REMOVE_TRAIT(parent, TRAIT_PREVENT_BLINK_LOOPS, REF(src))
	UnregisterSignal(parent, list(COMSIG_MOB_EMOTE, COMSIG_MOB_ORGAN_ADD, COMSIG_MOB_ORGAN_REMOVE, COMSIG_MOB_STATCHANGE))
	E = null
	STOP_PROCESSING(SSdcs, src)

// Читаем слот после установки или снятия. Пересадка другого органа не сбрасывает интервал.
/datum/component/manual_blinking/proc/sync_eyes(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent)
		return
	var/obj/item/organ/eyes/current
	if(!QDELETED(body) && body.stat != DEAD)
		current = body.getorganslot(ORGAN_SLOT_EYES)
	if(!istype(current) || QDELETED(current) || current.owner != body)
		current = null
	if(current == E)
		return
	E = current
	if(!E)
		STOP_PROCESSING(SSdcs, src)
		return
	last_blink = world.time
	warn_grace = FALSE
	warn_dying = FALSE
	START_PROCESSING(SSdcs, src)

/datum/component/manual_blinking/process()
	var/mob/living/carbon/body = parent
	if(QDELETED(body) || body.stat == DEAD || QDELETED(E) || E.owner != body || body.getorganslot(ORGAN_SLOT_EYES) != E)
		E = null
		return PROCESS_KILL

	if(world.time > (last_blink + check_every + grace_period))
		if(!warn_dying)
			to_chat(body, span_userdanger("Глаза пересыхают! Срочно моргните (*blink)!"))
			warn_dying = TRUE

		if(!(body.status_flags & GODMODE))
			E.applyOrganDamage(damage_rate)
	else if(world.time > (last_blink + check_every))
		if(!warn_grace)
			to_chat(body, span_danger("Вам хочется моргнуть (*blink)."))
			warn_grace = TRUE

/datum/component/manual_blinking/proc/check_emote(mob/living/carbon/user, datum/emote/emote)
	SIGNAL_HANDLER
	if(QDELETED(src) || user != parent || QDELETED(E) || E.owner != user || user.stat == DEAD)
		return
	if(emote.type in valid_emotes)
		warn_grace = FALSE
		warn_dying = FALSE
		last_blink = world.time
