/obj/item/forge_lootbox
	name = "forge lootbox"
	desc = "Запечатанный ящик с кованым изделием случайного качества. Откройте в руке."
	icon = 'icons/obj/mysterybox.dmi'
	icon_state = "giftbox_locked"
	w_class = WEIGHT_CLASS_SMALL
	var/opened = FALSE
	var/open_icon_state = "giftbox_open"
	var/max_material_tier = 3
	var/quality_bonus = 0
	var/list/product_pool = list(
		/obj/item/melee/forge/bastard_sword,
		/obj/item/melee/forge/falchion,
		/obj/item/melee/forge/knife,
		/obj/item/melee/forge/hammer_axe,
		/obj/item/melee/forge/telescopic_spear,
		/obj/item/clothing/head/helmet/forge,
		/obj/item/clothing/suit/armor/forge,
		/obj/item/clothing/gloves/forge,
		/obj/item/clothing/shoes/forge,
		/obj/item/pickaxe/forge,
		/obj/item/shovel/forge,
	)

/obj/item/forge_lootbox/attack_self(mob/user, modifiers)
	. = ..()
	if(.)
		return
	if(opened)
		to_chat(user, span_warning("[src] уже открыт."))
		return TRUE
	opened = TRUE
	icon_state = open_icon_state
	playsound(src, 'sound/effects/rustle1.ogg', 35, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.9, 1.1))
	to_chat(user, span_notice("Вы срываете печать с [src]."))
	addtimer(CALLBACK(src, PROC_REF(open_box), user), 0.6 SECONDS)
	return TRUE

/obj/item/forge_lootbox/proc/open_box(mob/user)
	if(QDELETED(src))
		return
	if(QDELETED(user))
		user = null
	var/list/materials = list()
	for(var/material_id in GLOB.forge_materials)
		var/datum/forge_material/material = GLOB.forge_materials[material_id]
		if(material.tier <= max_material_tier)
			materials += material
	if(!materials.len)
		return
	var/datum/forge_material/material = pick(materials)
	var/skill = user?.mind ? user.mind.get_skill_level(FORGE_SKILL) : 0
	var/quality = clamp(forge_quality_cap(skill) - 1 + pick(0, 0, 1) + quality_bonus, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX)
	var/product_path = pick(product_pool)
	var/obj/item/product = new product_path(get_turf(src))
	if(!product)
		qdel(src)
		return
	if(istype(product, /obj/item/melee/forge))
		var/obj/item/melee/forge/weapon = product
		weapon.configure(material, quality)
		var/datum/forge_affix/affix = roll_forge_affix(quality, 0, 0, "weapon", product, user)
		if(affix)
			affix.apply_to_weapon(product, quality)
	else if(istype(product, /obj/item/clothing/head/helmet/forge))
		var/obj/item/clothing/head/helmet/forge/helmet = product
		helmet.configure(material, quality)
	else if(istype(product, /obj/item/clothing/suit/armor/forge))
		var/obj/item/clothing/suit/armor/forge/chest = product
		chest.configure(material, quality)
	else if(istype(product, /obj/item/clothing/gloves/forge))
		var/obj/item/clothing/gloves/forge/gloves = product
		gloves.configure(material, quality)
	else if(istype(product, /obj/item/clothing/shoes/forge))
		var/obj/item/clothing/shoes/forge/boots = product
		boots.configure(material, quality)
	else if(istype(product, /obj/item/pickaxe/forge))
		var/obj/item/pickaxe/forge/pickaxe = product
		pickaxe.configure(material, quality)
	else if(istype(product, /obj/item/shovel/forge))
		var/obj/item/shovel/forge/shovel = product
		shovel.configure(material, quality)

	if(istype(product, /obj/item/clothing))
		var/datum/forge_affix/armor_affix = roll_forge_affix(quality, 0, 0, "armor", product, user)
		if(armor_affix)
			armor_affix.apply_to_armor(product, quality)

	if(user && user.put_in_hands(product))
		to_chat(user, span_notice("Из [src] выпадает [product.name] ([forge_quality_name(quality)])."))
	else
		product.forceMove(get_turf(src))
		visible_message(span_notice("Из [src] выпадает [product.name]."))
	playsound(src, 'sound/effects/kaching.ogg', 30, TRUE)
	qdel(src)

/obj/item/forge_lootbox/trophy
	name = "trophy forge lootbox"
	desc = "Тяжёлый ящик с печатью мастерской. Внутри — высококачественное снаряжение или уникальный модуль."
	icon_state = "syndiebox_locked"
	open_icon_state = "syndiebox_open"
	max_material_tier = 6
	quality_bonus = 1
	product_pool = list(
		/obj/item/melee/forge/bastard_sword,
		/obj/item/melee/forge/falchion,
		/obj/item/melee/forge/hammer_axe,
		/obj/item/melee/forge/telescopic_spear,
		/obj/item/clothing/head/helmet/forge,
		/obj/item/clothing/suit/armor/forge,
		/obj/item/clothing/gloves/forge,
		/obj/item/clothing/shoes/forge,
		/obj/item/pickaxe/forge,
		/obj/item/shovel/forge,
		/obj/item/forge_module/tool_upgrade,
		/obj/item/forge_module/battery,
	)
