/obj/item/forge_upgrade
	name = "forge module"
	desc = "Сменный модуль для кузнечного оборудования."
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "micro_mani"
	w_class = WEIGHT_CLASS_SMALL
	var/upgrade_stat = "speed"

/obj/item/forge_upgrade/speed
	name = "forge module: drive"
	desc = "Усиленный привод подачи. Ускоряет работу печи, станка и промывочной ванны."
	icon_state = "micro_mani"
	upgrade_stat = "speed"

/obj/item/forge_upgrade/precision
	name = "forge module: stabilizer"
	desc = "Стабилизатор рабочей зоны. Расширяет точные зоны и повышает качество обработки."
	icon_state = "micro_laser"
	upgrade_stat = "precision"

/obj/item/forge_upgrade/capacity
	name = "forge module: reservoir"
	desc = "Дополнительный резервуар. Увеличивает запас топлива, реагентов и воды."
	icon_state = "matter_bin"
	upgrade_stat = "capacity"

/obj/item
	var/forge_tool_upgrade = FALSE

/obj/item/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/forge_module))
		var/obj/item/forge_module/module = I
		return module.try_apply(src, user)
	return ..()

/obj/item/forge_module
	name = "equipment forge module"
	desc = "Тонкий модуль для установки в готовое снаряжение."
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "micro_mani"
	w_class = WEIGHT_CLASS_SMALL

/obj/item/forge_module/proc/try_apply(obj/item/target, mob/user)
	return FALSE

/obj/item/forge_module/tool_upgrade
	name = "tool acceleration module"
	desc = "Кузнечный модуль для инструментов. Ускоряет выполнение действий на 33%."
	icon_state = "micro_mani"
	color = "#8ee08e"

/obj/item/forge_module/tool_upgrade/try_apply(obj/item/target, mob/user)
	if(!istype(target))
		return FALSE
	if(!target.tool_behaviour || !target.toolspeed)
		to_chat(user, span_warning("[target] не является инструментом."))
		return TRUE
	if(target.forge_tool_upgrade)
		to_chat(user, span_warning("На [target] уже установлен модуль ускорения."))
		return TRUE
	target.forge_tool_upgrade = TRUE
	target.toolspeed = max(0.05, target.toolspeed * 0.67)
	target.desc += " Установлен кузнечный модуль ускорения."
	to_chat(user, span_notice("Вы устанавливаете [src] в [target]. Инструмент работает на 33% быстрее."))
	playsound(src, 'sound/items/deconstruct.ogg', 30, TRUE)
	qdel(src)
	return TRUE

/proc/forge_item_carried(obj/item/I)
	var/atom/current = I
	while(current)
		current = current.loc
		if(ismob(current))
			return TRUE
		if(!istype(current, /obj/item))
			return FALSE
	return FALSE

/obj/item/forge_module/battery
	name = "energy weapon recharger module"
	desc = "Кузнечный модуль для энергетического оружия. Медленно восстанавливает заряд ячейки."
	icon_state = "capacitor"
	color = "#6fb7ff"

/obj/item/forge_module/battery/try_apply(obj/item/target, mob/user)
	if(!istype(target, /obj/item/gun/energy))
		to_chat(user, span_warning("[target] не является энергетическим оружием."))
		return TRUE
	var/obj/item/gun/energy/gun = target
	if(!gun.cell)
		to_chat(user, span_warning("В [gun] нет ячейки питания."))
		return TRUE
	if(gun.GetComponent(/datum/component/forge_battery_recharger))
		to_chat(user, span_warning("В [gun] уже установлен модуль подзарядки."))
		return TRUE
	if(!gun.AddComponent(/datum/component/forge_battery_recharger))
		to_chat(user, span_warning("Модуль не подошёл к [gun]."))
		return TRUE
	to_chat(user, span_notice("Вы устанавливаете [src] в [gun]. Оружие теперь медленно восстанавливает заряд."))
	playsound(src, 'sound/items/deconstruct.ogg', 30, TRUE)
	qdel(src)
	return TRUE

/datum/component/forge_battery_recharger
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/obj/item/gun/energy/gun

/datum/component/forge_battery_recharger/Initialize()
	if(!istype(parent, /obj/item/gun/energy))
		return COMPONENT_INCOMPATIBLE
	gun = parent
	RegisterSignal(parent, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))
	START_PROCESSING(SSobj, src)

/datum/component/forge_battery_recharger/Destroy()
	STOP_PROCESSING(SSobj, src)
	gun = null
	return ..()

/datum/component/forge_battery_recharger/proc/on_examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_notice("Встроенный кузнечный модуль восстанавливает заряд ячейки.")

/datum/component/forge_battery_recharger/process(seconds_per_tick)
	if(!gun?.cell || gun.cell.charge >= gun.cell.maxcharge || !forge_item_carried(gun))
		return
	var/old_charge = gun.cell.charge
	gun.cell.give(max(1, gun.cell.maxcharge * 0.01 * seconds_per_tick))
	if(old_charge <= 0 && gun.cell.charge > 0)
		gun.recharge_newshot()
	gun.update_appearance()
