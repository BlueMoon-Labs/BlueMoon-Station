#define AI_LAW_INTRUSION_INSTALL (5.5 SECONDS)
#define AI_LAW_INTRUSION_DURATION (4 MINUTES)
#define AI_LAW_INTRUSION_DISCONNECT (10 SECONDS)

/mob/living/silicon/ai
	var/datum/ai_law_intrusion/neural_intrusion

/obj/machinery/computer/upload/ai
	var/datum/ai_law_intrusion/neural_intrusion

/obj/item/ai_module/syndicate/examine(mob/user)
	. = ..()
	. += span_notice("Сначала выберите ИИ в консоли загрузки законов и подключите модуль к консоли. Подключение занимает 5,5 секунды, загрузка — четыре минуты. ПКМ пустой рукой по консоли или ядру ИИ прерывает загрузку за 10 секунд.")

/// Проверяет, что консоль всё ещё может загрузить закон тому же ИИ.
/obj/machinery/computer/upload/ai/proc/neural_law_target_valid(mob/living/silicon/ai/target)
	if(QDELETED(src) || QDELETED(target) || current != target || !target.decentralized || !is_operational() || !can_upload_to(target))
		return FALSE
	var/obj/machinery/ai/data_core/core = target.loc
	return istype(core) && core.can_transfer_ai() && ai_same_debug_environment(src, target) && (core.z in SSmapping.get_connected_levels(z))

/// Подключает модуль после повторной проверки физического доступа и выбранного закона.
/obj/item/ai_module/syndicate/proc/start_law_intrusion(mob/living/user, obj/machinery/computer/upload/ai/console, mob/living/silicon/ai/target, law_signature, datum/callback/authorize)
	if(!can_start_law_intrusion(user, console, target, law_signature) || (authorize && !authorize.Invoke()))
		return FALSE
	console.visible_message(span_notice("[user] начинает подключать устройство к [console]."))
	if(!do_after(user, AI_LAW_INTRUSION_INSTALL, target = console) || !can_start_law_intrusion(user, console, target, law_signature) || (authorize && !authorize.Invoke()))
		return FALSE
	if(!user.transferItemToLoc(src, console))
		return FALSE
	new /datum/ai_law_intrusion(src, console, target, user, law_signature, authorize)
	to_chat(user, span_notice("Загрузка закона началась. Оставьте модуль подключённым на четыре минуты."))
	log_law("[key_name(user)] started a hacked-law upload to [key_name(target)] at [AREACOORD(console)].")
	return TRUE

/obj/item/ai_module/syndicate/proc/can_start_law_intrusion(mob/living/user, obj/machinery/computer/upload/ai/console, mob/living/silicon/ai/target, law_signature)
	return !QDELETED(src) && !QDELETED(user) && !QDELETED(console) && !issilicon(user) && !user.incapacitated() && user.Adjacent(console) && user.is_holding(src) && loc == user && length(laws) && length(trim(laws[1])) && json_encode(laws) == law_signature && console.neural_law_target_valid(target) && !target.neural_intrusion && !console.neural_intrusion && !console.check_upload_cooldown(user)

/datum/ai_law_intrusion
	var/obj/item/ai_module/syndicate/module
	var/obj/machinery/computer/upload/ai/console
	var/mob/living/silicon/ai/target
	var/obj/machinery/ai/data_core/core
	var/datum/weakref/operator_ref
	var/datum/callback/authorization
	var/law_signature
	var/started_at
	var/next_warning
	var/finished = FALSE

/datum/ai_law_intrusion/New(obj/item/ai_module/syndicate/board, obj/machinery/computer/upload/ai/upload_console, mob/living/silicon/ai/recipient, mob/living/operator, signature, datum/callback/authorize)
	. = ..()
	module = board
	console = upload_console
	target = recipient
	core = recipient.loc
	operator_ref = WEAKREF(operator)
	authorization = authorize
	law_signature = signature
	started_at = world.time
	next_warning = world.time + 1 MINUTES
	console.neural_intrusion = src
	target.neural_intrusion = src
	for(var/atom/participant as anything in list(module, console, core, target))
		RegisterSignals(participant, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING), PROC_REF(cancel_on_signal))
	for(var/atom/port as anything in list(console, core))
		RegisterSignal(port, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))
	START_PROCESSING(SSprocessing, src)
	warn_ai("БЕЗОПАСНОСТЬ: Неизвестное устройство подключилось к консоли загрузки законов. Попросите экипаж отключить его на консоли или вашем ядре.")

/datum/ai_law_intrusion/proc/connection_valid()
	if(finished || QDELETED(module) || QDELETED(console) || QDELETED(core) || QDELETED(target) || module.loc != console || target.loc != core || console.neural_intrusion != src || target.neural_intrusion != src)
		return FALSE
	if(!console.neural_law_target_valid(target) || json_encode(module.laws) != law_signature)
		return FALSE
	var/mob/living/operator = operator_ref?.resolve()
	return !QDELETED(operator) && (!authorization || (!operator.incapacitated() && operator.Adjacent(console) && authorization.Invoke()))

/datum/ai_law_intrusion/process(delta_time)
	if(!connection_valid())
		qdel(src)
		return PROCESS_KILL
	if(world.time >= started_at + AI_LAW_INTRUSION_DURATION)
		var/mob/living/operator = operator_ref.resolve()
		finished = TRUE
		console.apply_law_module(module, target, operator)
		warn_ai("БЕЗОПАСНОСТЬ: Целостность системы законов нарушена. Посторонний закон принят.")
		qdel(src)
		return PROCESS_KILL
	if(world.time >= next_warning)
		next_warning = world.time + 1 MINUTES
		warn_ai("БЕЗОПАСНОСТЬ: Посторонняя загрузка закона продолжается. Требуется физическое вмешательство.")

/datum/ai_law_intrusion/proc/warn_ai(message)
	if(!QDELETED(target) && target.stat != DEAD)
		to_chat(target, span_userdanger(message))
		target.dashboard?.telemetry_log.record(message, "warning")

/datum/ai_law_intrusion/proc/cancel_on_signal()
	SIGNAL_HANDLER
	if(!finished)
		qdel(src)

/datum/ai_law_intrusion/proc/on_examine(atom/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_warning("Неизвестное устройство загружает закон. Нажмите ПКМ пустой рукой, чтобы отключить его (10 секунд).")

/datum/ai_law_intrusion/proc/disconnect(mob/living/user, atom/port)
	if(!do_after(user, AI_LAW_INTRUSION_DISCONNECT, target = port) || QDELETED(src) || finished || QDELETED(user) || user.incapacitated() || user.get_active_held_item() || !user.Adjacent(port))
		return
	log_law("[key_name(user)] disconnected a hacked-law upload at [AREACOORD(port)].")
	qdel(src)

/datum/ai_law_intrusion/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	for(var/atom/participant as anything in list(module, console, core, target))
		if(participant)
			UnregisterSignal(participant, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING, COMSIG_PARENT_EXAMINE))
	if(console?.neural_intrusion == src)
		console.neural_intrusion = null
	if(target?.neural_intrusion == src)
		target.neural_intrusion = null
	if(!finished)
		warn_ai("БЕЗОПАСНОСТЬ: Постороннее устройство отключено; загрузка закона отменена.")
	if(!QDELETED(module) && module.loc == console)
		module.forceMove(get_turf(console))
	module = null
	console = null
	target = null
	core = null
	operator_ref = null
	QDEL_NULL(authorization)
	return ..()

/datum/ai_law_intrusion/proc/status_data()
	return list("source" = ai_localized_area(console), "elapsed" = round((world.time - started_at) / (1 SECONDS)))

/// Обрабатывает ПКМ пустой рукой только на концах активной загрузки.
/proc/try_disconnect_neural_law_upload(mob/living/user, atom/port)
	if(!isliving(user) || issilicon(user) || user.incapacitated() || !user.Adjacent(port))
		return FALSE
	var/datum/ai_law_intrusion/intrusion
	if(istype(port, /obj/machinery/computer/upload/ai))
		var/obj/machinery/computer/upload/ai/console = port
		intrusion = console.neural_intrusion
	else if(istype(port, /obj/machinery/ai/data_core))
		for(var/mob/living/silicon/ai/ai in port)
			if(ai.neural_intrusion && ai.neural_intrusion.core == port)
				intrusion = ai.neural_intrusion
				break
	if(QDELETED(intrusion))
		return FALSE
	port.visible_message(span_notice("[user] начинает отключать неизвестное устройство."))
	INVOKE_ASYNC(intrusion, TYPE_PROC_REF(/datum/ai_law_intrusion, disconnect), user, port)
	return TRUE

#undef AI_LAW_INTRUSION_INSTALL
#undef AI_LAW_INTRUSION_DURATION
#undef AI_LAW_INTRUSION_DISCONNECT
