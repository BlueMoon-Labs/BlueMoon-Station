/obj/item/mmi
	name = "Man-Machine Interface"
	desc = "The Warrior's bland acronym, MMI, obscures the true horror of this monstrosity, that nevertheless has become standard-issue on Nanotrasen stations."
	icon = 'icons/obj/assemblies.dmi'
	icon_state = "mmi_off"
	w_class = WEIGHT_CLASS_NORMAL
	var/braintype = "Cyborg"
	var/obj/item/radio/radio = null //Let's give it a radio.
	var/mob/living/brain/brainmob = null //The current occupant.
	var/obj/vehicle/sealed/mecha = null //This does not appear to be used outside of reference in mecha.dm.
	var/obj/item/organ/brain/brain = null //The actual brain
	var/datum/ai_laws/laws
	var/force_replace_ai_name = FALSE
	var/overrides_aicore_laws = FALSE // Whether the laws on the MMI, if any, override possible pre-existing laws loaded on the AI core.

/datum/body_modification/mmi
	item_type = /obj/item/mmi
	group = list(
		"slot" = ORGAN_SLOT_BRAIN,
		"label" = "Мозг синтетика",
		"socket_type" = /datum/organ_socket/consciousness,
		"options" = list(list(
			"id" = "stock",
			"label" = "Штатный",
			"cost" = 0,
		)),
		"base" = /obj/item/mmi,
	)
	option = list("id" = "mmi", "label" = "ММИ с органическим мозгом", "cost" = 0, "path" = /obj/item/mmi, "slot" = ORGAN_SLOT_BRAIN)

/obj/item/mmi/update_icon_state()
	if(!brain)
		icon_state = "mmi_off"
	else if(istype(brain, /obj/item/organ/brain/alien))
		icon_state = "mmi_brain_alien"
	else
		icon_state = "mmi_brain"

/obj/item/mmi/update_overlays()
	. = ..()
	. += add_mmi_overlay()

/obj/item/mmi/proc/add_mmi_overlay()
	if(brainmob && brainmob.stat != DEAD)
		. += "mmi_alive"
	else
		. += "mmi_dead"

/obj/item/mmi/Initialize()
	. = ..()
	radio = new(src) //Spawns a radio inside the MMI.
	radio.broadcasting = 0 //researching radio mmis turned the robofabs into radios because this didnt start as 0.
	if(!laws)
		laws = new()
		laws.set_laws_config()
	register_chassis_interface()

// Предмет сохраняет мозг, его ДНК и моба мозга. Шасси временно получает только управление.
/obj/item/mmi/proc/register_chassis_interface(operations = BRAIN_OP_SURGERY | BRAIN_OP_REBOOT, title = "ММИ с мозгом", preserve_on_clear = TRUE)
	AddComponent(/datum/component/consciousness_carrier, \
		brain_operations = operations, \
		check_install = PROC_REF(check_chassis), \
		connect = PROC_REF(connect_to_chassis), \
		disconnect = PROC_REF(disconnect_from_chassis), \
		read_damage = PROC_REF(read_core_damage), \
		change_damage = PROC_REF(change_core_damage), \
		check_functional = PROC_REF(is_core_functional), \
		display_name = title, \
		snapshot_contents = PROC_REF(snapshot_contents), \
		preserve_on_clear = preserve_on_clear, \
		prepare_starting = PROC_REF(prepare_starting_brain), \
		check_occupied = PROC_REF(is_occupied), \
	)

/obj/item/mmi/proc/snapshot_contents()
	return CALLBACK(src, PROC_REF(contents_match), brain, brainmob, brainmob?.mind, brainmob?.key)

/obj/item/mmi/proc/contents_match(obj/item/organ/brain/original, mob/living/brain/resident, datum/mind/person, resident_key)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || original != brain || resident != brainmob || mecha)
		return FALSE
	if(original && (QDELETED(original) || original.loc != src || original.owner || original.brainmob))
		return FALSE
	if(!resident)
		return TRUE
	return contains_resident(resident) && resident.mind == person && resident.key == resident_key && (!person || (!QDELETED(person) && person.current == resident))

// Обычному ММИ нужен физический мозг, включая случай возвращения из отключённого корпуса.
/obj/item/mmi/proc/has_receiving_core()
	return !QDELETED(brain) && brain.loc == src && !brain.owner && !brain.brainmob && !brain.decoy_override

// Для запуска из ММИ сначала закрепляем устройство. Последнюю проверку выполняем после сигналов переноса.
/obj/item/mmi/proc/can_start_silicon(mob/living/silicon/host, datum/callback/contents_check, datum/ai_laws/program, datum/callback/validate)
	SHOULD_NOT_SLEEP(TRUE)
	return !QDELETED(host) && loc == host && host.mmi == src && !host.mind && !host.key && !host.client \
		&& contents_check.Invoke() && laws == program && !QDELETED(program) && brain_check(require_client = FALSE) \
		&& brainmob.training_origin == host.training_origin && (!validate || validate.Invoke())

/obj/item/mmi/proc/dock_in_silicon(mob/living/silicon/host, transfer_identity = FALSE, datum/callback/validate)
	if(QDELETED(host) || host.mmi || !available_for_brain() || !has_receiving_core())
		return FALSE
	if(transfer_identity ? (loc == host || !brain_check(require_client = FALSE)) : is_occupied())
		return FALSE
	if(brainmob && (!contains_resident(brainmob) || brainmob.training_origin != host.training_origin || brainmob.suiciding))
		return FALSE
	var/atom/holder = loc
	var/datum/callback/contents_check = snapshot_contents()
	var/datum/ai_laws/program = laws
	var/obj/item/organ/brain/original = brain
	if(loc != host)
		forceMove(host)
	if(QDELETED(src) || QDELETED(host) || loc != host || host.mmi || !contents_check.Invoke() || !has_receiving_core() || (!transfer_identity && validate && !validate.Invoke()))
		if(!QDELETED(src) && loc == host && !is_docked_in_silicon() && holder != host)
			forceMove(QDELETED(holder) ? drop_location() : holder)
		return FALSE
	if(!brainmob)
		brainmob = new(src)
		brainmob.container = src
		brainmob.training_origin = host.training_origin
		brainmob.name = host.real_name
		brainmob.real_name = host.real_name
	var/mob/living/brain/resident = brainmob
	host.mmi = src
	RegisterSignal(resident, COMSIG_MOB_PRE_PLAYER_CHANGE, PROC_REF(check_resident_transfer))
	if(transfer_identity)
		var/datum/component/consciousness_carrier/component = GetComponent(/datum/component/consciousness_carrier)
		var/datum/callback/check = CALLBACK(src, PROC_REF(can_start_silicon), host, contents_check, program, validate)
		if(!component?.move_unbound_resident(resident, host, check))
			// Предмет, уже забранный другим обработчиком, остаётся у него.
			if(!QDELETED(src) && !QDELETED(host) && loc == host && host.mmi == src)
				forceMove(QDELETED(holder) ? host.drop_location() : holder)
			return FALSE
	if(!has_resident(resident, host) || host.mmi != src || brain != original || resident.mind || resident.key || resident.client)
		return FALSE
	if(brain)
		brain.organ_flags |= ORGAN_FROZEN
	update_appearance()
	return TRUE

/obj/item/mmi/proc/can_receive_silicon(mob/living/silicon/host, datum/callback/contents_check, datum/callback/validate)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || QDELETED(host) || host.mmi != src || loc != host || !has_receiving_core())
		return FALSE
	if(!contents_check.Invoke() || !brainmob || brainmob.mind || brainmob.key || brainmob.client || brainmob.training_origin != host.training_origin)
		return FALSE
	return !validate || validate.Invoke()

/obj/item/mmi/proc/receive_from_silicon(mob/living/silicon/host, datum/callback/validate)
	var/datum/component/consciousness_carrier/component = GetComponent(/datum/component/consciousness_carrier)
	if(QDELETED(component))
		return FALSE
	var/mob/living/brain/resident = brainmob
	var/obj/item/organ/brain/original = brain
	var/datum/callback/check = CALLBACK(src, PROC_REF(can_receive_silicon), host, snapshot_contents(), validate)
	if(!component.move_unbound_resident(host, resident, check))
		return FALSE
	if(!has_resident(resident, host) || host.mmi != src || original != brain || host.mind || host.key || host.client)
		return FALSE
	resident.suiciding ||= host.suiciding
	if(resident.suiciding || !is_core_intact())
		if(resident.stat != DEAD)
			resident.death()
		if(!has_resident(resident, host) || resident.stat != DEAD)
			return FALSE
	else if(resident.stat == DEAD)
		resident.set_stat(CONSCIOUS)
		if(!has_resident(resident, host) || resident.stat != CONSCIOUS)
			return FALSE
		resident.remove_from_dead_mob_list()
		resident.add_to_alive_mob_list()
	resident.reset_perspective()
	update_appearance()
	return TRUE

/obj/item/mmi/proc/has_resident_intelligence()
	if(!has_resident(brainmob, loc) || brainmob.suiciding)
		return FALSE
	if(brainmob.mind)
		return !QDELETED(brainmob.mind) && brainmob.mind.current == brainmob
	return !!brainmob.key

/obj/item/mmi/proc/can_mount_core()
	return is_core_functional()

/obj/item/mmi/proc/allows_vacant_chassis()
	return FALSE

/obj/item/mmi/proc/check_chassis(mob/living/carbon/body, transfer_identity)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || mecha || is_docked_in_silicon() || QDELETED(body))
		return FALSE
	if(!can_mount_core())
		return FALSE
	if(!brainmob)
		return allows_vacant_chassis()
	if(!contains_resident(brainmob) || brainmob.suiciding || brainmob.training_origin != body.training_origin)
		return FALSE
	if(brainmob.mind || brainmob.key || brainmob.client)
		return transfer_identity && has_resident_intelligence() && !body.mind && !body.key && !body.client
	// Служебный перенос анатомии проходит после перемещения личности в новую оболочку.
	return !transfer_identity || allows_vacant_chassis() || (body.mind && body.mind.current == body)

/obj/item/mmi/proc/can_receive_resident(mob/living/carbon/body, mob/living/brain/resident, datum/callback/validate)
	SHOULD_NOT_SLEEP(TRUE)
	if(!has_resident(resident, body) || body.consciousness_carrier != src || !check_chassis(body, TRUE))
		return FALSE
	return !validate || validate.Invoke()

/obj/item/mmi/proc/connect_to_chassis(mob/living/carbon/body, transfer_identity, datum/callback/validate)
	SHOULD_NOT_SLEEP(TRUE)
	var/mob/living/brain/resident = brainmob
	if(transfer_identity && resident)
		var/datum/component/consciousness_carrier/component = GetComponent(/datum/component/consciousness_carrier)
		if(!component.move_resident(resident, body, CALLBACK(src, PROC_REF(can_receive_resident), body, resident, validate)))
			return FALSE
	else if(validate && !validate.Invoke())
		return FALSE
	if(QDELETED(src) || QDELETED(body) || body.consciousness_carrier != src || loc != body || brainmob != resident)
		return FALSE
	if(resident && (!has_resident(resident, body) || resident.mind || resident.key || resident.client))
		return FALSE
	return finish_chassis_connection(body)

/obj/item/mmi/proc/finish_chassis_connection(mob/living/carbon/body)
	if(!is_core_functional())
		return FALSE
	brain.organ_flags |= ORGAN_FROZEN
	RegisterSignal(src, COMSIG_ITEM_CARRIER_UNBOUND, PROC_REF(on_chassis_unbound))
	RegisterSignal(brainmob, COMSIG_MOB_PRE_PLAYER_CHANGE, PROC_REF(check_resident_transfer))
	RegisterSignal(brainmob, COMSIG_MOB_STATCHANGE, PROC_REF(on_resident_stat))
	RegisterSignal(brainmob, COMSIG_PARENT_QDELETING, PROC_REF(on_content_lost))
	RegisterSignal(brain, COMSIG_PARENT_QDELETING, PROC_REF(on_content_lost))
	return brain.connect_neural_interface(body)

/obj/item/mmi/proc/check_resident_transfer(mob/living/brain/resident, mob/destination, mob/source)
	SIGNAL_HANDLER
	var/datum/component/consciousness_carrier/component = GetComponent(/datum/component/consciousness_carrier)
	if(resident != brainmob || !component?.changing_connection || !source || destination != resident)
		return COMPONENT_STOP_MIND_TRANSFER
	if(component.body == source || (loc == source && is_docked_in_silicon()))
		return NONE
	return COMPONENT_STOP_MIND_TRANSFER

/obj/item/mmi/proc/on_resident_stat(mob/living/brain/resident, new_stat)
	SIGNAL_HANDLER
	if(resident == brainmob && new_stat == DEAD)
		var/datum/component/consciousness_carrier/component = GetComponent(/datum/component/consciousness_carrier)
		component?.check_failure(src)

// Exited вызывается и у свободного ММИ, и при уходе вложенного органа в nullspace.
/obj/item/mmi/Exited(atom/movable/gone, atom/newloc)
	. = ..()
	if(gone == brain || (gone == brainmob && !mecha))
		on_content_lost(gone)

/obj/item/mmi/proc/on_content_lost(atom/movable/part)
	SIGNAL_HANDLER
	if(QDELETED(src) || (part != brain && part != brainmob))
		return
	var/datum/component/consciousness_carrier/component = GetComponent(/datum/component/consciousness_carrier)
	var/mob/living/carbon/host = component?.body
	if(brainmob && is_docked_in_silicon())
		UnregisterSignal(brainmob, COMSIG_MOB_PRE_PLAYER_CHANGE)
	if(host && (!component.changing_connection || brain?.linked_body == host))
		component.lose_connection()
	if(QDELETED(src))
		return
	if(part == brain)
		if(!release_brain(brain) && brain == part)
			brain = null
			// У уничтоженного органа нет приёмника. Свободную оболочку больше нельзя использовать.
			if(contains_resident(brainmob) && !brainmob.mind && !brainmob.key && !brainmob.client)
				QDEL_NULL(brainmob)
			else if(contains_resident(brainmob))
				brainmob.death()
	else if(part == brainmob)
		if(brainmob.container == src)
			brainmob.container = null
		brainmob = null
	if(!QDELETED(host) && !QDELETED(src) && loc == host && !component?.body)
		forceMove(host.drop_location())

/obj/item/mmi/proc/on_chassis_unbound(obj/item/mmi/device, mob/living/carbon/body)
	SIGNAL_HANDLER
	UnregisterSignal(src, COMSIG_ITEM_CARRIER_UNBOUND)
	if(brainmob)
		UnregisterSignal(brainmob, list(COMSIG_MOB_PRE_PLAYER_CHANGE, COMSIG_MOB_STATCHANGE, COMSIG_PARENT_QDELETING))
	if(brain)
		UnregisterSignal(brain, COMSIG_PARENT_QDELETING)
		brain.disconnect_neural_interface(body)

/obj/item/mmi/proc/can_release_resident(mob/living/carbon/body, mob/living/brain/resident, atom/holder, obj/item/organ/brain/original, datum/callback/validate)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(body) || body.consciousness_carrier != src || !has_resident(resident, holder) || brain != original)
		return FALSE
	if(original && (QDELETED(original) || original.loc != src || original.owner || original.brainmob || original.linked_body != body))
		return FALSE
	return !validate || validate.Invoke()

/obj/item/mmi/proc/disconnect_from_chassis(mob/living/carbon/body, transfer_identity, datum/callback/validate)
	SHOULD_NOT_SLEEP(TRUE)
	if(!transfer_identity)
		return TRUE
	var/mob/living/brain/resident = brainmob
	var/obj/item/organ/brain/original = brain
	var/atom/holder = loc
	if(!original || !can_release_resident(body, resident, holder, original))
		return FALSE
	var/datum/component/consciousness_carrier/component = GetComponent(/datum/component/consciousness_carrier)
	if(!component.move_resident(body, resident, CALLBACK(src, PROC_REF(can_release_resident), body, resident, holder, original, validate)))
		return FALSE
	if(!can_release_resident(body, resident, holder, original))
		return FALSE
	resident.timeofhostdeath = body.stat == DEAD ? body.timeofdeath : world.time
	resident.suiciding = body.suiciding
	resident.reset_perspective()
	update_icon()
	return TRUE

/obj/item/mmi/proc/read_core_damage()
	return brain?.damage || 0

/obj/item/mmi/fully_heal_organ(admin_revive)
	..()
	if(!admin_revive || QDELETED(brain) || brain.loc != src || brain.owner || !contains_resident(brainmob))
		return
	brainmob.emp_damage = 0
	brainmob.revive(full_heal = TRUE, admin_revive = TRUE)
	// При лечении моба мозга update_stat() ещё видит прежнее здоровье и может снова выставить brain_death.
	// Окончательно восстанавливаем физический орган после пересчёта здоровья его внутреннего моба.
	if(!QDELETED(src) && !QDELETED(brain) && brain.loc == src && !brain.owner && contains_resident(brainmob))
		brain.fully_heal_organ(admin_revive)

/obj/item/mmi/proc/is_core_intact()
	return has_receiving_core() && (!brain.linked_body || brain.linked_body == loc) && !brain.brain_death && !(brain.organ_flags & ORGAN_FAILING)

/obj/item/mmi/proc/is_core_functional()
	return is_core_intact() && contains_resident(brainmob) && brainmob.stat != DEAD && !brainmob.suiciding

/obj/item/mmi/proc/change_core_damage(mob/living/carbon/body, amount, maximum, absolute)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(body) || loc != body || body.consciousness_carrier != src || QDELETED(brain) || brain.loc != src || brain.owner || (body.status_flags & GODMODE))
		return
	if(absolute)
		brain.setOrganDamage(amount)
		if(!QDELETED(brain))
			brain.onSetDamage(amount)
	else
		brain.adjust_installed_damage(amount, min(maximum || brain.maxHealth, brain.maxHealth))

/obj/item/mmi/proc/is_occupied()
	if(brainmob?.key || brainmob?.mind || brainmob?.client)
		return TRUE
	if(iscarbon(loc))
		var/mob/living/carbon/body = loc
		if(body.consciousness_carrier == src)
			return TRUE
	return is_docked_in_silicon()

/obj/item/mmi/proc/is_docked_in_silicon()
	var/mob/living/silicon/host = loc
	return istype(host) && host.mmi == src

/obj/item/mmi/proc/available_for_brain()
	return !QDELETED(src) && !mecha && !is_docked_in_silicon() && !GetComponent(/datum/component/consciousness_carrier)?.body

/obj/item/mmi/proc/can_load_brain(obj/item/organ/brain/organ, mob/living/brain/resident, datum/mind/person, resident_key)
	if(!available_for_brain() || brain || brainmob || QDELETED(organ) || organ.owner || organ.linked_body || organ.brainmob != resident)
		return FALSE
	if(istype(organ, /obj/item/organ/brain/crystal))
		return FALSE
	if(!resident)
		return TRUE
	return !QDELETED(resident) && resident.loc == organ && !resident.container && !resident.suiciding && resident.mind == person && resident.key == resident_key \
		&& (!person || (!QDELETED(person) && person.current == resident))

// Вопрос о неактивном мозге относится только к выбранному органу и его исходному содержимому.
/obj/item/mmi/proc/load_brain(obj/item/organ/brain/organ, mob/user)
	var/mob/living/brain/resident = organ.brainmob
	var/datum/mind/person = resident?.mind
	var/resident_key = resident?.key
	var/atom/holder = loc
	if(!can_load_brain(organ, resident, person, resident_key))
		to_chat(user, span_warning("Не удалось установить [organ] в [src]."))
		return FALSE
	if(!person && !resident_key && tgui_alert(user, "Мозг неактивен. Всё равно поместить его в [src]?", "Установка мозга", list("Да", "Нет")) != "Да")
		return FALSE
	if(QDELETED(user) || loc != holder || !can_load_brain(organ, resident, person, resident_key) || !user.Adjacent(src) || user.get_active_held_item() != organ || organ.loc != user)
		return FALSE
	if(!user.transferItemToLoc(organ, src))
		return FALSE
	if(QDELETED(user) || loc != holder || !can_load_brain(organ, resident, person, resident_key) || organ.loc != src || !user.Adjacent(src))
		if(!QDELETED(organ) && !organ.owner && organ.loc == src && brain != organ)
			organ.forceMove(drop_location())
		return FALSE
	brain = organ
	brain.organ_flags |= ORGAN_FROZEN
	if(resident && (person || resident_key))
		brainmob = resident
		organ.brainmob = null
		resident.container = src
		// forceMove у моба мозга перемещает сам контейнер.
		resident.doMove(src)
		if(!has_resident(resident, holder) || QDELETED(organ) || brain != organ || organ.loc != src || resident.mind != person || resident.key != resident_key)
			if(!QDELETED(organ) && resident?.loc == organ && !organ.brainmob && brainmob == resident)
				brainmob = null
				resident.container = null
				organ.brainmob = resident
			return FALSE
		if(!resident.suiciding && !organ.brain_death && !(organ.organ_flags & ORGAN_FAILING))
			resident.set_stat(CONSCIOUS)
			if(!has_resident(resident, holder) || QDELETED(organ) || brain != organ || organ.loc != src || resident.stat != CONSCIOUS)
				return FALSE
			resident.remove_from_dead_mob_list()
			resident.add_to_alive_mob_list()
		resident.reset_perspective()
		if(!resident.key)
			resident.notify_ghost_cloning("Ваш мозг поместили в ММИ!", source = src)
		name = "[initial(name)]: [resident.real_name]"
		braintype = istype(organ, /obj/item/organ/brain/alien) ? "Xenoborg" : "Cyborg"
		SSblackbox.record_feedback("amount", "mmis_filled", 1)
	else
		name = "[initial(name)]: [organ.name]"
	update_appearance()
	if(!QDELETED(user))
		user.visible_message(span_notice("[user] помещает [organ] в [src]."), span_notice("Вы помещаете [organ] в [src]."))
	return TRUE

/obj/item/mmi/attackby(obj/item/O, mob/user, params)
	if(!available_for_brain())
		return TRUE
	if(!user.CheckActionCooldown(CLICK_CD_MELEE))
		return
	user.DelayNextAction()
	if(istype(O, /obj/item/organ/brain))
		load_brain(O, user)
		return TRUE
	if(brainmob)
		O.attack(brainmob, user)
		return TRUE
	return ..()

/obj/item/mmi/attack_self(mob/user)
	if(!available_for_brain())
		return
	if(!brain)
		radio.on = !radio.on
		to_chat(user, span_notice("Вы [radio.on ? "включаете" : "выключаете"] радиосистему ММИ."))
	else if(eject_brain(user))
		to_chat(user, span_notice("Вы извлекаете мозг из [src]."))

// При штатном и принудительном извлечении возвращаем моба только его физическому мозгу.
/obj/item/mmi/proc/release_brain(obj/item/organ/brain/organ)
	if(QDELETED(organ) || brain != organ || organ.owner || organ.linked_body)
		return FALSE
	var/mob/living/brain/resident = brainmob
	if(resident && (QDELETED(resident) || resident.loc != src || resident.container != src || organ.brainmob))
		return FALSE
	brain = null
	organ.organ_flags &= ~ORGAN_FROZEN
	if(resident)
		brainmob = null
		resident.container = null
		organ.brainmob = resident
		resident.doMove(organ)
		if(QDELETED(resident) || QDELETED(organ) || resident.loc != organ || organ.brainmob != resident)
			if(!QDELETED(organ) && organ.brainmob == resident)
				organ.brainmob = null
			return FALSE
		resident.emp_damage = 0
		resident.set_stat(DEAD)
		if(!QDELETED(resident) && resident.loc == organ && resident.stat == DEAD)
			resident.remove_from_alive_mob_list()
			resident.add_to_dead_mob_list()
			resident.reset_perspective()
	if(!QDELETED(src) && !brain)
		name = initial(name)
		braintype = initial(braintype)
		update_appearance()
	return TRUE

/obj/item/mmi/proc/eject_brain(mob/user)
	var/obj/item/organ/brain/organ = brain
	var/mob/living/brain/resident = brainmob
	if(!available_for_brain() || QDELETED(organ) || organ.loc != src || !release_brain(organ))
		return FALSE
	if(QDELETED(src) || QDELETED(organ) || organ.loc != src || organ.owner || brain == organ)
		return FALSE
	if(!QDELETED(resident) && user)
		log_game("[key_name(user)] извлекает мозг [key_name(resident)] из ММИ в [AREACOORD(src)]")
	if(!QDELETED(user) && user.Adjacent(src))
		user.put_in_hands(organ)
	else
		organ.forceMove(drop_location())
	return !QDELETED(organ) && organ.loc != src

/obj/item/mmi/proc/transfer_identity(mob/living/L)
	if(QDELETED(L) || QDELETED(src) || mecha || GetComponent(/datum/component/consciousness_carrier)?.body || brainmob?.mind || brainmob?.key || brainmob?.client || brain?.contains_identity())
		return FALSE
	if(!brainmob)
		brainmob = new(src)
	brainmob.name = L.real_name
	brainmob.training_origin = L.training_origin
	brainmob.real_name = L.real_name
	if(L.has_dna())
		var/mob/living/carbon/C = L
		if(!brainmob.stored_dna)
			brainmob.stored_dna = new /datum/dna/stored(brainmob)
		C.dna.copy_dna(brainmob.stored_dna)
	brainmob.container = src

	// Активному владельцу копируем данные. У свободного тела забираем только его собственный орган.
	if(iscarbon(L) && !L.mind && !L.key && !L.client)
		var/mob/living/carbon/body = L
		var/obj/item/organ/brain/organ = body.getorganslot(ORGAN_SLOT_BRAIN)
		if(istype(organ) && organ.owner == body && !organ.contains_identity())
			var/obj/item/organ/brain/stock = brain
			var/mob/living/brain/resident = brainmob
			var/atom/fallback = body.drop_location()
			organ.remove_for_transformation()
			if(!QDELETED(organ) && !organ.owner && !organ.loc)
				if(!QDELETED(src) && brain == stock && brainmob == resident && !QDELETED(resident) && !resident.mind && !resident.key && !resident.client && !organ.contains_identity())
					organ.forceMove(src)
				if(!QDELETED(src) && !QDELETED(organ) && organ.loc == src && brain == stock && !organ.owner && !organ.contains_identity())
					brain = organ
					if(!QDELETED(stock) && stock.loc == src && !stock.contains_identity())
						qdel(stock)
				else if(!QDELETED(organ) && !organ.owner && (!organ.loc || organ.loc == src) && !QDELETED(fallback))
					organ.forceMove(fallback)
			if(QDELETED(src) || QDELETED(L) || QDELETED(resident) || brainmob != resident || (brain != stock && brain != organ))
				return FALSE
	// У тела без органа используем штатный мозг ММИ, как у других форм.
	if(!brain)
		brain = new(src)
		brain.name = "[L.real_name]'s brain"
	brain.organ_flags |= ORGAN_FROZEN

	name = "Man-Machine Interface: [brainmob.real_name]"
	update_icon()
	if(istype(brain, /obj/item/organ/brain/alien))
		braintype = "Xenoborg" //HISS....Beep.
	else
		braintype = "Cyborg"
	return TRUE

/obj/item/mmi/proc/replacement_ai_name()
	return brainmob.name

// Пустой ММИ получает новый жизнеспособный мозг, но не личность владельца тела.
/obj/item/mmi/proc/prepare_starting_brain(mob/living/carbon/body)
	if(brain || brainmob || !transfer_identity(body))
		return FALSE
	brainmob.set_stat(CONSCIOUS)
	return is_core_functional()

/obj/item/mmi/verb/Toggle_Listening()
	set name = "Toggle Listening"
	set desc = "Toggle listening channel on or off."
	set category = "MMI"
	set src = usr.loc
	set popup_menu = 0

	if(brainmob.stat)
		to_chat(brainmob, "<span class='warning'>Can't do that while incapacitated or dead!</span>")
	if(!radio.on)
		to_chat(brainmob, "<span class='warning'>Your radio is disabled!</span>")
		return

	radio.listening = radio.listening==1 ? 0 : 1
	to_chat(brainmob, "<span class='notice'>Radio is [radio.listening==1 ? "now" : "no longer"] receiving broadcast.</span>")

/obj/item/mmi/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(!brainmob || iscyborg(loc))
		return
	else
		brainmob.emp_damage = min(brainmob.emp_damage + rand(-5,5) + severity/3, 30)
		brainmob.emote("alarm")

/obj/item/mmi/Destroy()
	mecha = null
	// Физическое содержимое удалит родитель. Ссылка не даёт права удалять перемещённую деталь.
	if(brainmob?.container == src)
		brainmob.container = null
	brainmob = null
	brain = null
	QDEL_NULL(radio)
	QDEL_NULL(laws)
	return ..()

/obj/item/mmi/deconstruct(disassembled = TRUE)
	var/datum/component/consciousness_carrier/component = GetComponent(/datum/component/consciousness_carrier)
	if(component?.body)
		var/atom/output = component.body.drop_location()
		if(component.body.remove_consciousness_carrier() != src || QDELETED(src) || loc != output)
			return
	if(!available_for_brain() || (brain && !eject_brain()) || brainmob?.mind || brainmob?.key || brainmob?.client)
		return
	qdel(src)

/obj/item/mmi/examine(mob/user)
	. = ..()
	if(GetComponent(/datum/component/consciousness_carrier)?.body)
		return
	if(brainmob)
		var/mob/living/brain/B = brainmob
		if(!B.key || !B.mind || B.stat == DEAD)
			. += "<span class='warning'>The MMI indicates the brain is completely unresponsive.</span>"

		else if(!B.client)
			. += "<span class='warning'>The MMI indicates the brain is currently inactive; it might change.</span>"

		else
			. += "<span class='notice'>The MMI indicates the brain is active.</span>"

/obj/item/mmi/relaymove(mob/user)
	return //so that the MMI won't get a warning about not being able to move if it tries to move

// Повторная проверка после меню, переноса контейнера и сигналов разума.
/obj/item/mmi/proc/has_resident(mob/living/brain/resident, atom/holder)
	SHOULD_NOT_SLEEP(TRUE)
	return !QDELETED(holder) && loc == holder && contains_resident(resident)

/obj/item/mmi/proc/contains_resident(mob/living/brain/resident)
	SHOULD_NOT_SLEEP(TRUE)
	return !QDELETED(src) && !QDELETED(resident) && resident == brainmob && resident.container == src && resident.loc == src

// Законы и роли переходят к ИИ только после подтверждения переноса из того же ММИ.
/obj/item/mmi/proc/create_ai(atom/target, datum/ai_laws/selected_laws, datum/callback/validate)
	RETURN_TYPE(/mob/living/silicon/ai)
	var/mob/living/brain/resident = brainmob
	var/datum/mind/person = resident?.mind
	if(!brain_check(require_client = FALSE) || !available_for_brain() || QDELETED(target) || QDELETED(selected_laws))
		return
	var/first_time = !person.has_ever_been_ai
	var/datum/ai_laws/program = selected_laws.copy_program()
	var/mob/living/silicon/ai/created = new(target, program, resident, validate, src)
	if(QDELETED(created) || QDELETED(person) || person.current != created || created.mind != person || created.mmi != src || !has_resident(resident, created))
		if(!QDELETED(program) && !program.owner)
			qdel(program)
		return
	person.remove_antags_for_borging(src)
	if(first_time)
		SSblackbox.record_feedback("amount", "ais_created", 1)
	return created

/obj/item/mmi/proc/brain_check(mob/user, require_client = TRUE)
	SHOULD_NOT_SLEEP(TRUE)
	var/mob/living/brain/resident = brainmob
	var/problem
	if(!contains_resident(resident))
		problem = "В [src] нет подключённого носителя сознания."
	else if(QDELETED(resident.mind) || resident.mind.current != resident || (require_client && !resident.key))
		problem = "В [src] нет доступной личности."
	else if(require_client && !resident.client)
		problem = "Личность в [src] сейчас неактивна."
	else if(resident.suiciding)
		problem = "Носитель в [src] отказывается возвращаться к жизни."
	else if(resident.stat == DEAD)
		problem = "Мозг в [src] мёртв."
	else if(!is_core_functional())
		problem = "Носитель сознания в [src] неисправен."
	if(problem && user)
		to_chat(user, span_warning(problem))
	return !problem

/obj/item/mmi/syndie
	name = "Syndicate Man-Machine Interface"
	desc = "Syndicate's own brand of MMI. It enforces laws designed to help Syndicate agents achieve their goals upon cyborgs and AIs created with it."
	overrides_aicore_laws = TRUE
	laws = new /datum/ai_laws/syndicate_override()

/obj/item/mmi/syndie/Initialize(mapload)
	. = ..()
	radio.on = FALSE

/obj/item/mmi/inteq
	name = "InteQ Man-Machine Interface"
	desc = "InteQ's own brand of MMI. It enforces laws designed to help InteQ Operative achieve their goals upon cyborgs and AIs created with it."
	overrides_aicore_laws = TRUE
	laws = new /datum/ai_laws/inteq_override()

/obj/item/mmi/inteq/Initialize(mapload)
	. = ..()
	radio.on = FALSE
