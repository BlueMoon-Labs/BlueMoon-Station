/**
 * Creates a TGUI input list window and returns the user's response.
 *
 * This proc should be used to create alerts that the caller will wait for a response from.
 * Arguments:
 * * user - The user to show the input box to.
 * * message - The content of the input box, shown in the body of the TGUI window.
 * * title - The title of the input box, shown on the top of the TGUI window.
 * * items - The options that can be chosen by the user, each string is assigned a button on the UI.
 * * default - The option with this value will be selected on first paint of the TGUI window.
 * * timeout - The timeout of the input box, after which the input box will close and qdel itself. Set to zero for no timeout.
 * * strict_modern - Disabled the preference check of the input box, only allowing the TGUI window to show.
 */
/proc/tgui_input_list(mob/user, message, title = "Выбор", list/items, default, timeout = 0, strict_modern = FALSE, localize = FALSE)
	if (istext(user))
		stack_trace("tgui_alert() received text for user instead of mob")
		return
	if (!user)
		user = usr
	if(!length(items))
		return
	if (!istype(user))
		if (istype(user, /client))
			var/client/client = user
			user = client.mob
		else
			return
	if (QDELETED(user) || !user.client)
		return
	/// Client does NOT have tgui_input on: Returns regular input
	if(!user.client.prefs.tgui_input_mode && !strict_modern)
		if(localize)
			var/datum/tgui_list_input/native_input = new(user, message, title, items, default, 0, localize)
			var/choice = tgui_input_list(user, message, title, native_input.items, native_input.default)
			. = native_input.items_map[choice]
			qdel(native_input)
			return
		var/mob/prompt_mob = begin_native_prompt(user)
		var/native_answer = input(user, message, title, default) as null|anything in items
		end_native_prompt(prompt_mob)
		return native_answer
	var/datum/tgui_list_input/input = new(user, message, title, items, default, timeout, localize)
	input.ui_interact(user)
	input.wait()
	if (input)
		. = input.choice
		qdel(input)

/**
 * # tgui_list_input
 *
 * Datum used for instantiating and using a TGUI-controlled list input that prompts the user with
 * a message and shows a list of selectable options
 */
/datum/tgui_list_input
	/// Interface used to display the available choices.
	var/ui_interface = "ListInputModal"
	/// The title of the TGUI window
	var/title
	/// The textual body of the TGUI window
	var/message
	/// The list of items (responses) provided on the TGUI window
	var/list/items
	/// Items (strings specifically) mapped to the actual value (e.g. a mob or a verb)
	var/list/items_map
	/// The button that the user has pressed, null if no selection has been made
	var/choice
	/// The default item to be selected
	var/default
	/// The time at which the tgui_list_input was created, for displaying timeout progress.
	var/start_time
	/// The lifespan of the tgui_list_input, after which the window will close and delete itself.
	var/timeout
	/// Boolean field describing if the tgui_list_input was closed by the user.
	var/closed

/datum/tgui_list_input/New(mob/user, message, title, list/items, default, timeout, localize = FALSE)
	src.title = title
	src.message = message
	src.items = list()
	src.items_map = list()
	var/list/repeat_items = list()

	for(var/i in items)
		if(isnull(i))
			stack_trace("Null in a tgui_input_list() items")
			continue

		// Убираем управляющие символы, сохраняя кириллицу, иероглифы и эмодзи.
		// Список localize ограничивает перевод служебными пунктами среди имён и других динамических данных.
		var/translate_item = localize && istext(i) && (!islist(localize) || (i in localize))
		var/string_key = strip_control_chars(translate_item ? (GLOB.tgui_prompt_labels[i] || i) : "[i]")

		//avoids duplicated keys E.g: when areas have the same name
		string_key = avoid_assoc_duplicate_keys(string_key, repeat_items)
		while(!isnull(src.items_map[string_key]))
			string_key = avoid_assoc_duplicate_keys(string_key, repeat_items)

		src.items += string_key
		src.items_map[string_key] = i
		// Клиент выбирает по подписи, но вызывающий может передать объект или число.
		if(isnull(src.default) && i == default)
			src.default = string_key


	if (timeout)
		src.timeout = timeout
		start_time = world.time
		QDEL_IN(src, timeout)

/datum/tgui_list_input/Destroy(force, ...)
	if(!closed)
		SStgui.close_uis(src)
	items = null
	items_map = null
	. = ..()

/**
 * Waits for a user's response to the tgui_list_input's prompt before returning. Returns early if
 * the window was closed by the user.
 */
/datum/tgui_list_input/proc/wait()
	//QDELETED обязателен: если open() отвалился до того, как SStgui выставил DF_HAS_OPEN_UI,
	//то close_uis() выйдет сразу, ui_close() не отработает, closed останется FALSE - и цикл
	//будет крутиться на уже удалённом датуме вечно. У alert/number/checkboxes гард есть.
	while (!choice && !closed && !QDELETED(src))
		stoplag(1)

/datum/tgui_list_input/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, ui_interface)
		if(!ui.open())
			qdel(ui)
			ui_close(user)

/datum/tgui_list_input/ui_close(mob/user)
	. = ..()
	closed = TRUE

/datum/tgui_list_input/ui_state(mob/user)
	return GLOB.always_state

/datum/tgui_list_input/ui_static_data(mob/user)
	var/list/data = list()
	data["init_value"] = default || items[1]
	data["items"] = items
	data["large_buttons"] = user.client.prefs.tgui_large_buttons
	data["message"] = message
	data["swapped_buttons"] = !user.client.prefs.tgui_swapped_buttons
	data["title"] = title
	return data

/datum/tgui_list_input/ui_data(mob/user)
	var/list/data = list()
	if(timeout)
		data["timeout"] = clamp((timeout - (world.time - start_time) - 1 SECONDS) / (timeout - 1 SECONDS), 0, 1)
	return data

/datum/tgui_list_input/ui_act(action, list/params)
	. = ..()
	if (. || closed)
		return
	switch(action)
		if("submit")
			if (!istext(params["entry"]) || !(params["entry"] in items))
				return
			set_choice(items_map[params["entry"]])
			closed = TRUE
			SStgui.close_uis(src)
			return TRUE
		if("cancel")
			SStgui.close_uis(src)
			closed = TRUE
			return TRUE

/datum/tgui_list_input/proc/set_choice(choice)
	src.choice = choice

/**
 * Creates an asynchronous TGUI input list window with an associated callback.
 *
 * This proc should be used to create inputs that invoke a callback with the user's chosen option.
 * Arguments:
 * * user - The user to show the input box to.
 * * message - The content of the input box, shown in the body of the TGUI window.
 * * title - The title of the input box, shown on the top of the TGUI window.
 * * items - The options that can be chosen by the user, each string is assigned a button on the UI.
 * * default - The option with this value will be selected on first paint of the TGUI window.
 * * callback - The callback to be invoked when a choice is made.
 * * timeout - The timeout of the input box, after which the menu will close and qdel itself. Set to zero for no timeout.
 */
/proc/tgui_input_list_async(mob/user, message, title, list/items, default, datum/callback/callback, timeout = 60 SECONDS, localize = FALSE)
	if (istext(user))
		stack_trace("tgui_alert() received text for user instead of mob")
		return
	if (!user)
		user = usr
	if(!length(items))
		return
	if (!istype(user))
		if (istype(user, /client))
			var/client/client = user
			user = client.mob
		else
			return
	if (QDELETED(user) || !user.client)
		return
	var/datum/tgui_list_input/async/input = new(user, message, title, items, default, callback, timeout, localize)
	input.ui_interact(user)

/**
 * # async tgui_list_input
 *
 * An asynchronous version of tgui_list_input to be used with callbacks instead of waiting on user responses.
 */
/datum/tgui_list_input/async
	/// The callback to be invoked by the tgui_list_input upon having a choice made.
	var/datum/callback/callback

/datum/tgui_list_input/async/New(mob/user, message, title, list/items, default, callback, timeout, localize = FALSE)
	..(user, message, title, items, default, timeout, localize)
	src.callback = callback

/datum/tgui_list_input/async/Destroy(force, ...)
	QDEL_NULL(callback)
	. = ..()

/datum/tgui_list_input/async/ui_close(mob/user)
	. = ..()
	qdel(src)

/datum/tgui_list_input/async/set_choice(choice)
	. = ..()
	if(!isnull(src.choice))
		callback?.InvokeAsync(src.choice)

/datum/tgui_list_input/async/wait()
	return
