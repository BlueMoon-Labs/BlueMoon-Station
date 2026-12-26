
/*
 Mecha Pilots!
 by Remie Richards

 Mecha pilot mobs are able to pilot Mecha to a rudimentary level
 This allows for certain mobs to be more of a threat (Because they're in a MECH)

 Mecha Pilots can either spawn with one, or steal one!

 (Inherits from syndicate just to avoid copy-paste)

 Featuring:
 * Mecha piloting skills
 * Uses Mecha equipment
 * Uses Mecha special abilities in specific situations
 * Pure Evil Incarnate

*/

/mob/living/simple_animal/hostile/syndicate/mecha_pilot
	name = "Syndicate Mecha Pilot"
	desc = "Смерть НаноТрейзен. Этот вариант поставляется со вкусом MECHA DEATH."
	wanted_objects = list()
	search_objects = 0
	mob_biotypes = MOB_ORGANIC|MOB_HUMANOID
	faction = list(ROLE_SYNDICATE)

	var/spawn_mecha_type = /obj/vehicle/sealed/mecha/combat/marauder/mauler/loaded
	var/obj/vehicle/sealed/mecha/mecha //Ref to pilot's mecha instance
	var/obj/vehicle/sealed/mecha/movement_hooked_mecha
	var/required_mecha_charge = 7500 //If the pilot doesn't have a mecha, what charge does a potential Grand Theft Mecha need? (Defaults to half a battery)
	var/mecha_charge_evacuate = 50 //Amount of charge at which the pilot tries to abandon the mecha

	//Vars that control when the pilot uses their mecha's abilities (if the mecha has that ability)
	var/threat_use_mecha_smoke = 5 //5 mobs is enough to engage crowd control
	var/defense_mode_chance = 35 //Chance to engage Defense mode when damaged
	var/smoke_chance = 20 //Chance to deploy smoke for crowd control
	var/retreat_chance = 40 //Chance to run away

	//Задержка залезания в новый мех после вылезания из разбитого
	var/mecha_entry_delay = 6 SECONDS
	var/next_mecha_entry_time = 0 //Раньше этого времени пилот не может сесть в новый мех
	var/obj/vehicle/sealed/mecha/pending_entry_mecha //Мех, в который пилот прямо сейчас залезает

/mob/living/simple_animal/hostile/syndicate/mecha_pilot/no_mech
	spawn_mecha_type = null
	search_objects = 2

/mob/living/simple_animal/hostile/syndicate/mecha_pilot/no_mech/Initialize(mapload)
	. = ..()
	wanted_objects = typecacheof(/obj/vehicle/sealed/mecha/combat, TRUE)

/mob/living/simple_animal/hostile/syndicate/mecha_pilot/nanotrasen //nanotrasen are syndies! no it's just a weird path.
	name = "\improper Nanotrasen Mecha Pilot"
	desc = "Смерть Синдикату. Этот вариант поставляется со вкусом MECHA DEATH."
	icon_living = "nanotrasen"
	icon_state = "nanotrasen"
	faction = list(ROLE_DEATHSQUAD)
	spawn_mecha_type = /obj/vehicle/sealed/mecha/combat/marauder/loaded

/mob/living/simple_animal/hostile/syndicate/mecha_pilot/inteq
	name = "\improper InteQ Mecha Pilot"
	icon_state = "syndicate"
	icon_living = "syndicate"
	faction = list(ROLE_INTEQ)
	spawn_mecha_type = /obj/vehicle/sealed/mecha/combat/marauder/mauler/loaded/ares
	loot = list(/obj/effect/mob_spawn/human/corpse/inteq_dead)

/mob/living/simple_animal/hostile/syndicate/mecha_pilot/inteq/light
	spawn_mecha_type = /obj/vehicle/sealed/mecha/combat/gygax/dark/loaded/hermes

/mob/living/simple_animal/hostile/syndicate/mecha_pilot/no_mech/nanotrasen
	name = "\improper Nanotrasen Mecha Pilot"
	desc = "Смерть Синдикату. Этот вариант поставляется со вкусом MECHA DEATH."
	icon_living = "nanotrasen"
	icon_state = "nanotrasen"
	faction = list("nanotrasen")


/mob/living/simple_animal/hostile/syndicate/mecha_pilot/Initialize(mapload)
	. = ..()
	if(spawn_mecha_type)
		var/obj/vehicle/sealed/mecha/M = new spawn_mecha_type (get_turf(src))
		if(istype(M))
			INVOKE_ASYNC(src, PROC_REF(enter_mecha), M)


/mob/living/simple_animal/hostile/syndicate/mecha_pilot/proc/enter_mecha(obj/vehicle/sealed/mecha/M)
	if(!M)
		return FALSE
	if(ai_controller)
		LoseTarget() //зеркало контроллера тоже должно забыть меху-цель
	else
		target = null //Target was our mecha, so null it out
	M.aimob_enter_mech(src)
	if(!mecha)
		return FALSE
	targets_from = M
	allow_movement_on_non_turfs = TRUE //duh
	set_mecha_movement_hook(M)
	var/do_ranged = 0
	for(var/equip in mecha.equipment)
		var/obj/item/mecha_parts/mecha_equipment/ME = equip
		if(ME.range & MECHA_RANGED)
			do_ranged = 1
			break
	if(do_ranged)
		minimum_distance = 5
		ranged = 1
	else
		minimum_distance = 1
		ranged = 0
	wanted_objects = list()
	search_objects = 0
	if(LAZYACCESSASSOC(mecha.occupant_actions, src, /datum/action/vehicle/sealed/mecha/mech_defense_mode) && !mecha.defense_mode)
		var/datum/action/vehicle/sealed/mecha/mech_defense_mode/action = mecha.occupant_actions[src][/datum/action/vehicle/sealed/mecha/mech_defense_mode]
		action.Trigger(silent = TRUE)
	if(ai_controller)
		ai_controller.update_grid()
		ai_controller.reset_ai_status()

///Попытка угнать мех. Сразу после эвакуации пилот не запрыгивает в новый мех
///мгновенно: он "забирается" с видимой задержкой и лишь затем садится за
///управление. Возврат TRUE - попытка обработана (идёт задержка или посадка).
/mob/living/simple_animal/hostile/syndicate/mecha_pilot/proc/try_enter_mecha(obj/vehicle/sealed/mecha/M)
	if(!M || mecha)
		return FALSE
	if(!is_valid_mecha(M))
		return FALSE
	if(world.time < next_mecha_entry_time)
		if(!pending_entry_mecha)
			pending_entry_mecha = M
			visible_message(span_warning("[src] начинает забираться в [M]!"))
			addtimer(CALLBACK(src, PROC_REF(complete_mecha_entry), M), max(next_mecha_entry_time - world.time, 1))
		return TRUE
	complete_mecha_entry(M)
	return TRUE

///Финал залезания: без меха, рядом и мех всё ещё валиден - садимся.
/mob/living/simple_animal/hostile/syndicate/mecha_pilot/proc/complete_mecha_entry(obj/vehicle/sealed/mecha/M)
	pending_entry_mecha = null
	if(!M || QDELETED(M))
		return
	if(mecha)
		return
	if(!Adjacent(M) || !is_valid_mecha(M))
		return
	if(stat != CONSCIOUS)
		return
	if(!enter_mecha(M))
		return
	visible_message(span_notice("[src] забирается внутрь [M]."))

/mob/living/simple_animal/hostile/syndicate/mecha_pilot/proc/set_mecha_movement_hook(obj/vehicle/sealed/mecha/M)
	if(movement_hooked_mecha && !QDELETED(movement_hooked_mecha))
		UnregisterSignal(movement_hooked_mecha, COMSIG_MOVABLE_MOVED)
		movement_hooked_mecha = null
	if(M && !QDELETED(M))
		RegisterSignal(M, COMSIG_MOVABLE_MOVED, PROC_REF(on_mounted_mecha_moved))
		movement_hooked_mecha = M

/mob/living/simple_animal/hostile/syndicate/mecha_pilot/proc/on_mounted_mecha_moved(datum/source)
	SIGNAL_HANDLER
	ai_controller?.update_grid()

/mob/living/simple_animal/hostile/syndicate/mecha_pilot/proc/inside_piloted_mecha()
	return mecha && loc == mecha

/// Sealed mech cabin: ignore outside vacuum/heat. use_internal_tank breaks simple_animal
/// atmos checks because cabin_air volume is tiny vs turf (min_oxy compares raw moles).
/mob/living/simple_animal/hostile/syndicate/mecha_pilot/environment_is_safe(datum/gas_mixture/environment, check_temp = FALSE)
	if(inside_piloted_mecha())
		return TRUE
	return ..()

/mob/living/simple_animal/hostile/syndicate/mecha_pilot/handle_environment(datum/gas_mixture/environment)
	if(inside_piloted_mecha())
		return
	return ..()

/mob/living/simple_animal/hostile/syndicate/mecha_pilot/proc/exit_mecha(obj/vehicle/sealed/mecha/M)
	if(!M)
		return FALSE

	mecha.aimob_exit_mech(src)
	next_mecha_entry_time = world.time + mecha_entry_delay //не запрыгивает в новый мех мгновенно
	set_mecha_movement_hook(null)
	allow_movement_on_non_turfs = FALSE
	targets_from = src

	//Find a new mecha
	wanted_objects = typecacheof(/obj/vehicle/sealed/mecha/combat, TRUE)
	var/search_aggressiveness = 2
	for(var/obj/vehicle/sealed/mecha/combat/C in range(vision_range,src))
		if(is_valid_mecha(C))
			if(ai_controller)
				GiveTarget(C) //зеркалирование меха-цели в блэкборд контроллера
			else
				target = C
			search_aggressiveness = 3 //We can see a mech? RUN FOR IT, IGNORE MOBS!
			break
	search_objects = search_aggressiveness
	ranged = 0
	minimum_distance = 1

	walk(M,0)//end any lingering movement loops, to prevent the haunted mecha bug

//Checks if a mecha is valid for theft
/mob/living/simple_animal/hostile/syndicate/mecha_pilot/proc/is_valid_mecha(obj/vehicle/sealed/mecha/M)
	if(!M)
		return FALSE
	if(LAZYLEN(M.occupants))
		return FALSE
	if(!M.has_charge(required_mecha_charge))
		return FALSE
	if(M.obj_integrity < M.max_integrity*0.5)
		return FALSE
	return TRUE


/mob/living/simple_animal/hostile/syndicate/mecha_pilot/proc/mecha_face_target(atom/A)
	if(mecha)
		var/dirto = get_dir(mecha,A)
		if(mecha.dir != dirto) //checking, because otherwise the mecha makes too many turn noises
			mecha.vehicle_move(dirto, TRUE)



/mob/living/simple_animal/hostile/syndicate/mecha_pilot/proc/mecha_reload()
	if(mecha)
		for(var/equip in mecha.equipment)
			var/obj/item/mecha_parts/mecha_equipment/ME = equip
			if(ME.needs_rearm())
				ME.rearm()


/mob/living/simple_animal/hostile/syndicate/mecha_pilot/proc/get_mecha_equip_by_flag(flag = MECHA_RANGED)
	. = list()
	if(mecha)
		for(var/equip in mecha.equipment)
			var/obj/item/mecha_parts/mecha_equipment/ME = equip
			if((ME.range & flag) && ME.action_checks(ME)) //this looks weird, but action_checks() just needs any atom, so I spoofed it here
				. += ME



//Pick a ranged weapon/tool
//Fire it
/mob/living/simple_animal/hostile/syndicate/mecha_pilot/OpenFire(atom/A)
	if(mecha)
		mecha_reload()
		mecha_face_target(A)
		var/list/possible_weapons = get_mecha_equip_by_flag(MECHA_RANGED)
		if(possible_weapons.len)
			var/obj/item/mecha_parts/mecha_equipment/ME = pick(possible_weapons) //so we don't favor mecha.equipment[1] forever
			if(ME.action(src,A))
				return

	else
		..()


/mob/living/simple_animal/hostile/syndicate/mecha_pilot/AttackingTarget()
	if(mecha)
		var/list/possible_weapons = get_mecha_equip_by_flag(MECHA_MELEE)
		if(possible_weapons.len)
			var/obj/item/mecha_parts/mecha_equipment/ME = pick(possible_weapons)
			mecha_face_target(target)
			if(ME.action(src,target))
				return

		if(!TIMER_COOLDOWN_CHECK(mecha, COOLDOWN_MECHA_MELEE_ATTACK))
			mecha_face_target(target)
			target.mech_melee_attack(mecha, src)
	else
		if(ismecha(target))
			var/obj/vehicle/sealed/mecha/M = target
			if(try_enter_mecha(M))
				return
			if(!CanAttack(M))
				target = null
				return

		return target.attack_animal(src)


///Пеший скан на угон: свободный валидный мех перебивает мобов. Общий для
///контроллера (поведение mecha_pilot_seek_mecha) и легаси-пути; сам по
///себе от легаси-планировщика не зависит. Возвращает найденный мех.
/mob/living/simple_animal/hostile/syndicate/mecha_pilot/proc/ai_seek_stolen_mecha()
	if(mecha)
		return null
	for(var/obj/vehicle/sealed/mecha/combat/mecha_in_range in range(src,vision_range))
		if(!is_valid_mecha(mecha_in_range))
			continue
		minimum_distance = 1
		ranged = 0
		if(ai_controller)
			GiveTarget(mecha_in_range) //зеркалирование в блэкборд контроллера
		else
			target = mecha_in_range //Let's nab it!
		return mecha_in_range
	return null

///Фазовая логика пилотирования одним NPC-тиком: дым при толпе, щит или
///отступление при тяжёлом уроне, эвакуация при разряде/крите. Общая для
///контроллера (поведение mecha_pilot_operate) и легаси-пути; сама по себе
///от легаси-планировщика не зависит. TRUE - пилот остался в мехе.
/mob/living/simple_animal/hostile/syndicate/mecha_pilot/proc/ai_operate_mecha_phase()
	if(!mecha)
		return FALSE
	var/list/L = PossibleThreats()
	var/threat_count = L.len

	//Low Charge - Eject
	if(!mecha.has_charge(mecha_charge_evacuate))
		exit_mecha(mecha)
		return FALSE

		//Too Much Damage - Eject
	if(mecha.obj_integrity < mecha.max_integrity*0.1)
		exit_mecha(mecha)
		return FALSE

	//Smoke if there's too many targets	- Smoke Power
	if(threat_count >= threat_use_mecha_smoke && prob(smoke_chance))
		if(LAZYACCESSASSOC(mecha.occupant_actions, src, /datum/action/vehicle/sealed/mecha/mech_smoke) && !mecha.smoke_charges)
			var/datum/action/action = mecha.occupant_actions[src][/datum/action/vehicle/sealed/mecha/mech_smoke]
			action.Trigger()

	//Heavy damage - Defense Power or Retreat
	if(mecha.obj_integrity < mecha.max_integrity*0.25)
		if(prob(defense_mode_chance))
			if(LAZYACCESSASSOC(mecha.occupant_actions, src, /datum/action/vehicle/sealed/mecha/mech_defense_mode) && !mecha.defense_mode)
				//типизированный локал: через базовый /datum/action именованный аргумент не проверяется на компиляции
				var/datum/action/vehicle/sealed/mecha/mech_defense_mode/action = mecha.occupant_actions[src][/datum/action/vehicle/sealed/mecha/mech_defense_mode]
				action.Trigger(silent = TRUE)
				addtimer(CALLBACK(action, TYPE_PROC_REF(/datum/action/vehicle/sealed/mecha/mech_defense_mode, Trigger), NONE, FALSE), 10 SECONDS) //10 seconds of defense, then toggle off

		else if(prob(retreat_chance))
			//Speed boost if possible
			if(LAZYACCESSASSOC(mecha.occupant_actions, src, /datum/action/vehicle/sealed/mecha/mech_overload_mode) && !mecha.leg_overload_mode)
				var/datum/action/vehicle/sealed/mecha/mech_overload_mode/action = mecha.occupant_actions[src][/datum/action/vehicle/sealed/mecha/mech_overload_mode]
				action.Trigger(forced_state = TRUE)
				addtimer(CALLBACK(action, TYPE_PROC_REF(/datum/action/vehicle/sealed/mecha/mech_overload_mode, Trigger), NONE, FALSE), 10 SECONDS) //10 seconds of speeeeed, then toggle off

			retreat_distance = 50
			addtimer(VARSET_CALLBACK(src, retreat_distance, 0), 10 SECONDS)
	return TRUE

/mob/living/simple_animal/hostile/syndicate/mecha_pilot/death(gibbed)
	set_mecha_movement_hook(null)
	if(mecha)
		mecha.aimob_exit_mech(src)
	..()

/mob/living/simple_animal/hostile/syndicate/mecha_pilot/gib()
	set_mecha_movement_hook(null)
	if(mecha)
		mecha.aimob_exit_mech(src)
	..()


//Yes they actually try and pull this shit
//~simple animals~
/mob/living/simple_animal/hostile/syndicate/mecha_pilot/CanAttack(atom/the_target)
	if(ismecha(the_target))
		var/obj/vehicle/sealed/mecha/M = the_target
		if(mecha)
			if(M == mecha)	//Dont kill yourself
				return FALSE
		else //we're not in a mecha, so we check if we can steal it instead.
			if(is_valid_mecha(M))
				return TRUE
			for(var/occupant in M.occupants)
				if(CanAttack(occupant))
					return TRUE
			return FALSE
	//В мехе search_objects не должен глушить атаку по живым (режим угона только пешком)
	if(mecha && isliving(the_target) && search_objects >= 2)
		var/prior_search = search_objects
		search_objects = 0
		. = ..()
		search_objects = prior_search
		return .

	. = ..()


/mob/living/simple_animal/hostile/syndicate/mecha_pilot/EscapeConfinement()
	if(mecha && loc == mecha)
		return FALSE
	..()


/mob/living/simple_animal/hostile/syndicate/mecha_pilot/Move(NewLoc,Dir=0,step_x=0,step_y=0)
	if(mecha && loc == mecha)
		return mecha.relaymove(src, Dir)
	return ..()

