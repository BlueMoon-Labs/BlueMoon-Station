/*
 * Data HUDs have been rewritten in a more generic way.
 * In short, they now use an observer-listener pattern.
 * See code/datum/hud.dm for the generic hud datum.
 * Update the HUD icons when needed with the appropriate hook. (see below)
 */

/* DATA HUD DATUMS */

/atom/proc/add_to_all_human_data_huds()
	for(var/datum/atom_hud/data/human/hud in GLOB.all_huds)
		hud.add_to_hud(src)

/atom/proc/remove_from_all_data_huds()
	for(var/datum/atom_hud/data/hud in GLOB.all_huds)
		hud.remove_from_hud(src)

/datum/atom_hud/data

/datum/atom_hud/data/human/medical
	hud_icons = list(STATUS_HUD, HEALTH_HUD, NANITE_HUD, RAD_HUD)

/datum/atom_hud/data/human/medical/basic

/datum/atom_hud/data/human/medical/basic/proc/check_sensors(mob/living/carbon/human/H)
	var/mob/living/simple_animal/hostile/illusion/heretic_moon/reflection = H
	if(istype(reflection))
		H = reflection.parent_mob
	if(!istype(H))
		return FALSE
	var/obj/item/clothing/under/U = H.w_uniform
	if(!istype(U))
		return FALSE
	if(U.sensor_mode <= SENSOR_VITALS)
		return FALSE
	return TRUE

/datum/atom_hud/data/human/medical/basic/should_show_to(mob/M, atom/A)
	if(HAS_TRAIT(M, TRAIT_BLOCK_MEDHUD))
		return FALSE
	return check_sensors(A)

/datum/atom_hud/data/human/medical/advanced/should_show_to(mob/M, atom/A)
	if(HAS_TRAIT(M, TRAIT_BLOCK_MEDHUD))
		return FALSE
	// На IceBox фауна луны в одной группе z со станцией: ~600 значков у каждого госта, SendMaps перебирал их каждый тик.
	if(isobserver(M) && istype(A, /mob/living/simple_animal/hostile/asteroid))
		return FALSE
	return TRUE

/datum/atom_hud/data/human/security/basic/should_show_to(mob/M, atom/A)
	if(HAS_TRAIT(M, TRAIT_BLOCK_SECHUD))
		return FALSE
	return TRUE

/datum/atom_hud/data/human/security/advanced/should_show_to(mob/M, atom/A)
	if(HAS_TRAIT(M, TRAIT_BLOCK_SECHUD))
		return FALSE
	return TRUE

/datum/atom_hud/data/diagnostic/basic/should_show_to(mob/M, atom/A)
	if(HAS_TRAIT(M, TRAIT_BLOCK_MEDHUD) || HAS_TRAIT(M, TRAIT_BLOCK_SECHUD))
		return FALSE
	return TRUE

/datum/atom_hud/data/diagnostic/advanced/should_show_to(mob/M, atom/A)
	if(HAS_TRAIT(M, TRAIT_BLOCK_MEDHUD) || HAS_TRAIT(M, TRAIT_BLOCK_SECHUD))
		return FALSE
	return TRUE

/datum/atom_hud/data/human/medical/basic/proc/update_suit_sensors(mob/living/carbon/H)
	check_sensors(H) ? add_to_hud(H) : remove_from_hud(H)

/datum/atom_hud/data/human/medical/advanced

/datum/atom_hud/data/human/security

/datum/atom_hud/data/human/security/basic
	hud_icons = list(ID_HUD)

/datum/atom_hud/data/human/security/advanced
	hud_icons = list(ID_HUD, IMPTRACK_HUD, IMPLOYAL_HUD, IMPCHEM_HUD, WANTED_HUD, NANITE_HUD)

/datum/atom_hud/data/diagnostic

/datum/atom_hud/data/diagnostic/basic
	hud_icons = list(DIAG_HUD, DIAG_STAT_HUD, DIAG_BATT_HUD, DIAG_MECH_HUD, DIAG_BOT_HUD, DIAG_CIRCUIT_HUD, DIAG_TRACK_HUD, DIAG_AIRLOCK_HUD, DIAG_NANITE_FULL_HUD, DIAG_LAUNCHPAD_HUD)

/datum/atom_hud/data/diagnostic/advanced
	hud_icons = list(DIAG_HUD, DIAG_STAT_HUD, DIAG_BATT_HUD, DIAG_MECH_HUD, DIAG_BOT_HUD, DIAG_CIRCUIT_HUD, DIAG_TRACK_HUD, DIAG_AIRLOCK_HUD, DIAG_NANITE_FULL_HUD, DIAG_PATH_HUD,DIAG_LAUNCHPAD_HUD)

/datum/atom_hud/data/bot_path
	hud_icons = list(DIAG_PATH_HUD)

/datum/atom_hud/abductor
	hud_icons = list(GLAND_HUD)

/datum/atom_hud/sentient_disease
	hud_icons = list(SENTIENT_DISEASE_HUD)

/datum/atom_hud/ai_detector
	hud_icons = list(AI_DETECT_HUD)

/datum/atom_hud/ai_detector/add_hud_to(mob/M)
	..()
	if(M && (hudusers.len == 1))
		for(var/V in GLOB.aiEyes)
			var/mob/camera/aiEye/E = V
			E.update_ai_detect_hud()

/* MED/SEC/DIAG HUD HOOKS */

/*
 * THESE HOOKS SHOULD BE CALLED BY THE MOB SHOWING THE HUD
 */

/***********************************************
 Medical HUD! Basic mode needs suit sensors on.
************************************************/

//HELPERS

//called when a carbon changes virus
/mob/living/carbon/proc/check_virus()
	var/threat
	for(var/thing in diseases)
		var/datum/disease/D = thing
		if(!(D.visibility_flags & HIDDEN_SCANNER))
			if(!threat || D.severity > threat) //a buffing virus gets an icon
				threat = D.severity
	return threat

/// С какого процента здоровья медхуд считает его полным: ближайшая ступень 100, а не 93.75.
#define HUD_FULL_HEALTH_PERCENT 96.875

//helper for getting the appropriate health status
/proc/RoundHealth(mob/living/M)
	if(M.stat == DEAD || (HAS_TRAIT(M, TRAIT_FAKEDEATH)))
		return "health-100" //what's our health? it doesn't matter, we're dead, or faking
	var/maxi_health = M.maxHealth
	if(iscarbon(M) && M.health < 0)
		maxi_health = 100 //so crit shows up right for aliens and other high-health carbon mobs; noncarbons don't have crit.
	var/resulthealth = (M.health / round(maxi_health, DAMAGE_PRECISION)) * 100
	// Ступень берётся ближайшая, как у всех остальных: иначе сотые доли урона висят на худе отметкой 93.75.
	if(resulthealth >= HUD_FULL_HEALTH_PERCENT)
		return
	switch(resulthealth)
		if(90.625 to HUD_FULL_HEALTH_PERCENT)
			return "health93.75"
		if(84.375 to 90.625)
			return "health87.5"
		if(78.125 to 84.375)
			return "health81.25"
		if(71.875 to 78.125)
			return "health75"
		if(65.625 to 71.875)
			return "health68.75"
		if(59.375 to 65.625)
			return "health62.5"
		if(53.125 to 59.375)
			return "health56.25"
		if(46.875 to 53.125)
			return "health50"
		if(40.625 to 46.875)
			return "health43.75"
		if(34.375 to 40.625)
			return "health37.5"
		if(28.125 to 34.375)
			return "health31.25"
		if(21.875 to 28.125)
			return "health25"
		if(15.625 to 21.875)
			return "health18.75"
		if(9.375 to 15.625)
			return "health12.5"
		if(1 to 9.375)
			return "health6.25"
		if(-50 to 1)
			return "health0"
		if(-85 to -50)
			return "health-50"
		if(-99 to -85)
			return "health-85"
		else
			return "health-100"

#undef HUD_FULL_HEALTH_PERCENT

//HOOKS

//called when a human changes suit sensors
/mob/living/carbon/proc/update_suit_sensors()
	var/datum/atom_hud/data/human/medical/basic/B = GLOB.huds[DATA_HUD_MEDICAL_BASIC]
	B.update_suit_sensors(src)

/mob/living/carbon/human/update_suit_sensors()
	. = ..()
	update_sensor_list()

/mob/living/carbon/human/proc/update_sensor_list()
	var/obj/item/clothing/under/U = w_uniform
	if(istype(U) && U.has_sensor > NO_SENSORS && U.sensor_mode)
		GLOB.suit_sensors_list |= src
	else
		GLOB.suit_sensors_list -= src

/mob/living/carbon/human/dummy/update_sensor_list()
	return

/// How high above an atom its data-HUD marker floats. Depends only on the icon
/// file, icon state and dir, so it is measured once per combination instead of
/// allocating a fresh /icon on every health change.
/proc/get_hud_pixel_offset(icon_file, icon_state, dir)
	var/static/list/offset_cache = list()
	var/cache_key = "[icon_file]-[icon_state]-[dir]"
	. = offset_cache[cache_key]
	if(!isnull(.))
		return
	var/icon/measured = icon(icon_file, icon_state, dir)
	. = measured.Height() - world.icon_size
	offset_cache[cache_key] = .

//called when a living mob changes health
/mob/living/proc/med_hud_set_health()
	if(!hud_list)
		return
	var/image/holder = hud_list[HEALTH_HUD]
	if(!holder)
		med_hud_set_radstatus()
		return
	var/health_state = RoundHealth(src)
	// У полностью здорового персонажа полоска скрыта: состояния "hud" в файле иконок нет.
	holder.icon_state = health_state ? "hud[health_state]" : ""
	if(!icon)
		med_hud_set_radstatus()
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	med_hud_set_radstatus()

//for carbon suit sensors
/mob/living/carbon/med_hud_set_health()
	..()

//called when a carbon changes stat, virus or XENO_HOST
/mob/living/proc/med_hud_set_status()
	if(!hud_list)
		return
	var/image/holder = hud_list[STATUS_HUD]
	if(!holder)
		return
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	if(stat == DEAD || (HAS_TRAIT(src, TRAIT_FAKEDEATH)))
		holder.icon_state = "huddead"
	else
		holder.icon_state = "hudhealthy"

/mob/living/carbon/med_hud_set_status()
	if(!hud_list)
		return
	var/image/holder = hud_list[STATUS_HUD]
	if(!holder)
		return
	if(!icon)
		return
	var/virus_threat = check_virus()
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	if(HAS_TRAIT(src, TRAIT_XENO_HOST))
		holder.icon_state = "hudxeno"
	else if(stat == DEAD || (HAS_TRAIT(src, TRAIT_FAKEDEATH)))
		if(tod)
			var/tdelta = round(world.time - timeofdeath)
			if(tdelta < (DEFIB_TIME_LIMIT * 100))
				var/obj/item/organ/heart/He = getorgan(/obj/item/organ/heart)
				if(He)
					holder.icon_state = "huddefib"
					if(He.organ_flags & ORGAN_FAILING)
						holder.icon_state = "huddefibheart"
				else
					holder.icon_state = "huddefibheart"
				return
		holder.icon_state = "huddead"
	else
		switch(virus_threat)
			if(DISEASE_SEVERITY_BIOHAZARD)
				holder.icon_state = "hudill5"
			if(DISEASE_SEVERITY_DANGEROUS)
				holder.icon_state = "hudill4"
			if(DISEASE_SEVERITY_HARMFUL)
				holder.icon_state = "hudill3"
			if(DISEASE_SEVERITY_MEDIUM)
				holder.icon_state = "hudill2"
			if(DISEASE_SEVERITY_MINOR)
				holder.icon_state = "hudill1"
			if(DISEASE_SEVERITY_NONTHREAT)
				holder.icon_state = "hudill0"
			if(DISEASE_SEVERITY_POSITIVE)
				holder.icon_state = "hudbuff"
			if(null)
				holder.icon_state = "hudhealthy"


/mob/living/proc/med_hud_set_radstatus()
	var/image/radholder = hud_list[RAD_HUD]
	if(!radholder)
		return
	if(!icon)
		return
	radholder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	var/rad_state
	// Безопасный фон без значка: состояния "hudradsafe" в hud.dmi нет
	switch(radiation)
		if((RAD_MOB_SAFE+1) to RAD_MOB_MUTATE)
			rad_state = "hudraddanger"
		if((RAD_MOB_MUTATE+1) to RAD_MOB_VOMIT)
			rad_state = "hudradlethal"
		if((RAD_MOB_VOMIT+1) to INFINITY)
			rad_state = "hudradnuke"
	set_hud_image_state(RAD_HUD, rad_state)

/***********************************************
 Security HUDs! Basic mode shows only the job.
************************************************/

//HOOKS

/mob/living/carbon/human/proc/sec_hud_set_ID()
	if(!hud_list || !(ID_HUD in hud_list))
		return
	var/image/holder = hud_list[ID_HUD]
	if(!holder)
		return
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	holder.icon_state = "hudno_id"
	var/static/list/hud_job_states
	if(isnull(hud_job_states))
		hud_job_states = icon_states('icons/mob/hud.dmi')
	var/obj/item/card/id/id_card = wear_id?.GetID() || wear_neck?.GetID()
	if(id_card)
		var/obj/item/card_sticker/vanguard/specialization = id_card.get_hud_sticker()
		if(istype(specialization) && specialization.special_assignment)
			holder.icon_state = specialization.special_assignment
		else
			var/hud_state = "hud[ckey(id_card.get_job_name())]"
			if(!(hud_state in hud_job_states))
				hud_state = SECHUD_UNKNOWN
			holder.icon_state = hud_state
	sec_hud_set_security_status()

/mob/living/proc/sec_hud_set_implants()
	if(!icon || !hud_list)
		return
	// Состояние каждой категории считается целиком и ставится один раз: сброс в пустое
	// посреди прока снимал бы значок со всех зрителей и тут же раздавал заново.
	var/list/implant_states = list(IMPTRACK_HUD = null, IMPLOYAL_HUD = null, IMPCHEM_HUD = null)
	for(var/obj/item/implant/I in implants)
		if(istype(I, /obj/item/implant/tracking))
			implant_states[IMPTRACK_HUD] = "hud_imp_tracking"
		else if(istype(I, /obj/item/implant/chem))
			implant_states[IMPCHEM_HUD] = "hud_imp_chem"
	if(HAS_TRAIT(src, TRAIT_MINDSHIELD) || HAS_TRAIT(src, TRAIT_FAKE_MINDSHIELD)) // фальшивая сигнатура неотличима от настоящей на худе
		implant_states[IMPLOYAL_HUD] = "hud_imp_loyal"
	if(HAS_TRAIT(src, TRAIT_ANCHOR))
		implant_states[IMPLOYAL_HUD] = "hud_imp_anchor"
	var/pixel_offset
	for(var/hud_category in implant_states)
		var/image/holder = hud_list[hud_category]
		if(!holder)
			continue
		var/new_state = implant_states[hud_category]
		if(new_state)
			if(isnull(pixel_offset))
				var/icon/IC = icon(icon, icon_state, dir)
				pixel_offset = IC.Height() - world.icon_size
			holder.pixel_y = pixel_offset
		set_hud_image_state(hud_category, new_state)

/mob/living/carbon/human/proc/sec_hud_set_security_status()
	var/image/holder = hud_list[WANTED_HUD]
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	var/wanted_state
	var/perpname = get_face_name(get_id_name(""))
	if(perpname && GLOB.data_core)
		var/datum/data/record/R = antag_training_station_record(GLOB.data_core.security_by_name, perpname, src)
		if(R)
			switch(R.fields["criminal"])
				if(SEC_RECORD_STATUS_EXECUTE)
					wanted_state = "hudexecute"
				if(SEC_RECORD_STATUS_ARREST)
					wanted_state = "hudwanted"
				if(SEC_RECORD_STATUS_SEARCH)
					wanted_state = "hudsearch"
				if(SEC_RECORD_STATUS_MONITOR)
					wanted_state = "hudmonitor"
				if(SEC_RECORD_STATUS_DEMOTE)
					wanted_state = "huddemote"
				if(SEC_RECORD_STATUS_INCARCERATED)
					wanted_state = "hudcarcerated"
				if(SEC_RECORD_STATUS_PAROLLED)
					wanted_state = "hudparolled"
				if(SEC_RECORD_STATUS_RELEASED)
					wanted_state = "hudreleased"
				if(SEC_RECORD_STATUS_DISCHARGED)
					wanted_state = "huddischarged"
	set_hud_image_state(WANTED_HUD, wanted_state)

/***********************************************
 Diagnostic HUDs!
************************************************/

/mob/living/proc/hud_set_nanite_indicator()
	// Nanite components tear down from /mob/Destroy(), by which point hud_list is
	// already gone — indexing it there threw "bad index" on the live server.
	if(!hud_list)
		return
	var/image/holder = hud_list[NANITE_HUD]
	if(!holder || !icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	set_hud_image_state(NANITE_HUD, (src in SSnanites.nanite_monitored_mobs) ? "nanite_ping" : null)

//For Diag health and cell bars!
/proc/RoundDiagBar(value)
	switch(value * 100)
		if(95 to INFINITY)
			return "max"
		if(80 to 100)
			return "good"
		if(60 to 80)
			return "high"
		if(40 to 60)
			return "med"
		if(20 to 40)
			return "low"
		if(1 to 20)
			return "crit"
		else
			return "dead"

//Sillycone hooks
/mob/living/silicon/proc/diag_hud_set_health()
	var/image/holder = hud_list[DIAG_HUD]
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	if(stat == DEAD)
		holder.icon_state = "huddiagdead"
	else
		holder.icon_state = "huddiag[RoundDiagBar(health/maxHealth)]"

/mob/living/silicon/proc/diag_hud_set_status()
	var/image/holder = hud_list[DIAG_STAT_HUD]
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	switch(stat)
		if(CONSCIOUS)
			holder.icon_state = "hudstat"
		if(UNCONSCIOUS)
			holder.icon_state = "hudoffline"
		else
			holder.icon_state = "huddead2"

//Borgie battery tracking!
/mob/living/silicon/robot/proc/diag_hud_set_borgcell()
	var/image/holder = hud_list[DIAG_BATT_HUD]
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	if(cell)
		var/chargelvl = (cell.charge/cell.maxcharge)
		holder.icon_state = "hudbatt[RoundDiagBar(chargelvl)]"
	else
		holder.icon_state = "hudnobatt"

//borg-AI shell tracking
/mob/living/silicon/robot/proc/diag_hud_set_aishell() //Shows tracking beacons on the mech
	var/image/holder = hud_list[DIAG_TRACK_HUD]
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	if(!shell) //Not an AI shell
		holder.icon_state = null
	else if(deployed) //AI shell in use by an AI
		holder.icon_state = "hudtrackingai"
	else	//Empty AI shell
		holder.icon_state = "hudtracking"

//AI side tracking of AI shell control
/mob/living/silicon/ai/proc/diag_hud_set_deployed() //Shows tracking beacons on the mech
	var/image/holder = hud_list[DIAG_TRACK_HUD]
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	if(!deployed_shell)
		holder.icon_state = null
	else //AI is currently controlling a shell
		holder.icon_state = "hudtrackingai"

/*~~~~~~~~~~~~~~~~~~~~
	BIG STOMPY MECHS
~~~~~~~~~~~~~~~~~~~~~*/
/obj/vehicle/sealed/mecha/proc/diag_hud_set_mechhealth()
	var/image/holder = hud_list[DIAG_MECH_HUD]
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	holder.icon_state = "huddiag[RoundDiagBar(obj_integrity/max_integrity)]"


/obj/vehicle/sealed/mecha/proc/diag_hud_set_mechcell()
	var/image/holder = hud_list[DIAG_BATT_HUD]
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	if(cell)
		var/chargelvl = cell.charge/cell.maxcharge
		holder.icon_state = "hudbatt[RoundDiagBar(chargelvl)]"
	else
		holder.icon_state = "hudnobatt"


/obj/vehicle/sealed/mecha/proc/diag_hud_set_mechstat()
	var/image/holder = hud_list[DIAG_STAT_HUD]
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	holder.icon_state = null
	if(internal_damage)
		holder.icon_state = "hudwarn"

/obj/vehicle/sealed/mecha/proc/diag_hud_set_mechtracking() //Shows tracking beacons on the mech
	var/image/holder = hud_list[DIAG_TRACK_HUD]
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	var/new_icon_state //This var exists so that the holder's icon state is set only once in the event of multiple mech beacons.
	for(var/obj/item/mecha_parts/mecha_tracking/T in trackers)
		if(T.ai_beacon) //Beacon with AI uplink
			new_icon_state = "hudtrackingai"
			break //Immediately terminate upon finding an AI beacon to ensure it is always shown over the normal one, as mechs can have several trackers.
		else
			new_icon_state = "hudtracking"
	holder.icon_state = new_icon_state

/*~~~~~~~~~
	Bots!
~~~~~~~~~~*/
/mob/living/simple_animal/bot/proc/diag_hud_set_bothealth()
	if(!hud_list)
		return
	var/image/holder = hud_list[DIAG_HUD]
	if(!holder)
		return
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	holder.icon_state = "huddiag[RoundDiagBar(health/maxHealth)]"

/mob/living/simple_animal/bot/proc/diag_hud_set_botstat() //On (With wireless on or off), Off, EMP'ed
	var/image/holder = hud_list[DIAG_STAT_HUD]
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	if(on)
		holder.icon_state = "hudstat"
	else if(stat) //Generally EMP causes this
		holder.icon_state = "hudoffline"
	else //Bot is off
		holder.icon_state = "huddead2"

/mob/living/simple_animal/bot/proc/diag_hud_set_botmode() //Shows a bot's current operation
	var/image/holder = hud_list[DIAG_BOT_HUD]
	if(!icon)
		return
	holder.pixel_y = get_hud_pixel_offset(icon, icon_state, dir)
	if(client) //If the bot is player controlled, it will not be following mode logic!
		holder.icon_state = "hudsentient"
		return

	switch(mode)
		if(BOT_SUMMON, BOT_RESPONDING) //Responding to PDA or AI summons
			holder.icon_state = "hudcalled"
		if(BOT_CLEANING, BOT_REPAIRING, BOT_HEALING) //Cleanbot cleaning, Floorbot fixing, or Medibot Healing
			holder.icon_state = "hudworking"
		if(BOT_PATROL, BOT_START_PATROL) //Patrol mode
			holder.icon_state = "hudpatrol"
		if(BOT_PREP_ARREST, BOT_ARREST, BOT_HUNT) //STOP RIGHT THERE, CRIMINAL SCUM!
			holder.icon_state = "hudalert"
		if(BOT_MOVING, BOT_DELIVER, BOT_GO_HOME, BOT_NAV) //Moving to target for normal bots, moving to deliver or go home for MULES.
			holder.icon_state = "hudmove"
		else
			holder.icon_state = ""

/*~~~~~~~~~~~~
	Circutry!
~~~~~~~~~~~~~*/
/obj/item/electronic_assembly/proc/diag_hud_set_circuithealth(hide = FALSE)
	var/image/holder = hud_list[DIAG_CIRCUIT_HUD]
	if(!icon)
		return
	sync_diagnostic_hud_offsets()
	if((!isturf(loc))||hide) //if not on the ground dont show overlay
		holder.icon_state = null
	else
		holder.icon_state = "huddiag[RoundDiagBar(obj_integrity/max_integrity)]"

/obj/item/electronic_assembly/proc/diag_hud_set_circuitcell(hide = FALSE)
	var/image/holder = hud_list[DIAG_BATT_HUD]
	if(!icon)
		return
	sync_diagnostic_hud_offsets()
	if((!isturf(loc))||hide) //if not on the ground dont show overlay
		holder.icon_state = null
	else if(battery)
		var/chargelvl = battery.charge/battery.maxcharge
		holder.icon_state = "hudbatt[RoundDiagBar(chargelvl)]"
	else
		holder.icon_state = "hudnobatt"

/obj/item/electronic_assembly/proc/diag_hud_set_circuitstat(hide = FALSE) //On, On and dangerous, or Off
	var/image/holder = hud_list[DIAG_STAT_HUD]
	if(!icon)
		return
	sync_diagnostic_hud_offsets()
	if((!isturf(loc))||hide) //if not on the ground don't show overlay
		holder.icon_state = null
	else if(!battery)
		holder.icon_state = "hudoffline"
	else if(battery.charge == 0)
		holder.icon_state = "hudoffline"
	else if(combat_circuits) //has a circuit that can harm people
		holder.icon_state = prefered_hud_icon + "-red"
	else //Bot is on and not dangerous
		holder.icon_state = prefered_hud_icon

/obj/item/electronic_assembly/proc/diag_hud_set_circuittracking(hide = FALSE)
	var/image/holder = hud_list[DIAG_TRACK_HUD]
	if(!icon)
		return
	sync_diagnostic_hud_offsets()
	if((!isturf(loc))||hide) //if not on the ground dont show overlay
		holder.icon_state = null
	else if(long_range_circuits)
		holder.icon_state = "hudtracking"
	else
		holder.icon_state = null

/*~~~~~~~~~~~~
	Airlocks!
~~~~~~~~~~~~~*/
/obj/machinery/door/airlock/proc/diag_hud_set_electrified()
	set_hud_image_state(DIAG_AIRLOCK_HUD, secondsElectrified != 0 ? "electrified" : null)

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
	I'll just put this somewhere near the end...
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/

/// Helper function to add a "comment" to a data record. Used for medical or security records.
/mob/living/carbon/human/proc/add_comment(mob/commenter, comment_kind, comment_text)
	var/perpname = get_face_name(get_id_name("")) // Та же личность, что используется при чтении записи через HUD.
	if(!perpname)
		return
	var/datum/data/record/R
	switch(comment_kind)
		if("security")
			R = antag_training_station_record(GLOB.data_core.security_by_name, perpname, src)
		if("medical")
			R = antag_training_station_record(GLOB.data_core.medical_by_name, perpname, src)
	if(!R)
		return

	var/commenter_display = "Something(???)"
	if(ishuman(commenter))
		var/mob/living/carbon/human/U = commenter
		commenter_display = "[U.get_authentification_name()] ([U.get_assignment()])"
	else if(iscyborg(commenter))
		var/mob/living/silicon/robot/U = commenter
		commenter_display = "[U.name] ([U.designation] [U.braintype])"
	else if(isAI(commenter))
		var/mob/living/silicon/ai/U = commenter
		commenter_display = "[U.name] (artificial intelligence)"
	comment_text = "Made by [commenter_display] on [GLOB.current_date_string] [STATION_TIME_TIMESTAMP("hh:mm:ss", world.time)]:<br>[comment_text]"

	if(!R.fields["comments"])
		R.fields["comments"] = list()
	R.fields["comments"] += list(comment_text)
