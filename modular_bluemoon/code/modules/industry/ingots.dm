/obj/item/ingot/forged
	name = "ingot"
	desc = "Универсальный слиток, готовый к обработке на станке."
	icon = 'modular_bluemoon/icons/obj/smith/forge_ingots.dmi'
	icon_state = "ingot_1"
	material_flags = NONE
	w_class = WEIGHT_CLASS_NORMAL
	throwforce = 5
	throw_speed = 2
	throw_range = 5
	var/datum/forge_material/forge_material
	var/quality = 0
	var/purity = 0
	var/blank_form = "ingot"

/obj/item/ingot/forged/Initialize(mapload, datum/forge_material/new_material, new_quality)
	. = ..()
	if(new_material)
		setup(new_material, new_quality)

/obj/item/ingot/forged/proc/setup(datum/forge_material/new_material, new_quality = 0)
	forge_material = new_material
	quality = clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX)
	workability = "shapeable"
	if(!forge_material)
		return
	icon_state = blank_form == "ingot" ? "ingot_[clamp(forge_material.tier + 1, 1, 5)]" : blank_form
	add_atom_colour(forge_material.color, FIXED_COLOUR_PRIORITY)
	var/list/ingot_materials = list()
	ingot_materials[forge_material.material_path] = FORGE_ITEM_MATERIAL_AMOUNT
	set_custom_materials(ingot_materials)
	if(forge_material.radiation)
		AddComponent(/datum/component/radioactive, forge_material.radiation, src, 0)
	if(forge_material.glow_range)
		set_light(forge_material.glow_range, 1, forge_material.glow_color)
	refresh_name()
	update_appearance()

/obj/item/ingot/forged/proc/refresh_name()
	if(!forge_material)
		return
	var/purity_prefix = purity > 0 ? "[forge_purity_item_name(purity)] " : ""
	name = "[purity_prefix][forge_quality_item_name(quality)] [forge_material.item_prefix] [forge_form_item_name(blank_form)]"
	desc = "[forge_material.desc]\n\nМатериал: [forge_material.name]. Качество: [forge_quality_name(quality)]. Чистота: [forge_purity_name(purity)]. Форма: [forge_form_title(blank_form)]."

/obj/item/ingot/forged/proc/add_purity(amount = 1)
	var/old_purity = purity
	purity = clamp(purity + amount, 0, FORGE_PURITY_MAX)
	if(purity != old_purity)
		refresh_name()
		update_appearance()
	return purity != old_purity

/obj/item/ingot/forged/examine(mob/user)
	. = ..()
	if(!forge_material)
		. += span_warning("Этот слиток не имеет корректного сплава. Сообщите об этом администрации.")
		return
	. += span_notice("Материал: <b>[forge_material.name]</b> (тир [forge_material.tier_label]).")
	. += span_notice("Качество: <b>[forge_quality_name(quality)]</b>.")
	. += span_notice("Чистота: <b>[forge_purity_name(purity)]</b> ([purity]/[FORGE_PURITY_MAX]).")
	. += span_notice("Подходит для дальнейшей обработки на кузнечном станке.")

/obj/item/ingot/forged/billet
	blank_form = "billet"

/obj/item/ingot/forged/blade
	blank_form = "blade"

/obj/item/ingot/forged/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/pen))
		to_chat(user, span_warning("Металл слишком твёрдый для надписей. Ренейминг слитков запрещён."))
		return TRUE
	return ..()
