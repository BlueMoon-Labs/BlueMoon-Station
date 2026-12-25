/**
 * Creates a TGUI window with a text input. Returns the user's response.
 *
 * This proc should be used to create windows for text entry that the caller will wait for a response from.
 * If tgui fancy chat is turned off: Will return a normal input. If max_length is specified, will return
 * stripped_multiline_input.
 *
 * Arguments:
 * * user - The user to show the text input to.
 * * message - The content of the text input, shown in the body of the TGUI window.
 * * title - The title of the text input modal, shown on the top of the TGUI window.
 * * default - The default (or current) value, shown as a placeholder.
 * * max_length - Specifies a max length for input. MAX_MESSAGE_LEN is default (4096)
 * * multiline -  Bool that determines if the input box is much larger. Good for large messages, laws, etc.
 * * encode - Toggling this determines if input is filtered via html_encode. Setting this to FALSE gives raw input.
 * * timeout - The timeout of the textbox, after which the modal will close and qdel itself. Set to zero for no timeout.
 * * button_labels - Optional TGUI labels keyed by "submit" and "cancel".
 */
// trim_input = FALSE сохраняет крайние пробелы, не отключая лимит и фильтрацию управляющих символов.
/proc/tgui_input_text(mob/user, message = "", title = "Ввод текста", default, max_length = INFINITY, multiline = FALSE, encode = FALSE, timeout = 0, prevent_enter = FALSE, hint = null, list/button_labels = null, trim_input = TRUE)
	if (istext(user))
		stack_trace("tgui_input_text() received text for user instead of mob")
		return
	if (!user)
		user = usr
	if (!istype(user))
		if (istype(user, /client))
			var/client/client = user
			user = client.mob
		else
			return
	if(QDELETED(user) || !user.client)
		return null
	// Client does NOT have tgui_input on: Returns regular input
	if(!user.client.prefs.tgui_input_mode)
		var/native_answer = tgui_input_text_raw(user, message, title, default, multiline)
		if(isnull(native_answer))
			return null
		if(!trim_input)
			native_answer = strip_control_chars(native_answer)
			if(encode)
				native_answer = html_encode_readable(native_answer)
			return max_length ? copytext_char(native_answer, 1, max_length + 1) : native_answer
		if(encode)
			return finalize_stripped_input(native_answer, max_length, FALSE)
		native_answer = strip_control_chars(native_answer)
		return trim(max_length ? copytext_char(native_answer, 1, max_length + 1) : native_answer)
	var/datum/tgui_input_text/text_input = new(user, message, title, default, max_length, multiline, encode, timeout, prevent_enter, hint, trim_input)
	text_input.button_labels = button_labels
	text_input.ui_interact(user)
	text_input.wait()
	if (text_input)
		. = text_input.entry
		qdel(text_input)

// Сохраняет ответ без обрезки и кодирования: ограничения и санитизация остаются у вызывающего.
// strict_byond принудительно открывает нативный диалог для вербов с префом tgui_input_verbs.
/proc/tgui_input_text_raw(mob/user, message = "", title = "", default = "", multiline = FALSE, strict_byond = FALSE)
	if(!user)
		user = usr
	if(istype(user, /client))
		var/client/prompt_client = user
		user = prompt_client.mob
	if(!istype(user) || QDELETED(user) || !user.client)
		return null
	if(!user.client.prefs?.tgui_input_mode || strict_byond)
		var/mob/prompt_mob = begin_native_prompt(user)
		var/native_answer
		if(multiline)
			native_answer = input(user, message, title, default) as message|null
		else
			native_answer = input(user, message, title, default) as text|null
		end_native_prompt(prompt_mob)
		return native_answer
	// Лимит здесь не задаётся: старые обёртки проверяют байты, HTML-сущности и отмену по-разному.
	var/datum/tgui_input_text/raw/text_input = new(user, message, title, default, INFINITY, multiline, FALSE, 0)
	text_input.ui_interact(user)
	text_input.wait()
	if(!QDELETED(text_input))
		. = text_input.entry
		qdel(text_input)

/**
 * tgui_input_text
 *
 * Datum used for instantiating and using a TGUI-controlled text input that prompts the user with
 * a message and has an input for text entry.
 */
/datum/tgui_input_text
	/// Optional labels for the submit and cancel buttons.
	var/list/button_labels
	/// Boolean field describing if the tgui_input_text was closed by the user.
	var/closed
	/// The default (or current) value, shown as a default.
	var/default
	/// Whether the input should be stripped using html_encode
	var/encode
	/// The entry that the user has return_typed in.
	var/entry
	/// The maximum length for text entry
	var/max_length
	/// The prompt's body, if any, of the TGUI window.
	var/message
	/// Multiline input for larger input boxes.
	var/multiline
	/// The time at which the text input was created, for displaying timeout progress.
	var/start_time
	/// The lifespan of the text input, after which the window will close and delete itself.
	var/timeout
	/// The title of the TGUI window
	var/title

	var/prevent_enter

	var/hint
	// Обрезать крайние пробелы после фильтрации и ограничения длины.
	var/trim_input = TRUE

/datum/tgui_input_text/New(mob/user, message, title, default, max_length, multiline, encode, timeout, prevent_enter, hint, trim_input = TRUE)
	src.default = default
	src.encode = encode
	src.max_length = max_length
	src.message = message
	src.multiline = multiline
	src.title = title
	src.hint = hint
	src.trim_input = trim_input
	if (timeout)
		src.timeout = timeout
		start_time = world.time
		QDEL_IN(src, timeout)
	src.prevent_enter = prevent_enter

/datum/tgui_input_text/Destroy(force, ...)
	SStgui.close_uis(src)
	. = ..()

/**
 * Waits for a user's response to the tgui_text_input's prompt before returning. Returns early if
 * the window was closed by the user.
 */
/datum/tgui_input_text/proc/wait()
	//См. tgui_input/list.dm: без проверки на QDELETED цикл переживает собственный датум.
	while (!entry && !closed && !QDELETED(src))
		stoplag(1)

/datum/tgui_input_text/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "TextInputModal")
		if(!ui.open())
			qdel(ui)
			ui_close(user)

/datum/tgui_input_text/ui_close(mob/user)
	. = ..()
	closed = TRUE

/datum/tgui_input_text/ui_state(mob/user)
	return GLOB.always_state

/datum/tgui_input_text/ui_static_data(mob/user)
	var/list/data = list()
	if(button_labels)
		data["button_labels"] = button_labels
	data["large_buttons"] = user.client.prefs.tgui_large_buttons
	data["max_length"] = max_length
	data["message"] = message
	data["multiline"] = multiline
	data["placeholder"] = default // Default is a reserved keyword
	data["swapped_buttons"] = !user.client.prefs.tgui_swapped_buttons
	data["title"] = title
	data["prevent_enter"] = prevent_enter
	data["hint"] = hint
	return data

/datum/tgui_input_text/ui_data(mob/user)
	var/list/data = list()
	if(timeout)
		data["timeout"] = clamp((timeout - (world.time - start_time) - 1 SECONDS) / (timeout - 1 SECONDS), 0, 1)
	return data

/datum/tgui_input_text/ui_act(action, list/params)
	. = ..()
	if (. || closed)
		return
	switch(action)
		if("submit")
			if(!istext(params["entry"]))
				return
			// BLUEMOON EDIT - исправление счета по байтам, а не по символам Юникода
			if(length_char(params["entry"]) > max_length)
				// Молчаливый return выглядел как "кнопка не работает": окно остаётся открытым,
				// а почему ввод не принят - неизвестно.
				to_chat(usr, span_warning("Слишком длинный текст: [length_char(params["entry"])] символов при лимите [max_length]."))
				return
			// Должно совпадать с кодировщиком set_entry (html_encode_readable), иначе получим ложное "clipped" на одних только кавычках
			if(encode && (length_char(html_encode_readable(params["entry"])) > max_length))
				to_chat(usr, span_notice("Ваше сообщение сокращено из-за использования специальных символов."))
			set_entry(params["entry"])
			closed = TRUE
			SStgui.close_uis(src)
			return TRUE
		if("cancel")
			SStgui.close_uis(src)
			closed = TRUE
			return TRUE

/datum/tgui_input_text/proc/set_entry(entry)
	if(!istext(entry))
		return
	// Удаляем управляющие символы: HTML-кодирование не защищает от повреждения обмена с TGUI и ключей сохранения.
	entry = strip_control_chars(entry)
	var/converted_entry = encode ? html_encode_readable(entry) : entry
	// trim использует исключающую правую границу copytext_char: сохраняем все max_length символов.
	if(max_length)
		converted_entry = copytext_char(converted_entry, 1, max_length + 1)
	src.entry = trim_input ? trim(converted_entry) : converted_entry

// В отличие от encode = FALSE, не удаляет пробелы и управляющие символы до проверок вызывающего.
/datum/tgui_input_text/raw/set_entry(entry)
	if(istext(entry))
		src.entry = entry

/**
 * Creates an asynchronous TGUI input text window with an associated callback.
 *
 * This proc should be used to create inputs that invoke a callback with the user's chosen option.
 * Arguments:
 * * user - The user to show the input box to.
 * * message - The content of the input box, shown in the body of the TGUI window.
 * * title - The title of the input box, shown on the top of the TGUI window.
 * * default - The default value pre-populated in the input box.
 * * callback - The callback to be invoked when a choice is made.
 * * timeout - The timeout of the input box, after which the menu will close and qdel itself. Set to zero for no timeout.
 */
/proc/tgui_input_text_async(mob/user, message, title, default, datum/callback/callback, max_length, multiline, encode, timeout = 60 SECONDS, trim_input = TRUE)
	if (istext(user))
		stack_trace("tgui_input_text_async() received text for user instead of mob")
		return
	if (!user)
		user = usr
	if (!istype(user))
		if (istype(user, /client))
			var/client/client = user
			user = client.mob
		else
			return
	if(QDELETED(user) || !user.client)
		return null
	var/datum/tgui_input_text/async/input = new(user, message, title, default, callback, max_length, multiline, encode, timeout, trim_input)
	input.ui_interact(user)

/**
 * # async tgui_text_input
 *
 * An asynchronous version of tgui_text_input to be used with callbacks instead of waiting on user responses.
 */
/datum/tgui_input_text/async
	/// The callback to be invoked by the tgui_text_input upon having a choice made.
	var/datum/callback/callback

/datum/tgui_input_text/async/New(mob/user, message, title, default, callback, max_length, multiline, encode, timeout, trim_input = TRUE)
	..(user, message, title, default, max_length, multiline, encode, timeout, trim_input = trim_input)
	src.callback = callback

/datum/tgui_input_text/async/Destroy(force, ...)
	QDEL_NULL(callback)
	. = ..()

/datum/tgui_input_text/async/ui_close(mob/user)
	. = ..()
	qdel(src)

/datum/tgui_input_text/async/set_entry(entry)
	. = ..()
	if(!isnull(src.entry))
		callback?.InvokeAsync(src.entry)

/datum/tgui_input_text/async/wait()
	return
