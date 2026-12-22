#define ROBOTIC_LIGHT_BRUTE_MSG "искрится"
#define ROBOTIC_MEDIUM_BRUTE_MSG "покрыта множеством вмятин"
#define ROBOTIC_HEAVY_BRUTE_MSG "отваливается"

#define ROBOTIC_LIGHT_BURN_MSG "покрыта сажей"
#define ROBOTIC_MEDIUM_BURN_MSG "обуглена"
#define ROBOTIC_HEAVY_BURN_MSG "расплавлена"

//For ye whom may venture here, split up arm / hand sprites are formatted as "l_hand" & "l_arm".
//The complete sprite (displayed when the limb is on the ground) should be named "borg_l_arm".
//Failure to follow this pattern will cause the hand's icons to be missing due to the way get_limb_icon() works to generate the mob's icons using the aux_zone var.

/obj/item/bodypart/l_arm/robot
	name = "cyborg left arm"
	desc = "Скелетная конечность, обернутая псевдомышцами, с корпусом с низкой проводимостью."
	attack_verb = list("slapped", "punched")
	item_state = "buildpipe"
	icon = 'icons/mob/augmentation/augments.dmi'
	flags_1 = CONDUCT_1
	icon_state = "borg_l_arm"
	status = BODYPART_ROBOTIC

	brute_reduction = 2
	burn_reduction = 1
	easy_heal_threshhold = 35 //Resistant against damage, but high mindamage once the threshhold is passed
	threshhold_passed_mindamage = 25

	light_brute_msg = ROBOTIC_LIGHT_BRUTE_MSG
	medium_brute_msg = ROBOTIC_MEDIUM_BRUTE_MSG
	heavy_brute_msg = ROBOTIC_HEAVY_BRUTE_MSG

	light_burn_msg = ROBOTIC_LIGHT_BURN_MSG
	medium_burn_msg = ROBOTIC_MEDIUM_BURN_MSG
	heavy_burn_msg = ROBOTIC_HEAVY_BURN_MSG

/obj/item/bodypart/r_arm/robot
	name = "cyborg right arm"
	desc = "Скелетная конечность, обернутая псевдомышцами, с корпусом с низкой проводимостью."
	attack_verb = list("slapped", "punched")
	item_state = "buildpipe"
	icon = 'icons/mob/augmentation/augments.dmi'
	flags_1 = CONDUCT_1
	icon_state = "borg_r_arm"
	status = BODYPART_ROBOTIC

	brute_reduction = 2
	burn_reduction = 1
	easy_heal_threshhold = 35 //Resistant against damage, but high mindamage once the threshhold is passed
	threshhold_passed_mindamage = 25

	light_brute_msg = ROBOTIC_LIGHT_BRUTE_MSG
	medium_brute_msg = ROBOTIC_MEDIUM_BRUTE_MSG
	heavy_brute_msg = ROBOTIC_HEAVY_BRUTE_MSG

	light_burn_msg = ROBOTIC_LIGHT_BURN_MSG
	medium_burn_msg = ROBOTIC_MEDIUM_BURN_MSG
	heavy_burn_msg = ROBOTIC_HEAVY_BURN_MSG

/obj/item/bodypart/l_leg/robot
	name = "cyborg left leg"
	desc = "Скелетная конечность, обернутая псевдомышцами, с корпусом с низкой проводимостью."
	attack_verb = list("kicked", "stomped")
	item_state = "buildpipe"
	icon = 'icons/mob/augmentation/augments.dmi'
	flags_1 = CONDUCT_1
	icon_state = "borg_l_leg"
	status = BODYPART_ROBOTIC

	brute_reduction = 2
	burn_reduction = 1
	easy_heal_threshhold = 35 //Resistant against damage, but high mindamage once the threshhold is passed
	threshhold_passed_mindamage = 25

	light_brute_msg = ROBOTIC_LIGHT_BRUTE_MSG
	medium_brute_msg = ROBOTIC_MEDIUM_BRUTE_MSG
	heavy_brute_msg = ROBOTIC_HEAVY_BRUTE_MSG

	light_burn_msg = ROBOTIC_LIGHT_BURN_MSG
	medium_burn_msg = ROBOTIC_MEDIUM_BURN_MSG
	heavy_burn_msg = ROBOTIC_HEAVY_BURN_MSG

/obj/item/bodypart/r_leg/robot
	name = "cyborg right leg"
	desc = "Скелетная конечность, обернутая псевдомышцами, с корпусом с низкой проводимостью."
	attack_verb = list("kicked", "stomped")
	item_state = "buildpipe"
	icon = 'icons/mob/augmentation/augments.dmi'
	flags_1 = CONDUCT_1
	icon_state = "borg_r_leg"
	status = BODYPART_ROBOTIC

	brute_reduction = 2
	burn_reduction = 1
	easy_heal_threshhold = 35 //Resistant against damage, but high mindamage once the threshhold is passed
	threshhold_passed_mindamage = 25

	light_brute_msg = ROBOTIC_LIGHT_BRUTE_MSG
	medium_brute_msg = ROBOTIC_MEDIUM_BRUTE_MSG
	heavy_brute_msg = ROBOTIC_HEAVY_BRUTE_MSG

	light_burn_msg = ROBOTIC_LIGHT_BURN_MSG
	medium_burn_msg = ROBOTIC_MEDIUM_BURN_MSG
	heavy_burn_msg = ROBOTIC_HEAVY_BURN_MSG

/obj/item/bodypart/chest/robot
	name = "cyborg torso"
	desc = "Сильно усиленный корпус, содержащий материнские платы киборгов и место для стандартного аккумулятора."
	item_state = "buildpipe"
	icon = 'icons/mob/augmentation/augments.dmi'
	flags_1 = CONDUCT_1
	icon_state = "borg_chest"
	status = BODYPART_ROBOTIC

	brute_reduction = 2
	burn_reduction = 1
	easy_heal_threshhold = 40 //Resistant against damage, but high mindamage once the threshhold is passed
	threshhold_passed_mindamage = 25

	light_brute_msg = ROBOTIC_LIGHT_BRUTE_MSG
	medium_brute_msg = ROBOTIC_MEDIUM_BRUTE_MSG
	heavy_brute_msg = ROBOTIC_HEAVY_BRUTE_MSG

	light_burn_msg = ROBOTIC_LIGHT_BURN_MSG
	medium_burn_msg = ROBOTIC_MEDIUM_BURN_MSG
	heavy_burn_msg = ROBOTIC_HEAVY_BURN_MSG

	var/wired = 0
	var/obj/item/stock_parts/cell/cell = null

/obj/item/bodypart/chest/robot/attackby(obj/item/W, mob/user, params)
	if(istype(W, /obj/item/storage/part_replacer))
		var/obj/item/storage/part_replacer/replacer = W
		var/list/needed_parts = list()
		if(!cell)
			needed_parts[/obj/item/stock_parts/cell] = 1
		if(!wired)
			needed_parts[/obj/item/stack/cable_coil] = 1
		replacer.install_parts(src, user, needed_parts)
		return
	if(istype(W, /obj/item/stock_parts/cell))
		if(src.cell)
			to_chat(user, span_warning("Батарея уже установлена!"))
			return
		else
			if(!(istype(W.loc, /obj/item/storage/part_replacer) ? W.remove_item_from_storage(src) : user.transferItemToLoc(W, src)))
				return
			src.cell = W
			to_chat(user, span_notice("Вы устанавливаете батарею."))
			return TRUE
	else if(istype(W, /obj/item/stack/cable_coil))
		if(src.wired)
			to_chat(user, span_warning("Проводка уже установлена!"))
			return
		if (W.use_tool(src, user, 0, 1))
			src.wired = 1
			to_chat(user, span_notice("Вы устанавливаете проводку."))
			return TRUE
		else
			to_chat(user, span_warning("Для проводки нужен один отрезок кабеля!"))
	else
		return ..()

/obj/item/bodypart/chest/robot/Destroy()
	if(cell)
		qdel(cell)
		cell = null
	return ..()


/obj/item/bodypart/chest/robot/drop_organs(mob/user)
	if(wired)
		new /obj/item/stack/cable_coil(user.loc, 1)
	if(cell)
		cell.forceMove(user.loc)
		cell = null
	..()


/obj/item/bodypart/head/robot
	name = "cyborg head"
	desc = "Стандартный усиленный мозговой корпус с подключенным к позвоночнику нейронным разъемом и сенсорными подвесами."
	item_state = "buildpipe"
	icon = 'icons/mob/augmentation/augments.dmi'
	flags_1 = CONDUCT_1
	icon_state = "borg_head"
	status = BODYPART_ROBOTIC

	brute_reduction = 5
	burn_reduction = 4
	easy_heal_threshhold = 40 //Resistant against damage, but high mindamage once the threshhold is passed
	threshhold_passed_mindamage = 20

	light_brute_msg = ROBOTIC_LIGHT_BRUTE_MSG
	medium_brute_msg = ROBOTIC_MEDIUM_BRUTE_MSG
	heavy_brute_msg = ROBOTIC_HEAVY_BRUTE_MSG

	light_burn_msg = ROBOTIC_LIGHT_BURN_MSG
	medium_burn_msg = ROBOTIC_MEDIUM_BURN_MSG
	heavy_burn_msg = ROBOTIC_HEAVY_BURN_MSG

	var/obj/item/assembly/flash/handheld/flash1 = null
	var/obj/item/assembly/flash/handheld/flash2 = null



/obj/item/bodypart/head/robot/attackby(obj/item/W, mob/user, params)
	if(istype(W, /obj/item/storage/part_replacer))
		var/obj/item/storage/part_replacer/replacer = W
		var/list/needed_parts = list()
		var/missing_flashes = (!flash1) + (!flash2)
		if(missing_flashes)
			needed_parts[/obj/item/assembly/flash/handheld] = missing_flashes
		replacer.install_parts(src, user, needed_parts)
		return
	if(istype(W, /obj/item/assembly/flash/handheld))
		var/obj/item/assembly/flash/handheld/F = W
		if(src.flash1 && src.flash2)
			to_chat(user, span_warning("Обе вспышки уже установлены!"))
			return
		else if(F.crit_fail)
			to_chat(user, span_warning("Нельзя использовать сломанную вспышку!"))
			return
		else
			if(!(istype(F.loc, /obj/item/storage/part_replacer) ? F.remove_item_from_storage(src) : user.transferItemToLoc(F, src)))
				return
			if(src.flash1)
				src.flash2 = F
			else
				src.flash1 = F
			to_chat(user, span_notice("Вы устанавливаете вспышку в глазницу."))
			return TRUE
	else if(W.tool_behaviour == TOOL_CROWBAR)
		if(flash1 || flash2)
			W.play_tool_sound(src)
			to_chat(user, "<span class='notice'>You remove the flash from [src].</span>")
			if(flash1)
				flash1.forceMove(user.loc)
				flash1 = null
			if(flash2)
				flash2.forceMove(user.loc)
				flash2 = null
		else
			to_chat(user, "<span class='warning'>There is no flash to remove from [src].</span>")

	else
		return ..()

/obj/item/bodypart/head/robot/Destroy()
	if(flash1)
		qdel(flash1)
		flash1 = null
	if(flash2)
		qdel(flash2)
		flash2 = null
	return ..()


/obj/item/bodypart/head/robot/drop_organs(mob/user)
	if(flash1)
		flash1.forceMove(user.loc)
		flash1 = null
	if(flash2)
		flash2.forceMove(user.loc)
		flash2 = null
	..()

/obj/item/bodypart/chest/robot/ipc
	name = "IPC torso chassis"
	desc = "Усиленный синтетический каркас туловища, подготовленный для сборки IPC."
	icon = 'icons/mob/augmentation/augments.dmi'
	icon_state = "borg_chest"
	should_draw_gender = TRUE

/obj/item/bodypart/chest/robot/ipc/Initialize(mapload)
	. = ..()
	update_icon_dropped()

/obj/item/bodypart/head/robot/ipc
	name = "IPC cranial chassis"
	desc = "Усиленная синтетическая рама головы, подготовленная для сборки IPC."
	icon = 'icons/mob/augmentation/augments.dmi'
	icon_state = "borg_head"
	should_draw_gender = TRUE

/obj/item/bodypart/head/robot/ipc/Initialize(mapload)
	. = ..()
	update_icon_dropped()



// Surplus lims
/obj/item/bodypart/l_arm/robot/surplus
	name = "surplus prosthetic left arm"
	desc = "Скелетная роботизированная конечность. Устарело и хрупко, но это все равно лучше, чем ничего."
	icon = 'icons/mob/augmentation/surplus_augments.dmi'
	brute_reduction = 0
	burn_reduction = 0
	max_damage = 20
	easy_heal_threshhold = 15 //Weak. Low threshhold, but also relatively low mindamage
	threshhold_passed_mindamage = 10

/obj/item/bodypart/r_arm/robot/surplus
	name = "surplus prosthetic right arm"
	desc = "Скелетная роботизированная конечность. Устарело и хрупко, но это все равно лучше, чем ничего."
	icon = 'icons/mob/augmentation/surplus_augments.dmi'
	brute_reduction = 0
	burn_reduction = 0
	max_damage = 20
	easy_heal_threshhold = 15 //Weak. Low threshhold, but also relatively low mindamage
	threshhold_passed_mindamage = 10

/obj/item/bodypart/l_leg/robot/surplus
	name = "surplus prosthetic left leg"
	desc = "Скелетная роботизированная конечность. Устарело и хрупко, но это все равно лучше, чем ничего."
	icon = 'icons/mob/augmentation/surplus_augments.dmi'
	brute_reduction = 0
	burn_reduction = 0
	max_damage = 20
	easy_heal_threshhold = 15 //Weak. Low threshhold, but also relatively low mindamage
	threshhold_passed_mindamage = 10

/obj/item/bodypart/r_leg/robot/surplus
	name = "surplus prosthetic right leg"
	desc = "Скелетная роботизированная конечность. Устарело и хрупко, но это все равно лучше, чем ничего."
	icon = 'icons/mob/augmentation/surplus_augments.dmi'
	brute_reduction = 0
	burn_reduction = 0
	max_damage = 20
	easy_heal_threshhold = 15 //Weak. Low threshhold, but also relatively low mindamage
	threshhold_passed_mindamage = 10

// Upgraded Surplus lims - Better then robotic limbs
/obj/item/bodypart/l_arm/robot/surplus_upgraded
	name = "reinforced surplus prosthetic left arm"
	desc = "Скелетная роботизированная конечность. Этот усилен для обеспечения лучшей защиты и состоит из деталей с большей устойчивостью к внутренним повреждениям."
	icon = 'icons/mob/augmentation/surplus_augments.dmi'
	brute_reduction = 3
	burn_reduction = 2
	max_damage = 55
	easy_heal_threshhold = 20 //Lower threshhold than true robotic limbs, but very low mindamage too.
	threshhold_passed_mindamage = 5

/obj/item/bodypart/r_arm/robot/surplus_upgraded
	name = "reinforced surplus prosthetic right arm"
	desc = "Скелетная роботизированная конечность. Этот усилен для обеспечения лучшей защиты и состоит из деталей с большей устойчивостью к внутренним повреждениям."
	icon = 'icons/mob/augmentation/surplus_augments.dmi'
	brute_reduction = 3
	burn_reduction = 2
	max_damage = 55
	easy_heal_threshhold = 20 //Lower threshhold than true robotic limbs, but very low mindamage too.
	threshhold_passed_mindamage = 5

/obj/item/bodypart/l_leg/robot/surplus_upgraded
	name = "reinforced surplus prosthetic left leg"
	desc = "Скелетная роботизированная конечность. Этот усилен для обеспечения лучшей защиты и состоит из деталей с большей устойчивостью к внутренним повреждениям."
	icon = 'icons/mob/augmentation/surplus_augments.dmi'
	brute_reduction = 3
	burn_reduction = 2
	max_damage = 55
	easy_heal_threshhold = 20 //Lower threshhold than true robotic limbs, but very low mindamage too.
	threshhold_passed_mindamage = 5

/obj/item/bodypart/r_leg/robot/surplus_upgraded
	name = "reinforced surplus prosthetic right leg"
	desc = "Скелетная роботизированная конечность. Этот усилен для обеспечения лучшей защиты и состоит из деталей с большей устойчивостью к внутренним повреждениям."
	icon = 'icons/mob/augmentation/surplus_augments.dmi'
	brute_reduction = 3
	burn_reduction = 2
	max_damage = 55
	easy_heal_threshhold = 20 //Lower threshhold than true robotic limbs, but very low mindamage too.
	threshhold_passed_mindamage = 5

#undef ROBOTIC_LIGHT_BRUTE_MSG
#undef ROBOTIC_MEDIUM_BRUTE_MSG
#undef ROBOTIC_HEAVY_BRUTE_MSG

#undef ROBOTIC_LIGHT_BURN_MSG
#undef ROBOTIC_MEDIUM_BURN_MSG
#undef ROBOTIC_HEAVY_BURN_MSG
