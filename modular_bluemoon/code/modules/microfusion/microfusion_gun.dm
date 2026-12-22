// MCR-01 and its assets are ported from NovaSector before PR #561.
/obj/item/gun/microfusion
	name = "microfusion rifle"
	desc = "Модульная энергетическая винтовка от Micron Control Systems. Сменный фазовый излучатель и микроячейка питают лазерные болты."
	icon = 'modular_bluemoon/code/modules/microfusion/icons/microfusion_gun40x32.dmi'
	icon_state = "mcr01"
	item_state = "mcr01"
	lefthand_file = 'modular_bluemoon/code/modules/microfusion/icons/guns_lefthand.dmi'
	righthand_file = 'modular_bluemoon/code/modules/microfusion/icons/guns_righthand.dmi'
	mob_overlay_icon = 'modular_bluemoon/code/modules/microfusion/icons/guns_worn.dmi'
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_HEAVY
	obj_flags = UNIQUE_RENAME
	fire_sound = 'modular_bluemoon/code/modules/modular_laser_rifle/sounds/laser.ogg'
	fire_sound_volume = 100
	empty_chamber_sound = 'modular_bluemoon/code/modules/microfusion/sound/dry_fire.ogg'
	var/cell_type = /obj/item/stock_parts/cell/microfusion
	var/phase_emitter_type = /obj/item/microfusion_phase_emitter
	var/obj/item/stock_parts/cell/microfusion/cell
	var/obj/item/microfusion_phase_emitter/phase_emitter
	var/obj/item/ammo_casing/energy/laser/microfusion/lens
	/// Attachment types installed when this rifle is created.
	var/list/starting_attachments
	var/list/attachments = list()
	var/heat_per_shot = 100
	var/heat_dissipation_bonus = 0

/obj/item/gun/microfusion/mcr01
	name = "MCR-01"
	desc = "Передовое модульное энергетическое оружие производства Micron Control Systems. Он стреляет отдельными болтами, а не непрерывным лучом, и его можно настроить с помощью взаимозаменяемых деталей."

/obj/item/gun/microfusion/mcr01/nanotrasen
	name = "MCR-01 (Nanotrasen)"
	starting_attachments = list(/obj/item/microfusion_gun_attachment/camo/nanotrasen)

/obj/item/gun/microfusion/mcr01/syndicate
	name = "MCR-01 (Syndicate)"
	starting_attachments = list(/obj/item/microfusion_gun_attachment/camo/syndicate)

/obj/item/gun/microfusion/mcr01/disabler
	name = "MCR-01 Disabler"
	desc = "Бриговая медицинская служебная винтовка со встроенным дизейблерным модулем. Его фазовый регулятор допускает только нелетальные конфигурации."
	starting_attachments = list(/obj/item/microfusion_gun_attachment/barrel/disabler)

/obj/item/gun/microfusion/mcr01/disabler/can_shoot()
	return ..() && !lens.harmful

/obj/item/gun/microfusion/mcr01/disabler/shoot_with_empty_chamber(mob/living/user)
	if(lens?.harmful && user)
		balloon_alert(user, "non-lethal module required!")
		return
	return ..()

/obj/item/gun/microfusion/mcr01/advanced
	name = "advanced MCR-01"
	cell_type = /obj/item/stock_parts/cell/microfusion/advanced
	phase_emitter_type = /obj/item/microfusion_phase_emitter/advanced

/obj/item/gun/microfusion/mcr01/advanced/vanguard_sniper
	name = "Vanguard MCR-01 Lance"
	desc = "Стрелковый вариант MCR-01 для экспедиций «Авангард». Его лафет Lance и оптический прицел подходят для ведения боя на дальних дистанциях за счет более высокого энергопотребления и меньшей скорострельности."
	pin = /obj/item/firing_pin/explorer
	starting_attachments = list(
		/obj/item/microfusion_gun_attachment/barrel/lance,
		/obj/item/microfusion_gun_attachment/scope,
	)

/obj/item/gun/microfusion/Initialize(mapload)
	. = ..()
	lens = new(src)
	phase_emitter = new phase_emitter_type(src)
	phase_emitter.parent_gun = src
	cell = new cell_type(src)
	cell.install_in_gun(src)
	for(var/attachment_type in starting_attachments)
		var/obj/item/microfusion_gun_attachment/attachment = new attachment_type(src)
		if(!install_attachment(attachment))
			qdel(attachment)
	cell.give(cell.maxcharge)
	AddElement(/datum/element/update_icon_updates_onmob)
	AddComponent(/datum/component/ammo_hud)
	update_appearance()

/obj/item/gun/microfusion/Destroy()
	chambered = null
	QDEL_NULL(lens)
	QDEL_NULL(cell)
	QDEL_NULL(phase_emitter)
	QDEL_LIST(attachments)
	return ..()

/obj/item/gun/microfusion/Exited(atom/movable/gone, atom/new_location)
	. = ..()
	if(QDELING(src))
		return
	if(gone == cell)
		var/obj/item/stock_parts/cell/microfusion/removed_cell = cell
		cell = null
		chambered = null
		if(!QDELETED(removed_cell))
			removed_cell.uninstall_from_gun()
	else if(gone == phase_emitter)
		phase_emitter.parent_gun = null
		phase_emitter = null
		chambered = null
	else if(gone in attachments)
		var/obj/item/microfusion_gun_attachment/attachment = gone
		attachments -= attachment
		attachment.on_remove(src)
		update_attachments()
		return
	else
		return
	update_appearance()

/obj/item/gun/microfusion/get_cell()
	return cell

/obj/item/gun/microfusion/emp_act(severity)
	. = ..()
	if(!(. & EMP_PROTECT_CONTENTS))
		recharge_newshot()
		update_appearance()

/obj/item/gun/microfusion/can_shoot()
	return phase_emitter && !phase_emitter.damaged && cell && lens && cell.charge >= lens.e_cost

/obj/item/gun/microfusion/recharge_newshot()
	if(!can_shoot())
		chambered = null
		return
	if(lens.GetComponent(/datum/component/pellet_cloud))
		// The previous scatter volley still uses its casing to track hits.
		var/obj/item/ammo_casing/energy/laser/microfusion/fired_lens = lens
		lens = new(src, fired_lens)
		qdel(fired_lens)
	lens.newshot()
	chambered = lens

/obj/item/gun/microfusion/process_chamber(mob/living/user)
	if(chambered && !lens.BB && cell)
		var/stabilised = cell.stabilised
		cell.use(lens.e_cost)
		if(!stabilised && prob(40))
			do_sparks(2, FALSE, src)
	recharge_newshot()

/obj/item/gun/microfusion/on_cooldown()
	return ..() || (phase_emitter && world.time < last_fire + fire_delay + phase_emitter.fire_delay)

/obj/item/gun/microfusion/do_fire(atom/target, mob/living/user, message = TRUE, params, zone_override = "", bonus_spread = 0, stam_cost = 0)
	if(!prepare_shot(user))
		return FALSE
	return ..()

/obj/item/gun/microfusion/do_burst_shot(mob/living/user, atom/target, message = TRUE, params = null, zone_override = "", sprd = 0, randomized_gun_spread = 0, randomized_bonus_spread = 0, rand_spr = 0, iteration = 0, stam_cost = 0)
	if(!firing)
		return FALSE
	if(iteration > 1 && !prepare_shot(user))
		firing = FALSE
		return FALSE
	return ..()

/obj/item/gun/microfusion/proc/prepare_shot(mob/living/user)
	recharge_newshot()
	if(!chambered || phase_emitter.firing_error())
		shoot_with_empty_chamber(user)
		return FALSE
	return TRUE

/obj/item/gun/microfusion/shoot_with_empty_chamber(mob/living/user)
	var/failure = phase_emitter ? phase_emitter.firing_error() : "no phase emitter!"
	if(failure && user)
		balloon_alert(user, failure)
		return
	return ..()

/obj/item/gun/microfusion/shoot_live_shot(mob/living/user, pointblank, mob/pbtarget, message, stam_cost)
	. = ..()
	if(phase_emitter)
		phase_emitter.add_heat(heat_per_shot)
		if(phase_emitter.current_heat > phase_emitter.max_heat && ishuman(user))
			var/obj/item/bodypart/arm = user.get_bodypart(user.active_hand_index % 2 ? BODY_ZONE_L_ARM : BODY_ZONE_R_ARM)
			if(arm?.receive_damage(0, 5))
				to_chat(user, span_warning("[src] burns your hand; it's too hot!"))

/obj/item/gun/microfusion/ignition_effect(atom/to_ignite, mob/living/user)
	if(on_cooldown() || !prepare_shot(user) || lens.BB.damage_type != BURN)
		return ""
	if(!cell.use(lens.e_cost))
		return ""
	playsound(src, fire_sound, 50, TRUE)
	last_fire = world.time
	phase_emitter.add_heat(heat_per_shot)
	recharge_newshot()
	update_appearance()
	return span_notice("[user] lights [to_ignite] with [src].")

/obj/item/gun/microfusion/update_overlays()
	. = ..()
	var/is_crossbow = icon_state == "orbital_crossbow"
	var/base_state = is_crossbow ? initial(icon_state) : icon_state
	if(!phase_emitter || !cell)
		. += "[base_state]_phase_emitter_missing"
	else if(phase_emitter.damaged)
		. += "[base_state]_phase_emitter_damaged"
	else if(!can_shoot())
		. += "[base_state]_empty"
	else
		var/charge_section = CEILING(cell.charge * 4 / cell.maxcharge, 1)
		. += "[base_state]_charge[charge_section]_[phase_emitter.icon_state]"
	for(var/obj/item/microfusion_gun_attachment/attachment as anything in attachments)
		// Корпус Lance и прицел уже нарисованы на основной иконке арбалета.
		if(is_crossbow && (attachment.overlay_state == "attachment_lance" || attachment.overlay_state == "attachment_scope"))
			continue
		var/overlay_base = attachment.overlay_state == "attachment_disabler" ? icon_state : base_state
		. += "[overlay_base]_[attachment.overlay_state]"
	SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)

/obj/item/gun/microfusion/worn_overlays(isinhands, icon_file, used_state, style_flags = NONE)
	. = ..()
	if((used_state == "orbital_crossbow" || (isinhands && used_state == "mcr01")) && lens?.projectile_type == /obj/item/projectile/beam/microfusion_disabler)
		. += mutable_appearance(icon_file, "[used_state]_attachment_disabler")

/obj/item/gun/microfusion/get_gunlight_overlay()
	if(gun_light)
		return mutable_appearance(icon, gun_light.on ? "flight_on" : "flight")

/obj/item/gun/microfusion/get_bayonet_overlay()
	if(bayonet)
		return mutable_appearance(icon, "bayonet")

/obj/item/gun/microfusion/examine(mob/user)
	. = ..()
	. += span_notice("Use it in hand to open the maintenance panel. Click it with your empty hand to eject the cell.")
	if(phase_emitter)
		. += span_notice("It has a [phase_emitter.name] installed at [phase_emitter.get_heat_percent()]% heat. Use a crowbar to remove it.")
	else
		. += span_warning("The phase emitter is missing.")
	if(cell)
		. += span_notice("The installed [cell.name] reads [round(cell.charge, 0.1)]/[cell.maxcharge] MF.")
	else
		. += span_warning("The microfusion cell is missing.")
	for(var/obj/item/microfusion_gun_attachment/attachment as anything in attachments)
		. += span_notice("It has a [attachment.name] installed.")

/obj/item/gun/microfusion/attackby(obj/item/attacking_item, mob/living/user, params)
	if(istype(attacking_item, /obj/item/stock_parts/cell/microfusion))
		insert_cell(attacking_item, user)
		return TRUE
	if(istype(attacking_item, /obj/item/microfusion_phase_emitter))
		insert_emitter(attacking_item, user)
		return TRUE
	if(istype(attacking_item, /obj/item/microfusion_gun_attachment))
		install_attachment(attacking_item, user)
		return TRUE
	return ..()

/obj/item/gun/microfusion/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(user.is_holding(src) && cell)
		eject_part(cell, user)
		return TRUE
	return ..()

/obj/item/gun/microfusion/crowbar_act(mob/living/user, obj/item/tool)
	if(!phase_emitter)
		balloon_alert(user, "no phase emitter!")
	else if(eject_part(phase_emitter, user))
		tool.play_tool_sound(src)
	return TOOL_ACT_TOOLTYPE_SUCCESS

/obj/item/gun/microfusion/proc/can_modify_parts(mob/user)
	if(firing || busy_action)
		balloon_alert(user, "rifle is busy!")
		return FALSE
	return TRUE

/obj/item/gun/microfusion/proc/insert_cell(obj/item/stock_parts/cell/microfusion/new_cell, mob/living/user)
	if(!can_modify_parts(user))
		return
	if(!user.transferItemToLoc(new_cell, src))
		return
	if(cell)
		eject_part(cell, user)
	cell = new_cell
	cell.install_in_gun(src)
	playsound(src, 'modular_bluemoon/code/modules/microfusion/sound/mag_insert.ogg', 50, TRUE)
	balloon_alert(user, "cell inserted")
	recharge_newshot()
	update_appearance()

/obj/item/gun/microfusion/proc/insert_emitter(obj/item/microfusion_phase_emitter/new_emitter, mob/living/user)
	if(!can_modify_parts(user))
		return
	if(phase_emitter)
		balloon_alert(user, "already has an emitter!")
		return
	if(!user.transferItemToLoc(new_emitter, src))
		return
	phase_emitter = new_emitter
	phase_emitter.parent_gun = src
	playsound(src, 'modular_bluemoon/code/modules/microfusion/sound/mag_insert.ogg', 50, TRUE)
	balloon_alert(user, "emitter inserted")
	recharge_newshot()
	update_appearance()

/obj/item/gun/microfusion/proc/eject_part(obj/item/part, mob/user)
	if(!can_modify_parts(user) || !part || part.loc != src)
		return FALSE
	var/is_attachment = attachments.Find(part) > 0
	part.forceMove(drop_location())
	user.put_in_hands(part)
	playsound(src, is_attachment ? 'sound/items/screwdriver.ogg' : 'modular_bluemoon/code/modules/microfusion/sound/mag_insert.ogg', 50, TRUE)
	balloon_alert(user, "part removed")
	return TRUE

/obj/item/gun/microfusion/proc/install_attachment(obj/item/microfusion_gun_attachment/attachment, mob/living/user)
	if(!can_modify_parts(user))
		return FALSE
	for(var/obj/item/microfusion_gun_attachment/installed as anything in attachments)
		if(installed.slot == attachment.slot)
			balloon_alert(user, "slot already occupied!")
			return FALSE
		if(is_type_in_list(attachment, installed.incompatible_attachments) || is_type_in_list(installed, attachment.incompatible_attachments))
			balloon_alert(user, "incompatible with [installed]!")
			return FALSE
	if(attachment.loc != src && !user?.transferItemToLoc(attachment, src))
		return FALSE
	attachments += attachment
	attachment.on_install(src)
	update_attachments()
	if(user)
		playsound(src, 'modular_bluemoon/code/modules/microfusion/sound/attachment_install.ogg', 70, TRUE)
		balloon_alert(user, "attachment installed")
	return TRUE

/obj/item/gun/microfusion/proc/update_attachments()
	heat_per_shot = initial(heat_per_shot)
	heat_dissipation_bonus = initial(heat_dissipation_bonus)
	var/total_spread = initial(spread)
	var/total_recoil = initial(recoil)
	var/shot_cost = initial(lens.e_cost)
	for(var/obj/item/microfusion_gun_attachment/attachment as anything in attachments)
		heat_per_shot += attachment.heat_addition
		heat_dissipation_bonus += attachment.cooling_bonus
		total_spread += attachment.spread_adjust
		total_recoil += attachment.recoil_adjust
		shot_cost += attachment.power_usage
	spread = max(0, total_spread)
	recoil = max(0, total_recoil)
	lens.e_cost = shot_cost

	var/obj/item/microfusion_gun_attachment/barrel/barrel_attachment = locate(/obj/item/microfusion_gun_attachment/barrel) in attachments
	var/projectile_type = barrel_attachment?.projectile_override || initial(lens.projectile_type)
	if(lens.projectile_type != projectile_type)
		QDEL_NULL(lens.BB)
		lens.projectile_type = projectile_type
	var/obj/item/projectile/projectile = projectile_type
	lens.harmful = initial(projectile.damage_type) != STAMINA
	lens.pellets = initial(lens.pellets) + barrel_attachment?.pellets_to_add
	lens.variance = initial(lens.variance) + barrel_attachment?.variance_to_add
	fire_sound = barrel_attachment?.new_fire_sound || initial(fire_sound)
	fire_delay = initial(fire_delay) + barrel_attachment?.delay_to_add
	burst_size = initial(burst_size) + barrel_attachment?.burst_to_add
	suppressed = barrel_attachment?.suppresses ? TRUE : null
	recharge_newshot()
	update_appearance()
