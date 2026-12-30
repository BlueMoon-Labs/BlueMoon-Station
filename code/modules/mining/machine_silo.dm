GLOBAL_DATUM(ore_silo_default, /obj/machinery/ore_silo)
GLOBAL_LIST_EMPTY(silo_access_logs)

/obj/machinery/ore_silo
	name = "ore silo"
	desc = "An all-in-one bluespace storage and transmission system for the station's mineral distribution needs."
	icon = 'icons/obj/mining.dmi'
	icon_state = "silo"
	density = TRUE
	circuit = /obj/item/circuitboard/machine/ore_silo

	var/list/holds = list()
	var/list/datum/component/remote_materials/connected = list()
	var/log_page = 1

/obj/machinery/ore_silo/Initialize(mapload)
	. = ..()
	var/static/list/materials_list = list(
		/datum/material/iron,
		/datum/material/glass,
		/datum/material/silver,
		/datum/material/gold,
		/datum/material/diamond,
		/datum/material/plasma,
		/datum/material/uranium,
		/datum/material/bananium,
		/datum/material/titanium,
		/datum/material/bluespace,
		/datum/material/plastic,
		)
	AddComponent(/datum/component/material_container, materials_list, INFINITY, allowed_types=/obj/item/stack, _disable_attackby=TRUE)
	if (!GLOB.ore_silo_default && mapload && is_station_level(z))
		GLOB.ore_silo_default = src

/obj/machinery/ore_silo/Destroy()
	if (GLOB.ore_silo_default == src)
		GLOB.ore_silo_default = null

	for(var/C in connected)
		var/datum/component/remote_materials/mats = C
		mats.disconnect_from(src)

	connected = null

	var/datum/component/material_container/materials = GetComponent(/datum/component/material_container)
	materials.retrieve_all()

	return ..()

/obj/machinery/ore_silo/proc/remote_attackby(obj/machinery/M, mob/user, obj/item/stack/I, remote = null)
	var/datum/component/material_container/materials = GetComponent(/datum/component/material_container)
	// stolen from /datum/component/material_container/proc/OnAttackBy
	if(user.a_intent != INTENT_HELP)
		return
	if(I.item_flags & ABSTRACT)
		return
	if(!istype(I) || (I.flags_1 & HOLOGRAM_1) || (I.item_flags & NO_MAT_REDEMPTION))
		to_chat(user, "<span class='warning'>[M] won't accept [I]!</span>")
		return
	var/item_mats = I.custom_materials & materials.materials
	if(!length(item_mats))
		to_chat(user, "<span class='warning'>[I] does not contain sufficient materials to be accepted by [M].</span>")
		return
	// assumes unlimited space...
	var/amount = I.amount
	materials.user_insert(I, user, remote)
	silo_log(M, "deposited", amount, "sheets", item_mats)
	return TRUE

/obj/machinery/ore_silo/attackby(obj/item/W, mob/user, params)
	if (istype(W, /obj/item/stack))
		return remote_attackby(src, user, W)
	return ..()

/obj/machinery/ore_silo/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, "Рудный силос")

/obj/machinery/ore_silo/ui_data(mob/user)
	var/datum/component/material_container/materials = GetComponent(/datum/component/material_container)
	var/list/material_rows = list()
	var/list/machine_rows = list()
	var/list/log_rows = list()
	for(var/M in materials.materials)
		var/datum/material/mat = M
		var/amount = materials.materials[M]
		var/sheets = round(amount) / MINERAL_MATERIAL_AMOUNT
		if(sheets)
			material_rows += list(tgui_menu_row(mat.name, "[sheets] листов", list(
				tgui_menu_button("Выдать 1", "eject", list("ref" = REF(mat), "amount" = 1), sheets < 1),
				tgui_menu_button("Выдать 20", "eject", list("ref" = REF(mat), "amount" = 20), sheets < 20)
			)))
	for(var/C in connected)
		var/datum/component/remote_materials/mats = C
		var/atom/parent = mats.parent
		var/hold_key = "[get_area(parent)]/[mats.category]"
		machine_rows += list(tgui_menu_row(parent.name, get_area_name(parent, TRUE), list(
			tgui_menu_button("Отключить", "remove", list("ref" = REF(mats))),
			tgui_menu_button(holds[hold_key] ? "Разрешить" : "Приостановить", "hold", list("ref" = REF(mats)))
		)))
	var/list/logs = GLOB.silo_access_logs[REF(src)]
	var/len = LAZYLEN(logs)
	var/num_pages = max(1, CEILING(len / 30, 1))
	var/page = clamp(log_page, 1, num_pages)
	log_rows += list(tgui_menu_row("Страница", "[page] / [num_pages]", list(
		tgui_menu_button("Назад", "page", list("page" = page - 1), page <= 1),
		tgui_menu_button("Далее", "page", list("page" = page + 1), page >= num_pages)
	)))
	for(var/i in (page - 1) * 30 + 1 to min(page * 30, len))
		var/datum/ore_silo_log/entry = logs[i]
		var/list/details = list()
		for(var/datum/material/material as anything in entry.materials)
			details += "[entry.amount < 0 ? "−" : "+"][round(entry.materials[material]) / MINERAL_MATERIAL_AMOUNT] [material.name]"
		var/action_label = entry.action == "deposited" ? "Внесено" : (entry.action == "ejected" ? "Выдано" : entry.action)
		log_rows += list(tgui_menu_row("[entry.timestamp] [entry.machine_name]", "[entry.area_name]: [action_label] [abs(entry.amount)] ([details.Join(", ")])"))
	return list("sections" = list(tgui_menu_section("Материалы", material_rows), tgui_menu_section("Подключённые устройства", machine_rows), tgui_menu_section("Журнал доступа", log_rows)))

/obj/machinery/ore_silo/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	if(!can_interact(usr) || !usr.canUseTopic(src))
		return
	add_fingerprint(usr)

	if(action == "remove" || action == "hold")
		var/datum/component/remote_materials/mats = locate(params["ref"]) in connected
		if (mats)
			if(action == "remove")
				mats.disconnect_from(src)
				connected -= mats
			else
				var/hold_key = "[get_area(mats.parent)]/[mats.category]"
				if(holds[hold_key])
					holds -= hold_key
				else
					holds[hold_key] = TRUE
			return TRUE
	else if(action == "eject")
		var/datum/component/material_container/materials = GetComponent(/datum/component/material_container)
		var/datum/material/eject_sheet = locate(params["ref"]) in materials.materials
		var/amount = params["amount"]
		if(!eject_sheet || !(amount in list(1, 20)))
			return
		var/count = materials.retrieve_sheets(amount, eject_sheet, drop_location())
		var/list/matlist = list()
		matlist[eject_sheet] = MINERAL_MATERIAL_AMOUNT
		silo_log(src, "ejected", -count, "sheets", matlist)
		return TRUE
	else if(action == "page" && isnum(params["page"]))
		var/list/logs = GLOB.silo_access_logs[REF(src)]
		log_page = clamp(round(params["page"]), 1, max(1, CEILING(LAZYLEN(logs) / 30, 1)))
		return TRUE

/obj/machinery/ore_silo/multitool_act(mob/living/user, obj/item/I)
	if(I.tool_behaviour == TOOL_MULTITOOL)
		to_chat(user, "<span class='notice'>You log [src] in the multitool's buffer.</span>")
		I.buffer = src
		return TRUE

/obj/machinery/ore_silo/proc/silo_log(obj/machinery/M, action, amount, noun, list/mats)
	if (!length(mats))
		return
	var/datum/ore_silo_log/entry = new(M, action, amount, noun, mats)

	var/list/datum/ore_silo_log/logs = GLOB.silo_access_logs[REF(src)]
	if(!LAZYLEN(logs))
		GLOB.silo_access_logs[REF(src)] = logs = list(entry)
	else if(!logs[1].merge(entry))
		logs.Insert(1, entry)

	updateUsrDialog()
	flick("silo_active", src)

/obj/machinery/ore_silo/examine(mob/user)
	. = ..()
	. += "<span class='notice'>[src] can be linked to techfabs, circuit printers and protolathes with a multitool.</span>"

/datum/ore_silo_log
	var/name  // for VV
	var/formatted  // for display

	var/timestamp
	var/machine_name
	var/area_name
	var/action
	var/noun
	var/amount
	var/list/materials

/datum/ore_silo_log/New(obj/machinery/M, _action, _amount, _noun, list/mats=list())
	timestamp = STATION_TIME_TIMESTAMP("hh:mm:ss", world.time)
	machine_name = M.name
	area_name = get_area_name(M, TRUE)
	action = _action
	amount = _amount
	noun = _noun
	materials = mats.Copy()
	for(var/each in materials)
		materials[each] *= abs(_amount)
	format()

/datum/ore_silo_log/proc/merge(datum/ore_silo_log/other)
	if (other == src || action != other.action || noun != other.noun)
		return FALSE
	if (machine_name != other.machine_name || area_name != other.area_name)
		return FALSE

	timestamp = other.timestamp
	amount += other.amount
	for(var/each in other.materials)
		materials[each] += other.materials[each]
	format()
	return TRUE

/datum/ore_silo_log/proc/format()
	name = "[machine_name]: [action] [amount]x [noun]"

	var/list/msg = list("([timestamp]) <b>[machine_name]</b> in [area_name]<br>[action] [abs(amount)]x [noun]<br>")
	var/sep = ""
	for(var/key in materials)
		var/datum/material/M = key
		var/val = round(materials[key]) / MINERAL_MATERIAL_AMOUNT
		msg += sep
		sep = ", "
		msg += "[amount < 0 ? "-" : "+"][val] [M.name]"
	formatted = msg.Join()

/obj/machinery/ore_silo/on_object_saved(var/depth = 0)
	if(depth >= 10)
		return ""
	var/dat
	var/datum/component/material_container/material_holder = GetComponent(/datum/component/material_container)
	for(var/each in material_holder.materials)
		var/amount = material_holder.materials[each] / MINERAL_MATERIAL_AMOUNT
		var/datum/material/material_datum = each
		while(amount > 0)
			var/amount_in_stack = max(1, min(50, amount))
			amount -= amount_in_stack
			dat += "[dat ? ",\n" : ""][material_datum.sheet_type]{\n\tamount = [amount_in_stack]\n\t}"
	return dat
