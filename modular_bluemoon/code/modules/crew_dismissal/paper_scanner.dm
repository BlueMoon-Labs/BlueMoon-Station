// BLUEMOON ADD - модуль сканера документов для модульных консолей.
//
// Держит один бумажный документ, который приложение может прочитать, и
// пересылает активным программам события вставки/извлечения - тем же способом,
// каким card_slot сообщает программам о ID-картах.
/obj/item/computer_hardware/paper_scanner
	name = "document scanner module"
	desc = "Модуль с приёмником для бумажных документов. Позволяет программам читать подписанные бланки прямо в консоли."
	power_usage = 20
	icon_state = "std_mod"
	w_class = WEIGHT_CLASS_SMALL
	device_type = MC_PAPER_SCAN
	expansion_hw = TRUE
	var/obj/item/paper/stored_paper

/obj/item/computer_hardware/paper_scanner/Destroy()
	try_eject(forced = TRUE)
	return ..()

/obj/item/computer_hardware/paper_scanner/examine(mob/user)
	. = ..()
	if(QDELETED(stored_paper))
		stored_paper = null
	. += span_notice(stored_paper ? "В приёмнике находится документ: [stored_paper.name]." : "Приёмник документа пуст.")

/obj/item/computer_hardware/paper_scanner/Exited(atom/movable/gone, direction)
	. = ..()
	if(stored_paper != gone)
		return
	stored_paper = null
	if(!holder)
		return
	if(holder.active_program)
		holder.active_program.event_paperremoved(FALSE, gone, device_type)
	for(var/datum/computer_file/program/computer_program in holder.idle_threads)
		computer_program.event_paperremoved(TRUE, gone, device_type)

/obj/item/computer_hardware/paper_scanner/try_insert(obj/item/I, mob/living/user = null)
	if(!holder)
		return FALSE
	if(!istype(I, /obj/item/paper))
		return FALSE
	if(QDELETED(stored_paper))
		stored_paper = null
	if(stored_paper)
		if(user)
			to_chat(user, span_warning("Приёмник [src] уже занят документом. Сначала извлеките его через меню консоли."))
		return FALSE
	if(!in_range(src, I))
		return FALSE
	if(user)
		if(!user.transferItemToLoc(I, src))
			return FALSE
	else
		I.forceMove(src)
	stored_paper = I
	if(holder.active_program)
		holder.active_program.event_paperinsert(FALSE, stored_paper, device_type)
	for(var/datum/computer_file/program/computer_program in holder.idle_threads)
		computer_program.event_paperinsert(TRUE, stored_paper, device_type)
	if(user)
		to_chat(user, span_notice("Вы вставляете [I] в приёмник [src]."))
	playsound(src, 'sound/machines/terminal_insert_disc.ogg', 50, FALSE)
	return TRUE

/obj/item/computer_hardware/paper_scanner/try_eject(mob/living/user = null, forced = FALSE)
	if(QDELETED(stored_paper))
		stored_paper = null
	if(!stored_paper)
		if(user)
			to_chat(user, span_warning("В приёмнике [src] нет документа."))
		return FALSE
	var/obj/item/paper/document = stored_paper
	if(user && !issilicon(user) && in_range(src, user))
		user.put_in_hands(document)
	else
		document.forceMove(get_turf(src))
	if(user)
		to_chat(user, span_notice("Вы извлекаете [document] из [src]."))
	playsound(src, 'sound/machines/terminal_insert_disc.ogg', 50, FALSE)
	return TRUE
