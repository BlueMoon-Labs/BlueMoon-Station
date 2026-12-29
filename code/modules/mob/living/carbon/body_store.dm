// Владелец хранит запас при пересадке и подтверждает подключение привязанным проком.
// Сигнал задаёт единицу измерения. Несколько разных ответов не дают списать ресурс дважды.
/proc/find_body_store(mob/living/carbon/body, storage_signal)
	RETURN_TYPE(/datum/body_store)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(body) || !body.comp_lookup?[storage_signal])
		return null
	// Список действителен только на время опроса. Вложенный запрос получает свой экземпляр.
	var/static/list/available
	var/list/offers = available || list()
	available = null
	var/response = SEND_SIGNAL(body, storage_signal, offers)
	var/datum/body_store/storage = length(offers) == 1 ? offers[1] : null
	offers.Cut()
	available = offers
	if(!(response & COMPONENT_STORAGE_BLOCKED) && istype(storage) && !QDELETED(storage) && storage.storage_signal == storage_signal && storage.connected_to(body))
		return storage

/datum/body_store
	var/storage_signal
	var/datum/provider
	var/resolve_body
	var/amount
	var/capacity
	var/reserved = 0
	var/resolving = FALSE

/datum/body_store/New(datum/source, initial_amount, limit, owner_proc)
	..()
	provider = source
	resolve_body = owner_proc
	capacity = max(0, limit)
	amount = clamp(initial_amount, 0, capacity)

/datum/body_store/Destroy()
	provider = null
	return ..()

/datum/body_store/proc/current_body()
	RETURN_TYPE(/mob/living/carbon)
	SHOULD_NOT_SLEEP(TRUE)
	if(resolving || QDELETED(src) || QDELETED(provider) || !resolve_body || !provider.signal_enabled)
		return null
	var/datum/source = provider
	resolving = TRUE
	var/mob/living/carbon/body = call(source, resolve_body)()
	resolving = FALSE
	if(!QDELETED(src) && !QDELETED(body) && !QDELETED(source) && provider == source && source.signal_procs?[body]?[storage_signal])
		return body

/datum/body_store/proc/connected_to(mob/living/carbon/body)
	return !QDELETED(body) && current_body() == body && !QDELETED(src) && !QDELETED(body)

/datum/body_store/proc/adjust(mob/living/carbon/body, change, exact = FALSE)
	if(!isnum(change) || !connected_to(body))
		return FALSE
	var/next_amount = amount + change
	if(exact && (next_amount < 0 || next_amount > capacity - reserved))
		return FALSE
	var/previous = amount
	amount = clamp(next_amount, 0, capacity - reserved)
	changed(body, change, amount - previous)
	return TRUE

/datum/body_store/proc/changed(mob/living/carbon/body, requested, applied)
	return

// Резерв сохраняет место для возврата даже при пополнении и переносе между телами.
/datum/body_store/proc/reserve(mob/living/carbon/body, cost)
	if(!isnum(cost) || cost <= 0 || !connected_to(body) || cost > amount)
		return FALSE
	reserved += cost
	amount -= cost
	return TRUE

/datum/body_store/proc/settle(cost, success)
	if(QDELETED(src) || !isnum(cost) || cost <= 0 || cost > reserved)
		return
	reserved -= cost
	if(!success)
		amount += cost
	var/mob/living/carbon/body = current_body()
	if(body)
		changed(body, -cost, success ? -cost : cost)

// Сначала обновляем оба остатка, затем отправляем уведомления.
/datum/body_store/proc/transfer(mob/living/carbon/body, mob/living/carbon/recipient, datum/body_store/destination, requested)
	if(!isnum(requested) || requested <= 0 || QDELETED(destination) || destination == src || destination.storage_signal != storage_signal || recipient == body)
		return 0
	var/datum/source_provider = provider
	var/datum/destination_provider = destination.provider
	if(!connected_to(body) || QDELETED(destination) || !destination.connected_to(recipient))
		return 0
	// Второй поставщик мог изменить или удалить первого во время проверки владельца.
	if(QDELETED(src) || QDELETED(body) || QDELETED(destination) || QDELETED(recipient) || QDELETED(source_provider) || QDELETED(destination_provider))
		return 0
	if(provider != source_provider || destination.provider != destination_provider || !source_provider.signal_procs?[body]?[storage_signal] || !destination_provider.signal_procs?[recipient]?[storage_signal])
		return 0
	var/moved = min(amount, requested, destination.capacity - destination.reserved - destination.amount)
	if(moved <= 0)
		return 0
	amount -= moved
	destination.amount += moved
	changed(body, -moved, -moved)
	if(!QDELETED(destination) && destination.connected_to(recipient))
		destination.changed(recipient, moved, moved)
	return moved
