// Display metadata for the existing account-wide preferences in GLOB.special_roles.
// A role can appear in multiple groups when the rulesets share its preference key.
// Cards without a local sprite use the WhiteMoon portrait sheet, indexed by ckey(role).
GLOBAL_LIST_INIT(antag_preference_cards, list(
	ROLE_TRAITOR = list("Предатель", "Получает тайное задание и может заказать снаряжение через аплинк."),
	ROLE_BROTHER = list("Кровный брат", "Выполняет общие задания вместе с другим членом братства."),
	ROLE_OPERATIVE = list("Ядерный оперативник", "Член отряда Синдиката, отправленного к станции с ядерным устройством."),
	ROLE_SLAVER = list("Работорговец", "Член команды работорговцев со своими целями на станции.", "slaver"),
	ROLE_CHANGELING = list("Генокрад", "Маскируется под членов экипажа и меняет облик с помощью поглощённой ДНК."),
	ROLE_CHANGELING_MIDROUND = list("Генокрад из метеорита", "Прибывает на станцию внутри метеорита после начала смены."),
	ROLE_WIZARD = list("Волшебник", "Представитель Федерации волшебников с книгой заклинаний и собственными целями."),
	ROLE_MALF = list("Сбойный ИИ", "ИИ станции с особыми программами и целями, скрытыми от экипажа."),
	ROLE_REV = list("Революционер", "Объединяет экипаж против командования станции."),
	ROLE_ALIEN = list("Ксеноморф", "Член улья ксеноморфов, который может вырасти и занять станцию."),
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
	ROLE_OVERTHROW = list("Мятежник Синдиката", "Участник подпольной ячейки, которая стремится захватить станцию.", "traitor"),
	ROLE_INTERNAL_AFFAIRS = list("Агент внутренних дел Синдиката", "Получает задание против других агентов Синдиката.", "traitor"),
	ROLE_SENTIENCE = list("Оживлённое существо", "Роль для призраков: можно взять под управление существо, получившее разум."),
	ROLE_SYNDICATE_MONKEY = list("Обезьяна-агент", "Обезьяна с особым заданием и снаряжением агента.", "monkey1", 'icons/mob/monkey.dmi'),
	ROLE_HERETIC = list("Еретик", "Изучает запретные знания, проводит ритуалы и стремится к вознесению."),
	ROLE_BLOODSUCKER = list("Кровосос", "Вампир, который питается кровью, обустраивает логово и набирает вассалов."),
	ROLE_FAMILIES = list("Глава семьи", "Собирает банду и борется с другими семьями за влияние на станции.", "gang_boss"),
	ROLE_SPACE_DRAGON = list("Космический дракон", "Открывает разломы и призывает карпов на станцию."),
	ROLE_TERROR_SPIDER = list("Паук ужаса", "Член выводка пауков ужаса, который может захватить станцию.", "terror_red", 'icons/mob/terrorspider.dmi'),
	ROLE_SYNDICATE = list("Синдикат", "Общая настройка ролей Синдиката. Для ядерных оперативников есть отдельная карточка."),
	ROLE_MASS_SHOOTER = list("Массовый стрелок", "Роль антагониста из события «Ненависть»."),
))

GLOBAL_LIST_INIT(antag_preference_groups, list(
	"Начало раунда" = list(
		ROLE_TRAITOR, ROLE_BROTHER, ROLE_OPERATIVE, ROLE_SLAVER, ROLE_CHANGELING, ROLE_WIZARD,
		ROLE_MALF, ROLE_REV, ROLE_CULTIST, ROLE_MONKEY, ROLE_DEVIL, ROLE_SERVANT_OF_RATVAR,
		ROLE_OVERTHROW, ROLE_INTERNAL_AFFAIRS, ROLE_HERETIC, ROLE_BLOODSUCKER, ROLE_FAMILIES,
		ROLE_BLOB, ROLE_ALIEN, ROLE_ABDUCTOR,
	),
	"В ходе раунда" = list(
		ROLE_TRAITOR, ROLE_OPERATIVE, ROLE_CHANGELING, ROLE_CHANGELING_MIDROUND, ROLE_WIZARD,
		ROLE_REV, ROLE_HERETIC, ROLE_FAMILIES, ROLE_CULTIST, ROLE_SERVANT_OF_RATVAR, ROLE_BLOB,
		ROLE_ALIEN, ROLE_ABDUCTOR, ROLE_DEVIL, ROLE_NINJA, ROLE_HK47, ROLE_REVENANT, ROLE_RAT_KING,
		ROLE_SENTIENCE, ROLE_SYNDICATE_MONKEY, ROLE_SPACE_DRAGON, ROLE_TERROR_SPIDER, ROLE_SYNDICATE,
		ROLE_MASS_SHOOTER,
	),
	"Позднее прибытие" = list(ROLE_TRAITOR, ROLE_REV, ROLE_HERETIC, ROLE_CHANGELING),
))

/datum/asset/spritesheet_batched/antag_preferences
	name = "antagprefs"

/datum/asset/spritesheet_batched/antag_preferences/create_spritesheets()
	// WhiteMoon-Station and its upstream sprite contributors, CC BY-SA 3.0.
	// https://github.com/BlueMoon-Labs/WhiteMoon-Station/tree/933164596cc3156ba7a333d1047c72e3339878d3
	// Packed menu previews from code/modules/unit_tests/screenshots/screenshot_antag_icons_*.png.
	// Rat King, Ratvar and Hatred use resized or cropped sprites from the same revision.
	insert_all_icons("", 'icons/ui_icons/tgui/antag_preferences_whitemoon.dmi')
	for(var/role in GLOB.antag_preference_cards)
		var/list/card = GLOB.antag_preference_cards[role]
		if(length(card) < 3)
			continue
		if(length(card) >= 4)
			var/datum/universal_icon/sprite = uni_icon(card[4], card[3])
			insert_icon(ckey(role), sprite.scale(96, 96))
		else
			insert_icon(ckey(role), centered_hud_sprite(card[3]))
	insert_icon("unknown", centered_hud_sprite("hudunknown1"))

/// HUD badges sit in the upper-right corner of a 32px tile. Center them for the round cards.
/datum/asset/spritesheet_batched/antag_preferences/proc/centered_hud_sprite(state)
	var/datum/universal_icon/badge = uni_icon('icons/mob/hud.dmi', state)
	badge.crop(22, 22, 32, 32).scale(66, 66)
	var/datum/universal_icon/canvas = uni_icon('icons/mob/blob.dmi', "blank_blob")
	return canvas.scale(96, 96).blend_icon(badge, ICON_OVERLAY, 16, 16)

/datum/preferences/proc/build_antag_preferences_data(mob/user)
	var/list/roles = list()
	var/list/bans = user?.client?.jobbancache
	var/list/unassigned = GLOB.special_roles.Copy()
	for(var/role in GLOB.special_roles)
		var/list/card = GLOB.antag_preference_cards[role]
		var/enabled = (role in be_special)
		roles[role] = list(
			"name" = card ? card[1] : capitalize(role),
			"description" = card ? card[2] : null,
			"sprite" = card ? ckey(role) : "unknown",
			"priority" = enabled ? (be_special[role] == ANTAG_PRIORITY_HIGH && !isnull(be_special[role]) ? ANTAG_PRIORITY_HIGH : ANTAG_PRIORITY_LOW) : ANTAG_PRIORITY_DISABLED,
			"banned" = !!antag_preference_banned(role, bans),
		)
	var/list/groups = list()
	for(var/group_name in GLOB.antag_preference_groups)
		var/list/group_roles = GLOB.antag_preference_groups[group_name] & GLOB.special_roles
		groups += list(list("name" = group_name, "roles" = group_roles))
		unassigned -= group_roles
	if(length(unassigned))
		var/list/other_roles = list()
		for(var/role in unassigned)
			other_roles += role
		groups += list(list("name" = "Другие роли", "roles" = other_roles))
	return list(
		"antag_roles" = roles,
		"antag_groups" = groups,
	)

/datum/preferences/proc/antag_preference_bans(mob/user)
	if(user?.client && isnull(user.client.jobbancache))
		jobban_buildcache(user.client)
	return user?.client?.jobbancache

/datum/preferences/proc/antag_preference_banned(role, list/bans)
	return (ROLE_INTEQ in bans) || (role in bans) || (role == ROLE_CHANGELING_MIDROUND && (ROLE_CHANGELING in bans))

/datum/preferences/proc/handle_antag_preferences_action(mob/user, action, list/params)
	switch(action)
		if("set_antags")
			var/list/roles = params["roles"]
			var/enabled = params["enabled"]
			if(!islist(roles) || !length(roles) || length(roles) > length(GLOB.special_roles) || !isnum(enabled) || !(enabled in list(TRUE, FALSE)))
				return FALSE
			var/list/bans = enabled ? antag_preference_bans(user) : null
			var/changed = FALSE
			for(var/role in roles)
				if(!istext(role) || (enabled && ((role in be_special) || antag_preference_banned(role, bans))))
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
			var/list/bans = antag_preference_bans(user)
			if(!(role in be_special) || antag_preference_banned(role, bans) || !set_antag_preference(role, priority))
				return FALSE
			save_preferences(silent = TRUE)
			return TRUE
	return FALSE
