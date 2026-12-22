/// Мост особых предметов

/proc/forge_configure_smithing(obj/item/product, datum/forge_material/material, new_quality)
	if(!product || !material)
		return FALSE
	var/q = clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX)
	var/list/forge_materials = list()
	forge_materials[material.material_path] = FORGE_ITEM_MATERIAL_AMOUNT

	if(istype(product, /obj/item/mining_scanner/prospector))
		var/obj/item/mining_scanner/prospector/scanner = product
		scanner.set_custom_materials(forge_materials)
		scanner.add_atom_colour(material.color, FIXED_COLOUR_PRIORITY)
		switch(q)
			if(FORGE_QUALITY_MAX to INFINITY)
				scanner.range = 12
				scanner.cooldown = 10
			if(3)
				scanner.range = 9
				scanner.cooldown = 15
			if(2)
				scanner.range = 7
				scanner.cooldown = 20
			if(1)
				scanner.range = 5
				scanner.cooldown = 25
			if(0)
				scanner.range = 3
				scanner.cooldown = 35
			else
				scanner.range = 2
				scanner.cooldown = 50
		scanner.name = "[forge_quality_item_name(q)] [material.item_prefix] prospector's pickaxe"
		scanner.desc = "Кованый шахтёрский инструмент из [material.genitive]. Качество: [forge_quality_name(q)]. Радиус сканирования: [scanner.range], задержка: [round(scanner.cooldown / 10, 0.1)] с."
		return TRUE

	if(istype(product, /obj/item/melee/baton/stunsword/smithed))
		var/obj/item/melee/baton/stunsword/smithed/stunsword = product
		stunsword.set_custom_materials(forge_materials)
		stunsword.add_atom_colour(material.color, FIXED_COLOUR_PRIORITY)
		stunsword.force = max(1, round(initial(stunsword.force) * material.damage_mult + q * 1.5))
		stunsword.stamina_loss_amount += q
		stunsword.name = "[forge_quality_item_name(q)] [material.item_prefix] stundildo"
		stunsword.desc = "Кованое изделие из [material.genitive]. Качество: [forge_quality_name(q)]."
		return TRUE

	if(istype(product, /obj/item/storage/belt/sabre/forge))
		var/obj/item/storage/belt/sabre/forge/sheath = product
		sheath.set_custom_materials(forge_materials)
		sheath.add_atom_colour(material.color, FIXED_COLOUR_PRIORITY)
		sheath.name = "[forge_quality_item_name(q)] [material.item_prefix] sword sheath"
		sheath.desc = "Универсальные ножны из [material.genitive] для мечей. Качество: [forge_quality_name(q)]."
		return TRUE

	if(istype(product, /obj/item/smithing/coiled_sword))
		var/obj/item/smithing/coiled_sword/blank = product
		blank.set_custom_materials(forge_materials)
		blank.add_atom_colour(material.color, FIXED_COLOUR_PRIORITY)
		blank.quality = q
		blank.forge_material = material
		blank.name = "[forge_quality_item_name(q)] [material.item_prefix] raw coiled sword"
		blank.desc = "Сырая заготовка витого меча из [material.genitive]. Качество: [forge_quality_name(q)]. Окуните её в лаву, затем покройте базальтовым пеплом."
		return TRUE

	if(istype(product, /obj/item/melee/smith/coiled_sword))
		var/obj/item/melee/smith/coiled_sword/coiled = product
		coiled.set_custom_materials(forge_materials)
		coiled.add_atom_colour(material.color, FIXED_COLOUR_PRIORITY)
		coiled.quality = q
		coiled.force = max(1, round(initial(coiled.force) * material.damage_mult + q * 1.5))
		coiled.armour_penetration = max(0, round(initial(coiled.armour_penetration) * material.penetration_mult + q * 1.5))
		coiled.flame_power = max(1, 1 + q)
		coiled.name = "[forge_quality_item_name(q)] [material.item_prefix] coiled sword"
		coiled.desc = "Кованый витой меч из [material.genitive]. Качество: [forge_quality_name(q)]."
		return TRUE

	return FALSE
