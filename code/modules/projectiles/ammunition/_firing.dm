/obj/item/ammo_casing/proc/fire_casing(atom/target, mob/living/user, params, distro, quiet, zone_override, spread, atom/fired_from)
	distro += variance
	var/turf/targloc = get_turf(target)
	var/turf/vertical_origin
	if(istype(fired_from, /obj/item/gun/ballistic) && istype(user) && targloc)
		var/turf/shooter_turf = get_turf(user)
		if(targloc.z != shooter_turf?.z)
			var/obj/item/gun/ballistic/weapon = fired_from
			vertical_origin = weapon.vertical_fire_origin(user, target)
			if(!vertical_origin)
				return FALSE
	ready_proj(target, user, quiet, zone_override, fired_from)
	if(pellets == 1)
		if(distro) //We have to spread a pixel-precision bullet. throw_proj was called before so angles should exist by now...
			if(randomspread)
				spread = round((rand() - 0.5) * distro)
			else //Smart spread
				spread = round(1 - 0.5) * distro
		if(!throw_proj(target, targloc, user, params, spread, vertical_origin))
			return FALSE
	else
		if(isnull(BB))
			return FALSE
		AddComponent(/datum/component/pellet_cloud, projectile_type, pellets)
		SEND_SIGNAL(src, COMSIG_PELLET_CLOUD_INIT, target, user, fired_from, randomspread, spread, zone_override, params, distro, vertical_origin)

	user.DelayNextAction(considered_action = TRUE, immediate = FALSE)
	user.newtonian_move(get_dir(target, user))
	update_icon()
	return TRUE

/obj/item/ammo_casing/proc/ready_proj(atom/target, mob/living/user, quiet, zone_override = "", fired_from)
	if (!BB)
		return
	BB.original = target
	BB.firer = user
	BB.fired_from = fired_from
	BB.apply_firing_intent(user.a_intent)
	if (zone_override)
		BB.def_zone = zone_override
	else
		BB.def_zone = user.zone_selected
	BB.suppressed = quiet

	if(isgun(fired_from))
		var/obj/item/gun/G = fired_from
		BB.damage *= G.projectile_damage_multiplier
		BB.simple_mob_damage_multiplier *= G.projectile_simple_mob_damage_multiplier
		if(HAS_TRAIT(user, TRAIT_INSANE_AIM))
			BB.ricochets_max = max(BB.ricochets_max, 10) //bouncy!
			BB.ricochet_chance = max(BB.ricochet_chance, 100) //it wont decay so we can leave it at 100 for always bouncing
			BB.ricochet_auto_aim_range = max(BB.ricochet_auto_aim_range, 5)
			BB.ricochet_auto_aim_angle = max(BB.ricochet_auto_aim_angle, 330) //it can turn full circle and shoot you in the face because our aim? is insane.
			BB.ricochet_decay_chance = 0
			BB.ricochet_decay_damage = max(BB.ricochet_decay_damage, 0.1)
			BB.ricochet_incidence_leeway = 0

	if(reagents && BB.reagents)
		reagents.trans_to(BB, reagents.total_volume) //For chemical darts/bullets
		qdel(reagents)

/obj/item/ammo_casing/proc/throw_proj(atom/target, turf/targloc, mob/living/user, params, spread, turf/vertical_origin)
	var/turf/curloc = get_turf(user)
	if (!istype(targloc) || !istype(curloc) || !BB)
		return FALSE

	var/firing_dir
	if(BB.firer)
		firing_dir = BB.firer.dir
	if(!BB.suppressed && firing_effect_type)
		new firing_effect_type(curloc, firing_dir)

	// Вспышка остаётся у стрелка, а на соседнем этаже траектория начинается на выходе из проёма.
	if(vertical_origin)
		curloc = vertical_origin
		BB.starting = vertical_origin
	BB.forceMove(curloc)

	var/atom/direct_target
	if(targloc == curloc)
		// На выходе из проёма пуля ещё не двигалась, поэтому обычная проверка попадания по мобам не сработает.
		direct_target = (vertical_origin && isturf(target)) ? (BB.select_target(curloc) || target) : target
	if(!direct_target)
		BB.preparePixelProjectile(target, user, params, spread, vertical_origin)
	BB.fire(null, direct_target)
	BB = null
	return TRUE

/obj/item/ammo_casing/proc/spread(turf/target, turf/current, distro)
	var/dx = abs(target.x - current.x)
	var/dy = abs(target.y - current.y)
	return locate(target.x + round(gaussian(0, distro) * (dy+2)/8, 1), target.y + round(gaussian(0, distro) * (dx+2)/8, 1), target.z)
