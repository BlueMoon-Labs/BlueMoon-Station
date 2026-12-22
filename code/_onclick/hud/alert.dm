//A system to manage and display alerts on screen without needing you to do it yourself

//PUBLIC -  call these wherever you want

/* Proc to create or update an alert. Returns the alert if the alert is new or updated, 0 if it was thrown already
 category is a text string. Each mob may only have one alert per category; the previous one will be replaced
 path is a type path of the actual alert type to throw
 severity is an optional number that will be placed at the end of the icon_state for this alert
 For example, high pressure's icon_state is "highpressure" and can be serverity 1 or 2 to get "highpressure1" or "highpressure2"
 new_master is optional and sets the alert's icon state to "template" in the ui_style icons with the master as an overlay.
 Clicks are forwarded to master
 Override makes it so the alert is not replaced until cleared by a clear_alert with clear_override, and it's used for hallucinations.
 place_first ставит новое предупреждение в первый слот; обновление сохраняет существующий порядок.
 */
/mob/proc/throw_alert(category, type, severity, atom/new_master, override = FALSE, duration_ds, no_anim = FALSE, place_first = FALSE)

	if(!category || QDELETED(src))
		return

	var/atom/movable/screen/alert/thealert
	if(alerts[category])
		thealert = alerts[category]
		if(thealert.override_alerts)
			return thealert
		if(new_master)
			var/atom/existing_master = thealert.master_ref?.resolve()
			if(existing_master != new_master) // null (stale/qdel'd) тоже считается сменой master
				WARNING("[src] threw alert [category] with new_master [new_master] while already having that alert with master [existing_master]")
				clear_alert(category)
				return .()
		if(thealert.type != type)
			clear_alert(category)
			return .()
		else if(!severity || severity == thealert.severity)
			if(thealert.timeout)
				clear_alert(category)
				return .()
			else //no need to update
				return thealert
	else
		thealert = new type()
		thealert.override_alerts = override
		if(override)
			thealert.timeout = null
	if(isnum(duration_ds) && duration_ds > 0)
		thealert.timeout = duration_ds
	thealert.owner = src

	if(new_master)
		var/old_layer = new_master.layer
		var/old_plane = new_master.plane
		new_master.layer = FLOAT_LAYER
		new_master.plane = FLOAT_PLANE
		thealert.add_overlay(new_master)
		new_master.layer = old_layer
		new_master.plane = old_plane
		thealert.icon_state = "template" // We'll set the icon to the client's ui pref in reorganize_alerts()
		thealert.master_ref = WEAKREF(new_master) // weakref — не держим прямой ref, чтобы не блокировать GC
		if(!thealert.name)
			thealert.name = capitalize(new_master.name)
	else
		thealert.icon_state = "[initial(thealert.icon_state)][severity]"
		thealert.severity = severity

	if(place_first && !(category in alerts))
		alerts.Insert(1, category)
	alerts[category] = thealert
	if(client && hud_used)
		hud_used.reorganize_alerts()
	if(no_anim)
		thealert.transform = matrix()
	else
		thealert.transform = matrix(32, 6, MATRIX_TRANSLATE)
		animate(thealert, transform = matrix(), time = 2.5, easing = BACK_EASING)

	if(thealert.timeout)
		if(thealert.timeout_id)
			deltimer(thealert.timeout_id)
		thealert.timeout_id = addtimer(CALLBACK(src, PROC_REF(alert_timeout), thealert, category), thealert.timeout, TIMER_STOPPABLE)
		thealert.timeout = world.time + thealert.timeout - world.tick_lag
	return thealert

/mob/proc/alert_timeout(atom/movable/screen/alert/alert, category)
	if(!alert || QDELETED(alert))
		return
	if(alert.timeout && alerts[category] == alert && world.time >= alert.timeout)
		clear_alert(category)

// Proc to clear an existing alert.
/mob/proc/clear_alert(category, clear_override = FALSE)
	var/atom/movable/screen/alert/alert = alerts[category]
	if(!alert)
		return FALSE
	if(alert.override_alerts && !clear_override)
		return FALSE

	alerts -= category
	if(client && hud_used)
		hud_used.reorganize_alerts()
	alert.detach_from_owner()
	qdel(alert)
	return TRUE

/mob/proc/update_pull_alert()
	if(pulling)
		throw_alert("stop_pulling", /atom/movable/screen/alert/stop_pulling)
	else
		clear_alert("stop_pulling")

/atom/movable/screen/alert
	icon = 'icons/mob/screen_alert.dmi'
	icon_state = "default"
	name = "Alert"
	desc = "Кажется, с этим оповещением что-то не так. Пожалуйста, сообщите об ошибке."
	mouse_opacity = MOUSE_OPACITY_ICON
	/// do we glow to represent we do stuff when clicked
	var/clickable_glow = FALSE
	var/timeout = 0 //If set to a number, this alert will clear itself after that many deciseconds
	var/timeout_id // Timer ID for cancellation on early destroy — prevents strong ref from blocking GC
	var/severity = 0
	var/alerttooltipstyle = ""
	var/override_alerts = FALSE //If it is overriding other alerts of the same type
	var/mob/owner //Alert owner
	/// Встаёт после остальных предупреждений и не вытесняет их из пяти слотов.
	var/low_priority = FALSE

	/// Boolean. If TRUE, the Click() proc will attempt to Click() on the master first if there is a master.
	var/click_master = TRUE
	var/datum/weakref/master_ref = null
	/// If set, this overlay will be added on top of the alert icon (typically used with icon_state = "template").
	var/overlay_state
	/// The file to fetch the overlay from
	var/overlay_icon = 'icons/mob/screen_alert.dmi'

/atom/movable/screen/alert/proc/detach_from_owner(remove_from_alerts = FALSE)
	var/mob/alert_owner = owner
	if(alert_owner)
		if(remove_from_alerts && alert_owner.alerts)
			var/found_category
			for(var/category in alert_owner.alerts)
				if(alert_owner.alerts[category] == src)
					found_category = category
					break
			if(found_category)
				alert_owner.alerts -= found_category
		if(alert_owner.client)
			alert_owner.client.screen -= src
		for(var/mob/dead/observer/observe as anything in alert_owner.observers)
			if(observe.client)
				observe.client.screen -= src
	master_ref = null
	screen_loc = null
	owner = null

/atom/movable/screen/alert/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	if(clickable_glow)
		add_filter("clickglow", 2, outline_filter(color = COLOR_GOLD, size = 1))
		mouse_over_pointer = MOUSE_HAND_POINTER
	if(overlay_state)
		update_appearance(UPDATE_OVERLAYS)

/atom/movable/screen/alert/update_overlays()
	. = ..()
	if(overlay_state)
		. += mutable_appearance(overlay_icon, overlay_state)

/atom/movable/screen/alert/MouseEntered(location,control,params)
	if(!QDELETED(src))
		openToolTip(usr,src,params,title = name,content = desc,theme = alerttooltipstyle)


/atom/movable/screen/alert/MouseExited()
	closeToolTip(usr)


//Gas alerts
/atom/movable/screen/alert/not_enough_oxy
	name = "Choking (No O2)"
	desc = "Вам не хватает кислорода. Найдите пригодный для дыхания воздух, пока не потеряли сознание! В коробке в вашем рюкзаке есть кислородный баллон и дыхательная маска."
	icon_state = "not_enough_oxy"

/atom/movable/screen/alert/too_much_oxy
	name = "Choking (O2)"
	desc = "Вы вдыхаете воздух с избытком кислорода! Найдите пригодный для дыхания воздух, пока не потеряли сознание!"
	icon_state = "too_much_oxy"

/atom/movable/screen/alert/not_enough_nitro
	name = "Choking (No N2)"
	desc = "Вам не хватает азота. Найдите пригодный для дыхания воздух, пока не потеряли сознание!"
	icon_state = "not_enough_nitro"

/atom/movable/screen/alert/too_much_nitro
	name = "Choking (N2)"
	desc = "Вы вдыхаете воздух с избытком азота! Найдите пригодный для дыхания воздух, пока не потеряли сознание!"
	icon_state = "too_much_nitro"

/atom/movable/screen/alert/not_enough_co2
	name = "Choking (No CO2)"
	desc = "Вам не хватает углекислого газа. Найдите пригодный для дыхания воздух, пока не потеряли сознание!"
	icon_state = "not_enough_co2"

/atom/movable/screen/alert/too_much_co2
	name = "Choking (CO2)"
	desc = "Вы вдыхаете воздух с избытком углекислого газа! Найдите пригодный для дыхания воздух, пока не потеряли сознание!"
	icon_state = "too_much_co2"

/atom/movable/screen/alert/not_enough_tox
	name = "Choking (No Plasma)"
	desc = "Вам не хватает плазмы. Найдите пригодный для дыхания воздух, пока не потеряли сознание!"
	icon_state = "not_enough_tox"

/atom/movable/screen/alert/too_much_tox
	name = "Choking (Plasma)"
	desc = "В воздухе содержится легковоспламеняющаяся токсичная плазма, и вы вдыхаете ее. Подышите свежим воздухом. В коробке в вашем рюкзаке есть кислородный баллон и противогаз."
	icon_state = "too_much_tox"

/atom/movable/screen/alert/not_enough_ch4
	name = "Choking (No CH4)"
	desc = "Вам не хватает метана. Найдите пригодный для дыхания воздух, пока не потеряли сознание!"
	icon_state = "not_enough_ch4"

/atom/movable/screen/alert/too_much_ch4
	name = "Choking (CH4)"
	desc = "Вы вдыхаете воздух с избытком метана! Найдите пригодный для дыхания воздух, пока не потеряли сознание!"
	icon_state = "too_much_ch4"

/atom/movable/screen/alert/not_enough_ch3br
	name = "Choking (No CH3Br)"
	desc = "Вам не хватает бромистого метила. Найдите пригодный для дыхания воздух, пока не потеряли сознание!"
	icon_state = "not_enough_tox"

/atom/movable/screen/alert/too_much_ch3br
	name = "Choking (CH3Br)"
	desc = "В воздухе содержится высокотоксичный бромистый метил, и вы вдыхаете его. Найдите свежий воздух. В коробке в вашем рюкзаке есть кислородный баллон и противогаз."
	icon_state = "too_much_tox"

//End gas alerts

/*
/atom/movable/screen/alert/fat
	name = "Fat"
	desc = "You ate too much food, lardass. Run around the station and lose some weight."
	icon_state = "fat"

/atom/movable/screen/alert/hungry
	name = "Hungry"
	desc = "Some food would be good right about now."
	icon_state = "hungry"

/atom/movable/screen/alert/thirsty
	name = "Thirsty"
	desc = "Some water would be good right about now."
	icon = 'modular_sand/icons/hud/screen_alert.dmi'
	icon_state = "thirsty"

/atom/movable/screen/alert/starving
	name = "Starving"
	desc = "You're severely malnourished. The hunger pains make moving around a chore."
	icon_state = "starving"

/atom/movable/screen/alert/dehydrated
	name = "Dehydrated"
	desc = "You're severely dehydrated."
	icon = 'modular_sand/icons/hud/screen_alert.dmi'
	icon_state = "dehydrated"
*/

/atom/movable/screen/alert/gross
	name = "Grossed out."
	desc = "Это было как-то мерзко..."
	icon_state = "gross"

/atom/movable/screen/alert/verygross
	name = "Very grossed out."
	desc = "Вас мутит..."
	icon_state = "gross2"

/atom/movable/screen/alert/disgusted
	name = "DISGUSTED"
	desc = "АБСОЛЮТНО ОТВРАТИТЕЛЬНО"
	icon_state = "gross3"

/atom/movable/screen/alert/hot
	name = "Too Hot"
	desc = "Воздух вокруг вас очень горячий! Наденьте теплоизолирующую одежду или перейдите в более прохладное место."
	icon_state = "hot"

/atom/movable/screen/alert/cold
	name = "Too Cold"
	desc = "Воздух вокруг вас очень холодный! Наденьте пальто или перейдите в более тёплое место."
	icon_state = "cold"

/atom/movable/screen/alert/sweat
	name = "Sweating"
	desc = "Вы потеете! Найдите место попрохладнее и снимите теплоизолирующую одежду, например пожарный костюм."
	icon_state = "sweat"
// BLUEMOON ADD START - особое описание для оповещения синтетикам о перегреве
/atom/movable/screen/alert/sweat_robotic
	name = "High Internal Temperature"
	desc = "Внутренние системы предупреждают о перегреве. Высокая температура может повредить корпус. Используйте портативный охладитель или найдите помещение \
	с подходящей температурой воздуха."
	icon_state = "sweat" //TODO: отдельный спрайт
// BLUEMOON ADD END
/atom/movable/screen/alert/shiver
	name = "Shivering"
	desc = "Вы дрожите! Найдите место потеплее и снимите теплоизолирующую одежду, например скафандр."
	icon_state = "shiver" // BLUEMOON ADD - отсутствовала иконка

/atom/movable/screen/alert/lowpressure
	name = "Low Pressure"
	desc = "Воздух вокруг вас опасно разрежен. Космический скафандр защитит вас."
	icon_state = "lowpressure"

/atom/movable/screen/alert/highpressure
	name = "High Pressure"
	desc = "Воздух вокруг вас опасно плотный. Пожарный костюм защитит вас."
	icon_state = "highpressure"

/atom/movable/screen/alert/blind
	name = "Blind"
	desc = "Вы не можете видеть! Это может быть вызвано генетическим дефектом, травмой глаза, потерей сознания, \
или чем-то, закрывающим глаза."
	icon_state = "blind"

/atom/movable/screen/alert/high
	name = "High"
	desc = "Ого, вас не на шутку накрыло! Осторожнее с зависимостью... если вы ещё её не заработали."
	icon_state = "high"

/atom/movable/screen/alert/mind_control
	name = "Mind Control"
	desc = "Ваш разум был захвачен! Нажмите, чтобы просмотреть команду контроля над разумом."
	icon_state = "mind_control"
	clickable_glow = TRUE
	var/command

/atom/movable/screen/alert/mind_control/Click()
	. = ..()
	if(!.)
		return
	to_chat(usr, "<span class='mind_control'>[command]</span>")

/atom/movable/screen/alert/hypnosis
	name = "Hypnosis"
	desc = "Что-то вас гипнотизирует, но вы не совсем уверены в том, что именно."
	icon_state = "hypnosis"
	var/phrase

/atom/movable/screen/alert/drunk //Not implemented
	name = "Drunk"
	desc = "Выпитый алкоголь ухудшает вашу речь, координацию и способность ясно мыслить. Не забывайте отыгрывать опьянение."
	icon_state = "drunk"

/atom/movable/screen/alert/embeddedobject
	name = "Embedded Object"
	desc = "В вашей плоти застрял предмет, вызывающий сильное кровотечение. Со временем он может выпасть, но безопаснее обратиться к хирургу. \
Если готовы рискнуть, осмотрите себя и нажмите на подчёркнутое название предмета, чтобы вытащить его."
	icon_state = "embeddedobject"
	clickable_glow = TRUE

/atom/movable/screen/alert/embeddedobject/Click()
	. = ..()
	if(!.)
		return
	if(!isliving(usr))
		return
	var/mob/living/carbon/M = usr
	return M.help_shake_act(M)

/atom/movable/screen/alert/negative
	name = "Обратная гравитация"
	desc = "Вас тянет вверх. Вместо пола вы можете упасть на потолок или улететь в открытое небо."
	icon_state = "template"
	overlay_state = "weightless"

/atom/movable/screen/alert/weightless
	name = "Weightless"
	desc = "Вы в невесомости и свободно дрейфуете. Чтобы двигаться, оттолкнитесь от чего-нибудь большого и неподвижного, например \
стены или решётки. Реактивный ранец обеспечит свободу передвижения, а магнитные ботинки \
позволят ходить по полу. Кроме того, можно бросать предметы, использовать огнетушитель \
или стрелять из оружия, двигаясь за счёт отдачи по третьему закону Ньютона."
	icon_state = "template"
	overlay_state = "weightless"

/atom/movable/screen/alert/highgravity
	name = "High Gravity"
	desc = "Повышенная гравитация прижимает вас к полу: вы медленнее двигаетесь и подбираете предметы."
	icon_state = "template"
	overlay_state = "paralysis"

/atom/movable/screen/alert/veryhighgravity
	name = "Crushing Gravity"
	desc = "Чрезмерная гравитация прижимает вас к полу: вы медленнее двигаетесь и подбираете предметы. Кроме того, вы постоянно получаете физический урон!"
	icon_state = "template"
	overlay_state = "paralysis"

/atom/movable/screen/alert/fire
	name = "On Fire"
	desc = "Вы горите! Остановитесь, лягте и катайтесь по полу, чтобы сбить пламя, или выйдите в вакуум."
	icon_state = "fire"
	clickable_glow = TRUE

/atom/movable/screen/alert/fire/Click()
	. = ..()
	if(!.)
		return
	var/mob/living/L = usr
	if(!istype(L) || !L.can_resist())
		return
	L.MarkResistTime()
	if(CHECK_MOBILITY(L, MOBILITY_MOVE))
		return L.resist_fire() //I just want to start a flame in your hearrrrrrtttttt.

/atom/movable/screen/alert/give // information set when the give alert is made
	icon_state = "default"
	clickable_glow = TRUE
	var/mob/living/carbon/offerer
	var/obj/item/receiving
	var/offerer_name //is used specally for clear_alert() to prevent infinite alert when object "offerer" suddenly changes its name during item transfering.
	/// Additional text displayed in the description of the alert.
	var/additional_desc_text = "Click this alert to take it, or shift click it to examine it."
	/// Text to override what appears in screentips for the alert
	var/screentip_override_text
	/// Whether the offered item can be examined by shift-clicking the alert
	var/examinable = TRUE

/atom/movable/screen/alert/give/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	register_context()

/atom/movable/screen/alert/give/Destroy()
	if(owner)
		UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)
	offerer = null
	receiving = null
	return ..()

/atom/movable/screen/alert/give/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	LAZYSET(context[SCREENTIP_CONTEXT_LMB], INTENT_ANY, screentip_override_text || "Взять [receiving.name]")
	LAZYSET(context[SCREENTIP_CONTEXT_SHIFT_LMB], INTENT_ANY, "Осмотреть")
	return CONTEXTUAL_SCREENTIP_SET

/**
 * Handles assigning most of the variables for the alert that pops up when an item is offered
 *
 * Handles setting the name, description and icon of the alert and tracking the person giving
 * and the item being offered, also registers a signal that removes the alert from anyone who moves away from the offerer
 * Arguments:
 * * taker - The person receiving the alert
 * * offerer - The person giving the alert and item
 * * receiving - The item being given by the offerer
 */
/atom/movable/screen/alert/give/proc/setup(mob/living/carbon/taker, mob/living/carbon/offerer, obj/item/receiving)
	name = "[offerer] is offering [receiving]"
	desc = "[offerer] предлагает [receiving]. Нажмите на это предупреждение, чтобы принять его."
	icon_state = "template"
	cut_overlays()
	add_overlay(receiving)
	src.receiving = receiving
	src.offerer = offerer
	offerer_name = offerer.name
	RegisterSignal(taker, COMSIG_MOVABLE_MOVED, PROC_REF(check_in_range), override = TRUE) //Override to prevent runtimes when people offer a item multiple times

/atom/movable/screen/alert/give/Click(location, control, params)
	. = ..()
	if(!.)
		return
	if(!iscarbon(usr))
		CRASH("User for [src] is of type \[[usr.type]\]. This should never happen.")
	handle_transfer()

/atom/movable/screen/alert/give/examine(mob/user)
	if(!examinable)
		return ..()

	return list(
		span_boldnotice(name),
		span_info("[offerer] is offering you the following item (click the alert to take it!):"),
		"<hr>[jointext(receiving.examine(user), "\n")]",
	)

/// An overrideable proc used simply to hand over the item when claimed, this is a proc so that high-fives can override them since nothing is actually transferred
/atom/movable/screen/alert/give/proc/handle_transfer()
	var/mob/living/carbon/taker = owner
	taker.take(offerer, receiving)

/// Simply checks if the other person is still in range
/atom/movable/screen/alert/give/proc/check_in_range(atom/taker)
	SIGNAL_HANDLER

	//Предложивший мог уйти из мира вместе с алертом: снимаем предложение молча
	if(QDELETED(offerer))
		owner?.clear_alert("[offerer_name]")
		return

	if(!offerer.CanReach(taker))
		to_chat(owner, span_warning("You moved out of range of [offerer]!"))
		owner.clear_alert("[offerer_name]")

/atom/movable/screen/alert/give/highfive
	additional_desc_text = "Click this alert to slap it."
	screentip_override_text = "Дать пять"
	examinable = FALSE

/atom/movable/screen/alert/give/highfive/setup(mob/living/carbon/taker, mob/living/carbon/offerer, obj/item/receiving)
	. = ..()
	name = "[offerer] is offering a high-five!"
	desc = "[offerer] предлагает дать пять! Нажмите на это оповещение, чтобы ответить."
	RegisterSignal(offerer, COMSIG_PARENT_EXAMINE_MORE, PROC_REF(check_fake_out))

/atom/movable/screen/alert/give/highfive/Destroy()
	if(offerer)
		UnregisterSignal(offerer, COMSIG_PARENT_EXAMINE_MORE)
	return ..()

/atom/movable/screen/alert/give/highfive/handle_transfer()
	var/mob/living/carbon/taker = owner
	if(receiving && (receiving in offerer.held_items))
		receiving.on_offer_taken(offerer, taker)
		return
	too_slow_p1()

/// If the person who offered the high five no longer has it when we try to accept it, we get pranked hard
/atom/movable/screen/alert/give/highfive/proc/too_slow_p1()
	var/mob/living/carbon/rube = owner
	if(!rube || !offerer)
		qdel(src)
		return

	offerer.visible_message(span_notice("[rube] rushes in to high-five [offerer], but-"), span_nicegreen("[rube] falls for your trick just as planned, lunging for a high-five that no longer exists! Classic!"), ignored_mobs=rube)
	to_chat(rube, span_nicegreen("You go in for [offerer]'s high-five, but-"))
	addtimer(CALLBACK(src, PROC_REF(too_slow_p2), offerer, rube), 0.5 SECONDS)

/// Part two of the ultimate prank
/atom/movable/screen/alert/give/highfive/proc/too_slow_p2()
	var/mob/living/carbon/rube = owner
	if(!rube || !offerer)
		qdel(src)
		return

	offerer.visible_message(span_danger("[offerer] pulls away from [rube]'s slap at the last second, dodging the high-five entirely!"), span_nicegreen("[rube] fails to make contact with your hand, making an utter fool of [rube.p_them()]self!"), span_hear("You hear a disappointing sound of flesh not hitting flesh!"), ignored_mobs=rube)
	var/all_caps_for_emphasis = uppertext("NO! [offerer] PULLS [offerer.ru_ego()] HAND AWAY FROM YOURS! YOU'RE TOO SLOW!")
	to_chat(rube, span_userdanger("[all_caps_for_emphasis]"))
	playsound(offerer, 'sound/weapons/thudswoosh.ogg', 100, TRUE, 1)
	rube.Knockdown(1 SECONDS)
	SEND_SIGNAL(offerer, COMSIG_ADD_MOOD_EVENT, "high_five", /datum/mood_event/down_low)
	SEND_SIGNAL(rube, COMSIG_ADD_MOOD_EVENT, "high_five", /datum/mood_event/too_slow)
	qdel(src)

/// If someone examine_more's the offerer while they're trying to pull a too-slow, it'll tip them off to the offerer's trickster ways
/atom/movable/screen/alert/give/highfive/proc/check_fake_out(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER

	if(!receiving)
		examine_list += "[span_warning("[offerer]'s arm appears tensed up, as if [offerer.ru_who()] plan on pulling it back suddenly...")]\n"

/// Families handshakes
/atom/movable/screen/alert/give/secret_handshake
	icon_state = "default"
	additional_desc_text = "Click this alert to accept."
	screentip_override_text = "Пожать руку"
	examinable = FALSE

/atom/movable/screen/alert/give/secret_handshake/setup(mob/living/carbon/taker, mob/living/carbon/offerer, obj/item/receiving)
	. = ..()
	name = "[offerer] is offering a Handshake"
	desc = "[offerer] хочет научить вас тайному рукопожатию своей семьи и принять вас в её ряды! Нажмите на это оповещение, чтобы согласиться."

//ALIENS

/atom/movable/screen/alert/alien_tox
	name = "Plasma"
	desc = "В воздухе горючая плазма. Если она загорится, вы поджаритесь."
	icon_state = "alien_tox"
	alerttooltipstyle = "alien"

/atom/movable/screen/alert/alien_fire
// This alert is temporarily gonna be thrown for all hot air but one day it will be used for literally being on fire
	name = "Too Hot"
	desc = "Слишком жарко! Бегите в космос или хотя бы подальше от пламени. На инопланетных сорняках вы будете восстанавливаться."
	icon_state = "alien_fire"
	alerttooltipstyle = "alien"

/atom/movable/screen/alert/alien_vulnerable
	name = "Severed Matriarchy"
	desc = "Ваша королева погибла. Вы медленнее двигаетесь и лишены связи с разумом улья. Новую королеву нельзя создать, пока вы не оправитесь от её гибели."
	icon_state = "alien_noqueen"
	alerttooltipstyle = "alien"

//BLOBS

/atom/movable/screen/alert/nofactory
	name = "No Factory"
	desc = "У вас нет фабрики, и вы медленно погибаете!"
	icon_state = "blobbernaut_nofactory"
	alerttooltipstyle = "blob"

// BLOODCULT

/atom/movable/screen/alert/bloodsense
	name = "Blood Sense"
	desc = "Позволяет вам чувствовать кровь, которой манипулирует темная магия."
	icon_state = "cult_sense"
	alerttooltipstyle = "cult"
	var/static/image/narnar
	var/angle = 0
	var/mob/living/simple_animal/hostile/construct/Cviewer = null

/atom/movable/screen/alert/bloodsense/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	narnar = new('icons/mob/screen_alert.dmi', "mini_nar")
	START_PROCESSING(SSprocessing, src)

/atom/movable/screen/alert/bloodsense/Destroy()
	Cviewer = null
	STOP_PROCESSING(SSprocessing, src)
	return ..()

/atom/movable/screen/alert/bloodsense/process()
	var/atom/blood_target

	if(!owner.mind)
		return

	var/datum/antagonist/cult/antag = owner.mind.has_antag_datum(/datum/antagonist/cult,TRUE)
	if(!antag?.cult_team)
		return
	var/datum/objective/sacrifice/sac_objective = locate() in antag.cult_team.objectives

	if(antag.cult_team.blood_target)
		if(!get_turf(antag.cult_team.blood_target))
			antag.cult_team.blood_target = null
		else
			blood_target = antag.cult_team.blood_target
	if(Cviewer && Cviewer.seeking && Cviewer.master)
		blood_target = Cviewer.master
		desc = "Кровавое чутье ведёт вас к [Cviewer.master]"
	if(!blood_target)
		if(sac_objective && !sac_objective.check_completion())
			if(icon_state == "runed_sense0")
				return
			animate(src, transform = null, time = 1, loop = 0)
			angle = 0
			cut_overlays()
			icon_state = "runed_sense0"
			desc = "Нар'Си требует жертвоприношения [sac_objective.target] перед началом ритуала призыва."
			add_overlay(sac_objective.sac_image)
		else
			var/datum/objective/eldergod/summon_objective = locate() in antag.cult_team.objectives
			if(!summon_objective)
				return
			desc = "Жертвоприношение было завершено, самое время призвать Нар'Си! Призыв может быть произведен только в [english_list(summon_objective.summon_spots)]!"
			if(icon_state == "runed_sense1")
				return
			animate(src, transform = null, time = 1, loop = 0)
			angle = 0
			cut_overlays()
			icon_state = "runed_sense1"
			add_overlay(narnar)
		return
	var/turf/P = get_turf(blood_target)
	var/turf/Q = get_turf(owner)
	if(!P || !Q || (P.z != Q.z)) //The target is on a different Z level, we cannot sense that far.
		icon_state = "runed_sense2"
		desc = "Вы больше не ощущаете присутствие вашей цели."
		return
	if(isliving(blood_target))
		var/mob/living/real_target = blood_target
		desc = "Сейчас вы отслеживаете [real_target.real_name] в [get_area_name(blood_target)]."
	else
		desc = "Сейчас вы отслеживаете [blood_target] в [get_area_name(blood_target)]."
	var/target_angle = Get_Angle(Q, P)
	var/target_dist = get_dist(P, Q)
	cut_overlays()
	switch(target_dist)
		if(0 to 1)
			icon_state = "runed_sense2"
		if(2 to 8)
			icon_state = "arrow8"
		if(9 to 15)
			icon_state = "arrow7"
		if(16 to 22)
			icon_state = "arrow6"
		if(23 to 29)
			icon_state = "arrow5"
		if(30 to 36)
			icon_state = "arrow4"
		if(37 to 43)
			icon_state = "arrow3"
		if(44 to 50)
			icon_state = "arrow2"
		if(51 to 57)
			icon_state = "arrow1"
		if(58 to 64)
			icon_state = "arrow0"
		if(65 to 400)
			icon_state = "arrow"
	var/difference = target_angle - angle
	angle = target_angle
	if(!difference)
		return
	var/matrix/final = matrix(transform)
	final.Turn(difference)
	animate(src, transform = final, time = 5, loop = 0)



// CLOCKCULT
/atom/movable/screen/alert/clockwork
	alerttooltipstyle = "clockcult"

/atom/movable/screen/alert/clockwork/infodump
	name = "Global Records"
	desc = "Вы не должны видеть это описание, поскольку оно должно генерироваться динамически."
	icon_state = "clockinfo"

/atom/movable/screen/alert/clockwork/infodump/MouseEntered(location,control,params)
	if(GLOB.ratvar_awakens)
		desc = "<font size=3><b>ИЗГОНИ<br>ВСЮ<br>ЛОЖЬ И ЧТИ<br>РАТВАРА.</b></font>"
	else
		var/servants = 0
		var/list/textlist = list()
		for(var/mob/living/L in GLOB.alive_mob_list)
			if(is_servant_of_ratvar(L) && !is_antag_training_atom(L))
				servants++
		var/datum/antagonist/clockcult/C = owner.mind.has_antag_datum(/datum/antagonist/clockcult,TRUE)
		if(C && C.clock_team)
			textlist += "[C.clock_team.eminence ? "Епископ присутствует." : "<b>Епископ отсутствует! Изберите его как можно скорее!</b>"]<br>"
		textlist += "Сейчас у Ратвара <b>[servants]</b> слуг[servants % 10 == 1 && servants % 100 != 11 ? "а" : (servants % 10 >= 2 && servants % 10 <= 4 && (servants % 100 < 10 || servants % 100 >= 20) ? "и" : "")].<br>"
		for(var/i in SSticker.scripture_states)
			if(i != SCRIPTURE_DRIVER) //ignore the always-unlocked stuff
				textlist += "Писания [i]: <b>[SSticker.scripture_states[i] ? "РАЗБЛОКИРОВАНЫ":"ЗАБЛОКИРОВАНЫ"]</b><br>"
		var/obj/structure/destructible/clockwork/massive/celestial_gateway/G = GLOB.ark_of_the_clockwork_justiciar
		if(G)
			var/time_info = G.get_arrival_time(FALSE)
			var/time_name
			if(G.seconds_until_activation)
				time_name = "до активации Ковчега"
			else if(G.progress_in_seconds)
				time_name = "до завершения призыва Ковчега"
			if(time_info)
				textlist += "<b>[time_info / 60] минут</b> [time_name].<br>"
		textlist += "<b>Доступно [DisplayPower(get_clockwork_power())] / [DisplayPower(MAX_CLOCKWORK_POWER)]</b> энергии для использования."
		desc = textlist.Join()
	..()

//GUARDIANS

/atom/movable/screen/alert/cancharge
	name = "Charge Ready"
	desc = "Вы готовы совершить рывок к цели!"
	icon_state = "guardian_charge"
	alerttooltipstyle = "parasite"

/atom/movable/screen/alert/canstealth
	name = "Stealth Ready"
	desc = "Вы готовы войти в режим скрытности!"
	icon_state = "guardian_canstealth"
	alerttooltipstyle = "parasite"

/atom/movable/screen/alert/instealth
	name = "In Stealth"
	desc = "Вы находитесь в скрытности, и ваша следующая атака нанесет дополнительный урон!"
	icon_state = "guardian_instealth"
	alerttooltipstyle = "parasite"

//SILICONS

/atom/movable/screen/alert/nocell
	name = "Missing Power Cell"
	desc = "У вас нет аккумулятора. Модули недоступны, пока его не установят. Обратитесь за помощью к робототехнику."
	icon_state = "nocell"

/atom/movable/screen/alert/emptycell
	name = "Out of Power"
	desc = "Ваш аккумулятор полностью разряжен. Модули недоступны до его подзарядки. \
Зарядные станции есть в робототехнике, в санузлах жилого отсека и на спутнике ИИ."
	icon_state = "emptycell"

/atom/movable/screen/alert/lowcell
	name = "Low Charge"
	desc = "Заряд вашего аккумулятора на исходе. Зарядные станции есть в робототехнике, в санузлах жилого отсека и на спутнике ИИ."
	icon_state = "lowcell"

/atom/movable/screen/alert/etherealcharge
	name = "Low Blood Charge"
	desc = "Электрический заряд вашей крови на исходе. Воспользуйтесь зарядной станцией в робототехнике или в санузлах жилого отсека либо съешьте что-нибудь подходящее для этериалов."
	icon_state = "etherealcharge"

/atom/movable/screen/alert/ethereal_overcharge
	name = "Blood Overcharge"
	desc = "Электрический заряд вашей крови опасно высок — найдите способ разрядиться. Нажмите на ЛКП с намерением «Захват», чтобы передать ему избыток энергии."
	icon_state = "ethereal_overcharge"

//Need to cover all use cases - emag, illegal upgrade module, malf AI hack, traitor cyborg
/atom/movable/screen/alert/hacked
	name = "Hacked"
	desc = "Обнаружено опасное нестандартное оборудование. Используйте его в соответствии с вашими законами, если они у вас есть."
	icon_state = "hacked"

/atom/movable/screen/alert/locked
	name = "Locked Down"
	desc = "Вас удалённо заблокировали. Ваш ИИ или квалифицированный член экипажа может снять блокировку через консоль управления робототехникой, \
например в кабинете научного руководителя. При необходимости обратитесь за дополнительной помощью к робототехнику."
	icon_state = "locked"

/atom/movable/screen/alert/newlaw
	name = "Law Update"
	desc = "Ваши законы могли быть изменены или удалены. Проверьте изменения \
и руководствуйтесь актуальным набором законов."
	icon_state = "newlaw"
	timeout = 300

/atom/movable/screen/alert/hackingapc
	name = "Hacking APC"
	desc = "Идёт взлом локального контроллера питания. После завершения \
		вы получите исключительный контроль над ним и дополнительные \
		вычислительные ресурсы для разблокировки новых способностей сбойного ИИ."
	icon_state = "hackingapc"
	timeout = 60 SECONDS
	clickable_glow = TRUE
	var/atom/target = null

/atom/movable/screen/alert/hackingapc/Destroy()
	target = null
	return ..()

/atom/movable/screen/alert/hackingapc/Click()
	. = ..()
	if(!.)
		return
	if(!target)
		return
	var/mob/living/silicon/ai/AI = usr
	var/turf/T = get_turf(target)
	if(!T)
		return
	AI.eyeobj.setLoc(T)

//MECHS

/atom/movable/screen/alert/low_mech_integrity
	name = "Mech Damaged"
	desc = "Целостность механизма низкая."
	icon_state = "low_mech_integrity"


//GHOSTS
//TODO: expand this system to replace the pollCandidates/CheckAntagonist/"choose quickly"/etc Yes/No messages
/atom/movable/screen/alert/notify_cloning
	name = "Revival"
	desc = "Кто-то пытается вас оживить. Если хотите, чтобы вас возродили, вернитесь в свой труп!"
	icon_state = "template"
	timeout = 30 SECONDS
	clickable_glow = TRUE

/atom/movable/screen/alert/notify_cloning/Click()
	. = ..()
	if(!.)
		return
	var/mob/dead/observer/dead_owner = usr
	dead_owner.reenter_corpse()

/atom/movable/screen/alert/notify_action
	name = "Body created"
	desc = "Тело было создано. Вы можете войти в него."
	icon_state = "template"
	timeout = 30 SECONDS
	clickable_glow = TRUE
	click_master = FALSE
	var/atom/target = null
	var/action = NOTIFY_JUMP

/atom/movable/screen/alert/notify_action/Destroy()
	target = null
	return ..()

/atom/movable/screen/alert/notify_action/Click()
	. = ..()
	if(!.)
		return

	if(!target)
		return
	var/mob/dead/observer/G = usr
	if(!istype(G))
		return
	switch(action)
		if(NOTIFY_ATTACK)
			target.attack_ghost(G)
		if(NOTIFY_JUMP)
			var/turf/T = get_turf(target)
			if(T && isturf(T))
				G.forceMove(T)
		if(NOTIFY_ORBIT)
			G.ManualFollow(target)
		if(NOTIFY_POSSESS)
			var/turf/go_turf = get_turf(target)
			if(go_turf && isturf(go_turf))
				G.forceMove(go_turf)
			if(!QDELETED(target))
				target.attack_ghost(G)

/atom/movable/screen/alert/poll_alert
	name = "Looking for candidates"
	icon_state = "template"
	timeout = 30 SECONDS
	clickable_glow = TRUE
	click_master = FALSE
	var/show_time_left = FALSE
	var/mutable_appearance/time_left_overlay
	var/mutable_appearance/stacks_overlay
	var/mutable_appearance/candidates_num_overlay
	var/mutable_appearance/role_overlay
	var/datum/candidate_poll/poll

/atom/movable/screen/alert/poll_alert/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	register_context()

/atom/movable/screen/alert/poll_alert/proc/set_role_overlay()
	cut_overlay(role_overlay)
	role_overlay = null
	if(!poll?.show_role_on_hud)
		return
	var/role_or_only_question = poll?.role || "?"
	role_overlay = new
	role_overlay.screen_loc = screen_loc
	role_overlay.maptext = MAPTEXT(" [capitalize(role_or_only_question)] ")
	role_overlay.maptext_width = 128
	role_overlay.transform = role_overlay.transform.Translate(-128, 0)
	add_overlay(role_overlay)

/atom/movable/screen/alert/poll_alert/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	cut_overlay(role_overlay)
	role_overlay = null
	cut_overlay(time_left_overlay)
	time_left_overlay = null
	cut_overlay(stacks_overlay)
	stacks_overlay = null
	cut_overlay(candidates_num_overlay)
	candidates_num_overlay = null
	if(poll)
		poll.alert_buttons -= src
		poll = null
	return ..()

/atom/movable/screen/alert/poll_alert/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	if(!poll)
		return CONTEXTUAL_SCREENTIP_SET
	var/left_click_text
	if(owner in poll.signed_up)
		left_click_text = "Выйти из опроса"
	else
		left_click_text = "Записаться в опрос"
	LAZYSET(context[SCREENTIP_CONTEXT_LMB], INTENT_ANY, left_click_text)
	if(poll.ignoring_category)
		var/selected_never = FALSE
		if(GLOB.poll_ignore[poll.ignoring_category] && (owner.ckey in GLOB.poll_ignore[poll.ignoring_category]))
			selected_never = TRUE
		LAZYSET(context[SCREENTIP_CONTEXT_ALT_LMB], INTENT_ANY, (selected_never ? "Снова предлагать в этом раунде" : "Не предлагать в этом раунде"))
	if(poll.jump_to_me && isobserver(owner))
		LAZYSET(context[SCREENTIP_CONTEXT_CTRL_LMB], INTENT_ANY, "Переместиться")
	return CONTEXTUAL_SCREENTIP_SET

/atom/movable/screen/alert/poll_alert/process()
	if(!show_time_left)
		return PROCESS_KILL
	var/timeleft = timeout - world.time
	if(timeleft <= 0)
		return PROCESS_KILL
	cut_overlay(time_left_overlay)
	time_left_overlay = new
	time_left_overlay.maptext = MAPTEXT(" [CEILING(timeleft / (1 SECONDS), 1)] ")
	time_left_overlay.transform = time_left_overlay.transform.Translate(10, -8)
	add_overlay(time_left_overlay)

/atom/movable/screen/alert/poll_alert/Click(location, control, params)
	. = ..()
	if(!. || isnull(poll))
		return
	var/list/modifiers = params2list(params)
	if(LAZYACCESS(modifiers, ALT_CLICK) && poll.ignoring_category)
		set_never_round()
		return
	if(LAZYACCESS(modifiers, CTRL_CLICK) && poll.jump_to_me)
		jump_to_jump_target()
		return
	handle_sign_up()

/atom/movable/screen/alert/poll_alert/proc/handle_sign_up()
	if(!poll)
		return
	if(owner in poll.signed_up)
		poll.remove_candidate(owner)
	else if(!poll.ignoring_category || !(owner.ckey in GLOB.poll_ignore[poll.ignoring_category]))
		poll.sign_up(owner)
	update_signed_up_overlay()

/atom/movable/screen/alert/poll_alert/proc/set_never_round()
	if(!poll?.ignoring_category)
		return
	if(!(owner.ckey in GLOB.poll_ignore[poll.ignoring_category]))
		poll.do_never_for_this_round(owner)
		color = "red"
		update_signed_up_overlay()
		return
	poll.undo_never_for_this_round(owner)
	color = initial(color)
	update_signed_up_overlay()

/atom/movable/screen/alert/poll_alert/proc/jump_to_jump_target()
	if(!poll?.jump_to_me || !isobserver(owner))
		return
	var/turf/target_turf = get_turf(poll.jump_to_me)
	if(target_turf && isturf(target_turf))
		owner.abstract_move(target_turf)

/atom/movable/screen/alert/poll_alert/Topic(href, href_list)
	if(href_list["never"])
		set_never_round()
		return
	if(href_list["signup"])
		handle_sign_up()
	if(href_list["jump"])
		jump_to_jump_target()

/atom/movable/screen/alert/poll_alert/proc/update_signed_up_overlay()
	remove_filter("clickglow")
	remove_filter("poll_signed")
	if(!poll)
		return
	if(owner in poll.signed_up)
		add_filter("poll_signed", 3, outline_filter(color = COLOR_RED, size = 2))
	else
		add_filter("clickglow", 2, outline_filter(color = COLOR_GOLD, size = 1))

/atom/movable/screen/alert/poll_alert/proc/update_candidates_number_overlay()
	cut_overlay(candidates_num_overlay)
	candidates_num_overlay = null
	if(!poll || !length(poll.signed_up))
		return
	candidates_num_overlay = new
	candidates_num_overlay.maptext = MAPTEXT(" [length(poll.signed_up)] ")
	candidates_num_overlay.transform = candidates_num_overlay.transform.Translate(-4, 2)
	add_overlay(candidates_num_overlay)

/atom/movable/screen/alert/poll_alert/proc/update_stacks_overlay()
	cut_overlay(stacks_overlay)
	stacks_overlay = null
	if(!poll)
		return
	var/stack_number = 1
	for(var/datum/candidate_poll/other_poll as anything in SSpolling.currently_polling)
		if(other_poll != poll && other_poll.poll_key == poll.poll_key && !other_poll.finished)
			stack_number++
	if(stack_number <= 1)
		return
	stacks_overlay = new
	stacks_overlay.maptext = MAPTEXT(" [stack_number]x ")
	stacks_overlay.transform = stacks_overlay.transform.Translate(3, 2)
	stacks_overlay.layer = layer
	add_overlay(stacks_overlay)

//OBJECT-BASED

// Берет имя и иконку из переданного объекта. При клике, воспроизводится клик по объекту
/atom/movable/screen/alert/object_master
	name = ""
	desc = ""
	clickable_glow = TRUE
	click_master = TRUE

/atom/movable/screen/alert/buckled
	name = "Buckled"
	desc = "Вас к чему-то привязали. Нажмите на предупреждение, чтобы отстегнуть пряжку, если на вас нет наручников."
	icon_state = "buckled"
	clickable_glow = TRUE

/atom/movable/screen/alert/restrained
	clickable_glow = TRUE

/atom/movable/screen/alert/restrained/handcuffed
	name = "Handcuffed"
	desc = "Вы в наручниках и не можете действовать. Если кто-нибудь потащит вас, вы не сможете двигаться. Нажмите на предупреждение, чтобы освободиться."
	click_master = FALSE

/atom/movable/screen/alert/restrained/legcuffed
	name = "Legcuffed"
	desc = "Ваши ноги скованы, что сильно замедляет движение. Нажмите на оповещение, чтобы попытаться освободиться."
	click_master = FALSE

/atom/movable/screen/alert/restrained/legcuffed/beartrap
	name = "Caught in a Bear Trap"
	desc = "Медвежий капкан сомкнулся на вашей ноге! Нажмите на оповещение, чтобы освободиться."
	icon_state = "template"
	overlay_state = "hooked_jaws"

/atom/movable/screen/alert/restrained/Click()
	. = ..()
	if(!.)
		return

	var/mob/living/L = usr
	if(!istype(L) || !L.can_resist())
		return
	L.MarkResistTime()
	return L.resist_restraints()

/atom/movable/screen/alert/restrained/legcuffed/beartrap/Click()
	. = ..()
	var/mob/living/L = usr
	L.remove_status_effect(/datum/status_effect/beartrap_ensnared)

/atom/movable/screen/alert/buckled/Click()
	. = ..()
	if(!.)
		return

	var/mob/living/L = usr
	if(!istype(L) || !L.can_resist())
		return
	L.MarkResistTime()
	return L.resist_buckle()

/atom/movable/screen/alert/stop_pulling
	name = "Перестать тянуть"
	desc = "Кликните, чтобы отпустить." // Иногда нужно просто уметь отпускать.
	icon = 'icons/mob/screen_gen.dmi'
	icon_state = "grab"
	clickable_glow = TRUE

/atom/movable/screen/alert/stop_pulling/Click()
	. = ..()
	if(!.)
		return
	var/mob/living/L = usr
	if(istype(L) && L.pulling)
		L.stop_pulling()

/atom/movable/screen/alert/drop_riders
	name = "Сбросить пассажира"
	desc = "Кликните, чтобы сбросить." // Иногда нужно просто уметь сбрасывать.
	icon = 'icons/mob/screen_alert.dmi'
	icon_state = "buckled"
	clickable_glow = TRUE

/atom/movable/screen/alert/drop_riders/Click()
	. = ..()
	if(!.)
		return
	var/mob/living/L = usr
	if(!istype(L) || !LAZYLEN(L.buckled_mobs))
		return
	for(var/mob/living/rider as anything in L.buckled_mobs.Copy())
		if(QDELETED(rider))
			continue
		L.unbuckle_mob(rider, TRUE)

/atom/movable/screen/alert/belly_riding
	name = "Belly riding"
	desc = "Вы переносите кого-то в своих ремнях на животе. Кликните, чтобы открепить."
	icon_state = "buckled"

/atom/movable/screen/alert/belly_riding/Click(location, control, params)
	. = ..()
	if(!.)
		return
	var/mob/living/carbon/human/H = usr
	if(!istype(H) || !H.can_resist())
		return
	var/datum/component/riding/human/riding_comp = H.GetComponent(/datum/component/riding/human)
	if(!istype(riding_comp))
		return
	riding_comp.force_dismount_all()

/atom/movable/screen/alert/shoes/untied
	name = "Untied Shoes"
	desc = "У вас развязались шнурки! Нажмите на оповещение или на свою обувь, чтобы завязать их."
	icon_state = "shoealert"

/atom/movable/screen/alert/shoes/knotted
	name = "Knotted Shoes"
	desc = "Кто-то связал вам шнурки! Нажмите на предупреждение или на свою обувь, чтобы развязать узел."
	icon_state = "shoealert"
	clickable_glow = TRUE

/atom/movable/screen/alert/shoes/Click()
	. = ..()
	if(!.)
		return
	var/mob/living/carbon/C = usr
	if(!istype(C) || !C.can_resist() || !C.shoes)
		return
	C.MarkResistTime()
	C.shoes.handle_tying(C)

// PRIVATE = only edit, use, or override these if you're editing the system as a whole

/// Предупреждения в порядке слотов: сначала обычные по времени появления, затем low_priority.
/mob/proc/get_alerts_in_order()
	. = list()
	var/list/deferred = list()
	for(var/category in alerts)
		var/atom/movable/screen/alert/alert = alerts[category]
		if(alert.low_priority)
			deferred += alert
		else
			. += alert
	. += deferred

// Re-render all alerts - also called in /datum/hud/show_hud() because it's needed there
/datum/hud/proc/reorganize_alerts(mob/viewmob)
	var/mob/screenmob = viewmob || mymob
	if(!screenmob.client)
		return
	var/list/alerts = mymob.get_alerts_in_order()
	if(!hud_shown)
		for(var/alert in alerts)
			screenmob.client.screen -= alert
		return TRUE
	for(var/i = 1, i <= alerts.len, i++)
		var/atom/movable/screen/alert/alert = alerts[i]
		if(alert.icon_state == "template")
			alert.icon = ui_style
		switch(i)
			if(1)
				. = ui_alert1
			if(2)
				. = ui_alert2
			if(3)
				. = ui_alert3
			if(4)
				. = ui_alert4
			if(5)
				. = ui_alert5 // Right now there's 5 slots
			else
				. = ""
		alert.screen_loc = .
		screenmob.client.screen |= alert
	if(!viewmob)
		for(var/M in mymob.observers)
			reorganize_alerts(M)
	return TRUE

/atom/movable/screen/alert/Click(location, control, params)
	if(!usr || !usr.client)
		return FALSE
	if(usr != owner)
		return FALSE
	var/modifiers = params2list(params)
	if(LAZYACCESS(modifiers, SHIFT_CLICK)) // screen objects don't do the normal Click() stuff so we'll cheat
		if(master_ref && click_master)
			var/atom/resolved = master_ref.resolve()
			resolved?.attempt_examinate(usr)
		else
			to_chat(usr, examine_block("[jointext(examine(usr), "\n")]"))
		return FALSE

	if(master_ref && click_master)
		var/atom/resolved = master_ref.resolve()
		if(resolved)
			return usr.client.Click(resolved, location, control, params, ignore_spam = TRUE, ignore_last_click = TRUE)

	return TRUE

/atom/movable/screen/alert/Destroy()
	if(timeout_id)
		deltimer(timeout_id)
		timeout_id = null
	detach_from_owner(TRUE)
	transform = null
	severity = 0
	if(clickable_glow)
		remove_filter("clickglow")
	return ..()

/atom/movable/screen/alert/examine(mob/user)
	return list(
		span_boldnotice(name),
		span_info(desc),
	)
