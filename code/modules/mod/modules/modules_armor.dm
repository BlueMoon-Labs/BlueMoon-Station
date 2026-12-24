/obj/item/mod/control
	// Оттенки броневых пластин по скинам: первый — основной тон пластин,
	// второй — акцент (заклёпки и центральные вставки; обычно совпадает
	// с цветом визора скина). Подобраны по палитре спрайтов скинов,
	// генератор: tools/dmi/generate_mod_armor.py --tints
	var/static/list/armor_plate_tints = list(
		"InteQ" = list("#3a3f63", "#e6b34d"),
		"admiral" = list("#4a4a4f", "#e6ba78"),
		"admiral-cybersun" = list("#5c6068", "#e6ba78"),
		"advanced" = list("#a7adb5", "#e67c35"),
		"anom_arch" = list("#3f7777", "#4de6e6"),
		"anom_arch_humanoid" = list("#3f7777", "#4de6e6"),
		"apocryphal" = list("#3f4356", "#e62e2e"),
		"armolex" = list("#3d4148", "#b624e6"),
		"armolex_so" = list("#46536b", "#6bc7e6"),
		"asset_protection" = list("#3f4a4a", "#6be66b"),
		"asteroid" = list("#7d5a43", "#6bc7e6"),
		"atmospheric" = list("#8a6a4a", "#e6a92e"),
		"blacksec" = list("#3f434a", "#559de6"),
		"chrono" = list("#3e5a6b", "#0ee6e6"),
		"civilian" = list("#6f7680", "#6bc7e6"),
		"concord" = list("#3f434a", "#a9c7e6"),
		"corporate" = list("#3f5a43", "#6bc7e6"),
		"corpsman" = list("#a8adb3", "#57b6e8"),
		"cosmohonk" = list("#8a8d90", "#e6d84d"),
		"cybersun" = list("#4a3d3d", "#85e624"),
		"debug" = list("#2c3e63", "#0b78e6"),
		"dyne-guardian" = list("#7d7f8c", "#bcbce6"),
		"elite" = list("#3d4148", "#e6e60b"),
		"elite_old" = list("#6a6e75", "#b9b9b9"),
		"enchanted" = list("#4a4163", "#923fe6"),
		"engineering" = list("#8a6248", "#57c8b8"),
		"honkerative" = list("#7d2222", "#e67821"),
		"infiltrator" = list("#3d4148", "#e6a44d"),
		"inquisitory" = list("#3f4356", "#6bc7e6"),
		"inteqe" = list("#3d4148", "#e69d24"),
		"loader" = list("#6a6e75", "#68ebb7"),
		"luna" = list("#6a6e75", "#b9b9b9"),
		"lustwish" = list("#5c6068", "#e695e6"),
		"magnate" = list("#2c3e63", "#c8a24a"),
		"magnateHeavy" = list("#2c3e63", "#c8a24a"),
		"marine" = list("#3f4656", "#6f6fb9"),
		"mark45mod" = list("#3d4148", "#e65858"),
		"medical" = list("#9aa7b4", "#57b6e8"),
		"mining" = list("#5c6068", "#6bc7e6"),
		"ninja" = list("#37463f", "#35e635"),
		"praetorian" = list("#46536b", "#35b6e8"),
		"prototype" = list("#6b5555", "#6bc7e6"),
		"rescue" = list("#5f7d8c", "#58c3e6"),
		"research" = list("#565e68", "#b04fe6"),
		"responsory" = list("#4c5260", "#6bc7e6"),
		"safeguard" = list("#4c5560", "#e6bc2f"),
		"security" = list("#565e68", "#e8933a"),
		"souless" = list("#3f4a63", "#35b6e8"),
		"standard" = list("#8d939c", "#37b6e8"),
		"syndicate" = list("#7d2222", "#9fe870"),
		"vanguard" = list("#4a4f5e", "#b9b9b9"),
	)

/obj/item/mod/control/proc/get_armor_visual_tier()
	var/armor_count = 0
	for(var/obj/item/mod/module/module as anything in modules)
		if(!istype(module, /obj/item/mod/module/armor))
			continue
		var/obj/item/mod/module/armor/armor_module = module
		if(armor_module.armor_module_type)
			armor_count++
			if(armor_count >= 2)
				return 2
	return armor_count

/obj/item/mod/control/proc/get_armor_plate_overlays(part_state, tier, use_anthro_overlay, skin_override)
	. = list()
	if(!tier)
		return
	var/list/tints = armor_plate_tints[skin_override || get_visual_skin()] || list("#6a7078", "#b9b9b9")
	var/file_to_use
	if(use_anthro_overlay)
		file_to_use = 'modular_bluemoon/icons/mob/clothing/modsuit/mod_armor_anthro.dmi'
	else
		file_to_use = 'modular_bluemoon/icons/mob/clothing/modsuit/mod_armor.dmi'
	var/mutable_appearance/plate = mutable_appearance(file_to_use, "armor[tier]-[part_state]")
	plate.appearance_flags |= RESET_COLOR
	plate.color = tints[1]
	. += plate
	var/mutable_appearance/accent = mutable_appearance(file_to_use, "armor[tier]-[part_state]-accent")
	accent.appearance_flags |= RESET_COLOR
	accent.color = tints[2]
	. += accent

/obj/item/mod/control/proc/update_armor_visuals()
	if(!wearer)
		return
	wearer.regenerate_icons()

/obj/item/mod/module/armor
	name = "Base MOD armor"
	icon_state = "base_armor"
	desc = "Незавершенная плитка дополнительной брони, защищающая владельца от указанного на этикетке типа угрозы. Стоит понимать, что \
	каждая такая плитка имеет вес и, следовательно, повысит энергопотребление MOD ввиду нагрузки на сервоприводы."
	module_type = MODULE_ARMOR
	var/armor_module_type //MELEE, BULLET, LASER
	var/armor_bonus = 10
	var/need_sheets = 10
	var/slowdown_bonus = 0.1
	var/list/material_to_armor_list
	incompatible_modules = list(/obj/item/mod/module/anomaly_locked/antigrav)
	complexity = 1

/obj/item/mod/module/armor/Initialize(mapload)
	. = ..()
	material_to_armor_list = list(
	// Записывайте имена новых материалов в mat_ru_nominative глобаллист
		/obj/item/stack/sheet/durathread::name 			 	= MELEE,
		/obj/item/stack/sheet/animalhide/goliath_hide::name = MELEE,
		/obj/item/stack/sheet/plasteel::name 				= BULLET,
		/obj/item/stack/sheet/mineral/titanium::name 		= LASER,
		/obj/item/stack/sheet/mineral/diamond::name			= ENERGY,
		/obj/item/stack/sheet/mineral/gold::name			= BOMB,
		/obj/item/stack/sheet/mineral/silver::name			= BIO,
		/obj/item/stack/sheet/mineral/plastitanium::name 	= RAD,
		/obj/item/stack/sheet/plastitaniumglass::name		= FIRE,
		/obj/item/stack/sheet/rglass::name					= ACID,
		/obj/item/stack/sheet/mineral/adamantine::name		= MAGIC,
		/obj/item/stack/sheet/mineral/abductor::name		= WOUND,
	)

/obj/item/mod/module/armor/Destroy()
	. = ..()
	material_to_armor_list = null

/obj/item/mod/module/armor/examine_more(mob/user)
	. = ..()
	if(armor_module_type)
		if(mod)
			var/tier = mod.get_armor_visual_tier()
			if(tier)
				. += span_notice("На костюме установлены броневые пластины: [tier == 2 ? "полный комплект" : "лёгкий комплект"].")
		return
	. += span_boldnotice("<hr><center>Доступные варианты армирования</center>")
	. += "Пригодные для защиты от угроз материалы:"
	var/list/armor_vars = list()
	for(var/material in material_to_armor_list)
		var/material_name = span_alert("[capitalize(vocabulary_to_ru(GLOB.mat_ru_nominative, material))]")
		var/armor_name = span_revenminor("[vocabulary_to_ru(GLOB.armor_rating_genitive_ru, material_to_armor_list[material])]")
		armor_vars += "<div style='margin-top:4px;'>– [material_name] поможет от [armor_name].</div>"
	. += armor_vars.Join()

/obj/item/mod/module/armor/proc/add_armor_bonus()
	if(!mod.theme.compatible_with_armor_modules)
		on_uninstall()
		return
	for(var/obj/item/clothing/mod_part/part as anything in mod.get_mod_parts(include_cell = FALSE))
		var/datum/armor/part_armor = part.get_armor()
		part.set_armor(part_armor.modifyRating(arglist(list("[armor_module_type]" = armor_bonus))))
	mod.slowdown_active += slowdown_bonus
	mod.slowdown_inactive += slowdown_bonus
	mod.update_speed()

/obj/item/mod/module/armor/proc/remove_armor_bonus()
	for(var/obj/item/clothing/mod_part/part as anything in mod.get_mod_parts(include_cell = FALSE))
		var/datum/armor/part_armor = part.get_armor()
		part.set_armor(part_armor.modifyRating(arglist(list("[armor_module_type]" = -armor_bonus))))
	mod.slowdown_active -= slowdown_bonus
	mod.slowdown_inactive -= slowdown_bonus
	mod.update_speed()

/obj/item/mod/module/armor/proc/get_armor_by_material(obj/item/stack/sheet/material)
	for(var/material_name in material_to_armor_list)
		if(material_name == material.name)
			return material_to_armor_list[material_name]

/obj/item/mod/module/armor/on_install()
	. = ..()
	if(!armor_module_type)
		return
	mod.current_armor_module_installed += 1
	add_armor_bonus()
	mod.update_armor_visuals()

/obj/item/mod/module/armor/on_uninstall()
	. = ..()
	if(!armor_module_type)
		return
	mod.current_armor_module_installed -= 1
	remove_armor_bonus()
	mod.update_armor_visuals()


/obj/item/mod/module/armor/attackby(obj/item/I, mob/living/user, params)
//Чекает в списке какую броню ставить, если это материал и меняет icon_state с названием
	. = ..()
	if(armor_module_type)
		return
	var/mob/living/carbon/C = user
	if(!istype(I, /obj/item/stack/sheet))
		return
	var/obj/item/stack/sheet/material = I
	armor_module_type = get_armor_by_material(material)
	if(material.amount < need_sheets || !armor_module_type)
		var/ballon_message = armor_module_type ? "Нужно [need_sheets] листов" : "Неподходящий материал!"
		C.balloon_alert(C, ballon_message)
		armor_module_type = null
		return
	if(do_after(user, 2 SECONDS, src))
		if(!material.use(need_sheets))
			armor_module_type = null
			return
		name = "[armor_module_type] MOD armor"
		icon_state = "armor-[armor_module_type]"
		desc = "Завершенный модуль брони для MOD, который защищает от [vocabulary_to_ru(GLOB.armor_rating_genitive_ru, armor_module_type)]."
	else
		armor_module_type = null

/obj/item/mod/module/armor/prebuild
	name = "Base prebuild"
	complexity = 0
	removable = TRUE

/obj/item/mod/module/armor/prebuild/on_uninstall(deleting = FALSE, user)
	. = ..()
	var/mob/target_mob = user
	if(mod.wearer)
		target_mob = mod.wearer
	if(deleting)
		return
	playsound(mod, "sparks", 40, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	if(target_mob)
		balloon_alert(target_mob, span_big_warning("Модуль раскалывается и разрушается!"))
	qdel(src)

/obj/item/mod/module/armor/prebuild/Initialize(mapload)
	. = ..()
	name = "[armor_module_type] Pre-Installed MOD armor"
	icon_state = "armor-[armor_module_type]"

/obj/item/mod/module/armor/prebuild/melee
	armor_module_type = MELEE

/obj/item/mod/module/armor/prebuild/bullet
	armor_module_type = BULLET

/obj/item/mod/module/armor/prebuild/laser
	armor_module_type = LASER

/obj/item/mod/module/armor/prebuild/energy
	armor_module_type = ENERGY

/obj/item/mod/module/armor/prebuild/bomb
	armor_module_type = BOMB

/obj/item/mod/module/armor/prebuild/bio
	armor_module_type = BIO

/obj/item/mod/module/armor/prebuild/rad
	armor_module_type = RAD

/obj/item/mod/module/armor/prebuild/fire
	armor_module_type = FIRE

/obj/item/mod/module/armor/prebuild/acid
	armor_module_type = ACID

/obj/item/mod/module/armor/prebuild/magic
	armor_module_type = MAGIC

/obj/item/mod/module/armor/prebuild/wound
	armor_module_type = WOUND
