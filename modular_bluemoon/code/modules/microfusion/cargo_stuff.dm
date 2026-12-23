/datum/supply_pack/security/armory/mcr01_basic
	name = "Standard MCR-01 Microfusion Crate"
	desc = "Одна винтовка MCR-01 от Micron Control Systems и коробка с тремя запасными ячейками. Для открытия требуется доступ к оружейной."
	cost = CARGO_CRATE_VALUE * 6
	contains = list(/obj/item/gun/microfusion/mcr01, /obj/item/storage/box/microfusion_cells)
	crate_name = "standard MCR-01 microfusion crate"

/datum/supply_pack/security/armory/mcr01
	name = "MCR-01 Microfusion Crate"
	desc = "Четыре винтовки MCR-01 от Micron Control Systems с улучшенными ячейками и фазовыми излучателями. Для открытия требуется доступ к оружейной."
	cost = CARGO_CRATE_VALUE * 20
	contains = list(
		/obj/item/gun/microfusion/mcr01/advanced,
		/obj/item/gun/microfusion/mcr01/advanced,
		/obj/item/gun/microfusion/mcr01/advanced,
		/obj/item/gun/microfusion/mcr01/advanced,
	)
	crate_name = "MCR-01 Microfusion Crate"

/datum/supply_pack/security/microfusion
	name = "Assorted Microfusion Upgrade Crate"
	desc = "Две улучшенные ячейки и два фазовых излучателя для винтовок MCR-01. Требуется доступ СБ."
	cost = CARGO_CRATE_VALUE * 5
	contains = list(
		/obj/item/microfusion_phase_emitter/advanced,
		/obj/item/microfusion_phase_emitter/advanced,
		/obj/item/stock_parts/cell/microfusion/advanced,
		/obj/item/stock_parts/cell/microfusion/advanced,
	)
	crate_name = "Microfusion Upgrade Crate"

/datum/supply_pack/security/mcr01_disabler_modules
	name = "MCR-01 Disabler Modules Crate"
	desc = "Два стволовых модуля для MCR-01, заменяющих лазерный луч на нелетальный луч дизейблера. Требуется доступ СБ."
	cost = CARGO_CRATE_VALUE * 5
	contains = list(
		/obj/item/microfusion_gun_attachment/barrel/disabler,
		/obj/item/microfusion_gun_attachment/barrel/disabler,
	)
	crate_name = "MCR-01 disabler modules crate"

/datum/supply_pack/security/mcr01_attachments_a
	name = "MCR-01 Military Attachments Crate Type A"
	desc = "Два комплекта модулей для MCR-01. Каждый включает рукоять, планку крепления и модуль стрельбы очередями. Требуется доступ СБ."
	cost = CARGO_CRATE_VALUE * 14
	contains = list(
		/obj/item/microfusion_gun_attachment/grip,
		/obj/item/microfusion_gun_attachment/grip,
		/obj/item/microfusion_gun_attachment/rail,
		/obj/item/microfusion_gun_attachment/rail,
		/obj/item/microfusion_gun_attachment/barrel/repeater,
		/obj/item/microfusion_gun_attachment/barrel/repeater,
	)
	crate_name = "MCR-01 Military Attachments Crate Type A"

/datum/supply_pack/security/mcr01_attachments_type_b
	name = "MCR-01 Military Attachments Crate Type B"
	desc = "Три рукояти, три рассеивающие линзы, прицел и модуль Lance для MCR-01. Требуется доступ СБ."
	cost = CARGO_CRATE_VALUE * 16
	contains = list(
		/obj/item/microfusion_gun_attachment/grip,
		/obj/item/microfusion_gun_attachment/grip,
		/obj/item/microfusion_gun_attachment/grip,
		/obj/item/microfusion_gun_attachment/barrel/scatter,
		/obj/item/microfusion_gun_attachment/barrel/scatter,
		/obj/item/microfusion_gun_attachment/barrel/scatter,
		/obj/item/microfusion_gun_attachment/scope,
		/obj/item/microfusion_gun_attachment/barrel/lance,
	)
	crate_name = "MCR-01 Military Attachments Crate Type B"


/datum/supply_pack/security/mcr01_attachments_h
	name = "HCR-01 Military Attachments Crate Type H"
	desc = "Три бананиумовых излучателя, три бананиумовые накладки и три пирога от Honkicron Clownery Systems. Ящик пахнет бананами."
	cost = CARGO_CRATE_VALUE * 20
	contraband = TRUE
	contains = list(
		/obj/item/microfusion_gun_attachment/barrel/honk,
		/obj/item/microfusion_gun_attachment/barrel/honk,
		/obj/item/microfusion_gun_attachment/barrel/honk,
		/obj/item/microfusion_gun_attachment/camo/honk,
		/obj/item/microfusion_gun_attachment/camo/honk,
		/obj/item/microfusion_gun_attachment/camo/honk,
		/obj/item/reagent_containers/food/snacks/pie/cream,
		/obj/item/reagent_containers/food/snacks/pie/cream,
		/obj/item/reagent_containers/food/snacks/pie/cream,
	)
	crate_name = "MCR-01 Military Attachments Crate Type H"

/obj/item/storage/box/microfusion_cells
	name = "microfusion cell container"
	desc = "Ящик для запасных микрофузионных энергоячеек."
	icon = 'modular_bluemoon/code/modules/microfusion/icons/microfusion_cells.dmi'
	icon_state = "microfusion_box"
	illustration = null

/obj/item/storage/box/microfusion_cells/ComponentInitialize()
	. = ..()
	var/datum/component/storage/storage = GetComponent(/datum/component/storage)
	storage.max_items = 3
	storage.max_w_class = WEIGHT_CLASS_NORMAL
	storage.can_hold = typecacheof(/obj/item/stock_parts/cell/microfusion)

/obj/item/storage/box/microfusion_cells/PopulateContents()
	for(var/index in 1 to 3)
		new /obj/item/stock_parts/cell/microfusion(src)
