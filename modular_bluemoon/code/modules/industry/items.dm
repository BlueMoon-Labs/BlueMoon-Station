
/datum/forge_material/proc/apply_to_weapon(obj/item/melee/forge/weapon, quality)
	if(!weapon)
		return

	weapon.forge_material = src
	weapon.quality = quality
	if(!weapon.unique_item)
		weapon.color = color
	var/list/weapon_materials = list()
	weapon_materials[material_path] = FORGE_ITEM_MATERIAL_AMOUNT
	weapon.set_custom_materials(weapon_materials)

	var/quality_mult = 1 + (quality * 0.08)
	weapon.force = max(1, round(initial(weapon.force) * damage_mult * quality_mult))
	weapon.throwforce = max(1, round(weapon.force * 0.5))
	weapon.armour_penetration = round(initial(weapon.armour_penetration) * penetration_mult * quality_mult)
	weapon.wound_bonus = initial(weapon.wound_bonus)
	weapon.bare_wound_bonus = initial(weapon.bare_wound_bonus)
	if(special == "wounding")
		weapon.wound_bonus += 10
		weapon.bare_wound_bonus += 10
	if(stamina_only)
		weapon.damtype = STAMINA
	else
		weapon.damtype = BRUTE

	if(radiation)
		weapon.AddComponent(/datum/component/radioactive, radiation, weapon, 0)
	if(glow_range)
		weapon.set_light(glow_range, 1, glow_color)

	if(weapon.unique_item)
		weapon.name = weapon.base_name
		weapon.desc = "[weapon.base_name]. Материал: [name]. Качество: [forge_quality_name(quality)]."
	else
		weapon.name = "[forge_quality_item_name(quality)] [item_prefix] [weapon.base_name]"
		weapon.desc = "Он сделан из [genitive]. Его качество вы оцениваете как [forge_quality_name(quality)]."

	weapon.update_appearance()

/datum/forge_material/proc/apply_to_armor(obj/item/clothing/armor, quality, base_name)
	if(!armor)
		return

	armor.forge_material = src
	armor.forge_quality = quality
	armor.color = color
	var/list/armor_materials = list()
	armor_materials[material_path] = FORGE_ITEM_MATERIAL_AMOUNT
	armor.set_custom_materials(armor_materials)
	armor.name = "[forge_quality_item_name(quality)] [item_prefix] [base_name]"
	armor.desc = "Сделано из [genitive]. Качество: [forge_quality_name(quality)]."

	var/datum/armor/current_armor = armor.armor
	if(current_armor)
		var/list/new_armor = current_armor.getList()
		for(var/armor_key in new_armor)
			new_armor[armor_key] = round(new_armor[armor_key] * armor_mult + (quality * 3))
		if(magic_armor)
			new_armor[MAGIC] = (isnull(new_armor[MAGIC]) ? 0 : new_armor[MAGIC]) + magic_armor
		if(laser_armor)
			new_armor[LASER] = (isnull(new_armor[LASER]) ? 0 : new_armor[LASER]) + laser_armor
		if(electric_weakness)
			new_armor[ENERGY] = (isnull(new_armor[ENERGY]) ? 0 : new_armor[ENERGY]) - electric_weakness
		armor.normal_set_armor(current_armor.generate_new_with_specific(new_armor))

	if(radiation)
		armor.AddComponent(/datum/component/radioactive, radiation, armor, 0)
	if(glow_range)
		armor.set_light(glow_range, 1, glow_color)

	armor.update_appearance()


/obj/item/clothing
	var/datum/forge_material/forge_material
	var/forge_quality = 0
	var/datum/forge_affix/forge_affix


/obj/item/melee/forge
	name = "forged weapon"
	desc = "Оружие, выкованное на универсальном станке."
	icon = 'modular_bluemoon/icons/obj/smith/forge_weapons.dmi'
	icon_state = "sword_b"
	item_state = "sword_b"
	lefthand_file = 'modular_bluemoon/icons/obj/smith/forge_inhand.dmi'
	righthand_file = 'modular_bluemoon/icons/obj/smith/forge_inhand.dmi'
	material_flags = NONE
	sharpness = SHARP_EDGED
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BELT
	force = 12
	throwforce = 8
	armour_penetration = 5
	attack_verb = list("рубит", "режет", "ударяет")
	hitsound = 'sound/weapons/blade1.ogg'

	var/base_name = "forged weapon"
	var/datum/forge_material/forge_material
	var/datum/forge_affix/forge_affix
	var/quality = 0
	var/unique_item = FALSE
	var/edge_sharpened = FALSE

/obj/item/melee/forge/examine(mob/user)
	. = ..()
	if(!forge_material)
		return
	. += span_notice("Материал: <b>[forge_material.name]</b> (тир [forge_material.tier_label]).")
	. += span_notice("Качество: <b>[forge_quality_name(quality)]</b>.")
	if(forge_affix)
		. += span_notice("Руна: <b>[forge_affix.name]</b>. [forge_affix.desc]")
	if(forge_material.desc)
		. += span_notice(forge_material.desc)
	var/skill = user?.mind ? user.mind.get_skill_level(FORGE_SKILL) : 0
	var/professional = skill >= 5 || (user?.mind?.assigned_role in list("Captain", "Warden", "Universal Machine Operator"))
	if(professional)
		. += span_notice("Проф. оценка: сила <b>[force]</b>, бросок <b>[throwforce]</b>, пробитие <b>[armour_penetration]</b>, бонус к травмам <b>+[wound_bonus]</b>.")

/obj/item/melee/forge/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ITEM_MELEE_IMPACT, PROC_REF(on_melee_impact))

/obj/item/melee/forge/proc/on_melee_impact(datum/source, atom/target, mob/living/user)
	if(isliving(target))
		apply_hit_effects(target, user)

/obj/item/melee/forge/proc/apply_hit_effects(mob/living/victim, mob/living/user)
	if(forge_affix)
		forge_affix.on_hit(src, victim, user)
	if(!forge_material || unique_item)
		return
	switch(forge_material.special)
		if("uranium")
			victim.reagents?.add_reagent(/datum/reagent/uranium, 10)
		if("bananium")
			if(prob(15))
				victim.Knockdown(1 SECONDS)
				playsound(src, 'sound/items/bikehorn.ogg', 40, TRUE)
		if("bluespace")
			if(prob(15))
				do_teleport(victim, get_turf(victim), 3, asoundin = 'sound/effects/phasein.ogg', channel = TELEPORT_CHANNEL_BLUESPACE)
				victim.adjustOrganLoss(ORGAN_SLOT_BRAIN, 10)
		if("occult")
			if(forge_is_occult_target(victim))
				victim.apply_damage(round(force * 0.5), BRUTE, BODY_ZONE_CHEST)

/obj/item/melee/forge/proc/configure(datum/forge_material/material, new_quality = 0)
	if(material)
		material.apply_to_weapon(src, clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX))


/proc/forge_is_occult_target(mob/living/victim)
	if(!victim?.mind)
		return FALSE
	if(victim.mind.has_antag_datum(/datum/antagonist/heretic))
		return TRUE
	if(victim.mind.has_antag_datum(/datum/antagonist/cult))
		return TRUE
	return FALSE


/obj/item/melee/forge/bastard_sword
	name = "bastard sword"
	base_name = "bastard sword"
	icon = 'modular_bluemoon/icons/obj/smith/forge_weapons48.dmi'
	icon_state = "longsword_b"
	item_state = "longsword_b"
	force = 15
	armour_penetration = 8
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK|ITEM_SLOT_BELT

/obj/item/melee/forge/bastard_sword/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/sword_point)

/obj/item/melee/forge/falchion
	name = "falchion"
	base_name = "falchion"
	icon_state = "machete_b"
	item_state = "machete_b"
	force = 18
	armour_penetration = 12
	slot_flags = ITEM_SLOT_BELT

/obj/item/melee/forge/falchion/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/sword_point)

/obj/item/melee/forge/telescopic_spear
	name = "folded telescopic spear"
	base_name = "telescopic spear"
	desc = "Складное копьё с телескопическим древком. Активируйте в руке, чтобы развернуть."
	icon_state = "folded_spear_b"
	item_state = "folded_spear_b"
	force = 10
	throwforce = 10
	armour_penetration = 8
	reach = 1
	w_class = WEIGHT_CLASS_NORMAL
	sharpness = SHARP_POINTY
	slot_flags = ITEM_SLOT_BELT
	var/extended = FALSE
	var/extension_force_delta = 8
	var/extension_throwforce_delta = 8
	var/extension_ap_delta = 7

/obj/item/melee/forge/telescopic_spear/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/jousting)
	AddElement(/datum/element/sword_point)

/obj/item/melee/forge/telescopic_spear/examine(mob/user)
	. = ..()
	. += span_notice(extended ? "Развёрнуто: удар по живым целям достаёт на две клетки." : "Сложено. Активируйте в руке, чтобы развернуть.")

/obj/item/melee/forge/telescopic_spear/ranged_attack_chain(mob/user, atom/target, params)
	if(extended && user && isliving(target) && target.z == user.z && CheckToolReach(user, target, 2))
		return melee_attack_chain(user, target, params)
	return ..()

/obj/item/melee/forge/telescopic_spear/configure(datum/forge_material/material, new_quality = 0)
	. = ..()
	if(!extended && !findtext(name, "folded "))
		name = "folded [name]"
	extension_force_delta = round(force * 0.8)
	extension_throwforce_delta = round(throwforce * 0.8)
	extension_ap_delta = round(armour_penetration * 0.875)

/obj/item/melee/forge/telescopic_spear/attack_self(mob/user, modifiers)
	. = ..()
	if(.)
		return
	extended = !extended
	if(extended)
		force += extension_force_delta
		throwforce += extension_throwforce_delta
		armour_penetration += extension_ap_delta
		if(findtext(name, "folded "))
			name = replacetext(name, "folded ", "", 1)
		icon_state = "spear_b"
		item_state = "spear_b"
		reach = 1
		w_class = WEIGHT_CLASS_BULKY
		slot_flags = ITEM_SLOT_BACK|ITEM_SLOT_BELT
	else
		force = max(1, force - extension_force_delta)
		throwforce = max(1, throwforce - extension_throwforce_delta)
		armour_penetration = max(0, armour_penetration - extension_ap_delta)
		if(!findtext(name, "folded "))
			name = "folded [name]"
		icon_state = "folded_spear_b"
		item_state = "folded_spear_b"
		reach = 1
		w_class = WEIGHT_CLASS_NORMAL
		slot_flags = ITEM_SLOT_BELT
	playsound(src, 'sound/weapons/batonextend.ogg', 45, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.92, 1.08))
	user.update_inv_hands()
	update_appearance()
	to_chat(user, span_notice(extended ? "Вы разворачиваете [src]." : "Вы складываете [src]."))
	return TRUE

/obj/item/melee/forge/hammer_axe
	name = "hammer-axe"
	base_name = "hammer-axe"
	icon = 'modular_bluemoon/icons/obj/smith/forge_weapons48.dmi'
	icon_state = "axe_b"
	item_state = "axe_b"
	force = 8
	throwforce = 10
	armour_penetration = 10
	w_class = WEIGHT_CLASS_HUGE
	slot_flags = ITEM_SLOT_BACK
	toolspeed = 1
	usesound = 'sound/items/crowbar.ogg'
	var/wielded = FALSE

/obj/item/melee/forge/hammer_axe/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_TWOHANDED_WIELD, PROC_REF(on_wield))
	RegisterSignal(src, COMSIG_TWOHANDED_UNWIELD, PROC_REF(on_unwield))

/obj/item/melee/forge/hammer_axe/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/butchering, 100, 80, 0, hitsound)
	AddComponent(/datum/component/two_handed, force_unwielded = 8, force_wielded = 24)

/obj/item/melee/forge/hammer_axe/proc/on_wield(obj/item/source, mob/user)
	wielded = TRUE
	tool_behaviour = TOOL_CROWBAR
	can_force_powered = TRUE

/obj/item/melee/forge/hammer_axe/proc/on_unwield(obj/item/source, mob/user)
	wielded = FALSE
	tool_behaviour = NONE
	can_force_powered = FALSE

/obj/item/melee/forge/hammer_axe/configure(datum/forge_material/material, new_quality = 0)
	. = ..()
	if(!material)
		return
	var/datum/component/two_handed/grip = GetComponent(/datum/component/two_handed)
	if(grip)
		grip.force_unwielded = force
		grip.force_wielded = min(FORGE_MAX_WEAPON_FORCE, max(force, round(force * 3)))
	toolspeed = clamp(1 - quality * 0.1, 0.6, 1.1)

/obj/item/melee/forge/hammer_axe/examine(mob/user)
	. = ..()
	. += span_notice("Скорость инструмента: <b>x[toolspeed]</b> (меньше — быстрее).")
	if(wielded)
		. += span_notice("В двух руках: сильный удар, вскрывает шлюзы и ломает окна с решётками.")
	else
		. += span_notice("В одной руке бьёт слабо и не вскрывает двери. Возьмите в две руки.")

/obj/item/melee/forge/hammer_axe/afterattack(atom/A, mob/living/user, proximity)
	. = ..()
	if(!proximity || !wielded || IS_STAMCRIT(user))
		return
	if(istype(A, /obj/structure/window))
		var/obj/structure/window/W = A
		W.take_damage(200, BRUTE, MELEE, 0)
	else if(istype(A, /obj/structure/grille))
		var/obj/structure/grille/G = A
		G.take_damage(40, BRUTE, MELEE, 0)

/obj/item/melee/forge/knife
	name = "forged knife"
	base_name = "forged knife"
	icon = 'modular_bluemoon/icons/obj/smith/forge_weapons.dmi'
	icon_state = "knife_b"
	item_state = "knife_b"
	force = 10
	armour_penetration = 10
	w_class = WEIGHT_CLASS_SMALL
	sharpness = SHARP_POINTY
	slot_flags = ITEM_SLOT_BELT

/obj/item/pickaxe/forge
	name = "forged pickaxe"
	desc = "Кирка, выкованная из универсального слитка."
	var/datum/forge_material/forge_material
	var/forge_quality = 0

/obj/item/pickaxe/forge/proc/configure(datum/forge_material/material, new_quality = 0)
	if(!material)
		return
	forge_material = material
	forge_quality = clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX)
	color = material.color
	name = "[forge_quality_item_name(forge_quality)] [material.item_prefix] pickaxe"
	desc = "Кирка из [material.genitive]. Качество: [forge_quality_name(forge_quality)]."
	toolspeed = clamp(initial(toolspeed) - forge_quality * 0.12, 0.45, 1.2)
	force = max(1, round(initial(force) * material.damage_mult * (1 + forge_quality * 0.08)))
	update_appearance()

/obj/item/shovel/forge
	name = "forged shovel"
	desc = "Лопата, выкованная из универсального слитка."
	var/datum/forge_material/forge_material
	var/forge_quality = 0

/obj/item/shovel/forge/proc/configure(datum/forge_material/material, new_quality = 0)
	if(!material)
		return
	forge_material = material
	forge_quality = clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX)
	color = material.color
	name = "[forge_quality_item_name(forge_quality)] [material.item_prefix] shovel"
	desc = "Лопата из [material.genitive]. Качество: [forge_quality_name(forge_quality)]."
	toolspeed = clamp(initial(toolspeed) - forge_quality * 0.012, 0.04, 0.12)
	force = max(1, round(initial(force) * material.damage_mult * (1 + forge_quality * 0.08)))
	update_appearance()

/obj/item/pickaxe/forge/relic
	name = "relic pickaxe"
	desc = "Древняя кирка, восстановленная из расколотой головки. Ходит в руках легче обычной."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "relic_pickaxe"
	toolspeed = 0.65

/obj/item/pickaxe/forge/relic/configure(datum/forge_material/material, new_quality = 0)
	..()
	if(!material)
		return
	toolspeed = clamp(0.65 - (forge_quality * 0.08), 0.3, 0.8)
	name = "relic [material.item_prefix] pickaxe"
	desc = "Древняя кирка, восстановленная из расколотой головки. Материал: [material.name]. Качество: [forge_quality_name(forge_quality)]."

/obj/item/shovel/forge/relic
	name = "relic shovel"
	desc = "Древняя лопата, восстановленная из расколотого полотна. Легче обычной."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "relic_shovel"
	toolspeed = 0.08

/obj/item/shovel/forge/relic/configure(datum/forge_material/material, new_quality = 0)
	..()
	if(!material)
		return
	toolspeed = clamp(0.08 - (forge_quality * 0.01), 0.04, 0.08)
	name = "relic [material.item_prefix] shovel"
	desc = "Древняя лопата, восстановленная из расколотого полотна. Материал: [material.name]. Качество: [forge_quality_name(forge_quality)]."

/obj/item/melee/forge/harpoon
	name = "restored harpoon"
	base_name = "restored harpoon"
	desc = "Длинный гарпун с обломанным наконечником, восстановленным кузнецом."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "restored_harpoon"
	item_state = "spear"
	force = 18
	throwforce = 22
	armour_penetration = 12
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	sharpness = SHARP_POINTY
	unique_item = TRUE

/obj/item/melee/forge/star_breaker
	name = "Star Breaker"
	base_name = "Star Breaker"
	desc = "Клинок бесконечности. Пространство вокруг него слегка смещается."
	icon = 'modular_bluemoon/icons/obj/smith/forge_unique.dmi'
	icon_state = "star_breaker"
	item_state = "longsword"
	force = 30
	armour_penetration = 40
	unique_item = TRUE
	light_color = LIGHT_COLOR_BLUE
	light_range = 2

/obj/item/melee/forge/star_breaker/Initialize(mapload)
	. = ..()
	set_light(2, 1, LIGHT_COLOR_BLUE)

/obj/item/melee/forge/star_breaker/apply_hit_effects(mob/living/victim, mob/living/user)
	. = ..()
	if(prob(20))
		do_teleport(victim, get_turf(victim), 4, asoundin = 'sound/effects/phasein.ogg', channel = TELEPORT_CHANNEL_BLUESPACE)
		victim.adjustOrganLoss(ORGAN_SLOT_BRAIN, 10)

/obj/item/melee/forge/supermatter_hammer
	name = "Supermatter Lord's Hammer"
	base_name = "Supermatter Lord's Hammer"
	desc = "Тяжёлый молот с осколком суперматерии в сердцевине."
	icon = 'modular_bluemoon/icons/obj/smith/forge_unique48.dmi'
	icon_state = "supermatter_hammer"
	item_state = "supermatter_hammer"
	lefthand_file = 'modular_bluemoon/icons/obj/smith/forge_inhand.dmi'
	righthand_file = 'modular_bluemoon/icons/obj/smith/forge_inhand.dmi'
	force = 28
	armour_penetration = 20
	wound_bonus = 15
	bare_wound_bonus = 20
	unique_item = TRUE

/obj/item/mod/module/jetpack/forge_dragon
	name = "Dragon Wing jet module"
	desc = "Усиленные ионные двигатели, созданные вокруг чешуи космического дракона. Разгоняют носителя MOD-костюма до высокой скорости."
	icon = 'modular_bluemoon/icons/obj/smith/forge_unique.dmi'
	icon_state = "dragon_thruster"
	overlay_state_inactive = "module_jetpackadv"
	overlay_state_active = "module_jetpackadv_on"
	complexity = 4
	full_speed = TRUE
	active_power_cost = DEFAULT_CHARGE_DRAIN
	use_power_cost = DEFAULT_CHARGE_DRAIN * 1.5

/obj/item/melee/forge/living_sword
	name = "living sword"
	base_name = "living sword"
	desc = "Клинок обвит разумными спорами; кажется, он слегка подрагивает в руке."
	icon = 'modular_bluemoon/icons/obj/smith/forge_unique.dmi'
	icon_state = "living_sword"
	item_state = "sword"
	force = 20
	armour_penetration = 12
	unique_item = TRUE

/obj/item/melee/forge/living_sword/apply_hit_effects(mob/living/victim, mob/living/user)
	. = ..()
	if(istype(user, /mob/living/carbon) && prob(10))
		var/mob/living/carbon/wielder = user
		wielder.adjustBruteLoss(-2)
		wielder.adjustFireLoss(-2)

/obj/item/melee/forge/komar_knife
	name = "Komar's finka"
	base_name = "Komar's finka"
	icon = 'modular_bluemoon/icons/obj/smith/forge_unique.dmi'
	icon_state = "komar_knife"
	item_state = "knife"
	force = 18
	armour_penetration = 18
	wound_bonus = 10
	bare_wound_bonus = 15
	unique_item = TRUE

/obj/item/melee/forge/phase_blade
	name = "anomaly-touched blade"
	base_name = "anomaly-touched blade"
	icon = 'modular_bluemoon/icons/obj/smith/forge_unique.dmi'
	icon_state = "phase_blade"
	item_state = "sword"
	force = 22
	armour_penetration = 20
	unique_item = TRUE

/obj/item/melee/forge/phase_blade/apply_hit_effects(mob/living/victim, mob/living/user)
	. = ..()
	if(!prob(12))
		return
	var/list/valid_turfs = list()
	for(var/turf/open/target_turf in range(3, get_turf(victim)))
		if(target_turf == get_turf(victim) || target_turf.density || isspaceturf(target_turf))
			continue
		if(locate(/obj) in target_turf)
			continue
		valid_turfs += target_turf
	if(valid_turfs.len)
		do_teleport(victim, pick(valid_turfs), 0, asoundin = 'sound/effects/phasein.ogg', channel = TELEPORT_CHANNEL_BLUESPACE)


/obj/item/clothing/head/helmet/forge
	name = "monolithic helmet"
	desc = "Шлем из цельного листа металла."
	icon = 'modular_bluemoon/icons/obj/clothing/forge_armor_icon.dmi'
	icon_state = "helmet"
	item_state = "helmet"
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/forge_armor_worn.dmi'
	armor = list(MELEE = 30, BULLET = 30, LASER = 30, ENERGY = 20, BOMB = 20, BIO = 10, RAD = 10, FIRE = 10, ACID = 20)
	resistance_flags = FIRE_PROOF
	clothing_flags = THICKMATERIAL
	flags_cover = HEADCOVERSEYES
	flags_inv = HIDEHAIR|HIDEEARS

/obj/item/clothing/head/helmet/forge/proc/configure(datum/forge_material/material, new_quality = 0)
	if(material)
		material.apply_to_armor(src, clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX), "monolithic helmet")

/obj/item/clothing/head/helmet/forge/blob
	name = "spore-bearing helmet"
	desc = "Шлем, выращенный вокруг фрагмента ядра блоба. Изнутри доносится влажное дыхание."
	icon = 'modular_bluemoon/icons/obj/smith/forge_unique.dmi'
	icon_state = "blob_helmet"
	item_state = "helmet"
	color = "#7fd67f"
	var/spore_timer = 0

/obj/item/clothing/head/helmet/forge/blob/equipped(mob/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_HEAD && !spore_timer)
		spore_timer = addtimer(CALLBACK(src, PROC_REF(spore_pulse), user), 20 SECONDS, TIMER_STOPPABLE)

/obj/item/clothing/head/helmet/forge/blob/dropped(mob/user)
	. = ..()
	if(spore_timer)
		deltimer(spore_timer)
		spore_timer = 0

/obj/item/clothing/head/helmet/forge/blob/Destroy()
	if(spore_timer)
		deltimer(spore_timer)
		spore_timer = 0
	return ..()

/obj/item/clothing/head/helmet/forge/blob/proc/spore_pulse(mob/living/wearer)
	spore_timer = 0
	if(QDELETED(src) || QDELETED(wearer) || wearer.get_item_by_slot(ITEM_SLOT_HEAD) != src)
		return
	for(var/mob/living/carbon/nearby in range(1, wearer))
		nearby.adjustBruteLoss(-1)
		nearby.adjustFireLoss(-1)
	playsound(wearer, 'sound/machines/hiss.ogg', 20, TRUE)
	spore_timer = addtimer(CALLBACK(src, PROC_REF(spore_pulse), wearer), 20 SECONDS, TIMER_STOPPABLE)

/obj/item/clothing/head/helmet/forge/blob/configure(datum/forge_material/material, new_quality = 0)
	. = ..()
	name = "spore-bearing helmet"
	desc = "Шлем, выращенный вокруг фрагмента ядра блоба. Распыляет лечебные споры при ношении."
	color = "#7fd67f"

/obj/item/clothing/suit/armor/forge
	name = "monolithic chestplate"
	desc = "Основной элемент комплекта Monoforged."
	icon = 'modular_bluemoon/icons/obj/clothing/forge_armor_icon.dmi'
	icon_state = "armor"
	item_state = "armor"
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/forge_armor_worn.dmi'
	body_parts_covered = CHEST|GROIN|ARMS
	armor = list(MELEE = 40, BULLET = 40, LASER = 35, ENERGY = 25, BOMB = 30, BIO = 15, RAD = 15, FIRE = 20, ACID = 30)
	resistance_flags = FIRE_PROOF
	clothing_flags = THICKMATERIAL
	slowdown = 0.15

/obj/item/clothing/suit/armor/forge/proc/configure(datum/forge_material/material, new_quality = 0)
	if(material)
		material.apply_to_armor(src, clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX), "monolithic chestplate")

/obj/item/clothing/suit/armor/forge/lava
	name = "lava chestplate"
	desc = "Тяжёлый нагрудник, восстановленный из оплавленной пластины лавового демона. Держит жар там, где обычная броня уже плавится."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "lava_chestplate"
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/forge_trophies_worn.dmi'
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	heat_protection = CHEST|GROIN|ARMS
	armor = list(MELEE = 45, BULLET = 45, LASER = 40, ENERGY = 30, BOMB = 35, BIO = 20, RAD = 25, FIRE = 60, ACID = 35)
	slowdown = 0.1

/obj/item/clothing/suit/armor/forge/lava/configure(datum/forge_material/material, new_quality = 0)
	if(material)
		material.apply_to_armor(src, clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX), "lava chestplate")
		name = "[forge_quality_item_name(forge_quality)] lava chestplate"
		desc = "Тяжёлый нагрудник из лавовой пластины и [material.genitive]. Качество: [forge_quality_name(forge_quality)]."

/obj/item/clothing/gloves/forge
	name = "monolithic gloves"
	desc = "Тяжёлые перчатки из кованого металла."
	icon = 'modular_bluemoon/icons/obj/clothing/forge_armor_icon.dmi'
	icon_state = "epaulettes"
	item_state = "epaulettes"
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/forge_armor_worn.dmi'
	armor = list(MELEE = 20, BULLET = 20, LASER = 20, ENERGY = 15, BOMB = 10, BIO = 10, RAD = 10, FIRE = 15, ACID = 20)
	siemens_coefficient = 0.2
	resistance_flags = FIRE_PROOF
	var/tackler_enabled = FALSE
	var/tackle_stam_cost = 25
	var/tackle_base_knockdown = 1 SECONDS
	var/tackle_range = 4
	var/tackle_min_distance = 0
	var/tackle_speed = 1
	var/tackle_skill_mod = 1
	var/datum/component/tackler/tackler_component

/obj/item/clothing/gloves/forge/proc/configure(datum/forge_material/material, new_quality = 0, obj/item/clothing/gloves/source)
	if(material)
		material.apply_to_armor(src, clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX), "monolithic gloves")
	if(source)
		siemens_coefficient = source.siemens_coefficient
		max_heat_protection_temperature = source.max_heat_protection_temperature
		heat_protection = source.heat_protection
		cold_protection = source.cold_protection
		min_cold_protection_temperature = source.min_cold_protection_temperature
		clothing_flags = source.clothing_flags
		if(istype(source, /obj/item/clothing/gloves/tackler))
			var/obj/item/clothing/gloves/tackler/source_tackler = source
			tackler_enabled = TRUE
			tackle_stam_cost = source_tackler.tackle_stam_cost
			tackle_base_knockdown = source_tackler.base_knockdown
			tackle_range = source_tackler.tackle_range
			tackle_min_distance = source_tackler.min_distance
			tackle_speed = source_tackler.tackle_speed
			tackle_skill_mod = source_tackler.skill_mod

/obj/item/clothing/gloves/forge/equipped(mob/user, slot)
	. = ..()
	if(!tackler_enabled || slot != ITEM_SLOT_GLOVES || !ishuman(user))
		return
	if(tackler_component)
		return
	var/mob/living/carbon/human/wearer = user
	if(wearer.GetComponent(/datum/component/tackler))
		return
	tackler_component = wearer.AddComponent(/datum/component/tackler, stamina_cost = tackle_stam_cost, base_knockdown = tackle_base_knockdown, range = tackle_range, speed = tackle_speed, skill_mod = tackle_skill_mod, min_distance = tackle_min_distance)

/obj/item/clothing/gloves/forge/dropped(mob/user)
	. = ..()
	QDEL_NULL(tackler_component)

/obj/item/clothing/shoes/forge
	name = "monolithic boots"
	desc = "Тяжёлые ботинки из кованого металла."
	icon = 'modular_bluemoon/icons/obj/clothing/forge_armor_icon.dmi'
	icon_state = "shoes"
	item_state = "shoes"
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/forge_armor_worn.dmi'
	armor = list(MELEE = 20, BULLET = 20, LASER = 20, ENERGY = 15, BOMB = 10, BIO = 10, RAD = 10, FIRE = 15, ACID = 20)
	resistance_flags = FIRE_PROOF
	slowdown = SHOES_SLOWDOWN + 0.2
	var/bhop_enabled = FALSE
	var/jumpdistance = 5
	var/jumpspeed = 3
	var/recharging_rate = 60
	var/recharging_time = 0
	var/jumping = FALSE

/obj/item/clothing/shoes/forge/proc/configure(datum/forge_material/material, new_quality = 0, obj/item/clothing/shoes/source)
	if(material)
		material.apply_to_armor(src, clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX), "monolithic boots")
	if(source)
		clothing_flags = source.clothing_flags
		permeability_coefficient = source.permeability_coefficient
		heat_protection = source.heat_protection
		cold_protection = source.cold_protection
		max_heat_protection_temperature = source.max_heat_protection_temperature
		min_cold_protection_temperature = source.min_cold_protection_temperature
		slowdown = source.slowdown
		if(istype(source, /obj/item/clothing/shoes/bhop))
			var/obj/item/clothing/shoes/bhop/source_bhop = source
			bhop_enabled = TRUE
			jumpdistance = source_bhop.jumpdistance
			jumpspeed = source_bhop.jumpspeed
			recharging_rate = source_bhop.recharging_rate
			new /datum/action/item_action/bhop(src)

/obj/item/clothing/shoes/forge/ui_action_click(mob/user, actiontype)
	if(!bhop_enabled || !isliving(user) || jumping)
		return FALSE
	if(recharging_time > world.time)
		to_chat(user, span_warning("Встроенный ускоритель ботинок ещё перезаряжается."))
		return FALSE
	var/atom/target = get_edge_target_turf(user, user.dir)
	if(!user.throw_at(target, jumpdistance, jumpspeed, spin = FALSE, diagonals_first = TRUE))
		to_chat(user, span_warning("Что-то мешает вам совершить рывок."))
		return FALSE
	recharging_time = world.time + recharging_rate
	playsound(src, 'sound/effects/stealthoff.ogg', 50, TRUE)
	user.visible_message(span_warning("[user] резко срывается вперёд."))
	return TRUE

/obj/item/forge_handbook
	name = "Forge Handbook"
	desc = "Потрёпанная книга в кожаном переплёте. Внутри — устройство кузни, заточка, сплавы и путь мастера. Используйте в руке, чтобы открыть."
	icon = 'icons/obj/library.dmi'
	icon_state = "book1"
	item_state = "book"
	w_class = WEIGHT_CLASS_SMALL
	slot_flags = ITEM_SLOT_BELT

/obj/item/forge_handbook/attack_self(mob/user)
	. = ..()
	if(.)
		return
	ui_interact(user)
	return TRUE

/obj/item/forge_handbook/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ForgeHandbook", "Forge Handbook")
		ui.open()

/obj/item/forge_handbook/ui_data(mob/user)
	return list()
