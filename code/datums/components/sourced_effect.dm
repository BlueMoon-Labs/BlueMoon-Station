// Каждый источник задаёт один вклад. Компонент объединяет их и слушает тело один раз.
/datum/component/sourced_effect
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS
	var/list/grants = list()

/datum/component/sourced_effect/Initialize(datum/source, value)
	if(!ismob(parent) || QDELETED(source) || !accepts_value(value))
		return COMPONENT_INCOMPATIBLE
	grant(source, value)

/datum/component/sourced_effect/InheritComponent(datum/component/other, original, datum/source, value)
	if(original && !QDELETED(source) && accepts_value(value))
		grant(source, value)

/datum/component/sourced_effect/proc/accepts_value(value)
	return FALSE

/datum/component/sourced_effect/RegisterWithParent()
	RegisterSignal(parent, COMSIG_SPECIES_LOSS, PROC_REF(on_source_removed))
	RegisterSignal(parent, COMSIG_MOB_ORGAN_REMOVE, PROC_REF(on_organ_removed))

/datum/component/sourced_effect/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_SPECIES_LOSS, COMSIG_MOB_ORGAN_REMOVE))
	for(var/datum/source as anything in grants)
		UnregisterSignal(source, COMSIG_PARENT_QDELETING)
	grants.Cut()

/datum/component/sourced_effect/proc/grant(datum/source, value)
	if(!(source in grants))
		RegisterSignal(source, COMSIG_PARENT_QDELETING, PROC_REF(revoke))
	grants[source] = merge(grants[source], value)

/datum/component/sourced_effect/proc/merge(previous, value)
	return value

/datum/component/sourced_effect/proc/on_source_removed(mob/body, datum/source)
	SIGNAL_HANDLER
	if(body == parent)
		revoke(source)

/datum/component/sourced_effect/proc/on_organ_removed(mob/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(body == parent && organ.owner != body)
		revoke(organ)

/datum/component/sourced_effect/proc/revoke(datum/source)
	SIGNAL_HANDLER
	if(QDELETED(src) || !parent || !(source in grants))
		return
	UnregisterSignal(source, COMSIG_PARENT_QDELETING)
	var/old_value = grants[source]
	grants -= source
	if(!length(grants))
		qdel(src)
		return
	withdraw(old_value)

// Последний вклад снимается целиком в UnregisterFromParent().
/datum/component/sourced_effect/proc/withdraw(old_value)
	return
