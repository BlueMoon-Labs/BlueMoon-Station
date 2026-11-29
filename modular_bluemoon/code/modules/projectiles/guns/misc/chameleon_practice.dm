// Practice gun — порт chameleon-пушки из MyHornyHell (косметическая награда битраннерам).
// Подтип /obj/item/gun/energy/laser/chameleon: меняет облик на любое оружие,
// стреляет ненаносимыми снарядами (nodamage) с нулевой энергостоимостью.
// Отличие от базовой версии: восстановлены режимы огня (очередь/автомат),
// которые в BlueMoon-версии были фактически вырезаны — базовый chameleon
// копирует burst_size/fire_delay, но не пересобирает fire_select_modes
// и не добавляет компонент automatic_fire.

/obj/item/gun/energy/laser/chameleon/practice
	name = "practice gun"
	desc = "Тренировочный пистолет для отработки прицеливания. Принимает облик любого оружия, \
		стреляет безопасными учебными зарядами и не расходует энергию."
	ammo_type = list(/obj/item/ammo_casing/energy/chameleon)
	clumsy_check = 0
	item_flags = NONE
	pin = /obj/item/firing_pin
	cell_type = /obj/item/stock_parts/cell/bluespace

	var/disguise_burst_size = 1
	var/disguise_fire_delay = 2

/obj/item/gun/energy/laser/chameleon/practice/Initialize(mapload)
	. = ..()
	disguise_burst_size = burst_size
	disguise_fire_delay = fire_delay
	refresh_fire_modes()

/obj/item/gun/energy/laser/chameleon/practice/set_chameleon_gun(obj/item/gun/G, passthrough = TRUE)
	var/result = ..()
	if(result == FALSE)
		return result
	// Родитель копирует instance-значения, но gun/Initialize у всех стволов
	// сбрасывает burst_size в 1 — реальный размер очереди живёт в initial().
	if(istype(G))
		disguise_burst_size = initial(G.burst_size)
		disguise_fire_delay = G.fire_delay
		// в руках тоже копируем спрайты замаскированного оружия
		lefthand_file = G.lefthand_file
		righthand_file = G.righthand_file
	refresh_fire_modes()
	return result

/obj/item/gun/energy/laser/chameleon/practice/proc/refresh_fire_modes()
	fire_select_modes = list(SELECT_SEMI_AUTOMATIC)
	if(disguise_burst_size > 1)
		fire_select_modes.Add(SELECT_BURST_SHOT)
	fire_select_modes.Add(SELECT_FULLY_AUTOMATIC)
	sort_list(fire_select_modes, GLOBAL_PROC_REF(cmp_numeric_asc))

	if(!firemode_action && fire_select_modes.len > 1)
		firemode_action = new(src)
		firemode_action.button_icon_state = "fireselect_[fire_select]"
		firemode_action.UpdateButtons()

	// приводим instance-переменные к дефолтному полуавтоматическому состоянию,
	// иначе скопированный burst_size стрелял бы очередями даже в semi-режиме
	fire_select_index = 1
	fire_select = SELECT_SEMI_AUTOMATIC
	burst_size = 1
	fire_delay = disguise_fire_delay

	if(SELECT_FULLY_AUTOMATIC in fire_select_modes)
		LoadComponent(/datum/component/automatic_fire, fire_delay)
		var/datum/component/automatic_fire/auto_fire = GetComponent(/datum/component/automatic_fire)
		if(auto_fire)
			auto_fire.autofire_shot_delay = disguise_fire_delay
	else
		GetComponent(/datum/component/automatic_fire)?.RemoveComponent()

/obj/item/gun/energy/laser/chameleon/practice/fire_select()
	. = ..()
	// Родитель восстанавливает initial()-значения типа (burst_size=1, fire_delay=2),
	// а не значения замаскированного оружия — возвращаем их обратно.
	if(fire_select == SELECT_BURST_SHOT)
		burst_size = disguise_burst_size > 1 ? disguise_burst_size : 1
	else
		burst_size = 1
	fire_delay = disguise_fire_delay
