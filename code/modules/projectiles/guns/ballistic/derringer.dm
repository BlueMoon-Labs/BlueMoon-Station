/obj/item/gun/ballistic/derringer
	name = "\improper .38 Derringer"
	desc = "Легко скрываемый дерринджер. Использует патроны .38"
	icon = 'icons/obj/guns/projectile.dmi'
	icon_state = "derringer"
	flags_1 = CONDUCT_1
	mag_type = /obj/item/ammo_box/magazine/internal/derringer
	fire_delay = 5
	obj_flags = UNIQUE_RENAME
	fire_sound = 'sound/weapons/revolvershot2.ogg'
	casing_ejector = FALSE
	w_class = WEIGHT_CLASS_TINY

/obj/item/gun/ballistic/derringer/get_ammo(countchambered = FALSE, countempties = TRUE)
	var/boolets = 0 //legacy var name maturity
	if (chambered && countchambered)
		boolets++
	if (magazine)
		boolets += magazine.ammo_count(countempties)
	return boolets

/obj/item/gun/ballistic/derringer/process_chamber(mob/living/user, empty_chamber = TRUE)
	return // переломный механизм: гильза остаётся в стволе до раскрытия

/obj/item/gun/ballistic/derringer/attackby(obj/item/A, mob/user, params)
	. = ..()
	if(.)
		return
	if(chambered && !chambered.BB && magazine.ammo_count() < magazine.max_ammo)
		to_chat(user, "<span class='warning'>Нужно раскрыть [src] и извлечь стреляную гильзу!</span>")
		return
	var/num_loaded = magazine.attackby(A, user, params, 1)
	if(num_loaded)
		to_chat(user, "<span class='notice'>You load [num_loaded] bullet\s into \the [src].</span>")
		playsound(user, 'sound/weapons/bulletinsert.ogg', 60, 1)
		A.update_icon()
		update_icon()
		chamber_round(0)


/obj/item/gun/ballistic/derringer/attack_self(mob/living/user)
	var/num_unloaded = 0
	if(chambered)
		chambered.forceMove(drop_location())
		chambered.update_icon()
		num_unloaded++
		chambered = null
	while (get_ammo() > 0)
		var/obj/item/ammo_casing/CB
		CB = magazine.get_round(0)
		CB.forceMove(drop_location())
		CB.update_icon()
		num_unloaded++
	if (num_unloaded)
		var/unload_msg = "[num_unloaded] гильз"
		if(num_unloaded % 10 == 1 && num_unloaded % 100 != 11)
			unload_msg = "[num_unloaded] гильзу"
		else if(num_unloaded % 10 >= 2 && num_unloaded % 10 <= 4 && (num_unloaded % 100 < 12 || num_unloaded % 100 > 14))
			unload_msg = "[num_unloaded] гильзы"
		to_chat(user, "<span class='notice'>Вы раскрываете \the [src] и извлекаете [unload_msg].</span>")
	else
		to_chat(user, "<span class='warning'>[src] пуст!</span>")
	update_icon()

/obj/item/gun/ballistic/derringer/examine(mob/user)
	. = ..()
	var/live_ammo = get_ammo(FALSE, FALSE)
	. += "[live_ammo ? live_ammo : "None"] of those are live rounds."

/obj/item/gun/ballistic/derringer/traitor
	name = "\improper .357 Syndicate Derringer"
	desc = "Дерринджер, который было бы легко скрыть, если бы не ярко-красная и чёрная расцветка. Использует патроны .357."
	icon_state = "derringer_syndie"
	mag_type = /obj/item/ammo_box/magazine/internal/derringer/a357

/obj/item/gun/ballistic/derringer/gold
	name = "\improper Golden Derringer"
	desc = "Золотой блеск в качестве скрытного оружия несколько нелогичен, но выглядит круто. Использует патроны .357."
	icon_state = "derringer_gold"
	mag_type = /obj/item/ammo_box/magazine/internal/derringer/a357
	fire_sound = 'sound/weapons/resonator_blast.ogg'

/obj/item/gun/ballistic/derringer/nukeop
	name = "\improper Gunslinger's Derringer"
	desc = "Рукоятка из сандалового дерева, ухоженные серо-голубые стальные стволы и грохот, подобный грому. Использует чрезвычайно редкие 45-70 Govt. боеприпасы"
	icon_state = "derringer"
	mag_type = /obj/item/ammo_box/magazine/internal/derringer/g4570
	fire_sound = 'sound/weapons/gunshotshotgunshot.ogg'
