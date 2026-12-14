/datum/unit_test/vox_species_emotes/Run() // Bluemoon ADD
	var/mob/living/carbon/human/vox = allocate(/mob/living/carbon/human/species/mammal/vox)
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	vox.nextsoundemote = world.time - 1
	human.nextsoundemote = world.time - 1
	var/datum/emote/sound/vox/quill/quill = locate() in GLOB.emote_list["quill"]
	var/datum/emote/sound/vox/click/click = locate() in GLOB.emote_list["click"]
	TEST_ASSERT_NOTNULL(quill, "The Paradise/Bubber quill emote is registered.")
	TEST_ASSERT_NOTNULL(click, "The beak-click emote is registered.")
	for(var/datum/emote/emote as anything in list(quill, click))
		TEST_ASSERT(emote in GLOB.emote_list[emote.key_third_person], "[emote.key] has its alias registered.")
		TEST_ASSERT(emote.can_run_emote(vox, status_check = FALSE), "The panel offers [emote.key] to Vox.")
		TEST_ASSERT(!emote.can_run_emote(human, status_check = FALSE), "Non-Vox do not get [emote.key].")
		TEST_ASSERT(isfile(emote.get_sound(vox)), "[emote.key] resolves to a resource.")
	TEST_ASSERT(quill.muzzle_ignore && !click.muzzle_ignore, "A muzzle affects the beak, not the quills.")

	vox.mind_initialize()
	vox.mind.miming = TRUE
	TEST_ASSERT_NULL(quill.get_sound(vox), "The mime's quill emote has no audio.")
	TEST_ASSERT_NULL(click.get_sound(vox), "The mime's click emote has no audio.")
	TEST_ASSERT(!vox_emote_audio_allowed(vox), "Manual sound playback also respects the mime's silence.")

/datum/unit_test/vox_shared_emote_sounds/Run() // Bluemoon ADD
	var/mob/living/carbon/human/vox = allocate(/mob/living/carbon/human/species/mammal/vox)
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/emote/sound/human/hiss/hiss = allocate(/datum/emote/sound/human/hiss)
	TEST_ASSERT_EQUAL(hiss.get_sound(vox), 'modular_bluemoon/sound/emotes/vox/vox_hiss.ogg', "A Vox hisses with its own clip.")
	TEST_ASSERT_EQUAL(hiss.get_sound(human), 'modular_citadel/sound/voice/hiss.ogg', "The next speaker still gets the human hiss.")

	var/list/routes = list(
		/datum/emote/sound/human/carbon/human/cry = list('modular_bluemoon/sound/emotes/vox/vox_cry.ogg'),
		/datum/emote/sound/human/gasp = list('modular_bluemoon/sound/emotes/vox/vox_gasp.ogg', 'modular_bluemoon/sound/emotes/vox/vox_gasp_alt.ogg'),
		/datum/emote/sound/human/sigh = list('modular_bluemoon/sound/emotes/vox/vox_sigh.ogg'),
		/datum/emote/sound/human/snore = list('modular_bluemoon/sound/emotes/vox/vox_snore_yawn.ogg'),
		/datum/emote/sound/human/yawn = list('modular_bluemoon/sound/emotes/vox/vox_snore_yawn.ogg'),
	)
	for(var/emote_path in routes)
		var/datum/emote/emote = allocate(emote_path)
		TEST_ASSERT(emote.get_sound(vox) in routes[emote_path], "[emote.key] uses a Vox sound in shared playback.") // Bluemoon EDIT
		TEST_ASSERT_NULL(emote.get_sound(human), "[emote.key] does not switch a human to the Vox sound path.")

	var/datum/emote/sound/human_emote/laugh/laugh = allocate(/datum/emote/sound/human_emote/laugh)
	TEST_ASSERT_EQUAL(laugh.get_sound(vox), 'modular_bluemoon/sound/emotes/vox/vox_laugh.ogg', "Vox laugh no longer uses the quill rustle.")
	vox.laugh_override = "Felinid"
	var/list/chosen_laughs = get_laugh_sound("Felinid")
	TEST_ASSERT(laugh.get_sound(vox) in chosen_laughs, "The character's selected laugh remains usable.")
