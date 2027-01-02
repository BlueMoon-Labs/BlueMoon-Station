// Прежний интерфейс для врождённых и временных способностей. У экземпляров органов свой источник.
/datum/element/ventcrawling
	element_flags = ELEMENT_BESPOKE | ELEMENT_DETACH
	id_arg_index = 2
	var/list/expiry_timers

/datum/element/ventcrawling/Attach(datum/target, duration = 0, given_tier = VENTCRAWLER_NUDE)
	. = ..()
	if(. == ELEMENT_INCOMPATIBLE || !isliving(target))
		return ELEMENT_INCOMPATIBLE
	if(QDELETED(target) || given_tier == VENTCRAWLER_NONE)
		UnregisterSignal(target, COMSIG_PARENT_QDELETING)
		return
	if(duration > 0)
		deltimer(expiry_timers?[target])
		LAZYSET(expiry_timers, target, addtimer(CALLBACK(src, PROC_REF(Detach), target), duration, TIMER_STOPPABLE))
	target.AddComponent(/datum/component/sourced_effect/ventcrawling, src, given_tier)

/datum/element/ventcrawling/Detach(datum/target)
	if(expiry_timers?[target])
		deltimer(expiry_timers[target])
		LAZYREMOVE(expiry_timers, target)
	var/datum/component/sourced_effect/ventcrawling/access = target.GetComponent(/datum/component/sourced_effect/ventcrawling)
	access?.revoke(src)
	return ..()

/datum/component/sourced_effect/ventcrawling

/datum/component/sourced_effect/ventcrawling/accepts_value(value)
	return isliving(parent) && (value == VENTCRAWLER_NUDE || value == VENTCRAWLER_ALWAYS)

/datum/component/sourced_effect/ventcrawling/RegisterWithParent()
	. = ..()
	RegisterSignal(parent, COMSIG_CHECK_VENTCRAWL, PROC_REF(check_ventcrawl))
	RegisterSignal(parent, COMSIG_HANDLE_VENTCRAWL, PROC_REF(enter_vent))
	to_chat(parent, span_notice("Теперь вы можете перемещаться по вентиляции. Нажмите Alt и щёлкните по вентиляционной решётке."))

/datum/component/sourced_effect/ventcrawling/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_HANDLE_VENTCRAWL, COMSIG_CHECK_VENTCRAWL))
	if(!QDELETED(parent))
		to_chat(parent, span_notice("Вы больше не можете перемещаться по вентиляции."))
	return ..()

/datum/component/sourced_effect/ventcrawling/proc/check_ventcrawl(mob/living/body)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent)
		return VENTCRAWLER_NONE
	for(var/source in grants)
		if(grants[source] == VENTCRAWLER_ALWAYS)
			return VENTCRAWLER_ALWAYS
	return length(grants) ? VENTCRAWLER_NUDE : VENTCRAWLER_NONE

/datum/component/sourced_effect/ventcrawling/proc/enter_vent(mob/living/body, atom/vent)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent || QDELETED(body) || QDELETED(vent) || !body.Adjacent(vent))
		return FALSE
	INVOKE_ASYNC(body, TYPE_PROC_REF(/mob/living, handle_ventcrawl), vent)
	return TRUE
