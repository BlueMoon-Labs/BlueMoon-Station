// Bluemoon ADD: Species-specific item eating adapted from Paradise's Vox diet.

/datum/component/vox_junk_diet // Bluemoon ADD
	dupe_mode = COMPONENT_DUPE_UNIQUE
	/// One timed bite at a time, even if the player clicks again before it finishes.
	var/chewing = FALSE

/datum/component/vox_junk_diet/Initialize()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/vox_junk_diet/RegisterWithParent()
	RegisterSignal(parent, COMSIG_PARENT_ATTACKBY, PROC_REF(on_attackby))

/datum/component/vox_junk_diet/UnregisterFromParent()
	UnregisterSignal(parent, COMSIG_PARENT_ATTACKBY)

/datum/component/vox_junk_diet/proc/on_attackby(mob/living/carbon/human/eater, obj/item/item, mob/living/user)
	SIGNAL_HANDLER
	if(eater != user || !isvox(eater) || (user.a_intent != INTENT_HELP && user.a_intent != INTENT_GRAB))
		return NONE
	if(item != eater.get_active_held_item())
		return NONE
	if(!get_bite_nutrition(item))
		if(istype(item, /obj/item/circuitboard) || istype(item, /obj/item/stock_parts))
			to_chat(eater, span_warning("Эту деталь нельзя съесть."))
			return COMPONENT_NO_AFTERATTACK
		return NONE
	if(!chewing && can_chew(eater, item))
		chewing = TRUE
		eater.DelayNextAction(CLICK_CD_MELEE)
		INVOKE_ASYNC(src, PROC_REF(chew_item), eater, item)
	return COMPONENT_NO_AFTERATTACK

/// Returns the nutrition per bite. Zero keeps the item out of this diet.
/datum/component/vox_junk_diet/proc/get_bite_nutrition(obj/item/item)
	if(QDELETED(item) || length(item.contents) || HAS_TRAIT(item, TRAIT_NODROP) || (item.item_flags & (ABSTRACT | DROPDEL)) || (item.resistance_flags & INDESTRUCTIBLE) || (item.flags_1 & NODECONSTRUCT_1))
		return 0
	var/obj/item/circuitboard/board = item
	if(istype(board))
		// Exact types only: special subtypes and repurposed boards are not necessarily replaceable.
		var/static/list/reprintable_boards = list(
			/obj/item/circuitboard,
			/obj/item/circuitboard/computer/arcade/amputation,
			/obj/item/circuitboard/computer/arcade/battle,
			/obj/item/circuitboard/computer/arcade/orion_trail,
			/obj/item/circuitboard/machine/autolathe,
			/obj/item/circuitboard/machine/biogenerator,
			/obj/item/circuitboard/machine/chem_dispenser,
			/obj/item/circuitboard/machine/chem_dispenser/drinks,
			/obj/item/circuitboard/machine/chem_dispenser/drinks/beer,
			/obj/item/circuitboard/machine/chem_master,
			/obj/item/circuitboard/machine/chem_master/condi,
			/obj/item/circuitboard/machine/deep_fryer,
			/obj/item/circuitboard/machine/dish_drive,
			/obj/item/circuitboard/machine/hydroponics,
			/obj/item/circuitboard/machine/microwave,
			/obj/item/circuitboard/machine/processor,
			/obj/item/circuitboard/machine/reagentgrinder,
			/obj/item/circuitboard/machine/recharger,
			/obj/item/circuitboard/machine/recycler,
			/obj/item/circuitboard/machine/seed_extractor,
			/obj/item/circuitboard/machine/smartfridge,
			/obj/item/circuitboard/machine/space_heater,
		)
		return ((board.type in reprintable_boards) && board.build_path == initial(board.build_path)) ? 20 : 0
	var/obj/item/stock_parts/part = item
	if(istype(part))
		var/obj/item/stock_parts/cell/cell = part
		if(istype(cell))
			// Custom cells can have the default rating despite being special equipment.
			var/static/list/ordinary_cells = list(
				/obj/item/stock_parts/cell,
				/obj/item/stock_parts/cell/empty,
				/obj/item/stock_parts/cell/crap,
				/obj/item/stock_parts/cell/crap/empty,
				/obj/item/stock_parts/cell/upgraded,
				/obj/item/stock_parts/cell/upgraded/plus,
				/obj/item/stock_parts/cell/high,
				/obj/item/stock_parts/cell/high/empty,
				/obj/item/stock_parts/cell/high/plus,
				/obj/item/stock_parts/cell/super,
				/obj/item/stock_parts/cell/super/empty,
			)
			if(cell.rigged || !(cell.type in ordinary_cells))
				return 0
		if(initial(part.rating) > 3)
			return 0
		switch(part.rating)
			if(1)
				return 5
			if(2)
				return 15
			if(3)
				return 30
		return 0
	if(istype(item, /obj/item/trash) || istype(item, /obj/item/paper))
		return 4
	if(istype(item, /obj/item/cigbutt) || item.type == /obj/item/shard)
		return 2
	var/obj/item/stack/scrap = item
	if(istype(scrap) && !scrap.is_cyborg && (istype(scrap, /obj/item/stack/sheet/cardboard) || istype(scrap, /obj/item/stack/cable_coil)))
		return 2
	var/obj/item/ammo_casing/casing = item
	if(istype(casing) && !casing.BB && (casing.projectile_type || casing.type == /obj/item/ammo_casing/spent))
		return 2
	return 0

/// Check the race, the held item and the mouth again after the timed action.
/datum/component/vox_junk_diet/proc/can_chew(mob/living/carbon/human/eater, obj/item/item)
	if(QDELETED(eater) || QDELETED(item) || eater != parent || !isvox(eater) || eater.incapacitated() || !CHECK_MOBILITY(eater, MOBILITY_USE) || item.loc != eater || eater.get_active_held_item() != item)
		return FALSE
	if(!eater.get_bodypart(BODY_ZONE_HEAD) || eater.is_mouth_covered(for_food = TRUE)) // Bluemoon EDIT
		to_chat(eater, span_warning("Чтобы поесть, нужен свободный рот."))
		return FALSE
	if(eater.nutrition >= NUTRITION_LEVEL_FULL || HAS_TRAIT(eater, TRAIT_NO_PROCESS_FOOD) || HAS_TRAIT(eater, TRAIT_NOHUNGER))
		to_chat(eater, span_warning("Сейчас вам не хочется это есть."))
		return FALSE
	return TRUE

/datum/component/vox_junk_diet/proc/chew_item(mob/living/carbon/human/eater, obj/item/item)
	if(QDELETED(src))
		return
	var/finished = do_after(eater, 1 SECONDS, target = item)
	if(QDELETED(src))
		return
	chewing = FALSE
	if(finished)
		consume_bite(eater, item)

/// Eat a loose item, one unit of a stack, or one of the three bites in a board.
/datum/component/vox_junk_diet/proc/consume_bite(mob/living/carbon/human/eater, obj/item/item)
	if(!can_chew(eater, item))
		return FALSE
	var/nutrition = get_bite_nutrition(item)
	if(!nutrition)
		return FALSE
	var/item_name = "[item]"
	var/finished_item = TRUE
	var/obj/item/stack/scrap = item
	var/obj/item/circuitboard/board = item
	if(istype(scrap))
		if(!scrap.use(1))
			return FALSE
		finished_item = QDELETED(scrap)
	else if(istype(board))
		board.vox_bites_taken++
		finished_item = board.vox_bites_taken >= 3
		if(finished_item)
			qdel(board)
	else
		qdel(item)
	eater.adjust_nutrition(nutrition, NUTRITION_LEVEL_FULL)
	playsound(eater, 'sound/items/eatfood.ogg', 40, TRUE)
	if(finished_item)
		eater.visible_message(span_notice("[eater] съедает [item_name]."), span_notice("Вы съедаете [item_name]."))
	else
		eater.visible_message(span_notice("[eater] откусывает кусочек от [item_name]."), span_notice("Вы откусываете кусочек от [item_name]."))
	return TRUE

/obj/item/circuitboard
	/// Bites are tracked on the board so that changing hands cannot restore it.
	var/vox_bites_taken = 0 // Bluemoon ADD

/obj/item/circuitboard/examine(mob/user) // Bluemoon ADD
	. = ..()
	if(vox_bites_taken)
		. += span_notice("На краях платы видны следы укусов.")
