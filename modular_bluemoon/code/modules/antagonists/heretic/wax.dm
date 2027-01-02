#define HERETIC_WAX_RANGE 5
#define HERETIC_WAX_RELEASE_RANGE 3
#define HERETIC_WAX_RECOVERY (10 SECONDS)
#define HERETIC_WAX_HARVEST (6 SECONDS)
#define HERETIC_WAX_ASCENDED_CAPACITY 10
#define HERETIC_WAX_SHELL_COST 2
#define HERETIC_WAX_SHELL_CAPACITY 45
#define HERETIC_WAX_HEAL_LIMIT 25
#define HERETIC_WAX_IMPRINT_DAMAGE 14
#define HERETIC_WAX_MARK_DAMAGE 8
#define HERETIC_WAX_SHATTER_RANGE 1
#define HERETIC_WAX_EFFIGY_CAPACITY 30
#define HERETIC_WAX_EFFIGY_SEALED_CAPACITY 45
#define HERETIC_WAX_EFFIGY_HIT_LIMIT 15
#define HERETIC_WAX_SHELL_RELEASE_LIMIT 30
#define HERETIC_WAX_SHELL_RELEASE_FRACTION (2 / 3)
#define HERETIC_WAX_COLOR "#e8ca85"
#define HERETIC_WAX_ANCHOR_FILTER "heretic_wax_anchor"
#define HERETIC_WAX_PUPPET_CRAFT "wax_puppet"
#define HERETIC_WAX_CAPTURE "wax"
#define HERETIC_WAX_PUPPET_CHECK (0.5 SECONDS)
#define HERETIC_WAX_LEAK_TRAIT "heretic_wax_leak"
#define HERETIC_WAX_LEAK_SLOWDOWN 1
#define HERETIC_WAX_PUDDLE_SPREAD 1.3
#define HERETIC_WAX_PUDDLE_SQUASH 0.25
#define HERETIC_WAX_PUDDLE_SINK 12
#define HERETIC_WAX_PUDDLE_ALPHA 220
#define HERETIC_WAX_ITEMS_ICON 'modular_bluemoon/icons/obj/heretic_wax.dmi'
#define HERETIC_WAX_PRICK_DIZZINESS 6
#define HERETIC_WAX_HINT_NEAR 7
#define HERETIC_WAX_HINT_FAR 20
#define HERETIC_WAX_CRACK_STAGES 3
#define HERETIC_WAX_CHIP_TIME (0.2 SECONDS)
#define HERETIC_WAX_EFFECT_SHIFT (-16)
#define HERETIC_WAX_EFFIGY_LINK_FILTER "heretic_wax_effigy_link"
#define HERETIC_WAX_EFFIGY_LINK_PRIORITY 3
#define HERETIC_WAX_EFFIGY_LINK_BREATH (0.7 SECONDS)
#define HERETIC_WAX_BREAK_VOLUME 40
#define HERETIC_WAX_SMALL_VOLUME 35
#define HERETIC_WAX_QUENCH_VOLUME 40
#define HERETIC_WAX_STEAM_VOLUME 38
#define HERETIC_WAX_DOLL_WHISPER_VOLUME 40
#define HERETIC_WAX_PROCESSION_VOLUME 60
#define HERETIC_WAX_HEAL_VOLUME 45

GLOBAL_LIST_INIT(heretic_wax_sounds, list(
	"cast" = list('modular_bluemoon/sound/heretic/wax_cast.ogg'),
	"impact" = list('modular_bluemoon/sound/heretic/wax_impact.ogg'),
	"shell" = list('modular_bluemoon/sound/heretic/wax_shell.ogg'),
	"absorb" = list('modular_bluemoon/sound/heretic/wax_absorb_1.ogg', 'modular_bluemoon/sound/heretic/wax_absorb_2.ogg', 'modular_bluemoon/sound/heretic/wax_absorb_3.ogg'),
	"pulse" = list('modular_bluemoon/sound/heretic/wax_pulse_1.ogg', 'modular_bluemoon/sound/heretic/wax_pulse_2.ogg'),
	"effigy" = list('modular_bluemoon/sound/heretic/wax_effigy_1.ogg', 'modular_bluemoon/sound/heretic/wax_effigy_2.ogg'),
	"wick" = list('modular_bluemoon/sound/heretic/wax_wick_1.ogg', 'modular_bluemoon/sound/heretic/wax_wick_2.ogg'),
	"prick" = list('modular_bluemoon/sound/heretic/wax_prick.ogg'),
	"whisper" = list('modular_bluemoon/sound/heretic/wax_whisper_1.ogg', 'modular_bluemoon/sound/heretic/wax_whisper_2.ogg'),
	"leak" = list('modular_bluemoon/sound/heretic/wax_leak.ogg'),
	"rise" = list('modular_bluemoon/sound/heretic/wax_rise.ogg'),
	"break" = list('modular_bluemoon/sound/heretic/wax_break.ogg'),
	"steam" = list('modular_bluemoon/sound/heretic/wax_steam.ogg'),
	"quench" = list('modular_bluemoon/sound/heretic/wax_quench.ogg'),
	"procession" = list('modular_bluemoon/sound/heretic/wax_procession.ogg'),
	"heal" = list('modular_bluemoon/sound/heretic/wax_heal.ogg'),
))

/// Играет звук события Воска из его набора и возвращает выбранный файл.
/proc/heretic_wax_sound(atom/source, kind, volume, vary = FALSE, extrarange = 0)
	. = pick(GLOB.heretic_wax_sounds[kind])
	if(volume > 0)
		playsound(source, ., volume, vary, extrarange)

/// Жар у цели куклы: тихое шипение пара рядом с ней и шёпот куклы ей одной.
/proc/heretic_wax_heat_cue(mob/living/model)
	heretic_wax_sound(model, "steam", HERETIC_WAX_STEAM_VOLUME, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	model.playsound_local(get_turf(model), heretic_wax_sound(null, "whisper", 0), HERETIC_WAX_DOLL_WHISPER_VOLUME, FALSE)

/datum/heretic_path/wax
	id = PATH_WAX
	deed_type = /datum/heretic_deed/wax
	name = "Воск"
	tagline = "Лепит куклу по отпечаткам, колет её издали и усыпляет жертву, растопив воск."
	craft_summary = "Хватка в «Помощи» по вещи с отпечатками, ID или КПК лепит куклу; держатся 2 куклы (у Кукольника 3)."
	capture_summary = "Растопите куклу 5 секунд - цель охоты в 9 клетках уснёт на 8 секунд, и кукла утянет её в изнанку."
	escape_summary = "Протечь: 4 секунды вы неуязвимой лужицей ползёте под дверями и шлюзами; из изнанки выходите к своей свече."
	strength_points = list(
		"Кукла усыпляет человека в 9 клетках даже за стеной, а укол куклой роняет вещь, сбивает шаг или немит.",
		"Спящую цель охоты кукла в руке утягивает в изнанку, не подходя к ней.",
		"Протечь уводит под шлюзом даже на болтах и вырывает из рук; Свечник выходит из неё у другой своей свечи.",
		"Волна ранит и замедляет врагов в 3 клетках, оттиск и двойник - в 5; выброс оболочки бьёт на 5 без замедления.",
		"Оболочка принимает удары, канделябр лечит принятое, а взрыв метки бесплатно снимает оттиск.",
		"Вознёсшийся раз в 5 минут встаёт из крита у одной из трёх своих свечей.",
	)
	weakness_points = list(
		"Куклу опознают по бирке, огонь и нулевой жезл её губят; уколотый чувствует, в какой она стороне.",
		"Жар гаснет от воды, нулевого жезла или ухода дальше 9 клеток; спящего будит жезл, его растолкают за 2 секунды.",
		"Лужица не проходит сквозь стены, окна, гермозаслоны и неразрушимые двери и сама ничего не может.",
		"Связь с двойником рвётся за стеной или дальше 5 клеток от него или еретика; самого двойника можно разбить.",
		"Свечи Свечника тёплые и бьются любым ударом; слепок выдаёт осмотр, а нулевой жезл гасит его без брызг.",
		"Свечи вознёсшегося видны призракам, его возврат тянет след воска: разбейте их ударом или огнём.",
	)
	knowledge = list(
		/datum/eldritch_knowledge/base_wax,
		/datum/eldritch_knowledge/wax_grasp,
		/datum/eldritch_knowledge/spell/wax_imprint,
		/datum/eldritch_knowledge/spell/wax_puppet_sleep,
		/datum/eldritch_knowledge/spell/wax_shell,
		/datum/eldritch_knowledge/wax_mark,
		/datum/eldritch_knowledge/spell/wax_leak,
		/datum/eldritch_knowledge/wax_temper,
		/datum/eldritch_knowledge/spell/wax_procession,
		/datum/eldritch_knowledge/final_eldritch/wax_final,
	)

/datum/eldritch_knowledge/base_wax
	name = "Свеча без огня"
	summary = "Лепит кукол по чужим отпечаткам и колет их, отливает свечи из бумаги и бьёт веером воска за 1 Воск."
	details = list(
		"Нож и свеча на руне дают восковой клинок.",
		"Хватка в «Помощи» по вещи с отпечатками, ID или КПК лепит куклу: цель охоты сразу, иначе меню; отмена тратит Хватку.",
		"Держатся 2 куклы (у Кукольника 3), новая вытесняет старую; потерянную опознают по бирке, огонь и нулевой жезл её губят.",
		"Используйте куклу в руке: человек на вашем уровне чувствует укол и сторону, где кукла; перезарядка 30 секунд.",
		"Укол по прицелу: ноги - шаг вбок, рука - роняет вещь, голова - кружение, рот - немота на 3 секунды.",
		"Хватка по листу бумаги на полу отливает свечу за 1 Воск; из изнанки выходите к своей свече.",
	)
	role = HERETIC_ROLE_CRAFT
	ritual_hint = "Нет свечи? Положите лист бумаги на пол и коснитесь его Хваткой Мансуса: лист и 1 Воск превратятся в обычную свечу. Это доступно сразу после выбора пути."
	gain_text = "Свеча не горела. Она таяла от того, что видела."
	route = PATH_WAX
	required_atoms = list(/obj/item/kitchen/knife, /obj/item/candle)
	result_atoms = list(/obj/item/melee/sickly_blade/wax)
	combat_resource = 3
	combat_resource_max = 5
	combat_resource_name = "Воск"
	resource_rules = list(
		"Запас 3 из 5, после вознесения до 10; пока воска меньше 2, единица возвращается каждые 10 секунд.",
		"Единицу раз в 6 секунд даёт попадание по живому разумному врагу: клинок, Хватка, волна, оттиск, процессия, метка.",
		"Животные и союзники воск не дают; новое дело пути даёт единицу.",
		"Волна, оттиск и отливка свечи стоят 1, оболочка, процессия и Слепок - 2.",
		"Смерть гасит свечи и обнуляет запас; куклы остаются.",
	)
	combat_resource_action = /obj/effect/proc_holder/spell/self/heretic_wax/release
	grasp_visual = /obj/effect/temp_visual/heretic_wax/grasp
	grasp_sound = 'modular_bluemoon/sound/heretic/wax_grasp.ogg'
	grasp_catchphrase = "VA'SKAS TI'RPSTA"
	var/mob/living/wax_body
	var/list/datum/status_effect/heretic_wax/effects = list()
	var/list/datum/status_effect/eldritch/wax/marks = list()
	var/list/obj/effect/temp_visual/heretic_wax/visuals = list()
	var/ascension_active = FALSE
	var/datum/status_effect/heretic_wax/effigy/active_effigy
	var/list/obj/item/candle/anchor_candles = list()
	var/list/obj/item/heretic_wax_puppet/puppets = list()
	var/list/datum/status_effect/heretic_wax_melting/meltings = list()
	var/datum/status_effect/heretic_wax_leak/leak
	var/obj/structure/heretic_wax_likeness/likeness
	var/wax_failure
	/// Подсказки, которые еретик уже видел: каждая показывается один раз.
	var/list/taught_hints = list()
	COOLDOWN_DECLARE(wax_recovery)
	COOLDOWN_DECLARE(wax_harvest)

/datum/eldritch_knowledge/base_wax/on_body_gain(mob/living/user)
	if(!user?.mind || wax_body == user)
		return
	if(wax_body)
		on_body_lose(wax_body)
	wax_body = user
	RegisterSignal(user, COMSIG_PARENT_QDELETING, PROC_REF(on_body_deleted))
	grant_combat_power(user)
	update_temper()
	COOLDOWN_START(src, wax_recovery, HERETIC_WAX_RECOVERY)

/datum/eldritch_knowledge/base_wax/on_body_lose(mob/living/user)
	if(wax_body)
		UnregisterSignal(wax_body, COMSIG_PARENT_QDELETING)
	clear_wax()
	wax_body = null
	ascension_active = FALSE
	update_anchor_marks()
	combat_resource = 0
	remove_combat_power()
	notify_resource_changed()

/datum/eldritch_knowledge/base_wax/proc/on_body_deleted(datum/source)
	SIGNAL_HANDLER
	on_body_lose(wax_body)

/datum/eldritch_knowledge/base_wax/on_death(mob/user)
	clear_wax()
	combat_resource = 0
	COOLDOWN_START(src, wax_recovery, HERETIC_WAX_RECOVERY)
	notify_resource_changed()

/datum/eldritch_knowledge/base_wax/Destroy()
	on_body_lose(wax_body)
	for(var/obj/item/candle/candle as anything in anchor_candles.Copy())
		release_anchor(candle)
	for(var/obj/item/heretic_wax_puppet/puppet as anything in puppets.Copy())
		qdel(puppet)
	puppets.Cut()
	return ..()

/// Короткая подсказка при первом знакомстве с приёмом: каждая показывается один раз за роль.
/datum/eldritch_knowledge/base_wax/proc/teach(mob/living/user, key, message)
	if(!user || (key in taught_hints))
		return FALSE
	taught_hints += key
	to_chat(user, span_notice("Подсказка Воска: [message]"))
	return TRUE

/datum/eldritch_knowledge/base_wax/proc/clear_wax()
	QDEL_LIST(effects)
	QDEL_LIST(marks)
	QDEL_LIST(visuals)
	QDEL_LIST(meltings)
	QDEL_NULL(leak)
	QDEL_NULL(likeness)

/datum/eldritch_knowledge/base_wax/proc/clear_knowledge_effects(datum/eldritch_knowledge/required)
	for(var/datum/status_effect/heretic_wax/effect as anything in effects.Copy())
		if(effect.knowledge_ref?.resolve() == required)
			qdel(effect)

/datum/eldritch_knowledge/base_wax/proc/can_use(mob/living/user, allow_incapacitated = FALSE, ignore_grab = FALSE, ignore_leak = FALSE)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return !QDELETED(src) && user && user == wax_body && (ignore_leak || !leak) && user.stat != DEAD && (allow_incapacitated || !heretic_incapacitated(user, ignore_grab)) && isturf(user.loc) && heretic?.selected_path == PATH_WAX && !heretic.role_removed && heretic.get_knowledge(type) == src

/datum/eldritch_knowledge/base_wax/proc/line_clear(atom/start, atom/target, distance = HERETIC_WAX_RANGE)
	var/turf/origin = get_turf(start)
	var/turf/destination = get_turf(target)
	if(!origin || !destination || origin.z != destination.z || get_dist(origin, destination) > distance)
		return FALSE
	var/turf/previous
	for(var/turf/tile as anything in get_line(origin, destination))
		if(!heretic_line_tile_open(tile))
			return FALSE
		if(previous && previous.x != tile.x && previous.y != tile.y)
			if(!heretic_line_tile_open(locate(previous.x, tile.y, tile.z)) || !heretic_line_tile_open(locate(tile.x, previous.y, tile.z)))
				return FALSE
		previous = tile
	return TRUE

/datum/eldritch_knowledge/base_wax/proc/puppet_limit()
	return subpath_is(HERETIC_SUBPATH_WAX_PUPPETEER) ? HERETIC_WAX_PUPPETEER_PUPPET_LIMIT : HERETIC_WAX_PUPPET_LIMIT

/datum/eldritch_knowledge/base_wax/proc/sleep_range()
	return subpath_is(HERETIC_SUBPATH_WAX_PUPPETEER) ? HERETIC_WAX_PUPPETEER_SLEEP_RANGE : HERETIC_WAX_PUPPET_SLEEP_RANGE

/datum/eldritch_knowledge/base_wax/proc/anchor_limit()
	return subpath_is(HERETIC_SUBPATH_WAX_CHANDLER) ? HERETIC_WAX_CHANDLER_ANCHORS : HERETIC_WAX_PHYLACTERY_ANCHORS

/datum/eldritch_knowledge/base_wax/proc/leak_duration()
	return subpath_is(HERETIC_SUBPATH_WAX_CHANDLER) ? HERETIC_WAX_CHANDLER_LEAK_DURATION : HERETIC_WAX_LEAK_DURATION

/// Свечи, что держат жизнь вознёсшегося: только последние отлитые, даже если Свечник держит больше.
/datum/eldritch_knowledge/base_wax/proc/phylactery_candles()
	var/count = length(anchor_candles)
	return count > HERETIC_WAX_PHYLACTERY_ANCHORS ? anchor_candles.Copy(count - HERETIC_WAX_PHYLACTERY_ANCHORS + 1) : anchor_candles.Copy()

/datum/eldritch_knowledge/base_wax/proc/add_anchor(obj/item/candle/candle)
	while(length(anchor_candles) >= anchor_limit())
		release_anchor(anchor_candles[1])
	anchor_candles += candle
	RegisterSignal(candle, COMSIG_PARENT_QDELETING, PROC_REF(on_anchor_deleted))
	RegisterSignal(candle, COMSIG_PARENT_EXAMINE, PROC_REF(on_anchor_examine))
	RegisterSignal(candle, COMSIG_PARENT_ATTACKBY, PROC_REF(on_anchor_attacked))
	update_anchor_marks()

/datum/eldritch_knowledge/base_wax/proc/release_anchor(obj/item/candle/candle)
	anchor_candles -= candle
	UnregisterSignal(candle, list(COMSIG_PARENT_QDELETING, COMSIG_PARENT_EXAMINE, COMSIG_PARENT_ATTACKBY))
	candle.remove_filter(HERETIC_WAX_ANCHOR_FILTER)
	snuff_anchor(candle)

/datum/eldritch_knowledge/base_wax/proc/trim_anchors()
	while(length(anchor_candles) > anchor_limit())
		release_anchor(anchor_candles[1])
	update_anchor_marks()

/datum/eldritch_knowledge/base_wax/proc/mark_anchor(obj/item/candle/candle)
	if(!ascension_active || !(candle in phylactery_candles()))
		candle.remove_filter(HERETIC_WAX_ANCHOR_FILTER)
		snuff_anchor(candle)
	else if(!candle.get_filter(HERETIC_WAX_ANCHOR_FILTER))
		candle.add_filter(HERETIC_WAX_ANCHOR_FILTER, 2, outline_filter(1, HERETIC_WAX_COLOR))
		light_anchor(candle, candle.get_filter(HERETIC_WAX_ANCHOR_FILTER), HERETIC_WAX_COLOR)

/datum/eldritch_knowledge/base_wax/proc/update_anchor_marks()
	for(var/obj/item/candle/candle as anything in anchor_candles)
		mark_anchor(candle)

/datum/eldritch_knowledge/base_wax/proc/on_anchor_deleted(obj/item/candle/source)
	SIGNAL_HANDLER
	release_anchor(source)

/datum/eldritch_knowledge/base_wax/proc/on_anchor_examine(obj/item/candle/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(!(source in phylactery_candles()) || !ascension_active)
		if(subpath_is(HERETIC_SUBPATH_WAX_CHANDLER))
			examine_list += span_notice("Свеча из бледного воска не горит, но фитиль у неё тёплый. Разбить её можно любым ударом, огнём или нулевым жезлом.")
		return
	examine_list += span_warning("Бледный воск этой свечи держит жизнь вознёсшегося еретика: упав в крит или умерев, он поднимется у неё. Свеча действует, только пока стоит на полу или столе внутри станции: в руках, в ящике, под шкафом или другим плотным предметом, на решётке, в космосе или снаружи под открытым небом она ничего не держит. Разбейте её любым ударом, зажигалкой или нулевым жезлом, прежде чем его валить.")

/datum/eldritch_knowledge/base_wax/proc/on_anchor_attacked(obj/item/candle/source, obj/item/weapon, mob/living/user, params)
	SIGNAL_HANDLER
	var/fragile = (ascension_active && (source in phylactery_candles())) || subpath_is(HERETIC_SUBPATH_WAX_CHANDLER)
	if(!fragile || user == wax_body || (weapon.force <= 0 && !weapon.get_temperature() && !istype(weapon, /obj/item/nullrod)))
		return NONE
	source.visible_message(span_warning("[user] разбивает восковую свечу, и бледный воск рассыпается крошкой."))
	heretic_wax_sound(source, "break", 50, TRUE)
	qdel(source)
	return COMPONENT_NO_AFTERATTACK

/datum/eldritch_knowledge/base_wax/proc/anchor_spot_valid(turf/place)
	var/area/place_area = get_area(place)
	if(!isopenturf(place) || place.density || isgroundlessturf(place) || !is_station_level(place.z) || !place_area || place_area.considered_hull_exterior || place_area.outdoors)
		return FALSE
	for(var/obj/thing in place)
		if(thing.density && !(thing.flags_1 & ON_BORDER_1) && !istype(thing, /obj/structure/table))
			return FALSE
	return TRUE

/datum/eldritch_knowledge/base_wax/proc/anchor_holds(obj/item/candle/candle, turf/center)
	return center && isturf(candle.loc) && candle.z == center.z && anchor_spot_valid(candle.loc)

/datum/eldritch_knowledge/base_wax/proc/nearest_anchor(atom/origin)
	var/turf/center = get_turf(origin)
	var/best_distance = INFINITY
	for(var/obj/item/candle/candle as anything in phylactery_candles())
		if(!anchor_holds(candle, center) || get_dist(center, candle) >= best_distance || teleport_blocked(origin, center, candle))
			continue
		best_distance = get_dist(center, candle)
		. = candle

/// Протечь и возвращение к свече не идут из зон, закрытых для телепортации, и в них, и не уносят того, кого держит на месте.
/datum/eldritch_knowledge/base_wax/proc/teleport_blocked(atom/mover, atom/origin, atom/destination)
	if(HAS_TRAIT(mover, TRAIT_NO_TELEPORT))
		return TRUE
	for(var/atom/place as anything in list(origin, destination))
		var/area/place_area = get_area(place)
		if(!place_area || (place_area.area_flags & NOTELEPORT))
			return TRUE
	return FALSE

/datum/eldritch_knowledge/base_wax/proc/count_anchors(atom/origin)
	. = 0
	var/turf/center = get_turf(origin)
	for(var/obj/item/candle/candle as anything in phylactery_candles())
		if(anchor_holds(candle, center))
			.++

/datum/eldritch_knowledge/base_wax/proc/tile_open(turf/tile)
	return isopenturf(tile) && !tile.is_blocked_turf(exclude_mobs = TRUE)

/// Оболочка, которую сейчас выбросит «Снять печать» в «Разоружении».
/datum/eldritch_knowledge/base_wax/proc/releasable_shell(mob/living/user)
	var/datum/status_effect/heretic_wax/shell/shell = user?.has_status_effect(/datum/status_effect/heretic_wax/shell)
	return (!QDELETED(shell) && shell.wax_ref?.resolve() == src && shell.capacity > 0) ? shell : null

/datum/eldritch_knowledge/base_wax/get_combat_resource_data()
	var/list/data = ..()
	data["name"] = (wax_body?.a_intent == INTENT_DISARM && releasable_shell(wax_body)) ? "Воск: выброс оболочки" : "Воск: волна"
	return data

/datum/eldritch_knowledge/base_wax/combat_resource_state()
	var/datum/status_effect/heretic_wax/shell/shell = wax_body?.has_status_effect(/datum/status_effect/heretic_wax/shell)
	. = "Кукол: [length(puppets)] из [puppet_limit()]. "
	if(wax_body?.a_intent != INTENT_DISARM)
		. += "Сейчас «Снять печать» выпускает волну за 1 воск в трёх клетках перед вами. В намерении «Разоружить» вместо неё расходуется оболочка, если она на вас."
	else if(releasable_shell(wax_body))
		. += "Сейчас «Снять печать» расходует оставшуюся оболочку и её лечение, создавая веер в пяти клетках. Чтобы выпустить обычную волну за 1 воск, смените намерение «Разоружить»."
	else
		. += "Оболочки нет, поэтому «Снять печать» и в «Разоружении» выпустит обычную волну за 1 воск."
	. += " Оболочка: [shell?.capacity || 0] защиты."
	if(!QDELETED(active_effigy) && !QDELETED(active_effigy.effigy))
		. += " Двойник: [active_effigy.owner.real_name], осталось [active_effigy.effigy.obj_integrity] переносимого урона и [round(max(0, active_effigy.duration - world.time) / (1 SECONDS), 0.1)] с. Бейте его своим восковым клинком."
	var/datum/antagonist/heretic/heretic = IS_HERETIC(wax_body)
	var/datum/eldritch_knowledge/final_eldritch/wax_final/final_knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/final_eldritch/wax_final)
	if(ascension_active && final_knowledge)
		var/cooldown_left = COOLDOWN_TIMELEFT(final_knowledge, phylactery_cooldown)
		. += " Филактерия: свечей на этом уровне [count_anchors(wax_body)] из [HERETIC_WAX_PHYLACTERY_ANCHORS], [cooldown_left ? "остынет через [DisplayTimeText(cooldown_left)]" : "готова"]."

/datum/eldritch_knowledge/base_wax/on_life(mob/user)
	if(user && user == wax_body)
		var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
		heretic?.update_combat_resource_alert(FALSE, user)
	if(!can_use(user) || !COOLDOWN_FINISHED(src, wax_recovery))
		return
	if(ascension_active || combat_resource < HERETIC_WAX_SHELL_COST)
		gain_combat_resource()
	COOLDOWN_START(src, wax_recovery, ascension_active ? 4 SECONDS : HERETIC_WAX_RECOVERY)

/datum/eldritch_knowledge/base_wax/proc/harvest(mob/living/user, mob/living/target, ignore_leak = FALSE)
	if(!can_use(user, ignore_leak = ignore_leak) || !target?.mind || target.mob_size < MOB_SIZE_HUMAN || !heretic_can_affect(user, target, chargecost = 0) || !COOLDOWN_FINISHED(src, wax_harvest))
		return FALSE
	gain_combat_resource()
	COOLDOWN_START(src, wax_harvest, HERETIC_WAX_HARVEST)
	return TRUE

/datum/eldritch_knowledge/base_wax/on_mark_detonated(mob/living/user, mob/living/target)
	harvest(user, target)

/datum/eldritch_knowledge/base_wax/on_eldritch_blade(atom/target, mob/user, proximity_flag, click_parameters)
	if(proximity_flag && isliving(target) && isturf(target.loc))
		harvest(user, target)

/datum/eldritch_knowledge/base_wax/proc/update_temper(ignore_temper = FALSE)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(wax_body)
	var/datum/eldritch_knowledge/wax_temper/temper = heretic?.get_knowledge(/datum/eldritch_knowledge/wax_temper)
	combat_resource_max = ascension_active ? HERETIC_WAX_ASCENDED_CAPACITY : !ignore_temper && !QDELETED(temper) ? temper.passive_values[temper.passive_level] : initial(combat_resource_max)
	combat_resource = min(combat_resource, combat_resource_max)
	notify_resource_changed()

/datum/eldritch_knowledge/base_wax/proc/seal(mob/living/victim, ignore_leak = FALSE)
	if(!can_use(wax_body, ignore_leak = ignore_leak) || !isturf(victim?.loc) || !heretic_can_affect(wax_body, victim, chargecost = 0))
		return null
	return victim.apply_status_effect(/datum/status_effect/heretic_wax/seal, src, src)

/datum/eldritch_knowledge/base_wax/proc/hinder(mob/living/victim, datum/eldritch_knowledge/required, ignore_leak = FALSE)
	if(!can_use(wax_body, ignore_leak = ignore_leak) || !isturf(victim?.loc) || !heretic_can_affect(wax_body, victim, chargecost = 0))
		return null
	return victim.apply_status_effect(/datum/status_effect/heretic_wax/clinging, src, required || src)

/datum/eldritch_knowledge/base_wax/proc/spend_wax(amount = 1)
	if(spend_combat_resource(amount))
		return TRUE
	wax_failure = "Нужно [amount] ед. ресурса «[combat_resource_name]»; сейчас [combat_resource]."
	return FALSE

/datum/eldritch_knowledge/base_wax/proc/release(mob/living/user, consume_shell = FALSE)
	wax_failure = null
	if(!can_use(user))
		return FALSE
	var/release_range = HERETIC_WAX_RELEASE_RANGE
	var/damage = 18
	var/datum/status_effect/heretic_wax/shell/shell = consume_shell ? releasable_shell(user) : null
	if(consume_shell && !shell)
		consume_shell = FALSE
		if(combat_resource < 1)
			wax_failure = "Оболочки для выброса нет, а обычной волне нужен 1 Воск; сейчас [combat_resource]. Оболочку на [HERETIC_WAX_SHELL_COST] Воска даёт «Погребальная оболочка»."
			return FALSE
		to_chat(user, span_notice("Оболочки нет, поэтому вместо выброса вышла обычная волна за 1 Воск."))
	if(consume_shell)
		damage = min(HERETIC_WAX_SHELL_RELEASE_LIMIT, shell.capacity * HERETIC_WAX_SHELL_RELEASE_FRACTION)
		release_range = HERETIC_WAX_RANGE
		qdel(shell)
		user.visible_message(span_danger("[user] срывает погребальную оболочку и выбрасывает её осколки перед собой!"))
	else if(!spend_wax())
		return FALSE
	var/list/directions = list(user.dir, turn(user.dir, 45), turn(user.dir, -45))
	for(var/turf/tile in range(release_range, user))
		if(tile == get_turf(user) || !(get_dir(user, tile) in directions) || !line_clear(user, tile, release_range))
			continue
		new /obj/effect/temp_visual/heretic_wax/burst(tile, src)
		for(var/mob/living/victim in tile)
			if(!heretic_can_affect(user, victim))
				continue
			victim.adjustBruteLoss(damage)
			if(!can_use(user))
				return TRUE
			if(QDELETED(victim) || consume_shell)
				continue
			victim.adjustStaminaLoss(20)
			seal(victim)
			hinder(victim)
			harvest(user, victim)
	heretic_wax_sound(user, "cast", 60, TRUE)
	return TRUE

/datum/eldritch_knowledge/base_wax/proc/raise_shell(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/required = heretic?.get_knowledge(/datum/eldritch_knowledge/spell/wax_shell)
	var/datum/status_effect/heretic_wax/shell/old_shell = user.has_status_effect(/datum/status_effect/heretic_wax/shell)
	wax_failure = null
	if(!can_use(user) || QDELETED(required) || !spend_wax(HERETIC_WAX_SHELL_COST))
		return FALSE
	QDEL_NULL(old_shell)
	user.apply_status_effect(/datum/status_effect/heretic_wax/shell, src, required)
	heretic_wax_sound(user, "shell", 55, TRUE)
	lesson_event("shell", user)
	teach(user, "shell", "в намерении «Разоружить» «Снять печать» выбросит оболочку веером на [HERETIC_WAX_RANGE] клеток, а канделябр в руке переплавит принятые ею удары разумных врагов в лечение.")
	return TRUE

/// Тройной фитиль: оболочка, разбитая ударами, облепляет осколками всех врагов вплотную.
/datum/eldritch_knowledge/base_wax/proc/shatter_shell(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/wax_temper/temper = heretic?.get_knowledge(/datum/eldritch_knowledge/wax_temper)
	if(QDELETED(temper) || !can_use(user))
		return FALSE
	. = FALSE
	for(var/mob/living/victim in range(HERETIC_WAX_SHATTER_RANGE, user))
		if(victim == user || !line_clear(user, victim, HERETIC_WAX_SHATTER_RANGE) || !heretic_can_affect(user, victim, chargecost = 0))
			continue
		seal(victim)
		hinder(victim, temper)
		new /obj/effect/temp_visual/heretic_wax/burst(get_turf(victim), src)
		log_combat(user, victim, "облепляет осколками разбитой оболочки")
		. = TRUE
	if(.)
		user.visible_message(span_danger("Восковая оболочка [user] лопается, и липкие осколки облепляют всех вокруг!"))

/// free_source - знание, которое снимает оттиск бесплатно (взрыв метки): без цены, с малым уроном, печать идёт только на крепость двойника.
/datum/eldritch_knowledge/base_wax/proc/imprint(mob/living/user, mob/living/victim, datum/eldritch_knowledge/free_source)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/required = free_source || heretic?.get_knowledge(/datum/eldritch_knowledge/spell/wax_imprint)
	if(!can_use(user) || QDELETED(required) || !isturf(victim?.loc) || !line_clear(user, victim) || !heretic_can_affect(user, victim, chargecost = 0) || (!free_source && combat_resource < 1))
		return FALSE
	if(!free_source)
		if(!heretic_can_affect(user, victim))
			return FALSE
		spend_combat_resource()
	var/datum/status_effect/heretic_wax/seal/sealed = victim.has_status_effect(/datum/status_effect/heretic_wax/seal)
	var/damage = free_source ? HERETIC_WAX_MARK_DAMAGE : HERETIC_WAX_IMPRINT_DAMAGE
	var/effigy_capacity = HERETIC_WAX_EFFIGY_CAPACITY
	if(sealed?.wax_ref?.resolve() == src)
		effigy_capacity = HERETIC_WAX_EFFIGY_SEALED_CAPACITY
		if(!free_source)
			damage += 12
			victim.adjustStaminaLoss(25)
		qdel(sealed)
	victim.adjustBruteLoss(damage)
	if(!can_use(user) || QDELETED(victim))
		return TRUE
	harvest(user, victim)
	hinder(victim, required)
	QDEL_NULL(active_effigy)
	if(heretic_can_affect(user, victim, chargecost = 0))
		active_effigy = victim.apply_status_effect(/datum/status_effect/heretic_wax/effigy, src, required, effigy_capacity)
	notify_resource_changed()
	new /obj/effect/temp_visual/heretic_wax/burst(get_turf(victim), src)
	heretic_wax_sound(victim, "impact", 55, TRUE)
	lesson_event("imprint", victim, effigy_capacity == HERETIC_WAX_EFFIGY_SEALED_CAPACITY)
	return TRUE

/datum/eldritch_knowledge/base_wax/proc/procession(mob/living/user, crown = FALSE)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/required = crown ? heretic?.get_knowledge(/datum/eldritch_knowledge/final_eldritch/wax_final) : heretic?.get_knowledge(/datum/eldritch_knowledge/spell/wax_procession)
	wax_failure = null
	if(!can_use(user) || QDELETED(required) || (crown && !ascension_active) || user.has_status_effect(/datum/status_effect/heretic_wax/procession) || (!crown && !spend_wax(2)))
		return FALSE
	var/datum/status_effect/heretic_wax/procession/procession = user.apply_status_effect(/datum/status_effect/heretic_wax/procession, src, required, crown)
	procession?.tick()
	if(crown)
		GLOB.heretic_sky.event(required)
	if(crown)
		playsound(user, 'modular_bluemoon/sound/heretic/wax_ascend.ogg', 65, TRUE)
	else
		heretic_wax_sound(user, "procession", HERETIC_WAX_PROCESSION_VOLUME, TRUE)
	return TRUE

/datum/eldritch_knowledge/base_wax/on_mansus_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	grasp_failure_reason = null
	if(!can_use(user) || QDELETED(target) || !proximity_flag)
		return FALSE
	if(istype(target, /obj/item/paper))
		return isturf(target.loc) && user.Adjacent(target) && cast_candle(user, target)
	if(user.a_intent != INTENT_HELP || !isitem(target) || istype(target, /obj/item/melee/touch_attack))
		return FALSE
	if(!puppet_source_reachable(user, target))
		return FALSE
	return make_puppet(user, target)

/datum/eldritch_knowledge/base_wax/proc/cast_candle(mob/living/user, obj/item/paper/paper)
	if(GLOB.heretic_ritual_reservations[paper])
		to_chat(user, span_warning("Этот лист уже используется в обряде."))
		return FALSE
	if(!spend_combat_resource(1))
		to_chat(user, span_warning("Для отливки свечи нужен 1 Воск. Запас постепенно восстановится сам."))
		return FALSE
	add_anchor(new /obj/item/candle(get_turf(paper)))
	new /obj/effect/temp_visual/heretic_wax/grasp(get_turf(paper), src)
	heretic_wax_sound(paper, "wick", 40, TRUE)
	user.visible_message(span_warning("[user] сворачивает бумагу в фитиль и покрывает его бледным воском."), span_notice("Вы отливаете свечу, расходуя лист бумаги и 1 Воск."))
	if(ascension_active)
		to_chat(user, span_eldritch("Свеча держит вашу жизнь, пока стоит на полу или столе внутри станции. В счёт идут [HERETIC_WAX_PHYLACTERY_ANCHORS] последние отлитые свечи."))
	qdel(paper)
	return TRUE

/datum/eldritch_knowledge/base_wax/proc/puppet_models(atom/source, mob/living/user)
	. = list()
	var/owner_name = heretic_wax_item_owner(source)
	if(!length(source.fingerprints) && !owner_name)
		return
	for(var/mob/living/carbon/human/candidate as anything in GLOB.human_list)
		if(QDELETED(candidate) || candidate == user || candidate.stat == DEAD || !candidate.mind || !candidate.dna || IS_HERETIC(candidate) || IS_HERETIC_MONSTER(candidate))
			continue
		var/print = md5(candidate.dna.uni_identity)
		if(LAZYACCESS(source.fingerprints, print) || (owner_name && candidate.real_name == owner_name))
			.[print] = candidate

/// Имя владельца на личной вещи: кукла по ней лепится так же, как по отпечаткам.
/proc/heretic_wax_item_owner(atom/item)
	if(istype(item, /obj/item/card/id))
		var/obj/item/card/id/card = item
		return card.registered_name
	if(istype(item, /obj/item/modular_computer))
		var/obj/item/modular_computer/computer = item
		return computer.saved_identification
	return null

/datum/eldritch_knowledge/base_wax/proc/puppet_of(mob/living/model)
	for(var/obj/item/heretic_wax_puppet/puppet as anything in puppets)
		if(puppet.model_ref?.resolve() == model)
			return puppet
	return null

/// Кого можно слепить с вещи, по порядку: цель охоты, новые для дела люди, уже засчитанные; print -> подпись в меню.
/datum/eldritch_knowledge/base_wax/proc/puppet_options(obj/item/source, mob/living/user, datum/antagonist/heretic/heretic)
	. = list()
	var/list/models = puppet_models(source, user)
	if(!length(models))
		grasp_failure_reason = "На [source] нет отпечатков или имени живого человека с разумом: свои отпечатки и имя не годятся."
		return
	var/list/hunted = list()
	var/list/fresh = list()
	var/list/counted = list()
	var/wait_reason
	for(var/print in models)
		var/mob/living/carbon/human/candidate = models[print]
		if(puppet_of(candidate))
			continue
		var/countable = heretic.deed && !(print in heretic.deed.counted_keys)
		if(candidate.mind && candidate.mind == heretic.hunt_target)
			hunted[print] = "[candidate.real_name] - цель охоты"
		else if(!countable)
			counted[print] = "[candidate.real_name] - уже в деле"
		else if(heretic.deed_wait_reason(print))
			wait_reason ||= heretic.deed_wait_reason(print)
		else
			fresh[print] = "[candidate.real_name] - новое лицо для дела"
	. = hunted + fresh + counted
	if(!length(.))
		grasp_failure_reason = wait_reason || "Куклы всех, чьи отпечатки есть на [source], уже у вас."

/// Меню нужно, когда выбирать есть из кого и первой не идёт цель охоты.
/datum/eldritch_knowledge/base_wax/proc/puppet_menu_needed(mob/living/user, list/options, list/models, datum/antagonist/heretic/heretic)
	var/mob/living/carbon/human/first_model = models[options[1]]
	return length(options) > 1 && user.client && !(first_model.mind && first_model.mind == heretic.hunt_target)

/// Цель охоты лепится сразу, из нескольких других игрок выбирает в круговом меню.
/datum/eldritch_knowledge/base_wax/proc/choose_puppet_print(mob/living/user, obj/item/source, list/options, list/models, datum/antagonist/heretic/heretic)
	if(!puppet_menu_needed(user, options, models, heretic))
		return options[1]
	var/list/choices = list()
	var/list/prints_by_label = list()
	for(var/print in options)
		choices[options[print]] = image(icon = HERETIC_WAX_ITEMS_ICON, icon_state = "wax_puppet")
		prints_by_label[options[print]] = print
	var/label = show_radial_menu(user, source.loc == user ? user : source, choices, custom_check = CALLBACK(src, PROC_REF(puppet_source_reachable), user, source), require_near = TRUE, tooltips = TRUE)
	return label ? prints_by_label[label] : null

/// Хватка уже раскрыла в меню чужие отпечатки: без куклы она всё равно уходит.
/datum/eldritch_knowledge/base_wax/proc/puppet_menu_wasted(mob/living/user, menu, reason)
	if(!menu)
		grasp_failure_reason = reason
		return FALSE
	to_chat(user, span_warning("[reason] Хватка ушла в воск впустую."))
	return TRUE

/datum/eldritch_knowledge/base_wax/proc/puppet_source_reachable(mob/living/user, obj/item/source)
	return can_use(user) && !QDELETED(source) && (source.loc == user || (isturf(source.loc) && user.Adjacent(source)))

/datum/eldritch_knowledge/base_wax/proc/make_puppet(mob/living/user, obj/item/source)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!heretic || istype(source, /obj/item/heretic_wax_puppet))
		return FALSE
	var/list/options = puppet_options(source, user, heretic)
	if(!length(options))
		return FALSE
	var/list/models = puppet_models(source, user)
	var/menu = puppet_menu_needed(user, options, models, heretic)
	var/print = choose_puppet_print(user, source, options, models, heretic)
	if(!print)
		return puppet_menu_wasted(user, menu, "Кукла не выбрана.")
	// Меню ждёт игрока: за это время вещь, человек или пауза дела могли измениться.
	options = puppet_options(source, user, heretic)
	if(!(print in options) || !puppet_source_reachable(user, source))
		return puppet_menu_wasted(user, menu, grasp_failure_reason || "Пока вы выбирали, вещь или человек стали недоступны.")
	var/mob/living/carbon/human/model = puppet_models(source, user)[print]
	var/fresh = heretic.deed && !(print in heretic.deed.counted_keys)
	while(length(puppets) >= puppet_limit())
		var/obj/item/heretic_wax_puppet/oldest = puppets[1]
		puppets -= oldest
		log_game("[key_name(user)] теряет восковую куклу [oldest.model_name]: её вытеснила новая.")
		qdel(oldest)
	var/turf/place = get_turf(source)
	var/obj/item/heretic_wax_puppet/puppet = new(place, model)
	var/by_prints = LAZYACCESS(source.fingerprints, print)
	puppet.AddComponent(/datum/component/heretic_craft, src, HERETIC_WAX_PUPPET_CRAFT, "Восковая кукла с биркой «[model.real_name]»: её слепили [by_prints ? "по чужим отпечаткам пальцев" : "по чужой вещи с именем"].")
	puppets += puppet
	user.put_in_hands(puppet)
	new /obj/effect/temp_visual/heretic_wax/grasp(place, src)
	user.visible_message(span_warning("[user] сминает в ладони комок бледного воска, и тот принимает форму маленькой фигурки."), span_eldritch("Воск запомнил отпечатки [model.real_name]: кукла у вас в руках. Кукол: [length(puppets)] из [puppet_limit()]."))
	log_game("[key_name(user)] лепит восковую куклу [key_name(model)] по [by_prints ? "отпечаткам" : "имени"] на [source] ([source.type]) в [AREACOORD(place)].")
	if(fresh)
		heretic.advance_deed(print, place)
	teach(user, "puppet", "используйте куклу в руке, чтобы уколоть человека по зоне прицела. «Растопить куклу» сама достанет её из сумки, с пояса или с пола рядом. Бирку с именем видят все, огонь куклу губит.")
	notify_resource_changed()
	lesson_event("puppet", model)
	return TRUE

/datum/eldritch_knowledge/base_wax/on_craft_removed(atom/crafted, craft_id)
	if(craft_id != HERETIC_WAX_PUPPET_CRAFT)
		return
	puppets -= crafted
	if(!QDELETED(crafted))
		qdel(crafted)
	notify_resource_changed()

/datum/eldritch_knowledge/base_wax/proc/prick(mob/living/user, obj/item/heretic_wax_puppet/puppet)
	wax_failure = null
	if(!can_use(user) || !(puppet in puppets) || !user.is_holding(puppet))
		wax_failure = "Держите свою куклу в руке и оставайтесь в своём теле еретика."
		return FALSE
	if(!COOLDOWN_FINISHED(puppet, prick_cooldown))
		wax_failure = "Воск ещё не остыл: ещё [heretic_capture_seconds_left(puppet.prick_cooldown)] с."
		return FALSE
	var/mob/living/carbon/human/model = puppet.model_ref?.resolve()
	if(QDELETED(model) || model.stat == DEAD)
		wax_failure = "Кукла молчит: того, чьи отпечатки в воске, нет среди живых."
		return FALSE
	var/turf/here = get_turf(user)
	var/turf/there = get_turf(model)
	if(!here || !there || here.z != there.z)
		wax_failure = "Кукла не дотягивается: [model.real_name] не на вашем уровне."
		return FALSE
	if(!heretic_can_affect(user, model, chargecost = 0))
		wax_failure = "Кукла холодна: [model.real_name] под защитой от магии."
		return FALSE
	COOLDOWN_START(puppet, prick_cooldown, HERETIC_WAX_PUPPET_PRICK_COOLDOWN)
	var/zone = user.zone_selected
	var/feeling = prick_zone(model, zone)
	to_chat(model, span_warning("[feeling] У самого уха кто-то шепчет: «Ты у меня в ладонях». [heretic_wax_puppet_hint(model, puppet)]"))
	to_chat(user, span_eldritch("Вы колете куклу [heretic_wax_prick_place(zone)], и [model.real_name] вздрагивает от укола."))
	if(zone == BODY_ZONE_CHEST && subpath_is(HERETIC_SUBPATH_WAX_PUPPETEER))
		user.apply_status_effect(/datum/status_effect/heretic_lead, model, HERETIC_WAX_PUPPETEER_LEAD_TIME, "Нить куклы", "Нить от куклы тянется к [model.real_name]")
		to_chat(user, span_eldritch("От иглы в груди куклы тянется нить: [DisplayTimeText(HERETIC_WAX_PUPPETEER_LEAD_TIME)] вы чуете, в какой стороне [model.real_name] и далеко ли."))
	new /obj/effect/temp_visual/heretic_wax/prick(get_turf(model), src)
	new /obj/effect/temp_visual/heretic_wax/prick(here, src)
	heretic_wax_sound(model, "prick", 30, TRUE, SILENCED_SOUND_EXTRARANGE)
	model.playsound_local(get_turf(model), heretic_wax_sound(null, "whisper", 0), 45, FALSE)
	user.playsound_local(here, heretic_wax_sound(null, "prick", 0), 35, TRUE)
	log_game("[key_name(user)] колет восковую куклу [key_name(model)] в [zone].")
	return TRUE

/// Укол действует по зоне прицела; возвращает, что почувствовал человек.
/datum/eldritch_knowledge/base_wax/proc/prick_zone(mob/living/carbon/human/model, zone)
	switch(zone)
		if(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
			heretic_wax_stumble(model)
			return "Иглой колет в ногу, и вас уводит в сторону."
		if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)
			var/obj/item/held = model.get_active_held_item()
			if(held && model.dropItemToGround(held))
				return "Иглой колет в запястье, пальцы разжимаются, и [held.name] падает на пол."
			return "Иглой колет в запястье, и пальцы сводит."
		if(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_EYES)
			model.apply_status_effect(/datum/status_effect/heretic_wax_prick/dizzy)
			return "Иглой колет в висок, и голова идёт кругом."
		if(BODY_ZONE_PRECISE_MOUTH)
			model.apply_status_effect(/datum/status_effect/heretic_wax_prick/hush)
			return "Иглой колет в губы, и язык немеет."
	return "Кожу колет тонкой иглой."

/proc/heretic_wax_prick_place(zone)
	switch(zone)
		if(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
			return "в ногу"
		if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)
			return "в руку"
		if(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_EYES)
			return "в голову"
		if(BODY_ZONE_PRECISE_MOUTH)
			return "в губы"
	return "в грудь"

/// Шаг вслепую на соседнюю клетку с твёрдым полом.
/proc/heretic_wax_stumble(mob/living/victim)
	if(!isturf(victim.loc) || victim.buckled || victim.anchored)
		return FALSE
	for(var/direction in shuffle(GLOB.cardinals.Copy()))
		var/turf/step = get_step(victim, direction)
		if(!isopenturf(step) || isgroundlessturf(step) || istype(step, /turf/open/lava) || istype(step, /turf/open/chasm) || step.is_blocked_turf(exclude_mobs = TRUE))
			continue
		if(victim.Move(step, direction))
			return TRUE
	return FALSE

/// Уколотый чувствует, в какой стороне его кукла и далеко ли она.
/proc/heretic_wax_puppet_hint(mob/living/victim, obj/item/heretic_wax_puppet/puppet)
	var/turf/here = get_turf(victim)
	var/turf/there = get_turf(puppet)
	if(!here || !there || here.z != there.z)
		return ""
	var/distance = get_dist(here, there)
	if(distance <= 1)
		return "Чужие пальцы сжимают вашу восковую копию где-то совсем рядом."
	var/how_far = distance <= HERETIC_WAX_HINT_NEAR ? "близко" : (distance <= HERETIC_WAX_HINT_FAR ? "неподалёку" : "далеко")
	return "Чужие пальцы сжимают вашу восковую копию [how_far], на [dir2text_ru(get_dir(here, there))]е."

/datum/status_effect/heretic_wax_prick
	id = "heretic_wax_prick"
	duration = HERETIC_WAX_PRICK_DAZE
	tick_interval = -1
	status_type = STATUS_EFFECT_REFRESH
	alert_type = null

/datum/status_effect/heretic_wax_prick/dizzy
	id = "heretic_wax_prick_dizzy"
	alert_type = /atom/movable/screen/alert/status_effect/heretic_wax_prick/dizzy

/datum/status_effect/heretic_wax_prick/dizzy/on_apply()
	owner.Dizzy(HERETIC_WAX_PRICK_DIZZINESS)
	return ..()

/datum/status_effect/heretic_wax_prick/dizzy/on_remove()
	owner.set_dizziness(max(0, owner.dizziness - HERETIC_WAX_PRICK_DIZZINESS))
	return ..()

/datum/status_effect/heretic_wax_prick/hush
	id = "heretic_wax_prick_hush"
	alert_type = /atom/movable/screen/alert/status_effect/heretic_wax_prick/hush
	examine_text = span_warning("SUBJECTPRONOUN беззвучно шевелит онемевшими губами.")

/datum/status_effect/heretic_wax_prick/hush/on_apply()
	ADD_TRAIT(owner, TRAIT_MUTE, id)
	return ..()

/datum/status_effect/heretic_wax_prick/hush/on_remove()
	REMOVE_TRAIT(owner, TRAIT_MUTE, id)
	return ..()

/atom/movable/screen/alert/status_effect/heretic_wax_prick
	name = "Укол куклы"
	desc = "Еретик колет иглой вашу восковую куклу."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "wax_pricked"

/atom/movable/screen/alert/status_effect/heretic_wax_prick/dizzy
	name = "Игла в висок"
	desc = "Еретик уколол вашу восковую куклу в голову: 3 секунды голова идёт кругом. Кукла у него в руках - найдите его, пока он не уколол снова."

/atom/movable/screen/alert/status_effect/heretic_wax_prick/hush
	name = "Игла в губы"
	desc = "Еретик уколол вашу восковую куклу в губы: 3 секунды вы не можете говорить. Кукла у него в руках - найдите его, пока он не уколол снова."

/// Кукла при еретике: в руках, на поясе, в карманах и сумках или на соседней клетке.
/datum/eldritch_knowledge/base_wax/proc/puppet_within_reach(mob/living/user, obj/item/heretic_wax_puppet/puppet)
	if(QDELETED(puppet))
		return FALSE
	if(isturf(puppet.loc))
		return user.Adjacent(puppet)
	var/atom/holder = puppet.loc
	while(holder && !isturf(holder))
		if(holder == user)
			return TRUE
		holder = holder.loc
	return FALSE

/// Куклы для Сна по порядку: кукла цели охоты в руке, затем при себе, затем остальные так же.
/datum/eldritch_knowledge/base_wax/proc/sleep_puppets(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/list/ranks = list(list(), list(), list(), list())
	for(var/obj/item/heretic_wax_puppet/puppet as anything in puppets)
		if(!puppet_within_reach(user, puppet))
			continue
		var/mob/living/model = puppet.model_ref?.resolve()
		var/hunted = model?.mind && model.mind == heretic?.hunt_target
		var/list/rank = ranks[(hunted ? 1 : 3) + (user.is_holding(puppet) ? 0 : 1)]
		rank += puppet
	. = list()
	for(var/list/rank as anything in ranks)
		. += rank

/datum/eldritch_knowledge/base_wax/proc/find_sleep_puppet(mob/living/user)
	wax_failure = null
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/required = heretic?.get_knowledge(/datum/eldritch_knowledge/spell/wax_puppet_sleep)
	if(!can_use(user) || QDELETED(required))
		wax_failure = "Способность недоступна вашему пути или текущему телу."
		return null
	var/list/candidates = sleep_puppets(user)
	if(!length(candidates))
		wax_failure = length(puppets) ? "Ваших кукол нет при вас: держите куклу в руке, на поясе, в кармане или сумке либо встаньте рядом с ней." : "У вас нет восковой куклы: слепите её Хваткой в «Помощи» по вещи с отпечатками, ID-карте или КПК человека."
		return null
	for(var/obj/item/heretic_wax_puppet/puppet as anything in candidates)
		var/reason = puppet_model_block_reason(user, puppet)
		if(!reason)
			return puppet
		wax_failure ||= reason
	return null

/datum/eldritch_knowledge/base_wax/proc/puppet_sleep_block_reason(mob/living/user)
	return find_sleep_puppet(user) ? null : wax_failure

/datum/eldritch_knowledge/base_wax/proc/puppet_model_block_reason(mob/living/user, obj/item/heretic_wax_puppet/puppet)
	var/mob/living/carbon/human/model = puppet.model_ref?.resolve()
	var/reason = heretic_capture_block_reason(user, model, HERETIC_WAX_CAPTURE)
	if(reason)
		return reason
	var/turf/here = get_turf(user)
	var/turf/there = get_turf(model)
	if(!here || !there || here.z != there.z || get_dist(here, there) > sleep_range())
		return "[model.real_name] должен быть на вашем уровне не дальше [sleep_range()] клеток."
	if(model.has_status_effect(/datum/status_effect/heretic_wax_melting))
		return "Кукла [model.real_name] уже тает."
	if(heretic_wax_doused(model))
		return "Вода на коже или в крови [model.real_name] не даёт воску растаять."
	return null

/// Достаёт куклу в свободную руку: таять она может только в руке.
/datum/eldritch_knowledge/base_wax/proc/take_puppet(mob/living/user, obj/item/heretic_wax_puppet/puppet)
	if(!length(user.get_empty_held_indexes()))
		wax_failure = "Освободите руку: кукла [puppet.model_name] при вас, но таять она может только в руке."
		return FALSE
	if(puppet.loc == user && !user.temporarilyRemoveItemFromInventory(puppet))
		wax_failure = "Кукла [puppet.model_name] не снимается. Возьмите её в руку сами."
		return FALSE
	if(!user.put_in_hands(puppet))
		wax_failure = "Куклу [puppet.model_name] не удалось взять в руку."
		return FALSE
	to_chat(user, span_notice("Вы достаёте восковую куклу [puppet.model_name]."))
	return TRUE

/// Первая по порядку годная кукла, которую можно взять в руку: кукла в сумке при занятых руках уступает кукле в руке.
/datum/eldritch_knowledge/base_wax/proc/ready_sleep_puppet(mob/living/user)
	if(!find_sleep_puppet(user))
		return null
	var/take_failure
	for(var/obj/item/heretic_wax_puppet/puppet as anything in sleep_puppets(user))
		if(puppet_model_block_reason(user, puppet))
			continue
		if(user.is_holding(puppet))
			return puppet
		if(length(user.get_empty_held_indexes()) && take_puppet(user, puppet))
			return puppet
		take_failure ||= length(user.get_empty_held_indexes()) ? wax_failure : "Освободите руку: кукла [puppet.model_name] при вас, но таять она может только в руке."
	wax_failure = take_failure
	return null

/datum/eldritch_knowledge/base_wax/proc/melt_puppet(mob/living/user)
	var/obj/item/heretic_wax_puppet/puppet = ready_sleep_puppet(user)
	if(!puppet)
		return FALSE
	var/mob/living/carbon/human/model = puppet.model_ref.resolve()
	if(!model.apply_status_effect(/datum/status_effect/heretic_wax_melting, src, puppet))
		wax_failure = "Кукла не поддалась жару."
		return FALSE
	user.visible_message(span_warning("[user] сжимает в ладони восковую куклу, и та начинает оплывать."), span_eldritch("Кукла [model.real_name] тает: держите её [HERETIC_WAX_PUPPET_SLEEP_CHANNEL / (1 SECONDS)] секунд."))
	log_combat(user, model, "растапливает восковую куклу")
	return TRUE

/datum/eldritch_knowledge/base_wax/proc/dollhouse_block_reason(mob/living/user, obj/item/heretic_wax_puppet/puppet)
	if(!can_use(user) || QDELETED(puppet) || !(puppet in puppets) || !user.is_holding(puppet))
		return "Держите свою куклу в руке и оставайтесь в своём теле еретика."
	var/mob/living/carbon/human/model = puppet.model_ref?.resolve()
	var/datum/status_effect/heretic_capture_knockout/knockout = puppet.doll_sleep
	if(QDELETED(model) || QDELETED(knockout) || knockout.owner != model || !model.IsSleeping())
		return "Кукольный дом закрыт: [puppet.model_name] уже не спит от этой куклы."
	var/turf/here = get_turf(user)
	var/turf/there = get_turf(model)
	if(!here || !there || here.z != there.z || get_dist(here, there) > sleep_range())
		return "[model.real_name] должен быть на вашем уровне не дальше [sleep_range()] клеток."
	return null

/datum/eldritch_knowledge/base_wax/proc/dollhouse_holds(mob/living/user, obj/item/heretic_wax_puppet/puppet)
	return !dollhouse_block_reason(user, puppet)

/// Полный сон - только цели охоты, остальных кукла валит в короткую дрёму.
/datum/eldritch_knowledge/base_wax/proc/doll_sleep_time(mob/living/user, mob/living/sleeper)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return (sleeper.mind && sleeper.mind == heretic?.hunt_target) ? HERETIC_WAX_PUPPET_SLEEP_TIME : HERETIC_WAX_PUPPET_DOZE_TIME

/datum/eldritch_knowledge/base_wax/proc/doll_sleep_notice(mob/living/user, mob/living/sleeper)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(sleeper.mind && sleeper.mind == heretic?.hunt_target)
		return "[sleeper.real_name] спит. Используйте куклу в руке: пока длится сон, за [replacetext("[HERETIC_WAX_DOLLHOUSE_TIME / (1 SECONDS)]", ".", ",")] секунды она утянет цель охоты в изнанку. К пробуждению кукла треснет."
	return "[sleeper.real_name] задремал на [HERETIC_WAX_PUPPET_DOZE_TIME / (1 SECONDS)] секунды: полный сон кукла даёт только над целью охоты. К пробуждению кукла треснет."

/// Кукла, пока её человек спит, утягивает спящую цель охоты в изнанку и рассыпается.
/datum/eldritch_knowledge/base_wax/proc/pull_into_dollhouse(mob/living/user, obj/item/heretic_wax_puppet/puppet)
	wax_failure = dollhouse_block_reason(user, puppet)
	if(wax_failure)
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/mob/living/carbon/human/model = puppet.model_ref.resolve()
	if(!heretic?.pocket_pull(user, model, get_turf(model), HERETIC_WAX_DOLLHOUSE_TIME, CALLBACK(src, PROC_REF(dollhouse_holds), user, puppet), "Воск на коже [model] оплывает, и спящего утягивает в крошечную дверцу."))
		return FALSE
	log_combat(user, model, "утягивает в кукольный дом")
	puppet.crack()
	return TRUE

/datum/eldritch_knowledge/base_wax/pocket_exits(mob/living/user)
	. = list()
	for(var/obj/item/candle/candle as anything in anchor_candles)
		if(isturf(candle.loc))
			heretic_add_pocket_exit(., "Свеча - [get_area_name(candle, TRUE)]", heretic_pocket_landing(get_turf(candle)))

/datum/eldritch_knowledge/base_wax/proc/start_leak(mob/living/user)
	wax_failure = heretic_containment_reason(user)
	if(wax_failure)
		return FALSE
	if(leak)
		wax_failure = "Вы уже растеклись воском."
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/required = heretic?.get_knowledge(/datum/eldritch_knowledge/spell/wax_leak)
	if(!can_use(user, ignore_grab = TRUE) || QDELETED(required))
		wax_failure = "Протечь недоступна: нужно изучить её, быть в сознании, на полу и в своём теле еретика."
		return FALSE
	user.remove_status_effect(/datum/status_effect/heretic_wax_glide)
	if(!user.apply_status_effect(/datum/status_effect/heretic_wax_leak, src))
		wax_failure = "Воск не растёкся."
		return FALSE
	log_game("[key_name(user)] растекается лужицей воска в [AREACOORD(user)].")
	return TRUE

/proc/heretic_wax_doused(mob/living/victim)
	return victim.fire_stacks < 0 || victim.reagents?.has_reagent(/datum/reagent/water) || victim.reagents?.has_reagent(/datum/reagent/water/holywater)

/datum/heretic_deed/wax
	next_step = "В намерении «Помощь» коснитесь Хваткой Мансуса предмета с отпечатками, ID-карты или КПК человека, которого ещё нет в деле."
	name = "Восковые куклы"
	desc = "Лепите Хваткой Мансуса в намерении «Помощь» кукол по чужим отпечаткам пальцев на предметах или по ID-карте и КПК с именем владельца. Каждый человек засчитывается один раз."
	craft_wait_place = "куклу нового человека"
	craft_wait = "не слепить"
	hint = "Кружки, инструменты, ручки и оружие хранят отпечатки тех, кто их держал, а ID-карта и КПК - имя владельца; бумага идёт на свечи. Держатся 2 куклы (у Кукольника 3), новая вытесняет самую старую. Потерянную куклу экипаж узнает по бирке, огонь или нулевой жезл её уничтожают."
	trace_name = "wax seal"
	trace_desc = "Бледный воск застыл в форме ладони с шестью пальцами."
	trace_state = "trace_wax"

/datum/status_effect/heretic_wax
	id = "heretic_wax"
	duration = 12 SECONDS
	tick_interval = -1
	status_type = STATUS_EFFECT_REPLACE
	alert_type = null
	on_remove_on_mob_delete = TRUE
	var/datum/weakref/wax_ref
	var/datum/weakref/knowledge_ref
	var/mutable_appearance/wax_overlay
	var/overlay_state

/datum/status_effect/heretic_wax/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_wax/wax, datum/eldritch_knowledge/required)
	wax_ref = WEAKREF(wax)
	knowledge_ref = WEAKREF(required)
	return ..()

/datum/status_effect/heretic_wax/on_apply()
	if(!..())
		return FALSE
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	var/datum/eldritch_knowledge/required = knowledge_ref?.resolve()
	if(QDELETED(wax) || QDELETED(required) || !wax.can_use(wax.wax_body, ignore_leak = TRUE))
		return FALSE
	wax.effects += src
	RegisterSignal(required, COMSIG_PARENT_QDELETING, PROC_REF(on_knowledge_deleted))
	if(overlay_state)
		RegisterSignal(owner, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(update_overlay))
		wax_overlay = mutable_appearance('modular_bluemoon/icons/obj/heretic_wax_effects.dmi', overlay_state, ABOVE_MOB_LAYER)
		wax_overlay.pixel_x = HERETIC_WAX_EFFECT_SHIFT
		wax_overlay.pixel_y = HERETIC_WAX_EFFECT_SHIFT
		owner.update_icon()
	return TRUE

/datum/status_effect/heretic_wax/proc/on_knowledge_deleted(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/status_effect/heretic_wax/proc/update_overlay(atom/source, list/overlays)
	SIGNAL_HANDLER
	if(wax_overlay)
		overlays += wax_overlay

/datum/status_effect/heretic_wax/on_remove()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	wax?.effects.Remove(src)
	var/datum/eldritch_knowledge/required = knowledge_ref?.resolve()
	if(required)
		UnregisterSignal(required, COMSIG_PARENT_QDELETING)
	UnregisterSignal(owner, COMSIG_ATOM_UPDATE_OVERLAYS)
	wax_overlay = null
	owner.update_icon()
	return ..()

/datum/status_effect/heretic_wax/be_replaced()
	on_remove()
	return ..()

/datum/status_effect/heretic_wax/seal
	id = "heretic_wax_seal"
	overlay_state = "wax_seal"
	alert_type = /atom/movable/screen/alert/status_effect/heretic_wax_seal

/datum/status_effect/heretic_wax/clinging
	id = "heretic_wax_clinging"
	duration = 2 SECONDS
	overlay_state = "wax_cling"
	alert_type = /atom/movable/screen/alert/status_effect/heretic_wax_clinging

/datum/status_effect/heretic_wax/clinging/on_apply()
	if(!..())
		return FALSE
	owner.add_movespeed_modifier(/datum/movespeed_modifier/heretic_wax_clinging)
	return TRUE

/datum/status_effect/heretic_wax/clinging/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_wax_clinging)
	return ..()

/datum/movespeed_modifier/heretic_wax_clinging
	multiplicative_slowdown = 0.6

/atom/movable/screen/alert/status_effect/heretic_wax_clinging
	name = "Липкий воск"
	desc = "Воск сковывает ваши движения на 2 секунды. Новое попадание волной, оттиском, двойником или процессией обновляет замедление."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "wax_clinging"

/datum/status_effect/heretic_wax/effigy
	id = "heretic_wax_effigy"
	duration = 8 SECONDS
	tick_interval = 0.5 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/heretic_wax_effigy
	var/obj/structure/heretic_wax_effigy/effigy
	var/effigy_capacity

/datum/status_effect/heretic_wax/effigy/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_wax/wax, datum/eldritch_knowledge/required, capacity)
	effigy_capacity = capacity
	return ..(new_owner, wax, required)

/datum/status_effect/heretic_wax/effigy/on_apply()
	if(!..())
		return FALSE
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref.resolve()
	var/direction = get_dir(wax.wax_body, owner)
	var/turf/position = get_step(wax.wax_body, direction)
	if(position == get_turf(owner) || !wax.tile_open(position))
		position = null
		for(var/side in list(turn(direction, 90), turn(direction, -90), turn(direction, 180)))
			var/turf/spot = get_step(wax.wax_body, side)
			if(spot && wax.tile_open(spot))
				position = spot
				break
		position ||= get_turf(wax.wax_body)
	effigy = new(position, src, effigy_capacity)
	to_chat(wax.wax_body, span_eldritch("Рядом с вами появился золотистый двойник [owner.real_name]. Бейте его своим восковым клинком: до [HERETIC_WAX_EFFIGY_HIT_LIMIT] урона за удар, всего [effigy_capacity], в течение 8 секунд. Сохраняйте открытую линию к цели в пяти клетках."))
	to_chat(owner, span_userdanger("Рядом с еретиком застыл ваш восковой двойник! Его клинок может ранить и замедлить вас через оттиск. Разбейте двойника, скройтесь за преградой или отойдите дальше пяти клеток от него или еретика!"))
	owner.add_filter(HERETIC_WAX_EFFIGY_LINK_FILTER, HERETIC_WAX_EFFIGY_LINK_PRIORITY, outline_filter(1, HERETIC_WAX_COLOR))
	animate(owner.get_filter(HERETIC_WAX_EFFIGY_LINK_FILTER), size = 2, time = HERETIC_WAX_EFFIGY_LINK_BREATH, easing = SINE_EASING, loop = -1)
	animate(size = 1, time = HERETIC_WAX_EFFIGY_LINK_BREATH, easing = SINE_EASING)
	return TRUE

/datum/status_effect/heretic_wax/effigy/proc/validate_link()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	return !QDELETED(src) && !QDELETED(effigy) && wax?.can_use(wax.wax_body) && isturf(owner?.loc) && owner.stat != DEAD && wax.line_clear(wax.wax_body, owner) && wax.line_clear(effigy, owner)

/datum/status_effect/heretic_wax/effigy/tick()
	if(!validate_link())
		qdel(src)

/datum/status_effect/heretic_wax/effigy/on_remove()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	if(wax?.active_effigy == src)
		wax.active_effigy = null
	if(effigy)
		effigy.effect_ref = null
	QDEL_NULL(effigy)
	owner.remove_filter(HERETIC_WAX_EFFIGY_LINK_FILTER)
	wax?.notify_resource_changed()
	return ..()

/atom/movable/screen/alert/status_effect/heretic_wax_effigy
	name = "Восковой двойник"
	desc = "Еретик может ранить вас клинком через восковой оттиск в течение 8 секунд. Попадание замедляет на 2 секунды. Разбейте двойника, перекройте связь стеной или отойдите дальше пяти клеток от него или еретика. Оттиск переносит ограниченный урон и расходуется при ударах; антимагия разрывает связь при попадании."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "wax_effigy"

/obj/structure/heretic_wax_effigy
	name = "wax effigy"
	desc = "Холодный воск повторяет чужую фигуру. Ритуальный клинок создателя переносит раны на оригинал и ненадолго замедляет его. Остальные могут разбить оттиск без вреда жертве; нулевой жезл гасит связь сразу."
	anchored = TRUE
	density = FALSE
	max_integrity = HERETIC_WAX_EFFIGY_CAPACITY
	var/datum/weakref/effect_ref
	var/crack_stage = 0
	var/mutable_appearance/crack_overlay
	var/shattered = FALSE

/obj/structure/heretic_wax_effigy/Initialize(mapload, datum/status_effect/heretic_wax/effigy/effect, capacity)
	. = ..()
	if(QDELETED(effect) || QDELETED(effect.owner))
		return INITIALIZE_HINT_QDEL
	effect_ref = WEAKREF(effect)
	appearance = effect.owner.appearance
	name = "wax effigy of [effect.owner.name]"
	desc = "Восковая копия [effect.owner.name], а не живой человек. [initial(desc)]"
	color = HERETIC_WAX_COLOR
	alpha = 200
	invisibility = 0
	mouse_opacity = MOUSE_OPACITY_OPAQUE
	set_light(1, 0.5, HERETIC_WAX_COLOR)
	max_integrity = capacity
	obj_integrity = capacity

/obj/structure/heretic_wax_effigy/examine(mob/user)
	. = ..()
	var/datum/status_effect/heretic_wax/effigy/effect = effect_ref?.resolve()
	if(effect?.owner)
		. += span_notice("Оттиск [effect.owner.real_name]: осталось [obj_integrity] переносимого урона и [round(max(0, effect.duration - world.time) / (1 SECONDS), 0.1)] с. Один удар воскового клинка переносит не больше [HERETIC_WAX_EFFIGY_HIT_LIMIT] урона.")
	if(crack_stage)
		. += span_notice("По воску бегут трещины: чем их больше, тем меньше урона он ещё перенесёт.")

/obj/structure/heretic_wax_effigy/take_damage(damage_amount, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, attack_dir, armour_penetration = 0)
	. = ..()
	if(!. || QDELETED(src))
		return
	heretic_vfx_burst(src, /particles/heretic_ascension/wax/chip, HERETIC_WAX_CHIP_TIME, FALSE)
	update_cracks()

/// Трещины проступают по израсходованному запасу двойника.
/obj/structure/heretic_wax_effigy/proc/update_cracks()
	var/stage = 0
	for(var/step in 1 to HERETIC_WAX_CRACK_STAGES)
		if(obj_integrity <= max_integrity * (1 - step / (HERETIC_WAX_CRACK_STAGES + 1)))
			stage = step
	if(stage == crack_stage)
		return
	crack_stage = stage
	if(crack_overlay)
		cut_overlay(crack_overlay)
		crack_overlay = null
	if(!crack_stage)
		return
	crack_overlay = mutable_appearance(HERETIC_WAX_ITEMS_ICON, "wax_crack_[crack_stage]")
	crack_overlay.appearance_flags = RESET_COLOR | KEEP_APART
	add_overlay(crack_overlay)

/obj/structure/heretic_wax_effigy/obj_destruction(damage_flag)
	shatter()
	return ..()

/obj/structure/heretic_wax_effigy/proc/shatter()
	shattered = TRUE
	heretic_vfx_burst(src, /particles/heretic_ascension/wax/chip, HERETIC_WAX_CHIP_TIME, FALSE)
	heretic_wax_sound(src, "break", HERETIC_WAX_BREAK_VOLUME, TRUE)

/obj/structure/heretic_wax_effigy/attackby(obj/item/weapon, mob/living/user, params, attackchain_flags = NONE, damage_multiplier = 1)
	if(istype(weapon, /obj/item/nullrod))
		shatter()
		qdel(src)
		return
	var/datum/status_effect/heretic_wax/effigy/effect = effect_ref?.resolve()
	var/datum/eldritch_knowledge/base_wax/wax = effect?.wax_ref?.resolve()
	if(!istype(weapon, /obj/item/melee/sickly_blade/wax) || user != wax?.wax_body)
		return ..()
	if(!user.Adjacent(src) || !effect.validate_link())
		qdel(effect)
		return
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		return STOP_ATTACK_PROC_CHAIN
	weapon.ApplyAttackCooldown(user, src, attackchain_flags)
	var/mob/living/victim = effect.owner
	if(!heretic_can_affect(user, victim))
		qdel(effect)
		return
	var/damage = min(weapon.force, HERETIC_WAX_EFFIGY_HIT_LIMIT, obj_integrity)
	if(damage <= 0)
		return
	var/damage_before = victim.getBruteLoss()
	victim.adjustBruteLoss(damage)
	if(QDELETED(src) || QDELETED(effect) || QDELETED(victim))
		return
	if(victim.getBruteLoss() > damage_before)
		var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
		heretic?.advance_combat_deed(victim, PATH_WAX)
	wax.harvest(user, victim)
	wax.hinder(victim, effect.knowledge_ref?.resolve())
	log_combat(user, victim, "attacked through a wax effigy with", weapon)
	user.do_attack_animation(src)
	new /obj/effect/temp_visual/heretic_wax/burst(get_turf(victim), wax)
	heretic_wax_sound(src, "effigy", 55, TRUE)
	take_damage(damage, BRUTE, MELEE)
	wax.notify_resource_changed()
	return STOP_ATTACK_PROC_CHAIN

/obj/structure/heretic_wax_effigy/Destroy()
	if(!shattered && isturf(loc))
		new /obj/effect/temp_visual/heretic_wax_melt(loc, appearance)
	var/datum/status_effect/heretic_wax/effigy/effect = effect_ref?.resolve()
	if(effect)
		effect.effigy = null
		qdel(effect)
	effect_ref = null
	return ..()

/atom/movable/screen/alert/status_effect/heretic_wax_seal
	name = "Восковая печать"
	desc = "На вас застыл воск. Снятие оттиска усилится на 12 ушибов и 25 выносливости, а двойник сможет перенести 45 урона вместо 30. Печать исчезнет через 12 секунд."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "wax_sealed"

/datum/status_effect/heretic_wax/attended
	var/list/obj/structure/heretic_wax_candle/candles = list()

/datum/status_effect/heretic_wax/attended/on_apply()
	if(!..())
		return FALSE
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(follow_owner))
	return TRUE

/// Свеча с pixel_y выше нуля идёт за спиной и ложится под фигуру.
/datum/status_effect/heretic_wax/attended/proc/add_candle(offset_x = 0, offset_y = 0)
	var/obj/structure/heretic_wax_candle/candle = new(get_turf(owner), src)
	candle.pixel_x = offset_x
	candle.base_pixel_y = offset_y
	candle.pixel_y = offset_y
	if(offset_y > 0)
		candle.layer = BELOW_MOB_LAYER
	candles += candle
	candle.rise_from_floor()
	return candle

/datum/status_effect/heretic_wax/attended/proc/follow_owner(atom/movable/source, atom/old_location, direction, forced)
	SIGNAL_HANDLER
	if(!isturf(owner.loc) || !isturf(old_location) || old_location.z != owner.z || get_dist(old_location, owner) > 1)
		qdel(src)
		return
	for(var/obj/structure/heretic_wax_candle/candle as anything in candles.Copy())
		candle.forceMove(get_turf(owner))

/datum/status_effect/heretic_wax/attended/proc/candle_lost(obj/structure/heretic_wax_candle/candle)
	candles -= candle
	if(!length(candles))
		qdel(src)

/datum/status_effect/heretic_wax/attended/on_remove()
	UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)
	for(var/obj/structure/heretic_wax_candle/candle as anything in candles)
		candle.effect_ref = null
	QDEL_LIST(candles)
	return ..()

/datum/status_effect/heretic_wax/shell
	parent_type = /datum/status_effect/heretic_wax/attended
	id = "heretic_wax_shell"
	duration = 20 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/heretic_wax_shell
	overlay_state = "wax_shell"
	var/capacity = HERETIC_WAX_SHELL_CAPACITY
	var/absorbed_hostile = 0

/datum/status_effect/heretic_wax/shell/on_apply()
	if(!..())
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(owner)
	var/datum/eldritch_knowledge/wax_temper/temper = heretic?.get_knowledge(/datum/eldritch_knowledge/wax_temper)
	if(temper)
		capacity += 10 * temper.passive_level
	add_candle()
	RegisterSignal(owner, COMSIG_LIVING_RUN_BLOCK, PROC_REF(absorb_attack))
	owner.add_movespeed_modifier(/datum/movespeed_modifier/heretic_wax_shell)
	to_chat(owner, span_notice("Оболочка примет [capacity] урона. Свечу у ваших ног можно разбить; телепортация гасит её."))
	return TRUE

/datum/status_effect/heretic_wax/shell/proc/absorb_attack(mob/living/source, real_attack, atom/object, damage, attack_text, attack_type, armour_penetration, mob/living/attacker, def_zone, list/return_list, attack_direction)
	SIGNAL_HANDLER
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	if(!real_attack || return_list?[HERETIC_BLOCK_ABSORBED] || capacity <= 0 || !length(candles) || !wax?.can_use(source, allow_incapacitated = TRUE) || !(attack_type & (ATTACK_TYPE_MELEE | ATTACK_TYPE_UNARMED | ATTACK_TYPE_PROJECTILE | ATTACK_TYPE_THROWN)))
		return BLOCK_NONE
	if(istype(object, /obj/item/nullrod))
		qdel(src)
		return BLOCK_NONE
	var/damage_type = BRUTE
	if(istype(object, /obj/item/projectile))
		var/obj/item/projectile/projectile = object
		damage_type = projectile.damage_type
	else if(damage == 0 && (attack_type & ATTACK_TYPE_MELEE))
		damage = return_list?[BLOCK_CONTEXT_DAMAGE]
		damage_type = return_list?[BLOCK_CONTEXT_DAMAGE_TYPE]
	else if(isitem(object))
		var/obj/item/weapon = object
		damage_type = weapon.damtype
	if(!damage || damage <= 0)
		return BLOCK_NONE
	var/remaining_damage = max(0, block_calculate_resultant_damage(damage, return_list))
	var/absorbed = min(capacity, remaining_damage)
	if(absorbed <= 0)
		return BLOCK_NONE
	capacity -= absorbed
	if((damage_type == BRUTE || damage_type == BURN) && isliving(attacker) && attacker.mind && attacker.mob_size >= MOB_SIZE_HUMAN && heretic_can_affect(source, attacker, chargecost = 0))
		absorbed_hostile += absorbed
	var/final_damage = remaining_damage - absorbed
	return_list[BLOCK_RETURN_SET_DAMAGE_TO] = final_damage
	return_list[BLOCK_RETURN_MITIGATION_PERCENT] = 100 * (1 - final_damage / damage)
	if(final_damage <= 0)
		return_list[HERETIC_BLOCK_ABSORBED] = TRUE
	if(capacity <= 0)
		source.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_wax_shell)
		wax_overlay.alpha = 90
		source.update_icon()
		heretic_wax_sound(source, "break", HERETIC_WAX_BREAK_VOLUME, TRUE)
		wax.shatter_shell(source)
	else
		heretic_wax_sound(source, "absorb", 40, TRUE)
	return BLOCK_SHOULD_CHANGE_DAMAGE | (final_damage <= 0 ? BLOCK_SUCCESS : BLOCK_NONE)

/datum/status_effect/heretic_wax/shell/on_remove()
	UnregisterSignal(owner, COMSIG_LIVING_RUN_BLOCK)
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_wax_shell)
	return ..()

/datum/movespeed_modifier/heretic_wax_shell
	multiplicative_slowdown = 0.2

/atom/movable/screen/alert/status_effect/heretic_wax_shell
	name = "Восковая оболочка"
	desc = "20 секунд оболочка принимает удары, пули и броски на себя, лишний урон проходит; в ней вы чуть медленнее. Свечу у ваших ног можно разбить, нулевой жезл и телепортация гасят оболочку."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "wax_shell"

/datum/status_effect/heretic_wax/procession
	parent_type = /datum/status_effect/heretic_wax/attended
	id = "heretic_wax_procession"
	duration = 7 SECONDS
	tick_interval = 2 SECONDS
	overlay_state = "wax_procession"
	var/crown = FALSE
	var/pulses = 0

/datum/status_effect/heretic_wax/procession/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_wax/wax, datum/eldritch_knowledge/required, ascended = FALSE)
	crown = ascended
	duration = crown ? 11 SECONDS : 7 SECONDS
	return ..(new_owner, wax, required)

/datum/status_effect/heretic_wax/procession/on_apply()
	if(!..())
		return FALSE
	for(var/list/place as anything in candle_places())
		add_candle(place[1], place[2])
	return TRUE

/// Свечи по бокам и за спиной, а не стеной у ног: (сдвиг по x, сдвиг по y), первая гаснет первой.
/datum/status_effect/heretic_wax/procession/proc/candle_places()
	if(crown)
		return list(list(-13, 0), list(13, 0), list(-7, 8), list(7, 8), list(0, 11))
	return list(list(-12, 0), list(12, 0), list(0, 9))

/datum/status_effect/heretic_wax/procession/tick()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	if(!wax?.can_use(owner, ignore_leak = crown) || !length(candles) || (crown && !wax.ascension_active))
		qdel(src)
		return
	for(var/turf/tile in range(2, owner))
		if(!wax.line_clear(owner, tile, 2))
			continue
		new /obj/effect/temp_visual/heretic_wax/burst(tile, wax)
		for(var/mob/living/victim in tile)
			if(!heretic_can_affect(owner, victim))
				continue
			victim.adjustBruteLoss(crown ? 18 : 14)
			if(QDELETED(src) || !wax.can_use(owner, ignore_leak = crown))
				return
			if(QDELETED(victim))
				continue
			victim.adjustStaminaLoss(crown ? 15 : 10)
			wax.seal(victim, crown)
			wax.hinder(victim, knowledge_ref?.resolve(), crown)
			wax.harvest(owner, victim, crown)
	heretic_wax_sound(owner, "pulse", 50, TRUE)
	var/mob/living/bearer = owner
	var/crowned = crown
	pulses++
	var/first = pulses == 1
	qdel(candles[1])
	if(crowned)
		heretic_wax_crown_pulse(bearer, first)

/obj/structure/heretic_wax_candle
	name = "funeral candle"
	desc = "Бледная свеча движется за своим хозяином. Разбейте её, чтобы оборвать восковую защиту или сократить процессию. Нулевой жезл гасит её сразу."
	icon = 'modular_bluemoon/icons/obj/heretic_wax.dmi'
	icon_state = "wax_candle"
	anchored = TRUE
	density = FALSE
	max_integrity = 25
	layer = ABOVE_MOB_LAYER
	var/datum/weakref/effect_ref

/obj/structure/heretic_wax_candle/Initialize(mapload, datum/status_effect/heretic_wax/attended/effect)
	. = ..()
	if(!effect)
		return INITIALIZE_HINT_QDEL
	effect_ref = WEAKREF(effect)
	set_light(2, 1, "#eacfa1")

/obj/structure/heretic_wax_candle/attackby(obj/item/weapon, mob/living/user, params)
	if(istype(weapon, /obj/item/nullrod))
		heretic_wax_sound(src, "break", HERETIC_WAX_BREAK_VOLUME, TRUE)
		qdel(src)
		return TRUE
	return ..()

/obj/structure/heretic_wax_candle/obj_destruction(damage_flag)
	heretic_wax_sound(src, "break", HERETIC_WAX_BREAK_VOLUME, TRUE)
	return ..()

/obj/structure/heretic_wax_candle/Moved(atom/old_location, direction, forced = FALSE)
	. = ..()
	var/datum/status_effect/heretic_wax/attended/effect = effect_ref?.resolve()
	if(effect && loc != get_turf(effect.owner))
		qdel(src)

/obj/structure/heretic_wax_candle/Destroy()
	var/datum/status_effect/heretic_wax/attended/effect = effect_ref?.resolve()
	effect_ref = null
	if(!QDELETED(effect))
		effect.candle_lost(src)
	if(isturf(loc))
		new /obj/effect/temp_visual/heretic_wax_melt(loc, appearance)
	return ..()

/datum/status_effect/eldritch/wax
	id = "wax_mark"
	mark_name = "Метка Воска"
	mark_alert_state = "sigil_wax"
	effect_sprite_icon = 'modular_bluemoon/icons/obj/heretic_wax_effects.dmi'
	effect_sprite = "wax_mark"
	effect_sprite_layer = ABOVE_MOB_LAYER
	detonation_sound = 'modular_bluemoon/sound/heretic/wax_impact.ogg'
	detonation_visual = /obj/effect/temp_visual/heretic_wax/burst
	var/datum/weakref/wax_ref
	var/datum/weakref/knowledge_ref

/datum/status_effect/eldritch/wax/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_wax/wax)
	wax_ref = WEAKREF(wax)
	return ..()

/datum/status_effect/eldritch/wax/on_apply()
	// Лист эффектов Воска 64x64: метку нужно сдвинуть к центру цели до того, как она ляжет оверлеем.
	marked_underlay.pixel_x = HERETIC_WAX_EFFECT_SHIFT
	marked_underlay.pixel_y = HERETIC_WAX_EFFECT_SHIFT
	if(!..())
		return FALSE
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(wax?.wax_body)
	var/datum/eldritch_knowledge/required = heretic?.get_knowledge(/datum/eldritch_knowledge/wax_mark)
	if(QDELETED(wax) || QDELETED(required))
		return FALSE
	knowledge_ref = WEAKREF(required)
	RegisterSignal(required, COMSIG_PARENT_QDELETING, PROC_REF(on_knowledge_deleted))
	wax.marks += src
	return TRUE

/datum/status_effect/eldritch/wax/proc/on_knowledge_deleted(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/status_effect/eldritch/wax/on_remove()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	wax?.marks.Remove(src)
	var/datum/eldritch_knowledge/required = knowledge_ref?.resolve()
	if(required)
		UnregisterSignal(required, COMSIG_PARENT_QDELETING)
	return ..()

/// Взрыв метки бесплатно снимает оттиск; если линии нет, бьёт и запечатывает, как прежде.
/datum/status_effect/eldritch/wax/on_effect()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	var/datum/eldritch_knowledge/required = knowledge_ref?.resolve()
	if(wax?.can_use(wax.wax_body) && !QDELETED(required) && heretic_can_affect(wax.wax_body, owner, chargecost = 0) && !wax.imprint(wax.wax_body, owner, required) && !QDELETED(owner))
		owner.adjustBruteLoss(HERETIC_WAX_MARK_DAMAGE)
		wax.seal(owner)
	return ..()

/obj/item/melee/sickly_blade/wax
	name = "votive kris"
	desc = "Волнистый ритуальный нож из оплывшего воска на латунной гарде-подсвечнике. На концах гарды и на острие дрожит холодный огонь, а по изгибам лезвия стекают тёплые капли."
	icon = 'modular_bluemoon/icons/obj/heretic_wax.dmi'
	icon_state = "wax_blade"
	item_state = "wax_blade"
	route = PATH_WAX
	mark_type = /datum/status_effect/eldritch/wax

/obj/item/heretic_path_relic/wax
	name = "mourner's candelabrum"
	desc = "Канделябр с холодными фитилями. Поглощает вашу оболочку без расхода воска и лечит до 25 ушибов и ожогов суммарно: половину урона, который оболочка действительно приняла от разумного врага. Перезарядка 20 секунд."
	icon = 'modular_bluemoon/icons/obj/heretic_wax.dmi'
	icon_state = "wax_relic"
	item_state = "wax_relic"
	lefthand_file = 'modular_bluemoon/icons/obj/heretic_relics_wax_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/obj/heretic_relics_wax_righthand.dmi'

/obj/item/heretic_path_relic/wax/attack_self(mob/living/user)
	return melt(user)

/obj/item/heretic_path_relic/wax/proc/melt(mob/living/user)
	if(!isliving(user))
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	var/datum/status_effect/heretic_wax/shell/shell = user.has_status_effect(/datum/status_effect/heretic_wax/shell)
	if(!authorized(user) || !wax?.can_use(user) || !COOLDOWN_FINISHED(src, relic_cooldown) || !shell || shell.wax_ref?.resolve() != wax || shell.absorbed_hostile <= 0 || user.getBruteLoss() + user.getFireLoss() <= 0)
		return FALSE
	var/healing = min(HERETIC_WAX_HEAL_LIMIT, shell.absorbed_hostile / 2)
	heretic_heal_pool(user, healing)
	qdel(shell)
	COOLDOWN_START(src, relic_cooldown, 20 SECONDS)
	new /obj/effect/temp_visual/heretic_wax/grasp(get_turf(user), wax)
	heretic_wax_sound(user, "heal", HERETIC_WAX_HEAL_VOLUME, TRUE)
	return TRUE

/obj/effect/temp_visual/heretic_wax
	icon = 'modular_bluemoon/icons/obj/heretic_wax_effects.dmi'
	icon_state = "wax_burst"
	duration = 0.6 SECONDS
	pixel_x = -16
	pixel_y = -16
	randomdir = FALSE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	layer = ABOVE_MOB_LAYER
	var/datum/weakref/wax_ref

/obj/effect/temp_visual/heretic_wax/Initialize(mapload, datum/eldritch_knowledge/base_wax/wax)
	if(!QDELETED(wax))
		wax_ref = WEAKREF(wax)
		wax.visuals += src
	return ..()

/obj/effect/temp_visual/heretic_wax/Destroy()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	wax?.visuals.Remove(src)
	wax_ref = null
	return ..()

/obj/effect/temp_visual/heretic_wax/grasp
	icon_state = "wax_grasp"

/obj/effect/temp_visual/heretic_wax/burst

/obj/effect/temp_visual/heretic_wax/prick
	icon = HERETIC_WAX_ITEMS_ICON
	icon_state = "wax_prick"
	duration = 0.5 SECONDS
	pixel_x = 0
	pixel_y = 0

/obj/item/heretic_wax_puppet
	name = "wax puppet"
	desc = "Маленькая фигурка из бледного воска с бумажной биркой на шее."
	icon = 'modular_bluemoon/icons/obj/heretic_wax.dmi'
	icon_state = "wax_puppet"
	item_state = "wax_puppet"
	lefthand_file = 'modular_bluemoon/icons/obj/heretic_relics_wax_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/obj/heretic_relics_wax_righthand.dmi'
	w_class = WEIGHT_CLASS_TINY
	var/datum/weakref/model_ref
	var/model_name
	/// Сон, который держит эта кукла: пока он идёт, кукла цела и открывает кукольный дом.
	var/datum/status_effect/heretic_capture_knockout/doll_sleep
	COOLDOWN_DECLARE(prick_cooldown)

/obj/item/heretic_wax_puppet/Initialize(mapload, mob/living/carbon/human/model)
	. = ..()
	if(!istype(model))
		return
	model_ref = WEAKREF(model)
	model_name = model.real_name
	name = "wax puppet ([model_name])"

/obj/item/heretic_wax_puppet/examine(mob/user)
	. = ..()
	if(model_name)
		. += span_notice("На бирке выведено: «[model_name]».")

/obj/item/heretic_wax_puppet/attack_self(mob/living/user)
	var/datum/component/heretic_craft/craft = heretic_craft_on(src, HERETIC_WAX_PUPPET_CRAFT)
	var/datum/eldritch_knowledge/base_wax/wax = craft?.owner_ref?.resolve()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!wax || heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax) != wax)
		to_chat(user, span_notice("Вы вертите в руках восковую куклу, но ничего не происходит."))
		return FALSE
	if(doll_sleep)
		if(!wax.pull_into_dollhouse(user, src) && wax.wax_failure)
			to_chat(user, span_warning(wax.wax_failure))
		return TRUE
	if(!wax.prick(user, src))
		to_chat(user, span_warning(wax.wax_failure))
		return FALSE
	return TRUE

/obj/item/heretic_wax_puppet/attackby(obj/item/weapon, mob/living/user, params)
	if(weapon.get_temperature())
		melt_away(user)
		return TRUE
	return ..()

/obj/item/heretic_wax_puppet/fire_act(exposed_temperature, exposed_volume)
	melt_away()

/obj/item/heretic_wax_puppet/proc/melt_away(mob/living/user)
	if(QDELETED(src))
		return
	visible_message(span_warning("[src] оплывает от жара и растекается бесформенной каплей воска."))
	heretic_wax_sound(src, "leak", HERETIC_WAX_SMALL_VOLUME, TRUE)
	log_game("[user ? key_name(user) : "Огонь"] растапливает восковую куклу [model_name || "без бирки"] в [AREACOORD(src)].")
	qdel(src)

/obj/item/heretic_wax_puppet/proc/bind_sleep(datum/status_effect/heretic_capture_knockout/knockout)
	if(QDELETED(knockout))
		crack()
		return
	doll_sleep = knockout
	RegisterSignal(knockout, COMSIG_PARENT_QDELETING, PROC_REF(on_sleep_ended))

/obj/item/heretic_wax_puppet/proc/on_sleep_ended(datum/source)
	SIGNAL_HANDLER
	doll_sleep = null
	crack()

/obj/item/heretic_wax_puppet/proc/crack()
	if(QDELETED(src))
		return
	visible_message(span_warning("[src] трескается и осыпается восковой крошкой."))
	heretic_wax_sound(src, "break", HERETIC_WAX_SMALL_VOLUME, TRUE)
	qdel(src)

/obj/item/heretic_wax_puppet/Destroy()
	if(doll_sleep)
		UnregisterSignal(doll_sleep, COMSIG_PARENT_QDELETING)
		doll_sleep = null
	model_ref = null
	return ..()

/datum/status_effect/heretic_wax_melting
	var/held_since = 0
	id = "heretic_wax_melting"
	duration = HERETIC_WAX_PUPPET_SLEEP_CHANNEL
	tick_interval = HERETIC_WAX_PUPPET_CHECK
	status_type = STATUS_EFFECT_UNIQUE
	on_remove_on_mob_delete = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/heretic_wax_melting
	examine_text = span_warning("SUBJECTPRONOUN обливается потом, от кожи поднимается пар. Вода или нулевой жезл остудят этот жар.")
	var/datum/weakref/wax_ref
	var/mob/living/caster
	var/obj/item/heretic_wax_puppet/puppet
	var/obj/effect/abstract/heretic_particle_holder/steam
	var/applied = FALSE
	var/interrupted = FALSE

/datum/status_effect/heretic_wax_melting/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_wax/wax, obj/item/heretic_wax_puppet/puppet)
	wax_ref = WEAKREF(wax)
	caster = wax?.wax_body
	src.puppet = puppet
	return ..()

/datum/status_effect/heretic_wax_melting/on_apply()
	. = ..()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	if(!. || !wax || QDELETED(caster) || QDELETED(puppet))
		return FALSE
	applied = TRUE
	held_since = world.time
	wax.meltings += src
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(check_hold))
	RegisterSignal(caster, COMSIG_MOVABLE_MOVED, PROC_REF(check_hold))
	RegisterSignal(puppet, COMSIG_MOVABLE_MOVED, PROC_REF(check_hold))
	RegisterSignal(owner, COMSIG_LIVING_HERETIC_SACRIFICE_STARTING, PROC_REF(interrupt))
	RegisterSignal(caster, COMSIG_PARENT_QDELETING, PROC_REF(interrupt))
	RegisterSignal(puppet, COMSIG_PARENT_QDELETING, PROC_REF(interrupt))
	RegisterSignal(owner, COMSIG_PARENT_ATTACKBY, PROC_REF(on_attackby))
	RegisterSignal(caster, COMSIG_PARENT_ATTACKBY, PROC_REF(on_attackby))
	RegisterSignal(owner, COMSIG_ATOM_EXPOSE_REAGENTS, PROC_REF(on_exposed))
	steam = heretic_vfx_attach_particles(owner, /particles/heretic_ascension/steam)
	heretic_wax_melt_fx(owner, caster)
	owner.visible_message(span_warning("[owner] вдруг покрывается испариной, от кожи поднимается пар."), span_userdanger("Вас бросает в жар, словно вы тающий воск! Выпейте воды или облейтесь ею, уходите подальше - или через [HERETIC_WAX_PUPPET_SLEEP_CHANNEL / (1 SECONDS)] секунд вы уснёте."))
	return TRUE

/datum/status_effect/heretic_wax_melting/tick()
	check_hold()

/datum/status_effect/heretic_wax_melting/proc/holds()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	if(!wax?.can_use(caster) || QDELETED(puppet) || !caster.is_holding(puppet) || owner.stat == DEAD || heretic_wax_doused(owner))
		return FALSE
	var/turf/here = get_turf(caster)
	var/turf/there = get_turf(owner)
	return here && there && here.z == there.z && get_dist(here, there) <= wax.sleep_range() && heretic_can_affect(caster, owner, chargecost = 0)

/datum/status_effect/heretic_wax_melting/proc/check_hold(datum/source)
	SIGNAL_HANDLER
	if(!holds())
		interrupt()

/datum/status_effect/heretic_wax_melting/proc/interrupt(datum/source)
	SIGNAL_HANDLER
	if(QDELETED(src))
		return
	interrupted = TRUE
	owner.visible_message(span_notice("Пар над [owner] рассеивается."), span_notice("Жар отступает."))
	heretic_wax_sound(owner, "quench", HERETIC_WAX_QUENCH_VOLUME, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	qdel(src)

/datum/status_effect/heretic_wax_melting/proc/on_attackby(atom/source, obj/item/weapon, mob/living/user, params)
	SIGNAL_HANDLER
	if(!istype(weapon, /obj/item/nullrod))
		return NONE
	log_game("[key_name(user)] обрывает Сон по кукле у [key_name(owner)] нулевым жезлом в [AREACOORD(source)].")
	var/touched_target = source == owner
	interrupt()
	return touched_target ? COMPONENT_NO_AFTERATTACK : NONE

/datum/status_effect/heretic_wax_melting/proc/on_exposed(datum/source, list/exposed, datum/reagents/holder, method)
	SIGNAL_HANDLER
	for(var/datum/reagent/reagent as anything in exposed)
		if(istype(reagent, /datum/reagent/water))
			interrupt()
			return

/datum/status_effect/heretic_wax_melting/on_remove()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	if(applied)
		UnregisterSignal(owner, list(COMSIG_MOVABLE_MOVED, COMSIG_LIVING_HERETIC_SACRIFICE_STARTING, COMSIG_PARENT_ATTACKBY, COMSIG_ATOM_EXPOSE_REAGENTS))
		if(caster)
			UnregisterSignal(caster, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING, COMSIG_PARENT_ATTACKBY))
		if(puppet)
			UnregisterSignal(puppet, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING))
		heretic_vfx_release_particles(owner, steam)
		wax?.meltings -= src
		// Истёкший срок без срыва отличает досмотренный жар от оборванного.
		var/fell_asleep = !interrupted && wax && world.time >= duration && holds()
		var/sleep_time = fell_asleep ? wax.doll_sleep_time(caster, owner) : 0
		if(fell_asleep)
			owner.Sleeping(sleep_time)
			owner.visible_message(span_warning("[owner] обмякает и засыпает, от кожи поднимается последний пар."), span_userdanger("Жар накрывает с головой, и вы проваливаетесь в сон."))
			log_combat(caster, owner, "усыпляет восковой куклой")
			to_chat(caster, span_eldritch(wax.doll_sleep_notice(caster, owner)))
			puppet.bind_sleep(owner.apply_status_effect(/datum/status_effect/heretic_capture_knockout/wax_doll, wax, HERETIC_WAX_CAPTURE, sleep_time))
			wax.lesson_event("sleep", owner)
		heretic_capture_release(owner, HERETIC_WAX_CAPTURE, sleep_time, fell_asleep ? INFINITY : heretic_capture_held_for(held_since))
	steam = null
	caster = null
	puppet = null
	wax_ref = null
	return ..()

/// Сон по кукле: нулевой жезл по спящему и его смерть обрывают сон, а с ним трескается кукла.
/datum/status_effect/heretic_capture_knockout/wax_doll
	examine_text = span_warning("SUBJECTPRONOUN крепко спит, от кожи тянет тёплым воском. Разбудить можно нулевым жезлом или растолкать за 2 секунды.")

/datum/status_effect/heretic_capture_knockout/wax_doll/on_apply()
	. = ..()
	RegisterSignal(owner, COMSIG_PARENT_ATTACKBY, PROC_REF(on_attackby))
	RegisterSignal(owner, COMSIG_LIVING_DEATH, PROC_REF(on_death))

/datum/status_effect/heretic_capture_knockout/wax_doll/on_remove()
	UnregisterSignal(owner, list(COMSIG_PARENT_ATTACKBY, COMSIG_LIVING_DEATH))
	return ..()

/datum/status_effect/heretic_capture_knockout/wax_doll/proc/on_attackby(datum/source, obj/item/item, mob/living/user, params)
	SIGNAL_HANDLER
	if(!istype(item, /obj/item/nullrod))
		return NONE
	log_game("[key_name(user)] будит спящего по кукле [key_name(owner)] нулевым жезлом в [AREACOORD(owner)].")
	owner.visible_message(span_notice("[user] касается [owner] нулевым жезлом, и восковой сон рассыпается."), span_notice("Вы вздрагиваете и просыпаетесь."))
	owner.SetSleeping(0)
	qdel(src)
	return COMPONENT_NO_AFTERATTACK

/datum/status_effect/heretic_capture_knockout/wax_doll/proc/on_death(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/atom/movable/screen/alert/status_effect/heretic_wax_melting
	name = "Жар"
	desc = "Вас бросает в жар, словно вы тающий воск: через 5 секунд вы уснёте. Выпейте воды или облейтесь ею, уйдите подальше или пусть вас коснутся нулевым жезлом."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "wax_fever"

/datum/status_effect/heretic_wax_leak
	id = "heretic_wax_leak"
	duration = HERETIC_WAX_LEAK_DURATION
	tick_interval = -1
	status_type = STATUS_EFFECT_UNIQUE
	on_remove_on_mob_delete = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/heretic_wax_leak
	examine_text = span_warning("SUBJECTPRONOUN растёкся лужицей тёплого воска и медленно ползёт по полу.")
	var/datum/weakref/wax_ref
	var/obj/effect/abstract/heretic_wax_puddle/puddle
	var/saved_alpha
	var/granted_godmode = FALSE
	var/applied = FALSE
	/// Свечник: лужица уходит в свою свечу и выходит у другой.
	var/ferrying = FALSE

/datum/status_effect/heretic_wax_leak/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_wax/wax)
	wax_ref = WEAKREF(wax)
	if(wax)
		duration = wax.leak_duration()
	. = ..()
	if(. && linked_alert && wax && wax.leak_duration() != HERETIC_WAX_LEAK_DURATION)
		linked_alert.desc = replacetext(linked_alert.desc, "на [HERETIC_WAX_LEAK_DURATION / (1 SECONDS)] секунды", "на [round((duration - world.time) / (1 SECONDS))] секунд")

/datum/status_effect/heretic_wax_leak/on_apply()
	. = ..()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	if(!. || !wax)
		return FALSE
	applied = TRUE
	wax.leak = src
	if(!(owner.status_flags & GODMODE))
		owner.status_flags |= GODMODE
		granted_godmode = TRUE
	for(var/trait in list(TRAIT_UNPULLABLE, TRAIT_MOBILITY_NOUSE, TRAIT_MOBILITY_NOPICKUP, HERETIC_WAX_LEAK_TRAIT))
		ADD_TRAIT(owner, trait, HERETIC_WAX_LEAK_TRAIT)
	owner.add_movespeed_modifier(/datum/movespeed_modifier/heretic_wax_leak)
	slip_free()
	owner.update_mobility()
	RegisterSignal(owner, COMSIG_MOB_CLICKON, PROC_REF(block_click))
	if(wax.subpath_is(HERETIC_SUBPATH_WAX_CHANDLER))
		RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_leak_moved))
	if(isturf(owner.loc))
		new /obj/effect/temp_visual/heretic_wax_melt(owner.loc, owner.appearance)
	puddle = new(null, owner)
	saved_alpha = owner.alpha
	owner.alpha = 0
	owner.visible_message(span_danger("[owner] оплывает и растекается по полу лужицей тёплого воска!"), span_eldritch("Вы растекаетесь воском: [duration / (1 SECONDS)] [duration == HERETIC_WAX_LEAK_DURATION ? "секунды" : "секунд"] вас не ранить и не удержать, а двери вам не помеха."))
	heretic_wax_sound(owner, "leak", 50, TRUE)
	return TRUE

/datum/status_effect/heretic_wax_leak/proc/slip_free()
	var/atom/movable/grabber = owner.pulledby
	if(grabber)
		grabber.stop_pulling()
		log_combat(owner, grabber, "вытекает лужицей воска из захвата")
	owner.buckled?.unbuckle_mob(owner, TRUE)
	owner.unbuckle_all_mobs(TRUE)
	owner.stop_pulling()

/datum/status_effect/heretic_wax_leak/proc/on_leak_moved(atom/movable/source, atom/old_loc, direction, forced)
	SIGNAL_HANDLER
	if(ferrying || forced)
		return
	var/obj/item/candle/entry = ferry_entry()
	if(entry && length(ferry_exits(entry)))
		INVOKE_ASYNC(src, PROC_REF(offer_ferry), entry)

/// Своя свеча Свечника под лужицей.
/datum/status_effect/heretic_wax_leak/proc/ferry_entry()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	if(!wax?.subpath_is(HERETIC_SUBPATH_WAX_CHANDLER) || !isturf(owner.loc))
		return null
	for(var/obj/item/candle/candle in owner.loc)
		if((candle in wax.anchor_candles) && wax.anchor_holds(candle, owner.loc))
			return candle
	return null

/datum/status_effect/heretic_wax_leak/proc/ferry_exits(obj/item/candle/entry)
	. = list()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	var/turf/entry_turf = get_turf(entry)
	if(!wax || !entry_turf)
		return
	for(var/obj/item/candle/candle as anything in wax.anchor_candles)
		if(candle != entry && get_turf(candle) != entry_turf && wax.anchor_holds(candle, entry_turf) && !wax.teleport_blocked(owner, entry_turf, candle))
			. += candle

/datum/status_effect/heretic_wax_leak/proc/offer_ferry(obj/item/candle/entry)
	var/list/choices = list()
	var/list/exits_by_label = list()
	for(var/obj/item/candle/exit as anything in ferry_exits(entry))
		var/label = "Свеча - [get_area_name(exit, TRUE)]"
		var/index = 1
		while(exits_by_label[label])
			label = "Свеча - [get_area_name(exit, TRUE)] ([++index])"
		choices[label] = image(icon = exit.icon, icon_state = exit.icon_state)
		exits_by_label[label] = exit
	var/choice = show_radial_menu(owner, owner, choices, uniqueid = "heretic_wax_ferry_[REF(owner)]", custom_check = CALLBACK(src, PROC_REF(ferry_menu_holds), entry), tooltips = TRUE)
	// Меню ждёт игрока: лужица могла собраться, уползти, а свеча - погаснуть.
	var/obj/item/candle/exit = choice ? exits_by_label[choice] : null
	if(QDELETED(src) || QDELETED(exit) || ferrying || ferry_entry() != entry || !(exit in ferry_exits(entry)))
		return
	start_ferry(entry, exit)

/datum/status_effect/heretic_wax_leak/proc/ferry_menu_holds(obj/item/candle/entry)
	return !QDELETED(src) && !ferrying && ferry_entry() == entry

/datum/status_effect/heretic_wax_leak/proc/start_ferry(obj/item/candle/entry, obj/item/candle/exit)
	if(ferrying || QDELETED(exit))
		return FALSE
	ferrying = TRUE
	duration = max(duration, world.time + HERETIC_WAX_CHANDLER_FERRY_TIME + 1 SECONDS)
	ADD_TRAIT(owner, TRAIT_MOBILITY_NOMOVE, HERETIC_WAX_LEAK_TRAIT)
	owner.update_mobility()
	heretic_wax_sound(owner, "leak", HERETIC_WAX_SMALL_VOLUME, TRUE)
	to_chat(owner, span_eldritch("Лужица уходит в фитиль: через [replacetext("[HERETIC_WAX_CHANDLER_FERRY_TIME / (1 SECONDS)]", ".", ",")] секунды вы выступите у свечи в [get_area_name(exit, TRUE)]."))
	addtimer(CALLBACK(src, PROC_REF(finish_ferry), WEAKREF(entry), WEAKREF(exit)), HERETIC_WAX_CHANDLER_FERRY_TIME, TIMER_DELETE_ME)
	return TRUE

/datum/status_effect/heretic_wax_leak/proc/finish_ferry(datum/weakref/entry_ref, datum/weakref/exit_ref)
	ferrying = FALSE
	REMOVE_TRAIT(owner, TRAIT_MOBILITY_NOMOVE, HERETIC_WAX_LEAK_TRAIT)
	owner.update_mobility()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	var/obj/item/candle/entry = entry_ref?.resolve()
	var/obj/item/candle/exit = exit_ref?.resolve()
	if(!wax || QDELETED(exit) || !(exit in wax.anchor_candles) || !wax.anchor_holds(exit, get_turf(owner)))
		to_chat(owner, span_warning("Свеча-выход погасла, и лужица остаётся на месте."))
		return FALSE
	if(wax.teleport_blocked(owner, owner, exit))
		to_chat(owner, span_warning("Что-то держит лужицу на месте: в фитиль она не уходит."))
		return FALSE
	var/turf/from = get_turf(owner)
	var/turf/destination = get_turf(exit)
	owner.forceMove(destination)
	new /obj/effect/temp_visual/heretic_wax/burst(destination, wax)
	heretic_wax_sound(destination, "leak", HERETIC_WAX_SMALL_VOLUME, TRUE)
	log_game("[key_name(owner)] протекает от свечи в [AREACOORD(from)] к свече в [AREACOORD(destination)].")
	if(!QDELETED(entry))
		entry.visible_message(span_warning("[entry] оплывает и рассыпается тёплой крошкой."))
		qdel(entry)
	return TRUE

/datum/status_effect/heretic_wax_leak/proc/block_click(datum/source, atom/target, params)
	SIGNAL_HANDLER
	return COMSIG_MOB_CANCEL_CLICKON

/datum/status_effect/heretic_wax_leak/proc/leave_door()
	var/turf/here = owner.loc
	if(!isturf(here))
		return
	var/inside_door = FALSE
	for(var/obj/machinery/door/door in here)
		if(door.density && !(door.flags_1 & ON_BORDER_1))
			inside_door = TRUE
			break
	if(!inside_door)
		return
	for(var/direction in list(owner.dir, turn(owner.dir, 180), turn(owner.dir, 90), turn(owner.dir, -90)))
		var/turf/exit = get_step(here, direction)
		if(exit && !exit.is_blocked_turf(exclude_mobs = TRUE))
			owner.forceMove(exit)
			return

/datum/status_effect/heretic_wax_leak/on_remove()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	if(wax?.leak == src)
		wax.leak = null
	if(applied)
		UnregisterSignal(owner, list(COMSIG_MOB_CLICKON, COMSIG_MOVABLE_MOVED))
		for(var/trait in list(TRAIT_UNPULLABLE, TRAIT_MOBILITY_NOUSE, TRAIT_MOBILITY_NOPICKUP, TRAIT_MOBILITY_NOMOVE, HERETIC_WAX_LEAK_TRAIT))
			REMOVE_TRAIT(owner, trait, HERETIC_WAX_LEAK_TRAIT)
		owner.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_wax_leak)
		if(granted_godmode)
			owner.status_flags &= ~GODMODE
		owner.alpha = saved_alpha
		QDEL_NULL(puddle)
		if(!QDELETED(owner))
			owner.update_mobility()
			leave_door()
			owner.visible_message(span_warning("Лужица воска вздымается и снова становится [owner]."), span_notice("Воск собирается обратно в тело."))
			heretic_wax_sound(owner, "rise", HERETIC_WAX_SMALL_VOLUME, TRUE)
	wax_ref = null
	return ..()

/datum/movespeed_modifier/heretic_wax_leak
	multiplicative_slowdown = HERETIC_WAX_LEAK_SLOWDOWN

/atom/movable/screen/alert/status_effect/heretic_wax_leak
	name = "Лужица воска"
	desc = "Вы растеклись воском на 4 секунды: неуязвимы и медленнее, проползаете под дверями и шлюзами, но ничего не можете делать."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "wax_puddle"

/obj/effect/abstract/heretic_wax_puddle
	vis_flags = VIS_INHERIT_ID | VIS_INHERIT_PLANE
	var/datum/weakref/host_ref

/obj/effect/abstract/heretic_wax_puddle/Initialize(mapload, atom/movable/host)
	. = ..()
	if(QDELETED(host))
		return INITIALIZE_HINT_QDEL
	host_ref = WEAKREF(host)
	appearance = host.appearance
	appearance_flags = RESET_ALPHA | RESET_COLOR | RESET_TRANSFORM | KEEP_TOGETHER | PIXEL_SCALE
	vis_flags = initial(vis_flags)
	mouse_opacity = MOUSE_OPACITY_ICON
	layer = FLOAT_LAYER
	plane = FLOAT_PLANE
	pixel_x = 0
	pixel_y = 0
	color = HERETIC_WAX_COLOR
	alpha = HERETIC_WAX_PUDDLE_ALPHA
	var/matrix/melted = matrix()
	melted.Scale(HERETIC_WAX_PUDDLE_SPREAD, HERETIC_WAX_PUDDLE_SQUASH)
	melted.Translate(0, -HERETIC_WAX_PUDDLE_SINK)
	transform = melted
	host.vis_contents += src

/obj/effect/abstract/heretic_wax_puddle/Destroy()
	var/atom/movable/host = host_ref?.resolve()
	if(host)
		host.vis_contents -= src
	host_ref = null
	return ..()

/obj/machinery/door/CanAllowThrough(atom/movable/mover, turf/target)
	. = ..()
	if(!. && mover && !poddoor && !(resistance_flags & INDESTRUCTIBLE) && !istype(src, /obj/machinery/door/password) && HAS_TRAIT(mover, HERETIC_WAX_LEAK_TRAIT))
		return TRUE

/obj/machinery/door/window/CheckExit(atom/movable/mover, turf/target)
	return ..() || HAS_TRAIT(mover, HERETIC_WAX_LEAK_TRAIT)

/obj/machinery/door/firedoor/border_only/CheckExit(atom/movable/mover, turf/target)
	return ..() || HAS_TRAIT(mover, HERETIC_WAX_LEAK_TRAIT)

/obj/effect/proc_holder/spell/can_cast(mob/user = usr, skipcharge = FALSE, silent = FALSE)
	if(user && HAS_TRAIT(user, HERETIC_WAX_LEAK_TRAIT))
		return heretic_check(user, FALSE, silent, "Лужица воска не колдует: дождитесь, пока тело соберётся.")
	return ..()

/mob/living/execute_mode(obj/item/expected_item, expected_active_hand_index, force = FALSE)
	if(HAS_TRAIT(src, HERETIC_WAX_LEAK_TRAIT))
		return FALSE
	return ..()

/datum/eldritch_knowledge/wax_grasp
	name = "Тёплый оттиск"
	summary = "Хватка оставляет на враге восковую печать на 12 секунд."
	details = list(
		"Печать усиливает Снятие оттиска: +12 ушибов, +25 выносливости и двойник на 45 урона вместо 30.",
		"Хватка по живому разумному врагу даёт единицу воска, общая задержка с боевыми попаданиями 6 секунд.",
	)
	role = HERETIC_ROLE_GRASP
	gain_text = "Ладонь запомнила лицо лучше, чем глаза."
	cost = 1
	route = PATH_WAX

/datum/eldritch_knowledge/wax_grasp/on_mansus_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(!proximity_flag || !wax?.can_use(user) || !user.Adjacent(target) || !heretic_can_affect(user, target, chargecost = 0))
		return FALSE
	if(wax.seal(target))
		wax.teach(user, "seal", "печать на враге держится 12 секунд: ваше Снятие оттиска по нему ударит сильнее и даст крепкого двойника.")
	wax.harvest(user, target)
	return TRUE

/datum/eldritch_knowledge/spell/wax_shell
	name = "Погребальная оболочка"
	summary = "За 2 воска оболочка на 20 секунд принимает 45 урона; свеча и серебро дают канделябр."
	details = list(
		"Оболочка принимает удары, пули, броски и дубинки, лишний урон проходит; в ней вы чуть медленнее.",
		"У ног горит свеча на 25 прочности: её разрушение или телепортация снимают оболочку.",
		"Нулевой жезл проходит насквозь и гасит оболочку. Повтор за 2 воска даёт свежую, перезарядка 18 секунд.",
		"«Снять печать» в «Разоружении» тратит оболочку на веер в 5 клеток: 2/3 её остатка, но не больше 30 ушибов.",
		"Свеча и лист серебра на руне дают канделябр, он один на путь; перезарядка 20 секунд.",
		"Канделябр в руке съедает оболочку и лечит половину урона, принятого ею от разумных врагов, до 25.",
	)
	role = HERETIC_ROLE_DEFENSE
	ritual_hint = "Свечу можно отлить из листа бумаги на полу Хваткой Мансуса за 1 Воск."
	gain_text = "Я отлил себе вторую кожу. Она знала, каково это — умереть."
	cost = 1
	route = PATH_WAX
	spell_to_add = /obj/effect/proc_holder/spell/self/heretic_wax/shell
	required_atoms = list(/obj/item/candle, /obj/item/stack/sheet/mineral/silver)
	result_atoms = list(/obj/item/heretic_path_relic/wax)

/datum/eldritch_knowledge/spell/wax_shell/recipe_snowflake_check(list/atoms, loc, list/selected_atoms, mob/living/user)
	return new_path_relic_available()

/datum/eldritch_knowledge/spell/wax_shell/on_finished_recipe(mob/living/user, list/atoms, loc)
	return make_new_path_relic(user, get_turf(loc), /obj/item/heretic_path_relic/wax)

/datum/eldritch_knowledge/spell/wax_shell/on_body_lose(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	wax?.clear_knowledge_effects(src)
	return ..()

/datum/eldritch_knowledge/wax_mark
	name = "Метка Воска"
	summary = "Хватка ставит метку на 15 секунд; удар восковым клинком взрывает её и бесплатно снимает оттиск."
	details = list(
		"Взрыв наносит 8 ушибов, замедляет на 2 секунды и ставит рядом с вами двойника цели на 8 секунд без траты воска.",
		"Печать от Хватки взрыв тратит на крепкого двойника: 45 урона вместо 30. Новый оттиск заменяет старого двойника.",
		"Нет прямой линии до цели - взрыв лишь бьёт на 8 ушибов и ставит печать.",
		"Взрыв по живому разумному врагу даёт единицу воска, общая задержка с боевыми попаданиями 6 секунд.",
	)
	role = HERETIC_ROLE_MARK
	gain_text = "Воск закрыл имя, но сохранил его очертания."
	cost = 2
	route = PATH_WAX

/datum/eldritch_knowledge/wax_mark/on_mansus_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(!proximity_flag || !wax?.can_use(user) || !user.Adjacent(target) || !heretic_can_affect(user, target, chargecost = 0))
		return FALSE
	var/mob/living/victim = target
	victim.apply_status_effect(/datum/status_effect/eldritch/wax, wax)
	return TRUE

/datum/eldritch_knowledge/wax_mark/on_body_lose(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(wax)
		QDEL_LIST(wax.marks)
		wax.clear_knowledge_effects(src)

/datum/eldritch_knowledge/spell/wax_puppet_sleep
	name = "Сон по кукле"
	summary = "Кукла сама ляжет в руку: растопите её 5 секунд, и цель охоты в 9 клетках уснёт на 8 секунд."
	details = list(
		"Человек должен быть на вашем уровне не дальше 9 клеток, стены не мешают; кто не цель охоты, лишь задремлет на 3 секунды.",
		"Кукла цели охоты берётся первой; руки заняты - тает та, что в руке. Перезарядка 60 секунд.",
		"Жар рвут: кукла не в руке, уход дальше 9 клеток, вода на коже или в крови, нулевой жезл по вам или по нему.",
		"Уснувший готов к обряду. Его можно разбудить нулевым жезлом или растолкать за 2 секунды; вода сон уже не рвёт.",
		"Спящую цель охоты кукла в руке за 1,5 секунды утягивает в изнанку из 9 клеток; когда спящий проснётся, кукла треснет.",
		"После попытки человек до 60 секунд невосприимчив к Сну и 15 секунд к любому захвату; защита от магии спасает.",
	)
	role = HERETIC_ROLE_CAPTURE
	gain_text = "Воск помнил тепло чужих пальцев. Стоило его согреть, и хозяин пальцев засыпал."
	cost = 2
	route = PATH_WAX
	spell_to_add = /obj/effect/proc_holder/spell/self/heretic_wax/puppet_sleep

/datum/eldritch_knowledge/spell/wax_puppet_sleep/on_body_lose(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(wax)
		QDEL_LIST(wax.meltings)
	return ..()

/datum/eldritch_knowledge/spell/wax_leak
	name = "Протечь"
	summary = "На 4 секунды вы становитесь лужицей воска и проползаете под закрытыми дверями."
	details = list(
		"Лужица неуязвима, но медленнее вас и ничего не может: ни бить, ни колдовать, ни трогать вещи в руках.",
		"Проходит под дверями, шлюзами даже на болтах, пожарными заслонками и стеклянными дверцами.",
		"Стены, окна, гермозаслоны, ставни, неразрушимые и кодовые двери лужицу не пускают.",
		"Работает и в чужом захвате: лужица выскальзывает из рук, её не схватить.",
		"Наручники и щит разума не дают растечься. Перезарядка 60 секунд.",
	)
	role = HERETIC_ROLE_ESCAPE
	gain_text = "Дверь заперли на засов. Воску не нужна дверь, ему хватит щели."
	cost = 1
	route = PATH_WAX
	spell_to_add = /obj/effect/proc_holder/spell/self/heretic_wax/leak

/datum/eldritch_knowledge/spell/wax_leak/on_body_lose(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(wax)
		QDEL_NULL(wax.leak)
	return ..()

/datum/eldritch_knowledge/spell/wax_imprint
	name = "Снятие оттиска"
	summary = "За 1 Воск бьёт цель в 5 клетках на 14 ушибов и ставит рядом с вами её двойника на 8 секунд."
	details = list(
		"Цель замедляется на 2 секунды; удар вашего клинка по двойнику переносит на неё до 15 ушибов.",
		"Двойник переносит всего 30 урона, с вашей печатью на цели - 45.",
		"Двойник один: новый оттиск заменяет старый. Пока связь держится, цель обведена тёплым восковым контуром.",
		"Связь рвётся за стеной, от антимагии или если цель отойдёт дальше 5 клеток от вас или двойника.",
		"Двойника может разбить кто угодно, нулевой жезл гасит его сразу. Перезарядка 14 секунд.",
		"По двойнику бегут трещины: чем их больше, тем меньше урона он ещё перенесёт.",
	)
	role = HERETIC_ROLE_ATTACK
	gain_text = "Достаточно потянуть за край, чтобы форма рассталась с содержимым."
	cost = 1
	route = PATH_WAX
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_wax/imprint

/datum/eldritch_knowledge/spell/wax_imprint/on_body_lose(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	wax?.clear_knowledge_effects(src)
	return ..()

/datum/eldritch_knowledge/wax_temper
	name = "Тройной фитиль"
	summary = "Запас воска до 6, оболочка на 55 урона, а разбитая ударами оболочка облепляет врагов вплотную."
	details = list(
		"Когда удары разбивают оболочку до нуля, осколки ставят печать и замедляют на 2 секунды всех врагов вплотную.",
		"Здесь же развилка «Фитиль»: Кукольник, Свечник или Слепок, выбор один до конца раунда.",
		"Выброс оболочки, канделябр и истёкший срок осколков не дают; оглушённого фитиль не спасает.",
		"Улучшение не заполняет запас и не чинит уже созданную оболочку.",
	)
	role = HERETIC_ROLE_PASSIVE
	gain_text = "Я сплёл фитили так, чтобы ни один не мог догореть в одиночестве."
	cost = 2
	route = PATH_WAX
	passive_values = list(6, 7, 8)
	passive_desc = "Вместимость 6 / 7 / 8, поглощение новых оболочек 55 / 65 / 75."
	var/datum/weakref/wax_ref
	var/obj/effect/proc_holder/spell/self/heretic_wax/likeness/likeness_power

/datum/eldritch_knowledge/wax_temper/on_body_gain(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(wax)
		wax_ref = WEAKREF(wax)
		wax.update_temper()

/datum/eldritch_knowledge/wax_temper/on_passive_upgrade(mob/living/user)
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	wax?.update_temper()

/datum/eldritch_knowledge/wax_temper/on_lose(mob/user)
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	wax?.update_temper(ignore_temper = TRUE)
	return ..()

/datum/eldritch_knowledge/wax_temper/Destroy()
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	wax?.update_temper(ignore_temper = TRUE)
	wax_ref = null
	QDEL_NULL(likeness_power)
	return ..()

/datum/eldritch_knowledge/spell/wax_procession
	name = "Погребальная процессия"
	summary = "За 2 воска три свечи идут за вами и бьют врагов в 2 клетках."
	details = list(
		"Первая свеча гаснет сразу, остальные - через 2 и 4 секунды.",
		"Каждый импульс: 14 ушибов, 10 выносливости, замедление на 2 секунды и восковая печать.",
		"Если свечу разбить, импульсов будет на один меньше.",
		"Стены закрывают цели, телепортация обрывает процессию. Перезарядка 35 секунд.",
	)
	role = HERETIC_ROLE_ATTACK
	gain_text = "Процессия шла за пустым гробом. Я понял, для кого оставили место."
	cost = 2
	sacs_needed = HERETIC_PENULTIMATE_SACRIFICES
	route = PATH_WAX
	spell_to_add = /obj/effect/proc_holder/spell/self/heretic_wax/procession

/datum/eldritch_knowledge/spell/wax_procession/on_body_lose(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	wax?.clear_knowledge_effects(src)
	return ..()

/datum/eldritch_knowledge/final_eldritch/wax_final
	name = "Последний плакальщик"
	summary = "Стойкость вознесения, запас воска 10, Бессмертная процессия, а свечи держат вашу жизнь."
	details = list(
		"Нужны 3 назначенные души и 3 человеческих трупа на руне станции; обряд длится 30 секунд.",
		"Запас воска растёт по единице за 4 секунды.",
		"Бессмертная процессия бесплатна: 5 свечей по 18 ушибов и 15 выносливости в 2 клетках, перезарядка 45 секунд.",
		"Раз в 5 минут в крите или при смерти вы встаёте у ближайшей из 3 последних бумажных свечей с половиной здоровья.",
		"Свеча держит жизнь на полу или столе станции на вашем уровне; разорванное или без мозга и сердца тело не встаёт.",
		"Свечи-якоря становятся погребальными в золотом контуре и видны призракам; их бьют ударом, огнём или жезлом.",
	)
	role = HERETIC_ROLE_ASCENSION
	gain_text = "Погребальная песня закончилась. Я остался, чтобы встретить тех, кто ещё не родился. Пока горят мои свечи, в гроб ложится только воск."
	route = PATH_WAX
	required_atoms = list(/mob/living/carbon/human, /mob/living/carbon/human, /mob/living/carbon/human)
	ascension_spells = list(/obj/effect/proc_holder/spell/self/heretic_wax/crown)
	var/datum/weakref/wax_knowledge_ref
	var/phylactery_timer
	COOLDOWN_DECLARE(phylactery_cooldown)

/datum/eldritch_knowledge/final_eldritch/wax_final/on_body_gain(mob/living/user)
	. = ..()
	if(!finished || applied_body != user)
		return
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(!wax)
		return
	wax_knowledge_ref = WEAKREF(wax)
	wax.ascension_active = TRUE
	wax.update_temper()
	wax.update_anchor_marks()
	RegisterSignal(user, COMSIG_LIVING_DEATH, PROC_REF(on_phylactery_death), override = TRUE)
	RegisterSignal(user, COMSIG_MOB_STATCHANGE, PROC_REF(on_phylactery_stat), override = TRUE)

/datum/eldritch_knowledge/final_eldritch/wax_final/on_body_lose(mob/living/user)
	var/mob/living/body = applied_body || user
	if(body)
		UnregisterSignal(body, list(COMSIG_LIVING_DEATH, COMSIG_MOB_STATCHANGE))
	var/datum/eldritch_knowledge/base_wax/wax = wax_knowledge_ref?.resolve()
	if(wax)
		wax.ascension_active = FALSE
		wax.clear_wax()
		wax.update_temper()
		wax.update_anchor_marks()
	return ..()

/datum/eldritch_knowledge/final_eldritch/wax_final/on_ascended_examine(datum/source, mob/examiner, list/examine_list)
	. = ..()
	var/datum/eldritch_knowledge/base_wax/wax = wax_knowledge_ref?.resolve()
	if(!wax)
		return
	var/anchors = wax.count_anchors(source)
	if(!anchors)
		examine_list += span_notice("Ни одна восковая свеча на этом уровне не держит жизнь этого тела: сейчас оно падёт насовсем.")
	else if(!COOLDOWN_FINISHED(src, phylactery_cooldown))
		examine_list += span_notice("Восковые свечи ещё не остыли после прошлого возвращения: сейчас это тело падёт насовсем.")
	else
		examine_list += span_warning("Жизнь этого тела держат восковые свечи (свечей на этом уровне: [anchors]). Упав в крит или умерев, оно оплывёт восковой куклой и поднимется у ближайшей. Сначала найдите и разбейте свечи.")

/datum/eldritch_knowledge/final_eldritch/wax_final/proc/on_phylactery_death(mob/living/source, gibbed)
	SIGNAL_HANDLER
	if(!gibbed)
		schedule_phylactery(source)
		return
	deltimer(phylactery_timer)
	phylactery_timer = null

/datum/eldritch_knowledge/final_eldritch/wax_final/proc/on_phylactery_stat(mob/living/source, new_stat, old_stat)
	SIGNAL_HANDLER
	if(source.InFullCritical())
		schedule_phylactery(source)

/datum/eldritch_knowledge/final_eldritch/wax_final/proc/schedule_phylactery(mob/living/body)
	var/datum/eldritch_knowledge/base_wax/wax = wax_knowledge_ref?.resolve()
	if(phylactery_timer || !COOLDOWN_FINISHED(src, phylactery_cooldown) || !wax?.nearest_anchor(body))
		return
	// Смерть ещё не завершила death(): возвращение идёт следующим тиком.
	phylactery_timer = addtimer(CALLBACK(src, PROC_REF(rise_at_anchor), WEAKREF(body)), world.tick_lag, TIMER_STOPPABLE)

/datum/eldritch_knowledge/final_eldritch/wax_final/proc/rise_at_anchor(datum/weakref/body_ref)
	phylactery_timer = null
	var/mob/living/carbon/body = body_ref.resolve()
	var/datum/eldritch_knowledge/base_wax/wax = wax_knowledge_ref?.resolve()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(body)
	if(!istype(body) || !wax || !finished || !heretic || heretic.role_removed || heretic.get_knowledge(type) != src || !COOLDOWN_FINISHED(src, phylactery_cooldown))
		return FALSE
	if(!isturf(body.loc) || body.suiciding || !body.has_vital_organs() || (body.stat != DEAD && !body.InFullCritical()))
		return FALSE
	// Повреждённые органы ещё можно починить, отсутствующие обязательные органы не отрастают.
	if(body.requires_heart_for_revival() && !body.getorganslot(ORGAN_SLOT_HEART))
		return FALSE
	var/datum/species/species = body.dna?.species
	if(!HAS_TRAIT(body, TRAIT_NOBREATH) && (!species || species.resolve_organ_type(ORGAN_SLOT_LUNGS)) && !body.getorganslot(ORGAN_SLOT_LUNGS))
		return FALSE
	var/obj/item/candle/anchor = wax.nearest_anchor(body)
	if(!anchor)
		return FALSE
	var/turf/fall_spot = get_turf(body)
	var/fallen_look = body.appearance
	var/fallen_name = body.name
	mend_phylactery_body(body)
	if(body.stat == DEAD && !body.revive())
		return FALSE
	COOLDOWN_START(src, phylactery_cooldown, HERETIC_WAX_PHYLACTERY_COOLDOWN)
	var/turf/destination = get_turf(anchor)
	var/anchor_look = anchor.appearance
	qdel(anchor)
	var/side = dir2text_ru(get_dir(fall_spot, destination))
	var/obj/effect/temp_visual/heretic_wax_doll/doll = new(fall_spot, fallen_look, fallen_name, get_area_name(destination), side)
	doll.visible_message(span_danger("[fallen_name] оплывает воском: на полу остаётся пустая восковая кукла[side ? ", а тёплый воск уносится на [side]" : ""]!"))
	heretic_wax_sound(doll, "leak", 60, TRUE)
	body.buckled?.unbuckle_mob(body, force = TRUE)
	body.unbuckle_all_mobs(force = TRUE)
	body.pulledby?.stop_pulling()
	body.stop_pulling()
	body.forceMove(destination)
	doll.leave_trail(body)
	if(applied_body != body)
		on_body_gain(body)
	body.grab_ghost()
	body.visible_message(span_danger("Восковая свеча оплывает, и из её воска поднимается [body]!"), span_eldritch("Воск свечи принимает вас обратно. Следующее возвращение возможно не раньше чем через [DisplayTimeText(HERETIC_WAX_PHYLACTERY_COOLDOWN)]."))
	heretic_wax_sound(body, "rise", 60, TRUE)
	log_game("[key_name(body)] returned to a wax candle at [AREACOORD(destination)].")
	heretic_wax_rise_fx(body, fall_spot, destination, anchor_look)
	return TRUE

/datum/eldritch_knowledge/final_eldritch/wax_final/proc/mend_phylactery_body(mob/living/carbon/body)
	body.setOxyLoss(0, FALSE)
	body.setToxLoss(0, FALSE, TRUE)
	body.setCloneLoss(0, FALSE)
	body.updatehealth()
	// Предел считается от здоровья вознесения: при смерти база уже снята и вернётся после оживления.
	var/kept = max(body.maxHealth, HERETIC_ASCENDED_MAX_HEALTH) * (1 - HERETIC_WAX_PHYLACTERY_HEALTH)
	var/wounds = body.maxHealth - body.health
	if(wounds > kept)
		var/healed_share = 1 - kept / wounds
		for(var/obj/item/bodypart/part as anything in body.bodyparts)
			part.heal_damage(part.brute_dam * healed_share, part.burn_dam * healed_share, only_organic = FALSE, updating_health = FALSE, forced = TRUE)
		body.update_damage_overlays()
	// updatehealth() выше снова делает хаском мёртвое тело с тяжёлыми ожогами, лечим после снижения урона.
	body.cure_husk()
	for(var/obj/item/organ/organ as anything in body.internal_organs)
		organ.setOrganDamage(min(organ.damage, organ.maxHealth * HERETIC_WAX_PHYLACTERY_HEALTH))
	body.set_heartattack(FALSE)
	body.blood_volume = max(body.blood_volume, BLOOD_VOLUME_SAFE)
	body.ExtinguishMob()
	body.bodytemperature = BODYTEMP_NORMAL
	body.SetSleeping(0, FALSE)
	body.remove_CC(FALSE)
	body.set_resting(FALSE, TRUE, FALSE)
	body.updatehealth()
	body.update_mobility()

/obj/effect/temp_visual/heretic_wax_doll
	name = "wax doll"
	desc = "Оплывшая восковая кукла в человеческий рост. Тот, кого она повторяет, ушёл к одной из своих свечей; кукла скоро растает."
	duration = HERETIC_WAX_PHYLACTERY_DOLL_TIME
	randomdir = FALSE
	var/destination_name
	var/destination_side
	var/datum/beam/trail

/obj/effect/temp_visual/heretic_wax_doll/Initialize(mapload, fallen_look, fallen_name, destination_name, destination_side)
	. = ..()
	src.destination_name = destination_name
	src.destination_side = destination_side
	if(!fallen_look)
		return
	appearance = fallen_look
	name = "wax doll of [fallen_name]"
	desc = initial(desc)
	color = HERETIC_WAX_COLOR
	alpha = 200
	filters = null
	invisibility = 0
	mouse_opacity = MOUSE_OPACITY_OPAQUE
	melt_down()

/obj/effect/temp_visual/heretic_wax_doll/examine(mob/user)
	. = ..()
	if(destination_name)
		. += span_warning("Восковые капли ещё тёплые: тот, кого она повторяет, поднялся у своей свечи в секторе «[destination_name]»[destination_side ? ", на [destination_side] отсюда" : ""].")

/obj/effect/temp_visual/heretic_wax_doll/Destroy()
	QDEL_NULL(trail)
	return ..()

/obj/effect/proc_holder/spell/self/heretic_wax
	clothes_req = FALSE
	invocation_type = "none"
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_background_icon_state = "bg_ecult"

/obj/effect/proc_holder/spell/self/heretic_wax/can_cast(mob/user, skipcharge, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	return ..() && heretic_check(user, wax?.can_use(user, ignore_grab = usable_while_grabbed), silent, "Способность недоступна вашему пути или текущему телу.")

/obj/effect/proc_holder/spell/self/heretic_wax/release
	name = "Снять печать"
	desc = "За единицу воска сразу бейте веером на три клетки перед собой: 18 ушибов, 20 выносливости, замедление на 2 секунды и восковая печать. В «Разоружить» вместо этого тратит всю оболочку: веер на пять клеток на две трети её остатка, до 30 ушибов, без печати и замедления; без оболочки выходит обычная волна."
	summary = "За 1 Воск бьёт веером на 3 клетки: 18 ушибов, замедление и печать; в «Разоружении» тратит оболочку."
	action_icon_state = "wax_release"
	charge_max = 10 SECONDS

/obj/effect/proc_holder/spell/self/heretic_wax/release/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(!wax?.release(user, consume_shell = user.a_intent == INTENT_DISARM))
		heretic_revert_cast(user, wax?.wax_failure)

/obj/effect/proc_holder/spell/self/heretic_wax/shell
	name = "Погребальная оболочка"
	desc = "За два воска создайте конечную защиту на 20 секунд. Повторное применение восстанавливает её до полной прочности. Свеча принимает удары; её разрушение или телепортация гасят защиту. «Снять печать» в намерении «Разоружить» превращает оставшуюся оболочку в атакующий веер, расходуя защиту и запас лечения."
	summary = "За 2 воска оболочка на 20 секунд принимает 45 урона."
	action_icon_state = "wax_shell"
	charge_max = 18 SECONDS

/obj/effect/proc_holder/spell/self/heretic_wax/shell/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(!wax?.raise_shell(user))
		heretic_revert_cast(user, wax?.wax_failure)

/obj/effect/proc_holder/spell/self/heretic_wax/puppet_sleep
	name = "Растопить куклу"
	desc = "Своя восковая кукла сама ляжет в свободную руку, первой - кукла цели охоты; если руки заняты, тает та, что в руке. Человек в 9 клетках (у Кукольника в 11) на вашем уровне 5 секунд чувствует жар и затем спит 8 секунд, если это цель охоты, иначе дремлет 3 секунды. Жар рвут вода, уход дальше 9 клеток, кукла не в руке и нулевой жезл. Спящего можно разбудить нулевым жезлом или растолкать за 2 секунды, вода сон уже не рвёт. Спящую цель охоты кукла в руке за 1,5 секунды утянет в изнанку. Перезарядка 60 секунд."
	summary = "Кукла сама ляжет в руку: через 5 секунд жара цель охоты в 9 клетках спит 8 секунд, другие дремлют 3."
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "wax_puppet"
	charge_max = HERETIC_WAX_PUPPET_SLEEP_COOLDOWN

/obj/effect/proc_holder/spell/self/heretic_wax/puppet_sleep/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(!wax?.melt_puppet(user))
		heretic_revert_cast(user, wax?.wax_failure)

/obj/effect/proc_holder/spell/self/heretic_wax/leak
	name = "Протечь"
	desc = "На 4 секунды (Свечнику на 5) станьте лужицей воска: вы неуязвимы и медленнее, проходите под закрытыми дверями и шлюзами, но не сквозь стены, окна, гермозаслоны и неразрушимые двери, и ничего не можете делать. Работает в чужом захвате, но не в наручниках и не под щитом разума. Перезарядка 60 секунд."
	summary = "4 секунды вы неуязвимая лужица воска и проползаете под дверями и шлюзами."
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "wax_leak"
	charge_max = HERETIC_WAX_LEAK_COOLDOWN
	usable_while_grabbed = TRUE

/obj/effect/proc_holder/spell/self/heretic_wax/leak/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(!wax?.start_leak(user))
		heretic_revert_cast(user, wax?.wax_failure)

/obj/effect/proc_holder/spell/self/heretic_wax/procession
	name = "Погребальная процессия"
	desc = "За два воска три разрушаемые свечи поражают врагов рядом: первая сразу, остальные следуют за вами и гаснут с интервалом две секунды."
	summary = "За 2 воска три свечи бьют врагов в 2 клетках по 14 ушибов."
	action_icon_state = "wax_procession"
	charge_max = 35 SECONDS

/obj/effect/proc_holder/spell/self/heretic_wax/procession/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(!wax?.procession(user))
		heretic_revert_cast(user, wax?.wax_failure)

/obj/effect/proc_holder/spell/self/heretic_wax/crown
	name = "Бессмертная процессия"
	desc = "Пять разрушаемых свечей наносят по 18 ушибов и 15 выносливости в двух клетках: первая сразу, остальные следуют за вами и гаснут с интервалом две секунды."
	summary = "Бесплатно пять свечей бьют врагов в 2 клетках по 18 ушибов."
	action_icon_state = "wax_ascend"
	charge_max = 45 SECONDS

/obj/effect/proc_holder/spell/self/heretic_wax/crown/can_cast(mob/user, skipcharge, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	return ..() && heretic_check(user, wax?.ascension_active, silent, "Сначала завершите вознесение этого пути.")

/obj/effect/proc_holder/spell/self/heretic_wax/crown/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(!wax?.procession(user, TRUE))
		heretic_revert_cast(user)

/obj/effect/proc_holder/spell/pointed/heretic_wax/imprint
	name = "Снятие оттиска"
	desc = "За единицу воска нанесите цели 14 ушибов, замедлите её на 2 секунды и создайте её двойника на 8 секунд. Удары клинком по двойнику переносят до 15 ушибов за удар, до 30 суммарно; с вашей печатью двойник крепче, а удар сильнее. Двойника можно разбить; стены, антимагия и расстояние больше пяти клеток рвут связь."
	summary = "За 1 Воск бьёт цель в 5 клетках на 14 ушибов и ставит её двойника рядом с вами на 8 секунд."
	clothes_req = FALSE
	invocation_type = "none"
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "wax_imprint"
	action_background_icon_state = "bg_ecult"
	range = HERETIC_WAX_RANGE
	selection_type = "view"
	aim_assist = FALSE
	charge_max = 14 SECONDS
	active_msg = "Укажите живую цель для снятия оттиска."
	deactive_msg = "Воск снова застывает."

/obj/effect/proc_holder/spell/pointed/heretic_wax/imprint/can_target(atom/target, mob/user, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	var/reason = wax ? wax.imprint_block_reason(user, target) : "Способность недоступна вашему пути или текущему телу."
	return heretic_check(user, !reason, silent, reason, target = target)

/datum/eldritch_knowledge/base_wax/proc/imprint_block_reason(mob/living/user, atom/target)
	if(!can_use(user))
		return "Способность недоступна вашему пути или текущему телу."
	if(combat_resource < 1)
		return "Нужен 1 Воск; сейчас [combat_resource]. Запас вернётся сам или от ударов по врагам."
	if(!isliving(target))
		return "Укажите живого противника, а не предмет или пол."
	if(!line_clear(user, target))
		return "До цели больше [HERETIC_WAX_RANGE] клеток или путь перекрывает стена, окно или дверь."
	if(!heretic_can_affect(user, target, chargecost = 0))
		return "Цель под защитой от магии."
	return null

/obj/effect/proc_holder/spell/pointed/heretic_wax/imprint/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(!length(targets) || !isliving(targets[1]) || !wax?.imprint(user, targets[1]))
		heretic_revert_cast(user)

/datum/eldritch_knowledge/wax_temper/extra_combat_spells()
	return list(likeness_power)

/datum/heretic_subpath/wax/puppeteer/on_lost(datum/antagonist/heretic/heretic, mob/living/body)
	var/datum/eldritch_knowledge/base_wax/wax = heretic.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(!wax)
		return
	while(length(wax.puppets) > wax.puppet_limit())
		qdel(wax.puppets[1])
	wax.notify_resource_changed()

/datum/heretic_subpath/wax/chandler/on_lost(datum/antagonist/heretic/heretic, mob/living/body)
	var/datum/eldritch_knowledge/base_wax/wax = heretic.get_knowledge(/datum/eldritch_knowledge/base_wax)
	wax?.trim_anchors()

/datum/heretic_subpath/wax/likeness/on_chosen(datum/antagonist/heretic/heretic, mob/living/user)
	var/datum/eldritch_knowledge/wax_temper/temper = heretic.get_knowledge(/datum/eldritch_knowledge/wax_temper)
	if(!temper || !QDELETED(temper.likeness_power))
		return
	temper.likeness_power = new
	heretic.owner.AddSpell(temper.likeness_power)
	heretic.swap_ability_hotkey(/obj/effect/proc_holder/spell/self/heretic_subpath_choice, /obj/effect/proc_holder/spell/self/heretic_wax/likeness)

/datum/heretic_subpath/wax/likeness/on_lost(datum/antagonist/heretic/heretic, mob/living/body)
	var/datum/eldritch_knowledge/wax_temper/temper = heretic.get_knowledge(/datum/eldritch_knowledge/wax_temper)
	if(temper)
		QDEL_NULL(temper.likeness_power)
	var/datum/eldritch_knowledge/base_wax/wax = heretic.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(wax)
		QDEL_NULL(wax.likeness)

/// Слепок: восковая копия на месте еретика, а сам он ненадолго скользит полупрозрачным.
/datum/eldritch_knowledge/base_wax/proc/cast_likeness(mob/living/user)
	wax_failure = null
	if(!can_use(user) || !subpath_is(HERETIC_SUBPATH_WAX_LIKENESS))
		wax_failure = "Слепок недоступен: нужно быть в сознании, на полу и в своём теле еретика."
		return FALSE
	if(!spend_wax(HERETIC_WAX_LIKENESS_COST))
		return FALSE
	QDEL_NULL(likeness)
	likeness = new(get_turf(user), src, user)
	user.apply_status_effect(/datum/status_effect/heretic_wax_glide)
	heretic_wax_sound(user, "shell", HERETIC_WAX_SMALL_VOLUME, TRUE)
	log_game("[key_name(user)] оставляет восковой слепок в [AREACOORD(user)].")
	notify_resource_changed()
	return TRUE

/obj/structure/heretic_wax_likeness
	name = "wax figure"
	desc = "Восковая фигура в человеческий рост: издали её не отличить от живого. Воск ещё тёплый и мягкий."
	anchored = TRUE
	density = TRUE
	max_integrity = HERETIC_WAX_LIKENESS_INTEGRITY
	var/datum/weakref/wax_ref
	var/crack_stage = 0
	var/mutable_appearance/crack_overlay
	var/shattered = FALSE

/obj/structure/heretic_wax_likeness/Initialize(mapload, datum/eldritch_knowledge/base_wax/wax, mob/living/model)
	. = ..()
	if(QDELETED(wax) || QDELETED(model))
		return INITIALIZE_HINT_QDEL
	wax_ref = WEAKREF(wax)
	appearance = model.appearance
	name = model.name
	desc = initial(desc)
	alpha = 255
	invisibility = 0
	mouse_opacity = MOUSE_OPACITY_OPAQUE
	addtimer(CALLBACK(src, PROC_REF(melt)), HERETIC_WAX_LIKENESS_TIME, TIMER_DELETE_ME)

/obj/structure/heretic_wax_likeness/take_damage(damage_amount, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, attack_dir, armour_penetration = 0)
	. = ..()
	if(!. || QDELETED(src))
		return
	heretic_vfx_burst(src, /particles/heretic_ascension/wax/chip, HERETIC_WAX_CHIP_TIME, FALSE)
	var/stage = 0
	for(var/step in 1 to HERETIC_WAX_CRACK_STAGES)
		if(obj_integrity <= max_integrity * (1 - step / (HERETIC_WAX_CRACK_STAGES + 1)))
			stage = step
	if(stage == crack_stage)
		return
	crack_stage = stage
	cut_overlay(crack_overlay)
	crack_overlay = mutable_appearance(HERETIC_WAX_ITEMS_ICON, "wax_crack_[crack_stage]")
	crack_overlay.appearance_flags = RESET_COLOR | KEEP_APART
	add_overlay(crack_overlay)

/// Разбитая уроном копия облепляет всех врагов вплотную печатью и замедлением.
/obj/structure/heretic_wax_likeness/obj_destruction(damage_flag)
	shattered = TRUE
	heretic_vfx_burst(src, /particles/heretic_ascension/wax/chip, HERETIC_WAX_CHIP_TIME, FALSE)
	heretic_wax_sound(src, "break", HERETIC_WAX_BREAK_VOLUME, TRUE)
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	var/mob/living/owner = wax?.wax_body
	if(owner)
		for(var/mob/living/victim in range(HERETIC_WAX_SHATTER_RANGE, src))
			if(victim == owner || !victim.Adjacent(src) || !heretic_can_affect(owner, victim, chargecost = 0))
				continue
			if(!wax.seal(victim))
				continue
			wax.hinder(victim, null)
			new /obj/effect/temp_visual/heretic_wax/burst(get_turf(victim), wax)
			log_combat(owner, victim, "облепляет осколками разбитого слепка")
	visible_message(span_danger("Восковая фигура лопается, и липкие осколки разлетаются во все стороны!"))
	return ..()

/obj/structure/heretic_wax_likeness/attackby(obj/item/weapon, mob/living/user, params, attackchain_flags = NONE, damage_multiplier = 1)
	if(istype(weapon, /obj/item/nullrod))
		visible_message(span_warning("[user] касается восковой фигуры нулевым жезлом, и она бесшумно оплывает."))
		qdel(src)
		return STOP_ATTACK_PROC_CHAIN
	return ..()

/obj/structure/heretic_wax_likeness/proc/melt()
	qdel(src)

/obj/structure/heretic_wax_likeness/Destroy()
	if(!shattered && isturf(loc))
		new /obj/effect/temp_visual/heretic_wax_melt(loc, appearance)
	var/datum/eldritch_knowledge/base_wax/wax = wax_ref?.resolve()
	if(wax?.likeness == src)
		wax.likeness = null
	wax_ref = null
	crack_overlay = null
	return ..()

/datum/status_effect/heretic_wax_glide
	id = "heretic_wax_glide"
	duration = HERETIC_WAX_LIKENESS_GLIDE
	tick_interval = -1
	status_type = STATUS_EFFECT_REPLACE
	alert_type = null
	var/saved_alpha

/datum/status_effect/heretic_wax_glide/on_apply()
	saved_alpha = owner.alpha
	owner.alpha = HERETIC_WAX_LIKENESS_ALPHA
	owner.add_movespeed_modifier(/datum/movespeed_modifier/heretic_wax_glide)
	return ..()

/datum/status_effect/heretic_wax_glide/on_remove()
	if(owner.alpha == HERETIC_WAX_LIKENESS_ALPHA)
		owner.alpha = saved_alpha
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_wax_glide)
	return ..()

/datum/movespeed_modifier/heretic_wax_glide
	multiplicative_slowdown = -HERETIC_WAX_LEAK_SLOWDOWN

/obj/effect/proc_holder/spell/self/heretic_wax/likeness
	name = "Слепок"
	desc = "За 2 Воска оставьте на своём месте восковую копию себя на 8 секунд, а сами 2 секунды скользите полупрозрачным и быстрее. Копия плотная: она принимает пули и удары и выдерживает 40 урона. Разбитая уроном, она облепляет всех врагов вплотную печатью и замедлением; нулевой жезл гасит её без брызг. Перезарядка 30 секунд."
	summary = "За 2 Воска копия на 8 секунд на вашем месте, а вы 2 секунды полупрозрачны и быстрее."
	action_icon = HERETIC_SUBPATH_ICON
	action_icon_state = "wax_likeness"
	charge_max = HERETIC_WAX_LIKENESS_COOLDOWN

/obj/effect/proc_holder/spell/self/heretic_wax/likeness/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_wax/wax = heretic?.get_knowledge(/datum/eldritch_knowledge/base_wax)
	if(!wax?.cast_likeness(user))
		heretic_revert_cast(user, wax?.wax_failure)

#undef HERETIC_WAX_RANGE
#undef HERETIC_WAX_RELEASE_RANGE
#undef HERETIC_WAX_RECOVERY
#undef HERETIC_WAX_HARVEST
#undef HERETIC_WAX_ASCENDED_CAPACITY
#undef HERETIC_WAX_SHELL_COST
#undef HERETIC_WAX_SHELL_CAPACITY
#undef HERETIC_WAX_HEAL_LIMIT
#undef HERETIC_WAX_IMPRINT_DAMAGE
#undef HERETIC_WAX_MARK_DAMAGE
#undef HERETIC_WAX_SHATTER_RANGE
#undef HERETIC_WAX_EFFIGY_CAPACITY
#undef HERETIC_WAX_EFFIGY_SEALED_CAPACITY
#undef HERETIC_WAX_EFFIGY_HIT_LIMIT
#undef HERETIC_WAX_SHELL_RELEASE_LIMIT
#undef HERETIC_WAX_SHELL_RELEASE_FRACTION
#undef HERETIC_WAX_COLOR
#undef HERETIC_WAX_ANCHOR_FILTER
#undef HERETIC_WAX_PUPPET_CRAFT
#undef HERETIC_WAX_CAPTURE
#undef HERETIC_WAX_PUPPET_CHECK
#undef HERETIC_WAX_LEAK_TRAIT
#undef HERETIC_WAX_LEAK_SLOWDOWN
#undef HERETIC_WAX_PUDDLE_SPREAD
#undef HERETIC_WAX_PUDDLE_SQUASH
#undef HERETIC_WAX_PUDDLE_SINK
#undef HERETIC_WAX_PUDDLE_ALPHA
#undef HERETIC_WAX_ITEMS_ICON
#undef HERETIC_WAX_PRICK_DIZZINESS
#undef HERETIC_WAX_HINT_NEAR
#undef HERETIC_WAX_HINT_FAR
#undef HERETIC_WAX_CRACK_STAGES
#undef HERETIC_WAX_CHIP_TIME
#undef HERETIC_WAX_EFFECT_SHIFT
#undef HERETIC_WAX_EFFIGY_LINK_FILTER
#undef HERETIC_WAX_EFFIGY_LINK_PRIORITY
#undef HERETIC_WAX_EFFIGY_LINK_BREATH
#undef HERETIC_WAX_BREAK_VOLUME
#undef HERETIC_WAX_SMALL_VOLUME
#undef HERETIC_WAX_QUENCH_VOLUME
#undef HERETIC_WAX_STEAM_VOLUME
#undef HERETIC_WAX_DOLL_WHISPER_VOLUME
#undef HERETIC_WAX_PROCESSION_VOLUME
#undef HERETIC_WAX_HEAL_VOLUME
