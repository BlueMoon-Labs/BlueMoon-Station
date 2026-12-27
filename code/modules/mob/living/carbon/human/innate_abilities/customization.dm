/datum/action/innate/ability/humanoid_customization
	name = "Alter Form"
	check_flags = AB_CHECK_CONSCIOUS
	button_icon_state = "alter_form" //placeholder
	icon_icon = 'modular_citadel/icons/mob/actions/actions_slime.dmi'
	background_icon_state = "bg_alien"
	var/body_size_max
	var/body_size_min

/datum/action/innate/ability/humanoid_customization/Activate()
	if(iszombie_infectious(owner))
		to_chat(owner, span_warning("You zombie and can't do this!"))
		return

	if(owner.get_ability_property(INNATE_ABILITY_HUMANOID_CUSTOMIZATION, PROPERTY_CUSTOMIZATION_SILENT))
		owner.visible_message("<span class='notice'>[owner] gains a look of \
		concentration while standing perfectly still.\
			Their body seems to shift and starts getting more goo-like.</span>",
		"<span class='notice'>You focus intently on altering your body while \
		standing perfectly still...</span>")
	change_form()

///////
/////// NOTICE: This currently doens't support skin tone - if anyone wants to add this to non slimes, it's up to YOU to do this.
////// (someone should also add genital color switching, more mutant color selection)
///// maybe just make this entire thing tgui based. maybe.
///////

/datum/action/innate/ability/humanoid_customization/proc/change_form()
	var/mob/living/carbon/human/H = owner

	var/select_alteration
	if(isstartjelly(H) && H.ability_actions[INNATE_ABILITY_HUMANOID_CUSTOMIZATION] == src)
		select_alteration = slime_form_menu(H)
		if(!select_alteration || !can_alter_slime(H))
			return
	else
		select_alteration = tgui_input_list(owner, "Select what part of your form to alter", "Form Alteration", list("Body Color", "Eye Color","Hair Style", "Genitals", "Tail", "Snout", "Wings", "Markings", "Ears", "Taur body", "Penis", "Testicles", "Vagina", "Penis Length", "Размер спрайта пениса", "Breast Size", "Breast Shape", "Testicles Size", "Butt Size", "Belly Size", "Body Size", "Genital Color", "Horns", "Skin Tone (Non-Mutant)", "Gender & Lewd", "Legs"))

	if(select_alteration == "Body Color")
		var/new_color = tgui_input_color(owner, "Choose your skin color:", "Race change","#"+H.dna.features["mcolor"])
		if(new_color)
			var/temp_hsv = RGBtoHSV(new_color)
			if(ReadHSV(temp_hsv)[3] >= ReadHSV(MINIMUM_MUTANT_COLOR)[3] || !CONFIG_GET(flag/character_color_limits)) // mutantcolors must be bright //SPLURT EDIT
				H.dna.features["mcolor"] = sanitize_hexcolor(new_color, 6)
				H.update_body()
				H.update_hair()
			else
				to_chat(H, span_notice("Invalid color. Your color is not bright enough."))
	else if(select_alteration == "Eye Color")
		if(iscultist(H) && HAS_TRAIT(H, TRAIT_CULT_EYES))
			to_chat(H, span_cultlarge("\"I do not need you to hide yourself anymore, relish my gift.\""))
			return

		var/heterochromia = tgui_alert(owner, "Do you want to have heterochromia?", "Confirm Multicolors", list("Yes", "No"))
		if(isnull(heterochromia))
			return
		if(heterochromia == "Yes")
			var/new_color1 = tgui_input_color(owner, "Choose your left eye color:", "Eye Color Change","#"+H.dna?.features["left_eye_color"])
			if(new_color1)
				H.left_eye_color = sanitize_hexcolor(new_color1, 6)
			var/new_color2 = tgui_input_color(owner, "Choose your right eye color:",  "Eye Color Change","#"+H.dna?.features["right_eye_color"])
			if(new_color2)
				H.right_eye_color = sanitize_hexcolor(new_color2, 6)
		else
			var/new_eyes = tgui_input_color(owner, "Choose your eye color:", "Character Preference","#"+H.dna?.features["left_eye_color"])
			if(new_eyes)
				H.left_eye_color = sanitize_hexcolor(new_eyes, 6)
				H.right_eye_color = sanitize_hexcolor(new_eyes, 6)
		H.dna?.update_ui_block(DNA_LEFT_EYE_COLOR_BLOCK)
		H.dna?.update_ui_block(DNA_RIGHT_EYE_COLOR_BLOCK)
		H.update_body()
	else if(select_alteration == "Hair Style")
		var/list/hair_tabs = list("hair")
		if(H.gender == MALE)
			hair_tabs += "facial"
		open_live_hair_style_picker(owner, H, H, hair_tabs, CALLBACK(src, PROC_REF(apply_hair_style), H), allow_color_without_spray = TRUE)
	else if (select_alteration == "Genitals")
		var/operation = tgui_input_list(owner, "Select organ operation.", "Organ Manipulation", list("add sexual organ", "remove sexual organ"))
		switch(operation)
			if("add sexual organ")
				var/new_organ = tgui_input_list(owner, "Select sexual organ:", "Organ Manipulation", GLOB.genitals_list)
				if(!new_organ)
					return
				H.give_genital(GLOB.genitals_list[new_organ])

			if("remove sexual organ")
				var/list/organs = list()
				for(var/obj/item/organ/genital/X in H.internal_organs)
					var/obj/item/organ/I = X
					organs["[I.name] ([I.type])"] = I
				var/obj/item/O = tgui_input_list(owner, "Select sexual organ:", "Organ Manipulation", organs)
				var/obj/item/organ/genital/G = organs[O]
				if(!G)
					return
				G.forceMove(get_turf(H))
				qdel(G)
				H.update_genitals()

	else if (select_alteration == "Ears")
		var/list/snowflake_ears_list = list("Normal" = null)
		for(var/path in GLOB.mam_ears_list)
			var/datum/sprite_accessory/ears/mam_ears/instance = GLOB.mam_ears_list[path]
			if(istype(instance, /datum/sprite_accessory))
				var/datum/sprite_accessory/S = instance
				if(S.is_allowed_for(H.client.key))
					snowflake_ears_list[S.name] = path
		var/new_ears = tgui_input_list(owner, "Choose your character's ears:", "Ear Alteration", snowflake_ears_list)
		if(new_ears)
			H.dna.features["mam_ears"] = new_ears
		H.update_body()

	else if (select_alteration == "Snout")
		var/list/snowflake_snouts_list = list("Normal" = null)
		for(var/path in GLOB.mam_snouts_list)
			var/datum/sprite_accessory/snouts/mam_snouts/instance = GLOB.mam_snouts_list[path]
			if(istype(instance, /datum/sprite_accessory))
				var/datum/sprite_accessory/S = instance
				if(S.is_allowed_for(H.client.key))
					snowflake_snouts_list[S.name] = path
		var/new_snout = tgui_input_list(owner, "Choose your character's face:", "Face Alteration", snowflake_snouts_list)
		if(new_snout)
			H.dna.features["mam_snouts"] = new_snout
		H.update_body()

	else if (select_alteration == "Wings")
		var/new_color = tgui_input_color(owner, "Choose your wing color:", "Race change","#"+H.dna.features["wings_color"])
		if(new_color)
			H.dna.features["wings_color"] = sanitize_hexcolor(new_color, 6)
			H.update_body()
			H.update_hair()
		var/list/snowflake_wings_list = list("Normal" = null)
		for(var/path in GLOB.deco_wings_list)
			var/datum/sprite_accessory/deco_wings/instance = GLOB.deco_wings_list[path]
			if(istype(instance, /datum/sprite_accessory))
				var/datum/sprite_accessory/S = instance
				if(S.is_allowed_for(H.client.key))
					snowflake_wings_list[S.name] = path
		var/new_wings = tgui_input_list(owner, "Choose your character's wings:", "Wing Alteration", snowflake_wings_list)
		if(new_wings)
			H.dna.features["deco_wings"] = new_wings
		H.update_body()

	else if (select_alteration == "Markings")
		var/list/snowflake_markings_list = list("None")
		for(var/path in GLOB.mam_body_markings_list)
			var/datum/sprite_accessory/mam_body_markings/instance = GLOB.mam_body_markings_list[path]
			if(istype(instance, /datum/sprite_accessory))
				var/datum/sprite_accessory/S = instance
				if(S.is_allowed_for(H.client.key))
					snowflake_markings_list[S.name] = path
		var/new_mam_body_markings = tgui_input_list(H, "Choose your character's body markings:", "Marking Alteration", snowflake_markings_list)
		if(new_mam_body_markings)
			H.dna.features["mam_body_markings"] = new_mam_body_markings
		for(var/X in H.bodyparts) //propagates the markings changes
			var/obj/item/bodypart/BP = X
			BP.update_limb(FALSE, H)
		H.update_body()

	else if (select_alteration == "Tail")
		if(HAS_TRAIT(H, TRAIT_NAGA_ANATOMY))
			to_chat(H, span_warning("Опорный хвост нельзя заменить декоративным. Выберите другой вариант тела Naga."))
			return
		var/list/snowflake_tails_list = list("Normal" = null)
		for(var/path in GLOB.mam_tails_list)
			var/datum/sprite_accessory/tails/mam_tails/instance = GLOB.mam_tails_list[path]
			if(istype(instance, /datum/sprite_accessory))
				var/datum/sprite_accessory/S = instance
				if(S.is_allowed_for(H.client.key))
					snowflake_tails_list[S.name] = path
		var/new_tail = tgui_input_list(owner, "Choose your character's Tail(s):", "Tail Alteration", snowflake_tails_list)
		if(new_tail)
			if(QDELETED(H) || HAS_TRAIT(H, TRAIT_NAGA_ANATOMY))
				return
			H.dna.features["mam_tail"] = new_tail
			if(new_tail != "None")
				H.dna.features["taur"] = "None"
		H.update_body()

	else if (select_alteration == "Taur body")
		var/list/snowflake_taur_list = list("Normal" = null)
		if(HAS_TRAIT(H, TRAIT_NAGA_ANATOMY))
			snowflake_taur_list = list()
		for(var/path in GLOB.taur_list)
			var/datum/sprite_accessory/taur/instance = GLOB.taur_list[path]
			if(HAS_TRAIT(H, TRAIT_NAGA_ANATOMY) && !istype(instance, /datum/sprite_accessory/taur/naga))
				continue
			if(istype(instance, /datum/sprite_accessory))
				var/datum/sprite_accessory/S = instance
				if(S.ignore)
					continue
				if(S.is_allowed_for(H.client.key))
					snowflake_taur_list[S.name] = path
		var/new_taur = tgui_input_list(owner, "Выберите вариант таврического тела:", "Изменение тела", snowflake_taur_list)
		if(new_taur)
			if(QDELETED(H) || (HAS_TRAIT(H, TRAIT_NAGA_ANATOMY) && !istype(GLOB.taur_list[new_taur], /datum/sprite_accessory/taur/naga)))
				return
			H.dna.features["taur"] = new_taur
			if(new_taur != "None")
				H.dna.features["mam_tail"] = "None"
		H.update_body()

	else if (select_alteration == "Penis")
		for(var/obj/item/organ/genital/penis/X in H.internal_organs)
			qdel(X)
		var/new_shape = tgui_input_list(owner, "Choose your character's dong", "Genital Alteration", GLOB.cock_shapes_list)
		if(new_shape)
			H.dna.features["cock_shape"] = new_shape
		H.update_genitals()
		H.give_genital(/obj/item/organ/genital/penis)
		H.apply_overlay()

	else if (select_alteration == "Testicles")
		for(var/obj/item/organ/genital/testicles/X in H.internal_organs)
			qdel(X)
		var/new_shape = tgui_input_list(owner, "Choose your character's testicles", "Genital Alteration", GLOB.balls_shapes_list)
		if(new_shape)
			H.dna.features["balls_shape"] = new_shape
		H.update_genitals()
		H.give_genital(/obj/item/organ/genital/testicles)
		H.apply_overlay()


	else if (select_alteration == "Vagina")
		for(var/obj/item/organ/genital/vagina/X in H.internal_organs)
			qdel(X)
		var/new_shape = tgui_input_list(owner, "Choose your character's pussy", "Genital Alteration", GLOB.vagina_shapes_list)
		if(new_shape)
			H.dna.features["vag_shape"] = new_shape
		H.update_genitals()
		H.give_genital(/obj/item/organ/genital/womb)
		H.give_genital(/obj/item/organ/genital/vagina)
		H.apply_overlay()

	else if (select_alteration == "Penis Length")
		for(var/obj/item/organ/genital/penis/X in H.internal_organs)
			qdel(X)
		var/min_D = CONFIG_GET(number/penis_min_inches_prefs)
		var/max_D = CONFIG_GET(number/penis_max_inches_prefs)
		var/new_length = tgui_input_number(owner, "Penis length in centimeters:\n([min_D]-[max_D])", "Genital Alteration", H.dna.features["cock_length"], max_D, min_D)
		if(new_length)
			H.dna.features["cock_length"] = clamp(round(new_length), min_D, max_D)
		H.update_genitals()
		H.apply_overlay()
		H.give_genital(/obj/item/organ/genital/penis)

	else if(select_alteration == "Размер спрайта пениса")
		change_penis_sprite_size(H)

	else if (select_alteration == "Breast Size")
		for(var/obj/item/organ/genital/breasts/X in H.internal_organs)
			qdel(X)
		var/new_size = tgui_input_list(owner, "Breast Size", "Genital Alteration", CONFIG_GET(keyed_list/breasts_cups_prefs))
		if(new_size)
			H.dna.features["breasts_size"] = new_size
		H.update_genitals()
		H.apply_overlay()
		H.give_genital(/obj/item/organ/genital/breasts)

	else if (select_alteration == "Breast Shape")
		for(var/obj/item/organ/genital/breasts/X in H.internal_organs)
			qdel(X)
		var/new_shape = tgui_input_list(owner, "Breast Shape", "Genital Alteration", GLOB.breasts_shapes_list)
		if(new_shape)
			H.dna.features["breasts_shape"] = new_shape
		H.update_genitals()
		H.apply_overlay()
		H.give_genital(/obj/item/organ/genital/breasts)

	else if (select_alteration == "Testicles Size")
		var/min_B = BALLS_SIZE_MIN
		var/max_B = BALLS_SIZE_NEW_MAX
		var/new_size = tgui_input_number(owner, "Testicles size:\n([min_B]-[max_B])", "Genital Alteration", H.dna.features["balls_size"], max_B, min_B)
		if(new_size)
			H.dna.features["balls_size"] = clamp(round(new_size), min_B, max_B)
			var/obj/item/organ/genital/testicles/T = H.getorganslot(ORGAN_SLOT_TESTICLES)
			if(T)
				T.size = H.dna.features["balls_size"]
				T.update_size()
				T.update_appearance()
			H.update_genitals()
			H.apply_overlay()


/// SPLURT EDIT START
	else if (select_alteration == "Butt Size")
		for(var/obj/item/organ/genital/butt/X in H.internal_organs)
			qdel(X)
		var/min_B = CONFIG_GET(number/butt_min_size_prefs)
		var/max_B = CONFIG_GET(number/butt_max_size_prefs)
		var/new_length = tgui_input_number(owner, "Butt size:\n([min_B]-[max_B])", "Genital Alteration", H.dna.features["butt_size"], max_B, min_B)
		if(new_length)
			H.dna.features["butt_size"] = clamp(round(new_length), min_B, max_B)
		H.update_genitals()
		H.apply_overlay()
		H.give_genital(/obj/item/organ/genital/butt)

	else if (select_alteration == "Belly Size")
		for(var/obj/item/organ/genital/belly/X in H.internal_organs)
			qdel(X)
		var/min_belly = CONFIG_GET(number/belly_min_size_prefs)
		var/max_belly = CONFIG_GET(number/belly_max_size_prefs)
		var/new_length = tgui_input_number(owner, "Belly size:\n([min_belly]-[max_belly])", "Genital Alteration", H.dna.features["belly_size"], max_belly, min_belly)
		if(new_length)
			H.dna.features["belly_size"] = clamp(round(new_length), min_belly, max_belly)
		H.update_genitals()
		H.apply_overlay()
		H.give_genital(/obj/item/organ/genital/belly)

	//BLUEMOON CHANGE изменение размера требует время, сколько слишком сильно отличается в особенностях механик от сплюрта, как и в тематике сервера, чтобы давать возможность его так легко изменять
	else if (select_alteration == "Body Size")
		// Check if the user has the size_normalized component attached, to avoid body size accumulation bug
		var/datum/component/size_normalized = H.GetComponent(/datum/component/size_normalized)
		if (size_normalized)
			to_chat(owner, span_warning("The normalizer prevents you from adjusting your entire body's size."))
			return
		else
			if(!body_size_max) body_size_max = CONFIG_GET(number/body_size_max)
			if(!body_size_min) body_size_min = CONFIG_GET(number/body_size_min)
			var/owner_size = get_size(H)
			// Дефолт обязательно клампить: у персонажа размер может быть вне текущих границ
			// конфига (в прод-раунде 9834 - 350% при максимуме 200), а tgui_input_number на
			// default > max делает CRASH, и абилка просто не открывается.
			var/current_body_size = clamp(H.dna.features["body_size"] * 100, body_size_min * 100, body_size_max * 100)
			var/new_body_size = tgui_input_number(owner, "Choose your desired sprite size: ([body_size_min * 100]-[body_size_max * 100]%)\nWarning: This may make your character look distorted. Additionally, any size affects speed and max health", "Character Preference", \
																								current_body_size, body_size_max*100, body_size_min * 100)
			if(new_body_size)
				var/chosen_size = clamp(new_body_size * 0.01, body_size_min, body_size_max)
				var/diff = abs(chosen_size - owner_size)
				if(diff)
					var/time_to_use = diff * 40 //10 секунд на 25% размера
					to_chat(H, span_warning("You need [time_to_use] seconds to change own size."))
					if(do_after(owner, time_to_use SECONDS, target = owner))
						H.update_size(chosen_size)
	//BLUEMOON CHANGE END

	else if (select_alteration == "Genital Color")
		var/genital_part = tgui_input_list(owner, "Select what part of your genitals to alter", "Genital Color", list("Penis", "Butt", "Balls", "Anus", "Vagina", "Breasts", "Belly", "Toggle genitals using skintone"))
		if(genital_part == "Toggle genitals using skintone")
			var/use_skintone = tgui_alert(owner, "Do you want to use your skin tone for all genitals? (Only works for Species that support Skin Tones)", "Genital Color", list("Yes", "No"))
			if(!isnull(use_skintone))
				H.dna.features["genitals_use_skintone"] = use_skintone == "Yes"
		else
			var/hex_color = null
			if (genital_part == "Penis")
				hex_color = tgui_input_color(owner, "Choose your " + "penis" + " color:", "Genital Color", "#" + H.dna.features["cock_color"])
				genital_part = "cock"
			else if (genital_part == "Vagina")
				hex_color = tgui_input_color(owner, "Choose your " + "vagina" + " color:", "Genital Color", "#" + H.dna.features["vag_color"])
				genital_part = "vag"
			else if (genital_part == "Balls")
				hex_color = tgui_input_color(owner, "Choose your " + "balls" + " color:", "Genital Color", "#" + H.dna.features["balls_color"])
				genital_part = "balls"
			else if (genital_part == "Breasts")
				hex_color = tgui_input_color(owner, "Choose your " + "breasts" + " color:", "Genital Color", "#" + H.dna.features["breasts_color"])
				genital_part = "breasts"
			else if (genital_part == "Butt")
				hex_color = tgui_input_color(owner, "Choose your " + "butt" + " color:", "Genital Color", "#" + H.dna.features["butt_color"])
				genital_part = "butt"
			else if (genital_part == "Anus")
				hex_color = tgui_input_color(owner, "Choose your " + "anus" + " color:", "Genital Color", "#" + H.dna.features["anus_color"])
				genital_part = "anus"
			else if (genital_part == "Belly")
				hex_color = tgui_input_color(owner, "Choose your " + "belly" + " color:", "Genital Color", "#" + H.dna.features["belly_color"])
				genital_part = "belly"

			if (hex_color)
				H.dna.features[genital_part + "_color"] = sanitize_hexcolor(hex_color, 6)
				H.dna.features["genitals_use_skintone"] = FALSE

		H.update_genitals()

	else if (select_alteration == "Horns")
		var/new_horns = tgui_input_list(owner, "Choose your character's horns:", "Character Preference", GLOB.horns_list)
		if(new_horns)
			H.dna.features["horns"] = new_horns

		var/new_horn_color = tgui_input_color(owner, "Choose your character's horn color:", "Character Preference", "#" + H.dna.features["horns_color"])
		if(new_horn_color)
			if (new_horn_color == "#000000" && H.dna.features["horns_color"] != "85615A")
				H.dna.features["horns_color"] = "85615A"
			else
				H.dna.features["horns_color"] = sanitize_hexcolor(new_horn_color, 6)

			H.update_body()

	else if(select_alteration == "Skin Tone (Non-Mutant)") // Skin tone, different than mutant color
		var/list/choices = GLOB.skin_tones - GLOB.nonstandard_skin_tones
		if(CONFIG_GET(flag/allow_custom_skintones))
			choices += "custom"
		var/new_s_tone = tgui_input_list(owner, "Choose your character's skin tone: (This is different than the Body Color option, which changes your character's mutant colors)", "Character Preference", choices)
		if(new_s_tone)
			if(new_s_tone == "custom")
				var/default = H.skin_tone
				var/custom_tone = tgui_input_color(owner, "Choose your character's skin tone: (This is different than the Body Color option, which changes your character's mutant colors)", "Character Preference", default)
				if(custom_tone)
					var/temp_hsv = RGBtoHSV(custom_tone)
					if(ReadHSV(temp_hsv)[3] < ReadHSV("#333333")[3] && CONFIG_GET(flag/character_color_limits)) // rgb(50,50,50) //SPLURT EDIT
						to_chat(owner,span_danger("Invalid color. Your color is not bright enough."))
					else
						H.skin_tone = custom_tone
			else
				H.skin_tone = new_s_tone
			H.update_body()

	else if (select_alteration == "Gender & Lewd")
		var/lewd_selection = tgui_alert(owner, "Select what aspect of gender and lewd preferences to alter", "Gender & Lewd", list("Gender", "Body Model"))
		if(lewd_selection == "Gender")
			var/new_gender = tgui_input_list(owner, "Select your gender:", "Gender Selection", list("Male", "Female", "Non-binary", "Object"))
			if(new_gender)
				switch(new_gender)
					if("Male")
						H.gender = MALE
					if("Female")
						H.gender = FEMALE
					if("Non-binary")
						H.gender = PLURAL
					if("Object")
						H.gender = NEUTER
		else if(lewd_selection == "Body Model")
			var/new_body_model = tgui_alert(owner, "Select your body model:", "Body Model Selection", list("Masculine", "Feminine"))
			if(new_body_model)
				H.dna.features["body_model"] = new_body_model == "Masculine" ? MALE : FEMALE
				H.update_body()

	else if (select_alteration == "Legs")
		var/leg_choice = tgui_alert(owner, "Choose your character's leg type:", "Leg Type Alteration", list("Plantigrade", "Digitigrade"))
		if(leg_choice)
			switch(leg_choice)
				if("Plantigrade")
					H.dna.features["legs"] = "Plantigrade"
					H.dna.species.mutant_bodyparts["legs"] = "Plantigrade"
					H.Digitigrade_Leg_Swap(TRUE)
				if("Digitigrade")
					H.dna.features["legs"] = "Digitigrade"
					H.dna.species.mutant_bodyparts["legs"] = "Digitigrade"
					H.Digitigrade_Leg_Swap(FALSE)
			H.update_body()

/// SPLURT EDIT END

/datum/action/innate/ability/humanoid_customization/proc/change_penis_sprite_size(mob/living/carbon/human/H)
	if(QDELETED(H) || owner != H || !H.client || !H.dna || !IsAvailable(silent = TRUE) || iszombie_infectious(H))
		return
	var/obj/item/organ/genital/penis/penis = H.getorganslot(ORGAN_SLOT_PENIS)
	if(!penis)
		to_chat(H, span_warning("У вас нет пениса."))
		return

	var/datum/weakref/penis_ref = WEAKREF(penis)
	var/dynamic_size = penis.dynamic_size
	var/feature = "cock_sprite_size"
	var/current_size = penis.sprite_size
	var/aroused
	if(dynamic_size)
		penis = null
		var/state = tgui_alert(H, "Для какого состояния изменить размер спрайта?", "Изменение тела", list("Спокойное", "Возбуждённое"))
		penis = penis_ref.resolve()
		if(!state || QDELETED(H) || owner != H || !H.client || !H.dna || penis?.owner != H || !penis.dynamic_size)
			return
		if(state == "Возбуждённое")
			aroused = TRUE
			feature = "cock_erect_sprite_size"
			current_size = penis.erect_sprite_size
		else
			aroused = FALSE
			feature = "cock_flaccid_sprite_size"
			current_size = penis.flaccid_sprite_size

	var/list/profile = penis.get_sprite_size_profile(aroused)
	var/list/size_labels = profile["size_labels"]
	var/default_size = size_labels[current_size] || COCK_SPRITE_SIZE_AUTO
	penis = null
	var/new_size = tgui_input_list(H, "Выберите размер спрайта пениса.", "Изменение тела", profile["options"], default_size)
	penis = penis_ref.resolve()
	if(isnull(new_size) || QDELETED(H) || owner != H || !H.client || !H.dna || penis?.owner != H || penis.dynamic_size != dynamic_size || !IsAvailable(silent = TRUE) || iszombie_infectious(H))
		return
	profile = penis.get_sprite_size_profile(aroused)
	if(!(new_size in profile["options"]))
		return

	H.dna.features[feature] = new_size
	penis.get_sprite_size_features(H.dna.features)
	penis.update_appearance()
	H.update_genitals()

/datum/action/innate/ability/humanoid_customization/proc/apply_hair_style(mob/living/carbon/human/H, new_style, tab)
	if(owner != H || !IsAvailable() || iszombie_infectious(H))
		return FALSE
	if(tab == "facial")
		if(H.gender != MALE)
			return FALSE
		H.facial_hair_style = new_style
	else
		H.hair_style = new_style
	if(H.gender != MALE)
		H.facial_hair_style = "Shaved"
	H.update_hair()
	return TRUE
