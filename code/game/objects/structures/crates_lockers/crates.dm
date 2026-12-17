/obj/structure/closet/crate
	name = "crate"
	desc = "A rectangular steel crate."
	icon = 'icons/obj/crates.dmi'
	icon_state = "crate"
	shadow_weight = 0.35
	req_access = null
	can_weld_shut = FALSE
	horizontal = TRUE
	allow_objects = TRUE
	allow_dense = TRUE
	dense_when_open = TRUE
	pass_flags_self = PASSJUMP
	climbable = TRUE
	climb_time = 10 //real fast, because let's be honest stepping into or onto a crate is easy
	climb_stun = 0 //climbing onto crates isn't hard, guys
	door_anim_time = 0 // no animation
	x_shake_pixel_shift = 1
	y_shake_pixel_shift = 2
	delivery_icon = "deliverycrate"
	material_drop = /obj/item/stack/sheet/plasteel
	material_drop_amount = 5
	var/obj/item/paper/manifest

/obj/structure/closet/crate/Initialize(mapload)
	. = ..()
	if(icon_state == "[initial(icon_state)]open")
		opened = TRUE
	// 	AddElement(/datum/element/climbable, climb_time = crate_climb_time * 0.5, climb_stun = 0)
	// else
	// 	AddElement(/datum/element/climbable, climb_time = crate_climb_time, climb_stun = 0)
	update_icon()

/obj/structure/closet/crate/CanAllowThrough(atom/movable/mover, turf/target)
	. = ..()
	if(!istype(mover, /obj/structure/closet))
		var/obj/structure/closet/crate/locatedcrate = locate(/obj/structure/closet/crate) in get_turf(mover)
		if(locatedcrate) //you can walk on it like tables, if you're not in an open crate trying to move to a closed crate
			if(opened) //if we're open, allow entering regardless of located crate openness
				return TRUE
			if(!locatedcrate.opened) //otherwise, if the located crate is closed, allow entering
				return TRUE

/obj/structure/closet/crate/update_icon_state()
	icon_state = "[initial(icon_state)][opened ? "open" : ""]"

/obj/structure/closet/crate/closet_update_overlays(list/new_overlays)
	. = new_overlays
	if(manifest)
		. += "manifest"

/obj/structure/closet/crate/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	// BLUEMOON ADD
	if(istype(src.loc, /obj/structure/crate_shelf))
		return FALSE // No opening crates in shelves!!
	// BLUEMOON ADD END
	. = ..()
	if(manifest)
		tear_manifest(user)

// BLUEMOON ADD - Добавляет обработку при переретаскивании ящика на стелаж
/obj/structure/closet/crate/MouseDrop(atom/drop_atom, src_location, over_location)
	. = ..()
	var/mob/living/user = usr
	if(!isliving(user))
		return // Ghosts busted.
	if(!isturf(user.loc) || user.incapacitated() || user.body_position == LYING_DOWN)
		return // If the user is in a weird state, don't bother trying.
	if(get_dist(drop_atom, src) != 1 || get_dist(drop_atom, user) != 1)
		return // Check whether the crate is exactly 1 tile from the shelf and the user.
	if(istype(drop_atom, /turf/open) && istype(loc, /obj/structure/crate_shelf) && user.Adjacent(drop_atom))
		var/obj/structure/crate_shelf/shelf = loc
		return shelf.unload(src, user, drop_atom) // If we're being dropped onto a turf, and we're inside of a crate shelf, unload.
	if(istype(drop_atom, /obj/structure/crate_shelf) && isturf(loc) && user.Adjacent(src))
		var/obj/structure/crate_shelf/shelf = drop_atom
		return shelf.load(src, user) // If we're being dropped onto a crate shelf, and we're in a turf, load.
// BLUEMOON ADD END

/obj/structure/closet/crate/open(mob/living/user, force = FALSE)
	. = ..()
	if(. && manifest)
		var/obj/item/paper/torn_manifest = manifest
		set_manifest(null)
		to_chat(user, "<span class='notice'>The manifest is torn off [src].</span>")
		playsound(src, 'sound/items/poster_ripped.ogg', 75, TRUE)
		torn_manifest.forceMove(get_turf(src))

// cit specific
/obj/structure/closet/crate/handle_lock_addition()
	return

/obj/structure/closet/crate/handle_lock_removal()
	return

/obj/structure/closet/crate/proc/tear_manifest(mob/user)
	if(!manifest)
		return
	var/obj/item/paper/torn_manifest = manifest
	set_manifest(null)
	to_chat(user, "<span class='notice'>You tear the manifest off of [src].</span>")
	playsound(src, 'sound/items/poster_ripped.ogg', 75, TRUE)

	torn_manifest.forceMove(loc)
	if(ishuman(user))
		user.put_in_hands(torn_manifest)

/// Накладная лежит в contents ящика и умирает вместе с ним от взрыва - ссылка на неё
/// обязана опускаться сама, иначе open()/tear_manifest() двигали qdel-нутую бумагу
/// (прод-раунд 10150).
/obj/structure/closet/crate/proc/set_manifest(obj/item/paper/new_manifest)
	if(manifest == new_manifest)
		return
	if(manifest)
		UnregisterSignal(manifest, COMSIG_PARENT_QDELETING)
	manifest = new_manifest
	if(manifest)
		RegisterSignal(manifest, COMSIG_PARENT_QDELETING, PROC_REF(on_manifest_deleted))
	update_icon()

/obj/structure/closet/crate/proc/on_manifest_deleted(datum/source)
	SIGNAL_HANDLER
	manifest = null
	update_icon()

/obj/structure/closet/crate/coffin
	name = "coffin"
	desc = "It's a burial receptacle for the dearly departed."
	icon_state = "coffin"
	resistance_flags = FLAMMABLE
	can_weld_shut = FALSE
	breakout_time = 200
	max_integrity = 70
	material_drop = /obj/item/stack/sheet/mineral/wood
	material_drop_amount = 5
	var/pryLidTimer = 250

/obj/structure/closet/crate/coffin/examine(mob/user)
	. = ..()
	if(user.mind?.has_antag_datum(ANTAG_DATUM_BLOODSUCKER))
		. += {"<span class='cult'>This is a coffin which you can use to regenerate your burns and other wounds faster.</span>"}
		. += {"<span class='cult'>You can also thicken your blood if you survive the day, and hide from the sun safely while inside.</span>"}
	/*	if(user.mind.has_antag_datum(ANTAG_DATUM_VASSAL)
			. += {"<span class='cult'>This is a coffin which your master can use to shield himself from the unforgiving sun.\n
			You yourself are still human and dont need it. Yet.</span>"} */

/obj/structure/closet/crate/coffin/attacked_by(obj/item/I, mob/living/user)
	. = ..()
	if(!istype(I, /obj/item/sign/flag) || opened)
		return
	var/obj/item/sign/flag/flag = I
	flag.lock_coffin(src)

/obj/structure/closet/crate/coffin/bust_open()
	. = ..()
	icon = initial(icon)
	icon_state = initial(icon_state)
	update_icon()

/obj/structure/closet/crate/internals
	desc = "An internals crate."
	name = "internals crate"
	icon_state = "o2crate"

/obj/structure/closet/crate/trashcart
	desc = "A heavy, metal trashcart with wheels."
	name = "trash cart"
	icon_state = "trashcart"

/obj/structure/closet/crate/trashcart/Moved()
	. = ..()
	if(has_gravity())
		playsound(src, 'sound/effects/roll.ogg', 100, TRUE)

/obj/structure/closet/crate/trashcart/laundry
	name = "laundry cart"
	desc = "A large cart for hauling around large amounts of laundry."
	icon_state = "laundry"

/obj/structure/closet/crate/medical
	desc = "A medical crate."
	name = "medical crate"
	icon_state = "medicalcrate"

/obj/structure/closet/crate/freezer
	desc = "A freezer."
	name = "freezer"
	icon = 'icons/obj/storage/freezer.dmi'
	icon_state = "freezer"

/obj/structure/closet/crate/freezer/update_icon_state()
	icon_state = "[initial(icon_state)][opened ? "_open" : ""]"

//Snowflake organ freezer code
//Order is important, since we check source, we need to do the check whenever we have all the organs in the crate

/obj/structure/closet/crate/freezer/open(mob/living/user, force = FALSE)
	recursive_organ_check(src)
	..()

/obj/structure/closet/crate/freezer/close()
	..()
	recursive_organ_check(src)

/obj/structure/closet/crate/freezer/Destroy()
	recursive_organ_check(src)
	return ..()

/obj/structure/closet/crate/freezer/Initialize(mapload)
	. = ..()
	recursive_organ_check(src)

/obj/structure/closet/crate/freezer/blood
	name = "blood freezer"
	desc = "A freezer containing packs of blood."
	icon = 'icons/obj/crates.dmi'
	icon_state = "surgery"

/obj/structure/closet/crate/freezer/blood/update_icon_state()
	icon_state = "[initial(icon_state)][opened ? "open" : ""]"

/obj/structure/closet/crate/freezer/blood/fake
	should_populate_contents = FALSE

/obj/structure/closet/crate/freezer/blood/PopulateContents()
	. = ..()
	new /obj/item/reagent_containers/blood(src)
	new /obj/item/reagent_containers/blood(src)
	new /obj/item/reagent_containers/blood/APlus(src)
	new /obj/item/reagent_containers/blood/AMinus(src)
	new /obj/item/reagent_containers/blood/BMinus(src)
	new /obj/item/reagent_containers/blood/BPlus(src)
	new /obj/item/reagent_containers/blood/ABMinus(src)
	new /obj/item/reagent_containers/blood/ABPlus(src)
	new /obj/item/reagent_containers/blood/OMinus(src)
	new /obj/item/reagent_containers/blood/OPlus(src)
	new /obj/item/reagent_containers/blood/jellyblood(src)
	new /obj/item/reagent_containers/blood/insect(src)
	new /obj/item/reagent_containers/blood/synthetics(src)
	new /obj/item/reagent_containers/blood/random(src)

/obj/structure/closet/crate/freezer/surplus_limbs
	name = "surplus prosthetic limbs"
	desc = "A crate containing an assortment of cheap prosthetic limbs."

/obj/structure/closet/crate/freezer/surplus_limbs/fake
	should_populate_contents = FALSE

/obj/structure/closet/crate/freezer/surplus_limbs/PopulateContents()
	. = ..()
	new /obj/item/bodypart/l_arm/robot/surplus(src)
	new /obj/item/bodypart/l_arm/robot/surplus(src)
	new /obj/item/bodypart/r_arm/robot/surplus(src)
	new /obj/item/bodypart/r_arm/robot/surplus(src)
	new /obj/item/bodypart/l_leg/robot/surplus(src)
	new /obj/item/bodypart/l_leg/robot/surplus(src)
	new /obj/item/bodypart/r_leg/robot/surplus(src)
	new /obj/item/bodypart/r_leg/robot/surplus(src)

/obj/structure/closet/crate/radiation
	desc = "A crate with a radiation sign on it."
	name = "radiation crate"
	icon_state = "radiation"
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/structure/closet/crate/hydroponics
	name = "hydroponics crate"
	desc = "All you need to destroy those pesky weeds and pests."
	icon_state = "hydrocrate"

/obj/structure/closet/crate/engineering
	name = "engineering crate"
	icon_state = "engi_crate"

/obj/structure/closet/crate/engineering/electrical
	icon_state = "engi_e_crate"

/obj/structure/closet/crate/rcd
	desc = "A crate for the storage of an RCD."
	name = "\improper RCD crate"
	icon_state = "engi_crate"

/obj/structure/closet/crate/rcd/fake
	should_populate_contents = FALSE

/obj/structure/closet/crate/rcd/PopulateContents()
	..()
	for(var/i in 1 to 4)
		new /obj/item/rcd_ammo(src)
	new /obj/item/construction/rcd(src)

/obj/structure/closet/crate/science
	name = "science crate"
	desc = "A science crate."
	icon_state = "scicrate"

/obj/structure/closet/crate/solarpanel_small
	name = "budget solar panel crate"
	icon_state = "engi_e_crate"

/obj/structure/closet/crate/solarpanel_small/PopulateContents()
	..()
	for(var/i in 1 to 13)
		new /obj/item/solar_assembly(src)
	new /obj/item/circuitboard/computer/solar_control(src)
	new /obj/item/paper/guides/jobs/engi/solars(src)
	new /obj/item/electronics/tracker(src)

/obj/structure/closet/crate/goldcrate
	name = "gold crate"

/obj/structure/closet/crate/goldcrate/PopulateContents()
	..()
	for(var/i in 1 to 3)
		new /obj/item/stack/sheet/mineral/gold(src, 1, FALSE)
	new /obj/item/storage/belt/champion(src)

/obj/structure/closet/crate/silvercrate
	name = "silver crate"

/obj/structure/closet/crate/silvercrate/PopulateContents()
	..()
	for(var/i in 1 to 5)
		new /obj/item/coin/silver(src)

/obj/structure/closet/crate/tarkov
	name = "Tarkov Crate"
	icon_state = "exocrate"

/obj/structure/closet/crate/syndie
	name = "Syndicate Crate"
	icon = 'icons/obj/crates_new.dmi'
	icon_state = "syndicrate"
