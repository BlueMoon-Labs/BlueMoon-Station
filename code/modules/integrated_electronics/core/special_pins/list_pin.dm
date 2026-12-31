// These pins contain a list.  Null is not allowed.
/datum/integrated_io/lists
	name = "list pin"
	data = list()

/datum/integrated_io/lists/ask_for_pin_data(mob/user)
	interact(user)

/datum/integrated_io/lists/proc/interact(mob/user)
	ui_interact(user)

/datum/integrated_io/lists/ui_interact(mob/user, datum/tgui/ui)
	if(!QDELETED(holder) && holder.check_interactivity(user))
		open_simple_menu(user, ui, "Список данных контакта")

/datum/integrated_io/lists/ui_host(mob/user)
	return holder

/datum/integrated_io/lists/ui_status(mob/user, datum/ui_state/state)
	if(QDELETED(holder) || !user || !holder.check_interactivity(user))
		return UI_CLOSE
	return user.shared_ui_interaction(holder)

/datum/integrated_io/lists/ui_data(mob/user)
	var/list/my_list = data
	var/list/rows = list(tgui_menu_row("Элементов", length(my_list), list(
		tgui_menu_button("Добавить", "add"),
		tgui_menu_button("Удалить", "remove"),
		tgui_menu_button("Изменить", "edit"),
		tgui_menu_button("Обменять", "swap"),
		tgui_menu_button("Очистить", "clear")
	)))
	var/i = 0
	for(var/line in my_list)
		i++
		rows += list(tgui_menu_row("№[i]", html_decode(strip_html(display_data(line), 0)), list(tgui_menu_button("Изменить", "edit", list("pos" = i)), tgui_menu_button("Удалить", "remove", list("pos" = i)))))
	return list("sections" = list(tgui_menu_section("Данные контакта", rows)))

/datum/integrated_io/lists/proc/can_edit_list(mob/user, list/expected_list)
	return !QDELETED(src) && !QDELETED(holder) && data == expected_list && holder.check_interactivity(user)

/datum/integrated_io/lists/proc/add_to_list(mob/user, var/new_entry)
	var/list/my_list = data
	if(!new_entry && user)
		new_entry = ask_for_data_type(user)
	if(user && !can_edit_list(user, my_list))
		return
	if(is_valid(new_entry))
		Add(new_entry)

/datum/integrated_io/lists/proc/Add(var/new_entry)
	var/list/my_list = data
	if(my_list.len > IC_MAX_LIST_LENGTH)
		my_list.Cut(Start=1,End=2)
	my_list.Add(new_entry)

/datum/integrated_io/lists/proc/remove_from_list_by_position(mob/user, var/position)
	var/list/my_list = data
	if(!my_list.len)
		to_chat(user, "<span class='warning'>The list is empty, there's nothing to remove.</span>")
		return
	if(!isnum(position) || position != round(position) || position < 1 || position > length(my_list))
		return
	var/target_entry = my_list[position]
	if(target_entry)
		my_list.Remove(target_entry)

/datum/integrated_io/lists/proc/remove_from_list(mob/user, var/target_entry)
	var/list/my_list = data
	if(!my_list.len)
		to_chat(user, "<span class='warning'>The list is empty, there's nothing to remove.</span>")
		return
	if(!target_entry)
		target_entry = tgui_input_list(user, "Какой элемент данных удалить?", "Удаление", my_list)
	if(can_edit_list(user, my_list) && target_entry)
		my_list.Remove(target_entry)

/datum/integrated_io/lists/proc/edit_in_list(mob/user, var/target_entry)
	var/list/my_list = data
	if(!my_list.len)
		to_chat(user, "<span class='warning'>The list is empty, there's nothing to modify.</span>")
		return
	if(!target_entry)
		target_entry = tgui_input_list(user, "Какой элемент данных изменить?", "Редактирование", my_list)
	if(can_edit_list(user, my_list) && target_entry && (target_entry in my_list))
		var/edited_entry = ask_for_data_type(user, target_entry)
		if(edited_entry && can_edit_list(user, my_list) && (target_entry in my_list))
			my_list[my_list.Find(target_entry)] = edited_entry

/datum/integrated_io/lists/proc/edit_in_list_by_position(mob/user, var/position)
	var/list/my_list = data
	if(!my_list.len)
		to_chat(user, "<span class='warning'>The list is empty, there's nothing to modify.</span>")
		return
	if(!isnum(position) || position != round(position) || position < 1 || position > length(my_list))
		return
	var/target_entry = my_list[position]
	if(target_entry)
		var/edited_entry = ask_for_data_type(user, target_entry)
		if(edited_entry && can_edit_list(user, my_list) && position <= length(my_list) && my_list[position] == target_entry)
			my_list[position] = edited_entry

/datum/integrated_io/lists/proc/swap_inside_list(mob/user, var/first_target, var/second_target)
	var/list/my_list = data
	if(my_list.len <= 1)
		to_chat(user, "<span class='warning'>The list is empty, or too small to do any meaningful swapping.</span>")
		return
	if(!first_target)
		first_target = tgui_input_list(user, "Выберите первый элемент для обмена.", "Обмен элементов", my_list)

	if(can_edit_list(user, my_list) && first_target)
		if(!second_target)
			second_target = tgui_input_list(user, "Выберите второй элемент для обмена.", "Обмен элементов", my_list - first_target)

		if(can_edit_list(user, my_list) && second_target && (first_target in my_list) && (second_target in my_list))
			var/first_pos = my_list.Find(first_target)
			var/second_pos = my_list.Find(second_target)
			my_list.Swap(first_pos, second_pos)

/datum/integrated_io/lists/proc/clear_list(mob/user)
	var/list/my_list = data
	my_list.Cut()

/datum/integrated_io/lists/scramble()
	var/list/my_list = data
	my_list = shuffle(my_list)
	push_data()

/datum/integrated_io/lists/write_data_to_pin(var/new_data)
	if(islist(new_data))
		var/list/new_list = new_data
		data = ic_weakref_list_entries(new_list.Copy(max(1,new_list.len - IC_MAX_LIST_LENGTH+1),0))
		holder.on_data_written()
	else if(isnull(new_data))	// Clear the list
		var/list/my_list = data
		my_list.Cut()
		holder.on_data_written()

/datum/integrated_io/lists/display_pin_type()
	return IC_FORMAT_LIST

/datum/integrated_io/lists/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	if(QDELETED(holder) || !holder.check_interactivity(usr))
		return
	var/list/my_list = data
	var/position = params["pos"]
	if(!isnull(position) && (!isnum(position) || position != round(position) || position < 1 || position > length(my_list)))
		return

	if(action == "add")
		add_to_list(usr)

	if(action == "swap")
		swap_inside_list(usr)

	if(action == "clear")
		clear_list(usr)

	if(action == "remove")
		if(position)
			remove_from_list_by_position(usr, position)
		else
			remove_from_list(usr)

	if(action == "edit")
		if(position)
			edit_in_list_by_position(usr, position)
		else
			edit_in_list(usr)

	if(!QDELETED(src) && !QDELETED(holder))
		SStgui.update_uis(holder)
	return TRUE

