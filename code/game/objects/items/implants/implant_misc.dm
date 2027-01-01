/obj/item/implant/superheavy
	name = "superheavy actuator implant"
	desc = "Миниатюрный привод меха для сверхтяжёлого тела."
	var/next_use = 0

/obj/item/implant/superheavy/can_be_implanted_in(mob/living/target)
	if(!..() || !ishuman(target) || target.mob_weight != MOB_WEIGHT_HEAVY_SUPER)
		return FALSE
	return TRUE

/obj/item/implant/superheavy/implant(mob/living/target, mob/user, silent = FALSE, force = FALSE)
	if(!force && (istype(src, /obj/item/implant/superheavy/dash) || istype(src, /obj/item/implant/superheavy/leap)))
		for(var/obj/item/implant/superheavy/module in target.implants)
			if(istype(module, /obj/item/implant/superheavy/dash) || istype(module, /obj/item/implant/superheavy/leap))
				return FALSE
	return ..()

/obj/item/implant/superheavy/activate()
	if(QDELETED(imp_in) || !ishuman(imp_in) || imp_in.mob_weight != MOB_WEIGHT_HEAVY_SUPER)
		return FALSE
	if(imp_in.incapacitated() || imp_in.buckled || imp_in.throwing || !isturf(imp_in.loc))
		return FALSE
	if(world.time < next_use)
		to_chat(imp_in, span_warning("Привод ещё перезаряжается."))
		return FALSE
	. = ..()
	return TRUE

/obj/item/implant/superheavy/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	next_use = max(next_use, world.time + SUPERHEAVY_MODULE_COOLDOWN)

/obj/effect/temp_visual/ratvar/warp_marker/superheavy_leap
	duration = SUPERHEAVY_LEAP_CHARGE + 1 SECONDS

/obj/effect/temp_visual/ratvar/warp_marker/superheavy_leap/Initialize(mapload, mob/living/servant)
	. = ..()
	if(!QDELETED(src))
		animate(src, alpha = 255, time = 1 SECONDS)

/obj/item/implant/superheavy/dash
	name = "superheavy dash implant"
	desc = "Привод короткого рывка: до трёх клеток вперёд раз в 30 секунд. Не проходит сквозь стены и не позволяет топтать во время рывка."
	icon_state = "superheavy_dash"

/obj/item/implant/superheavy/dash/activate()
	if(!..())
		return FALSE
	if(imp_in.pulling || imp_in.pulledby || !CHECK_MOBILITY(imp_in, MOBILITY_MOVE) || !imp_in.has_gravity())
		return FALSE
	var/turf/destination = get_ranged_target_turf(imp_in, imp_in.dir, SUPERHEAVY_DASH_RANGE)
	// Без thrower: импульс обычного движения не удлиняет рывок.
	if(!imp_in.safe_throw_at(destination, SUPERHEAVY_DASH_RANGE, 1, spin = FALSE, gentle = TRUE))
		return FALSE
	next_use = world.time + SUPERHEAVY_MODULE_COOLDOWN
	to_chat(imp_in, span_notice("Привод бросает ваше тело вперёд!"))
	return TRUE

/obj/item/implant/superheavy/leap
	name = "superheavy leap implant"
	desc = "Привод прыжка для сверхтяжёлого тела. После двух секунд подготовки переносит до четырёх клеток вперёд; место посадки заметно заранее. Перезарядка — 45 секунд. Несовместим с приводом рывка."
	icon_state = "superheavy_leap"

/obj/item/implant/superheavy/leap/activate()
	if(!..())
		return FALSE
	if(imp_in.pulling || imp_in.pulledby || !CHECK_MOBILITY(imp_in, MOBILITY_MOVE) || !imp_in.has_gravity())
		return FALSE
	var/mob/living/carbon/human/user = imp_in
	var/turf/launch_turf = get_turf(user)
	var/turf/landing_turf = launch_turf
	for(var/step_number in 1 to SUPERHEAVY_LEAP_RANGE)
		var/turf/next_turf = get_step(landing_turf, user.dir)
		if(!next_turf || next_turf.density || !next_turf.Enter(user, landing_turf, TRUE))
			break
		landing_turf = next_turf
	if(landing_turf == launch_turf)
		return FALSE

	var/obj/effect/temp_visual/ratvar/warp_marker/superheavy_leap/landing_marker = new(landing_turf, user)
	landing_turf.visible_message(span_warning("[user] принимает низкую стойку; пол под [user] начинает дрожать!"))
	if(!do_after(user, SUPERHEAVY_LEAP_CHARGE, user))
		qdel(landing_marker)
		return FALSE
	if(QDELETED(src) || imp_in != user || !(src in user.implants) || user.incapacitated() || user.buckled || user.pulling || user.pulledby || !user.has_gravity() || get_turf(user) != launch_turf)
		qdel(landing_marker)
		return FALSE
	if(QDELETED(landing_turf) || !isturf(landing_turf) || landing_turf.density || !landing_turf.Enter(user, launch_turf, TRUE))
		qdel(landing_marker)
		return FALSE
	qdel(landing_marker)
	user.visible_message(span_danger("[user] с грохотом прыгает вперёд!"), span_notice("Вы с грохотом прыгаете вперёд!"))
	user.forceMove(landing_turf)
	user.Immobilize(1 SECONDS)
	user.DelayNextAction(1 SECONDS, flush = TRUE)
	next_use = world.time + SUPERHEAVY_LEAP_COOLDOWN
	return TRUE

/obj/item/implant/superheavy/defense
	name = "superheavy defense implant"
	desc = "Адаптированный усилитель брони меха: +10 к защите от рукопашных ударов, пуль и лазеров на 5 секунд. Перезарядка — 30 секунд. Работает только в сверхтяжёлом теле."
	icon_state = "superheavy_defense"
	var/active_until = 0

/obj/item/implant/superheavy/defense/activate()
	if(!..())
		return FALSE
	active_until = world.time + SUPERHEAVY_DEFENSE_DURATION
	next_use = world.time + SUPERHEAVY_MODULE_COOLDOWN
	to_chat(imp_in, span_notice("Усилитель защиты включён на пять секунд."))
	return TRUE

/obj/item/implant/superheavy/defense/removed(mob/living/source, silent = FALSE, special = 0)
	active_until = 0
	return ..()

/obj/item/implant/superheavy/defense/emp_act(severity)
	. = ..()
	if(!(. & EMP_PROTECT_SELF))
		active_until = 0

/obj/item/implanter/superheavy_dash
	name = "Implanter (superheavy dash)"
	imp_type = /obj/item/implant/superheavy/dash

/obj/item/implanter/superheavy_leap
	name = "Implanter (superheavy leap)"
	imp_type = /obj/item/implant/superheavy/leap

/obj/item/implanter/superheavy_defense
	name = "Implanter (superheavy defense)"
	imp_type = /obj/item/implant/superheavy/defense

/obj/item/implant/weapons_auth
	name = "firearms authentication implant"
	desc = "Lets you shoot your guns."
	icon_state = "auth"
	activated = 0

/obj/item/implant/weapons_auth/get_data()
	var/dat = {"<b>Implant Specifications:</b><BR>
				<b>Name:</b> Firearms Authentication Implant<BR>
				<b>Life:</b> 4 hours after death of host<BR>
				<b>Implant Details:</b> <BR>
				<b>Function:</b> Allows operation of implant-locked weaponry, preventing equipment from falling into enemy hands."}
	return dat


/obj/item/implant/adrenalin
	name = "adrenal implant"
	desc = "Removes all stuns."
	icon_state = "adrenal"
	uses = 3

/obj/item/implant/adrenalin/get_data()
	var/dat = {"<b>Implant Specifications:</b><BR>
				<b>Name:</b> Cybersun Industries Adrenaline Implant<BR>
				<b>Life:</b> Five days.<BR>
				<b>Important Notes:</b> <font color='red'>Illegal</font><BR>
				<HR>
				<b>Implant Details:</b> Subjects injected with implant can activate an injection of medical cocktails.<BR>
				<b>Function:</b> Removes stuns, increases speed, and has a mild healing effect.<BR>
				<b>Integrity:</b> Implant can only be used three times before reserves are depleted."}
	return dat

/obj/item/implant/adrenalin/activate()
	. = ..()
	uses--
	imp_in.do_adrenaline(150, TRUE, 0, 0, TRUE, list(/datum/reagent/medicine/inaprovaline = 10, /datum/reagent/medicine/synaptizine = 15, /datum/reagent/medicine/regen_jelly = 20, /datum/reagent/medicine/stimulants = 20), "<span class='boldnotice'>You feel a sudden surge of energy!</span>")
	to_chat(imp_in, "<span class='notice'>Вы чувствуете внезапный прилив энергии!</span>")
	if(!uses)
		qdel(src)

/obj/item/implant/warp
	name = "warp implant"
	desc = "Warps you to where you were 10 seconds before when activated."
	icon_state = "warp"
	uses = -1
	var/total_delay = 10 SECONDS
	var/cooldown = 30 SECONDS
	var/last_use = 0
	var/list/positions = list()
	var/next_prune = 0

/obj/item/implant/warp/Destroy()
	positions = null
	return ..()

/obj/item/implant/warp/implant(mob/living/target, mob/user, silent, force)
	. = ..()
	if(.)
		update_position()
		RegisterSignal(imp_in, COMSIG_MOVABLE_MOVED, PROC_REF(update_position))

/obj/item/implant/warp/removed(mob/living/source, silent, special)
	UnregisterSignal(source, COMSIG_MOVABLE_MOVED)
	. = ..()
	clear_positions()

/obj/item/implant/warp/proc/update_position(datum/source)
	if(!isatom(imp_in.loc))
		return
	positions[num2text(world.time)] = imp_in.loc
	if(!((++next_prune) % 10))
		prune()

/obj/item/implant/warp/proc/clear_positions()
	positions = list()

/obj/item/implant/warp/proc/get_tele_position()
	prune()
	if(!length(positions))
		return null
	return positions[positions[1]]

/obj/item/implant/warp/proc/do_teleport_effects()
	var/safety = 100
	var/list/done = list()
	var/time
	var/turf/target
	for(var/i in 1 to positions.len)
		if(!--safety)
			break
		time = positions[i]
		target = positions[time]
		if(done[target])
			continue
		done[target] = TRUE
		if(!istype(target))
			continue
		new /obj/effect/temp_visual/dir_setting/ninja(target)

/obj/item/implant/warp/activate()
	. = ..()
	if(last_use + cooldown > world.time)
		to_chat(imp_in, span_warning("[src] is still recharging!"))
		return
	var/destination = get_tele_position()
	if(!destination)
		return
	last_use = world.time
	do_teleport_effects()		//first.
	do_teleport(imp_in, destination, 0, TRUE, null, null, null, null, null, TELEPORT_CHANNEL_QUANTUM, TRUE)

/obj/item/implant/warp/proc/prune()
	var/minimum_time = world.time - total_delay
	var/remove = 0
	for(var/i in 1 to length(positions))
		if(text2num(positions[i]) < minimum_time)
			remove++
		else
			break
	if(remove)
		positions.Cut(1, remove + 1)

/obj/item/implanter/warp
	name = "Implanter (warp)"
	imp_type = /obj/item/implant/warp

/obj/item/implant/emp
	name = "emp implant"
	desc = "Triggers an EMP."
	icon_state = "emp"
	uses = 3

/obj/item/implant/emp/activate()
	. = ..()
	uses--
	empulse_using_range(imp_in, 7)
	if(!uses)
		qdel(src)


//Health Tracker Implant

/obj/item/implant/health
	name = "health implant"
	activated = 0
	var/healthstring = ""
	var/list/raw_data = list()

/obj/item/implant/health/proc/sensehealth(get_list = FALSE)
	if (!imp_in)
		return "ERROR"
	else
		if(isliving(imp_in))
			var/mob/living/L = imp_in
			healthstring = "<small>Oxygen Deprivation Damage => [round(L.getOxyLoss())]<br />Fire Damage => [round(L.getFireLoss())]<br />Toxin Damage => [round(L.getToxLoss())]<br />Brute Force Damage => [round(L.getBruteLoss())]</small>"
			raw_data = list() //Reset list
			raw_data["oxy"] = list("[round(L.getOxyLoss())]")		//Suffocation
			raw_data["burn"] = list("[round(L.getFireLoss())]")		//Burn
			raw_data["tox"] = list("[round(L.getToxLoss())]")		//Tox
			raw_data["brute"] = list("[round(L.getBruteLoss())]")	//Brute
		if(!healthstring)											//I have no idea who made it go this order but okay.
			healthstring = "ERROR"
		if(!length(raw_data))
			raw_data = list("ERROR")
		if(!get_list)
			return healthstring
		else
			return raw_data
