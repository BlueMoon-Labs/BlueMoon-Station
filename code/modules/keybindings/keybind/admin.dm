/datum/keybinding/admin
	category = CATEGORY_ADMIN
	weight = WEIGHT_ADMIN

/datum/keybinding/admin/can_use(client/user)
	return user.holder ? TRUE : FALSE

/datum/keybinding/admin/admin_say
	hotkey_keys = list("F3")
	name = "admin_say"
	full_name = "Сказать админам"
	description = "Общение с другими администраторами."

/datum/keybinding/admin/admin_say/down(client/user)
	user.cmd_admin_say()
	return TRUE

/datum/keybinding/admin/admin_ghost
	hotkey_keys = list("F5")
	name = "admin_ghost"
	full_name = "Админ-призрак"
	description = "Стать призраком или вернуться в тело"

/datum/keybinding/admin/admin_ghost/down(client/user)
	user.admin_ghost()
	return TRUE

/datum/keybinding/admin/player_panel_new
	hotkey_keys = list("F6")
	name = "player_panel_new"
	full_name = "Новая панель игрока"
	description = "Открывает новую панель игрока"

/datum/keybinding/admin/player_panel_new/down(client/user)
	user.holder.player_panel_new()
	return TRUE

/datum/keybinding/admin/toggle_buildmode_self
	hotkey_keys = list("F7")
	name = "toggle_buildmode_self"
	full_name = "Режим строительства (для себя)"
	description = "Переключить режим строительства для себя"

/datum/keybinding/admin/toggle_buildmode_self/down(client/user)
	user.togglebuildmodeself()
	return TRUE

/datum/keybinding/admin/stealthmode
	hotkey_keys = list("CtrlF8")
	name = "stealth_mode"
	full_name = "Скрытие админ-ключа"
	description = "Переключить подмену админского ключа: ник вместо ключа, для призрака — ещё и невидимость"

/datum/keybinding/admin/stealthmode/down(client/user)
	user.stealth()
	return TRUE

/datum/keybinding/admin/invisimin
	hotkey_keys = list("F8")
	name = "invisimin"
	full_name = "Невидимость админа"
	description = "Переключает невидимость, как у призрака (не злоупотребляйте)"

/datum/keybinding/admin/invisimin/down(client/user)
	user.invisimin()
	return TRUE

/datum/keybinding/admin/deadsay
	hotkey_keys = list("F10")
	name = "dsay"
	full_name = "Сказать мёртвым"
	description = "Отправляет сообщение в чат мёртвых"

/datum/keybinding/admin/deadsay/down(client/user)
	user.dsay()
	return TRUE

/datum/keybinding/admin/deadmin
	hotkey_keys = list("Unbound")
	name = "deadmin"
	full_name = "Снять права админа"
	description = "Снимает ваши админские полномочия"

/datum/keybinding/admin/deadmin/down(client/user)
	user.deadmin()
	return TRUE

/datum/keybinding/admin/readmin
	hotkey_keys = list("Unbound")
	name = "readmin"
	full_name = "Вернуть права админа"
	description = "Возвращает ваши админские полномочия"

/datum/keybinding/admin/readmin/down(client/user)
	user.readmin()
	return TRUE

/datum/keybinding/admin/view_tags
	hotkey_keys = list("F9")
	name = "view_tags"
	full_name = "Просмотр меток"
	description = "Открыть меню просмотра меток"

/datum/keybinding/admin/view_tags/down(client/user)
	. = ..()
	if(.)
		return
	user.holder?.display_tags()
	return TRUE
