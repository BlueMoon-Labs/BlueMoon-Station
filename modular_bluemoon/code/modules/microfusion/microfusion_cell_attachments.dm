/obj/item/microfusion_cell_attachment
	name = "microfusion cell attachment"
	icon = 'modular_bluemoon/code/modules/microfusion/icons/microfusion_cells.dmi'
	w_class = WEIGHT_CLASS_NORMAL
	var/overlay_state

/obj/item/microfusion_cell_attachment/proc/on_install(obj/item/stock_parts/cell/microfusion/cell)
	return

/obj/item/microfusion_cell_attachment/proc/on_remove(obj/item/stock_parts/cell/microfusion/cell)
	return

/obj/item/microfusion_cell_attachment/overcapacity
	name = "overcapacity microfusion cell attachment"
	desc = "Вспомогательный конденсатор, увеличивающий ёмкость микрофузионной энергоячейки на 20%."
	icon_state = "attachment_overcapacity"
	overlay_state = "microfusion_overcapacity"
	var/added_capacity = 0

/obj/item/microfusion_cell_attachment/overcapacity/on_install(obj/item/stock_parts/cell/microfusion/cell)
	added_capacity = cell.maxcharge * 0.2
	cell.maxcharge += added_capacity

/obj/item/microfusion_cell_attachment/overcapacity/on_remove(obj/item/stock_parts/cell/microfusion/cell)
	cell.maxcharge = max(1, cell.maxcharge - added_capacity)
	cell.charge = min(cell.charge, cell.maxcharge)
	added_capacity = 0

/obj/item/microfusion_cell_attachment/stabiliser
	name = "stabilising microfusion cell attachment"
	desc = "Дополнительные удерживающие катушки предотвращают искрение и утечки радиации из самозаряжающихся энергоячеек."
	icon_state = "attachment_stabiliser"
	overlay_state = "microfusion_stabiliser"

/obj/item/microfusion_cell_attachment/stabiliser/on_install(obj/item/stock_parts/cell/microfusion/cell)
	cell.stabilised = TRUE

/obj/item/microfusion_cell_attachment/stabiliser/on_remove(obj/item/stock_parts/cell/microfusion/cell)
	cell.stabilised = FALSE

/obj/item/microfusion_cell_attachment/selfcharging
	name = "self-charging microfusion cell attachment"
	desc = "Обеспечивает медленную подзарядку, пока энергоячейка установлена в винтовке. Без стабилизатора возможна утечка радиации."
	icon_state = "attachment_selfcharge"
	overlay_state = "microfusion_selfcharge"

/obj/item/microfusion_cell_attachment/selfcharging/on_install(obj/item/stock_parts/cell/microfusion/cell)
	cell.self_charging = TRUE
	if(cell.parent_gun)
		START_PROCESSING(SSobj, cell)

/obj/item/microfusion_cell_attachment/selfcharging/on_remove(obj/item/stock_parts/cell/microfusion/cell)
	cell.self_charging = FALSE
	STOP_PROCESSING(SSobj, cell)
