/datum/brain_trauma/special/imaginary_friend
	name = "Imaginary Friend"
	desc = "Пациент может видеть и слышать воображаемого человека."
	scan_desc = "частичная шизофрения"
	gain_text = "<span class='notice'>Почему-то вы чувствуете себя в хорошей компании.</span>"
	lose_text = "<span class='warning'>Вы снова чувствуете одиночество.</span>"
	var/mob/camera/imaginary_friend/friend
	var/obj/effect/mob_spawn/imaginary_friend/friend_spawner	// спавнер для гостов, находится в друге
	var/friend_initialized = FALSE
	var/try_search_friend = TRUE

/datum/brain_trauma/special/imaginary_friend/on_gain()
	if(owner.stat == DEAD || !owner.client)
		return qdel(src)
	..()
	if(try_search_friend) 	// BLUEMOON ADD если ищем друга, то делаем спавнер
		make_friend_spawner()
	else
		make_friend()	// BLUEMOON ADD END если нет, то просто делаем друга

/datum/brain_trauma/special/imaginary_friend/on_life()
	if(get_dist(owner, friend) > 9)
		friend.recall()
	//if(!friend) // BLUEMOON ADD нет друга? найдём ещё одного
	//	qdel(src)
	//	return
	if((!friend || !friend.client) && friend_initialized)
		friend_initialized = FALSE
		addtimer(CALLBACK(src, PROC_REF(reroll_friend)), 1 MINUTES) // BLUEMOON ADD END

/datum/brain_trauma/special/imaginary_friend/on_death()
	..()
	if(resilience != TRAUMA_RESILIENCE_ABSOLUTE) // BLUEMOON ADD смерть не причина избавиться от ультимативной травмы
		qdel(src) //friend goes down with the ship

/datum/brain_trauma/special/imaginary_friend/on_lose()
	..()
	QDEL_NULL(friend_spawner) // спавнер держит ссылки на trauma/friend, чистим его первым, иначе они не соберутся
	QDEL_NULL(friend)

//If the friend goes afk, make a brand new friend. Plenty of fish in the sea of imagination.
/datum/brain_trauma/special/imaginary_friend/proc/reroll_friend()
	if(friend.client) //reconnected
		friend_initialized = TRUE
		return
	friend_initialized = FALSE
	QDEL_NULL(friend)
// BLUEMOON ADD вместо анонса создаём слот для гостов
	make_friend_spawner()

/datum/brain_trauma/special/imaginary_friend/proc/make_friend_spawner()
	if(!friend)
		make_friend()
	QDEL_NULL(friend_spawner) // не плодим спавнеры при рероле
	friend_spawner = new(friend, src)
// BLUEMOON ADD END

/datum/brain_trauma/special/imaginary_friend/proc/make_friend()
	friend = new(get_turf(owner), src)

/mob/camera/imaginary_friend
	name = "imaginary friend"
	real_name = "imaginary friend"
	move_on_shuttle = TRUE
	desc = "Замечательный, но ненастоящий друг."
	see_in_dark = 0
	lighting_alpha = LIGHTING_PLANE_ALPHA_VISIBLE
	sight = NONE
	mouse_opacity = MOUSE_OPACITY_OPAQUE
	see_invisible = SEE_INVISIBLE_LIVING
	invisibility = INVISIBILITY_MAXIMUM
	var/icon/human_image
	var/image/current_image
	var/hidden = FALSE
	var/move_delay = 0
	var/mob/living/carbon/owner
	var/datum/brain_trauma/special/imaginary_friend/trauma

	var/datum/action/innate/imaginary_join/join
	var/datum/action/innate/imaginary_hide/hide
	var/datum/action/innate/imaginary_outfit/outfit
	// Префы игрока, захватившего друга: по ним переодевается образ, голого манекена не хватает.
	var/datum/preferences/friend_prefs

/mob/camera/imaginary_friend/Login()
	..()
	greet()
	Show()

/mob/camera/imaginary_friend/proc/greet()
		to_chat(src, "<span class='notice'><b>Вы — воображаемый друг [owner]!</b></span>")
		to_chat(src, "<span class='notice'>Вы абсолютно преданы своему другу, что бы ни случилось.</span>")
		to_chat(src, "<span class='notice'>Вы не можете напрямую влиять на мир вокруг, но можете видеть то, чего не видит [owner].</span>")

/mob/camera/imaginary_friend/Initialize(mapload, _trauma)
	if(!_trauma)
		return INITIALIZE_HINT_QDEL
	. = ..()

	trauma = _trauma
	owner = trauma.owner

	INVOKE_ASYNC(src, PROC_REF(setup_friend))

	join = new
	join.Grant(src)
	hide = new
	hide.Grant(src)
	outfit = new
	outfit.Grant(src)

/mob/camera/imaginary_friend/proc/setup_friend(use_pref = FALSE) //BLUEMOON ADD сетапим друга с префом зашедшего игрока
	if(use_pref && client?.prefs)
		friend_prefs = client.prefs
		real_name = client.prefs.real_name
		name = real_name
		human_image = get_flat_human_icon(null, pick(SSjob.occupations), client.prefs)
		return
	//BLUEMOON ADD END

	var/gender = pick(MALE, FEMALE)
	real_name = random_unique_name(gender)
	name = real_name
	human_image = get_flat_human_icon(null, pick(SSjob.occupations))

/mob/camera/imaginary_friend/proc/Show()
	if(QDELETED(src) || !client) //nobody home
		return

	//Remove old image from owner and friend
	if(owner.client)
		owner.client.images.Remove(current_image)

	client.images.Remove(current_image)

	//Generate image from the static icon and the current dir
	current_image = image(human_image, src, , MOB_LAYER, dir=src.dir)
	current_image.override = TRUE
	current_image.name = name
	if(hidden)
		current_image.alpha = 150

	//Add new image to owner and friend
	if(!hidden && owner.client)
		owner.client.images |= current_image

	client.images |= current_image

/mob/camera/imaginary_friend/Destroy()
	// В client.images лежит current_image (image с loc=src), а не human_image (это /icon).
	// Удаление не той переменной оставляло image в client.images живого владельца,
	// и тот навсегда держал этого моба (утечка imaginary_friend).
	if(owner?.client)
		owner.client.images.Remove(current_image)
	if(client)
		client.images.Remove(current_image)
	current_image = null
	human_image = null
	trauma = null
	owner = null
	join = null
	hide = null
	outfit = null
	friend_prefs = null
	return ..()

/mob/camera/imaginary_friend/say(message, bubble_type, var/list/spans = list(), sanitize = TRUE, datum/language/language = null, ignore_spam = FALSE, forced = null)
	if (!message)
		return

	if (src.client)
		if(client.prefs.muted & MUTE_IC)
			to_chat(src, "Вы не можете отправлять IC-сообщения (мут).")
			return
		if (!(ignore_spam || forced) && src.client.handle_spam_prevention(message,MUTE_IC))
			return

	friend_talk(message)

/mob/camera/imaginary_friend/Hear(message, atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, list/spans, message_mode, atom/movable/source)
	if (client?.prefs.chat_on_map && (client.prefs.see_chat_non_mob || ismob(speaker)))
		create_chat_message(speaker, message_language, raw_message, spans, message_mode)
	to_chat(src, compose_message(speaker, message_language, raw_message, radio_freq, spans, message_mode, FALSE, source))

/mob/camera/imaginary_friend/proc/friend_talk(message)
	message = capitalize(trim(copytext_char(sanitize(message), 1, MAX_MESSAGE_LEN)))

	if(!message)
		return

	src.log_talk(message, LOG_SAY, tag="imaginary friend")

	var/rendered = "<span class='game say'><span class='name'>[name]</span> <span class='message'>[say_quote(message)]</span></span>"
	var/dead_rendered = "<span class='game say'><span class='name'>[name] (Imaginary friend of [owner])</span> <span class='message'>[say_quote(message)]</span></span>"

	to_chat(owner, owner?.apply_hearing_fx(rendered, src))
	to_chat(src, "[rendered]")

	// Рунчат над головой друга видят только владелец и сам друг, как обычную реплику.
	// Остальным игрокам друг невидим, поэтому реплику в общий эфир не отдаём.
	var/owner_sees_runechat = FALSE
	if(owner?.client && owner.client.prefs.chat_on_map && owner.stat != UNCONSCIOUS)
		owner_sees_runechat = TRUE
		owner.create_chat_message(src, /datum/language/common, message, list())
	if(client?.prefs.chat_on_map)
		create_chat_message(src, /datum/language/common, message, list())

	//speech bubble, когда рунчат выключен
	if(!owner_sees_runechat && owner.client)
		var/mutable_appearance/MA = mutable_appearance(SPEECH_BUBBLE_ICON, src, "default[say_test(message)]", FLY_LAYER)
		MA.appearance_flags = APPEARANCE_UI_IGNORE_ALPHA
		INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(flick_overlay), MA, list(owner.client), 30)

	for(var/mob/M in GLOB.dead_mob_list)
		if(!M.client || !isobserver(M))
			continue
		if(get_dist(M, owner) > 7 || M.z != owner.z)
			if(!(M.client.prefs.chat_toggles & CHAT_GHOSTEARS)) //they're talking normally and we have hearing at any range off
				continue
		to_chat(M, "[FOLLOW_LINK(M, owner)] [dead_rendered]")

/mob/camera/imaginary_friend/emote(act, m_type = 1, message = null, intentional = FALSE, forced = FALSE)
	// Камера-мобам эмоуты запрещены в /mob/camera/emote, а штатная доставка показала бы
	// эмоут всем вокруг или «кого-то» владельцу. Друг существует только для владельца,
	// поэтому эмоутим приватно - ему, себе и гостам рядом, как речь в friend_talk().
	if(!act)
		return FALSE
	act = lowertext(act)
	var/datum/emote/emote_datum
	var/msg
	if(act == "me")
		if(!message)
			return FALSE
		msg = trim(copytext_char(sanitize(message), 1, MAX_MESSAGE_LEN))
		var/list/me_emotes = GLOB.emote_list["me"]
		if(LAZYLEN(me_emotes))
			emote_datum = me_emotes[1]
	else
		var/param = message
		var/custom_param = findchar(act, " ")
		if(custom_param)
			param = copytext(act, custom_param + length(act[custom_param]))
			act = copytext(act, 1, custom_param)
		if(param)
			param = trim(copytext_char(sanitize(param), 1, MAX_MESSAGE_LEN))
		var/list/key_emotes = GLOB.emote_list[act]
		if(key_emotes)
			for(var/datum/emote/candidate as anything in key_emotes)
				// Большинство эмоутов разрешено только живым типам, а друг - /mob/camera,
				// поэтому проверяем не тип моба, а наличие текстового описания.
				if(candidate.message || candidate.message_simple || candidate.message_param)
					emote_datum = candidate
					break
		if(!emote_datum)
			to_chat(src, span_notice("Эмоут '[act]' недоступен. Скажите *help для списка."))
			return FALSE
		if(param && emote_datum.message_param)
			msg = replacetext(emote_datum.message_param, "%t", param)
		else
			msg = emote_datum.message || emote_datum.message_simple
		if(msg)
			msg = emote_datum.replace_pronoun(src, msg)
	if(!msg || !length_char(msg))
		return FALSE
	friend_emote(msg)
	SEND_SIGNAL(src, COMSIG_MOB_EMOTE, emote_datum, act, m_type, message, intentional, null)
	return TRUE

/mob/camera/imaginary_friend/proc/friend_emote(msg)
	log_message(msg, LOG_EMOTE)
	var/rendered = "<span class='emote'><b>[name]</b> [msg]</span>"
	var/dead_rendered = "<span class='emote'><b>[name] (Imaginary friend of [owner])</b> [msg]</span>"

	if(owner && owner.stat != UNCONSCIOUS)
		to_chat(owner, owner.apply_hearing_fx(rendered, src))
		if(owner.client?.prefs.chat_on_map)
			owner.create_chat_message(src, null, msg, list("emote", "italics"))
	to_chat(src, rendered)
	if(client?.prefs.chat_on_map)
		create_chat_message(src, null, msg, list("emote", "italics"))

	for(var/mob/M in GLOB.dead_mob_list)
		if(!M.client || !isobserver(M))
			continue
		var/chat_toggles = M.client.prefs ? M.client.prefs.chat_toggles : TOGGLES_DEFAULT_CHAT
		if((get_dist(M, owner) > 7 || M.z != owner.z) && !(chat_toggles & CHAT_GHOSTSIGHT))
			continue
		to_chat(M, "[FOLLOW_LINK(M, owner)] [dead_rendered]")

/mob/camera/imaginary_friend/proc/get_outfit_choices()
	var/list/choices = list()
	choices["Базовая внешность (без одежды)"] = list("none", null)
	for(var/datum/job/job as anything in SSjob.occupations)
		if(job.outfit)
			choices["Форма: [job.title]"] = list("job", job)
	choices["Серый комбинезон"] = list("outfit", /datum/outfit/imaginary_friend/grey)
	choices["Чёрный комбинезон"] = list("outfit", /datum/outfit/imaginary_friend/black)
	choices["Строгий костюм"] = list("outfit", /datum/outfit/imaginary_friend/formal)
	choices["Вечернее платье"] = list("outfit", /datum/outfit/imaginary_friend/dress)
	return choices

/mob/camera/imaginary_friend/proc/apply_outfit(kind, ref)
	// get_flat_human_icon уступается тик на манекене, поэтому переодевание зовётся асинхронно из экшена.
	if(QDELETED(src) || istype(src, /mob/camera/imaginary_friend/trapped))
		return
	var/icon/new_image
	switch(kind)
		if("job")
			new_image = get_flat_human_icon(null, ref, friend_prefs)
		if("outfit")
			new_image = get_flat_human_icon(null, null, friend_prefs, null, GLOB.cardinals, ref)
		else
			new_image = get_flat_human_icon(null, null, friend_prefs)
	if(QDELETED(src) || !new_image)
		return
	human_image = new_image
	Show()

/mob/camera/imaginary_friend/Move(NewLoc, Dir = 0)
	if(world.time < move_delay)
		return FALSE
	if(get_dist(src, owner) > 9)
		recall()
		move_delay = world.time + 10
		return FALSE
	forceMove(NewLoc)
	move_delay = world.time + 1

/mob/camera/imaginary_friend/forceMove(atom/destination)
	dir = get_dir(get_turf(src), destination)
	//голое loc= не звало Moved(): ячейка спатиал-грида слуха оставалась на месте
	//спавна, и друг перманентно глох - база /mob/camera двигает через Moved
	..()
	Show()

/mob/camera/imaginary_friend/proc/recall()
	//на турф владельца, не в contents: внутри владельца без Entered-пропагации
	//грид не узнаёт, что владелец носит слушателя, и друг снова глохнет
	var/turf/owner_turf = get_turf(owner)
	if(!owner_turf || loc == owner_turf)
		return FALSE
	forceMove(owner_turf)

/datum/action/innate/imaginary_join
	name = "Join"
	desc = "Присоединиться к хозяину, следуя за ним из его разума."
	icon_icon = 'icons/mob/actions/actions_minor_antag.dmi'
	background_icon_state = "bg_revenant"
	button_icon_state = "join"

/datum/action/innate/imaginary_join/Activate()
	var/mob/camera/imaginary_friend/I = owner
	I.recall()

/datum/action/innate/imaginary_hide
	name = "Hide"
	desc = "Скрыться от глаз хозяина."
	icon_icon = 'icons/mob/actions/actions_minor_antag.dmi'
	background_icon_state = "bg_revenant"
	button_icon_state = "hide"

/datum/action/innate/imaginary_hide/proc/update_status()
	var/mob/camera/imaginary_friend/I = owner
	if(I.hidden)
		name = "Show"
		desc = "Стать видимым для хозяина."
		button_icon_state = "unhide"
	else
		name = "Hide"
		desc = "Скрыться от глаз хозяина."
		button_icon_state = "hide"
	UpdateButtons()

/datum/action/innate/imaginary_hide/Activate()
	var/mob/camera/imaginary_friend/I = owner
	I.hidden = !I.hidden
	I.Show()
	update_status()

/datum/action/innate/imaginary_outfit
	name = "Outfit"
	desc = "Выбрать одежду воображаемого образа."
	icon_icon = 'icons/mob/actions/actions_minor_antag.dmi'
	background_icon_state = "bg_revenant"
	button_icon_state = "vest_mode"

/datum/action/innate/imaginary_outfit/Activate()
	var/mob/camera/imaginary_friend/I = owner
	if(QDELETED(I) || istype(I, /mob/camera/imaginary_friend/trapped))
		return
	var/list/choices = I.get_outfit_choices()
	var/list/labels = list()
	for(var/label in choices)
		labels += label
	var/choice = tgui_input_list(I, "Как одеться?", "Одежда друга", labels)
	if(!choice || QDELETED(I))
		return
	var/list/value = choices[choice]
	INVOKE_ASYNC(I, TYPE_PROC_REF(/mob/camera/imaginary_friend, apply_outfit), value[1], value[2])

//down here is the trapped mind
//like imaginary friend but a lot less imagination and more like mind prison//

/datum/brain_trauma/special/imaginary_friend/trapped_owner
	name = "Trapped Victim"
	desc = "Пациент, по-видимому, является целью невидимой сущности."
	gain_text = ""
	lose_text = ""
	random_gain = FALSE
	try_search_friend = FALSE

/datum/brain_trauma/special/imaginary_friend/trapped_owner/make_friend()
	friend = new /mob/camera/imaginary_friend/trapped(get_turf(owner), src)

/datum/brain_trauma/special/imaginary_friend/trapped_owner/reroll_friend() //no rerolling- it's just the last owner's hell
	if(friend.client) //reconnected
		return
	friend_initialized = FALSE
	QDEL_NULL(friend)
	qdel(src)

/mob/camera/imaginary_friend/trapped
	name = "figment of imagination?"
	real_name = "figment of imagination?"
	desc = "Прежний носитель этого тела."

/mob/camera/imaginary_friend/trapped/greet()
	to_chat(src, "<span class='notice'><b>Вам удалось удержаться как осколку воображения нового носителя!</b></span>")
	to_chat(src, "<span class='notice'>Для вас всё потеряно, но вы хотя бы можете взаимодействовать со своим носителем. Вы не обязаны быть ему преданы.</span>")
	to_chat(src, "<span class='notice'>Вы не можете напрямую влиять на мир вокруг, но можете видеть то, чего не видит носитель.</span>")

/mob/camera/imaginary_friend/trapped/setup_friend()
	real_name = "[owner.real_name]?"
	name = real_name
	human_image = icon('icons/mob/lavaland/lavaland_monsters.dmi', icon_state = "curseblob")

// Образы друга сверх форменных профессий, выбираются экшеном imaginary_outfit.
/datum/outfit/imaginary_friend/grey
	name = "Серый комбинезон друга"
	uniform = /obj/item/clothing/under/color/grey
	shoes = /obj/item/clothing/shoes/sneakers/black

/datum/outfit/imaginary_friend/black
	name = "Чёрный комбинезон друга"
	uniform = /obj/item/clothing/under/color/black
	shoes = /obj/item/clothing/shoes/sneakers/black

/datum/outfit/imaginary_friend/formal
	name = "Строгий костюм друга"
	uniform = /obj/item/clothing/under/suit/black_really
	shoes = /obj/item/clothing/shoes/laceup

/datum/outfit/imaginary_friend/dress
	name = "Вечернее платье друга"
	uniform = /obj/item/clothing/under/dress/party
	shoes = /obj/item/clothing/shoes/sneakers/black
