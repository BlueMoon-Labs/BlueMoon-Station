//Right now it's a structure that works off of magic, as it'd require an internal power source for what its supposed to do
/obj/structure/liquid_pump
	name = "portable liquid pump"
	desc = "Насос промышленного класса, способный перекачивать или выбрасывать жидкости. Для работы необходимо сначала закрепиться. Имеет ограниченную емкость внутренней памяти."
	icon = 'modular_bluemoon/modules/liquids/icons/obj/structures/liquid_pump.dmi'
	icon_state = "liquid_pump"
	density = TRUE
	max_integrity = 500
	anchored = FALSE
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	/// How many reagents at maximum can it hold
	var/max_volume = LIQUID_PUMP_MAX_VOLUME
	/// Whether spewing reagents out, instead of siphoning them
	var/spewing_mode = FALSE
	/// Whether it's turned on and processing
	var/turned_on = FALSE
	/// How fast does the pump work, in percentages relative to the volume we're working with
	var/pump_speed_percentage = LIQUID_PUMP_SPEED_PERCENT
	/// How fast does the pump work, in flat values. Flat values on top of percentages to help processing
	var/pump_speed_flat = LIQUID_PUMP_SPEED_FLAT

/obj/structure/liquid_pump/wrench_act(mob/living/user, obj/item/I)
	. = ..()
	default_unfasten_wrench(user, I, LIQUID_PUMP_UNFASTEN_TIME)
	if(!anchored && turned_on)
		toggle_working()
	return TRUE

/obj/structure/liquid_pump/attack_hand(mob/user)
	if(!anchored)
		to_chat(user, span_warning("[src] needs to be anchored first!"))
		return
	to_chat(user, span_notice("You turn [src] [turned_on ? "off" : "on"]."))
	toggle_working()

/obj/structure/liquid_pump/AltClick(mob/user)
	. = ..()
	if(!istype(user))
		return
	to_chat(user, span_notice("You flick [src]'s spewing mode [spewing_mode ? "off" : "on"]."))
	spewing_mode = !spewing_mode
	update_icon()

/obj/structure/liquid_pump/examine(mob/user)
	. = ..()
	. += span_notice("Its anchor bolts are [anchored ? "down and secured" : "up"].")
	. += span_notice("Its currently [turned_on ? "ON" : "OFF"].")
	. += span_notice("Its mode currently is set to [spewing_mode ? "SPEWING" : "SIPHONING"]. (Alt-click to switch)")
	. += span_notice("The pressure gauge shows [reagents.total_volume]/[reagents.maximum_volume].")

/obj/structure/liquid_pump/process()
	if(!isturf(loc))
		return
	var/turf/T = loc
	if(spewing_mode)
		if(!reagents.total_volume)
			return
		var/datum/reagents/tempr = new(max_volume)
		reagents.trans_to(tempr, (reagents.total_volume * pump_speed_percentage) + pump_speed_flat, no_react = TRUE)
		T.add_liquid_from_reagents(tempr)
		qdel(tempr)
	else
		if(!T.liquids)
			return
		var/free_space = reagents.maximum_volume - reagents.total_volume
		if(!free_space)
			return
		var/target_siphon_amt = (T.liquids.total_reagents * pump_speed_percentage) + pump_speed_flat
		if(target_siphon_amt > free_space)
			target_siphon_amt = free_space
		var/datum/reagents/tempr = T.liquids.take_reagents_flat(target_siphon_amt)
		tempr.trans_to(reagents, tempr.total_volume)
		qdel(tempr)
	return

/obj/structure/liquid_pump/update_icon()
	. = ..()
	if(turned_on)
		if(spewing_mode)
			icon_state = "[initial(icon_state)]_spewing"
		else
			icon_state = "[initial(icon_state)]_siphoning"
	else
		icon_state = "[initial(icon_state)]"

/obj/structure/liquid_pump/proc/toggle_working()
	if(turned_on)
		STOP_PROCESSING(SSobj, src)
	else
		START_PROCESSING(SSobj, src)
	turned_on = !turned_on
	update_icon()

/obj/structure/liquid_pump/Initialize(mapload)
	. = ..()
	create_reagents(max_volume)

/obj/structure/liquid_pump/Destroy()
	if(turned_on)
		STOP_PROCESSING(SSobj, src)
	qdel(reagents)
	return ..()
