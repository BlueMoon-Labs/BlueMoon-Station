// В faction остаётся совместимый список для ИИ. Компонент получает только временные источники.
/datum/component/sourced_effect/faction_membership
	var/list/added = list()

/datum/component/sourced_effect/faction_membership/accepts_value(value)
	return length(value) && (islist(value) || istext(value))

/datum/component/sourced_effect/faction_membership/merge(list/previous, value)
	var/mob/body = parent
	var/list/contribution = previous || list()
	contribution |= value
	// Запись, существовавшую до первого источника, при снятии оставляем в теле.
	for(var/id in contribution)
		if(!(id in body.faction))
			added |= id
			body.faction |= id
	return contribution

/datum/component/sourced_effect/faction_membership/withdraw(list/old_value)
	var/mob/body = parent
	var/list/expired = old_value & added
	for(var/other in grants)
		expired -= grants[other]
	body.faction -= expired
	added -= expired

/datum/component/sourced_effect/faction_membership/UnregisterFromParent()
	var/mob/body = parent
	body.faction -= added
	added.Cut()
	return ..()

// Постоянное право может появиться уже после того, как его выдал временный источник.
/mob/proc/add_faction(factions)
	if(isnull(factions))
		return
	if(!islist(faction))
		faction = list(faction)
	var/list/permanent = islist(factions) ? factions : list(factions)
	faction |= permanent
	var/datum/component/sourced_effect/faction_membership/memberships = GetComponent(/datum/component/sourced_effect/faction_membership)
	if(memberships)
		memberships.added -= permanent

/mob/proc/grant_factions(datum/source, factions)
	if(QDELETED(src) || QDELETED(source) || !length(factions))
		return
	// Регистрация завершается до сигнала добавления компонента. На нём источник уже можно отозвать.
	AddComponent(/datum/component/sourced_effect/faction_membership, source, factions)

/mob/proc/revoke_factions(datum/source)
	var/datum/component/sourced_effect/faction_membership/memberships = GetComponent(/datum/component/sourced_effect/faction_membership)
	memberships?.revoke(source)

// В клоне вид, органы и роль подключатся заново. Временный допуск не должен стать постоянным.
/mob/proc/copy_permanent_factions()
	var/datum/component/sourced_effect/faction_membership/memberships = GetComponent(/datum/component/sourced_effect/faction_membership)
	return memberships ? (faction - memberships.added) : faction?.Copy()
