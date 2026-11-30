/obj/item/microfusion_gun_attachment
	name = "microfusion gun attachment"
	icon = 'modular_bluemoon/code/modules/microfusion/icons/microfusion_gun_attachments.dmi'
	w_class = WEIGHT_CLASS_NORMAL
	var/slot = "unique"
	var/overlay_state
	var/list/incompatible_attachments
	var/heat_addition = 0
	var/power_usage = 0
	var/spread_adjust = 0
	var/recoil_adjust = 0
	var/cooling_bonus = 0

/obj/item/microfusion_gun_attachment/examine(mob/user)
	. = ..()
	. += span_notice("Compatible slot: [slot].")

/obj/item/microfusion_gun_attachment/proc/on_install(obj/item/gun/microfusion/gun)
	return

/obj/item/microfusion_gun_attachment/proc/on_remove(obj/item/gun/microfusion/gun)
	return

/obj/item/microfusion_gun_attachment/barrel
	slot = "barrel"
	var/projectile_override
	var/new_fire_sound
	var/delay_to_add = 0
	var/burst_to_add = 0
	var/pellets_to_add = 0
	var/variance_to_add = 0
	var/suppresses = FALSE

/obj/item/microfusion_gun_attachment/barrel/disabler
	name = "microfusion disabler module"
	desc = "A barrel module that converts a microfusion rifle's laser into a non-lethal disabler beam."
	icon_state = "attachment_disabler"
	overlay_state = "attachment_disabler"
	delay_to_add = 0.3 SECONDS
	projectile_override = /obj/item/projectile/beam/microfusion_disabler
	new_fire_sound = 'sound/weapons/taser2.ogg'

/obj/item/microfusion_gun_attachment/barrel/scatter
	name = "diffuser microfusion lens upgrade"
	desc = "A diffusing lens system that splits one beam into three."
	icon_state = "attachment_scatter"
	overlay_state = "attachment_scatter"
	projectile_override = /obj/item/projectile/beam/laser/microfusion/scatter
	pellets_to_add = 2
	variance_to_add = 20

/obj/item/microfusion_gun_attachment/barrel/scatter/max
	name = "crystalline diffuser microfusion lens upgrade"
	desc = "An experimental lens that splits a beam into seven, with increased recoil and power draw."
	icon_state = "attachment_scattermax"
	overlay_state = "attachment_scattermax"
	projectile_override = /obj/item/projectile/beam/laser/microfusion/scatter/max
	pellets_to_add = 6
	variance_to_add = 25
	recoil_adjust = 1
	spread_adjust = 15
	power_usage = 20

/obj/item/microfusion_gun_attachment/barrel/superheat
	name = "superheating phase emitter upgrade"
	desc = "A barrel attachment that superheats the beam to ignite targets."
	icon_state = "attachment_superheat"
	overlay_state = "attachment_superheat"
	heat_addition = 90
	projectile_override = /obj/item/projectile/beam/laser/microfusion/superheated
	new_fire_sound = 'modular_bluemoon/code/modules/modular_laser_rifle/sounds/vaporize.ogg'

/obj/item/microfusion_gun_attachment/barrel/hellfire
	name = "hellfire emitter upgrade"
	desc = "A barrel attachment that produces fast hellfire bolts capable of inflicting nastier wounds."
	icon_state = "attachment_hellfire"
	overlay_state = "attachment_hellfire"
	heat_addition = 50
	power_usage = 20
	projectile_override = /obj/item/projectile/beam/laser/microfusion/hellfire
	new_fire_sound = 'modular_bluemoon/code/modules/modular_laser_rifle/sounds/melt.ogg'

/obj/item/microfusion_gun_attachment/barrel/repeater
	name = "repeating phase emitter upgrade"
	desc = "Fires two beams in quick succession at the cost of heat and recoil."
	icon_state = "attachment_repeater"
	overlay_state = "attachment_repeater"
	heat_addition = 40
	spread_adjust = 15
	recoil_adjust = 1
	burst_to_add = 1
	delay_to_add = 0.5 SECONDS
	projectile_override = /obj/item/projectile/beam/laser/microfusion/repeater

/obj/item/microfusion_gun_attachment/barrel/repeater/penetrator
	name = "focused repeating phase emitter upgrade"
	desc = "A focused repeater that penetrates armour at the cost of much higher power draw."
	icon_state = "attachment_penetrator"
	overlay_state = "attachment_penetrator"
	power_usage = 80
	projectile_override = /obj/item/projectile/beam/laser/microfusion/penetrator

/obj/item/microfusion_gun_attachment/barrel/xray
	name = "quantum phase inverter array"
	desc = "Shifts the beam into X-rays that pass through solid matter. Power-hungry and prone to overheating."
	icon_state = "attachment_xray"
	overlay_state = "attachment_xray"
	heat_addition = 90
	power_usage = 50
	projectile_override = /obj/item/projectile/beam/laser/microfusion/xray
	new_fire_sound = 'modular_bluemoon/code/modules/microfusion/sound/incinerate.ogg'

/obj/item/microfusion_gun_attachment/barrel/suppressor
	name = "laser suppressor"
	desc = "A barrel attachment that dampens the emitter's report."
	icon_state = "attachment_suppressor"
	overlay_state = "attachment_suppressor"
	new_fire_sound = 'sound/weapons/heavy_shot_suppressed.ogg'
	suppresses = TRUE

/obj/item/microfusion_gun_attachment/barrel/suppressor/emag_act(mob/user)
	if(obj_flags & EMAGGED)
		return FALSE
	..()
	obj_flags |= EMAGGED
	icon_state = "attachment_suppressor_cat"
	overlay_state = icon_state
	new_fire_sound = 'modular_bluemoon/code/modules/microfusion/sound/suppressor_cat.ogg'
	update_appearance()
	var/obj/item/gun/microfusion/rifle = loc
	if(istype(rifle) && rifle.attachments.Find(src))
		rifle.update_attachments()
	balloon_alert(user, "мяу!")
	return TRUE

/obj/item/microfusion_gun_attachment/barrel/honk
	name = "bananium phase emitter upgrade"
	desc = "A honksperimental barrel attachment that makes your lasers funnier."
	icon_state = "attachment_honk"
	overlay_state = "attachment_honk"
	delay_to_add = 2 SECONDS
	new_fire_sound = 'sound/items/bikehorn.ogg'
	projectile_override = /obj/item/projectile/beam/laser/microfusion/honk

/obj/item/microfusion_gun_attachment/barrel/lance
	name = "lance induction carriage"
	desc = "Converts the MCR-01 into a marksman rifle with faster, heavier beams that produce a great deal of heat."
	icon = 'modular_bluemoon/icons/obj/guns/gunkit.dmi'
	icon_state = "kitsuitcase"
	overlay_state = "attachment_lance"
	incompatible_attachments = list(/obj/item/microfusion_gun_attachment/camo)
	heat_addition = 150
	power_usage = 100
	delay_to_add = 2.5 SECONDS
	new_fire_sound = 'sound/weapons/lasercannonfire.ogg'
	projectile_override = /obj/item/projectile/beam/laser/microfusion/lance

/obj/item/microfusion_gun_attachment/barrel/pulse
	name = "pulse induction carriage"
	desc = "An experimental bluespace capacitor and lens that fires military-grade pulse rounds in bursts."
	icon_state = "attachment_pulse"
	overlay_state = "attachment_pulse"
	heat_addition = 150
	power_usage = 50
	projectile_override = /obj/item/projectile/beam/pulse
	burst_to_add = 2
	delay_to_add = 0.2 SECONDS

/obj/item/microfusion_gun_attachment/grip
	name = "grip attachment"
	desc = "An underbarrel grip that improves accuracy."
	icon_state = "attachment_grip"
	overlay_state = "attachment_grip"
	slot = "underbarrel"
	spread_adjust = -10
	recoil_adjust = -1

/obj/item/microfusion_gun_attachment/heatsink
	name = "phase emitter heatsink"
	desc = "An underbarrel heatsink that greatly increases the phase emitter's cooling rate."
	icon_state = "attachment_heatsink"
	overlay_state = "attachment_heatsink"
	slot = "underbarrel"
	cooling_bonus = 50

/obj/item/microfusion_gun_attachment/rgb
	name = "phase emitter spectrograph"
	desc = "Adjusts the colour of the rifle's laser beam. Use it in hand or through the rifle's maintenance panel."
	icon_state = "attachment_rgb"
	overlay_state = "attachment_rgb"
	var/beam_color = COLOR_MOSTLY_PURE_RED

/obj/item/microfusion_gun_attachment/rgb/attack_self(mob/user)
	select_color(user, src)

/obj/item/microfusion_gun_attachment/rgb/proc/select_color(mob/user, obj/item/held_item)
	var/new_color = input(user, "Select a new beam colour.", "Laser colour", beam_color) as null|color
	if(new_color && !QDELETED(src) && user.is_holding(held_item) && (held_item == src || loc == held_item))
		beam_color = new_color

/obj/item/microfusion_gun_attachment/rail
	name = "gun rail attachment"
	desc = "A rail that lets the rifle mount a seclite and a bayonet."
	icon_state = "attachment_rail"
	overlay_state = "attachment_rail"
	slot = "rail"

/obj/item/microfusion_gun_attachment/rail/on_install(obj/item/gun/microfusion/gun)
	gun.can_flashlight = TRUE
	gun.can_bayonet = TRUE

/obj/item/microfusion_gun_attachment/rail/on_remove(obj/item/gun/microfusion/gun)
	gun.can_flashlight = initial(gun.can_flashlight)
	gun.can_bayonet = initial(gun.can_bayonet)
	if(gun.gun_light)
		gun.clear_gunlight()
	if(gun.bayonet)
		gun.bayonet.forceMove(gun.drop_location())
		gun.clear_bayonet()

/obj/item/microfusion_gun_attachment/scope
	name = "scope attachment"
	desc = "A telescopic scope for long-range aiming."
	icon_state = "attachment_scope"
	overlay_state = "attachment_scope"
	slot = "rail"

/obj/item/microfusion_gun_attachment/scope/on_install(obj/item/gun/microfusion/gun)
	gun.zoomable = TRUE
	gun.AddComponent(/datum/component/scope, range_modifier = 1.5, category = "scope_gun")
	gun.azoom = new(gun)
	var/mob/holder = gun.loc
	if(istype(holder) && holder.is_holding(gun))
		gun.azoom.Grant(holder)

/obj/item/microfusion_gun_attachment/scope/on_remove(obj/item/gun/microfusion/gun)
	gun.zoomable = FALSE
	QDEL_NULL(gun.azoom)
	var/datum/component/scope/scope = gun.GetComponent(/datum/component/scope)
	qdel(scope)

/obj/item/microfusion_gun_attachment/camo
	name = "black camo microfusion frame"
	desc = "A frame modification that changes the MCR-01's colour to black."
	icon_state = "attachment_black"
	overlay_state = "attachment_black"
	slot = "camo"

/obj/item/microfusion_gun_attachment/camo/honk
	name = "bananium microfusion frame"
	desc = "A frame modification that plates the MCR-01 in bananium."
	icon_state = "attachment_honk_camo"
	overlay_state = "attachment_honk_camo"

/obj/item/microfusion_gun_attachment/camo/syndicate
	name = "blood red camo microfusion frame"
	desc = "A frame modification that changes the MCR-01's colour to blood red."
	icon_state = "attachment_syndi_camo"
	overlay_state = "attachment_syndi_camo"

/obj/item/microfusion_gun_attachment/camo/nanotrasen
	name = "\improper Nanotrasen brand microfusion frame"
	desc = "A frame modification that changes the MCR-01's colour to Nanotrasen blue."
	icon_state = "attachment_nt_camo"
	overlay_state = "attachment_nt_camo"
