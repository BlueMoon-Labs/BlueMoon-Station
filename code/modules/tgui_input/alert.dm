// Переводим только подписи: вызывающий код продолжает получать исходные значения.
// Для списков перевод включается явно, чтобы не менять имена игроков и названия объектов.
GLOBAL_LIST_INIT(tgui_prompt_labels, list(
	"Ok" = "ОК",
	"OK" = "ОК",
	"Yes" = "Да",
	"No" = "Нет",
	"YES" = "ДА",
	"NO" = "НЕТ",
	"yes" = "да",
	"no" = "нет",
	"Yes." = "Да.",
	"No." = "Нет.",
	"Cancel" = "Отмена",
	"cancel" = "отмена",
	"Abort" = "Отмена",
	"ABORT " = "ОТМЕНА ",
	" ABORT" = " ОТМЕНА",
	"ABORT-ABORT-ABORT" = "ОТМЕНА-ОТМЕНА-ОТМЕНА",
	"Confirm" = "Подтвердить",
	"Continue" = "Продолжить",
	"Restart" = "Перезапустить",
	"Start Now" = "Начать сейчас",
	"Do it" = "Выполнить",
	"I'm Sure" = "Подтвердить",
	"I'm sure" = "Подтвердить",
	"Nevermind" = "Неважно",
	"They did what?" = "Что они сделали?",
	"Add option" = "Добавить вариант",
	"Finish" = "Завершить",
	"Permanent" = "Постоянно",
	"Temporary" = "Временно",
	"Use it anyway" = "Всё равно использовать",
	"oh no" = "О нет",
	"Oh Darn" = "Вот незадача",
	"Save" = "Сохранить",
	"Load" = "Загрузить",
	"Search" = "Поиск",
	"Choose from a list" = "Выбрать из списка",
	"I'm feeling lucky" = "Мне повезёт",
	"One" = "Один",
	"Many" = "Много",
	"Unique" = "Отдельно для каждого",
	"Same" = "Одинаково для всех",
	"Key" = "Ключ",
	"Assigned Value" = "Присвоенное значение",
	"Type" = "Тип",
	"Text" = "Текст",
	"Strictly this type" = "Только этот тип",
	"This type and subtypes" = "Этот тип и подтипы",
	"Strict type" = "Только этот тип",
	"Type and subtypes" = "Этот тип и подтипы",
	"Transform" = "Превратить",
	"Show" = "Показать",
	"Forge/Reset" = "Подделать или сбросить",
	"Change Account ID" = "Изменить номер счёта",
	"Reset" = "Сбросить",
	"Amend ID" = "Изменить карту",
	"Open" = "Открыть",
	"Style" = "Причёска",
	"Color" = "Цвет",
	"Change to 15" = "Установить 15",
	"Left" = "Левая",
	"Right" = "Правая",
	"Combat Equipment" = "Боевое снаряжение",
	"Ritual Dagger" = "Ритуальный кинжал",
	"Juggernaut" = "Джаггернаут",
	"Wraith" = "Призрак",
	"Artificer" = "Ремесленник",
	"Agent" = "Агент",
	"Scientist" = "Учёный",
	"My life for Nar'Sie!" = "Моя жизнь за Нар'Си!",
	"Summon a Cult Ghost" = "Призвать призрака культа",
	"Ascend as a Dark Spirit" = "Вознестись тёмным духом",
	"Maid-Drone" = "Дрон-горничная",
	"Hunter" = "Охотник",
	"Sentinel" = "Страж",
	"Drone" = "Дрон",
	"Queen" = "Королева",
	"Praetorian" = "Преторианец",
	"Larva" = "Личинка",
	"Crew Member" = "Член экипажа",
	"Animal" = "Животное",
	"Reactivate" = "Включить заново",
	"Cannibalize" = "Разобрать на запчасти",
	"Nothing" = "Ничего",
	"Enable" = "Включить",
	"Disable" = "Отключить",
	"On" = "Включить",
	"Off" = "Выключить",
	"Automatic" = "Автоматически",
	"Make Your Own" = "Создать свою",
	"Random" = "Случайная",
	"Choose" = "Выбрать",
	"Instant!" = "Немедленно!",
	"40 seconds (crush the hope of a normal shift)" = "Через 40 секунд (разрушить надежду на обычную смену)",
	"No Antags" = "Без антагонистов",
	"Some Antags" = "Часть — антагонисты",
	"All Antags!" = "Все — антагонисты!",
	"Intensify Summon Events" = "Усилить призыв событий",
	"Turn Off Summon Events" = "Отключить призыв событий",
	"Force Reconnect" = "Переподключить принудительно",
	"Try disabling filename mutations" = "Отключить преобразование имён файлов",
	"Jump" = "Перейти",
	"Place Another" = "Разместить ещё одну",
	"Normal" = "Обычная",
	"Shuttle" = "Шаттл",
	"Upload Anyways" = "Всё равно загрузить",
	"Fly" = "Отправить",
	"Retarget" = "Изменить назначение",
	"Really!" = "Подтвердить!",
	"File" = "Файл",
	"Direct Input" = "Прямой ввод",
	"Delete that shit" = "Удалить эту хрень",
	"Minimum Level Setting" = "Минимальный уровень",
	"Maximum Level Setting" = "Максимальный уровень",
	"Lethals Only Toggle" = "Только летальные боеприпасы",
	"Suggestion" = "Внушение",
	"Release" = "Освободить",
	"Yes, disable purchases/events" = "Да, отключить покупки и события",
	"No, I want to possibly get owned" = "Нет, я принимаю риск",
	"full accessories" = "Все аксессуары",
	"only directional sprites" = "Только спрайты направлений",
	"default sprites" = "Стандартные спрайты",
	"Ghost Form" = "Внешность призрака",
	"Ghost Orbit" = "Орбита призрака",
	"Ghost Accessories" = "Аксессуары призрака",
	"Their Setting" = "Их настройки",
	"Default Sprites" = "Стандартные спрайты",
	"White Ghost" = "Белый призрак",
	"Proceed" = "Продолжить",
	"High" = "Высокая",
	"Medium" = "Средняя",
	"Minor" = "Низкая",
	"None" = "Нет",
	"high" = "высокая",
	"medium" = "средняя",
	"minor" = "низкая",
	"none" = "нет",
	"Low" = "Низкая",
	"Critical" = "Критическая",
	"low" = "низкая",
	"normal" = "обычная",
	"Any" = "Любая",
	"Power" = "Сила",
	"Wealth" = "Богатство",
	"Immortality" = "Бессмертие",
	"To Kill" = "Убивать",
	"Peace" = "Мир",
	"The Station To Disappear" = "Исчезновение станции",
	"Prestige" = "Престиж",
	"Magic" = "Магия",
	"Knowledge" = "Знания",
	"Friendship" = "Дружба",
	"Scale" = "Масштаб",
	"Translate" = "Смещение",
	"Rotate" = "Поворот",
	"add" = "добавить",
	"remove" = "удалить",
	"augment" = "аугментировать",
	"add organ" = "Добавить орган",
	"add implant" = "Добавить имплант",
	"drop organ/implant" = "Извлечь орган или имплант",
	"remove organ/implant" = "Удалить орган или имплант",
	"Add" = "Добавить",
	"Remove" = "Удалить",
	"All" = "Все",
	"Specific" = "Конкретный",
	"(ADD VAR)" = "(ДОБАВИТЬ ПЕРЕМЕННУЮ)",
	"(CLEAR NULLS)" = "(УДАЛИТЬ ПУСТЫЕ)",
	"(CLEAR DUPES)" = "(УДАЛИТЬ ДУБЛИКАТЫ)",
	"(SHUFFLE)" = "(ПЕРЕМЕШАТЬ)",
	"(new custom antag)" = "(новый собственный антагонист)",
	"Single Option" = "Один вариант",
	"Text Reply" = "Текстовый ответ",
	"Rating" = "Оценка",
	"Multiple Choice" = "Несколько вариантов",
	"Instant Runoff Voting" = "Преференциальное голосование",
	"Title" = "Название",
	"Contents" = "Содержимое",
	"Author" = "Автор",
	"Plant Name" = "Название растения",
	"Seed Description" = "Описание семян",
	"Product Description" = "Описание плодов",
	"Rename" = "Переименовать",
	"Change description" = "Изменить описание",
	"Linear" = "Линейное",
	"Exponential" = "Экспоненциальное",
	"Stake" = "Кол",
	"Grill" = "Гриль",
	"Familiar Location" = "Местоположение фамильяра",
	"Familiar Species" = "Вид фамильяра",
	"Familiar Sentience" = "Разум фамильяра",
	"Familiar Name" = "Имя фамильяра",
	"Maintenance Drone" = "Дрон обслуживания",
	"Repair Drone" = "Ремонтный дрон",
	"Scout Drone" = "Дрон-разведчик",
	"Players" = "Игроки",
	"Admins" = "Администраторы",
	"Mobs" = "Мобы",
	"Living Mobs" = "Живые мобы",
	"Dead Mobs" = "Мёртвые мобы",
	"Clients" = "Клиенты",
	"Joined Clients" = "Подключавшиеся клиенты",
	"Write" = "Написать",
	"Edit" = "Изменить",
	"red" = "красный",
	"pink" = "розовый",
	"blue" = "синий",
	"cyan" = "голубой",
	"green" = "зелёный",
	"lime" = "салатовый",
	"yellow" = "жёлтый",
	"orange" = "оранжевый",
	"violet" = "фиолетовый",
	"purple" = "пурпурный",
	"black" = "чёрный",
	"gray" = "серый",
	"grey" = "серый",
	"white" = "белый",
	"amber" = "янтарный",
	"lambda" = "лямбда",
	"gamma" = "гамма",
	"epsilon" = "эпсилон",
	"delta" = "дельта",
	"OBJECT" = "ОБЪЕКТ",
	"MOB" = "МОБ",
	"airlock" = "шлюз",
	"firelock" = "пожарная створка",
	"fire alarm" = "пожарная сигнализация",
	"air alarm" = "воздушная сигнализация",
	"APC" = "ЛКП",
	"string" = "строка",
	"number" = "число",
	"ref" = "ссылка",
	"copy" = "копия",
	"null" = "пустое значение",
	"repair" = "починить",
	"seal" = "запечатать",
	"unseal" = "вскрыть",
	"GOOD BYE" = "ДО СВИДАНИЯ",
	"Top" = "Верх",
	"Bottom" = "Низ",
	"Socks" = "Носки",
	"Remove a Honey Frame" = "Извлечь медовую рамку",
	"Remove the Queen Bee" = "Извлечь пчелиную матку",
	"From Point Card/Storage" = "С карточки очков",
	"To Point Card/Storage" = "На карточку очков",
	"new team" = "новая команда",
	"Avg time" = "Среднее время",
	"Total Time" = "Общее время",
	"Call Count" = "Количество вызовов",
	"confirm = TRUE;" = "Подтвердить активацию",
	"confirm = FALSE;" = "Отмена активации",
	"Regular Restart" = "Обычный перезапуск",
	"Regular Restart (with delay)" = "Обычный перезапуск с задержкой",
	"Hard Restart (No Delay/Feeback Reason)" = "Жёсткий перезапуск без задержки и причины",
	"Hardest Restart (No actions, just reboot)" = "Немедленный перезапуск без подготовки",
	"Server Restart (Kill and restart DD)" = "Остановить и перезапустить DreamDaemon",
	"Small Bomb" = "Малая бомба",
	"Medium Bomb" = "Средняя бомба",
	"Big Bomb" = "Большая бомба",
	"Custom Bomb" = "Собственная бомба",
	"Maxcap" = "Предельная мощность",
	"Small Bomb (1, 2, 3, 3)" = "Малая бомба (1, 2, 3, 3)",
	"Medium Bomb (2, 3, 4, 4)" = "Средняя бомба (2, 3, 4, 4)",
	"Big Bomb (3, 5, 7, 5)" = "Большая бомба (3, 5, 7, 5)",
	"Naked" = "Без одежды",
	"Custom" = "Собственный вариант",
	"As Job..." = "По должности...",
	"As Plasmaman..." = "Для плазмамена...",
	"Preset - Basic" = "Готовое — обычное",
	"Preset - Dynamic" = "Готовое — динамическое",
	"Blood Spear (150)" = "Кровавое копьё (150)",
	"Blood Halberd (250)" = "Кровавая алебарда (250)",
	"Blood Bolt Barrage (300)" = "Залп кровавых снарядов (300)",
	"Blood Beam (500)" = "Кровавый луч (500)",
	"acedia" = "уныние",
	"gluttony" = "чревоугодие",
	"greed" = "жадность",
	"sloth" = "лень",
	"wrath" = "гнев",
	"envy" = "зависть",
	"pride" = "гордыня",
	"Trick" = "Гадость",
	"Treat" = "Сладость",
	"How do I get candies?" = "Как мне получить конфеты?",
	"Do I know you from somewhere?" = "Мы раньше встречались?",
	"Object - 3 candies" = "Предмет — 3 конфеты",
	"Potion - 2 candies" = "Зелье — 2 конфеты",
	"Jacqueline Tracker - 2 candies" = "Маячок Жаклин — 2 конфеты",
	"Plushie - 1 candy" = "Мягкая игрушка — 1 конфета",
	"Can I get to know you instead?" = "Может, лучше познакомимся?",
	"You really came all this way for candy?" = "Ты проделала весь этот путь ради конфет?",
	"Why do you want the candies?" = "Зачем тебе конфеты?",
	"What is that on your head?" = "Что у тебя на голове?",
	"What is it like being a witch?" = "Каково быть ведьмой?",
	"Are you a witch?" = "Ты ведьма?",
	"Can I take you out on a date?" = "Можно пригласить тебя на свидание?",
	"Manual" = "Ручная",
	"How do Automatics work?" = "Как работает автоматическая трансмиссия?",
	"Nothing, thanks" = "Ничего, спасибо",
	"Customise" = "Настроить самостоятельно",
	"Are you a computer now Jacq?" = "Жаклин, теперь ты компьютер?",
	"Racer" = "Гоночный",
	"Truck" = "Грузовик",
	"Cyber" = "Кибернетический",
	"Ambulance" = "Скорая помощь",
	"Pod" = "Капсула",
	"Clown" = "Клоун",
	"Theme Warp" = "Искажение окружения",
	"Bolter" = "Излучатель",
	"Dark Revival" = "Тёмное возрождение",
	"Lightgeist Healers" = "Светлые духи-целители",
	"Refresher" = "Восстановитель",
	"Possessor" = "Одержимость",
	"touch" = "касание",
	"speech" = "речь",
	"heat" = "нагрев",
	"bullet" = "пуля",
	"energy" = "энергия",
	"bomb" = "взрыв",
	"bumping" = "столкновение",
	"weapon" = "оружие",
	"magic" = "магия",
	"Infinite Transit" = "Бесконечный перелёт",
	"Delete Shuttle" = "Удалить шаттл",
	"Into The Sunset (delete & greentext 'escape')" = "Навстречу закату (удалить и засчитать побег)",
	"anus" = "анус"
))

/**
 * Creates a TGUI alert window and returns the user's response.
 *
 * This proc should be used to create alerts that the caller will wait for a response from.
 * Arguments:
 * * user - The user to show the alert to.
 * * message - The content of the alert, shown in the body of the TGUI window.
 * * title - The of the alert modal, shown on the top of the TGUI window.
 * * buttons - The options that can be chosen by the user, each string is assigned a button on the UI.
 * * timeout - The timeout of the alert, after which the modal will close and qdel itself. Set to zero for no timeout.
 * * autofocus - The bool that controls if this alert should grab window focus.
 */
/proc/tgui_alert(mob/user, message = "", title, list/buttons = list("Ok"), timeout = 0, autofocus = TRUE, strict_byond = FALSE)
	if (istext(buttons))
		stack_trace("tgui_alert() received text for buttons instead of list")
		return
	if(!islist(buttons) || !length(buttons))
		return null
	if (istext(user))
		stack_trace("tgui_alert() received text for user instead of list")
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
	// A gentle nudge - you should not be using TGUI alert for anything other than a simple message.
	//if(length(buttons) > 3)
	//	log_tgui(user, "Error: TGUI Alert initiated with too many buttons. Use a list.", "TguiAlert")
	//	return tgui_input_list(user, message, title, buttons, timeout, autofocus)

	// Client does NOT have tgui_input on: Returns regular input
	if(!user.client?.prefs?.tgui_input_mode || strict_byond)
		if(length(buttons) >= 1 && length(buttons) <= 3)
			var/datum/tgui_alert/native_prompt = new(user, message, title, buttons, 0, autofocus)
			var/mob/prompt_mob = begin_native_prompt(user)
			var/native_answer
			if(length(buttons) == 1)
				native_answer = alert(user, message, title, native_prompt.buttons[1])
			else if(length(buttons) == 2)
				native_answer = alert(user, message, title, native_prompt.buttons[1], native_prompt.buttons[2])
			else
				native_answer = alert(user, message, title, native_prompt.buttons[1], native_prompt.buttons[2], native_prompt.buttons[3])
			end_native_prompt(prompt_mob)
			. = native_prompt.button_values[native_answer]
			qdel(native_prompt)
			return

	var/datum/tgui_alert/alert = new(user, message, title, buttons, timeout, autofocus)
	alert.ui_interact(user)
	alert.wait()
	if (alert)
		. = alert.choice
		qdel(alert)

/**
 * # tgui_alert
 *
 * Datum used for instantiating and using a TGUI-controlled modal that prompts the user with
 * a message and has buttons for responses.
 */
/datum/tgui_alert
	/// The title of the TGUI window
	var/title
	/// The textual body of the TGUI window
	var/message
	/// The list of buttons (responses) provided on the TGUI window
	var/list/buttons
	/// The button that the user has pressed, null if no selection has been made
	var/choice
	/// The time at which the tgui_modal was created, for displaying timeout progress.
	var/start_time
	/// The lifespan of the tgui_modal, after which the window will close and delete itself.
	var/timeout
	/// The bool that controls if this modal should grab window focus
	var/autofocus
	/// Boolean field describing if the tgui_modal was closed by the user.
	var/closed
	// Отображаемая подпись сопоставляется исходному ответу, используемому вызывающим кодом.
	var/list/button_values

/datum/tgui_alert/New(mob/user, message, title, list/buttons, timeout, autofocus)
	src.autofocus = autofocus
	src.buttons = list()
	button_values = list()
	var/list/repeat_labels = list()
	for(var/button in buttons)
		var/label = GLOB.tgui_prompt_labels[button] || button
		label = avoid_assoc_duplicate_keys(label, repeat_labels)
		while(!isnull(button_values[label]))
			label = avoid_assoc_duplicate_keys(label, repeat_labels)
		src.buttons += label
		button_values[label] = button
	src.message = message
	src.title = title
	if (timeout)
		src.timeout = timeout
		start_time = world.time
		QDEL_IN(src, timeout)

/datum/tgui_alert/Destroy(force, ...)
	SStgui.close_uis(src)
	buttons = null
	button_values = null
	. = ..()

/**
 * Waits for a user's response to the tgui_modal's prompt before returning. Returns early if
 * the window was closed by the user.
 */
/datum/tgui_alert/proc/wait()
	while (!choice && !closed && !QDELETED(src))
		stoplag(1)

/datum/tgui_alert/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AlertModal")
		if(!ui.open())
			qdel(ui)
			ui_close(user)

/datum/tgui_alert/ui_close(mob/user)
	. = ..()
	closed = TRUE

/datum/tgui_alert/ui_state(mob/user)
	return GLOB.always_state

/datum/tgui_alert/ui_static_data(mob/user)
	var/list/data = list()
	data["autofocus"] = autofocus
	data["buttons"] = buttons
	data["message"] = message
	data["large_buttons"] = user.client.prefs.tgui_large_buttons
	data["swapped_buttons"] = !user.client.prefs.tgui_swapped_buttons
	data["title"] = title
	return data

/datum/tgui_alert/ui_data(mob/user)
	var/list/data = list()
	if(timeout)
		data["timeout"] = CLAMP01((timeout - (world.time - start_time) - 1 SECONDS) / (timeout - 1 SECONDS))
	return data

/datum/tgui_alert/ui_act(action, list/params)
	. = ..()
	if (. || closed)
		return
	switch(action)
		if("choose")
			if (!istext(params["choice"]) || !(params["choice"] in buttons))
				return
			closed = TRUE
			set_choice(button_values[params["choice"]])
			SStgui.close_uis(src)
			return TRUE
		if("cancel")
			closed = TRUE
			SStgui.close_uis(src)
			return TRUE

/datum/tgui_alert/proc/set_choice(choice)
	src.choice = choice

/**
 * Creates an asynchronous TGUI alert window with an associated callback.
 *
 * This proc should be used to create alerts that invoke a callback with the user's chosen option.
 * Arguments:
 * * user - The user to show the alert to.
 * * message - The content of the alert, shown in the body of the TGUI window.
 * * title - The of the alert modal, shown on the top of the TGUI window.
 * * buttons - The options that can be chosen by the user, each string is assigned a button on the UI.
 * * callback - The callback to be invoked when a choice is made.
 * * timeout - The timeout of the alert, after which the modal will close and qdel itself. Disabled by default, can be set to seconds otherwise.
 */
/proc/tgui_alert_async(mob/user, message = "", title, list/buttons = list("Ok"), datum/callback/callback, timeout = 0, autofocus = TRUE)
	if (istext(buttons))
		stack_trace("tgui_alert() received text for buttons instead of list")
		return
	if(!islist(buttons) || !length(buttons))
		return null
	if (istext(user))
		stack_trace("tgui_alert() received text for user instead of list")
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
	var/datum/tgui_alert/async/alert = new(user, message, title, buttons, callback, timeout, autofocus)
	alert.ui_interact(user)

/**
 * # async tgui_modal
 *
 * An asynchronous version of tgui_modal to be used with callbacks instead of waiting on user responses.
 */
/datum/tgui_alert/async
	/// The callback to be invoked by the tgui_modal upon having a choice made.
	var/datum/callback/callback

/datum/tgui_alert/async/New(mob/user, message, title, list/buttons, callback, timeout, autofocus)
	..(user, message, title, buttons, timeout, autofocus)
	src.callback = callback

/datum/tgui_alert/async/Destroy(force, ...)
	QDEL_NULL(callback)
	. = ..()

/datum/tgui_alert/async/ui_close(mob/user)
	. = ..()
	qdel(src)

/datum/tgui_alert/async/set_choice(choice)
	. = ..()
	if(!isnull(src.choice))
		callback?.InvokeAsync(src.choice)

/datum/tgui_alert/async/wait()
	return
