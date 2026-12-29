// Структурированные меню без HTML. Действия и проверка доступа остаются у владельца окна.
/datum/proc/open_simple_menu(mob/user, datum/tgui/ui, title)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SimpleMenu", title)
		ui.open()
	return ui

/proc/tgui_menu_section(title, list/rows, text)
	return list("title" = title, "rows" = rows, "text" = text)

/proc/tgui_menu_row(label, value, list/buttons)
	return list("label" = label, "value" = value, "buttons" = buttons)

/proc/tgui_menu_button(label, action, list/params, disabled = FALSE, selected = FALSE)
	return list("label" = label, "action" = action, "params" = params, "disabled" = disabled, "selected" = selected)
