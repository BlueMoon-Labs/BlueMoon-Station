/obj/item/clothing/head/hair_tie
	name = "hair tie"
	desc = "An elastic hair tie, made to hold your hair up!"
	icon = 'modular_splurt/icons/obj/clothing/hair_tie.dmi'
	icon_state = "hairtie"
	item_state = "hair_tie_worn_no_icon"
	lefthand_file = 'modular_splurt/icons/obj/clothing/hair_tie.dmi'
	righthand_file = 'modular_splurt/icons/obj/clothing/hair_tie.dmi'
	mob_overlay_icon = 'modular_splurt/icons/obj/clothing/hair_tie.dmi'
	slot_flags = ITEM_SLOT_HEAD
	w_class = WEIGHT_CLASS_TINY
	custom_price = PRICE_CHEAP
	var/picked_hairstyle
	var/actual_hairstyle
	var/projectile_to_fire = /obj/item/projectile/bullet/hair_tie
	var/fire_speed = 3 SECONDS
	var/projectile_aim_radius = 30

/obj/item/clothing/head/hair_tie/scrunchie
	name = "scrunchie"
	desc = "An elastic hair tie, its fabric is velvet soft."
	icon_state = "hairtie_scrunchie"

/obj/item/clothing/head/hair_tie/plastic_beads
	name = "colorful hair tie"
	desc = "An elastic hair tie, adornished with colorful plastic beads."
	icon_state = "hairtie_beads"
	custom_materials = list(/datum/material/plastic = HALF_SHEET_MATERIAL_AMOUNT)

/obj/item/clothing/head/hair_tie/syndicate
	name = "\improper Syndicate hair tie"
	desc = "An elastic hair tie with a metal clip, brandishing the logo of the Syndicate."
	icon_state = "hairtie_syndie"
	fire_speed = 1.5 SECONDS
	projectile_to_fire = /obj/item/projectile/bullet/hair_tie/syndicate
	projectile_aim_radius = 0

/obj/item/clothing/head/hair_tie/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state, style_flags = NONE, use_mob_overlay_icon = TRUE, alpha_mask)
	if(!isinhands)
		override_state = "hair_tie_worn_no_icon"
	return ..(default_layer, default_icon_file, isinhands, femaleuniform, override_state, style_flags, use_mob_overlay_icon, alpha_mask)

/obj/item/clothing/head/hair_tie/examine(mob/user)
	. = ..()
	if(picked_hairstyle)
		. += span_notice("Wearing it will change your hairstyle to '[picked_hairstyle]'.")
	. += span_notice("<b>Use in hand</b> to pick a new hairstyle.")
	. += span_notice("<b>Alt-click</b> [src] to fling it.")

/obj/item/clothing/head/hair_tie/mob_can_equip(mob/living/M, mob/living/equipper, slot, disable_warning = FALSE, bypass_equip_delay_self = FALSE, clothing_check = FALSE, list/return_warning)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(H.hair_style == "Bald")
			return FALSE
	return ..()

/obj/item/clothing/head/hair_tie/attack_self(mob/user)
	var/hair_id = tgui_input_list(user, "How does your hair look when its up?", "Pick!", GLOB.hair_styles_list)
	if(!hair_id || hair_id == "Bald")
		balloon_alert(user, "error!")
		return
	balloon_alert(user, "[hair_id]")
	picked_hairstyle = hair_id

/obj/item/clothing/head/hair_tie/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if(!ishuman(user) || !(slot_flags & slot))
		return
	if(!picked_hairstyle)
		return
	var/mob/living/carbon/human/H = user
	H.visible_message(
		span_notice("[H.name] ties up [H.p_their()] hair."),
		span_notice("You tie up your hair!"),
	)
	actual_hairstyle = H.hair_style
	H.hair_style = picked_hairstyle
	H.update_hair()

/obj/item/clothing/head/hair_tie/dropped(mob/user, silent = FALSE)
	. = ..()
	if(!ishuman(user))
		return
	if(!picked_hairstyle || !actual_hairstyle)
		return
	var/mob/living/carbon/human/H = user
	H.visible_message(
		span_notice("[H.name] takes [src] out of [H.p_their()] hair."),
		span_notice("You let down your hair!"),
	)
	H.hair_style = actual_hairstyle
	H.update_hair()
	actual_hairstyle = null

/obj/item/clothing/head/hair_tie/AltClick(mob/living/user)
	if(!user.is_holding(src))
		balloon_alert(user, "hold in-hand!")
		return
	user.visible_message(
		span_danger("[user.name] puts [src] around [user.p_their()] fingers, beginning to flick it!"),
		span_notice("You try to flick [src]!"),
	)
	flick_hair_tie(user)

/obj/item/clothing/head/hair_tie/proc/flick_hair_tie(mob/living/user)
	if(!do_after(user, fire_speed, src))
		return
	var/obj/item/projectile/bullet/hair_tie/proj = new projectile_to_fire(drop_location())
	proj.name = name
	proj.icon_state = icon_state
	proj.hair_tie_type = type
	proj.firer = user
	proj.fired_from = user
	proj.fire(dir2angle(user.dir) + rand(-projectile_aim_radius, projectile_aim_radius))
	playsound(src, 'sound/items/weapons/parry.ogg', 25, TRUE)
	qdel(src)

/obj/item/projectile/bullet/hair_tie
	icon = 'modular_splurt/icons/obj/clothing/hair_tie.dmi'
	icon_state = "hairtie"
	hitsound = 'sound/weapons/genhit.ogg'
	damage = 0
	sharpness = SHARP_NONE
	shrapnel_type = null
	impact_effect_type = null
	ricochet_chance = 0
	range = 7
	knockdown = 1 SECONDS
	var/hair_tie_type = /obj/item/clothing/head/hair_tie

/obj/item/projectile/bullet/hair_tie/proc/drop_hair_tie()
	var/turf/T = get_turf(src)
	if(!T)
		return
	var/obj/item/clothing/head/hair_tie/tie = new hair_tie_type(T)
	tie.icon_state = icon_state

/obj/item/projectile/bullet/hair_tie/on_hit(atom/target, blocked = FALSE, pierce_hit)
	. = ..()
	drop_hair_tie()

/obj/item/projectile/bullet/hair_tie/on_range()
	drop_hair_tie()
	return ..()

/obj/item/projectile/bullet/hair_tie/syndicate
	damage = 10
	stamina = 30
	eyeblur = 2 SECONDS
	jitter = 8 SECONDS

/datum/design/plastic_hair_tie
	name = "Plastic Hair Tie"
	id = "plastic_hair_tie"
	build_type = AUTOLATHE
	materials = list(
		/datum/material/plastic = HALF_SHEET_MATERIAL_AMOUNT,
	)
	build_path = /obj/item/clothing/head/hair_tie/plastic_beads
	category = list("initial", "Misc")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/gear/head/hair_tie
	name = "Hair Tie"
	path = /obj/item/clothing/head/hair_tie

/datum/gear/head/hair_tie_scrunchie
	name = "Scrunchie"
	path = /obj/item/clothing/head/hair_tie/scrunchie

/datum/gear/head/hair_tie_plastic_beads
	name = "Colorful Hair Tie"
	path = /obj/item/clothing/head/hair_tie/plastic_beads
