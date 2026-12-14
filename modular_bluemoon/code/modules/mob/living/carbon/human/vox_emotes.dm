// Bluemoon ADD: Vox emotes from Paradise and Bubber/Skyrat, with the supplied voice clips.

/datum/emote/sound/vox
	mob_type_allowed_typecache = list(/mob/living/carbon/human)
	emote_type = EMOTE_AUDIBLE
	emote_cooldown = 2 SECONDS

/datum/emote/sound/vox/can_run_emote(mob/living/user, status_check = TRUE, intentional = FALSE)
	return isvox(user) && ..()

/datum/emote/sound/vox/get_sound(mob/living/user)
	if(!user?.mind?.miming)
		return ..()

/datum/emote/sound/vox/quill
	name = "Шуршать перьями"
	key = "quill"
	key_third_person = "quills"
	message = "шуршит перьями."
	message_mime = "бесшумно перебирает перьями."
	message_param = "шуршит перьями, глядя на %t."
	muzzle_ignore = TRUE // This comes from the quills, not the beak.
	sound = 'modular_bluemoon/kovac_shitcode/sound/species/voxrustle.ogg' // Sound Ideas (freesfx.co.uk), as credited by Paradise.

/datum/emote/sound/vox/click
	name = "Щёлкнуть клювом"
	key = "click"
	key_third_person = "clicks"
	message = "щёлкает клювом."
	message_mime = "беззвучно щёлкает клювом."
	sound = 'modular_bluemoon/sound/emotes/vox/vox_click.ogg'

// Resolve the clip for this speaker without writing to the emote datum shared by all players.
/datum/emote/sound/get_sound(mob/living/user)
	if(isvox(user))
		var/vox_sound = get_vox_emote_sound(key)
		if(vox_sound)
			return user.mind?.miming ? null : vox_sound
	return ..()

/proc/get_vox_emote_sound(emote_key)
	switch(emote_key)
		if("chitter")
			return pick(
				'modular_bluemoon/sound/emotes/vox/vox_chitter.ogg',
				'modular_bluemoon/sound/emotes/vox/vox_chitter1.ogg',
				'modular_bluemoon/sound/emotes/vox/vox_chitter2.ogg',
			)
		if("cough")
			return pick(
				'modular_bluemoon/kovac_shitcode/sound/species/voxcough.ogg',
				'modular_bluemoon/sound/emotes/vox/vox_cough.ogg',
				'modular_bluemoon/sound/emotes/vox/vox_cough2.ogg',
			)
		if("cry")
			return 'modular_bluemoon/sound/emotes/vox/vox_cry.ogg'
		if("gasp") // Bluemoon EDIT: The supplied pack has two distinct recordings.
			return pick(
				'modular_bluemoon/sound/emotes/vox/vox_gasp.ogg',
				'modular_bluemoon/sound/emotes/vox/vox_gasp_alt.ogg',
			)
		if("hiss")
			return 'modular_bluemoon/sound/emotes/vox/vox_hiss.ogg'
		if("screech", "shriek")
			return pick_vox_scream()
		if("sigh")
			return 'modular_bluemoon/sound/emotes/vox/vox_sigh.ogg'
		if("sneeze")
			return pick('modular_bluemoon/kovac_shitcode/sound/species/voxsneeze.ogg', 'modular_bluemoon/sound/emotes/vox/vox_sneeze.ogg')
		if("snore", "yawn")
			return 'modular_bluemoon/sound/emotes/vox/vox_snore_yawn.ogg' // Both supplied files contain the same recording.
	return null

/proc/pick_vox_scream()
	return pick(
		'sound/voice/shriek1.ogg', // InspectorJ (freesound.org), CC BY 3.0.
		'modular_bluemoon/sound/emotes/vox/vox_scream3.ogg',
		'modular_bluemoon/sound/emotes/vox/vox_scream4.ogg',
	)

/proc/pick_vox_deathgasp() // Bluemoon ADD
	return pick(
		'modular_bluemoon/sound/emotes/vox/vox_deathgasp.ogg',
		'modular_bluemoon/sound/emotes/vox/vox_deathgasp_alt.ogg',
	)

/// Legacy scream/death paths play sound directly; keep the same restrictions as the shared sound-emote path.
/proc/vox_emote_audio_allowed(mob/user)
	var/datum/preferences/preferences = user.client?.prefs
	return !user.mind?.miming && !user.is_muzzled() && (!preferences || (preferences.toggles & SOUND_EMOTE))
