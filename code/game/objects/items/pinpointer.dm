//Pinpointers are used to track atoms from a distance as long as they're on the same z-level. The captain and nuke ops have ones that track the nuclear authentication disk.
/obj/item/pinpointer
	name = "pinpointer"
	desc = "Портативное устройство слежения, которое фиксирует определенные сигналы."
	icon = 'icons/obj/device.dmi'
	icon_state = "pinpointer"
	item_state = "electronic"
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_SMALL
	lefthand_file = 'icons/mob/inhands/misc/devices_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/devices_righthand.dmi'
	throw_speed = 3
	throw_range = 7
	custom_materials = list(/datum/material/iron = 500, /datum/material/glass = 250)
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	var/active = FALSE
	var/atom/movable/target //The thing we're searching for
	var/minimum_range = 0 //at what range the pinpointer declares you to be at your destination
	var/ignore_suit_sensor_level = FALSE // Do we find people even if their suit sensors are turned off
	var/alert = FALSE // TRUE to display things more seriously
	/// resets target on toggle
	var/resets_target = TRUE

/obj/item/pinpointer/Initialize(mapload)
	. = ..()
	GLOB.pinpointer_list += src

/obj/item/pinpointer/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	GLOB.pinpointer_list -= src
	unset_target()
	return ..()

/obj/item/pinpointer/DoRevenantThrowEffects(atom/target)
	attack_self()

/obj/item/pinpointer/attack_self(mob/living/user)
	active = !active
	if(user)
		user.visible_message("<span class='notice'>[user] [active ? "" : "de"]activates [user.ru_ego()] pinpointer.</span>", "<span class='notice'>You [active ? "" : "de"]activate your pinpointer.</span>")
	playsound(src, 'sound/items/screwdriver2.ogg', 50, 1)
	if(active)
		START_PROCESSING(SSfastprocess, src)
	else
		if(resets_target)
			unset_target()
		STOP_PROCESSING(SSfastprocess, src)
	update_icon()

/obj/item/pinpointer/process()
	if(!active)
		return PROCESS_KILL
	scan_for_target()
	update_icon()

/obj/item/pinpointer/proc/scan_for_target()
	return

/obj/item/pinpointer/proc/set_target(atom/movable/newtarget)
	if(target)
		unset_target()
	target = newtarget
	RegisterSignal(target, COMSIG_PARENT_QDELETING, PROC_REF(unset_target))

/obj/item/pinpointer/proc/unset_target()
	if(!target)
		return
	UnregisterSignal(target, COMSIG_PARENT_QDELETING)
	target = null

/obj/item/pinpointer/update_overlays()
	. = ..()
	if(!active)
		return
	if(!target)
		. += "pinon[alert ? "alert" : ""]null"
		return
	var/turf/here = get_turf(src)
	var/turf/there = get_turf(target)
	if(!here || !there || here.z != there.z)
		. += "pinon[alert ? "alert" : ""]null"
		return
	if(get_dist_euclidian(here,there) <= minimum_range)
		. += "pinon[alert ? "alert" : ""]direct"
	else
		setDir(get_dir(here, there))
		switch(get_dist(here, there))
			if(1 to 8)
				. += "pinon[alert ? "alert" : "close"]"
			if(9 to 16)
				. += "pinon[alert ? "alert" : "medium"]"
			if(16 to INFINITY)
				. += "pinon[alert ? "alert" : "far"]"

/obj/item/pinpointer/proc/human_has_coords_sensors(mob/living/carbon/human/H)
	if(!H || !istype(H.w_uniform, /obj/item/clothing/under))
		return FALSE
	var/obj/item/clothing/under/U = H.w_uniform
	if(U.has_sensor <= NO_SENSORS || U.has_sensor == BROKEN_SENSORS)
		return FALSE
	return U.sensor_mode >= SENSOR_COORDS

/// Датчики в режиме координат — точное наведение; иначе разброс imprecise_range тайлов.
/obj/item/pinpointer/proc/update_person_tracking_precision(mob/living/carbon/human/H, imprecise_range)
	if(human_has_coords_sensors(H))
		minimum_range = 0
	else
		minimum_range = imprecise_range

/obj/item/pinpointer/crew // A replacement for the old crew monitoring consoles
	name = "crew pinpointer"
	desc = "Портативное устройство слежения, указывающее на датчики костюма экипажа."
	icon_state = "pinpointer_crew"
	item_state = "electronic"
	custom_price = PRICE_ABOVE_EXPENSIVE
	var/has_owner = FALSE
	var/pinpointer_owner = null

/obj/item/pinpointer/crew/proc/trackable(mob/living/carbon/human/H)
	if(!istype(H))
		return FALSE
	var/turf/here = get_turf(src)
	var/turf/there = get_turf(H)
	if(!here || !there)
		return FALSE
	if(H.z != 0 && H.z != here.z)
		return FALSE
	if(H.z == 0 && there.z != here.z)
		return FALSE
	if(ignore_suit_sensor_level)
		return TRUE
	var/obj/item/clothing/under/U = astype(H.w_uniform)
	if(!U || !U.has_sensor || U.sensor_mode < SENSOR_COORDS)
		return FALSE
	return TRUE

/obj/item/pinpointer/crew/attack_self(mob/living/user)
	if(active)
		active = FALSE
		user.visible_message("<span class='notice'>[user] deactivates [user.ru_ego()] pinpointer.</span>", "<span class='notice'>You deactivate your pinpointer.</span>")
		playsound(src, 'sound/items/screwdriver2.ogg', 50, 1)
		if(resets_target)
			unset_target() //Restarting the pinpointer forces a target reset
		STOP_PROCESSING(SSfastprocess, src)
		update_icon()
		return
	if (has_owner && !pinpointer_owner)
		pinpointer_owner = user
	if (pinpointer_owner && pinpointer_owner != user)
		to_chat(user, "<span class='notice'>The pinpointer doesn't respond. It seems to only recognise its owner.</span>")
		return
	var/list/name_counts = list()
	var/list/names = list()

	for(var/mob/living/carbon/human/H as anything in GLOB.human_list)
		if(!trackable(H))
			continue

		// Как в крю-мониторе: имя с ID, а без ID — отображаемое имя персонажа.
		var/crewmember_name = H.name || "Неизвестный"
		if(H.wear_id || H.wear_neck)
			var/obj/item/card/id/I = H.wear_id?.GetID()
			if(!I)
				I = H.wear_neck?.GetID()
			if(I && I.registered_name)
				crewmember_name = I.registered_name

		var/selection_name = avoid_assoc_duplicate_keys(crewmember_name, name_counts)
		// Учитываем и персонажей, в настоящем имени которых уже есть суффикс «(2)».
		while(selection_name in names)
			selection_name = avoid_assoc_duplicate_keys(crewmember_name, name_counts)
		names[selection_name] = H

	if(!names.len)
		user.visible_message("<span class='notice'>[user]'s pinpointer fails to detect a signal.</span>", "<span class='notice'>Your pinpointer fails to detect a signal.</span>")
		return

	var/A = tgui_input_list(user, "Сотрудники с включёнными в третий режим датчиками:", "Пинпоинтер", names)
	if(!A || QDELETED(src) || !user || !user.is_holding(src) || user.incapacitated())
		return

	var/mob/living/carbon/human/selected_target = names[A]
	if(QDELETED(selected_target) || !trackable(selected_target))
		return
	set_target(selected_target)
	active = TRUE
	user.visible_message("<span class='notice'>[user] activates [user.ru_ego()] pinpointer.</span>", "<span class='notice'>You activate your pinpointer.</span>")
	playsound(src, 'sound/items/screwdriver2.ogg', 50, 1)
	START_PROCESSING(SSfastprocess, src)
	update_icon()

/obj/item/pinpointer/crew/scan_for_target()
	if(target)
		if(ishuman(target))
			var/mob/living/carbon/human/H = target
			if(!trackable(H))
				unset_target()
	if(!target) //target can be set to null from above code, or elsewhere
		active = FALSE

/obj/item/pinpointer/crew/centcom
	name = "Centcom Pinpointer"
	desc = "Портативное устройство слежения, наводящееся на определённые сигналы. Не нуждается в датчиках костюмов, но работает гораздо менее точно."
	icon_state = "pinpointer_centcom"
	item_state = "electronic"
	minimum_range = 12
	ignore_suit_sensor_level = TRUE

/obj/item/pinpointer/pair
	name = "pair pinpointer"
	desc = "Портативное устройство слежения, которое фиксируется на другой половине соответствующей пары."
	icon_state = "pinpointer_syndicate" // BLUEMOON ADD
	item_state = "electronic" // BLUEMOON ADD - чтобы проще отличать от пинпоинтера на диск
	var/other_pair

/obj/item/pinpointer/pair/Destroy()
	other_pair = null
	. = ..()

/obj/item/pinpointer/pair/scan_for_target()
	set_target(other_pair)

/obj/item/pinpointer/pair/examine(mob/user)
	. = ..()
	if(!active || !target)
		return
	var/mob/mob_holder = get(target, /mob)
	if(istype(mob_holder))
		to_chat(user, "Its pair is being held by [mob_holder].")
		return

/obj/item/storage/box/pinpointer_pairs
	name = "pinpointer pair box"

/obj/item/storage/box/pinpointer_pairs/PopulateContents()
	var/obj/item/pinpointer/pair/A = new(src)
	var/obj/item/pinpointer/pair/B = new(src)

	A.other_pair = B
	B.other_pair = A

/obj/item/pinpointer/shuttle
	name = "fugitive pinpointer"
	desc = "Портативное устройство слежения, которое обнаруживает шаттл охотника за головами и позволяет быстро скрыться."
	icon_state = "pinpointer_hunter"
	item_state = "electronic"
	var/obj/shuttleport

/obj/item/pinpointer/shuttle/Initialize(mapload)
	. = ..()
	shuttleport = SSshuttle.getShuttle("huntership")

/obj/item/pinpointer/shuttle/scan_for_target()
	set_target(shuttleport)

/obj/item/pinpointer/shuttle/Destroy()
	shuttleport = null
	. = ..()

/obj/item/pinpointer/ian
	name = "ian pinpointer"
	desc = "Портативное устройство слежения, которое находит Яна. Сделано из настоящих корги!"
	icon_state = "pinpointer_ian"

/obj/item/pinpointer/ian/scan_for_target()
	set_target(locate(/mob/living/simple_animal/pet/dog/corgi/Ian) in GLOB.mob_living_list)

/obj/item/pinpointer/custom
	resets_target = FALSE

