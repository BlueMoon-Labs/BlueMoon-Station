#define AUTOLATHE_EFFICIENCY_BASE 100 * 0.01	// базовая эффективность машины (В процентах, для игры 100% = 1)
#define AUTOLATHE_EFFICIENCY_STEP 9 * 0.01		// эффективность машины за тир деталей (В процентах)
#define AUTOLATHE_TIME_PROD_BASE 3.2 SECONDS
#define AUTOLATHE_TIME_PROD_AMMO 0.5 SECONDS
#define AUTOLATHE_MAX_BATCH 50

/obj/machinery/autolathe
	name = "autolathe"
	desc = "Собирает разнообразные предметы, используя запасы железа, стекла и других материалов."
	icon_state = "autolathe"
	density = TRUE
	use_power = IDLE_POWER_USE
	idle_power_usage = 10
	active_power_usage = 100
	circuit = /obj/item/circuitboard/machine/autolathe
	layer = BELOW_OBJ_LAYER

	var/operating = FALSE
	var/list/L = list()
	var/list/LL = list()
	var/hacked = FALSE
	var/disabled = FALSE
	var/shocked = FALSE
	var/hack_wire
	var/disable_wire
	var/shock_wire

	var/busy = FALSE

	///the multiplier for how much materials the created object takes from this machines stored materials
	var/creation_efficiency = AUTOLATHE_EFFICIENCY_BASE

	var/datum/design/being_built
	var/datum/techweb/stored_research
	var/base_price = 25
	var/hacked_price = 50

	var/list/categories = list(
							"Tools",
							"Electronics",
							"Construction",
							"T-Comm",
							"Security",
							"Machinery",
							"Medical",
							"Misc",
							"Dinnerware",
							"Imported"
							)

/obj/machinery/autolathe/Initialize(mapload)
	. = ..()
	set_wires(new /datum/wires/autolathe(src))
	stored_research = new /datum/techweb/specialized/autounlocking/autolathe

/obj/machinery/autolathe/Destroy()
	QDEL_NULL(wires)
	return ..()

/obj/machinery/autolathe/ui_interact(mob/user, datum/tgui/ui)
	. = ..()
	if(!is_operational())
		return

	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Autolathe", capitalize(src.name))
		ui.open()

	if(shocked && !(machine_stat & NOPOWER))
		if(shock(user,50))
			ui.close() //close the window if they got zapped successfully as to prevent them from getting zapped infinitely.

/obj/machinery/autolathe/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/spritesheet_batched/research_designs),
		get_asset_datum(/datum/asset/spritesheet_batched/sheetmaterials),
	)

/obj/machinery/autolathe/ui_static_data(mob/user)
	var/datum/asset/spritesheet_batched/research_designs/design_sheet = get_asset_datum(/datum/asset/spritesheet_batched/research_designs)
	var/description_file = "autolathe_descriptions.json"
	load_strings_file(description_file)
	var/list/descriptions = GLOB.string_cache[description_file]
	var/list/designs = list()
	for(var/id in stored_research.researched_designs)
		var/datum/design/design = SSresearch.techweb_design_by_id(id)
		if(!design)
			continue
		designs += list(list(
			id = design.id,
			name = design.name,
			desc = descriptions[id] || get_localized_design_description(design),
			categories = design.category,
			cost = get_design_cost(design),
			stack = ispath(design.build_path, /obj/item/stack),
			missing_icon = !design_sheet.sprites[design.id],
		))
	return list(
		"categories" = categories,
		"designs" = designs,
		"design_sizes" = design_sheet.oversized_icon_classes(),
	)

/obj/machinery/autolathe/proc/get_localized_design_description(datum/design/design)
	var/static/regex/cyrillic = regex(@"[А-Яа-яЁё]")
	if(design.desc && cyrillic.Find(design.desc))
		return strip_html_tags(design.desc)
	if(ispath(design.build_path, /atom))
		var/atom/product = design.build_path
		var/description = initial(product.desc)
		if(description && cyrillic.Find(description))
			return strip_html_tags(description)

/obj/machinery/autolathe/ui_data(mob/user)
	var/datum/component/material_container/materials = GetComponent(/datum/component/material_container)
	var/list/material_data = list()
	for(var/datum/material/material as anything in materials.materials)
		var/amount = materials.materials[material]
		if(amount > 0)
			material_data += list(list(
				id = material.name,
				name = vocabulary_to_ru(GLOB.mat_ru_nominative, material.name),
				amount = amount,
				color = material.color,
			))

	var/list/max_batches = list()
	if(!disabled && materials.total_amount > 0)
		for(var/id in stored_research.researched_designs)
			var/datum/design/design = SSresearch.techweb_design_by_id(id)
			if(!design)
				continue
			var/max_batch = get_max_batch(design, materials)
			if(max_batch > 0)
				max_batches[id] = max_batch

	return list(
		"materials" = material_data,
		"materialtotal" = materials.total_amount,
		"materialsmax" = materials.max_amount,
		"busy" = busy,
		"disabled" = disabled,
		"max_batches" = max_batches,
	)

/obj/machinery/autolathe/ui_act(action, params)
	. = ..()
	if(.)
		return
	if(action == "make")
		if(disabled)
			return
		if (!busy)
			var/datum/design/design = stored_research.isDesignResearchedID(params["id"])
			if(!design)
				return

			var/multiplier = text2num(params["multiplier"])
			if(!multiplier)
				to_chat(usr, span_alert("[src] only accepts a numerical multiplier!"))
				return
			var/is_stack = ispath(design.build_path, /obj/item/stack)
			var/batch_limit = is_stack ? min(AUTOLATHE_MAX_BATCH, design.maxstack) : AUTOLATHE_MAX_BATCH
			multiplier = clamp(round(multiplier), 1, batch_limit)

			var/coeff = (is_stack ? 1 : creation_efficiency) //stacks are unaffected by production coefficient
			var/total_amount = 0

			for(var/MAT in design.materials)
				total_amount += design.materials[MAT]

			var/power = max(2000, (total_amount)*multiplier/5) //Change this to use all materials

			var/datum/component/material_container/materials = GetComponent(/datum/component/material_container)

			var/list/materials_used = list()
			var/list/custom_materials = list() //These will apply their material effect, This should usually only be one.

			for(var/MAT in design.materials)
				var/datum/material/used_material = MAT
				var/amount_needed = design.materials[MAT] * coeff * multiplier
				if(istext(used_material)) //This means its a category
					var/list/list_to_show = list()
					for(var/i in SSmaterials.materials_by_category[used_material])
						if(materials.has_enough_of_material(i, amount_needed))
							list_to_show += i
					if(!length(list_to_show))
						to_chat(usr, span_alert("Недостаточно материалов для операции."))
						return

					used_material = tgui_input_list(usr, "Выберите [used_material]", "Custom Material", sort_list(list_to_show, GLOBAL_PROC_REF(cmp_typepaths_asc)))
					if(isnull(used_material))
						return //Didn't pick any material, so you can't build shit either.
					custom_materials[used_material] += amount_needed

				materials_used[used_material] = amount_needed

			if(QDELETED(src) || QDELETED(materials) || busy || disabled || !is_operational() || !stored_research.isDesignResearched(design))
				return
			if(materials.has_materials(materials_used))
				being_built = design
				busy = TRUE
				to_chat(usr, span_notice("You print [multiplier] item(s) from the [src]"))
				use_power(power)
				icon_state = "autolathe_n"
				var/time
				if(is_stack)
					time = AUTOLATHE_TIME_PROD_BASE
				else
					var/base_time = ispath(design.build_path, /obj/item/ammo_casing) ? AUTOLATHE_TIME_PROD_AMMO : AUTOLATHE_TIME_PROD_BASE
					time = (base_time * coeff * multiplier) ** 0.8
				playsound(src, 'sound/machines/prod.ogg', 50)
				addtimer(CALLBACK(src, PROC_REF(make_item), power, materials_used, custom_materials, multiplier, coeff, is_stack, usr), time)
				. = TRUE
			else
				to_chat(usr, span_alert("Недостаточно материалов для операции."))
		else
			to_chat(usr, span_alert("Автолат в процессе работы. Пожалуйста, дождитесь завершения предыдущей операции."))

/obj/machinery/autolathe/on_deconstruction()
	var/datum/component/material_container/materials = GetComponent(/datum/component/material_container)
	materials.retrieve_all()

/obj/machinery/autolathe/attackby(obj/item/O, mob/living/user, params)
	if(busy)
		balloon_alert(user, "Занято!")
		return TRUE

	if(user.a_intent == INTENT_HARM) //so we can hit the machine
		return ..()

	if(machine_stat)
		return TRUE

	if(istype(O, /obj/item/disk/design_disk))
		user.visible_message(span_notice("[user] begins to load \the [O] in \the [src]..."),
			balloon_alert(user, "Загрузка схемы..."),
			span_hear("You hear the chatter of a floppy drive."))
		busy = TRUE
		if(do_after(user, 14.4, target = src))
			var/obj/item/disk/design_disk/disky = O
			var/list/not_imported
			for(var/datum/design/blueprint as anything in disky.blueprints)
				if(!blueprint)
					continue
				if(blueprint.build_type & AUTOLATHE)
					stored_research.add_design(blueprint)
				else
					LAZYADD(not_imported, blueprint.name)
			if(not_imported)
				to_chat(user, span_warning("Следующие чертежи не удалось импортировать: [english_list(not_imported)]"))
		busy = FALSE
		update_static_data_for_all_viewers()
		return TRUE

	if(panel_open)
		balloon_alert(user, "Сначала нужно закрыть панель!")
		return FALSE

	return ..()

/obj/machinery/autolathe/screwdriver_act(mob/living/user, obj/item/I)
	. = ..()
	if(user.a_intent == INTENT_DISARM || HAS_TRAIT(I, TRAIT_NODROP))
		if(busy)
			balloon_alert(user, "Занято!")
			return STOP_ATTACK_PROC_CHAIN

		if(default_deconstruction_screwdriver(user, "autolathe_t", "autolathe", I))
			return STOP_ATTACK_PROC_CHAIN
	return ..()

/obj/machinery/autolathe/crowbar_act(mob/living/user, obj/item/I)
	. = ..()
	if(busy)
		balloon_alert(user, "Занято!")
		return STOP_ATTACK_PROC_CHAIN

	if(default_deconstruction_crowbar(I))
		return STOP_ATTACK_PROC_CHAIN

/obj/machinery/autolathe/multitool_act(mob/living/user, obj/item/I)
	. = ..()
	if(busy)
		balloon_alert(user, "Занято!")
		return STOP_ATTACK_PROC_CHAIN

	if(panel_open)
		wires.interact(user)
		return STOP_ATTACK_PROC_CHAIN

/obj/machinery/autolathe/wirecutter_act(mob/living/user, obj/item/I)
	. = ..()
	if(busy)
		balloon_alert(user, "Занято!")
		return STOP_ATTACK_PROC_CHAIN

	if(panel_open)
		wires.interact(user)
		return STOP_ATTACK_PROC_CHAIN

/obj/machinery/autolathe/proc/AfterMaterialInsert(obj/item/item_inserted, id_inserted, amount_inserted)
	if(istype(item_inserted, /obj/item/stack/ore/bluespace_crystal))
		use_power(MINERAL_MATERIAL_AMOUNT / 10)
	else if(custom_materials && custom_materials.len && custom_materials[SSmaterials.GetMaterialRef(/datum/material/glass)])
		flick("autolathe_r", src)//plays glass insertion animation by default otherwise
	else
		flick("autolathe_o", src)//plays metal insertion animation

		use_power(min(1000, amount_inserted / 100))

/obj/machinery/autolathe/proc/make_item(power, list/materials_used, list/picked_materials, multiplier, coeff, is_stack, mob/user)
	var/datum/component/material_container/materials = GetComponent(/datum/component/material_container)
	var/atom/A = drop_location()
	use_power(power)

	materials.use_materials(materials_used)

	if(is_stack)
		var/obj/item/stack/N = new being_built.build_path(A, multiplier, FALSE)
		N.update_appearance()
		N.autolathe_crafted(src)
	else
		for(var/i in 1 to multiplier)
			var/obj/item/new_item = new being_built.build_path(A)
			new_item.autolathe_crafted(src)

			if(length(picked_materials))
				new_item.set_custom_materials(picked_materials, 1 / multiplier) //Ensure we get the non multiplied amount
				for(var/x in picked_materials)
					var/datum/material/M = x
					if(!istype(M, /datum/material/glass) && !istype(M, /datum/material/iron))
						user.client.give_award(/datum/award/achievement/misc/getting_an_upgrade, user)
			econ_mark_station_made(new_item, being_built.materials)


	icon_state = "autolathe"
	busy = FALSE
	playsound(src, 'sound/machines/prod_done.ogg', 50)

/obj/machinery/autolathe/RefreshParts()
	var/mat_capacity = 0
	for(var/obj/item/stock_parts/matter_bin/new_matter_bin in component_parts)
		mat_capacity += new_matter_bin.rating*75000
	var/datum/component/material_container/materials = GetComponent(/datum/component/material_container)
	materials.max_amount = mat_capacity

	var/efficiency = AUTOLATHE_EFFICIENCY_BASE
	for(var/obj/item/stock_parts/manipulator/new_manipulator in component_parts)
		efficiency -= (new_manipulator.rating - 1) * AUTOLATHE_EFFICIENCY_STEP
	efficiency = round(efficiency, 0.01)
	creation_efficiency = max(0.15, efficiency) // creation_efficiency goes 1 -> 0.91 -> 0.82 -> 0.73 per level of manipulator efficiency
	update_static_data_for_all_viewers()

/obj/machinery/autolathe/examine_display_content(mob/user)
	var/datum/component/material_container/materials = GetComponent(/datum/component/material_container)
	. += "\
	– Хранится до <b>[materials.max_amount]</b> m/u.\n\
	– Затраты материалов: <b>[creation_efficiency*100]%</b>."

/obj/machinery/autolathe/proc/get_max_batch(datum/design/design, datum/component/material_container/materials)
	if(length(design.make_reagents) || !length(design.materials))
		return 0

	var/is_stack = ispath(design.build_path, /obj/item/stack)
	var/coeff = is_stack ? 1 : creation_efficiency
	var/max_batch = is_stack ? min(AUTOLATHE_MAX_BATCH, design.maxstack) : AUTOLATHE_MAX_BATCH
	for(var/material in design.materials)
		var/available = 0
		if(istext(material))
			// A custom material is chosen at print time; a batch uses one material from the category.
			for(var/choice in SSmaterials.materials_by_category[material])
				available = max(available, materials.get_material_amount(choice))
		else
			available = materials.get_material_amount(material)
		if(!available)
			return 0
		var/unit_cost = design.materials[material] * coeff
		if(unit_cost > 0)
			max_batch = min(max_batch, round(available / unit_cost))
	return max_batch


/obj/machinery/autolathe/proc/get_design_cost(datum/design/D)
	var/coeff = (ispath(D.build_path, /obj/item/stack) ? 1 : creation_efficiency)
	var/dat
	for(var/i in D.materials)
		if(istext(i)) //Category handling
			dat += "[D.materials[i] * coeff] [i] "
		else
			var/datum/material/M = i
			dat += "[D.materials[i] * coeff] [vocabulary_to_ru(GLOB.mat_ru_genitive, M.name)] "
	return dat

/obj/machinery/autolathe/proc/reset(wire)
	switch(wire)
		if(WIRE_HACK)
			if(!wires.is_cut(wire))
				adjust_hacked(FALSE)
		if(WIRE_SHOCK)
			if(!wires.is_cut(wire))
				shocked = FALSE
		if(WIRE_DISABLE)
			if(!wires.is_cut(wire))
				disabled = FALSE

/obj/machinery/autolathe/proc/shock(mob/user, prb)
	if(machine_stat & (BROKEN|NOPOWER)) // unpowered, no shock
		return FALSE
	if(!prob(prb))
		return FALSE
	var/datum/effect_system/spark_spread/s = new /datum/effect_system/spark_spread
	s.set_up(5, 1, src)
	s.start()
	if (electrocute_mob(user, get_area(src), src, 0.7, TRUE))
		return TRUE
	else
		return FALSE

/obj/machinery/autolathe/proc/adjust_hacked(state)
	hacked = state
	for(var/id in SSresearch.techweb_designs)
		var/datum/design/D = SSresearch.techweb_design_by_id(id)
		if((D.build_type & AUTOLATHE) && ("hacked" in D.category))
			if(hacked)
				stored_research.add_design(D)
			else
				stored_research.remove_design(D)
	update_static_data_for_all_viewers()

/obj/machinery/autolathe/hacked/Initialize(mapload)
	. = ..()
	adjust_hacked(TRUE)

//Called when the object is constructed by an autolathe
//Has a reference to the autolathe so you can do !!FUN!! things with hacked lathes
/obj/item/proc/autolathe_crafted(obj/machinery/autolathe/A)
	return

/obj/machinery/autolathe/secure
	name = "secured autolathe"
	desc = "Производит вещи, используя запасы железа, стекла и других материалов. Этот образец перепрограммирован без чертежей более \"опасных\" вещей."
	circuit = /obj/item/circuitboard/machine/autolathe/secure

/obj/machinery/autolathe/secure/Initialize(mapload)
	. = ..()
	// let's not leave the parent datum floating, right?
	if(stored_research)
		QDEL_NULL(stored_research)
	stored_research = new /datum/techweb/specialized/autounlocking/autolathe/public

/obj/machinery/autolathe/toy
	name = "autoylathe"
	desc = "Производит игрушки, используя пластик, железо и стекло."
	circuit = /obj/item/circuitboard/machine/autolathe/toy
	categories = list(
					"Toys",
					"Figurines",
					"Pistols",
					"Rifles",
					"Heavy",
					"Melee",
					"Armor",
					"Adult",
					"Misc",
					"Imported"
					)
/obj/machinery/autolathe/toy/Initialize(mapload)
	. = ..()
	// let's not leave the parent datum floating, right?
	if(stored_research)
		QDEL_NULL(stored_research)
	stored_research = new /datum/techweb/specialized/autounlocking/autolathe/toy

/obj/machinery/autolathe/toy/hacked/Initialize(mapload)
	. = ..()
	adjust_hacked(TRUE)

// override the base to allow plastics
/obj/machinery/autolathe/ComponentInitialize()
	var/list/extra_mats = list(/datum/material/plastic)
	AddComponent(/datum/component/material_container, SSmaterials.materialtypes_by_category[MAT_CATEGORY_RIGID] + extra_mats, 0, TRUE, null, null, CALLBACK(src, PROC_REF(AfterMaterialInsert)))

#undef AUTOLATHE_EFFICIENCY_BASE
#undef AUTOLATHE_EFFICIENCY_STEP
#undef AUTOLATHE_TIME_PROD_BASE
#undef AUTOLATHE_TIME_PROD_AMMO
#undef AUTOLATHE_MAX_BATCH
