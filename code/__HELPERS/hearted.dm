#define HEART_MESSAGE_MAX_LENGTH 256

/// Whether a client currently has an active OOC heart badge.
/proc/client_has_active_heart(client/C)
	return C?.prefs && C.prefs.hearted_until > world.realtime

/// Syncs the hearted flag from hearted_until after loading preferences.
/proc/sync_hearted_pref(datum/preferences/P)
	if(!P)
		return
	if(P.hearted_until > world.realtime)
		P.hearted = TRUE
	else
		P.hearted = FALSE
		P.hearted_until = 0

// Иконки, доступные донатерам в профиле OOC.
GLOBAL_LIST_INIT(ooc_profile_icons, list(
	"plushie_nuke" = "Ядерная игрушка",
	"nucleardisk" = "Ядерный диск",
	"cat" = "Космический кот",
	"plushie_bee" = "Плюшевая пчела",
	"plushie_slime" = "Слайм",
	"teddy" = "Мишка",
	"ninja_plushie_blue" = "Синий ниндзя",
	"carpplush" = "Космический карп",
	"narplush" = "Нарси",
	"plushie_snake" = "Змея",
	"plushie_lizard" = "Ящерица",
	"plushie_sus" = "Подозрительный товарищ",
	"plushie_minisus" = "Маленький подозрительный товарищ",
	"plushie_awwman" = "Милый человек",
	"plushie_awake" = "Бодрый товарищ",
	"securityk9" = "Служебная собака",
	"drake" = "Дракон",
	"kobold" = "Кобольд",
	"plushie_lamp" = "Лампа",
	"medihound" = "Медицинский пёс",
	"scrubpuppy" = "Щенок-уборщик",
	"mr_buckety" = "Мистер Ведёрко",
	"dr_scanny" = "Доктор Сканни",
	"fermis" = "Ферми",
	"moff" = "Моль",
	"plushie_spacelizard" = "Космическая ящерица",
	"malfai" = "Малф-ИИ",
	"corgi" = "Корги",
	"girlycorgi" = "Милый корги",
	"fox" = "Лис",
	"deer" = "Олень",
	"xeno" = "Ксеноморф",
	"gondola" = "Гондола",
	"crab" = "Краб",
	"pupdozer" = "Щенок-бульдозер",
	"bird" = "Птица",
	"sergal" = "Сергал",
	"plushie_abductor" = "Абдуктор",
	"wrench" = "Гаечный ключ",
	"crowbar" = "Лом",
	"welder" = "Сварочный аппарат",
	"drill_screw" = "Дрель",
	"jaws_cutter" = "Гидравлические ножницы",
	"saw" = "Пила",
	"adv_multitool" = "Продвинутый мультитул",
	"adv_wrench" = "Продвинутый гаечный ключ",
	"adv_welder" = "Продвинутый сварочный аппарат",
	"analyzer" = "Анализатор схем",
	"debugger" = "Отладчик схем",
	"circuit_printer" = "Принтер схем",
	"upgrade_disk" = "Диск улучшения",
	"gavelhammer" = "Судейский молоток",
	"toyhammer" = "Игрушечный молоток",
	"camera" = "Фотоаппарат",
	"binoculars" = "Бинокль",
	"umbrella_closed" = "Зонт",
	"skateboard" = "Скейтборд",
	"punching_glove" = "Боксёрская перчатка",
	"blueprints" = "Чертежи",
	"donkpocket" = "Донк-покет",
	"waffles" = "Вафли",
	"chocolatebar" = "Шоколадка",
	"fortune_cookie" = "Печенье с предсказанием",
	"hotdog" = "Хот-дог",
	"taco" = "Тако",
	"flux" = "Энергетический поток",
	"pride" = "Радужный символ",
	"rosary" = "Чётки",
	"paint_red" = "Красная краска",
	"latexballon" = "Воздушный шарик",
	"banner" = "Знамя",
))

// Эффекты имени открываются по уровням подписки.
GLOBAL_LIST_INIT(ooc_profile_effects, list(
	"none" = "Без эффекта",
	"metallic" = "Металлик",
	"glowing" = "Сияние",
	"rainbow" = "Радуга",
	"neon" = "Неон",
	"pulse" = "Пульсация",
))

/// Formats a player's OOC display name, including heart and BYOND member badges.
/proc/get_ooc_keyname(client/C)
	if(!C)
		return "Unknown"
	var/keyname = html_encode(C.key)
	var/datum/asset/spritesheet_batched/chat/sheet = get_asset_datum(/datum/asset/spritesheet_batched/chat)
	var/heart_suffix = ""
	if(client_has_active_heart(C))
		var/heart_tag = sheet?.icon_tag("emoji-heart")
		if(heart_tag)
			heart_suffix = " [heart_tag]"
	var/show_public_profile = C.prefs?.toggles & MEMBER_PUBLIC
	if(show_public_profile && IS_CKEY_DONATOR_GROUP(C.key, DONATOR_GROUP_TIER_1))
		var/profile_icon = sanitize_inlist(C.prefs.ooc_icon, GLOB.ooc_profile_icons, OOC_PROFILE_DEFAULT_ICON)
		var/profile_name = html_encode(C.key)
		var/profile_icon_tag = sheet?.icon_tag("ooc-profile-[profile_icon]") || ""
		var/profile_effect = sanitize_inlist(C.prefs.ooc_effect, GLOB.ooc_profile_effects, "none")
		if(!ooc_profile_effect_is_unlocked(C, profile_effect))
			profile_effect = "none"
		var/profile_color = C.prefs.ooccolor && (C.prefs.custom_colors & CUSTOM_OOC) ? C.prefs.ooccolor : GLOB.normal_ooc_colour
		var/profile_class = "ooc-profile-name"
		if(profile_effect != "none")
			profile_class = "[profile_class] ooc-profile-name--[profile_effect]"
		var/profile_badge = profile_icon_tag ? "<span class='ooc-profile-badge'>[profile_icon_tag]</span>" : ""
		var/profile_markup = "[profile_badge]<span class='[profile_class]' style='--ooc-profile-color: [profile_color]'>[profile_name]</span>[heart_suffix]"
		return "<font color='[profile_color]'>[profile_markup]</font>"
	keyname = "[keyname][heart_suffix]"
	if(C.prefs?.unlock_content && show_public_profile)
		keyname = "<font color='[C.prefs.ooccolor && (C.prefs.custom_colors & CUSTOM_OOC) ? C.prefs.ooccolor : GLOB.normal_ooc_colour]'>[sheet?.icon_tag("member-ooc")][keyname]</font>"
	return keyname

// Проверяет доступ к визуальному эффекту независимо от данных, пришедших из UI или сейва.
/proc/ooc_profile_effect_is_unlocked(client/C, effect_id)
	if(effect_id == "none")
		return TRUE
	return IS_CKEY_DONATOR_GROUP(C.key, DONATOR_GROUP_TIER_2)

// Ограничивает длину ника после удаления служебных и HTML-разделителей, не обрезая UTF-8 по байтам.
/proc/sanitize_ooc_profile_nickname(nickname)
	if(!istext(nickname))
		return ""
	nickname = strip_control_chars(nickname)
	nickname = sanitize_simple(nickname, list("\n" = " ", "\t" = " ", ascii2text(13) = " "))
	var/static/regex/html_delimiters = regex(@"[<>]", "g")
	nickname = html_delimiters.Replace(nickname, "")
	return copytext_char(trimtext(nickname), 1, OOC_PROFILE_NICKNAME_MAX_LENGTH + 1)

/// ckey() drops every non-ASCII letter, so Cyrillic names need their own key.
/proc/heart_name_key(text)
	var/static/regex/separators = regex(@"[\s.,!?:;'()\[\]\-_]", "g")
	return lowertext(separators.Replace(text, ""))

/// Returns mobs whose real_name / mind name matches words in text (same rules as adminhelp keyword scan, without HTML).
/proc/heart_nominee_lookup(text)
	var/list/adminhelp_ignored_words = list("unknown", "the", "a", "an", "of", "monkey", "alien", "as", "i")
	var/list/msglist = splittext(text, " ")
	var/list/surnames = list()
	var/list/forenames = list()
	var/list/ckeys = list()
	for(var/mob/M in GLOB.mob_list)
		var/list/indexing = list(M.real_name, M.name)
		if(M.mind)
			indexing += M.mind.name
		for(var/string in indexing)
			var/list/L = splittext(string, " ")
			var/surname_found = 0
			for(var/i = L.len, i >= 1, i--)
				var/word = heart_name_key(L[i])
				if(word)
					surnames[word] = M
					surname_found = i
					break
			for(var/i = 1, i < surname_found, i++)
				var/word = heart_name_key(L[i])
				if(word)
					forenames[word] = M
		if(M.ckey)
			ckeys[M.ckey] = M
	var/ai_found = 0
	var/list/mobs_found = list()
	for(var/original_word in msglist)
		var/word = heart_name_key(original_word)
		if(!word || (word in adminhelp_ignored_words))
			continue
		if(word == "ai")
			ai_found = 1
			continue
		var/mob/found = ckeys[ckey(original_word)]
		if(!found)
			found = surnames[word]
		if(!found)
			found = forenames[word]
		if(!found)
			continue
		if(found in mobs_found)
			continue
		mobs_found += found
		if(!ai_found && isAI(found))
			ai_found = 1
	return mobs_found

/// Called when the shuttle starts launching back to centcom, polls a few random players who joined the round for commendations
/datum/controller/subsystem/ticker/proc/poll_hearts()
	if(!CONFIG_GET(number/commendation_percent_poll))
		return

	var/number_to_ask = round(LAZYLEN(GLOB.joined_player_list) * CONFIG_GET(number/commendation_percent_poll)) + rand(0, 1)
	var/list/eligible = list()
	for(var/player_ckey in GLOB.joined_player_list)
		var/mob/check_mob = get_mob_by_ckey(player_ckey)
		if(!check_mob?.mind || !check_mob.client)
			continue
		eligible += check_mob
	if(!length(eligible) || number_to_ask <= 0)
		message_admins("Not enough eligible players to poll for commendations.")
		return
	shuffle_inplace(eligible)
	number_to_ask = min(number_to_ask, length(eligible))
	message_admins("Polling [number_to_ask] players for commendations.")
	for(var/i in 1 to number_to_ask)
		var/mob/check_mob = eligible[i]
		INVOKE_ASYNC(check_mob, TYPE_PROC_REF(/mob, query_heart), 1)

/// Once the round is actually over, cycle through the commendations in the hearts list and give them the hearted status
/datum/controller/subsystem/ticker/proc/handle_hearts()
	if(!LAZYLEN(hearts))
		return
	var/list/commended = list()
	for(var/hearted_ckey in hearts)
		var/mob/hearted_mob = get_mob_by_ckey(hearted_ckey)
		if(!hearted_mob?.client)
			continue
		hearted_mob.client.adjust_heart(heart_messages = hearts[hearted_ckey])
		commended += hearted_ckey
	if(length(commended))
		message_admins("The following players were commended this round: [commended.Join(", ")]")
	LAZYCLEARLIST(hearts)

///Gives someone hearted status for OOC, from behavior commendations
/client/proc/adjust_heart(duration = 24 HOURS, list/heart_messages)
	var/new_duration = world.realtime + duration
	if(prefs.hearted_until <= new_duration)
		prefs.hearted_until = new_duration
		prefs.hearted = TRUE
		sync_hearted_pref(prefs)
		prefs.save_pref_var("hearted_until")
	if(QDELETED(src))
		return
	var/notification = "Вас поблагодарили за прошлый раунд!"
	to_chat(src, span_nicegreen(notification))
	for(var/heart_message in heart_messages)
		to_chat(src, span_nicegreen("Послание: «[html_encode(heart_message)]»"))
	// Полные тексты остаются в чате: размер окна не зависит от числа и длины посланий.
	if(length(heart_messages))
		notification += "\n\nПосланий: [length(heart_messages)]. Прочитать их можно в чате."
	// Зовётся из declare_completion: алерт не должен ждать ответа игрока.
	tgui_alert_async(src, notification, "<3!", list("Лан"))

/// Ask someone if they'd like to award a commendation for the round, 3 tries to get the name they want before we give up
/mob/proc/query_heart(attempt=1)
	if(!client || attempt > 3)
		return
	if(attempt == 1 && tgui_alert(src, "Понравился ли тебе кто-то в этом раунде?", "<3?", list("Да", "Нет"), timeout = 30 SECONDS) != "Да")
		return

	var/heart_nominee
	switch(attempt)
		if(1)
			heart_nominee = tgui_input_text(src, "Как его зовут? Можешь ввести имя или фамилию. (оставь пустым для отмены)", "<3?")
		if(2)
			heart_nominee = tgui_input_text(src, "Погоди, как там зовут? Можешь ввести имя или фамилию. (оставь пустым для отмены)", "<3?")
		if(3)
			heart_nominee = tgui_input_text(src, "Давай попробуем ещё, как зовут душку? Можешь ввести имя или фамилию. (оставь пустым для отмены)", "<3?")

	if(isnull(heart_nominee) || heart_nominee == "")
		return

	heart_nominee = lowertext(heart_nominee)
	var/list/name_checks = heart_nominee_lookup(heart_nominee)
	if(!length(name_checks))
		query_heart(attempt + 1)
		return
	name_checks = shuffle(name_checks)

	for(var/i in name_checks)
		var/mob/heart_contender = i
		if(QDELETED(heart_contender) || !heart_contender.client || heart_contender == src)
			continue

		switch(tgui_alert(src, "Это нужный господин/госпожа: [heart_contender.real_name]?", "<3?", list("Да!", "Не", "Отмена"), timeout = 15 SECONDS))
			if("Да!")
				if(QDELETED(src) || !client || QDELETED(heart_contender) || !heart_contender.client)
					return
				var/client/sender_client = client
				var/recipient_ckey = heart_contender.client.ckey
				var/heart_message
				if(!(client.prefs.muted & MUTE_OOC) && !jobban_isbanned(src, "OOC"))
					heart_message = tgui_input_text(src, "Хочешь оставить короткое анонимное послание? До [HEART_MESSAGE_MAX_LENGTH] символов. Пустое поле или отмена — отправить сердечко без послания.", "Послание к сердечку", max_length = HEART_MESSAGE_MAX_LENGTH)
				if(QDELETED(src) || !client || client != sender_client)
					return
				// За время ввода получатель мог сменить тело или выйти из игры.
				heart_contender = get_mob_by_ckey(recipient_ckey)
				if(QDELETED(heart_contender) || !heart_contender.client)
					to_chat(src, span_warning("Получатель вышел из игры. Сердечко не отправлено."))
					return
				heart_contender.receive_heart(src, heart_message = heart_message)
				return
			if("Не")
				continue
			if("Отмена")
				return

	query_heart(attempt + 1)

/*
* Once we've confirmed who we're commending, either set their status now or log it for the end of the round
*
* This used to be reversed, being named nominate_heart and being called on the mob sending the commendation and the first argument being
* the heart_recepient, but that was confusing and unintuitive, so now src is the person being commended and the sender is now the first argument.
*
* Arguments:
* * heart_sender: The reference to the mob who sent the commendation, just for the purposes of logging
* * duration: How long from the moment it's applied the heart will last
* * instant: If TRUE (or if the round is already over), we'll give them the heart status now, if FALSE, we wait until the end of the round (which is the standard behavior)
*/
/mob/proc/receive_heart(mob/heart_sender, duration = 24 HOURS, instant = FALSE, heart_message)
	if(!client)
		return
	// Проверяем санкции повторно после ввода и при прямых вызовах этого прока.
	if(istext(heart_message) && length(heart_message))
		if(QDELETED(heart_sender) || !heart_sender.client || (heart_sender.client.prefs.muted & MUTE_OOC) || jobban_isbanned(heart_sender, "OOC"))
			heart_message = ""
	if(istext(heart_message))
		heart_message = strip_control_chars(copytext_char(heart_message, 1, HEART_MESSAGE_MAX_LENGTH + 1))
		heart_message = trimtext(sanitize_simple(heart_message, list("\n" = " ", "\t" = " ", ascii2text(13) = " ")))
	else
		heart_message = ""
	to_chat(heart_sender, span_nicegreen("Отправлено!"))
	var/log_message = "[key_name(heart_sender)] commended [key_name(src)] [instant ? "(instant)" : ""][length(heart_message) ? " Послание: [html_encode(heart_message)]" : ""]"
	message_admins(log_message)
	log_admin(log_message)
	if(instant || SSticker.current_state == GAME_STATE_FINISHED)
		client.adjust_heart(duration, length(heart_message) ? list(heart_message) : null)
	else
		var/recipient_ckey = client.ckey
		if(!recipient_ckey)
			return
		// Очередь хранит ckey и тексты, не удерживая ссылки на игроков.
		LAZYINITLIST(SSticker.hearts)
		if(!(recipient_ckey in SSticker.hearts))
			SSticker.hearts[recipient_ckey] = list()
		if(length(heart_message))
			var/list/pending_messages = SSticker.hearts[recipient_ckey]
			pending_messages += heart_message

#undef HEART_MESSAGE_MAX_LENGTH
