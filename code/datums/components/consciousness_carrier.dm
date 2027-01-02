/datum/component/consciousness_carrier
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/mob/living/carbon/body
	// Перенос разума сам вызывает сигналы. До его завершения нельзя начать второй перенос.
	var/changing_connection = FALSE
	var/brain_operations
	var/check_install
	var/connect
	var/disconnect
	var/read_damage
	var/change_damage
	var/check_functional
	var/display_name
	var/snapshot_contents
	// Предмет сам запрещает утилизацию штатного носителя при очистке анатомии.
	var/preserve_on_clear = FALSE
	var/prepare_starting
	var/check_occupied

// Ссылки на процедуры принадлежат предмету. Компонент связывает их с телом.
/datum/component/consciousness_carrier/Initialize(brain_operations = NONE, check_install, connect, disconnect, read_damage, change_damage, check_functional, display_name, snapshot_contents, preserve_on_clear = FALSE, prepare_starting, check_occupied)
	if(!isitem(parent) || !check_install || !connect || !disconnect)
		return COMPONENT_INCOMPATIBLE
	if(!!read_damage != !!change_damage)
		return COMPONENT_INCOMPATIBLE
	for(var/handler in list(check_install, connect, disconnect, read_damage, change_damage, check_functional, snapshot_contents, prepare_starting, check_occupied))
		if(handler && !hascall(parent, handler))
			return COMPONENT_INCOMPATIBLE
	src.brain_operations = brain_operations
	src.check_install = check_install
	src.connect = connect
	src.disconnect = disconnect
	src.read_damage = read_damage
	src.change_damage = change_damage
	src.check_functional = check_functional
	src.display_name = display_name
	src.snapshot_contents = snapshot_contents
	src.preserve_on_clear = preserve_on_clear
	src.prepare_starting = prepare_starting
	src.check_occupied = check_occupied

// Подготовка и проверка личности принадлежат предмету; неизвестный носитель сохраняем.
/datum/component/consciousness_carrier/proc/prepare_starting_item(mob/living/carbon/host)
	return !QDELETED(parent) && !body && !changing_connection && prepare_starting && call(parent, prepare_starting)(host)

/datum/component/consciousness_carrier/proc/can_discard_starting_item()
	return !QDELETED(parent) && !body && !changing_connection && check_occupied && !call(parent, check_occupied)()

/datum/component/consciousness_carrier/UnregisterFromParent()
	var/mob/living/carbon/host = body
	var/obj/item/item = parent
	lose_connection()
	// При удалении одного компонента предмет больше нельзя достать через операцию.
	if(!QDELETED(host) && !QDELETED(item) && item.loc == host && host.consciousness_carrier != item)
		item.forceMove(host.drop_location())

// Состав носителя известен только предмету. Проверка нужна до перемещения и после ожидания операции.
/datum/component/consciousness_carrier/proc/capture_contents()
	RETURN_TYPE(/datum/callback)
	if(snapshot_contents)
		return call(parent, snapshot_contents)()

/datum/component/consciousness_carrier/proc/can_bind(mob/living/carbon/host, transfer_identity)
	return !body && !changing_connection && call(parent, check_install)(host, transfer_identity)

/datum/component/consciousness_carrier/proc/bind(mob/living/carbon/host, transfer_identity, datum/callback/validate)
	var/obj/item/item = parent
	if(QDELETED(host) || QDELETED(item) || body || changing_connection || host.consciousness_carrier || item.loc != host)
		return FALSE
	changing_connection = TRUE
	body = host
	body.consciousness_carrier = item
	RegisterSignal(body, COMSIG_LIVING_MEDICAL_SCAN, PROC_REF(on_medical_scan))
	RegisterSignal(body, COMSIG_CARBON_TRANSFER_ANATOMY, PROC_REF(on_transfer_anatomy))
	RegisterSignals(item, list(COMSIG_MOVABLE_MOVED, COMSIG_MOVABLE_ENTERED_NULLSPACE), PROC_REF(on_moved))
	RegisterSignal(item, COMSIG_PARENT_QDELETING, PROC_REF(on_deleted))
	RegisterSignal(item, COMSIG_ATOM_TAKE_DAMAGE, PROC_REF(on_item_damage))
	if(check_functional)
		RegisterSignal(item, COMSIG_OBJ_BREAK, PROC_REF(on_break))
	if(brain_operations)
		RegisterSignal(body, COMSIG_CARBON_CHECK_SURGERY, PROC_REF(on_check_surgery))
	if(change_damage)
		RegisterSignal(body, COMSIG_CARBON_HEAL_ORGANS, PROC_REF(on_organs_healed))
		RegisterSignal(body, COMSIG_CARBON_DAMAGE_ALL_ORGANS, PROC_REF(on_brain_damage))
		RegisterSignal(body, COMSIG_CARBON_BRAIN_DAMAGE, PROC_REF(on_brain_damage))
		RegisterSignal(body, COMSIG_CARBON_BRAIN_EFFECTS, PROC_REF(on_brain_effects))
		RegisterSignal(body, COMSIG_CARBON_NANITE_OVERFLOW, PROC_REF(on_nanite_overflow))
	var/connected = (!validate || validate.Invoke()) && call(item, connect)(host, transfer_identity, validate)
	changing_connection = FALSE
	if(QDELETED(src) || QDELETED(host) || QDELETED(item) || body != host || host.consciousness_carrier != item)
		return FALSE
	if(!connected)
		unbind()
		return FALSE
	if(item.loc != host)
		on_moved(item)
		return FALSE
	check_failure(item)
	return !QDELETED(src) && !QDELETED(host) && body == host && host.consciousness_carrier == item

/datum/component/consciousness_carrier/proc/detach(mob/living/carbon/host, transfer_identity, datum/callback/validate)
	if(changing_connection || body != host || host.consciousness_carrier != parent || (validate && !validate.Invoke()))
		return FALSE
	changing_connection = TRUE
	var/disconnected = call(parent, disconnect)(host, transfer_identity, validate)
	changing_connection = FALSE
	if(QDELETED(src) || QDELETED(host) || QDELETED(parent) || body != host || host.consciousness_carrier != parent)
		return FALSE
	if(!disconnected)
		var/obj/item/item = parent
		if(item.loc != host)
			lose_connection()
		return FALSE
	unbind()
	return TRUE

/datum/component/consciousness_carrier/proc/unbind()
	SHOULD_CALL_PARENT(TRUE)
	if(!body)
		return
	var/mob/living/carbon/host = body
	UnregisterSignal(body, list(COMSIG_LIVING_MEDICAL_SCAN, COMSIG_CARBON_TRANSFER_ANATOMY))
	UnregisterSignal(parent, list(COMSIG_MOVABLE_MOVED, COMSIG_MOVABLE_ENTERED_NULLSPACE, COMSIG_PARENT_QDELETING, COMSIG_ATOM_TAKE_DAMAGE))
	if(check_functional)
		UnregisterSignal(parent, COMSIG_OBJ_BREAK)
	if(brain_operations)
		UnregisterSignal(body, COMSIG_CARBON_CHECK_SURGERY)
	if(change_damage)
		UnregisterSignal(body, list(COMSIG_CARBON_HEAL_ORGANS, COMSIG_CARBON_DAMAGE_ALL_ORGANS, COMSIG_CARBON_BRAIN_DAMAGE, COMSIG_CARBON_BRAIN_EFFECTS, COMSIG_CARBON_NANITE_OVERFLOW))
	if(body.consciousness_carrier == parent)
		body.consciousness_carrier = null
		body.carrier_granted_by_species = FALSE
	body = null
	SEND_SIGNAL(parent, COMSIG_ITEM_CARRIER_UNBOUND, host)
	if(read_damage && !QDELETED(host) && ishuman(host) && !host.get_anatomy_item(ORGAN_SLOT_BRAIN))
		host.clear_mood_event_if_set("brain_damage")

/datum/component/consciousness_carrier/proc/on_transfer_anatomy(mob/living/carbon/host, mob/living/carbon/destination, atom/fallback)
	SIGNAL_HANDLER
	var/obj/item/device = parent
	if(QDELETED(host) || QDELETED(destination) || body != host || QDELETED(device) || device.loc != host || host.mind)
		return
	var/stock = host.carrier_granted_by_species && host.dna?.species?.type == destination.dna?.species?.type
	if(!detach(host, FALSE) || QDELETED(device) || device.loc != host || body)
		return
	if(!QDELETED(destination) && destination.install_consciousness_carrier(device, FALSE))
		destination.carrier_granted_by_species = stock
	else if(!QDELETED(device) && !body && device.loc == host && !QDELETED(fallback))
		device.forceMove(fallback)

/datum/component/consciousness_carrier/proc/lose_connection()
	var/mob/living/carbon/host = body
	var/was_installed = host && host.consciousness_carrier == parent
	unbind()
	// Если предмет уже перемещён, запрет переноса оставляет личность в теле.
	// Предмету всё равно нужно сбросить своё состояние подключения.
	if(was_installed && !body && !changing_connection && !QDELETED(parent) && !QDELETED(host))
		changing_connection = TRUE
		call(parent, disconnect)(host, FALSE)
		changing_connection = FALSE
	if(was_installed && !QDELETED(host) && !host.consciousness_carrier && host.stat != DEAD && !(host.status_flags & GODMODE))
		host.death()

/datum/component/consciousness_carrier/proc/on_moved(obj/item/item)
	SIGNAL_HANDLER
	if(QDELETED(body) || item.loc == body || changing_connection || body.consciousness_carrier != item)
		return
	// При уходе самого предмета в nullspace не отправляем туда игрока вслед за ним.
	if(!item.loc)
		lose_connection()
		return
	body.remove_consciousness_carrier()

/datum/component/consciousness_carrier/proc/on_deleted(datum/source)
	SIGNAL_HANDLER
	lose_connection()

/datum/component/consciousness_carrier/proc/on_item_damage(obj/item/item)
	SIGNAL_HANDLER
	if(!QDELETED(body) && item.loc == body && body.consciousness_carrier == item && (body.status_flags & GODMODE))
		return COMPONENT_NO_TAKE_DAMAGE
	return NONE

/datum/component/consciousness_carrier/proc/on_break(obj/item/item)
	SIGNAL_HANDLER
	// Предмет может получить прямой урон в обход запроса к слоту тела.
	check_failure(item)

/datum/component/consciousness_carrier/proc/check_failure(obj/item/item)
	SHOULD_NOT_SLEEP(TRUE)
	if(!QDELETED(body) && item.loc == body && body.consciousness_carrier == item && body.stat != DEAD && !(body.status_flags & GODMODE) && !is_functional())
		body.death()

/datum/component/consciousness_carrier/proc/on_check_surgery(mob/living/carbon/host, slot, operation, datum/surgery/procedure, target_zone)
	SIGNAL_HANDLER
	if(slot != ORGAN_SLOT_BRAIN || !(brain_operations & operation) || QDELETED(host) || host != body || QDELETED(parent))
		return NONE
	var/obj/item/item = parent
	if(host.consciousness_carrier == item && item.loc == host)
		return COMPONENT_SURGERY_ALLOWED
	return NONE

/datum/component/consciousness_carrier/proc/on_nanite_overflow(mob/living/carbon/host, datum/nanite_program/protocol/unsafe_storage/protocol, stage)
	SIGNAL_HANDLER
	if(stage < NANITE_OVERFLOW_CRITICAL || host != body || QDELETED(src) || QDELETED(host) || QDELETED(protocol) || protocol.host_mob != host)
		return
	var/obj/item/item = parent
	if(QDELETED(item) || item.loc != host || host.consciousness_carrier != item || (host.status_flags & GODMODE))
		return
	var/overflow_damage = protocol.roll_organ_damage(NANITE_OVERFLOW_CRITICAL)
	if(overflow_damage)
		host.adjustOrganLoss(ORGAN_SLOT_BRAIN, overflow_damage)

/datum/component/consciousness_carrier/proc/on_organs_healed(mob/living/carbon/host, admin_revive)
	SIGNAL_HANDLER
	var/obj/item/device = parent
	if(QDELETED(src) || QDELETED(host) || QDELETED(device) || host != body || host.consciousness_carrier != device || device.loc != host)
		return
	on_brain_damage(host, 0, null, TRUE)
	if(!QDELETED(src) && !QDELETED(device) && body == host && host.consciousness_carrier == device && device.loc == host)
		device.fully_heal_organ(admin_revive)

/datum/component/consciousness_carrier/proc/on_brain_damage(mob/living/carbon/host, amount, maximum, absolute = FALSE)
	SIGNAL_HANDLER
	if(host != body || QDELETED(parent) || QDELETED(host) || host.consciousness_carrier != parent || (host.status_flags & GODMODE))
		return NONE
	var/obj/item/item = parent
	if(item.loc != host)
		return NONE
	call(item, change_damage)(host, amount, maximum, absolute)
	if(!QDELETED(src) && !QDELETED(item) && body == host)
		check_failure(item)
	return COMPONENT_BRAIN_DAMAGE_HANDLED

// За симптомы отвечает один установленный носитель, даже если в нём есть отдельный мозг с травмами.
/datum/component/consciousness_carrier/proc/on_brain_effects(mob/living/carbon/host, delta_time, times_fired, datum/biological_tick/tick)
	SIGNAL_HANDLER
	if(QDELETED(src) || changing_connection || host != body || !ishuman(host) || tick?.body != host || !tick.valid() || host.get_consciousness_component() != src)
		return
	call(/obj/item/organ/brain/proc/process_brain_effects)(host, tick, parent, get_damage())

/datum/component/consciousness_carrier/proc/on_medical_scan(mob/living/carbon/host, datum/medical_scan/scan)
	SIGNAL_HANDLER
	if(body == host && (scan.mode & (MEDICAL_SCAN_HEALTH | MEDICAL_SCAN_BRIEF)))
		scan.offer(src, PROC_REF(read_medical_scan))

/datum/component/consciousness_carrier/proc/read_medical_scan(mob/living/carbon/host, datum/medical_scan/scan)
	SHOULD_NOT_SLEEP(TRUE)
	if(changing_connection || host.get_consciousness_component() != src)
		return
	var/damage = get_damage()
	if(scan.mode == MEDICAL_SCAN_BRIEF)
		scan.data["brainDamage"] = damage
		return
	var/critical = !is_functional()
	var/status = critical ? span_bolddanger("Отказ") : (damage ? span_alert("Повреждение") : span_info("В норме"))
	scan.add_organ(parent, host.get_brain_name(), parent, damage, status, critical, "", host.anatomy_location(ORGAN_SLOT_BRAIN, parent))

/datum/component/consciousness_carrier/proc/get_damage()
	if(read_damage)
		return call(parent, read_damage)()
	return 0

/datum/component/consciousness_carrier/proc/is_functional()
	if(check_functional)
		return call(parent, check_functional)()
	return TRUE

// При возврате из кремниевого корпуса нет подключения к carbon, но остаётся защита от повторного входа.
/datum/component/consciousness_carrier/proc/move_unbound_resident(mob/living/source, mob/living/destination, datum/callback/validate)
	if(body || changing_connection || QDELETED(parent) || (validate && !validate.Invoke()))
		return FALSE
	changing_connection = TRUE
	. = move_resident(source, destination, validate)
	changing_connection = FALSE

// Проверка физической связи выполняется после предварительных сигналов как для разума, так и для ключа.
/datum/component/consciousness_carrier/proc/move_resident(mob/living/source, mob/living/destination, datum/callback/validate)
	if(QDELETED(source) || QDELETED(destination))
		return FALSE
	var/datum/mind/person = source.mind
	if(person)
		return person.try_transfer_from(source, destination, validate = validate)
	if(source.key)
		if(destination.mind || destination.key || destination.client)
			return FALSE
		var/resident_key = source.key
		return source.transfer_ckey(destination, validate = validate) && !QDELETED(destination) && destination.key == resident_key
	return !validate || validate.Invoke()

/mob/living/carbon
	var/obj/item/consciousness_carrier
	var/carrier_granted_by_species = FALSE

/mob/living/carbon/proc/get_consciousness_component()
	RETURN_TYPE(/datum/component/consciousness_carrier)
	if(!QDELETED(consciousness_carrier) && consciousness_carrier.loc == src)
		var/datum/component/consciousness_carrier/component = consciousness_carrier.GetComponent(/datum/component/consciousness_carrier)
		if(component?.body == src)
			return component

/mob/living/carbon/proc/create_consciousness_carrier()
	var/datum/species/species = dna?.species
	var/datum/organ_socket/consciousness/socket = species?.resolve_consciousness_socket()
	if(!socket || consciousness_carrier)
		return FALSE
	var/obj/item/item = socket.create_item(src)
	if(!install_consciousness_carrier(item, FALSE))
		if(!QDELETED(src))
			socket.discard_starting_candidate(src, item)
		return FALSE
	carrier_granted_by_species = TRUE
	return TRUE

/mob/living/carbon/proc/can_install_consciousness_carrier(obj/item/item, transfer_identity = TRUE)
	var/datum/species/species = dna?.species
	if(QDELETED(src) || !species?.accepts_consciousness_carrier(item))
		return FALSE
	if(consciousness_carrier || getorganslot(ORGAN_SLOT_BRAIN))
		return FALSE
	var/target_zone = species.resolve_organ_zone(ORGAN_SLOT_BRAIN)
	if(!target_zone || target_zone == "abstract" || !get_bodypart(anatomy_limb_id(ORGAN_SLOT_BRAIN, target_zone)))
		return FALSE
	var/datum/component/consciousness_carrier/component = item.GetComponent(/datum/component/consciousness_carrier)
	return component?.can_bind(src, transfer_identity)

/mob/living/carbon/proc/install_consciousness_carrier(obj/item/item, transfer_identity = TRUE, datum/callback/validate, atom/return_to)
	if(!can_install_consciousness_carrier(item, transfer_identity))
		return FALSE
	var/datum/component/consciousness_carrier/component = item.GetComponent(/datum/component/consciousness_carrier)
	var/datum/callback/contents_match = component.capture_contents()
	var/datum/species/species = dna.species
	var/obj/item/bodypart/limb = get_bodypart(anatomy_limb_id(ORGAN_SLOT_BRAIN, species.resolve_organ_zone(ORGAN_SLOT_BRAIN)))
	if(item.loc != src)
		item.forceMove(src)
	if(QDELETED(src) || QDELETED(item) || item.loc != src)
		return FALSE
	var/datum/callback/check = CALLBACK(src, PROC_REF(can_finish_carrier_install), item, component, species, limb, contents_match, validate)
	if(!QDELETED(component) && can_install_consciousness_carrier(item, transfer_identity) && (!contents_match || contents_match.Invoke()) && component.bind(src, transfer_identity, check))
		return TRUE
	// Чужое перемещение не откатываем. Только предмет в нашем пустом разъёме возвращается инициатору.
	if(!QDELETED(src) && !QDELETED(item) && item.loc == src && consciousness_carrier != item)
		item.forceMove(QDELETED(return_to) ? drop_location() : return_to)
	return FALSE

/mob/living/carbon/proc/can_finish_carrier_install(obj/item/item, datum/component/consciousness_carrier/component, datum/species/species, obj/item/bodypart/limb, datum/callback/contents_match, datum/callback/validate)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || QDELETED(component) || QDELETED(species) || dna?.species != species || !species.accepts_consciousness_carrier(item))
		return FALSE
	if(consciousness_carrier != item || get_consciousness_component() != component || !component.changing_connection || getorganslot(ORGAN_SLOT_BRAIN))
		return FALSE
	if(QDELETED(limb) || limb.owner != src || limb.detaching || get_bodypart(anatomy_limb_id(ORGAN_SLOT_BRAIN, species.resolve_organ_zone(ORGAN_SLOT_BRAIN))) != limb)
		return FALSE
	return (!contents_match || contents_match.Invoke()) && (!validate || validate.Invoke())

/mob/living/carbon/proc/remove_consciousness_carrier(transfer_identity = TRUE, datum/callback/validate)
	RETURN_TYPE(/obj/item)
	if(QDELETED(consciousness_carrier))
		return null
	var/obj/item/item = consciousness_carrier
	var/datum/component/consciousness_carrier/component = item.GetComponent(/datum/component/consciousness_carrier)
	if(QDELETED(component) || !component.detach(src, transfer_identity, validate))
		return null
	if(transfer_identity && !QDELETED(src) && !consciousness_carrier && stat != DEAD && !(status_flags & GODMODE))
		death()
	if(QDELETED(item) || QDELETED(src) || component?.body || consciousness_carrier == item)
		return null
	if(item.loc == src)
		item.forceMove(drop_location())
	return item

/mob/living/carbon/proc/clear_consciousness_carrier()
	if(QDELETED(consciousness_carrier))
		return
	var/obj/item/item = consciousness_carrier
	var/datum/component/consciousness_carrier/component = item.GetComponent(/datum/component/consciousness_carrier)
	var/stock = carrier_granted_by_species && !component?.preserve_on_clear
	// Сначала даём предмету завершить отключение. Обработчик может забрать его или заселить.
	if(QDELETED(component) || !component.detach(src, FALSE) || QDELETED(src) || !item?.is_unclaimed_in(src))
		return
	if(stock && !QDELETED(component) && component.can_discard_starting_item())
		qdel(item)
	else
		item.forceMove(drop_location())
