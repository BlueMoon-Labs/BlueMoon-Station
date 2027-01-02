#define BIOELECTRIC_READY 0
#define BIOELECTRIC_WAITING 1
#define BIOELECTRIC_COMMITTING 2
#define BIOELECTRIC_CLOSED 3

// Выбор контакта сохраняется и при запрете. Отмена не превращает клик в снятие лампы или открытие APC.
/proc/power_contact_flags(mob/user)
	if(!iscarbon(user) || QDELETED(user))
		return NONE
	var/flags = SEND_SIGNAL(user, COMSIG_LIVING_POWER_CAPABILITIES)
	return (flags & (POWER_CAP_CHANNEL | POWER_CAP_BLOCKED)) | (QDELETED(user) ? POWER_CAP_BLOCKED : NONE)

/proc/can_channel_power(mob/user)
	var/flags = power_contact_flags(user)
	return (flags & POWER_CAP_CHANNEL) && !(flags & POWER_CAP_BLOCKED)

// Одна попытка обмена с ожиданием. Устройство подтверждает доступ собственным проком.
/datum/bioelectric_channel
	var/mob/living/carbon/body
	var/datum/mind/identity
	var/datum/species/form
	var/obj/item/bodypart/hand
	var/atom/device
	var/check_device
	var/datum/body_store/storage
	var/obj/item/stock_parts/cell/cell
	var/change
	var/energy
	var/charge_limit
	var/state = BIOELECTRIC_READY
	var/checking = FALSE

/datum/bioelectric_channel/New(mob/living/carbon/user, atom/source, check, amount, obj/item/stock_parts/cell/battery, cell_cost = 0, limit = INFINITY)
	..()
	if(QDELETED(user) || QDELETED(source) || !check || !isnum(amount) || !amount || !isnum(cell_cost) || (cell_cost && (QDELETED(battery) || cell_cost * amount <= 0)))
		state = BIOELECTRIC_CLOSED
		return
	body = user
	form = body.dna?.species
	identity = body.mind
	hand = body.get_active_hand()
	device = source
	check_device = check
	change = amount
	energy = cell_cost
	cell = battery
	charge_limit = limit
	RegisterSignals(body, list(COMSIG_SPECIES_LOSS, COMSIG_MOB_ON_NEW_MIND, COMSIG_MOB_SWAP_HANDS, COMSIG_PARENT_QDELETING), PROC_REF(cancel))
	if(identity)
		RegisterSignal(identity, COMSIG_MIND_TRANSFER, PROC_REF(cancel))
	RegisterSignals(device, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING), PROC_REF(cancel))
	if(cell && cell != device)
		RegisterSignals(cell, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING), PROC_REF(cancel))
	if(hand)
		RegisterSignals(hand, list(COMSIG_BODYPART_REMOVING, COMSIG_PARENT_QDELETING), PROC_REF(cancel))
	storage = find_body_store(body, COMSIG_CARBON_BIOELECTRIC_STORAGE)
	if(state == BIOELECTRIC_CLOSED || QDELETED(storage) || QDELETED(storage.provider) || !context_valid())
		cancel()
		return
	RegisterSignal(storage, COMSIG_PARENT_QDELETING, PROC_REF(cancel))
	RegisterSignals(storage.provider, list(COMSIG_ORGAN_REMOVED, COMSIG_PARENT_QDELETING), PROC_REF(cancel))

/datum/bioelectric_channel/Destroy()
	cancel()
	body = null
	form = null
	identity = null
	hand = null
	device = null
	cell = null
	storage = null
	return ..()

/datum/bioelectric_channel/proc/cancel()
	SIGNAL_HANDLER
	state = BIOELECTRIC_CLOSED
	for(var/datum/source as anything in signal_procs?.Copy())
		UnregisterSignal(source, signal_procs[source])

// Проверка снимка не посылает сигналы и повторяется после каждого внешнего обработчика.
/datum/bioelectric_channel/proc/context_valid()
	if(QDELETED(src) || state == BIOELECTRIC_CLOSED || QDELETED(body) || QDELETED(device) || QDELETED(storage) || QDELETED(storage.provider))
		return FALSE
	if(body.mind != identity || (identity && (QDELETED(identity) || identity.current != body)) || body.dna?.species != form || (form && !form.is_active_on(body)))
		return FALSE
	if(QDELETED(hand) || hand.owner != body || body.get_active_hand() != hand || hand.disabled || body.incapacitated())
		return FALSE
	if(cell != device && !body.Adjacent(device))
		return FALSE
	return !energy || !QDELETED(cell)

/datum/bioelectric_channel/proc/available()
	SHOULD_NOT_SLEEP(TRUE)
	if(checking || !context_valid())
		return FALSE
	checking = TRUE
	. = validate_contact()
	checking = FALSE
	return . && context_valid()

/datum/bioelectric_channel/proc/validate_contact()
	var/capabilities = power_contact_flags(body)
	if(!(capabilities & POWER_CAP_CHANNEL) || (capabilities & POWER_CAP_BLOCKED) || !context_valid())
		return FALSE
	if(energy)
		var/flags = SEND_SIGNAL(body, COMSIG_CARBON_CHECK_POWER, device, energy, TRUE, storage.provider)
		if((flags & COMPONENT_POWER_REJECTED) || !context_valid())
			return FALSE
	if(find_body_store(body, COMSIG_CARBON_BIOELECTRIC_STORAGE) != storage || !context_valid())
		return FALSE
	if(!call(device, check_device)(src) || !context_valid())
		return FALSE
	if(energy && (energy > 0 ? cell.charge < energy : cell.charge >= cell.maxcharge))
		return FALSE
	return storage.amount <= charge_limit && storage.amount + change >= 0 && (change < 0 || storage.amount < storage.capacity - storage.reserved)

/datum/bioelectric_channel/proc/commit()
	SHOULD_NOT_SLEEP(TRUE)
	if(checking || (state != BIOELECTRIC_READY && state != BIOELECTRIC_WAITING))
		return FALSE
	state = BIOELECTRIC_COMMITTING
	var/allowed = available()
	cancel()
	if(!allowed)
		return FALSE
	if(cell)
		return cell.exchange_on_contact(body, storage, energy, change)
	return storage.adjust(body, change)

/datum/bioelectric_channel/proc/perform_exchange(duration)
	if(state != BIOELECTRIC_READY || checking)
		return FALSE
	state = BIOELECTRIC_WAITING
	if(!available())
		cancel()
		if(!QDELETED(body))
			to_chat(body, span_warning("Обмен невозможен. Проверьте накопитель и уровень заряда с обеих сторон."))
		return FALSE
	to_chat(body, span_notice(change > 0 ? "Вы начинаете получать заряд от [device]." : "Вы начинаете передавать заряд в [device]."))
	if(!do_after(body, duration, target = device))
		cancel()
		return FALSE
	if(!commit())
		return FALSE
	if(!QDELETED(body) && !QDELETED(device))
		to_chat(body, span_notice(change > 0 ? "Вы получили заряд от [device]." : "Вы передали заряд в [device]."))
	return TRUE

#undef BIOELECTRIC_READY
#undef BIOELECTRIC_WAITING
#undef BIOELECTRIC_COMMITTING
#undef BIOELECTRIC_CLOSED
