/obj/item/grenade/syndieminibomb
	desc = "Взрывчатка производства Синдиката, предназначенная сеять разрушение и хаос."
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
	desc = "Компактная осколочная граната для уничтожения ближайших живых существ и попутного нанесения ущерба. Выдерните чеку и бросьте подальше от себя."
	icon_state = "concussion"
	ex_heavy = 2
	ex_light = 3
	ex_flame = 3

/obj/item/grenade/frag
	name = "frag grenade"
	desc = "Противопехотная осколочная граната. Отлично уничтожает небронированные цели, разрывая их металлическими осколками."
	icon_state = "frag"
	shrapnel_type = /obj/item/projectile/bullet/shrapnel
	shrapnel_radius = 4
	ex_heavy = 1
	ex_light = 3
	ex_flame = 4

/obj/item/grenade/frag/mega
	name = "FRAG grenade"
	desc = "Осколочная граната против всего на свете. Отлично уничтожает всё без разбора, разрывая металлическими осколками."
	shrapnel_type = /obj/item/projectile/bullet/shrapnel/mega
	shrapnel_radius = 12

/obj/item/grenade/frag/prime(mob/living/lanced_by)
	. = ..()
	update_mob()
	qdel(src)

/obj/item/grenade/gluon
	desc = "Усовершенствованная граната, выпускающая опасный поток глюонов, облучающий всех поблизости. Потоки глюонов также вызывают у жертв изнеможение и дрожь. Из-за сильного холода полы вокруг, вероятно, тоже станут мокрыми."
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
