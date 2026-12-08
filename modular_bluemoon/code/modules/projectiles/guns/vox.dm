// Bluemoon ADD: Paradise Vox weapons adapted to BlueMoon cells, darts and caseless rounds.

/obj/item/stock_parts/cell/vox_spike // Bluemoon ADD
	name = "Vox spike power cell"
	desc = "Съёмная ячейка для шипомёта воксов."
	icon = 'modular_bluemoon/icons/obj/guns/vox_ammo.dmi'
	icon_state = "spike_cell"
	maxcharge = 1000

/obj/item/stock_parts/cell/vox_spike/update_icon_state() // Bluemoon ADD
	return

/obj/item/gun/energy/vox_spike // Bluemoon ADD
	name = "Vox spike gun"
	desc = "Шипомёт с рукоятью под когти воксов. Для питания использует сменную ячейку."
	icon = 'modular_bluemoon/icons/obj/guns/vox_weapons.dmi'
	icon_state = "spike"
	item_state = "spike4"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/vox/guns_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/vox/guns_righthand.dmi'
	cell_type = /obj/item/stock_parts/cell/vox_spike
	ammo_type = list(/obj/item/ammo_casing/energy/vox_spike)
	can_charge = FALSE
	shaded_charge = TRUE
	burst_size = 3
	var/can_swap_spike_cell = TRUE

/obj/item/gun/energy/vox_spike/can_trigger_gun(mob/living/user) // Bluemoon ADD
	if(!isvox(user))
		to_chat(user, span_warning("[src] не реагирует на тебя!"))
		return FALSE
	return ..()

/obj/item/gun/energy/vox_spike/attackby(obj/item/I, mob/user, params) // Bluemoon ADD
	if(!can_swap_spike_cell || !istype(I, cell_type))
		return ..()
	if(!user.transferItemToLoc(I, src))
		return TRUE
	var/obj/item/stock_parts/cell/old_cell = cell
	cell = I
	chambered = null
	recharge_newshot(TRUE)
	if(old_cell)
		old_cell.forceMove(drop_location())
		user.put_in_hands(old_cell)
	update_appearance()
	to_chat(user, span_notice("Ты меняешь ячейку в [src]."))
	return TRUE

/obj/item/gun/energy/vox_spike/update_icon_state() // Bluemoon ADD
	. = ..()
	item_state = "[initial(icon_state)][get_charge_ratio()]"

/obj/item/gun/energy/vox_spike/long // Bluemoon ADD
	name = "Vox spike longgun"
	desc = "Длинный шипомёт воксов. Сам восстанавливает заряд для бронебойных кристаллов."
	icon_state = "spike_long"
	item_state = "spike_long6"
	w_class = WEIGHT_CLASS_BULKY
	charge_sections = 6
	selfcharge = EGUN_SELFCHARGE
	ammo_type = list(/obj/item/ammo_casing/energy/vox_spike/long)

/obj/item/gun/energy/vox_spike/bio // Bluemoon ADD
	name = "Vox spike biogun"
	desc = "Тяжёлый биошипомёт, расходующий питательные вещества владельца для восстановления заряда."
	icon_state = "spike_bio"
	item_state = "spike_bio4"
	w_class = WEIGHT_CLASS_HUGE
	selfcharge = EGUN_SELFCHARGE
	charge_delay = 8
	can_swap_spike_cell = FALSE
	ammo_type = list(/obj/item/ammo_casing/energy/vox_spike/heavy)
	var/nutrition_cost = 20

/obj/item/gun/energy/vox_spike/bio/process() // Bluemoon ADD
	var/mob/living/carbon/human/wielder = loc
	if(!isvox(wielder) || !wielder.is_holding(src) || !cell || cell.charge >= cell.maxcharge || wielder.nutrition < NUTRITION_LEVEL_STARVING + nutrition_cost)
		return
	var/old_charge = cell.charge
	. = ..()
	if(cell?.charge > old_charge)
		wielder.adjust_nutrition(-nutrition_cost)

/obj/item/ammo_casing/energy/vox_spike // Bluemoon ADD
	name = "Vox spike"
	select_name = "spike"
	e_cost = 25
	projectile_type = /obj/item/projectile/bullet/vox_spike
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/luftkuss_taser.ogg'
	firing_effect_type = null

/obj/item/ammo_casing/energy/vox_spike/long // Bluemoon ADD
	e_cost = 50
	projectile_type = /obj/item/projectile/bullet/vox_spike/long

/obj/item/ammo_casing/energy/vox_spike/heavy // Bluemoon ADD
	e_cost = 80
	projectile_type = /obj/item/projectile/bullet/vox_spike/heavy

/obj/item/projectile/bullet/vox_spike // Bluemoon ADD
	name = "crystal spike"
	icon_state = "magspear"
	damage = 7
	armour_penetration = 20
	var/bleed_loss = 5

/obj/item/projectile/bullet/vox_spike/on_hit(atom/target, blocked = 0, pierce_hit) // Bluemoon ADD
	if(blocked < 100 && ishuman(target))
		var/mob/living/carbon/human/human_target = target
		human_target.bleed(bleed_loss)
	return ..()

/obj/item/projectile/bullet/vox_spike/long // Bluemoon ADD
	damage = 5
	armour_penetration = 60
	bleed_loss = 3

/obj/item/projectile/bullet/vox_spike/heavy // Bluemoon ADD
	damage = 15
	stamina = 30
	bleed_loss = 10
	ricochets_max = 3
	ricochet_chance = 50

/obj/item/gun/syringe/dart/vox // Bluemoon ADD
	name = "Vox dart gun"
	desc = "Рейдерский метатель, рассчитанный на дротики. Можно зарядить их по одному или из кассеты."
	icon = 'modular_bluemoon/icons/obj/guns/vox_weapons.dmi'
	icon_state = "dartgun"
	item_state = "dartgun"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/vox/guns_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/vox/guns_righthand.dmi'
	max_syringes = 5
	var/cartridge_overlay = "dartgun_cartridge_overlay"

/obj/item/gun/syringe/dart/vox/can_trigger_gun(mob/living/user) // Bluemoon ADD
	if(!isvox(user))
		to_chat(user, span_warning("Рукоять [src] рассчитана на когти вокса."))
		return FALSE
	return ..()

/obj/item/gun/syringe/dart/vox/update_overlays() // Bluemoon ADD
	. = ..()
	if(length(syringes))
		. += cartridge_overlay

/obj/item/gun/syringe/dart/vox/attackby(obj/item/A, mob/user, params, show_msg = TRUE) // Bluemoon ADD
	if(!istype(A, /obj/item/storage/box/vox_dart_cartridge))
		. = ..()
		update_appearance(UPDATE_OVERLAYS)
		return
	var/loaded = 0
	for(var/obj/item/reagent_containers/syringe/dart/dart in A.contents.Copy())
		if(length(syringes) >= max_syringes)
			break
		if(SEND_SIGNAL(A, COMSIG_TRY_STORAGE_TAKE, dart, src) && dart.loc == src)
			syringes += dart
			loaded++
	if(loaded)
		recharge_newshot()
		to_chat(user, span_notice("Заряжено дротиков: [loaded]."))
	else
		to_chat(user, span_warning("Пустая кассета или заполненный метатель."))
	A.update_appearance(UPDATE_ICON_STATE)
	update_appearance(UPDATE_OVERLAYS)
	return TRUE

/obj/item/gun/syringe/dart/vox/process_chamber() // Bluemoon ADD
	. = ..()
	update_appearance(UPDATE_OVERLAYS)

/obj/item/gun/syringe/dart/vox/attack_self(mob/living/user) // Bluemoon ADD
	. = ..()
	update_appearance(UPDATE_OVERLAYS)

/obj/item/gun/syringe/dart/vox/extended // Bluemoon ADD
	name = "Vox extended dart gun"
	icon_state = "dartgun_ext"
	cartridge_overlay = "dartgun_cartridge_overlay_ext"

/obj/item/gun/syringe/dart/vox/big // Bluemoon ADD
	name = "Vox capacious dart gun"
	icon_state = "dartgun_big"
	cartridge_overlay = "dartgun_cartridge_overlay_big"
	max_syringes = 10
	w_class = WEIGHT_CLASS_BULKY

/obj/item/storage/box/vox_dart_cartridge // Bluemoon ADD
	name = "Vox dart cartridge"
	desc = "Кассета на пять дротиков. При использовании на метателе переносит в него снаряжённые дротики."
	icon = 'modular_bluemoon/icons/obj/guns/vox_ammo.dmi'
	icon_state = "darts-0"

/obj/item/storage/box/vox_dart_cartridge/ComponentInitialize() // Bluemoon ADD
	. = ..()
	var/datum/component/storage/storage = GetComponent(/datum/component/storage)
	storage.max_items = 5
	storage.can_hold = typecacheof(/obj/item/reagent_containers/syringe/dart)

/obj/item/storage/box/vox_dart_cartridge/PopulateContents() // Bluemoon ADD
	for(var/index in 1 to 5)
		new /obj/item/reagent_containers/syringe/dart(src)

/obj/item/storage/box/vox_dart_cartridge/Entered(atom/movable/arrived, atom/old_loc) // Bluemoon ADD
	. = ..()
	update_appearance(UPDATE_ICON_STATE)

/obj/item/storage/box/vox_dart_cartridge/Exited(atom/movable/gone, direction) // Bluemoon ADD
	. = ..()
	update_appearance(UPDATE_ICON_STATE)

/obj/item/storage/box/vox_dart_cartridge/update_icon_state() // Bluemoon ADD
	icon_state = "darts-[min(5, length(contents))]"
