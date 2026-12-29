/mob/living/carbon/BiologicalLife(delta_time, times_fired)
	var/datum/species/current_species = dna?.species
	if(stat != DEAD && current_species && !(status_flags & GODMODE) && !has_vital_organs(require_functional = TRUE, life_tick = TRUE))
		death()
		if(QDELETED(src))
			return FALSE

	// Сведения об исполненных функциях живут только в этом вызове, в том числе при вложенном тике.
	var/processed = NONE
	if(stat != DEAD)
		var/handled = LIFE_FUNCTION_HANDLED(COMSIG_CARBON_BIOLOGY, delta_time, times_fired)
		if(!handled && !QDELETED(src) && stat != DEAD && dna?.species == current_species)
			if(LIFE_FUNCTION_HANDLED(COMSIG_CARBON_METABOLISM, delta_time, times_fired))
				processed |= ORGAN_TICK_METABOLIZED
			if(!QDELETED(src) && stat != DEAD && dna?.species == current_species && LIFE_FUNCTION_HANDLED(COMSIG_CARBON_DIGESTION, delta_time, times_fired))
				processed |= ORGAN_TICK_DIGESTED
		if(QDELETED(src))
			return FALSE
		if(handled || dna?.species != current_species)
			// Родитель не запускается. Оповещаем внешних слушателей ровно один раз.
			SEND_SIGNAL(src, COMSIG_LIVING_BIOLOGICAL_LIFE, delta_time, times_fired)
			return FALSE

	//Reagent processing needs to come before breathing, to prevent edge cases.
	// BLUEMOON OPTIMIZATION: stagger organ processing for clientless mobs (every other fire)
	if(client || ((times_fired + life_periodic_phase) % 2 == 0))
		handle_organs(client ? delta_time : delta_time * 2, times_fired, processed)
	if(QDELETED(src))
		return FALSE
	// Желудок и реагенты могут сменить вид до родительского оповещения о тике.
	if(dna?.species != current_species)
		SEND_SIGNAL(src, COMSIG_LIVING_BIOLOGICAL_LIFE, delta_time, times_fired)
		return FALSE
	. = ..()		// if . is false, we are dead.
	if(QDELETED(src))
		return FALSE
	if(stat == DEAD)
		stop_sound_channel(CHANNEL_HEARTBEAT)
		handle_death()
		rot()
		. = FALSE
	if(!. || dna?.species != current_species)
		return FALSE
	var/blood_handled = LIFE_FUNCTION_HANDLED(COMSIG_CARBON_BLOOD, delta_time, times_fired)
	if(QDELETED(src) || dna?.species != current_species)
		return FALSE
	if(!blood_handled)
		handle_blood(delta_time, times_fired)
	if(QDELETED(src) || dna?.species != current_species)
		return FALSE
	// handle_blood *could* kill us.
	// we should probably have a better system for if we need to check for death or something in the future hmw
	if(stat != DEAD)
		var/bprv = handle_bodyparts()
		if(bprv & BODYPART_LIFE_UPDATE_HEALTH)
			updatehealth()
	update_stamina()
	// Catch-all: update_stat() only refreshes mobility on a stat transition, so
	// anything that changes a mobility input without calling update_mobility
	// itself gets picked up here. Полный пересчёт (~70мкс: incapacitated,
	// restrained, шесть Is*-процов, счёт конечностей) идёт только когда подпись
	// входов изменилась - плюс принудительно раз в 4 тика на всякий случай.
	update_mobility_if_dirty(times_fired)
	doSprintBufferRegen()

	if(stat != DEAD)
		var/traumas_handled = LIFE_FUNCTION_HANDLED(COMSIG_CARBON_BRAIN_TRAUMAS, delta_time, times_fired)
		if(QDELETED(src) || dna?.species != current_species)
			return FALSE
		if(!traumas_handled)
			handle_brain_damage()
	if(QDELETED(src) || dna?.species != current_species)
		return FALSE

	if(stat != DEAD && !(processed & ORGAN_TICK_METABOLIZED))
		handle_liver(delta_time, times_fired)

	if(QDELETED(src) || stat == DEAD || dna?.species != current_species)
		return FALSE
	SEND_SIGNAL(src, COMSIG_CARBON_POST_METABOLISM, delta_time, times_fired)
	return !QDELETED(src) && stat != DEAD && dna?.species == current_species


/mob/living/carbon/PhysicalLife(seconds, times_fired)
	if(!(. = ..()))
		return
	if(damageoverlaytemp)
		damageoverlaytemp = 0
		update_damage_hud()
	if(!QDELETED(src))
		SEND_SIGNAL(src, COMSIG_CARBON_POST_PHYSICAL_LIFE, seconds, times_fired)

///COMSIG_CLEAR_MOOD_EVENT, но только если снимать есть что. Life снимает одни и те же
///мудлеты каждый тик, а пустой сигнал платит полную диспетчеризацию в clear_event().
/mob/living/carbon/proc/clear_mood_event_if_set(category)
	var/datum/component/mood/mood = GetComponent(/datum/component/mood)
	if(mood && (mood.mood_events[category] || mood.mood_event_timers[category]))
		SEND_SIGNAL(src, COMSIG_CLEAR_MOOD_EVENT, category)

//Procs called while dead
/mob/living/carbon/proc/handle_death()
	if(reagents) // BLUEMOON EDIT - sanity check
		for(var/datum/reagent/R in reagents.reagent_list)
			if(R.chemical_flags & REAGENT_DEAD_PROCESS && !is_reagent_processing_invalid(R, src))
				R.on_mob_dead(src)

///////////////
// BREATHING //
///////////////

//Start of a breath chain, calls breathe()
/mob/living/carbon/handle_breathing(times_fired)
	if(!isnull(dna?.species?.organ_layout) && !dna.species.resolve_organ_type(ORGAN_SLOT_LUNGS))
		return
	var/next_breath = 4
	var/obj/item/organ/lungs/L = getorganslot(ORGAN_SLOT_LUNGS)
	var/obj/item/organ/heart/H = getorganslot(ORGAN_SLOT_HEART)
	if(L)
		if(L.damage > L.high_threshold)
			next_breath--
	if(H)
		if(H.damage > H.high_threshold)
			next_breath--

	// Lever 2: a healthy clientless mob breathes half as often - its air is
	// stable and no client is there to notice, while real distress still forces a
	// breath via failed_last_breath. Failing organs (next_breath < 4) keep their
	// faster cadence.
	if(!client && next_breath >= 4)
		next_breath *= 2

	var/breath_phase = client ? times_fired : times_fired + life_periodic_phase
	if((breath_phase % next_breath) == 0 || failed_last_breath)
		breathe() //Breathe per 4 ticks if healthy, down to 2 if our lungs or heart are damaged, unless suffocating
		if(failed_last_breath)
			//SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "suffocation", /datum/mood_event/suffocation)

			// HYPER CHANGE
			if(!HAS_TRAIT(src, TRAIT_CHOKE_SLUT))
				SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "suffocation", /datum/mood_event/suffocation)
			// HYPER CHANGE END

		else
			clear_mood_event_if_set("suffocation")
	else
		if(istype(loc, /obj/))
			var/obj/location_as_object = loc
			location_as_object.handle_internal_lifeform(src,0)

//Second link in a breath chain, calls check_breath()
/mob/living/carbon/proc/breathe()
	var/obj/item/organ/lungs = getorganslot(ORGAN_SLOT_LUNGS)
	if(reagents?.has_reagent(/datum/reagent/toxin/lexorin))
		breathing_loop.stop()
		return
	if(istype(loc, /obj/machinery/atmospherics/components/unary/cryo_cell))
		breathing_loop.stop()
		return
	if(istype(loc, /obj/item/dogborg/sleeper))
		breathing_loop.stop()
		return
	if(ismob(loc))
		breathing_loop.stop()
		return
	if(isbelly(loc))
		breathing_loop.stop()
		return

	var/datum/gas_mixture/environment
	if(loc)
		environment = loc.return_air()

	var/datum/gas_mixture/breath
	var/is_on_internals = FALSE

	if(!getorganslot(ORGAN_SLOT_BREATHING_TUBE))
		if(health <= HEALTH_THRESHOLD_FULLCRIT || (pulledby && pulledby.grab_state >= GRAB_KILL) || HAS_TRAIT(src, TRAIT_MAGIC_CHOKE) || (lungs && lungs.organ_flags & ORGAN_FAILING))
			losebreath++  //You can't breath at all when in critical or when being choked, so you're going to miss a breath

		else if(health <= crit_threshold)
			losebreath += 0.25 //You're having trouble breathing in soft crit, so you'll miss a breath one in four times

	//Suffocate
	if(losebreath >= 1) //You've missed a breath, take oxy damage
		losebreath--
		if(prob(10))
			emote("gasp")
		if(istype(loc, /obj/))
			var/obj/loc_as_obj = loc
			loc_as_obj.handle_internal_lifeform(src,0)
	else
		//Breathe from internal
		breath = get_breath_from_internal(BREATH_VOLUME)

		if(isnull(breath)) //in case of 0 pressure internals

			if(isobj(loc)) //Breathe from loc as object
				var/obj/loc_as_obj = loc
				breath = loc_as_obj.handle_internal_lifeform(src, BREATH_VOLUME)

			else if(isturf(loc)) //Breathe from loc as turf
				//LIQUIDS ADD - underwater breathing
				var/turf/our_turf = loc
				if(our_turf.liquids && !HAS_TRAIT(src, TRAIT_NOBREATH) && ((body_position == LYING_DOWN && our_turf.liquids.liquid_state >= LIQUID_STATE_WAIST) || (body_position == STANDING_UP && our_turf.liquids.liquid_state >= LIQUID_STATE_FULLTILE)))
					//Officially trying to breathe underwater
					if(HAS_TRAIT(src, TRAIT_WATER_BREATHING))
						failed_last_breath = FALSE
						clear_alert("not_enough_oxy")
						breathing_loop.stop()
						return FALSE
					var/obj/item/clothing/mouth_cover = get_item_by_slot(ITEM_SLOT_MASK)
					if(mouth_cover && (mouth_cover.flags_cover & MASKCOVERSMOUTH))
						failed_last_breath = FALSE
						clear_alert("not_enough_oxy")
						breathing_loop.stop()
						return FALSE
					breath = null // uh oh where'd the air go
					check_breath(breath)
					if(oxyloss <= OXYGEN_DAMAGE_CHOKING_THRESHOLD && !(stat >= UNCONSCIOUS || stat >= SOFT_CRIT))
						to_chat(src, "<span class='userdanger'>You hold in your breath!</span>")
					else
						//Try and drink water
						var/datum/reagents/tempr = our_turf.liquids.take_reagents_flat(CHOKE_REAGENTS_INGEST_ON_BREATH_AMOUNT)
						tempr.trans_to(src, tempr.total_volume)
						qdel(tempr)
						visible_message("<span class='warning'>[src] chokes on [our_turf.liquids.reagents_to_text()]!</span>", \
									"<span class='userdanger'>You're choking on [our_turf.liquids.reagents_to_text()]!</span>")
					breathing_loop.stop()
					return FALSE

				var/breath_ratio = 0
				if(environment)
					breath_ratio = BREATH_VOLUME/environment.return_volume()

				breath = loc.remove_air_ratio(breath_ratio)
		else //Breathe from loc as obj again
			is_on_internals = TRUE
			if(istype(loc, /obj/))
				var/obj/loc_as_obj = loc
				loc_as_obj.handle_internal_lifeform(src,0)

	if(breath)
		breath.set_volume(BREATH_VOLUME)
	var/successful_breath = check_breath(breath)
	if(successful_breath && is_on_internals)
		// Дышим из баллона и вдох удался - включаем/поддерживаем звук дыхания.
		if(!HAS_TRAIT(src, TRAIT_DEAF))
			breathing_loop.start()
		else
			breathing_loop.stop()
	else
		breathing_loop.stop()

	// Always return breath to environment and qdel to prevent gas mixture leak - each breath creates a new mixture via remove_air_ratio
	if(breath)
		if(loc)
			loc.assume_air(breath)
		qdel(breath)
		air_update_turf()

/mob/living/carbon/proc/has_smoke_protection()
	if(HAS_TRAIT(src, TRAIT_NOBREATH))
		return TRUE
	return FALSE


//Third link in a breath chain, calls handle_breath_temperature()
/mob/living/carbon/proc/check_breath(datum/gas_mixture/breath)
	if((status_flags & GODMODE))
		return

	var/obj/item/organ/lungs = getorganslot(ORGAN_SLOT_LUNGS)
	if(!lungs)
		adjustOxyLoss(2)

	//CRIT
	if(!breath || (breath.total_moles() == 0) || !lungs)
		if(reagents?.has_reagent(/datum/reagent/medicine/epinephrine) && lungs)
			return
		adjustOxyLoss(1)

		failed_last_breath = 1
		throw_alert("not_enough_oxy", /atom/movable/screen/alert/not_enough_oxy)
		return FALSE

	var/safe_oxy_min = 16
	var/safe_oxy_max = 50
	var/safe_co2_max = 10
	var/safe_tox_max = 0.05
	var/SA_para_min = 1
	var/SA_sleep_min = 5
	var/oxygen_used = 0
	var/moles = breath.total_moles()
	var/breath_pressure = (moles*R_IDEAL_GAS_EQUATION*breath.return_temperature())/BREATH_VOLUME
	var/O2_partialpressure = ((breath.get_moles(GAS_O2)/moles)*breath_pressure) + (((breath.get_moles(GAS_PLUOXIUM)*8)/moles)*breath_pressure)
	var/Toxins_partialpressure = (breath.get_moles(GAS_PLASMA)/moles)*breath_pressure
	var/CO2_partialpressure = (breath.get_moles(GAS_CO2)/moles)*breath_pressure


	//OXYGEN
	if(O2_partialpressure > safe_oxy_max) // Too much Oxygen - blatant CO2 effect copy/pasta
		if(!o2overloadtime)
			o2overloadtime = world.time
		else if(world.time - o2overloadtime > 120)
			Dizzy(10)	// better than a minute of you're fucked KO, but certainly a wake up call. Honk.
			adjustOxyLoss(3)
			if(world.time - o2overloadtime > 300)
				adjustOxyLoss(8)
		if(prob(20))
			emote("cough")
		throw_alert("too_much_oxy", /atom/movable/screen/alert/too_much_oxy)
		SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "suffocation", /datum/mood_event/suffocation)

	if(O2_partialpressure < safe_oxy_min) //Not enough oxygen
		if(prob(20))
			emote("gasp")
		if(O2_partialpressure > 0)
			var/ratio = 1 - O2_partialpressure/safe_oxy_min
			adjustOxyLoss(min(5*ratio, 3))
			failed_last_breath = 1
			oxygen_used = breath.get_moles(GAS_O2)*ratio
		else
			adjustOxyLoss(3)
			failed_last_breath = 1
		throw_alert("not_enough_oxy", /atom/movable/screen/alert/not_enough_oxy)
		SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "suffocation", /datum/mood_event/suffocation)

	else //Enough oxygen
		failed_last_breath = 0
		o2overloadtime = 0 //reset our counter for this too
		if(health >= crit_threshold)
			adjustOxyLoss(-5)
		oxygen_used = breath.get_moles(GAS_O2)
		clear_alert("not_enough_oxy")
		clear_mood_event_if_set("suffocation")

	breath.adjust_moles(GAS_O2, -oxygen_used)
	breath.adjust_moles(GAS_CO2, oxygen_used)

	//CARBON DIOXIDE
	if(CO2_partialpressure > safe_co2_max)
		if(!co2overloadtime)
			co2overloadtime = world.time
		else if(world.time - co2overloadtime > 120)
			Unconscious(60)
			adjustOxyLoss(3)
			if(world.time - co2overloadtime > 300)
				adjustOxyLoss(8)
		if(prob(20))
			emote("cough")

	else
		co2overloadtime = 0

	//TOXINS/PLASMA
	if(Toxins_partialpressure > safe_tox_max)
		var/ratio = (breath.get_moles(GAS_PLASMA)/safe_tox_max) * 10
		adjustToxLoss(clamp(ratio, MIN_TOXIC_GAS_DAMAGE, MAX_TOXIC_GAS_DAMAGE))
		throw_alert("too_much_tox", /atom/movable/screen/alert/too_much_tox)
	else
		clear_alert("too_much_tox")

	//NITROUS OXIDE
	if(breath.get_moles(GAS_NITROUS))
		var/SA_partialpressure = (breath.get_moles(GAS_NITROUS)/breath.total_moles())*breath_pressure
		if(SA_partialpressure > SA_para_min)
			Unconscious(60)
			if(SA_partialpressure > SA_sleep_min)
				voluntary_sleep_until = 0 // Наркоз заменяет добровольный сон.
				Sleeping(max(AmountSleeping() + 60, 400)) // BLUEMOON EDIT, WAS H.Sleeping(max(H.AmountSleeping() + 40, 400)) - сервак лагает и под анестезией просыпаются
		else if(SA_partialpressure > 0.01)
			if(prob(20))
				emote(pick("giggle","laugh"))
			SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "chemical_euphoria", /datum/mood_event/chemical_euphoria)
	else
		clear_mood_event_if_set("chemical_euphoria")

	//BZ (Facepunch port of their Agent B)
	if(breath.get_moles(GAS_BZ))
		var/bz_partialpressure = (breath.get_moles(GAS_BZ)/breath.total_moles())*breath_pressure
		if(bz_partialpressure > 1)
			hallucination += 10
		else if(bz_partialpressure > 0.01)
			hallucination += 5

	//TRITIUM
	if(breath.get_moles(GAS_TRITIUM))
		var/tritium_partialpressure = (breath.get_moles(GAS_TRITIUM)/breath.total_moles())*breath_pressure
		radiation += tritium_partialpressure/10

	//NITRYL
	if(breath.get_moles(GAS_NITRYL))
		var/nitryl_partialpressure = (breath.get_moles(GAS_NITRYL)/breath.total_moles())*breath_pressure
		adjustFireLoss(nitryl_partialpressure/4)

	//MIASMA
	if(breath.get_moles(GAS_MIASMA))
		var/miasma_partialpressure = (breath.get_moles(GAS_MIASMA)/breath.total_moles())*breath_pressure
		if(miasma_partialpressure > MINIMUM_MOLES_DELTA_TO_MOVE)

			if(prob(0.05 * miasma_partialpressure))
				var/datum/disease/advance/miasma_disease = new /datum/disease/advance/random(TRUE, 2,3)
				miasma_disease.name = "Unknown"
				ForceContractDisease(miasma_disease, TRUE, TRUE)

			//Miasma side effects
			switch(miasma_partialpressure)
				if(1 to 5)
					// At lower pp, give out a little warning
					clear_mood_event_if_set("smell")
					if(prob(5))
						to_chat(src, "<span class='notice'>There is an unpleasant smell in the air.</span>")
				if(5 to 20)
					//At somewhat higher pp, warning becomes more obvious
					if(prob(15))
						to_chat(src, "<span class='warning'>You smell something horribly decayed inside this room.</span>")
						SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "smell", /datum/mood_event/disgust/bad_smell)
				if(15 to 30)
					//Small chance to vomit. By now, people have internals on anyway
					if(prob(5))
						to_chat(src, "<span class='warning'>The stench of rotting carcasses is unbearable!</span>")
						SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "smell", /datum/mood_event/disgust/nauseating_stench)
						vomit()
				if(30 to INFINITY)
					//Higher chance to vomit. Let the horror start
					if(prob(25))
						to_chat(src, "<span class='warning'>The stench of rotting carcasses is unbearable!</span>")
						SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "smell", /datum/mood_event/disgust/nauseating_stench)
						vomit()
				else
					clear_mood_event_if_set("smell")


	//Clear all moods if no miasma at all
	else
		clear_mood_event_if_set("smell")

	//BREATH TEMPERATURE
	handle_breath_temperature(breath)

	return TRUE

//Fourth and final link in a breath chain
/mob/living/carbon/proc/handle_breath_temperature(datum/gas_mixture/breath)
	return

/mob/living/carbon/proc/get_breath_from_internal(volume_needed)
	var/obj/item/clothing/check
	var/internals = FALSE

	if(!HAS_TRAIT(src, TRAIT_NO_INTERNALS))
		for(check in GET_INTERNAL_SLOTS(src))
			if((check.clothing_flags & ALLOWINTERNALS))
				internals = TRUE
	if(internal)
		if(internal.loc != src && !istype(internal.loc, /obj/structure/table/optable)) // BLUEMOON ADD - добавлено проверка на хирургический стол, чтобы можно было пользоваться баллоном из него
			internal = null
		else if (!internals && !getorganslot(ORGAN_SLOT_BREATHING_TUBE))
			internal = null
		else
			. = internal.remove_air_volume(volume_needed)
			if(!.)
				return FALSE //to differentiate between no internals and active, but empty internals

// Make corpses rot, emitting miasma
/mob/living/carbon/proc/rot()
	// Properly stored corpses shouldn't create miasma
	if(istype(loc, /obj/structure/closet/crate/coffin)|| istype(loc, /obj/structure/closet/body_bag) || istype(loc, /obj/structure/bodycontainer))
		return

	// No decay if formaldehyde/preservahyde in corpse or when the corpse is charred
	if(reagents?.has_reagent(/datum/reagent/toxin/formaldehyde, 1) || HAS_TRAIT(src, TRAIT_HUSK) || reagents?.has_reagent(/datum/reagent/preservahyde, 1))
		return

	// Also no decay if corpse chilled or not organic/undead
	if((bodytemperature <= T0C-10) || !(mob_biotypes & (MOB_ORGANIC|MOB_UNDEAD)))
		return

	// Wait a bit before decaying
	if(world.time - timeofdeath < 600)
		return

	var/deceasedturf = get_turf(src)

	// Closed turfs don't have any air in them, so no gas building up
	if(!istype(deceasedturf,/turf/open))
		return

	var/turf/open/miasma_turf = deceasedturf

	var/datum/gas_mixture/stank = new

	stank.set_moles(GAS_MIASMA,0.25)

	stank.set_temperature(BODYTEMP_NORMAL)

	miasma_turf.assume_air(stank)
	qdel(stank)

	miasma_turf.air_update_turf()

/mob/living/carbon/proc/handle_blood(delta_time, times_fired)
	return

/mob/living/carbon/proc/handle_bodyparts(seconds, times_fired)
	for(var/I in bodyparts)
		var/obj/item/bodypart/BP = I
		if(BP.needs_processing)
			. |= BP.on_life(seconds, times_fired)

///Пересобирает кэш органов, которым нужен on_life. processes_on_life - свойство
///типа, а не состояния, поэтому кэш живёт до ближайшей смены состава органов.
/mob/living/carbon/proc/rebuild_life_processing_organs()
	var/list/processing = list()
	for(var/obj/item/organ/organ as anything in internal_organs)
		if(organ?.processes_on_life)
			processing += organ
	life_processing_organs = processing
	life_processing_organs_source_count = length(internal_organs)
	return processing

///Сбрасывает кэш процессящихся органов. Зовётся из Insert()/Remove() органа.
/mob/living/carbon/proc/invalidate_life_processing_organs()
	life_processing_organs = null

/mob/living/carbon/proc/handle_organs(seconds, times_fired, processed = NONE)
	if(stat != DEAD)
		var/datum/species/current_species = dna?.species
		//сверка длины ловит прямые правки internal_organs мимо Insert()/Remove()
		var/list/processing = life_processing_organs
		if(isnull(processing) || life_processing_organs_source_count != length(internal_organs))
			processing = rebuild_life_processing_organs()
		for(var/obj/item/organ/organ as anything in processing)
			if(organ?.owner == src)
				organ.on_life(seconds, times_fired, processed)
				if(QDELETED(src) || stat == DEAD || dna?.species != current_species)
					return
	else if(!QDELETED(src))
		if(reagents?.has_reagent(/datum/reagent/toxin/formaldehyde, 1) || reagents?.has_reagent(/datum/reagent/preservahyde, 1)) // No organ decay if the body contains formaldehyde. Or preservahyde.
			return
		for(var/V in internal_organs)
			var/obj/item/organ/O = V
			if(O)
				O.on_death(seconds, times_fired) //Needed so organs decay while inside the body.

/mob/living/carbon/handle_diseases()
	if(!length(diseases))
		return
	for(var/thing in diseases)
		var/datum/disease/D = thing
		if(prob(D.infectivity))
			D.spread()

		if(stat != DEAD || D.process_dead)
			D.stage_act()

/mob/living/carbon/handle_wounds()
	if(!length(all_wounds))
		return
	for(var/thing in all_wounds)
		var/datum/wound/W = thing
		if(W.processes) // meh
			W.handle_process()

/mob/living/carbon/handle_mutations_and_radiation()
	if(dna && dna.temporary_mutations.len)
		for(var/mut in dna.temporary_mutations)
			if(dna.temporary_mutations[mut] < world.time)
				if(mut == UI_CHANGED)
					if(dna.previous["UI"])
						dna.uni_identity = merge_text(dna.uni_identity,dna.previous["UI"])
						var/list/snapshot = dna.previous["hair_paint_snapshot"]
						if(snapshot)
							hair_paint_copy_features(snapshot, dna.features)
							if(ishuman(src) && ("grad_style" in snapshot))
								var/mob/living/carbon/human/human = src
								human.grad_style = snapshot["grad_style"]
								human.grad_color = snapshot["grad_color"]
						updateappearance(mutations_overlay_update=1)
						dna.previous.Remove("UI")
					dna.previous.Remove("hair_paint_snapshot")
					dna.temporary_mutations.Remove(mut)
					continue
				if(mut == UE_CHANGED)
					if(dna.previous["name"])
						real_name = dna.previous["name"]
						name = real_name
						dna.previous.Remove("name")
					if(dna.previous["UE"])
						dna.unique_enzymes = dna.previous["UE"]
						dna.previous.Remove("UE")
					if(dna.previous["blood_type"])
						dna.set_blood_type(dna.previous["blood_type"])
						dna.previous.Remove("blood_type")
					dna.temporary_mutations.Remove(mut)
					continue
		for(var/datum/mutation/human/HM in dna.mutations)
			if(HM && HM.timed)
				dna.remove_mutation(HM.type)

	radiation -= min(radiation, RAD_LOSS_PER_TICK)
	if(radiation > RAD_MOB_SAFE && !LIFE_FUNCTION_HANDLED(COMSIG_CARBON_RADIATION_DAMAGE, 0, 0))
		adjustToxLoss(log(radiation - RAD_MOB_SAFE) * RAD_TOX_COEFFICIENT)

/mob/living/carbon/handle_stomach()
	set waitfor = 0
	if(!length(stomach_contents))
		return
	prune_stomach_contents()
	for(var/mob/living/M in stomach_contents.Copy())
		if(M.loc != src)
			remove_from_stomach(M)
			continue
		if(iscarbon(M) && stat != DEAD)
			if(M.stat == DEAD)
				M.death(1)
				remove_from_stomach(M)
				qdel(M)
				continue
			var/digestion_phase = client ? SSmobs.times_fired : SSmobs.times_fired + life_periodic_phase
			if(digestion_phase % 3 == 1)
				if(!(M.status_flags & GODMODE))
					M.adjustBruteLoss(5)
				adjust_nutrition(10)


/*
Alcohol Poisoning Chart
Note that all higher effects of alcohol poisoning will inherit effects for smaller amounts (i.e. light poisoning inherts from slight poisoning)
In addition, severe effects won't always trigger unless the drink is poisonously strong
All effects don't start immediately, but rather get worse over time; the rate is affected by the imbiber's alcohol tolerance

0: Non-alcoholic
1-10: Barely classifiable as alcohol - occassional slurring
11-20: Slight alcohol content - slurring
21-30: Below average - imbiber begins to look slightly drunk
31-40: Just below average - no unique effects
41-50: Average - mild disorientation, imbiber begins to look drunk
51-60: Just above average - disorientation, vomiting, imbiber begins to look heavily drunk
61-70: Above average - small chance of blurry vision, imbiber begins to look smashed
71-80: High alcohol content - blurry vision, imbiber completely shitfaced
81-90: Extremely high alcohol content - light brain damage, passing out
91-100: Dangerously toxic - swift death
*/
#define BALLMER_POINTS 5
GLOBAL_LIST_INIT(ballmer_good_msg, list("Эй, народ, а что, если мы заменим обычную проводку на блюспейсовую и тогда мыши не смогут перегрызть электросети?",
										"Послушайте. А что если, в теории, мы бы смогли управлять порядком исследований с наших КПК?",
										"Не знаю, как насчёт вас, но ID и КПК по отдельности - это чертовски неудобно. Может нам, стоит объеденить их в чип и вживить его в руку? Тогда, их перестанут так легко красть...",
										"Почему мы просто не превратим каждую пару обуви в галоши? У нас же есть технологии!",
										"Мы можем связать СИЛО с нашими протолатами, так почему бы нам не связать его и с автолатами?",
										"Если мы можем делать лучшие бомбы с помощью нагретой плазмы, кислорода и трития, то почему в станционных ядерных бомбах до сих пор используется плутоний?",
										"Мы должны перенести весь наш NT-софт на модульные консоли и выкинуть компьютеры. Они гораздо лучше настраиваются, поддерживают кросс-платформенное использование и позволяют использовать безумное количество многозадачности.",
										"Подождите, если мы используем больше манипуляторов в чем-то, то это печатается дешевле, верно? А если мы просто сделаем новый тип принтера с 12 манипуляторами внутри, чтобы печатать вещи очень дешево?"
										))
GLOBAL_LIST_INIT(ballmer_windows_me_msg, list("Йоу, а что, если мы поставим в каждый КПК автоматически включаемый веб-сервер с паролями администраторов по умолчанию?",
											"Итак, вы знаете, как мы отделяем нашу кодовую базу от мастер-ветки, которая запускается на наших потребительских устройствах? Что, если мы объединим их и отменим разделение между кодовой базой и сервером?",
											"Чувак, радикальная идея: мехи H.O.N.K, но без бананиума...",
											"Просто идеальная идея. Установить мусорные трубы по всей станции и использовать их для перемещения.",
											"Что, если мы будем использовать язык, написанный на салфетке и созданный за одну неделю, для всех наших серверов?",
											"Что, если мы возьмем шкафчик, случайный мусор и сделаем из него экзокостюм? Разве это не было бы супер круто и все такое?",
											"Окей, послушай меня, что если мы начнём делать незаконные вещи законными, чтобы охрана перестала нас донимать за их наличие?",
											"У меня есть безумная идея, ребята. Что если вместо обезьян для испытаний, мы будем использовать только горилл?",
											"Воу, ладно, а что если мы возьмём чуток ядер слаймов и смешаем их в другого слайма? Было бы круто посмотреть, что получится.",
											"Мы НАНОтрейзен, и нам нужно разблокировать НАНОчасти. Что в этом предложении не так?"
											))

//this updates all special effects: stun, sleeping, knockdown, druggy, stuttering, etc..
/mob/living/carbon/handle_status_effects()
	..()
	if(staminaloss > 0 && !HAS_TRAIT(src, TRAIT_NO_STAMINA_REGENERATION))
		adjustStaminaLoss((!CHECK_MOBILITY(src, MOBILITY_STAND) ? ((combat_flags & COMBAT_FLAG_HARD_STAMCRIT) ? STAM_RECOVERY_STAM_CRIT : STAM_RECOVERY_RESTING) : STAM_RECOVERY_NORMAL))

	if(!(combat_flags & COMBAT_FLAG_HARD_STAMCRIT) && incomingstammult != 1)
		incomingstammult = max(0.01, incomingstammult)
		incomingstammult = min(1, incomingstammult*2)

	var/restingpwr = 1 + 4 * !CHECK_MOBILITY(src, MOBILITY_STAND)

	//Dizziness
	if(dizziness)
		var/client/C = client
		var/pixel_x_diff = 0
		var/pixel_y_diff = 0
		var/temp
		var/saved_dizz = dizziness
		if(C)
			var/oldsrc = src
			// Dizziness can be stacked by large reagent doses. Keep the camera offset
			// below a tile so it cannot reveal off-screen areas or hide the player's mob.
			var/amplitude = min(8, dizziness * (sin(dizziness * world.time) + 1))
			src = null
			spawn(0)
				if(C)
					temp = round(amplitude * sin(saved_dizz * world.time), 1)
					pixel_x_diff += temp
					C.pixel_x += temp
					temp = round(amplitude * cos(saved_dizz * world.time), 1)
					pixel_y_diff += temp
					C.pixel_y += temp
					sleep(3)
					if(C)
						temp = round(amplitude * sin(saved_dizz * world.time), 1)
						pixel_x_diff += temp
						C.pixel_x += temp
						temp = round(amplitude * cos(saved_dizz * world.time), 1)
						pixel_y_diff += temp
						C.pixel_y += temp
					sleep(3)
					if(C)
						C.pixel_x -= pixel_x_diff
						C.pixel_y -= pixel_y_diff
						var/mob/living/carbon/dizzy_mob = oldsrc
						if(!QDELETED(dizzy_mob) && !dizzy_mob.dizziness && C.mob == dizzy_mob)
							dizzy_mob.reset_client_pixel_offset()
			src = oldsrc
		dizziness = max(dizziness - restingpwr, 0)

	if(drowsyness)
		drowsyness = max(drowsyness - restingpwr, 0)
		blur_eyes(2)
		if(prob(5))
			AdjustSleeping(20)
			Unconscious(100)

	//Jitteriness
	if(jitteriness)
		do_jitter_animation(jitteriness)
		jitteriness = max(jitteriness - restingpwr * 2, 0)
		SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "jittery", /datum/mood_event/jittery)
	else
		clear_mood_event_if_set("jittery")

	if(druggy)
		adjust_drugginess(-1)

	if(silent)
		silent = max(silent-1, 0)

	if(hallucination)
		handle_hallucinations()

	if(drunkenness && !dispatch_life_function(COMSIG_CARBON_INTOXICATION, 0, 0, LIFE_FUNCTION_ALLOW_DEAD))
		process_intoxication(/datum/mood_event/drunk)
		apply_alcohol_effects()

// Угасание опьянения, начальное лечение и эффект Балмера общие для разных видов.
/mob/living/carbon/proc/process_intoxication(mood_type, healing_message, research_message)
	drunkenness *= 0.96
	if(drunkenness >= 6)
		SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "drunk", mood_type)
		if(prob(25))
			slurring += 2
		jitteriness = max(jitteriness - 3, 0)
		if(HAS_TRAIT(src, TRAIT_DRUNK_HEALING))
			if(healing_message && prob(2.5))
				to_chat(src, healing_message)
			adjustBruteLoss(-0.12, FALSE)
			adjustFireLoss(-0.06, FALSE)
		sound_environment_override = SOUND_ENVIRONMENT_PSYCHOTIC
	else
		clear_mood_event_if_set("drunk")
		clear_alert("drunk")
		sound_environment_override = SOUND_ENVIRONMENT_NONE
		drunkenness = max(drunkenness - 0.2, 0)

	if(mind?.assigned_role != "Scientist" && mind?.assigned_role != "Research Director")
		return
	if(research_message && prob(3))
		to_chat(src, research_message)
	if(!SSresearch.science_tech)
		return
	if(drunkenness >= 12.9 && drunkenness <= 13.8)
		drunkenness = round(drunkenness, 0.01)
		var/ballmer_percent = 1 - abs(drunkenness - 13.35) / 0.9
		if(prob(5))
			say(pick(GLOB.ballmer_good_msg), forced = "ballmer")
		SSresearch.science_tech.add_point_list(list(TECHWEB_POINT_TYPE_GENERIC = BALLMER_POINTS * ballmer_percent))
	if(drunkenness > 26 && prob(5))
		SSresearch.science_tech.remove_point_list(list(TECHWEB_POINT_TYPE_GENERIC = BALLMER_POINTS))
		say(pick(GLOB.ballmer_windows_me_msg), forced = "ballmer")

#undef BALLMER_POINTS

/mob/living/carbon/proc/apply_alcohol_effects()
	if(drunkenness >= 41)
		if(prob(25))
			confused += 2
		Dizzy(10)
		if(HAS_TRAIT(src, TRAIT_DRUNK_HEALING)) // effects stack with lower tiers
			adjustBruteLoss(-0.3, FALSE)
			adjustFireLoss(-0.15, FALSE)

	if(drunkenness >= 51)
		if(prob(5))
			confused += 10
			vomit()
		Dizzy(25)

	if(drunkenness >= 61)
		if(prob(50))
			blur_eyes(5)
		if(HAS_TRAIT(src, TRAIT_DRUNK_HEALING))
			adjustBruteLoss(-0.4, FALSE)
			adjustFireLoss(-0.2, FALSE)

	if(drunkenness >= 71)
		blur_eyes(5)

	if(drunkenness >= 81)
		adjustToxLoss(0.2)
		if(prob(5) && !stat)
			to_chat(src, span_warning("Пожалуй, стоит немного прилечь..."))

	if(drunkenness >= 91)
		adjustOrganLoss(ORGAN_SLOT_BRAIN, 0.4, 60)
		if(prob(20) && !stat)
			if(SSshuttle.emergency.mode == SHUTTLE_DOCKED && is_station_level(z)) //QoL mainly
				to_chat(src, span_warning("Как же вы устали... Но на шаттл нужно успеть..."))
			else
				to_chat(src, span_warning("Только немного вздремнуть..."))
				Sleeping(90 SECONDS)

	if(drunkenness >= 101)
		adjustToxLoss(4) //Let's be honest you shouldn't be alive by now

// У обезьян и вендиго есть отдельные обработчики среды, но выбор терморегуляции общий.
/mob/living/carbon/proc/natural_bodytemperature_stabilization()
	return thermal_regulation_for(src).natural_adjustment(src)

/////////
//LIVER//
/////////

/mob/living/carbon/proc/handle_liver(seconds, times_fired)
	if(!isnull(dna?.species?.organ_layout) && !dna.species.resolve_organ_type(ORGAN_SLOT_LIVER))
		return
	var/obj/item/organ/liver/liver = getorganslot(ORGAN_SLOT_LIVER)
	if((!dna && !liver) || (NOLIVER in dna?.species.species_traits))
		return
	if(!liver || liver.organ_flags & ORGAN_FAILING)
		liver_failure(seconds, times_fired)

/mob/living/carbon/proc/liver_failure(seconds, times_fired)
	if(reagents)
		reagents.end_metabolization(src, keep_liverless = TRUE) //Stops trait-based effects on reagents, to prevent permanent buffs
		reagents.metabolize(src, seconds, times_fired, can_overdose=FALSE, liverless = TRUE)
	if(HAS_TRAIT(src, TRAIT_STABLELIVER))
		return
	adjustToxLoss(4, TRUE,  TRUE)
	if(prob(15))
		to_chat(src, "<span class='danger'>You feel a stabbing pain in your abdomen!</span>")


////////////////
//BRAIN DAMAGE//
////////////////

/mob/living/carbon/proc/handle_brain_damage()
	var/obj/item/organ/brain/brain = get_trauma_brain()
	if(!length(brain?.traumas))
		return
	for(var/datum/brain_trauma/trauma as anything in brain.traumas)
		if(!QDELETED(trauma) && trauma.owner == src)
			trauma.on_life()

/////////////////////////////////////
//MONKEYS WITH TOO MUCH CHOLOESTROL//
/////////////////////////////////////

/mob/living/carbon/proc/can_heartattack()
	if(!needs_heart())
		return FALSE
	var/obj/item/organ/heart/heart = getorganslot(ORGAN_SLOT_HEART)
	if(!heart || (heart.organ_flags & ORGAN_SYNTHETIC))
		return FALSE
	return TRUE

/mob/living/carbon/proc/needs_heart()
	if(HAS_TRAIT(src, TRAIT_STABLEHEART))
		return FALSE
	if(dna?.species && !dna.species.resolve_organ_type(ORGAN_SLOT_HEART, include_additions = FALSE))
		return FALSE
	return TRUE

/mob/living/carbon/proc/undergoing_cardiac_arrest()
	var/obj/item/organ/heart/heart = getorganslot(ORGAN_SLOT_HEART)
	if(istype(heart) && heart.beating)
		return FALSE
	else if(!needs_heart())
		return FALSE
	return TRUE

/mob/living/carbon/proc/set_heartattack(status)
	// Проверка гейтит только постановку приступа. Снятие обязано работать всегда,
	// иначе синтетик с остановленной помпой (can_heartattack() = FALSE из-за
	// ORGAN_SYNTHETIC) не запускался обратно ни дефибом, ни fully_heal().
	if(status && !can_heartattack())
		return FALSE

	var/obj/item/organ/heart/heart = getorganslot(ORGAN_SLOT_HEART)
	if(!istype(heart))
		return

	if(status)
		return heart.Stop()

	// Отказавшую помпу перезапускать нечем: ближайший on_life() снова её остановит,
	// а заодно напечатает "Fatal error detected" - у синтетика on_life() сбрасывает
	// failed на каждом проходе с beating, так что каждый разряд дефиба перевзводил
	// ровно тот спам, ради которого ставили защиту. Орган надо чинить, а не заводить.
	if(heart.organ_flags & ORGAN_FAILING)
		return FALSE

	return heart.Restart()
