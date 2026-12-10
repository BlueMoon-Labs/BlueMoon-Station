/obj/item/chainsaw/dual
	name = "double-ended chainsaw spear"
	desc = "A dangerous, crazy contraption that could fall apart from a slight breeze. WHAT WERE THEY THINKING?!"
	icon = 'modular_splurt/icons/obj/chainsaw.dmi'
	icon_state = "chainsawdual"
	lefthand_file = 'modular_splurt/icons/mob/inhands/weapons/chainsaw_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/weapons/chainsaw_righthand.dmi'
	throw_range = 0
	force_on = 40
	armour_penetration = 20
	block_chance = 50
	item_flags = SLOWS_WHILE_IN_HAND
	slowdown = 2
	custom_materials = list(
		/datum/material/iron = SHEET_MATERIAL_AMOUNT * 12.3,
		/datum/material/alloy/plasteel = SHEET_MATERIAL_AMOUNT * 10,
		/datum/material/glass = SHEET_MATERIAL_AMOUNT * 6.3,
		/datum/material/plastic = SMALL_MATERIAL_AMOUNT * 2
	)

/obj/item/chainsaw/dual/update_icon_state()
	icon_state = on ? "chainsawdual_on" : "chainsawdual"

/obj/item/chainsaw/dual/pre_attack(atom/A, mob/living/user, params, attackchain_flags, damage_multiplier)
	. = ..()
	if(ishuman(user))
		var/mob/living/carbon/human/human_user = user
		if(human_user.dna?.check_mutation(HULK))
			to_chat(user, span_warning("You grip the weapon too hard and accidentally drop it!"))
			user.dropItemToGround(src, force = TRUE)
			return TRUE

/obj/item/chainsaw/dual/attack(mob/living/target_mob, mob/living/user, attackchain_flags = NONE, damage_multiplier = 1)
	if(!on)
		return ..()
	if(prob(50))
		impale(user)
		return TRUE
	return ..()

/obj/item/chainsaw/dual/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(prob(50))
		INVOKE_ASYNC(src, PROC_REF(jedi_spin), user)

/obj/item/chainsaw/dual/proc/jedi_spin(mob/living/user)
	set waitfor = FALSE
	for(var/i in list(NORTH, SOUTH, EAST, WEST, EAST, SOUTH, NORTH, SOUTH, EAST, WEST, EAST, SOUTH))
		if(!user)
			return
		user.setDir(i)
		if(i == WEST)
			user.emote("flip")
		sleep(1)

/obj/item/chainsaw/dual/proc/impale(mob/living/user)
	to_chat(user, span_warning("You horrifically tear yourself with [src]!"))
	user.take_bodypart_damage(45, check_armor = TRUE, wound_bonus = 20, sharpness = SHARP_EDGED)
	user.do_attack_animation(user)
	user.Stun(1 SECONDS)
	user.Knockdown(5 SECONDS)

/obj/item/chainsaw/dual/run_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return)
	if(attack_type & (ATTACK_TYPE_PROJECTILE | ATTACK_TYPE_TACKLE))
		final_block_chance = 0
	. = ..()
	if((. & BLOCK_SUCCESS) && !(attack_type & ATTACK_TYPE_PROJECTILE) && prob(30))
		break_spear()

/obj/item/chainsaw/dual/proc/break_spear()
	playsound(src, 'sound/effects/grillehit.ogg', 50)
	var/turf/drop_turf = drop_location()
	new /obj/item/chainsaw(drop_turf)
	new /obj/item/chainsaw(drop_turf)
	new /obj/item/restraints/handcuffs/cable(drop_turf)
	if(isliving(loc))
		var/mob/living/holder = loc
		holder.balloon_alert(holder, "weapon broken!")
	qdel(src)

/datum/crafting_recipe/chainsaw/dual
	name = "Double-ended chainsaw spear"
	result = /obj/item/chainsaw/dual
	reqs = list(
		/datum/reagent/consumable/ethanol/beer = 20,
		/obj/item/restraints/handcuffs/cable = 2,
		/obj/item/chainsaw = 2,
		/obj/item/stack/rods = 4,
		/obj/item/stack/sticky_tape = 2)
	time = 50
	category = CAT_WEAPONRY
	subcategory = CAT_MELEE
