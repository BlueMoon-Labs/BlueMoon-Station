
GLOBAL_LIST_INIT(forge_sword_sheath_types, typecacheof(list(
	/obj/item/melee/forge/bastard_sword,
	/obj/item/melee/forge/falchion,
	/obj/item/melee/forge/katana,
	/obj/item/melee/forge/rapier,
	/obj/item/melee/forge/gladius,
	/obj/item/melee/forge/scimitar,
	/obj/item/melee/forge/wakizashi,
	/obj/item/melee/forge/sabre,
	/obj/item/melee/forge/broadsword,
	/obj/item/melee/forge/nodachi,
	/obj/item/melee/forge/zweihander,
	/obj/item/melee/forge/star_breaker,
	/obj/item/melee/forge/living_sword,
	/obj/item/melee/forge/phase_blade,
	/obj/item/melee/smith/shortsword,
	/obj/item/melee/smith/wakizashi,
	/obj/item/melee/smith/sabre,
	/obj/item/melee/smith/twohand/broadsword,
	/obj/item/melee/smith/twohand/katana,
	/obj/item/melee/smith/twohand/zweihander,
	/obj/item/melee/smith/coiled_sword,
	/obj/item/melee/sabre,
	/obj/item/melee/rapier,
	/obj/item/melee/baton/stunsword,
	/obj/item/katana,
	/obj/item/melee/bokken,
)))

/proc/forge_sword_sheath_overlay_state(obj/item/I)
	if(!I)
		return "sabre"
	if(istype(I, /obj/item/melee/forge/rapier) || istype(I, /obj/item/melee/smith/sabre/rapier) || istype(I, /obj/item/melee/rapier))
		return "rapier"
	if(istype(I, /obj/item/melee/baton/stunsword))
		return "stunsword"
	if(istype(I, /obj/item/melee/forge/katana) || istype(I, /obj/item/melee/smith/twohand/katana) || istype(I, /obj/item/katana) || istype(I, /obj/item/melee/forge/nodachi))
		return "katana"
	if(istype(I, /obj/item/melee/forge/wakizashi) || istype(I, /obj/item/melee/smith/wakizashi))
		return "katana-s"
	if(istype(I, /obj/item/melee/bokken))
		return "bokken"
	return "sabre"

/datum/forge_material/proc/apply_to_weapon(obj/item/melee/forge/weapon, quality)
	if(!weapon)
		return

	weapon.forge_material = src
	weapon.quality = quality
	if(!weapon.unique_item)
		weapon.add_atom_colour(color, FIXED_COLOUR_PRIORITY)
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
	else
		weapon.name = "[forge_quality_item_name(quality)] [item_prefix] [weapon.base_name]"
	var/original_desc = initial(weapon.desc)
	weapon.desc = original_desc ? original_desc : weapon.base_name

	weapon.update_appearance()

/datum/forge_material/proc/apply_to_armor(obj/item/clothing/armor, quality, base_name)
	if(!armor)
		return

	armor.forge_material = src
	armor.forge_quality = quality
	var/armor_state = armor.icon_state
	if(armor_state && armor.mob_overlay_icon && icon_exists(armor.icon, "[armor_state]-a") && icon_exists(armor.icon, "[armor_state]-l") && icon_exists(armor.mob_overlay_icon, "[armor_state]-a"))
		// Слои брони: металл получает цвет материала, кожа остаётся исходной.
		armor.forge_layer_state = armor_state
	else
		armor.forge_layer_state = null
		armor.add_atom_colour(color, FIXED_COLOUR_PRIORITY)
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
	var/forge_layer_state


/obj/item/melee/forge
	name = "forged weapon"
	desc = "Оружие, выкованное на универсальном станке."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "gladius"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/forge_smith_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/forge_smith_righthand.dmi'
	lefthand_behind_file = 'modular_bluemoon/icons/mob/inhands/weapons/forge_smith_lefthand_behind.dmi'
	righthand_behind_file = 'modular_bluemoon/icons/mob/inhands/weapons/forge_smith_righthand_behind.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/forge_smith_back.dmi'
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	worn_x_dimension = 64
	worn_y_dimension = 64
	material_flags = NONE
	sharpness = SHARP_EDGED
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE
	always_reskinnable = TRUE
	force = 12
	throwforce = 8
	armour_penetration = 5
	attack_verb = list("рубит", "режет", "ударяет")
	hitsound = 'sound/weapons/blade1.ogg'
	item_flags = ITEM_CAN_PARRY
	block_parry_data = /datum/block_parry_data/forge_weapon

	var/base_name = "forged weapon"
	var/datum/forge_material/forge_material
	var/datum/forge_affix/forge_affix
	var/quality = 0
	var/unique_item = FALSE
	var/edge_sharpened = FALSE
	var/legacy_state
	var/legacy_icon
	var/legacy_icon_state
	var/legacy_overlay_state
	var/overlay_state = null

/obj/item/melee/forge/ComponentInitialize()
	if(legacy_state)
		unique_reskin = list(
			"Redmoon" = list(
				RESKIN_ICON_STATE_FILE = icon,
				RESKIN_ICON_STATE = icon_state,
				RESKIN_ITEM_STATE = item_state,
				"lefthand_file" = lefthand_file,
				"righthand_file" = righthand_file,
				"lefthand_behind_file" = lefthand_behind_file,
				"righthand_behind_file" = righthand_behind_file,
				RESKIN_WORN_STATE_FILE = mob_overlay_icon,
				"overlay_state" = null
			),
			"AnPrim" = list(
				RESKIN_ICON_STATE_FILE = legacy_icon,
				RESKIN_ICON_STATE = legacy_icon_state || icon_state,
				RESKIN_ITEM_STATE = legacy_state,
				"lefthand_file" = 'modular_bluemoon/icons/mob/inhands/weapons/legacy_forge_smith_lefthand.dmi',
				"righthand_file" = 'modular_bluemoon/icons/mob/inhands/weapons/legacy_forge_smith_righthand.dmi',
				"lefthand_behind_file" = 'modular_bluemoon/icons/mob/inhands/weapons/legacy_forge_smith_lefthand_behind.dmi',
				"righthand_behind_file" = 'modular_bluemoon/icons/mob/inhands/weapons/legacy_forge_smith_righthand_behind.dmi',
				RESKIN_WORN_STATE_FILE = 'modular_bluemoon/icons/mob/clothing/legacy_forge_smith_back.dmi',
				"overlay_state" = legacy_overlay_state
			)
		)
	return ..()

/obj/item/melee/forge/update_overlays()
	. = ..()
	if(overlay_state)
		var/mutable_appearance/overlay = mutable_appearance(icon, overlay_state)
		overlay.appearance_flags = RESET_COLOR
		. += overlay

/obj/item/melee/forge/reskin_obj(mob/user)
	update_appearance()
	if(ishuman(loc))
		var/mob/living/carbon/human/human_owner = loc
		if(human_owner.get_item_by_slot(ITEM_SLOT_SUITSTORE) == src)
			human_owner.update_inv_s_store()
		human_owner.update_inv_hands()

/proc/forge_weapon_damage_text(obj/item/weapon)
	if(!weapon)
		return ""
	var/one_hand = max(1, round(weapon.force))
	var/two_hand = 0
	var/datum/component/two_handed/grip = weapon.GetComponent(/datum/component/two_handed)
	if(grip?.force_wielded)
		two_hand = max(1, round(grip.force_wielded))
		one_hand = max(1, round(grip.force_unwielded || one_hand))
	var/ap = max(0, round(weapon.armour_penetration))
	. = "Урон: <b>[one_hand]</b>"
	if(two_hand && two_hand != one_hand)
		. += "/<b>[two_hand]</b> (двумя)"
	. += ", пробитие: <b>[ap]%</b>"
	if(weapon.throwforce > 0)
		. += ", бросок: <b>[max(1, round(weapon.throwforce))]</b>"
	. += "."

/obj/item/melee/forge/examine(mob/user)
	. = ..()
	. += span_notice(forge_weapon_damage_text(src))
	if(!forge_material)
		return
	. += span_notice("Материал: <b>[forge_material.name]</b> (тир [forge_material.tier_label]), качество: <b>[forge_quality_name(quality)]</b>.")
	if(forge_affix)
		. += span_notice("Руна: <b>[forge_affix.name]</b> — [forge_affix.desc]")
	var/skill = user?.mind ? user.mind.get_skill_level(FORGE_SKILL) : 0
	var/professional = skill >= 5 || (user?.mind?.assigned_role in list("Captain", "Warden", "Blacksmith"))
	if(professional)
		. += span_notice("Проф. оценка: травмы <b>+[wound_bonus]</b>, без брони <b>+[bare_wound_bonus]</b>.")

/obj/item/melee/forge/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ITEM_MELEE_IMPACT, PROC_REF(on_melee_impact))

/obj/item/melee/forge/proc/on_melee_impact(datum/source, atom/target, mob/living/user)
	SIGNAL_HANDLER
	if(!isliving(target))
		return
	var/mob/living/victim = target
	if(QDELETED(victim))
		return
	apply_hit_effects(victim, user)

/obj/item/melee/forge/proc/get_bluespace_teleport_turf(turf/origin, radius = 4, min_distance = 2)
	if(!origin)
		return null
	var/list/valid_turfs = list()
	for(var/turf/open/candidate in range(radius, origin))
		if(candidate == origin || candidate.is_transition_turf() || candidate.is_blocked_turf(TRUE))
			continue
		if(isspaceturf(candidate) || isopenspaceturf(candidate) || isgroundlessturf(candidate))
			continue
		if(min_distance > 1 && get_dist(origin, candidate) < min_distance)
			continue
		var/area/candidate_area = candidate.loc
		if(candidate_area && (candidate_area.area_flags & NOTELEPORT))
			continue
		valid_turfs += candidate
	if(!valid_turfs.len)
		return null
	return pick(valid_turfs)

/obj/item/melee/forge/proc/apply_hit_effects(mob/living/victim, mob/living/user)
	if(forge_affix)
		forge_affix.on_hit(src, victim, user)
	if(!forge_material || unique_item || QDELETED(victim) || victim.stat == DEAD)
		return
	switch(forge_material.special)
		if("uranium")
			victim.reagents?.add_reagent(/datum/reagent/uranium, 10)
			victim.apply_effect(10, EFFECT_IRRADIATE, 0)
		if("bananium")
			if(prob(20))
				victim.Knockdown(2 SECONDS, ignore_canstun = TRUE)
				victim.Stun(1 SECONDS, ignore_canstun = TRUE)
				playsound(src, 'sound/items/bikehorn.ogg', 50, TRUE)
		if("bluespace")
			if(!prob(20))
				return
			var/turf/destination = get_bluespace_teleport_turf(get_turf(victim), 4, 2)
			if(destination && do_teleport(victim, destination, 0, asoundin = 'sound/effects/phasein.ogg', channel = TELEPORT_CHANNEL_BLUESPACE))
				victim.adjustOrganLoss(ORGAN_SLOT_BRAIN, 10)
		if("occult")
			if(forge_is_occult_target(victim))
				victim.apply_damage(round(force * 0.5), BRUTE, BODY_ZONE_CHEST)

/obj/item/melee/forge/proc/configure(datum/forge_material/material, new_quality = 0)
	if(material)
		material.apply_to_weapon(src, clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX))

// Спереди и сбоку ножны и клинок за спиной остаются за телом персонажа.
/obj/item/melee/forge/get_s_store_overlay_layer(mob/living/carbon/human/wearer)
	if(wearer && wearer.dir != NORTH)
		return BODY_BEHIND_LAYER
	return ..()

/obj/item/melee/forge/s_store_overlay_layer_follows_dir()
	return TRUE

/obj/item/melee/forge/on_enter_storage(datum/component/storage/S)
	var/obj/item/storage/belt/sabre/B = S.parent
	if(istype(B))
		playsound(B, 'sound/items/sheath.ogg', 25, 1)
	. = ..()

/obj/item/melee/forge/on_exit_storage(datum/component/storage/S)
	var/obj/item/storage/belt/sabre/B = S.parent
	if(istype(B))
		playsound(B, 'sound/items/unsheath.ogg', 25, 1)
	. = ..()

/obj/item/melee/forge/get_belt_overlay()
	if(!is_type_in_typecache(src, GLOB.forge_sword_sheath_types))
		return ..()
	return mutable_appearance('icons/obj/clothing/belt_overlays.dmi', forge_sword_sheath_overlay_state(src))

/obj/item/melee/forge/get_worn_belt_overlay(icon_file)
	if(!is_type_in_typecache(src, GLOB.forge_sword_sheath_types))
		return ..()
	var/overlay_state = forge_sword_sheath_overlay_state(src)
	if(!icon_exists(icon_file, "-[overlay_state]"))
		overlay_state = "sabre"
	return mutable_appearance(icon_file, "-[overlay_state]")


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
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "longsword_b"
	legacy_state = "legacy_bastard_sword"
	legacy_icon = 'modular_bluemoon/icons/obj/smith/forge_weapons48.dmi'
	force = 15
	armour_penetration = 8
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_SUITSTORE|ITEM_SLOT_BELT

/obj/item/melee/forge/bastard_sword/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/sword_point)

/obj/item/melee/forge/falchion
	name = "falchion"
	base_name = "falchion"
	icon_state = "machete_b"
	legacy_state = "legacy_falchion"
	legacy_icon = 'modular_bluemoon/icons/obj/smith/forge_weapons.dmi'
	force = 18
	armour_penetration = 12
	slot_flags = ITEM_SLOT_SUITSTORE|ITEM_SLOT_BELT

/obj/item/melee/forge/falchion/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/sword_point)

/obj/item/melee/forge/telescopic_spear
	name = "folded telescopic spear"
	base_name = "telescopic spear"
	desc = "Складное копьё с телескопическим древком."
	icon = 'modular_bluemoon/icons/obj/smith/forge_weapons.dmi'
	icon_state = "folded_spear_b"
	force = 10
	throwforce = 10
	armour_penetration = 8
	reach = 1
	w_class = WEIGHT_CLASS_NORMAL
	sharpness = SHARP_POINTY
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE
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
	. += span_notice(extended ? "Развёрнуто: дальность 2 клетки." : "Сложено: используйте в руке, чтобы развернуть.")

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
		reach = 2
		w_class = WEIGHT_CLASS_BULKY
		slot_flags = ITEM_SLOT_SUITSTORE|ITEM_SLOT_BELT
	else
		force = max(1, force - extension_force_delta)
		throwforce = max(1, throwforce - extension_throwforce_delta)
		armour_penetration = max(0, armour_penetration - extension_ap_delta)
		if(!findtext(name, "folded "))
			name = "folded [name]"
		icon_state = "folded_spear_b"
		reach = 1
		w_class = WEIGHT_CLASS_NORMAL
		slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE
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
	legacy_state = "legacy_hammer_axe"
	legacy_icon = 'modular_bluemoon/icons/obj/smith/forge_weapons48.dmi'
	force = 8
	throwforce = 10
	armour_penetration = 10
	w_class = WEIGHT_CLASS_HUGE
	slot_flags = ITEM_SLOT_SUITSTORE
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
	. += span_notice("Скорость: <b>x[toolspeed]</b>.")
	. += span_notice(wielded ? "В двух руках: ломает шлюзы, окна и решётки." : "В одной руке слаб. Возьмите в две руки.")

/obj/item/melee/forge/hammer_axe/on_melee_impact(datum/source, atom/target, mob/living/user)
	. = ..()
	if(!wielded || QDELETED(target))
		return
	if(istype(target, /obj/structure/window))
		var/obj/structure/window/W = target
		W.take_damage(200, BRUTE, MELEE, 0)
	else if(istype(target, /obj/structure/grille))
		var/obj/structure/grille/G = target
		G.take_damage(40, BRUTE, MELEE, 0)

/obj/item/melee/forge/knife
	name = "forged knife"
	base_name = "forged knife"
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "knife_b"
	legacy_state = "legacy_forge_knife"
	legacy_icon = 'modular_bluemoon/icons/obj/smith/forge_weapons.dmi'
	force = 10
	armour_penetration = 10
	w_class = WEIGHT_CLASS_SMALL
	sharpness = SHARP_POINTY
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE

/obj/item/melee/forge/katana
	name = "forged katana"
	base_name = "katana"
	desc = "Изогнутый кованый клинок. Быстрый, хорошо пробивает броню."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "katana"
	legacy_state = "legacy_forge_katana"
	legacy_icon = 'icons/obj/weapons/sword.dmi'
	force = 14
	throwforce = 8
	armour_penetration = 14
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE
	sharpness = SHARP_EDGED
	attack_verb = list("режет", "рубит", "рассекает")

/datum/block_parry_data/forge_weapon
	can_block_directions = BLOCK_DIR_NORTH | BLOCK_DIR_NORTHEAST | BLOCK_DIR_NORTHWEST | BLOCK_DIR_WEST | BLOCK_DIR_EAST
	block_damage_absorption = 5
	block_damage_multiplier = 0.2
	block_start_delay = 0
	block_stamina_cost_per_second = 2.5
	block_stamina_efficiency = 2.5
	block_lock_sprinting = TRUE
	block_projectile_mitigation = 75
	parry_stamina_cost = 7
	parry_time_windup = 0
	parry_time_active = 8
	parry_time_spindown = 0
	parry_time_windup_visual_override = 1
	parry_time_active_visual_override = 3
	parry_time_spindown_visual_override = 4
	parry_time_perfect = 2
	parry_time_perfect_leeway = 1
	parry_imperfect_falloff_percent = 12
	parry_efficiency_considered_successful = 50
	parry_efficiency_perfect = 115
	parry_failed_stagger_duration = 3 SECONDS
	parry_flags = PARRY_DEFAULT_HANDLE_FEEDBACK
	parry_data = list(PARRY_COUNTERATTACK_MELEE_ATTACK_CHAIN = 1.8)

/obj/item/melee/forge/rapier
	name = "forged rapier"
	base_name = "rapier"
	desc = "Тонкий кованый клинок с высоким пробитием."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "rapier"
	legacy_state = "legacy_forge_rapier"
	legacy_icon = 'icons/obj/items_and_weapons.dmi'
	force = 10
	throwforce = 6
	armour_penetration = 22
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE
	sharpness = SHARP_POINTY
	block_parry_data = /datum/block_parry_data/smithrapier
	attack_verb = list("колет", "пронзает")

/obj/item/melee/forge/maul
	name = "forged maul"
	base_name = "maul"
	desc = "Тяжёлая кузнечная кувалда. В двух руках дробит броню и кости."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "sledgehammer"
	legacy_state = "legacy_maul"
	legacy_icon = 'modular_bluemoon/kovac_shitcode/icons/obj/weapons/weapons.dmi'
	force = 10
	throwforce = 8
	armour_penetration = 12
	wound_bonus = 10
	w_class = WEIGHT_CLASS_HUGE
	slot_flags = ITEM_SLOT_SUITSTORE
	attack_speed = CLICK_CD_MELEE * 1.2
	sharpness = SHARP_NONE
	hitsound = 'sound/weapons/genhit.ogg'
	attack_verb = list("дробит", "ломает", "вбивает")

/obj/item/melee/forge/maul/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded = 10, force_wielded = 26)

/obj/item/melee/forge/maul/configure(datum/forge_material/material, new_quality = 0)
	. = ..()
	if(!material)
		return
	var/datum/component/two_handed/grip = GetComponent(/datum/component/two_handed)
	if(grip)
		grip.force_unwielded = force
		grip.force_wielded = min(FORGE_MAX_WEAPON_FORCE, max(force, round(force * 2.2)))

/obj/item/melee/forge/scythe
	name = "forged war scythe"
	base_name = "war scythe"
	desc = "Кованая коса с усиленным лезвием."
	icon = 'modular_bluemoon/icons/obj/weapons/scythe.dmi'
	icon_state = "scythe_t1"
	force = 12
	throwforce = 6
	armour_penetration = 12
	wound_bonus = 15
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_SUITSTORE
	sharpness = SHARP_EDGED
	attack_verb = list("косит", "режет", "потрошит")

/obj/item/melee/forge/scythe/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded = 12, force_wielded = 24)

/obj/item/melee/forge/scythe/configure(datum/forge_material/material, new_quality = 0)
	. = ..()
	if(!material)
		return
	var/datum/component/two_handed/grip = GetComponent(/datum/component/two_handed)
	if(grip)
		grip.force_unwielded = force
		grip.force_wielded = min(FORGE_MAX_WEAPON_FORCE, max(force, round(force * 2)))

/obj/item/pickaxe/forge
	name = "forged pickaxe"
	desc = "Кирка, выкованная из универсального слитка."
	var/datum/forge_material/forge_material
	var/forge_quality = 0
	var/configured_digrange = 1
	var/configured_toolspeed = 1

/obj/item/pickaxe/forge/proc/configure(datum/forge_material/material, new_quality = 0)
	if(!material)
		return
	forge_material = material
	forge_quality = clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX)
	add_atom_colour(material.color, FIXED_COLOUR_PRIORITY)
	configured_digrange = max(1, forge_quality)
	configured_toolspeed = clamp(initial(toolspeed) - forge_quality * 0.2, 0.2, 1.2)
	digrange = configured_digrange
	toolspeed = configured_toolspeed
	name = "[forge_quality_item_name(forge_quality)] [material.item_prefix] pickaxe"
	desc = "Кирка из [material.genitive]. Качество: [forge_quality_name(forge_quality)]. Захват: [configured_digrange]."
	force = max(1, round(initial(force) * material.damage_mult * (1 + forge_quality * 0.08)))
	update_appearance()

/obj/item/pickaxe/forge/attack_self(mob/user)
	if(digrange > 0)
		digrange = 0
		toolspeed = configured_toolspeed / 2
		to_chat(user, span_notice("Кирка переведена в точечный режим: добывается только выбранная порода, скорость выше."))
	else
		digrange = configured_digrange
		toolspeed = configured_toolspeed
		to_chat(user, span_notice("Кирка переведена в широкий режим: захват [configured_digrange], обычная скорость."))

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
	add_atom_colour(material.color, FIXED_COLOUR_PRIORITY)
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
	configured_digrange = 1
	digrange = 1
	configured_toolspeed = clamp(0.65 - (forge_quality * 0.08), 0.3, 0.8)
	toolspeed = configured_toolspeed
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
	force = 18
	throwforce = 22
	armour_penetration = 12
	reach = 2
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_SUITSTORE
	sharpness = SHARP_POINTY
	unique_item = TRUE

/obj/item/melee/forge/star_breaker
	name = "Star Breaker"
	base_name = "Star Breaker"
	desc = "Клинок бесконечности. Пространство вокруг него слегка смещается."
	icon = 'modular_bluemoon/icons/obj/smith/forge_unique.dmi'
	icon_state = "star_breaker"
	force = 30
	armour_penetration = 40
	slot_flags = ITEM_SLOT_SUITSTORE|ITEM_SLOT_BELT
	unique_item = TRUE
	light_color = LIGHT_COLOR_BLUE
	light_range = 2

/obj/item/melee/forge/star_breaker/Initialize(mapload)
	. = ..()
	set_light(2, 1, LIGHT_COLOR_BLUE)

/obj/item/melee/forge/star_breaker/apply_hit_effects(mob/living/victim, mob/living/user)
	. = ..()
	if(QDELETED(victim) || victim.stat == DEAD || !prob(25))
		return
	var/turf/destination = get_bluespace_teleport_turf(get_turf(victim), 5, 2)
	if(destination && do_teleport(victim, destination, 0, asoundin = 'sound/effects/phasein.ogg', channel = TELEPORT_CHANNEL_BLUESPACE))
		victim.adjustOrganLoss(ORGAN_SLOT_BRAIN, 10)

/obj/item/melee/forge/supermatter_hammer
	name = "Supermatter Lord's Hammer"
	base_name = "Supermatter Lord's Hammer"
	desc = "Тяжёлый молот с осколком суперматерии в сердцевине."
	icon = 'modular_bluemoon/icons/obj/smith/forge_unique48.dmi'
	icon_state = "supermatter_hammer"
	force = 28
	armour_penetration = 20
	wound_bonus = 15
	bare_wound_bonus = 20
	w_class = WEIGHT_CLASS_HUGE
	slot_flags = ITEM_SLOT_SUITSTORE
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
	force = 20
	armour_penetration = 12
	slot_flags = ITEM_SLOT_SUITSTORE|ITEM_SLOT_BELT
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
	force = 18
	armour_penetration = 18
	w_class = WEIGHT_CLASS_SMALL
	wound_bonus = 10
	bare_wound_bonus = 15
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE
	unique_item = TRUE

/obj/item/melee/forge/phase_blade
	name = "anomaly-touched blade"
	base_name = "anomaly-touched blade"
	icon = 'modular_bluemoon/icons/obj/smith/forge_unique.dmi'
	icon_state = "phase_blade"
	force = 22
	armour_penetration = 20
	slot_flags = ITEM_SLOT_SUITSTORE|ITEM_SLOT_BELT
	unique_item = TRUE

/obj/item/melee/forge/phase_blade/apply_hit_effects(mob/living/victim, mob/living/user)
	. = ..()
	if(QDELETED(victim) || victim.stat == DEAD || !prob(12))
		return
	var/turf/destination = get_bluespace_teleport_turf(get_turf(victim), 3, 1)
	if(destination)
		do_teleport(victim, destination, 0, asoundin = 'sound/effects/phasein.ogg', channel = TELEPORT_CHANNEL_BLUESPACE)


/obj/item/melee/forge/molot_maul
	name = "Molot gravity maul"
	base_name = "Molot gravity maul"
	desc = "Кувалда с осколком суперматерии; пространство у головы прогибается."
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "singularity_hammer0"
	force = 20
	throwforce = 10
	armour_penetration = 20
	wound_bonus = 15
	bare_wound_bonus = 20
	w_class = WEIGHT_CLASS_HUGE
	slot_flags = ITEM_SLOT_SUITSTORE
	unique_item = TRUE
	sharpness = SHARP_NONE
	hitsound = 'sound/weapons/genhit.ogg'
	light_color = LIGHT_COLOR_BLUE
	light_range = 1

/obj/item/melee/forge/molot_maul/Initialize(mapload)
	. = ..()
	set_light(1, 1, LIGHT_COLOR_BLUE)

/obj/item/melee/forge/molot_maul/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded = 20, force_wielded = 35)

/obj/item/melee/forge/molot_maul/configure(datum/forge_material/material, new_quality = 0)
	. = ..()
	if(!material)
		return
	var/datum/component/two_handed/grip = GetComponent(/datum/component/two_handed)
	if(grip)
		grip.force_unwielded = force
		grip.force_wielded = min(FORGE_MAX_WEAPON_FORCE, max(force, round(force * 1.8)))

/obj/item/melee/forge/molot_maul/apply_hit_effects(mob/living/victim, mob/living/user)
	. = ..()
	if(!prob(15) || QDELETED(victim) || victim.anchored)
		return
	var/turf/target = get_edge_target_turf(victim, get_dir(user, victim))
	if(!target)
		return
	victim.throw_at(target, 2, 2, user, spin = FALSE)
	playsound(victim, 'sound/weapons/punch3.ogg', 40, TRUE)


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
	var/forge_base_name = "monolithic helmet"

/obj/item/clothing/head/helmet/forge/proc/configure(datum/forge_material/material, new_quality = 0)
	if(material)
		material.apply_to_armor(src, clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX), forge_base_name)

/obj/item/clothing/head/helmet/forge/crusader
	name = "crusader helmet"
	desc = "Тяжёлый шлем крестоносца: цельный металл, узкие прорези и толстая подкладка."
	forge_base_name = "crusader helmet"
	icon = 'icons/obj/clothing/hats.dmi'
	icon_state = "crusader"
	item_state = "helmet"
	mob_overlay_icon = 'icons/mob/clothing/head.dmi'
	armor = list(MELEE = 45, BULLET = 40, LASER = 35, ENERGY = 30, BOMB = 35, BIO = 10, RAD = 10, FIRE = 45, ACID = 45)
	resistance_flags = FIRE_PROOF
	clothing_flags = THICKMATERIAL
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDESNOUT
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH

/obj/item/clothing/head/helmet/forge/knight
	name = "knight helmet"
	desc = "Классический рыцарский шлем. Материал задаёт цвет и прочность."
	forge_base_name = "knight helmet"
	icon = 'icons/obj/clothing/hats.dmi'
	icon_state = "knight_greyscale"
	item_state = "helmet"
	mob_overlay_icon = 'icons/mob/clothing/head.dmi'
	armor = list(MELEE = 40, BULLET = 35, LASER = 30, ENERGY = 25, BOMB = 30, BIO = 10, RAD = 10, FIRE = 25, ACID = 30)
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDESNOUT
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH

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
	add_atom_colour("#7fd67f", FIXED_COLOUR_PRIORITY)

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
	var/forge_base_name = "monolithic chestplate"

/obj/item/clothing/suit/armor/forge/proc/configure(datum/forge_material/material, new_quality = 0)
	if(material)
		material.apply_to_armor(src, clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX), forge_base_name)

/obj/item/clothing/suit/armor/forge/crusader
	name = "crusader chestplate"
	desc = "Тяжёлая кованая кираса крестоносца с наплечниками и длинной юбкой."
	forge_base_name = "crusader chestplate"
	icon = 'icons/obj/clothing/suits.dmi'
	icon_state = "crusader"
	item_state = "armor"
	mob_overlay_icon = 'icons/mob/clothing/suit.dmi'
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	armor = list(MELEE = 50, BULLET = 45, LASER = 40, ENERGY = 30, BOMB = 45, BIO = 10, RAD = 10, FIRE = 50, ACID = 50)
	resistance_flags = FIRE_PROOF
	clothing_flags = THICKMATERIAL
	slowdown = 0.35

/obj/item/clothing/suit/armor/forge/knight
	name = "knight chestplate"
	desc = "Классическая рыцарская кираса. Наследует цвет и защитные свойства материала."
	forge_base_name = "knight chestplate"
	icon = 'icons/obj/clothing/suits.dmi'
	icon_state = "knight_greyscale"
	item_state = "armor"
	mob_overlay_icon = 'icons/mob/clothing/suit.dmi'
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	armor = list(MELEE = 45, BULLET = 40, LASER = 35, ENERGY = 25, BOMB = 35, BIO = 10, RAD = 10, FIRE = 25, ACID = 30)
	slowdown = 0.3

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
	cold_protection = HANDS
	heat_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	max_heat_protection_temperature = GLOVES_MAX_TEMP_PROTECT
	var/forge_base_name = "monolithic gloves"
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
		material.apply_to_armor(src, clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX), forge_base_name)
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

/obj/item/clothing/gloves/forge/proc/set_tackler_component(datum/component/new_tackler)
	if(tackler_component == new_tackler)
		return
	if(tackler_component)
		UnregisterSignal(tackler_component, COMSIG_PARENT_QDELETING)
	tackler_component = new_tackler
	if(tackler_component)
		RegisterSignal(tackler_component, COMSIG_PARENT_QDELETING, PROC_REF(on_tackler_qdeleting))

/obj/item/clothing/gloves/forge/proc/clear_tackler_component(release_component = FALSE)
	var/datum/component/tackler/old_tackler = tackler_component
	set_tackler_component(null)
	if(release_component && old_tackler && !QDELETED(old_tackler))
		old_tackler.release_tackle_equipment(src)

/obj/item/clothing/gloves/forge/proc/on_tackler_qdeleting(datum/source)
	SIGNAL_HANDLER
	if(source == tackler_component)
		tackler_component = null

/obj/item/clothing/gloves/forge/equipped(mob/user, slot)
	. = ..()
	if(!ishuman(user) || slot != ITEM_SLOT_GLOVES || !tackler_enabled)
		clear_tackler_component(TRUE)
		return
	var/mob/living/carbon/human/wearer = user
	if(wearer.GetComponent(/datum/component/tackler))
		if(tackler_component && QDELETED(tackler_component))
			tackler_component = null
		return
	var/datum/component/tackler/granted = wearer.LoadComponent(/datum/component/tackler, tackle_stam_cost, tackle_base_knockdown, tackle_range, tackle_speed, tackle_skill_mod, tackle_min_distance)
	if(granted)
		granted.tackle_equipment = src
	set_tackler_component(granted)

/obj/item/clothing/gloves/forge/Destroy()
	clear_tackler_component(TRUE)
	return ..()

/obj/item/clothing/gloves/forge/dropped(mob/user)
	. = ..()
	clear_tackler_component(TRUE)

/obj/item/clothing/gloves/forge/crusader
	name = "crusader gauntlets"
	desc = "Тяжёлые кованые рукавицы крестоносца."
	forge_base_name = "crusader gauntlets"
	icon = 'icons/obj/clothing/gloves.dmi'
	icon_state = "crusader"
	item_state = "crusader"
	mob_overlay_icon = 'icons/mob/clothing/hands.dmi'
	armor = list(MELEE = 30, BULLET = 30, LASER = 25, ENERGY = 20, BOMB = 20, BIO = 10, RAD = 10, FIRE = 30, ACID = 30)
	resistance_flags = FIRE_PROOF

/obj/item/clothing/gloves/forge/knight
	name = "knight gauntlets"
	desc = "Кованые рыцарские перчатки. Материал задаёт цвет и прочность."
	forge_base_name = "knight gauntlets"
	icon = 'modular_bluemoon/icons/obj/clothing/gloves.dmi'
	icon_state = "knight_gloves"
	item_state = "knight_gloves"
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hands.dmi'
	armor = list(MELEE = 25, BULLET = 25, LASER = 20, ENERGY = 15, BOMB = 15, BIO = 10, RAD = 10, FIRE = 20, ACID = 20)

/obj/item/clothing/shoes/forge
	name = "monolithic boots"
	desc = "Тяжёлые ботинки из кованого металла."
	icon = 'modular_bluemoon/icons/obj/clothing/forge_armor_icon.dmi'
	icon_state = "shoes"
	item_state = "shoes"
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/forge_armor_worn.dmi'
	armor = list(MELEE = 20, BULLET = 20, LASER = 20, ENERGY = 15, BOMB = 10, BIO = 10, RAD = 10, FIRE = 15, ACID = 20)
	resistance_flags = FIRE_PROOF
	clothing_flags = NOSLIP
	cold_protection = FEET
	heat_protection = FEET
	min_cold_protection_temperature = SHOES_MIN_TEMP_PROTECT
	max_heat_protection_temperature = SHOES_MAX_TEMP_PROTECT
	slowdown = SHOES_SLOWDOWN + 0.2
	var/forge_base_name = "monolithic boots"
	var/bhop_enabled = FALSE
	var/jumpdistance = 5
	var/jumpspeed = 3
	var/recharging_rate = 60
	var/recharging_time = 0
	var/jumping = FALSE

/obj/item/clothing/shoes/forge/proc/configure(datum/forge_material/material, new_quality = 0, obj/item/clothing/shoes/source)
	if(material)
		material.apply_to_armor(src, clamp(new_quality, FORGE_QUALITY_MIN, FORGE_QUALITY_MAX), forge_base_name)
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
	if(isspaceturf(get_turf(user)))
		to_chat(user, span_warning("В открытом космосе не от чего оттолкнуться."))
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

/obj/item/clothing/shoes/forge/crusader
	name = "crusader sabatons"
	desc = "Тяжёлые кованые сабатоны крестоносца."
	forge_base_name = "crusader sabatons"
	icon = 'icons/obj/clothing/shoes.dmi'
	icon_state = "crusader"
	item_state = "crusader"
	mob_overlay_icon = 'icons/mob/clothing/feet.dmi'
	armor = list(MELEE = 30, BULLET = 30, LASER = 25, ENERGY = 20, BOMB = 20, BIO = 10, RAD = 10, FIRE = 30, ACID = 30)
	resistance_flags = FIRE_PROOF
	slowdown = SHOES_SLOWDOWN + 0.25

/obj/item/clothing/shoes/forge/knight
	name = "knight sabatons"
	desc = "Кованые рыцарские сабатоны. Материал задаёт цвет и прочность."
	forge_base_name = "knight sabatons"
	icon = 'icons/obj/clothing/shoes.dmi'
	icon_state = "crusader"
	item_state = "crusader"
	mob_overlay_icon = 'icons/mob/clothing/feet.dmi'
	armor = list(MELEE = 25, BULLET = 25, LASER = 20, ENERGY = 15, BOMB = 15, BIO = 10, RAD = 10, FIRE = 20, ACID = 20)
	slowdown = SHOES_SLOWDOWN + 0.2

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

/obj/item/storage/belt/sabre/forge
	name = "forged sword sheath"
	desc = "Универсальные ножны под клинковое оружие. Вмещают мечи вплоть до двуручных; крупное оружие крепится в слоте хранения брони."
	icon_state = "rsheath"
	item_state = "rsheath"
	w_class = WEIGHT_CLASS_BULKY
	content_overlays = FALSE
	onmob_overlays = FALSE
	starting_sword = null
	fitting_swords = list()

/obj/item/storage/belt/sabre/forge/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 1
	STR.max_w_class = WEIGHT_CLASS_HUGE
	STR.max_combined_w_class = WEIGHT_CLASS_HUGE
	STR.rustle_sound = FALSE
	STR.can_hold = GLOB.forge_sword_sheath_types
	STR.quickdraw = TRUE
	AddElement(/datum/element/update_icon_updates_onmob)

/obj/item/storage/belt/sabre/forge/update_overlays()
	. = ..()
	if(length(contents))
		. += mutable_appearance('icons/obj/clothing/belt_overlays.dmi', forge_sword_sheath_overlay_state(contents[1]))

/obj/item/storage/belt/sabre/forge/worn_overlays(isinhands, icon_file, used_state, style_flags = NONE)
	. = ..()
	if(!isinhands && icon_file && length(contents))
		var/overlay_state = forge_sword_sheath_overlay_state(contents[1])
		if(!icon_exists(icon_file, "-[overlay_state]"))
			overlay_state = "sabre"
		. += mutable_appearance(icon_file, "-[overlay_state]")
