// GLOB.special_roles also contains legacy save and ban identifiers that aren't offered here.
// A card can use another role's job ban without sharing its preference.
GLOBAL_LIST_INIT(antag_preference_cards, list(
	ROLE_TRAITOR = list("Агент InteQ", "Получает тайные задания InteQ и может заказать снаряжение через аплинк."),
	ROLE_RENEGADE = list("Ренегат", "Выполняет приоритетные директивы InteQ, получает репутацию и отдельный аплинк."),
	ROLE_BROTHER = list("Кровный брат", "Выполняет общие задания вместе с другим членом братства."),
	ROLE_OPERATIVE = list("Ядерный оперативник", "Участвует в операции InteQ. Эта настройка также используется для клоунов-оперативников, одиночек и защитников ядерного диска."),
	ROLE_SLAVER = list("Работорговец", "В начале раунда можно попасть в команду работорговцев; в ходе раунда эта настройка также используется при наборе киборгов команды."),
	ROLE_CHANGELING = list("Генокрад", "Маскируется под членов экипажа и меняет облик с помощью поглощённой ДНК."),
	ROLE_CHANGELING_MIDROUND = list("Генокрад из метеорита", "Прибывает на станцию внутри метеорита после начала смены."),
	ROLE_WIZARD = list("Волшебник", "Представитель Федерации волшебников с книгой заклинаний и собственными целями."),
	ROLE_MALF = list("Сбойный ИИ", "ИИ станции с особыми программами и целями, скрытыми от экипажа."),
	ROLE_REV = list("Глава революции", "Организует восстание и вербует членов экипажа против командования станции."),
	ROLE_ALIEN = list("Ксеноморф", "Член улья ксеноморфов. Ряд других угроз, включая морфа, также использует эту настройку."),
	ROLE_NIGHTMARE = list("Кошмар", "Выходит из темноты и гасит свет на станции. На роль набирают призраков.", ROLE_ALIEN),
	ROLE_FUGITIVE = list("Беглец", "Роль для призраков: скрывается на станции от команды охотников.", ROLE_TRAITOR),
	ROLE_SWARMER = list("Свармер", "Получает приглашения в рой через опросы призраков. Свободную оболочку можно занять вручную.", ROLE_ALIEN),
	ROLE_GLITCH = list("Полиция битрана", "Роль для призраков: может появиться при загрузке виртуального домена и защищает его от игроков. Настройка также действует для других боевых аномалий битрана."),
	ROLE_CULTIST = list("Культист Нар'Си", "Использует руны и кровавую магию, чтобы призвать Нар'Си."),
	ROLE_BLOB = list("Блоб", "Разрастающийся организм, который защищает своё ядро и захватывает пространство станции."),
	ROLE_NINJA = list("Космический ниндзя", "Пользуется высокотехнологичным костюмом для выполнения особых заданий."),
	ROLE_HK47 = list("Дроид HK-47", "Дроид-ассасин, который выполняет контракты и служит своему хозяину."),
	ROLE_MONKEY = list("Обезьяна", "Участник режима с распространением обезьяньей инфекции."),
	ROLE_REVENANT = list("Ревенант", "Бестелесный дух, который питается жизненной энергией и мешает экипажу."),
	ROLE_VOIDWALKER = list("Скиталец пустоты", "Стеклоподобное существо, которое похищает живых в космос и возвращает изменёнными."),
	ROLE_RAT_KING = list("Крысиный король", "Собирает выводок и расширяет своё крысиное королевство."),
	ROLE_ABDUCTOR = list("Абдуктор", "Вместе с напарником похищает членов экипажа для инопланетных экспериментов."),
	ROLE_DEVIL = list("Дьявол", "Предлагает сделки и собирает души по контрактам."),
	ROLE_SERVANT_OF_RATVAR = list("Слуга Ратвара", "Собирает последователей и защищает Ковчег Ратвара."),
	ROLE_OVERTHROW = list("Спящий агент", "Участвует в перевороте в классическом режиме «Переворот»."),
	ROLE_SENTIENCE = list("Оживлённое существо", "Роль для призраков: можно взять под управление существо, получившее разум."),
	ROLE_SYNDICATE_MONKEY = list("Обезьяна-агент InteQ", "Роль для призраков: появляется по вызову агента или оперативника через маяк подкрепления."),
	ROLE_HERETIC = list("Еретик", "Изучает запретные знания, проводит ритуалы и стремится к вознесению."),
	ROLE_BLOODSUCKER = list("Кровосос", "Вампир, который питается кровью, обустраивает логово и набирает вассалов."),
	ROLE_SPACE_DRAGON = list("Космический дракон", "Открывает разломы и призывает карпов на станцию."),
	ROLE_TERROR_SPIDER = list("Паук ужаса", "Член выводка пауков ужаса, который может захватить станцию."),
	ROLE_MASS_SHOOTER = list("Массовый стрелок", "Роль для призраков. Может появиться с 30-й минуты в Dynamic Medium."),
))

GLOBAL_LIST_INIT(antag_preference_groups, list(
	"Начало раунда" = list(
		ROLE_TRAITOR, ROLE_RENEGADE, ROLE_BROTHER, ROLE_OPERATIVE, ROLE_SLAVER, ROLE_CHANGELING, ROLE_WIZARD,
		ROLE_MALF, ROLE_REV, ROLE_CULTIST, ROLE_MONKEY, ROLE_SERVANT_OF_RATVAR,
		ROLE_HERETIC, ROLE_BLOB, ROLE_ALIEN, ROLE_ABDUCTOR,
	),
	"В ходе раунда" = list(
		ROLE_TRAITOR, ROLE_BROTHER, ROLE_OPERATIVE, ROLE_CHANGELING, ROLE_CHANGELING_MIDROUND, ROLE_WIZARD,
		ROLE_REV, ROLE_HERETIC, ROLE_CULTIST, ROLE_SERVANT_OF_RATVAR, ROLE_BLOB,
		ROLE_ALIEN, ROLE_ABDUCTOR, ROLE_DEVIL, ROLE_NINJA, ROLE_HK47, ROLE_REVENANT, ROLE_RAT_KING,
		ROLE_SLAVER, ROLE_SYNDICATE_MONKEY, ROLE_SPACE_DRAGON, ROLE_TERROR_SPIDER,
		ROLE_NIGHTMARE, ROLE_FUGITIVE, ROLE_SWARMER, ROLE_MASS_SHOOTER, ROLE_GLITCH,
		ROLE_VOIDWALKER,
	),
	"Позднее прибытие" = list(ROLE_TRAITOR, ROLE_REV, ROLE_HERETIC, ROLE_CHANGELING),
	"Классические режимы" = list(ROLE_OVERTHROW, ROLE_BLOODSUCKER),
	"Дополнительные роли призраков" = list(ROLE_SENTIENCE),
))

// Группа меню -> этап выдачи (ANTAG_STAGE_*). Одна роль может входить в
// несколько групп с разными этапами: её карточки тогда независимы, а классические
// режимы отбираются в лобби на старте раунда, гост-роли - в ходе раунда.
GLOBAL_LIST_INIT(antag_preference_group_stages, list(
	"Начало раунда" = ANTAG_STAGE_ROUNDSTART,
	"В ходе раунда" = ANTAG_STAGE_MIDROUND,
	"Позднее прибытие" = ANTAG_STAGE_LATEJOIN,
	"Классические режимы" = ANTAG_STAGE_ROUNDSTART,
	"Дополнительные роли призраков" = ANTAG_STAGE_MIDROUND,
))

/datum/asset/spritesheet_batched/antag_preferences
	name = "antagprefs"

/datum/asset/spritesheet_batched/antag_preferences/create_spritesheets()
	// WhiteMoon-Station and its upstream sprite contributors, CC BY-SA 3.0.
	// https://github.com/BlueMoon-Labs/WhiteMoon-Station/tree/933164596cc3156ba7a333d1047c72e3339878d3
	// Imported portraits retain their original frames; BlueMoon humanoids use
	// WhiteMoon's finish_preview_icon framing (115px, west 8px, south 30px, 96px crop).
	// Voidwalker portrait: NovaSector, CC BY-SA 3.0; see the voidwalker module README.
	for(var/role in GLOB.antag_preference_cards)
		if(role == ROLE_RENEGADE)
			continue
		var/sprite_key = ckey(role)
		insert_icon(sprite_key, uni_icon('icons/ui_icons/tgui/antag_preferences.dmi', sprite_key))

/datum/preferences
	var/tmp/list/antag_role_bans
	/// Замена общего кэша означает, что ограничения могли измениться с последней проверки меню.
	var/tmp/list/antag_ban_cache_source
	var/tmp/datum/weakref/antag_ban_client
	var/tmp/antag_ban_query_pending = FALSE

/datum/preferences/proc/refresh_antag_preference_bans(client/player_client)
	if(!player_client || player_client != parent || !CONFIG_GET(flag/sql_enabled))
		return
	var/datum/weakref/request_client = WEAKREF(player_client)
	if(antag_ban_query_pending && antag_ban_client == request_client)
		return
	var/player_ckey = player_client.ckey
	antag_ban_client = request_client
	antag_ban_cache_source = player_client.jobbancache
	antag_ban_query_pending = TRUE
	antag_role_bans = null
	var/list/bans = query_antag_preference_bans(player_ckey)
	if(QDELETED(src) || antag_ban_client != request_client)
		return
	antag_ban_query_pending = FALSE
	if(player_client && player_client == parent)
		antag_role_bans = bans

/// Снимок меню публикуется только после успешного запроса, включая ответ без банов.
/datum/preferences/proc/query_antag_preference_bans(player_ckey)
	if(!SSdbcore.Connect())
		return null
	var/datum/db_query/query = SSdbcore.NewQuery({"
		SELECT DISTINCT job FROM [format_table_name("ban")]
		WHERE ckey = :ckey
		AND (bantype = 'JOB_PERMABAN' OR (bantype = 'JOB_TEMPBAN' AND expiration_time > NOW()))
		AND (unbanned IS NULL OR unbanned = 0)
	"}, list("ckey" = player_ckey))
	if(!query)
		return null
	if(!query.Execute())
		qdel(query)
		return null
	var/list/bans = list()
	while(query.NextRow())
		bans += query.item[1]
	qdel(query)
	return bans

/datum/preferences/proc/build_antag_preferences_data(mob/user)
	var/list/roles = list()
	var/client/player_client = user?.client
	if(antag_ban_status(player_client) == "loading" && !antag_ban_query_pending)
		INVOKE_ASYNC(src, PROC_REF(refresh_antag_preference_bans), player_client)
	var/ban_status = antag_ban_status(player_client)
	var/list/bans = ban_status == "ready" ? antag_role_bans : null
	for(var/role in GLOB.antag_preference_cards)
		var/list/card = GLOB.antag_preference_cards[role]
		var/enabled = (role in be_special)
		roles[role] = list(
			"name" = card[1],
			"description" = card[2],
			"sprite" = role == ROLE_RENEGADE ? ckey(ROLE_TRAITOR) : ckey(role),
			"priority" = enabled ? (be_special[role] == ANTAG_PRIORITY_HIGH && !isnull(be_special[role]) ? ANTAG_PRIORITY_HIGH : ANTAG_PRIORITY_LOW) : ANTAG_PRIORITY_DISABLED,
			"banned" = !!antag_preference_banned(role, bans),
		)
	var/list/groups = list()
	for(var/group_name in GLOB.antag_preference_groups)
		var/stage = GLOB.antag_preference_group_stages[group_name]
		var/list/priorities = list()
		for(var/role in GLOB.antag_preference_groups[group_name])
			priorities[role] = antag_preference_priority_for_stage(role, stage)
		groups += list(list(
			"name" = group_name,
			"stage" = stage,
			"roles" = GLOB.antag_preference_groups[group_name],
			"priorities" = priorities,
		))
	return list(
		"antag_roles" = roles,
		"antag_groups" = groups,
		"antag_ban_status" = ban_status,
	)

/// Этапы выдачи, на которых роль встречается в меню. Нужен, чтобы понять,
/// когда поэтапное выключение исчерпало все карточки роли и её можно снимать
/// из общего be_special.
/datum/preferences/proc/antag_role_stages(role)
	var/list/stages = list()
	for(var/group_name in GLOB.antag_preference_groups)
		if(role in GLOB.antag_preference_groups[group_name])
			var/stage = GLOB.antag_preference_group_stages[group_name]
			if(!(stage in stages))
				stages += stage
	return stages

/// Включена ли роль именно на этом этапе (ANTAG_STAGE_*), без проверки общего
/// NO_ANTAG. Этап null - только общий список be_special, как раньше.
/datum/preferences/proc/antag_preference_enabled_for_stage(role, stage)
	if(!(role in be_special))
		return FALSE
	if(!stage)
		return TRUE
	var/list/disabled_stages = be_special_stage_disabled[role]
	return !(islist(disabled_stages) && (stage in disabled_stages))

/// Согласие на роль с учётом общего запрета антагонистов и этапа выдачи.
/datum/preferences/proc/has_antag_preference(role, stage)
	if(toggles & NO_ANTAG)
		return FALSE
	return antag_preference_enabled_for_stage(role, stage)

// Общий запрет не меняет выбранные роли и отдельное согласие на мидраунд.
// Лобби и открытые настройки должны показывать одно и то же состояние.
/datum/preferences/proc/set_antag_roles_enabled(enabled)
	if(enabled)
		toggles &= ~NO_ANTAG
	else
		toggles |= NO_ANTAG
	if(isnewplayer(parent?.mob))
		parent << output(!(toggles & NO_ANTAG), "bm_lobby_browser:bm_toggle_antag")
	SStgui.update_uis(src)

/// Приоритет карточки на этапе в виде UI: выключенная на этапе роль
/// отчитывается как DISABLED, даже если в общем списке она ещё есть.
/datum/preferences/proc/antag_preference_priority_for_stage(role, stage)
	if(!antag_preference_enabled_for_stage(role, stage))
		return ANTAG_PRIORITY_DISABLED
	return be_special[role] == ANTAG_PRIORITY_HIGH && !isnull(be_special[role]) ? ANTAG_PRIORITY_HIGH : ANTAG_PRIORITY_LOW

/// Выставить настройку роли на одном этапе, не трогая остальные карточки той
/// же роли. Отрицательный приоритет - выключить только этот этап; роль
/// целиком уходит из be_special лишь когда выключены все её этапы.
/datum/preferences/proc/set_antag_preference_for_stage(role, stage, priority)
	if(!(role in GLOB.special_roles) || !(stage in list(ANTAG_STAGE_ROUNDSTART, ANTAG_STAGE_MIDROUND, ANTAG_STAGE_LATEJOIN)))
		return FALSE
	if(priority < 0)
		if(!antag_preference_enabled_for_stage(role, stage))
			return FALSE
		var/list/disabled_stages = be_special_stage_disabled[role]
		if(!islist(disabled_stages))
			disabled_stages = list()
			be_special_stage_disabled[role] = disabled_stages
		disabled_stages |= stage
		var/all_disabled = TRUE
		for(var/relevant_stage in antag_role_stages(role))
			if(!(relevant_stage in disabled_stages))
				all_disabled = FALSE
				break
		if(all_disabled)
			while(role in be_special)
				be_special -= role
			be_special_stage_disabled -= role
		return TRUE
	var/changed = FALSE
	var/was_in_be_special = (role in be_special)
	if(!was_in_be_special || be_special[role] != priority)
		be_special[role] = priority
		changed = TRUE
	var/list/disabled_stages = be_special_stage_disabled[role]
	if(!islist(disabled_stages))
		disabled_stages = list()
		be_special_stage_disabled[role] = disabled_stages
	if(stage in disabled_stages)
		disabled_stages -= stage
		changed = TRUE
	if(!was_in_be_special)
		// Роль включают с нуля именно на этом этапе: остальные её этапы
		// остаются выключенными, иначе клик по одной карточке включил бы все.
		for(var/relevant_stage in antag_role_stages(role))
			if(relevant_stage != stage && !(relevant_stage in disabled_stages))
				disabled_stages |= relevant_stage
				changed = TRUE
	if(!length(disabled_stages))
		be_special_stage_disabled -= role
	return changed

/datum/preferences/proc/antag_ban_status(client/player_client)
	if(!CONFIG_GET(flag/sql_enabled))
		return "ready"
	if(!player_client || player_client != parent)
		return "unavailable"
	if(antag_ban_query_pending || antag_ban_client?.resolve() != player_client || antag_ban_cache_source != player_client.jobbancache)
		return "loading"
	return islist(antag_role_bans) ? "ready" : "unavailable"

/datum/preferences/proc/antag_preference_banned(role, list/bans)
	var/list/card = GLOB.antag_preference_cards[role]
	var/ban_role = length(card) >= 3 ? card[3] : role
	return (ROLE_INTEQ in bans) || (ban_role in bans) || (role == ROLE_CHANGELING_MIDROUND && (ROLE_CHANGELING in bans))

/datum/preferences/proc/handle_antag_preferences_action(mob/user, action, list/params)
	var/client/player_client = user?.client
	if(!player_client)
		return FALSE
	var/ban_status = antag_ban_status(player_client)
	var/list/bans = antag_role_bans
	switch(action)
		if("retry_antag_bans")
			if(ban_status != "unavailable")
				return FALSE
			INVOKE_ASYNC(src, PROC_REF(refresh_antag_preference_bans), player_client)
			return TRUE
		if("set_antags")
			var/list/roles = params["roles"]
			var/enabled = params["enabled"]
			var/stage = params["stage"]
			if(!islist(roles) || !length(roles) || length(roles) > length(GLOB.special_roles) || !isnum(enabled) || !(enabled in list(TRUE, FALSE)))
				return FALSE
			if(!(stage in list(ANTAG_STAGE_ROUNDSTART, ANTAG_STAGE_MIDROUND, ANTAG_STAGE_LATEJOIN)))
				return FALSE
			if(enabled && ban_status != "ready")
				return FALSE
			var/changed = FALSE
			for(var/role in roles)
				if(!istext(role) || !(role in GLOB.antag_preference_cards))
					continue
				// Этап обязан быть этапом именно этой роли в меню: клиент не
				// должен выключать этап, которого у роли нет.
				if(!(stage in antag_role_stages(role)))
					continue
				if(enabled && antag_preference_enabled_for_stage(role, stage))
					continue
				if(enabled && antag_preference_banned(role, bans))
					continue
				if(set_antag_preference_for_stage(role, stage, enabled ? ANTAG_PRIORITY_HIGH : ANTAG_PRIORITY_DISABLED))
					changed = TRUE
			if(!changed)
				return FALSE
			save_preferences(silent = TRUE)
			return TRUE
		if("set_antag_priority")
			var/role = params["role"]
			var/priority = params["value"]
			var/stage = params["stage"]
			if(!istext(role) || !isnum(priority) || !(priority in list(ANTAG_PRIORITY_HIGH, ANTAG_PRIORITY_LOW)))
				return FALSE
			if(!(stage in list(ANTAG_STAGE_ROUNDSTART, ANTAG_STAGE_MIDROUND, ANTAG_STAGE_LATEJOIN)))
				return FALSE
			if(ban_status != "ready" || !(role in GLOB.antag_preference_cards) || !antag_preference_enabled_for_stage(role, stage) || antag_preference_banned(role, bans))
				return FALSE
			if(!set_antag_preference_for_stage(role, stage, priority))
				return FALSE
			save_preferences(silent = TRUE)
			return TRUE
	return FALSE
