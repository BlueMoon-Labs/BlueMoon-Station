/obj/item/grenade/syndieminibomb
	desc = "Синдикат изготовил взрывчатку, используемую для сеяния разрушения и хаоса."
	name = "syndicate minibomb"
	icon = 'icons/obj/grenade.dmi'
	icon_state = "syndicate"
	item_state = "minibomb"
	ex_dev = 1
	ex_heavy = 2
	ex_light = 4
	ex_flame = 2


/obj/item/grenade/syndieminibomb/prime(mob/living/lanced_by)
	. = ..()
	update_mob()
	qdel(src)

/obj/item/grenade/syndieminibomb/concussion
	name = "HE Grenade"
	desc = "Компактная шрапнельная граната, предназначенная для уничтожения близлежащих организмов и нанесения при этом некоторого ущерба. Вытащите булавку и бросьте в противоположном направлении."
	icon_state = "concussion"
	ex_heavy = 2
	ex_light = 3
	ex_flame = 3

/obj/item/grenade/frag
	name = "frag grenade"
	desc = "Противопехотная осколочная граната, это оружие превосходно уничтожает мягкие цели, разрывая их металлической шрапнелью."
	icon_state = "frag"
	shrapnel_type = /obj/item/projectile/bullet/shrapnel
	shrapnel_radius = 4
	ex_heavy = 1
	ex_light = 3
	ex_flame = 4

/obj/item/grenade/frag/mega
	name = "FRAG grenade"
	desc = "Осколочная граната против всего, это оружие превосходно уничтожает все что угодно, измельчая их металлической шрапнелью."
	shrapnel_type = /obj/item/projectile/bullet/shrapnel/mega
	shrapnel_radius = 12

/obj/item/grenade/frag/prime(mob/living/lanced_by)
	. = ..()
	update_mob()
	qdel(src)

/obj/item/grenade/gluon
	desc = "Усовершенствованная граната, выпускающая вредный поток глюонов, вызывающий радиацию у находящихся рядом. Эти потоки глюонов также вызывают у жертв чувство изнеможения и дрожь. Этот чрезвычайный холод также, вероятно, намочит все близлежащие полы."
	name = "gluon frag grenade"
	icon = 'icons/obj/grenade.dmi'
	icon_state = "bluefrag"
	item_state = "flashbang"
	var/freeze_range = 4
	var/rad_damage = 350
	var/stamina_damage = 30

/obj/item/grenade/gluon/prime(mob/living/lanced_by)
	. = ..()
	update_mob()
	playsound(loc, 'sound/effects/empulse.ogg', 50, 1)
	radiation_pulse(src, rad_damage)
	for(var/turf/T in view(freeze_range,loc))
		if(isfloorturf(T))
			var/turf/open/floor/F = T
			F.MakeSlippery(TURF_WET_PERMAFROST, 6 MINUTES)
			for(var/mob/living/carbon/L in T)
				L.adjustStaminaLoss(stamina_damage)
				L.adjust_bodytemperature(-230)
	qdel(src)
