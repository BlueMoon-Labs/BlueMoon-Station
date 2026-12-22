/obj/machinery/plantgenes
	name = "plant DNA manipulator"
	desc = "Продвинутое устройство для изменения генетической структуры растений."
	icon = 'icons/obj/hydroponics/equipment.dmi'
	icon_state = "dnamod"
	circuit = /obj/item/circuitboard/machine/plantgenes
	pass_flags = PASSTABLE | LETPASSTHROW
	flags_1 = DEFAULT_RICOCHET_1

	var/obj/item/seeds/seed
	var/obj/item/disk/plantgene/disk

	var/list/core_genes = list()
	var/list/reagent_genes = list()
	var/list/trait_genes = list()

	var/datum/plant_gene/target
	var/operation = ""
	var/operation_id = 0
	var/operation_error
	var/max_potency = 50 // See RefreshParts() for how these work
	var/max_yield = 2
	var/min_production = 12
	var/max_endurance = 10 // IMPT: ALSO AFFECTS LIFESPAN
	var/min_wchance = 67
	var/min_wrate = 10

/obj/machinery/plantgenes/RefreshParts() // Comments represent the max you can set per tier, respectively. seeds.dm [219] clamps these for us but we don't want to mislead the viewer.
	for(var/obj/item/stock_parts/manipulator/M in component_parts)
		if(M.rating > 3)
			max_potency = 95
		else
			max_potency = initial(max_potency) + (M.rating**3) // 53,59,77,95 	 Clamps at 100

		max_yield = initial(max_yield) + (M.rating*2) // 4,6,8,10 	Clamps at 10

	for(var/obj/item/stock_parts/scanning_module/SM in component_parts)
		if(SM.rating > 3) //If you create t5 parts I'm a step ahead mwahahaha!
			min_production = 1
		else
			min_production = 12 - (SM.rating * 3) //9,6,3,1. Requires if to avoid going below clamp [1]

		max_endurance = initial(max_endurance) + (SM.rating * 25) // 35,60,85,100	Clamps at 10min 100max

	for(var/obj/item/stock_parts/micro_laser/ML in component_parts)
		var/wratemod = ML.rating * 2.5
		min_wrate = FLOOR(10-wratemod,1) // 7,5,2,0	Clamps at 0 and 10	You want this low
		min_wchance = 67-(ML.rating*16) // 48,35,19,3 	Clamps at 0 and 67	You want this low
	for(var/obj/item/circuitboard/machine/plantgenes/vaultcheck in component_parts)
		if(istype(vaultcheck, /obj/item/circuitboard/machine/plantgenes/vault)) // TRAIT_DUMB BOTANY TUTS
			max_potency = 100
			max_yield = 10
			min_production = 1
			max_endurance = 100
			min_wchance = 0
			min_wrate = 0

/obj/machinery/plantgenes/update_icon_state()
	if((machine_stat & (BROKEN|NOPOWER)))
		icon_state = "dnamod-off"
	else
		icon_state = "dnamod"

/obj/machinery/plantgenes/update_overlays()
	. = ..()
	if(seed)
		. += "dnamod-dna"
	if(panel_open)
		. += "dnamod-open"

/obj/machinery/plantgenes/attackby(obj/item/I, mob/user, params)
	if(default_deconstruction_screwdriver(user, "dnamod", "dnamod", I))
		update_icon()
		return
	else if(default_unfasten_wrench(user, I))
		return
	if(default_deconstruction_crowbar(I))
		return
	if(iscyborg(user))
		return

	if(istype(I, /obj/item/seeds))
		if(seed)
			to_chat(user, span_warning("В устройство уже загружен образец!"))
		else
			if(!user.temporarilyRemoveItemFromInventory(I))
				return
			insert_seed(I)
			to_chat(user, span_notice("Вы загружаете [I] в устройство."))
			interact(user)
		return
	else if(istype(I, /obj/item/disk/plantgene))
		if (operation)
			to_chat(user, span_notice("Сначала завершите текущую операцию."))
			return
		eject_disk(user)
		if(!user.transferItemToLoc(I, src))
			return
		disk = I
		to_chat(user, span_notice("Вы загружаете [I] в устройство."))
		interact(user)
	else
		..()

/obj/machinery/plantgenes/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PlantDnaManipulator", "Манипулятор ДНК растений")
		ui.open()

/obj/machinery/plantgenes/ui_data(mob/user)
	if(operation && !can_perform_operation(operation, target))
		cancel_invalid_operation()
	var/list/data = list(
		"seed" = seed ? seed.name : null,
		"disk" = disk ? (disk.gene ? gene_name(disk.gene) : "Пустой диск") : null,
		"disk_read_only" = disk ? disk.read_only : FALSE,
		"disk_has_gene" = disk?.gene ? TRUE : FALSE,
		"disk_gene_type" = disk?.gene ? (istype(disk.gene, /datum/plant_gene/reagent) ? "reagent" : "trait") : null,
		"can_insert" = can_perform_operation("insert"),
		"has_products" = seed && seed.yield != -1,
		"core_genes" = gene_data(core_genes),
		"reagent_genes" = gene_data(reagent_genes),
		"trait_genes" = gene_data(trait_genes),
		"operation" = null,
		"operation_error" = operation_error,
	)
	if(operation)
		data["operation"] = list(
			"id" = operation_id,
			"type" = operation,
			"gene" = target ? gene_name(target) : gene_name(disk.gene),
		)
		if(operation == "extract" && istype(target, /datum/plant_gene/core))
			var/datum/plant_gene/core/gene = target
			var/extracted_value = extraction_value(gene)
			if(extracted_value != gene.value)
				data["operation"]["degraded_value"] = extracted_value
	return data

/obj/machinery/plantgenes/proc/gene_data(list/genes)
	var/list/data = list()
	for(var/datum/plant_gene/gene in genes)
		data += list(list(
			"id" = REF(gene),
			"name" = gene_name(gene),
			"can_extract" = can_perform_operation("extract", gene),
			"can_remove" = can_perform_operation("remove", gene),
			"can_replace" = can_perform_operation("replace", gene),
		))
	return data

/// Both the displayed buttons and confirmed actions use the same restrictions.
/obj/machinery/plantgenes/proc/can_perform_operation(op, datum/plant_gene/gene)
	if(!seed)
		return FALSE
	if(op == "insert")
		return seed.yield != -1 && disk?.gene && !istype(disk.gene, /datum/plant_gene/core) && disk.gene.can_add(seed) && !seed.is_gene_forbidden(disk.gene.type)
	if(!gene || !(gene in seed.genes))
		return FALSE
	if(!(gene in core_genes) && (seed.yield == -1 || (!(gene in reagent_genes) && !(gene in trait_genes))))
		return FALSE
	switch(op)
		if("extract")
			return disk && !disk.read_only && (gene.mutability_flags & PLANT_GENE_EXTRACTABLE)
		if("remove")
			return !istype(gene, /datum/plant_gene/core) && (gene.mutability_flags & PLANT_GENE_REMOVABLE)
		if("replace")
			return istype(gene, /datum/plant_gene/core) && (gene.mutability_flags & PLANT_GENE_REMOVABLE) && disk?.gene && istype(disk.gene, gene.type) && disk.gene.can_add(seed)
	return FALSE

/obj/machinery/plantgenes/proc/cancel_invalid_operation()
	operation_error = "Операция отменена: выбранный ген больше недоступен для этой операции."
	if(!seed)
		operation_error = "Операция отменена: образец больше не находится в устройстве."
	else if(operation != "remove" && !disk)
		operation_error = "Операция отменена: диск больше не находится в устройстве."
	else if(operation == "extract" && disk.read_only)
		operation_error = "Операция отменена: диск защищён от записи."
	else if(operation == "insert" || operation == "replace")
		operation_error = "Операция отменена: ген на диске больше не подходит для образца."
	operation = ""
	target = null

/obj/machinery/plantgenes/ui_act(action, list/params)
	if(..())
		return
	if(action == "abort")
		if(params["operation_id"] != operation_id)
			return
		operation = ""
		target = null
		operation_error = null
		return TRUE
	if(action == "confirm")
		if(!operation || params["operation_id"] != operation_id)
			return
		if(can_perform_operation(operation, target))
			perform_operation()
		else
			cancel_invalid_operation()
		operation = ""
		target = null
		return TRUE
	if(operation)
		return
	switch(action)
		if("eject_seed")
			if(seed)
				seed.forceMove(drop_location())
				seed.verb_pickup()
				seed = null
				update_genes()
				update_icon()
			else
				var/obj/item/seeds/held_seed = usr.get_active_held_item()
				if(istype(held_seed) && usr.temporarilyRemoveItemFromInventory(held_seed))
					insert_seed(held_seed)
			return TRUE
		if("eject_disk")
			var/obj/item/disk/plantgene/held_disk = usr.get_active_held_item()
			eject_disk(usr)
			if(istype(held_disk) && usr.transferItemToLoc(held_disk, src))
				disk = held_disk
			return TRUE
		if("insert", "remove", "extract", "replace")
			var/datum/plant_gene/gene
			if(seed && action != "insert" && istext(params["gene"]))
				gene = seed.get_gene(params["gene"])
			if(!can_perform_operation(action, gene))
				return
			operation = action
			target = gene
			operation_error = null
			operation_id++
			return TRUE

/obj/machinery/plantgenes/proc/perform_operation()
	switch(operation)
		if("remove")
			seed.genes -= target
			if(istype(target, /datum/plant_gene/trait/fire_resistance) && !(initial(seed.resistance_flags) & FIRE_PROOF))
				seed.resistance_flags &= ~FIRE_PROOF
			if(istype(target, /datum/plant_gene/reagent))
				seed.reagents_from_genes()
			repaint_seed()
		if("extract")
			disk.gene = target
			if(istype(target, /datum/plant_gene/core))
				var/datum/plant_gene/core/gene = target
				gene.value = extraction_value(gene)
			disk.update_name()
			qdel(seed)
			seed = null
			update_icon()
		if("replace")
			seed.genes -= target
			var/datum/plant_gene/core/gene = disk.gene.Copy()
			seed.genes += gene
			gene.apply_stat(seed)
			repaint_seed()
		if("insert")
			var/datum/plant_gene/gene = disk.gene.Copy()
			seed.genes += gene
			if(istype(gene, /datum/plant_gene/reagent))
				seed.reagents_from_genes()
			gene.apply_vars(seed)
			repaint_seed()
	update_genes()

/obj/machinery/plantgenes/proc/extraction_value(datum/plant_gene/core/gene)
	if(istype(gene, /datum/plant_gene/core/potency))
		return min(gene.value, max_potency)
	if(istype(gene, /datum/plant_gene/core/lifespan) || istype(gene, /datum/plant_gene/core/endurance))
		return min(gene.value, max_endurance)
	if(istype(gene, /datum/plant_gene/core/yield))
		return min(gene.value, max_yield)
	if(istype(gene, /datum/plant_gene/core/production))
		return max(gene.value, min_production)
	if(istype(gene, /datum/plant_gene/core/weed_rate))
		return max(gene.value, min_wrate)
	if(istype(gene, /datum/plant_gene/core/weed_chance))
		return max(gene.value, min_wchance)
	return gene.value

/// Localized display names without changing gene identifiers or reagent names elsewhere.
/obj/machinery/plantgenes/proc/gene_name(datum/plant_gene/gene)
	var/static/list/names = list(
		"Lifespan" = "Продолжительность жизни",
		"Endurance" = "Выносливость",
		"Production Speed" = "Скорость созревания",
		"Yield" = "Урожайность",
		"Potency" = "Потенция",
		"Stability" = "Стабильность",
		"Weed Growth Rate" = "Скорость роста сорняков",
		"Weed Vulnerability" = "Уязвимость к сорнякам",
		"Prosophobic Inclination" = "Устойчивость к видовым мутациям",
		"Symbiotic Resilience" = "Симбиотическая устойчивость",
		"Insulated Instability" = "Изоляция нестабильности",
		"Liquid Contents" = "Жидкое содержимое",
		"Slippery Skin" = "Скользкая кожура",
		"Electrical Activity" = "Электрическая активность",
		"Bioluminescence" = "Биолюминесценция",
		"Shadow Emission" = "Излучение тени",
		"White Bioluminescence" = "Белая биолюминесценция",
		"Red Bioluminescence" = "Красная биолюминесценция",
		"Yellow Bioluminescence" = "Жёлтая биолюминесценция",
		"Green Bioluminescence" = "Зелёная биолюминесценция",
		"Blue Bioluminescence" = "Синяя биолюминесценция",
		"Purple Bioluminescence" = "Фиолетовая биолюминесценция",
		"Pink Bioluminescence" = "Розовая биолюминесценция",
		"Teal Bioluminescence" = "Бирюзовая биолюминесценция",
		"Vivid Green Bioluminescence" = "Ярко-зелёная биолюминесценция",
		"Vivid Yellow Bioluminescence" = "Ярко-жёлтая биолюминесценция",
		"Amber Bioluminescence" = "Янтарная биолюминесценция",
		"Bluespace Activity" = "Блюспейс-активность",
		"Densified Chemicals" = "Уплотнённые реагенты",
		"Perennial Growth" = "Многолетний рост",
		"Capacitive Cell Production" = "Формирование аккумуляторных клеток",
		"Oculary Mimicry" = "Имитация глаз",
		"Hypodermic Prickles" = "Инъекционные шипы",
		"gaseous decomposition" = "Газообразное разложение",
		"Fire Resistance" = "Огнестойкость",
		"Invasive Spreading" = "Инвазивное распространение",
		"Weed Adaptation" = "Адаптация к сорнякам",
		"Fungal Vitality" = "Грибная жизнеспособность",
		"Obligate Carnivory" = "Облигатная плотоядность",
		"Expansive Decomposition" = "Пенное разложение",
		"Spore Emission" = "Выделение спор",
		"Fragile" = "Хрупкость",
		"Territorial" = "Территориальность",
		"Anomalous" = "Аномальность",
		"Nutriment" = "Питательные вещества",
		"Polypyrylium Oligomers" = "Олигомеры полипирилия",
		"Liquid Electricity" = "Жидкое электричество",
		"UNKNOWN" = "Неизвестный реагент",
	)
	var/display_name = names[gene.name] || gene.name
	if(istype(gene, /datum/plant_gene/core))
		var/datum/plant_gene/core/core_gene = gene
		return "[display_name]: [core_gene.value]"
	if(istype(gene, /datum/plant_gene/reagent))
		var/datum/plant_gene/reagent/reagent_gene = gene
		display_name = "Синтез: [display_name] ([reagent_gene.rate * 100]%)"
	if(!(gene.mutability_flags & PLANT_GENE_EXTRACTABLE))
		display_name += " (не извлекается)"
	if(!(gene.mutability_flags & PLANT_GENE_REMOVABLE))
		display_name += " (не удаляется)"
	return display_name

/obj/machinery/plantgenes/proc/insert_seed(obj/item/seeds/S)
	if(!istype(S) || seed)
		return
	S.forceMove(src)
	seed = S
	update_genes()
	update_icon()

/obj/machinery/plantgenes/proc/eject_disk(mob/user)
	if (disk && !operation)
		if(Adjacent(user) && !issilicon(user))
			if (!user.put_in_hands(disk))
				disk.forceMove(drop_location())
		else
			disk.forceMove(drop_location())
		disk = null
		update_genes()

/obj/machinery/plantgenes/proc/update_genes()
	core_genes = list()
	reagent_genes = list()
	trait_genes = list()

	if(seed)
		var/gene_paths = list(
			/datum/plant_gene/core/potency,
			/datum/plant_gene/core/yield,
			/datum/plant_gene/core/production,
			/datum/plant_gene/core/endurance,
			/datum/plant_gene/core/lifespan,
			/datum/plant_gene/core/weed_rate,
			/datum/plant_gene/core/weed_chance
			)
		for(var/a in gene_paths)
			core_genes += seed.get_gene(a)

		for(var/datum/plant_gene/reagent/G in seed.genes)
			reagent_genes += G

		for(var/datum/plant_gene/trait/G in seed.genes)
			trait_genes += G

/obj/machinery/plantgenes/proc/repaint_seed()
	if(!seed)
		return
	if(copytext(seed.name, 1, 13) == "experimental")//13 == length("experimental") + 1
		return // Already modded name and icon
	seed.name = "experimental " + seed.name
	seed.icon_state = "seed-x"

// Gene modder for seed vault ship, built with high tech alien parts.
/obj/machinery/plantgenes/seedvault
	circuit = /obj/item/circuitboard/machine/plantgenes/vault

/*
 *  Plant DNA disk
 */

/obj/item/disk/plantgene
	name = "plant data disk"
	desc = "Диск для хранения генетических данных растений."
	icon_state = "datadisk_hydro"
	custom_materials = list(/datum/material/iron=30, /datum/material/glass=10)
	var/datum/plant_gene/gene
	var/read_only = 0 //Well, it's still a floppy disk
	obj_flags = UNIQUE_RENAME

/obj/item/disk/plantgene/Initialize(mapload)
	. = ..()
	add_overlay("datadisk_gene")
	src.pixel_x = rand(-5, 5)
	src.pixel_y = rand(-5, 5)

/obj/item/disk/plantgene/update_name()
	if(gene)
		name = "[gene.get_name()] (plant data disk)"
	else
		name = "plant data disk"

/obj/item/disk/plantgene/attack_self(mob/user)
	read_only = !read_only
	to_chat(user, "<span class='notice'>You flip the write-protect tab to [src.read_only ? "protected" : "unprotected"].</span>")

/obj/item/disk/plantgene/examine(mob/user)
	. = ..()
	if(gene && (istype(gene, /datum/plant_gene/core/potency)))
		. += "<span class='notice'>Percent is relative to potency, not maximum volume of the plant.</span>"
	. += "The write-protect tab is set to [src.read_only ? "protected" : "unprotected"]."
