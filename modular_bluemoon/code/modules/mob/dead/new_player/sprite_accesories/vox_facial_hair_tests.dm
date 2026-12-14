/datum/unit_test/vox_facial_hair_options/Run() // Bluemoon ADD
	var/datum/preferences/navigation_test/prefs = allocate(/datum/preferences/navigation_test)
	prefs.pref_species = new /datum/species/mammal/vox
	prefs.facial_hair_style = "Vox Mane"
	var/datum/character_setup/editor = allocate(/datum/character_setup, prefs)
	var/datum/hair_style_picker/picker = allocate(/datum/hair_style_picker)
	picker.setup_prefs(prefs, "facial", null)
	TEST_ASSERT("facial" in picker.allowed_tabs, "Vox can open the facial hair picker.")

	var/list/appearance = editor.build_appearance_data(null)
	var/list/hair_options = appearance["hairOptions"]
	var/list/vox_options = hair_options["facial"]
	var/list/vox_picker_options = picker.get_tab_full_list()
	var/list/vox_styles = list("Vox Colonel Beard", "Vox Long Mustache", "Vox Neck Quills", "Vox Quill Beard", "Vox Mane", "Vox Small Mane", "Vox Tuft")
	for(var/style in vox_styles)
		TEST_ASSERT(style in vox_options, "[style] is listed in character setup for Vox.")
		TEST_ASSERT(style in vox_picker_options, "[style] is listed in the visual picker for Vox.")
		var/datum/sprite_accessory/facial_hair/accessory = GLOB.facial_hair_styles_list[style]
		TEST_ASSERT(accessory.icon_state in icon_states(accessory.icon), "[style] has its DMI state.")

	prefs.pref_species = new /datum/species/human
	appearance = editor.build_appearance_data(null)
	hair_options = appearance["hairOptions"]
	var/list/human_options = hair_options["facial"]
	var/list/human_picker_options = picker.get_tab_full_list()
	for(var/style in vox_styles)
		TEST_ASSERT(!(style in human_options), "[style] is not offered to humans.")
		TEST_ASSERT(!(style in human_picker_options), "The picker drops [style] when the species changes.")
	TEST_ASSERT(("Shaved" in human_options) && ("Shaved" in vox_options), "Both species can still choose no facial hair.")
	TEST_ASSERT("Beard (Full)" in human_options, "The ordinary human face styles stay available.")
	TEST_ASSERT_EQUAL(appearance["facialHairStyle"], "Shaved", "A Vox style is not shown on the human character.")
	TEST_ASSERT_EQUAL(prefs.facial_hair_style, "Vox Mane", "The stored style is preserved when previewing another species.")

/datum/unit_test/vox_facial_hair_rendering/Run() // Bluemoon ADD
	var/mob/living/carbon/human/vox = allocate(/mob/living/carbon/human/species/mammal/vox)
	vox.facial_hair_style = "Vox Mane"
	var/list/editable = list()
	vox.dna.species.get_hair_overlays(vox, editable = editable, facial = TRUE)
	TEST_ASSERT_EQUAL(length(editable), 1, "The selected Vox mane produces an editable overlay.")
	var/mutable_appearance/mane = editable[1]
	TEST_ASSERT_EQUAL(mane.icon_state, "facial_vox_mane", "The worn mane uses the imported sprite.")

	var/obj/item/bodypart/head/head = vox.get_bodypart(BODY_ZONE_HEAD)
	head.update_limb(dropping_limb = TRUE)
	var/list/dropped_overlays = head.get_limb_icon(dropped = TRUE)
	for(var/mutable_appearance/overlay in dropped_overlays)
		if(overlay.icon_state == mane.icon_state)
			return
	TEST_FAIL("The detached head is missing the mane overlay.")
