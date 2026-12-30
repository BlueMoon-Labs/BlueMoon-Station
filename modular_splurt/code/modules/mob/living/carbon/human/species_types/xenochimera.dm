// Xenochimera thing mostly
#define REVIVING_NOW		-1
#define REVIVING_DONE		0
#define REVIVING_READY		1

// Okay so basically it was like any other day. I woke up and got dressed in my favorite hoodie with the gray hoodie strings, and my favorite jeans which were a little faded, and I ate breakfast which was lemon flavored cereal in lemon juice. I was supposed to attend classes today, but I remembered the Area 51 raid was going to happen in a few hours and missing 1 day of class can't be the end of the world, can it? https://www.reddit.com/r/copypasta/comments/cdhlvt/i_fucked_an_alien/

/datum/species/mammal/xenochimera
	name = "Xenochimera"
	id = SPECIES_XENOCHIMERA
	mutant_bodyparts = list("mcolor" = "FFFFFF", "mcolor2" = "FFFFFF", "mcolor3" = "FFFFFF", "mam_snouts" = "None", "mam_tail" = "None", "mam_ears" = "None", "deco_wings" = "None",
						"taur" = "None", "horns" = "None", "legs" = "Plantigrade", "meat_type" = "Mammalian", "mam_body_markings" = list()) // BLUEMOON EDIT - добавлено "mam_body_markingss = list()", чтобы могли использовать маркинги
	species_traits = list(MUTCOLORS,EYECOLOR,HAIR,FACEHAIR,LIPS,WINGCOLOR,HAS_FLESH,HAS_BONE)
	brutemod = 1.05
	burnmod =  1.05	 // jokes aside, they kinda remind me of necromorphs, so I decided to balance them a bit. kinda dumb but somewhat tanky.


	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/night_vision/chimera),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
			),
		),
	)
/obj/item/organ/eyes/night_vision/chimera
	name = "chimeric eyes"
	desc = "These eyes seem to have incredible sensitivity to bright light, offset by basic night vision. It seems that they are actively used by their owner. Almost a perfection for combatants, but won't save them from being harmed without proper protection."
	see_in_dark = 8
	flash_protect = -2
	low_light_cutoff = list(5, 15, 10)
	medium_light_cutoff = list(10, 30, 20)
	high_light_cutoff = list(20, 50, 35)

/datum/species/mammal/xenochimera/on_species_gain(mob/living/carbon/human/C, datum/species/old_species, pref_load)
	. = ..() // BLUEMOON ADD - явная ошибка, этой штуки не было
	if(ishuman(C))
		grant_species_verbs(C, list(/mob/living/carbon/human/proc/reconstitute_form, /mob/living/carbon/human/proc/sonar_ping, /mob/living/carbon/human/proc/tie_hair))

/datum/species/mammal/xenochimera/on_species_loss(mob/living/carbon/human/C, datum/species/new_species, pref_load)
	if(ishuman(C))
		revoke_species_verbs(C)
		if(!istype(new_species, /datum/species/mammal/xenochimera))
			C.cancel_chimera_regeneration(species_loss = TRUE)
	return ..()

/datum/species/mammal/xenochimera/spec_life(mob/living/carbon/human/H)
	//If they're KO'd/dead, or reviving, they're probably not thinking a lot about much of anything.
	//if(!H.stat || !(H.revive_ready == REVIVING_NOW || H.revive_ready == REVIVING_DONE))
	//	handle_feralness(H)

	// External healing must release a regenerating body once it recovers from its starting state.
	if(H.chimera_regeneration_recovered())
		H.cancel_chimera_regeneration()

	//While regenerating
	if(H.revive_ready == REVIVING_NOW || H.revive_ready == REVIVING_DONE)
		H.extend_chimera_paralysis()
		var/regen_sounds = list(
		'modular_splurt/sound/effects/regen_1.ogg',
		'modular_splurt/sound/effects/regen_2.ogg',
		'modular_splurt/sound/effects/regen_4.ogg',
		'modular_splurt/sound/effects/regen_3.ogg',
		'modular_splurt/sound/effects/regen_5.ogg'
		)
		if(prob(2)) // 2% chance of playing squelchy noise while reviving, which is run roughly every 2 seconds/tick while regenerating.
			playsound(H, pick(regen_sounds), 30)
			H.visible_message("<span class='danger'><p><font size=4>[H.name]'s motionless form shudders grotesquely, rippling unnaturally.</font></p></span>")

	//Cold/pressure effects when not regenerating
	else
		//loc бывает null (моб в нульспейсе посреди трансформации/телепорта), а
		//return_air() на null валил Life ксенохимеры каждые 2 секунды
		var/datum/gas_mixture/environment = H.loc?.return_air()
		if(environment)
			var/pressure2 = environment.return_pressure()
			var/adjusted_pressure2 = H.calculate_affecting_pressure(pressure2)

			//Very low pressure damage
			if(adjusted_pressure2 <= 20)
				H.take_overall_damage(LOW_PRESSURE_DAMAGE, 0)


		//Cold hurts and gives them pain messages, eventually weakening and paralysing, but doesn't damage or trigger feral.
		//NB: 'body_temperature' used here is the 'setpoint' species var
		var/body_temperature = 310.15
		var/temp_diff = body_temperature - H.bodytemperature
		if(temp_diff >= 50)
			H.eye_blurry = max(5,H.eye_blurry)

/mob/living/carbon/human/proc/reconstitute_form() //Scree's race ability.in exchange for: No cloning.
	set name = "Reconstitute Form"
	set category = "Abilities"

	// Sanity is mostly handled in chimera_regenerate()
	if(stat == DEAD)
		var/confirm = tgui_alert(usr, "Are you sure you want to regenerate your corpse? This process can take up to thirty minutes.", "Confirm Regeneration", list("Yes", "No"))
		if(confirm == "Yes")
			chimera_regenerate()
	else if (quickcheckuninjured())
		var/confirm = tgui_alert(usr, "Are you sure you want to regenerate? As you are uninjured this will only take 30 seconds and match your appearance to your character slot.", "Confirm Regeneration", list("Yes", "No"))
		if(confirm == "Yes")
			chimera_regenerate()
	else
		var/confirm = tgui_alert(usr, "Are you sure you want to completely reconstruct your form? This process can take up to fifteen minutes, depending on how hungry you are, and you will be unable to move.", "Confirm Regeneration", list("Yes", "No"))
		if(confirm == "Yes")
			chimera_regenerate()

/mob/living/carbon/human/proc/tie_hair()
	set name = "Tie Hair"
	set desc = "Style your hair."
	set category = "IC"

	if(incapacitated())
		to_chat(src, "<span class='warning'>You can't mess with your hair right now!</span>")
		return

	if(hair_style)
		open_live_hair_style_picker(src, src, src, list("hair"), CALLBACK(src, PROC_REF(apply_tied_hair)))

/mob/living/carbon/human/proc/apply_tied_hair(new_style, tab, new_color)
	if(!(/mob/living/carbon/human/proc/tie_hair in verbs))
		return FALSE
	if(incapacitated())
		to_chat(src, span_warning("You can't mess with your hair right now!"))
		return FALSE
	if(hair_style == new_style && (isnull(new_color) || hair_color == new_color))
		to_chat(src, span_notice("You're already using that style."))
		return FALSE
	hair_style = new_style
	regenerate_icons()
	visible_message(span_notice("[src] pauses a moment to style their hair."))
	return TRUE

/mob/living/carbon/human
	var/revive_ready = REVIVING_READY	// Only used for creatures that have the xenochimera regen ability, so far.
	var/revive_finished = 0				// Only used for xenochimera regen, allows us to find out when the regen will finish.
	var/revive_started_stat
	var/chimera_regen_timer
	var/datum/weakref/chimera_paralysis
	var/chimera_paralysis_until
	var/chimera_paralysis_added = 0

// Учитываем только добавленное время. Лекарства могут сократить общий эффект между тиками.
/mob/living/carbon/human/proc/extend_chimera_paralysis()
	var/datum/status_effect/incapacitating/paralyzed/paralysis = IsParalyzed()
	if(paralysis && paralysis.duration < 0)
		return
	if(!paralysis || paralysis != chimera_paralysis?.resolve() || paralysis.duration > chimera_paralysis_until)
		chimera_paralysis_added = 0
	var/previous_end = max(world.time, paralysis?.duration)
	paralysis = Paralyze(100 SECONDS)
	if(paralysis)
		chimera_paralysis = WEAKREF(paralysis)
		chimera_paralysis_until = paralysis.duration
		chimera_paralysis_added += max(0, paralysis.duration - previous_end)

/mob/living/carbon/human/proc/release_chimera_paralysis(species_loss)
	var/datum/status_effect/incapacitating/paralyzed/paralysis = IsParalyzed()
	if(paralysis && paralysis.duration >= 0)
		if(!species_loss)
			SetParalyzed(0)
		else if(paralysis == chimera_paralysis?.resolve() && paralysis.duration <= chimera_paralysis_until && chimera_paralysis_added)
			SetParalyzed(max(0, paralysis.duration - world.time - chimera_paralysis_added))
	chimera_paralysis = null
	chimera_paralysis_until = null
	chimera_paralysis_added = 0

/mob/living/carbon/human/proc/chimera_regeneration_recovered()
	if(isnull(revive_started_stat) || !(revive_ready == REVIVING_NOW || revive_ready == REVIVING_DONE))
		return FALSE
	if(revive_started_stat == DEAD)
		return stat != DEAD
	return revive_started_stat != CONSCIOUS && stat == CONSCIOUS

/mob/living/carbon/human/proc/cancel_chimera_regeneration(species_loss = FALSE)
	if(revive_ready != REVIVING_NOW && revive_ready != REVIVING_DONE)
		return FALSE
	if(!species_loss && !chimera_regeneration_recovered())
		return FALSE
	if(chimera_regen_timer)
		deltimer(chimera_regen_timer)
		chimera_regen_timer = null
	revive_started_stat = null
	revive_ready = REVIVING_READY
	revive_finished = 0
	remove_verb(src, /mob/living/carbon/human/proc/hatch)
	if(QDELETED(src))
		return TRUE
	clear_alert("regen")
	clear_alert("hatch")
	release_chimera_paralysis(species_loss)
	if(!species_loss)
		to_chat(src, span_notice("Ваше тело восстановилось раньше срока. Реконструкция прервана, вы снова можете двигаться."))
	return TRUE

/mob/living/carbon/human/proc/chimera_regenerate()
	if(QDELETED(src) || !istype(dna?.species, /datum/species/mammal/xenochimera))
		return
	//If they're already regenerating
	switch(revive_ready)
		if(REVIVING_NOW)
			to_chat(src, "You are already reconstructing, just wait for the reconstruction to finish!")
			return
		if(REVIVING_DONE)
			to_chat(src, "Your reconstruction is done, but you need to hatch now.")
			return
	if(revive_ready > world.time)
		to_chat(src, "You can't use that ability again so soon!")
		return

	var/time = min(900, (120+780/(1 + nutrition/100))) //capped at 15 mins, roughly 6 minutes at 250 (yellow) nutrition, 4.1 minutes at 500 (grey), cannot be below 2 mins
	if (quickcheckuninjured()) //if you're completely uninjured, then you get a speedymode - check health first for quickness
		time = 30

	if(stat == DEAD && !nutrition)
		time *= 2
	to_chat(src, span_notice("Ваше тело начинает восстанавливаться. Вы не сможете двигаться примерно [round(time)] сек."))
	revive_ready = REVIVING_NOW
	revive_started_stat = stat
	revive_finished = world.time + time SECONDS
	throw_alert("regen", /atom/movable/screen/alert/xenochimera/reconstitution)
	chimera_regen_timer = addtimer(CALLBACK(src, PROC_REF(finish_chimera_regeneration), revive_finished), time SECONDS, TIMER_STOPPABLE)

/mob/living/carbon/human/proc/finish_chimera_regeneration(expected_finish)
	if(QDELETED(src) || revive_ready != REVIVING_NOW || revive_finished != expected_finish)
		return
	chimera_regen_timer = null
	if(cancel_chimera_regeneration())
		return
	if(revive_started_stat == DEAD || stat != DEAD || nutrition > 0)
		to_chat(src, span_notice("Сознание возвращается. Новое тело готово покинуть старую оболочку."))
	else
		to_chat(src, span_warning("Сознание возвращается, но ваше истощённое тело с трудом приходит в себя."))
	add_verb(src, /mob/living/carbon/human/proc/hatch)
	revive_ready = REVIVING_DONE
	clear_alert("regen")
	throw_alert("hatch", /atom/movable/screen/alert/xenochimera/readytohatch)

/mob/living/carbon/human/proc/hatch()
	set name = "Hatch"
	set category = "Abilities"

	if(revive_ready != REVIVING_DONE)
		//Hwhat?
		verbs -= /mob/living/carbon/human/proc/hatch
		return

	var/confirm = tgui_alert(usr, "Are you sure you want to hatch right now? This will be very obvious to anyone in view.", "Confirm Regeneration", list("Yes", "No"))
	if(confirm == "Yes" && !QDELETED(src) && revive_ready == REVIVING_DONE && istype(dna?.species, /datum/species/mammal/xenochimera))

		//Dead when hatching
		if(stat == DEAD)

			//Reviving from ded takes extra nutrition - if it isn't provided from outside sources, it comes from you
			if(nutrition > 0)
				adjust_nutrition(-nutrition * 0.25)
			chimera_hatch()

			visible_message("<span class='warning'><p><font size=4>The former corpse staggers to its feet, all its former wounds having vanished...</font></p></span>") //Bloody hell...
			clear_alert("hatch")
			return

		//Alive when hatching
		else
			chimera_hatch()

			visible_message("<span class='warning'><p><font size=4>[src] rises to \his feet.</font></p></span>") //Bloody hell... How beautiful!
			clear_alert("hatch")

/mob/living/carbon/human/proc/chimera_hatch()
	remove_verb(src, /mob/living/carbon/human/proc/hatch)
	to_chat(src, "<span class='notice'>Your new body awakens, bursting free from your old skin.</span>")
	//Modify and record values (half nutrition and braindamage)
	var/old_nutrition = nutrition
	var/uninjured=quickcheckuninjured()
	//I did have special snowflake code, but this is easier.
	revive(full_heal = TRUE)
	cure_husk()

	for(var/obj/item/organ/O in internal_organs)
		if(!(O.organ_flags & ORGAN_SYNTHETIC))
			O.setOrganDamage(O.maxHealth * 0.2) // 20% повреждение органов при возраждении за ксенохимерку


	if(!uninjured)
		set_nutrition(old_nutrition * 0.5)
		//Drop everything
		for(var/obj/item/W in src)
			dropItemToGround(W, 1)
		//Visual effects
		var/T = get_turf(src)

		new /obj/effect/gibspawner/human(T, src)
		visible_message("<span class='danger'><p><font size=4>The lifeless husk of [src] bursts open, revealing a new, intact copy in the pool of viscera.</font></p></span>") //Bloody hell...

	else //lower cost for doing a quick cosmetic revive
		set_nutrition(old_nutrition * 0.9)

	//Unfreeze some things
	//does_not_breathe = FALSE
	//update_canmove()
	//weakened = 2
	release_chimera_paralysis(FALSE)
	revive_started_stat = null
	revive_ready = world.time + 10 MINUTES //set the cooldown CHOMPEdit: Reduced this to 10 minutes, you're playing with fire if you're reviving that often.


/atom/movable/screen/alert/xenochimera/reconstitution
	name = "Reconstructing Form"
	desc = "You're still rebuilding your body! Click the alert to find out how long you have left."
	icon_state = "regenerating"

 // Commenting this out for now, will revisit later once I can figure out how to override Click() appropriately.
/atom/movable/screen/alert/xenochimera/reconstitution/Click()
	if(ishuman(usr)) // If you're somehow able to click this while not a chimera, this should prevent weird runtimes. Will need changing if regeneration is ever opened to non-chimera using the same alert.
		var/mob/living/carbon/human/H = usr
		if(istype(H.dna.species, /datum/species/mammal/xenochimera))
			if(H.revive_ready == REVIVING_NOW)
				to_chat(usr, "We are currently reviving, and will be done in [(H.revive_finished - world.time) / 10] seconds.")
			else if(H.revive_ready == REVIVING_DONE)
				to_chat(usr, "You should have a notification + alert for this! Bug report that this is still here!")


/atom/movable/screen/alert/xenochimera/readytohatch
	name = "Ready to Hatch"
	desc = "You're done reconstructing your cells! Click me to Hatch!"
	icon_state = "hatch_ready"

	// Commenting this out for now, will revisit later once I can figure out how to override Click() appropriately.
/atom/movable/screen/alert/xenochimera/readytohatch/Click()
	if(ishuman(usr)) // If you're somehow able to click this while not a chimera, this should prevent weird runtimes. Will need changing if regeneration is ever opened to non-chimera using the same alert.
		var/mob/living/carbon/human/H = usr
		if(istype(H.dna.species, /datum/species/mammal/xenochimera))
			if(H.revive_ready == REVIVING_DONE) // Sanity check.
				H.hatch() // Hatch.


/mob/living/carbon/human/proc/quickcheckuninjured()
	if (getBruteLoss() || getFireLoss() || getToxLoss() || getOxyLoss()) //fails if they have any of the main damage types
		return FALSE
	return TRUE

#undef REVIVING_NOW
#undef REVIVING_DONE
#undef REVIVING_READY

