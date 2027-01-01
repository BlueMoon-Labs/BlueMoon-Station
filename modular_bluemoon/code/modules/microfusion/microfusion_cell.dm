/obj/item/stock_parts/cell/microfusion
	name = "microfusion cell"
	desc = "Аккумулятор Micron Control Systems. Его можно заряжать только при установке в микрофузионную винтовку."
	icon = 'modular_bluemoon/code/modules/microfusion/icons/microfusion_cells.dmi'
	icon_state = "microfusion"
	w_class = WEIGHT_CLASS_NORMAL
	maxcharge = 1200
	chargerate = 0
	start_charged = FALSE
	ratingdesc = FALSE
	has_charge_overlay = FALSE
	var/list/attachments = list()
	var/max_attachments = 1
	var/obj/item/gun/microfusion/parent_gun
	var/stabilised = FALSE
	var/self_charging = FALSE
	var/meltdown = FALSE
	var/unstable_in_gun = FALSE

/obj/item/stock_parts/cell/microfusion/Destroy()
	parent_gun = null
	for(var/obj/item/microfusion_cell_attachment/attachment as anything in attachments)
		attachment.forceMove(drop_location())
	attachments.Cut()
	return ..()

/obj/item/stock_parts/cell/microfusion/Exited(atom/movable/gone, atom/new_location)
	. = ..()
	if(!QDELING(src) && (gone in attachments))
		var/obj/item/microfusion_cell_attachment/attachment = gone
		attachments -= attachment
		attachment.on_remove(src)
		update_icon()
		parent_gun?.recharge_newshot()
		parent_gun?.update_appearance()

/obj/item/stock_parts/cell/microfusion/proc/install_in_gun(obj/item/gun/microfusion/gun)
	parent_gun = gun
	chargerate = 300
	if(self_charging)
		START_PROCESSING(SSobj, src)

/// Отсоединяет ячейку от винтовки, сохраняя заряд. Вне винтовки ячейка не заряжается.
/obj/item/stock_parts/cell/microfusion/proc/uninstall_from_gun()
	parent_gun = null
	chargerate = 0
	STOP_PROCESSING(SSobj, src)
	update_icon()

/// Принудительно разряжает ячейку вручную.
/obj/item/stock_parts/cell/microfusion/proc/discharge()
	uninstall_from_gun()
	if(charge > 0)
		charge = 0
		do_sparks(4, FALSE, src)
		update_icon()

/obj/item/stock_parts/cell/microfusion/attack_self(mob/user)
	if(charge > 0)
		discharge()
		balloon_alert(user, "cell discharged")
		return
	return ..()

/obj/item/stock_parts/cell/microfusion/give(amount)
	. = ..()
	if(.)
		update_icon()
		if(parent_gun && !parent_gun.chambered)
			parent_gun.recharge_newshot()
		parent_gun?.update_appearance()

/obj/item/stock_parts/cell/microfusion/use(amount, can_explode = TRUE)
	. = ..()
	if(!. || amount <= 0)
		return
	if((!parent_gun || unstable_in_gun) && prob(10))
		start_meltdown()
	if(charge < amount && !self_charging)
		playsound(src, 'modular_bluemoon/code/modules/microfusion/sound/empty_alarm.ogg', 50, FALSE)
	update_icon()

/obj/item/stock_parts/cell/microfusion/emp_act(severity)
	var/instability_chance = charge * severity / 10000
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(!stabilised && prob(instability_chance))
		start_meltdown()
	update_icon()

/obj/item/stock_parts/cell/microfusion/proc/start_meltdown()
	if(meltdown)
		return
	meltdown = TRUE
	var/delay = rand(10, 15)
	say("Malfunction in [delay] seconds!")
	playsound(src, 'sound/machines/warning-buzzer.ogg', 30, FALSE)
	add_filter("rad_glow", 2, list("type" = "outline", "color" = "#ff5e0049", "size" = 2))
	addtimer(CALLBACK(src, PROC_REF(finish_meltdown)), delay SECONDS)

/obj/item/stock_parts/cell/microfusion/proc/finish_meltdown()
	remove_filter("rad_glow")
	playsound(src, 'sound/effects/spray.ogg', 70, FALSE)
	switch(rand(1, 4))
		if(1)
			charge = max(0, charge - 500)
		if(2)
			explode()
		if(3)
			empulse_using_range(get_turf(src), 4)
		if(4)
			radiation_pulse(get_turf(src), 350, range_modifier = 1, can_contaminate = FALSE)
	if(QDELETED(src))
		return
	meltdown = FALSE
	update_icon()
	parent_gun?.recharge_newshot()
	parent_gun?.update_appearance()

/obj/item/stock_parts/cell/microfusion/process(seconds_per_tick)
	if(!self_charging || !parent_gun)
		return PROCESS_KILL
	if(charge < maxcharge)
		give(20 * seconds_per_tick)
	if(!stabilised && SPT_PROB(1, seconds_per_tick))
		radiation_pulse(get_turf(src), 100, range_modifier = 1, can_contaminate = FALSE)

/obj/item/stock_parts/cell/microfusion/update_overlays()
	. = ..()
	if(charge > 0)
		. += percent() >= 98 ? "cell-o2" : "cell-o1"
	for(var/obj/item/microfusion_cell_attachment/attachment as anything in attachments)
		. += attachment.overlay_state

/obj/item/stock_parts/cell/microfusion/examine(mob/user)
	. = ..()
	. += span_notice("Charge: [round(charge, 0.1)]/[maxcharge] MF. Attachments: [length(attachments)]/[max_attachments].")
	. += span_notice("Use it in hand to discharge it. Use a screwdriver to remove attachments.")
	. += span_warning("It may malfunction if used outside a microfusion rifle.")
	for(var/obj/item/microfusion_cell_attachment/attachment as anything in attachments)
		. += span_notice("It has a [attachment.name] installed.")

/obj/item/stock_parts/cell/microfusion/attackby(obj/item/attacking_item, mob/living/user, params)
	if(!istype(attacking_item, /obj/item/microfusion_cell_attachment))
		return ..()
	var/obj/item/microfusion_cell_attachment/attachment = attacking_item
	if(length(attachments) >= max_attachments)
		balloon_alert(user, "no free attachment slot!")
		return TRUE
	if(locate(attachment.type) in attachments)
		balloon_alert(user, "already installed!")
		return TRUE
	if(user.transferItemToLoc(attachment, src))
		attachments += attachment
		attachment.on_install(src)
		playsound(src, 'modular_bluemoon/code/modules/microfusion/sound/attachment_install.ogg', 70, TRUE)
		balloon_alert(user, "attachment installed")
		update_icon()
	return TRUE

/obj/item/stock_parts/cell/microfusion/screwdriver_act(mob/living/user, obj/item/tool)
	if(!length(attachments))
		balloon_alert(user, "no attachments!")
		return TOOL_ACT_TOOLTYPE_SUCCESS
	for(var/obj/item/microfusion_cell_attachment/attachment as anything in attachments.Copy())
		attachment.forceMove(drop_location())
	tool.play_tool_sound(src)
	balloon_alert(user, "attachments removed")
	return TOOL_ACT_TOOLTYPE_SUCCESS

/obj/item/stock_parts/cell/microfusion/makeshift
	name = "makeshift microfusion cell"
	desc = "Пустая банка, набитая бытовыми батарейками. Отдалённо напоминает микрофузионную энергоячейку и может сбоить даже в совместимой винтовке."
	icon_state = "microfusion_makeshift"
	maxcharge = 600
	max_attachments = 0
	unstable_in_gun = TRUE

/obj/item/stock_parts/cell/microfusion/enhanced
	name = "enhanced microfusion cell"
	desc = "Микрофузионная энергоячейка второго поколения с большей ёмкостью, чем у стандартной модели."
	icon_state = "microfusion_enhanced"
	maxcharge = 1500

/obj/item/stock_parts/cell/microfusion/advanced
	name = "advanced microfusion cell"
	desc = "Микрофузионная энергоячейка третьего поколения с увеличенной ёмкостью и местом для трёх модулей."
	icon_state = "microfusion_advanced"
	maxcharge = 1700
	max_attachments = 3

/obj/item/stock_parts/cell/microfusion/bluespace
	name = "bluespace microfusion cell"
	desc = "Микрофузионная энергоячейка четвёртого поколения с блюспейс-хранилищем и местом для четырёх модулей."
	icon_state = "microfusion_bluespace"
	maxcharge = 2000
	max_attachments = 4

/obj/item/stock_parts/cell/microfusion/nanocarbon
	name = "nanocarbon fusion cell"
	desc = "Экспериментальная микрофузионная энергоячейка большой ёмкости, созданная для службы защиты активов НаноТрейзен."
	icon_state = "microfusion_nanocarbon"
	maxcharge = 30000
	max_attachments = 420

/datum/crafting_recipe/microfusion_cell
	name = "Makeshift Microfusion Cell"
	tools = list(TOOL_SCREWDRIVER, TOOL_WIRECUTTER, TOOL_WELDER)
	result = /obj/item/stock_parts/cell/microfusion/makeshift
	reqs = list(/obj/item/trash/can = 1, /obj/item/stack/sheet/iron = 1, /obj/item/stack/cable_coil = 1)
	time = 12 SECONDS
	category = CAT_MISCELLANEOUS
	subcategory = CAT_MISCELLANEOUS
