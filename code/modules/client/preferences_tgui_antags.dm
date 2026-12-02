// GLOB.special_roles also contains legacy save and ban identifiers that aren't offered here.
// Cards without a local sprite use the WhiteMoon portrait sheet, indexed by ckey(role).
GLOBAL_LIST_INIT(antag_preference_cards, list(
	ROLE_TRAITOR = list("Агент InteQ", "Получает тайные задания InteQ и может заказать снаряжение через аплинк.", "inteq"),
	ROLE_BROTHER = list("Кровный брат", "Выполняет общие задания вместе с другим членом братства."),
	ROLE_OPERATIVE = list("Ядерный оперативник", "Участвует в операции InteQ. Эта настройка также используется для клоунов-оперативников, одиночек и защитников ядерного диска.", "hardsuit0-inteq", 'modular_bluemoon/krashly/icons/obj/clothing/head.dmi'),
	ROLE_SLAVER = list("Работорговец", "В начале раунда можно попасть в команду работорговцев; в ходе раунда эта настройка также используется при наборе киборгов команды.", "slaver"),
	ROLE_CHANGELING = list("Генокрад", "Маскируется под членов экипажа и меняет облик с помощью поглощённой ДНК."),
	ROLE_CHANGELING_MIDROUND = list("Генокрад из метеорита", "Прибывает на станцию внутри метеорита после начала смены."),
	ROLE_WIZARD = list("Волшебник", "Представитель Федерации волшебников с книгой заклинаний и собственными целями."),
	ROLE_MALF = list("Сбойный ИИ", "ИИ станции с особыми программами и целями, скрытыми от экипажа."),
	ROLE_REV = list("Глава революции", "Организует восстание и вербует членов экипажа против командования станции."),
	ROLE_ALIEN = list("Ксеноморф", "Член улья ксеноморфов. Ряд других угроз, включая морфа и кошмара, также использует эту настройку."),
	ROLE_CULTIST = list("Культист Нар'Си", "Использует руны и кровавую магию, чтобы призвать Нар'Си."),
	ROLE_BLOB = list("Блоб", "Разрастающийся организм, который защищает своё ядро и захватывает пространство станции."),
	ROLE_NINJA = list("Космический ниндзя", "Пользуется высокотехнологичным костюмом для выполнения особых заданий."),
	ROLE_HK47 = list("Дроид HK-47", "Дроид-ассасин, который выполняет контракты и служит своему хозяину.", "hk47"),
	ROLE_MONKEY = list("Обезьяна", "Участник режима с распространением обезьяньей инфекции.", "monkey1", 'icons/mob/monkey.dmi'),
	ROLE_REVENANT = list("Ревенант", "Бестелесный дух, который питается жизненной энергией и мешает экипажу."),
	ROLE_RAT_KING = list("Крысиный король", "Собирает выводок и расширяет своё крысиное королевство."),
	ROLE_ABDUCTOR = list("Абдуктор", "Вместе с напарником похищает членов экипажа для инопланетных экспериментов."),
	ROLE_DEVIL = list("Дьявол", "Предлагает сделки и собирает души по контрактам.", "devil"),
	ROLE_SERVANT_OF_RATVAR = list("Слуга Ратвара", "Собирает последователей и защищает Ковчег Ратвара."),
	ROLE_OVERTHROW = list("Спящий агент", "Участвует в перевороте в классическом режиме «Переворот».", "traitor"),
	ROLE_SENTIENCE = list("Оживлённое существо", "Роль для призраков: можно взять под управление существо, получившее разум."),
	ROLE_SYNDICATE_MONKEY = list("Обезьяна-агент InteQ", "Роль для призраков: появляется по вызову агента или оперативника через маяк подкрепления.", "monkey1", 'icons/mob/monkey.dmi'),
	ROLE_HERETIC = list("Еретик", "Изучает запретные знания, проводит ритуалы и стремится к вознесению."),
	ROLE_BLOODSUCKER = list("Кровосос", "Вампир, который питается кровью, обустраивает логово и набирает вассалов."),
	ROLE_SPACE_DRAGON = list("Космический дракон", "Открывает разломы и призывает карпов на станцию."),
	ROLE_TERROR_SPIDER = list("Паук ужаса", "Член выводка пауков ужаса, который может захватить станцию.", "terror_red", 'icons/mob/terrorspider.dmi'),
	ROLE_MASS_SHOOTER = list("Массовый стрелок", "Роль призрака в событии «Ненависть», которое запускает администрация."),
))

GLOBAL_LIST_INIT(antag_preference_groups, list(
	"Начало раунда" = list(
		ROLE_TRAITOR, ROLE_BROTHER, ROLE_OPERATIVE, ROLE_SLAVER, ROLE_CHANGELING, ROLE_WIZARD,
		ROLE_MALF, ROLE_REV, ROLE_CULTIST, ROLE_MONKEY, ROLE_SERVANT_OF_RATVAR,
		ROLE_HERETIC, ROLE_BLOB, ROLE_ALIEN, ROLE_ABDUCTOR,
	),
	"В ходе раунда" = list(
		ROLE_TRAITOR, ROLE_BROTHER, ROLE_OPERATIVE, ROLE_CHANGELING, ROLE_CHANGELING_MIDROUND, ROLE_WIZARD,
		ROLE_REV, ROLE_HERETIC, ROLE_CULTIST, ROLE_SERVANT_OF_RATVAR, ROLE_BLOB,
		ROLE_ALIEN, ROLE_ABDUCTOR, ROLE_DEVIL, ROLE_NINJA, ROLE_HK47, ROLE_REVENANT, ROLE_RAT_KING,
		ROLE_SLAVER, ROLE_SYNDICATE_MONKEY, ROLE_SPACE_DRAGON, ROLE_TERROR_SPIDER,
	),
	"Позднее прибытие" = list(ROLE_TRAITOR, ROLE_REV, ROLE_HERETIC, ROLE_CHANGELING),
	"Классические режимы" = list(ROLE_OVERTHROW, ROLE_BLOODSUCKER),
	"По запуску администрации" = list(ROLE_MASS_SHOOTER),
	"Дополнительные роли призраков" = list(ROLE_SENTIENCE),
))

/datum/asset/spritesheet_batched/antag_preferences
	name = "antagprefs"

/datum/asset/spritesheet_batched/antag_preferences/create_spritesheets()
	// WhiteMoon-Station and its upstream sprite contributors, CC BY-SA 3.0.
	// https://github.com/BlueMoon-Labs/WhiteMoon-Station/tree/933164596cc3156ba7a333d1047c72e3339878d3
	// Packed menu previews from code/modules/unit_tests/screenshots/screenshot_antag_icons_*.png.
	// Rat King, Ratvar and Hatred use resized or cropped sprites from the same revision.
	for(var/role in GLOB.antag_preference_cards)
		var/list/card = GLOB.antag_preference_cards[role]
		var/sprite_key = ckey(role)
		if(length(card) < 3)
			insert_icon(sprite_key, uni_icon('icons/ui_icons/tgui/antag_preferences_whitemoon.dmi', sprite_key))
			continue
		if(length(card) >= 4)
			var/datum/universal_icon/sprite = uni_icon(card[4], card[3])
			insert_icon(sprite_key, sprite.scale(96, 96))
		else
			insert_icon(sprite_key, centered_hud_sprite(card[3]))

/// HUD badges sit in the upper-right corner of a 32px tile. Center them for the round cards.
/datum/asset/spritesheet_batched/antag_preferences/proc/centered_hud_sprite(state)
	var/datum/universal_icon/badge = uni_icon('icons/mob/hud.dmi', state)
	badge.crop(22, 22, 32, 32).scale(66, 66)
	var/datum/universal_icon/canvas = uni_icon('icons/mob/blob.dmi', "blank_blob")
	return canvas.scale(96, 96).blend_icon(badge, ICON_OVERLAY, 16, 16)

/datum/preferences/proc/build_antag_preferences_data(mob/user)
	var/list/roles = list()
	var/client/player_client = user?.client
	var/list/bans = player_client?.jobbancache
	for(var/role in GLOB.antag_preference_cards)
		var/list/card = GLOB.antag_preference_cards[role]
		var/enabled = (role in be_special)
		roles[role] = list(
			"name" = card[1],
			"description" = card[2],
			"sprite" = ckey(role),
			"priority" = enabled ? (be_special[role] == ANTAG_PRIORITY_HIGH && !isnull(be_special[role]) ? ANTAG_PRIORITY_HIGH : ANTAG_PRIORITY_LOW) : ANTAG_PRIORITY_DISABLED,
			"banned" = !!antag_preference_banned(role, bans),
		)
	var/list/groups = list()
	for(var/group_name in GLOB.antag_preference_groups)
		groups += list(list("name" = group_name, "roles" = GLOB.antag_preference_groups[group_name]))
	return list(
		"antag_roles" = roles,
		"antag_groups" = groups,
		"antag_ban_status" = antag_ban_status(player_client),
	)

/datum/preferences/proc/antag_ban_status(client/player_client)
	if(!CONFIG_GET(flag/sql_enabled))
		return "ready"
	if(player_client?.jobban_cache_loading)
		return "loading"
	return islist(player_client?.jobbancache) ? "ready" : "unavailable"

/datum/preferences/proc/antag_preference_banned(role, list/bans)
	return (ROLE_INTEQ in bans) || (role in bans) || (role == ROLE_CHANGELING_MIDROUND && (ROLE_CHANGELING in bans))

/datum/preferences/proc/handle_antag_preferences_action(mob/user, action, list/params)
	var/client/player_client = user?.client
	if(!player_client)
		return FALSE
	var/ban_status = antag_ban_status(player_client)
	var/list/bans = player_client.jobbancache
	switch(action)
		if("retry_antag_bans")
			if(ban_status != "unavailable")
				return FALSE
			INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(jobban_buildcache), player_client, FALSE)
			return TRUE
		if("set_antags")
			var/list/roles = params["roles"]
			var/enabled = params["enabled"]
			if(!islist(roles) || !length(roles) || length(roles) > length(GLOB.special_roles) || !isnum(enabled) || !(enabled in list(TRUE, FALSE)))
				return FALSE
			if(enabled && ban_status != "ready")
				return FALSE
			var/changed = FALSE
			for(var/role in roles)
				if(!istext(role) || !(role in GLOB.antag_preference_cards))
					continue
				if(enabled && ((role in be_special) || antag_preference_banned(role, bans)))
					continue
				if(set_antag_preference(role, enabled ? ANTAG_PRIORITY_HIGH : ANTAG_PRIORITY_DISABLED))
					changed = TRUE
			if(!changed)
				return FALSE
			save_preferences(silent = TRUE)
			return TRUE
		if("set_antag_priority")
			var/role = params["role"]
			var/priority = params["value"]
			if(!istext(role) || !isnum(priority) || !(priority in list(ANTAG_PRIORITY_HIGH, ANTAG_PRIORITY_LOW)))
				return FALSE
			if(ban_status != "ready" || !(role in GLOB.antag_preference_cards) || !(role in be_special) || antag_preference_banned(role, bans))
				return FALSE
			if(!set_antag_preference(role, priority))
				return FALSE
			save_preferences(silent = TRUE)
			return TRUE
	return FALSE
