GLOBAL_DATUM(dna_for_copying, /datum/dna)

/////////////////////////// DNA DATUM
/datum/dna
	var/unique_enzymes
	var/uni_identity
	var/blood_type
	var/datum/species/species = new /datum/species/human //The type of mutant race the player is if applicable (i.e. potato-man)
	var/list/features = list("FFF", "body_size" = RESIZE_DEFAULT_SIZE) //first value is mutant color
	var/real_name //Stores the real name of the person who originally got this dna datum. Used primarely for changelings,
	var/nameless = FALSE
	var/custom_species	//siiiiigh I guess this is important
	var/custom_species_lore // BLUEMOON EDIT - привязка лора кастомных рас к ДНК
	var/list/mutations = list()   //All mutations are from now on here
	var/list/temporary_mutations = list() //Temporary changes to the UE
	var/list/previous = list() //For temporary name/ui/ue/blood_type modifications
	var/mob/living/holder
	var/delete_species = TRUE //Set to FALSE when a body is scanned by a cloner to fix #38875
	var/mutation_index[DNA_MUTATION_BLOCKS] //List of which mutations this carbon has and its assigned block
	var/default_mutation_genes[DNA_MUTATION_BLOCKS] //List of the default genes from this mutation to allow DNA Scanner highlighting
	var/stability = 100
	var/scrambled = FALSE //Did we take something like mutagen? In that case we cant get our genes scanned to instantly cheese all the powers.
	var/skin_tone_override //because custom skin tones are not found in the skin_tones global list.
	// BLUEMOON EDIT START - привязка флавора к ДНК
	var/flavor_text
	var/naked_flavor_text
	var/ooc_notes // hate this
	var/list/headshot_links = list()
	// BLUEMOON EDIT END
	var/list/headshot_naked_links = list() // BLUEMOON ADD
	// Во время снятия вид ещё записан в ДНК. Повторный выход снял бы те же эффекты дважды.
	var/losing_species = FALSE

/datum/dna/New(mob/living/new_holder)
	if(istype(new_holder))
		holder = new_holder

/datum/dna/Destroy()
	if(iscarbon(holder))
		var/mob/living/carbon/cholder = holder
		// We do this because a lot of stuff keeps references on species, for some reason.
		if(!losing_species)
			species.on_species_loss(holder)
		if(cholder.dna == src)
			cholder.dna = null
	holder = null

	if(delete_species)
		QDEL_NULL(species)
	else
		species = null

	mutations.Cut()					//This only references mutations, just dereference.
	temporary_mutations.Cut()		//^
	previous.Cut()					//^

	return ..()

// Переносит ДНК и доступную внешность владельца; бельё копируется только по запросу вызывающего.
/datum/dna/proc/transfer_identity(mob/living/carbon/destination, transfer_SE = 0, copy_clothing = FALSE)
	if(!istype(destination) || QDELETED(destination) || QDELETED(destination.dna) || QDELETED(species))
		return FALSE
	var/datum/dna/target = destination.dna
	if(target == src)
		return TRUE
	var/datum/species/previous = target.species
	var/datum/species/source_species = species
	var/list/old_features = target.features
	var/old_size = old_features["body_size"]
	// Схема конечностей зависит от признаков. При запрете возвращаем исходный список целиком.
	var/list/incoming = features.Copy()
	var/old_enzymes = target.unique_enzymes
	var/old_identity = target.uni_identity
	var/old_blood = target.blood_type
	var/old_tone = target.skin_tone_override
	target.features = incoming
	target.unique_enzymes = unique_enzymes
	target.uni_identity = uni_identity
	target.blood_type = blood_type
	target.skin_tone_override = skin_tone_override
	if(!destination.set_species(source_species.type, icon_update = FALSE))
		if(!QDELETED(target) && target.species == previous && target.features == incoming)
			target.features = old_features
			target.unique_enzymes = old_enzymes
			target.uni_identity = old_identity
			target.blood_type = old_blood
			target.skin_tone_override = old_tone
		return FALSE
	if(QDELETED(src) || QDELETED(source_species) || source_species != species || QDELETED(destination) || QDELETED(target) || destination.dna != target || target.species?.type != source_species.type)
		return FALSE
	var/datum/species/installed = target.species
	destination.dna.species.say_mod = species.say_mod
	destination.dna.species.exotic_blood_color = species.exotic_blood_color //it can change from the default value
	destination.dna.species.exotic_blood_blend_mode = species.exotic_blood_blend_mode
	destination.dna.species.eye_type = species.eye_type
	destination.dna.species.mutant_bodyparts["limbs_id"] = species.mutant_bodyparts["limbs_id"]
	destination.dna.real_name = real_name
	destination.dna.nameless = nameless
	destination.dna.custom_species = custom_species
	destination.dna.custom_species_lore = custom_species_lore // BLUEMOON EDIT - привязка лора рас к ДНК
	destination.dna.temporary_mutations = temporary_mutations.Copy()
	if(destination.client)
		SSquirks.AssignQuirks(destination, destination.client, TRUE, TRUE, null, FALSE, destination)
		if(QDELETED(src) || !installed.is_active_on(destination) || destination.dna != target)
			return FALSE
	if(ishuman(destination))
		var/mob/living/carbon/human/H = destination
		SEND_SIGNAL(H, COMSIG_HUMAN_BODY_FORM_CHANGED, TRUE)
		if(QDELETED(src) || !installed.is_active_on(H) || H.dna != target)
			return FALSE
		H.update_sprite_height()
		H.give_genitals(TRUE)//This gives the body the genitals of this DNA. Used for any transformations based on DNA
		if(ishuman(holder) && !QDELETED(holder))
			var/mob/living/carbon/human/source = holder
			H.gender = source.gender
			H.skin_tone = source.skin_tone
			H.hair_style = source.hair_style
			H.hair_color = source.hair_color
			H.facial_hair_style = source.facial_hair_style
			H.facial_hair_color = source.facial_hair_color
			H.left_eye_color = source.left_eye_color
			H.right_eye_color = source.right_eye_color
			H.grad_style = source.grad_style
			H.grad_color = source.grad_color
			H.lip_style = source.lip_style
			H.lip_color = source.lip_color
			H.nail_style = source.nail_style
			H.nail_color = source.nail_color
			var/obj/item/organ/eyes/eyes = H.getorgan(/obj/item/organ/eyes)
			if(eyes)
				if(!initial(eyes.left_eye_color))
					eyes.left_eye_color = source.left_eye_color
				if(!initial(eyes.right_eye_color))
					eyes.right_eye_color = source.right_eye_color
				eyes.old_left_eye_color = source.left_eye_color
				eyes.old_right_eye_color = source.right_eye_color
			if(copy_clothing)
				source.copy_clothing_prefs(H)
				H.undie_color = source.undie_color
				H.shirt_color = source.shirt_color
				H.socks_color = source.socks_color
		// BLUEMOON EDIT START - привязка флавора к ДНК
		destination.dna.flavor_text = flavor_text
		destination.dna.naked_flavor_text = naked_flavor_text
		destination.dna.ooc_notes = ooc_notes
		destination.dna.headshot_links = headshot_links.Copy()
		// BLUEMOON EDIT END
		destination.dna.headshot_naked_links = headshot_naked_links.Copy() // BLUEMOON ADD
	if(transfer_SE)
		target.mutation_index = mutation_index.Copy()
		target.default_mutation_genes = default_mutation_genes.Copy()

	destination.update_size(get_size(destination), old_size)

	SEND_SIGNAL(destination, COMSIG_CARBON_IDENTITY_TRANSFERRED_TO, src, transfer_SE)
	return !QDELETED(src) && installed.is_active_on(destination) && destination.dna == target

/datum/dna/proc/copy_dna(datum/dna/new_dna)
	// Снимок получает отдельный вид. На теле сохраняем экземпляр с действующими подписками.
	var/mob/living/carbon/body = new_dna.holder
	var/attached = istype(body) && body.dna == new_dna
	if(attached && new_dna.species?.type != species.type)
		body.set_species(species.type, icon_update = FALSE)
		if(QDELETED(body) || QDELETED(new_dna) || body.dna != new_dna || new_dna.species?.type != species.type)
			return FALSE
	new_dna.unique_enzymes = unique_enzymes
	new_dna.mutation_index = mutation_index
	new_dna.default_mutation_genes = default_mutation_genes
	new_dna.uni_identity = uni_identity
	new_dna.blood_type = blood_type
	new_dna.skin_tone_override = skin_tone_override
	new_dna.features = features.Copy()
	if(!attached)
		new_dna.species = new species.type
	new_dna.species.say_mod = species.say_mod
	new_dna.species.exotic_blood_color = species.exotic_blood_color //it can change from the default value
	new_dna.species.exotic_blood_blend_mode = species.exotic_blood_blend_mode
	new_dna.species.eye_type = species.eye_type
	new_dna.species.limbs_id = species.limbs_id || species.id
	new_dna.species.mutant_bodyparts["limbs_id"] = species.mutant_bodyparts["limbs_id"]
	new_dna.real_name = real_name
	new_dna.nameless = nameless
	new_dna.custom_species = custom_species
	new_dna.custom_species_lore = custom_species_lore // BLUEMOON EDIT - привязка лора рас к ДНК
	new_dna.mutations = mutations.Copy()
	// BLUEMOON EDIT START - привязка флавора к ДНК
	new_dna.flavor_text = flavor_text
	new_dna.naked_flavor_text = naked_flavor_text
	new_dna.ooc_notes = ooc_notes
	new_dna.headshot_links = headshot_links.Copy()
	// BLUEMOON EDIT END
	new_dna.headshot_naked_links = headshot_naked_links.Copy()
	if(attached && ishuman(body))
		var/mob/living/carbon/human/human = body
		human.sync_innate_features()
	return TRUE

//See mutation.dm for what 'class' does. 'time' is time till it removes itself in decimals. 0 for no timer
/datum/dna/proc/add_mutation(mutation, class = MUT_OTHER, time)
	// MUT_OTHER используется и для способностей профессий и модулей MOD без изменения генов.
	if(holder && (class != MUT_OTHER || time) && HAS_TRAIT(holder, TRAIT_GENELESS))
		return
	var/mutation_type = mutation
	if(istype(mutation, /datum/mutation/human))
		var/datum/mutation/human/HM = mutation
		mutation_type = HM.type
	if(get_mutation(mutation_type))
		return
	return force_give(new mutation_type (class, time, copymut = mutation))

/datum/dna/proc/remove_mutation(mutation_type)
	return force_lose(get_mutation(mutation_type))

/datum/dna/proc/check_mutation(mutation_type)
	return get_mutation(mutation_type)

// BLUEMOON ADD Знаете что? Я не понимаю почему нельзя было это сделать и не трюхать мозг
/mob/living/proc/check_mutation(mutation_type)
	return FALSE

/mob/living/carbon/check_mutation(mutation_type)
	if(dna)
		return dna.check_mutation(mutation_type)
// BLUEMOON ADD END

/datum/dna/proc/remove_all_mutations(list/classes = list(MUT_NORMAL, MUT_EXTRA, MUT_OTHER), mutadone = FALSE)
	if(mutadone && holder && HAS_TRAIT(holder, TRAIT_GENELESS))
		return
	remove_mutation_group(mutations, classes, mutadone)
	scrambled = FALSE

/datum/dna/proc/remove_mutation_group(list/group, list/classes = list(MUT_NORMAL, MUT_EXTRA, MUT_OTHER), mutadone = FALSE)
	if(!group)
		return
	for(var/datum/mutation/human/HM in group)
		if((HM.class in classes) && !(HM.mutadone_proof && mutadone))
			force_lose(HM)

/datum/dna/proc/generate_uni_identity()
	. = ""
	var/list/L = new /list(DNA_UNI_IDENTITY_BLOCKS)

	switch(holder.gender)
		if(MALE)
			L[DNA_GENDER_BLOCK] = construct_block(G_MALE, 4)
		if(FEMALE)
			L[DNA_GENDER_BLOCK] = construct_block(G_FEMALE, 4)
		if(PLURAL)
			L[DNA_GENDER_BLOCK] = construct_block(G_PLURAL, 4)
		else
			L[DNA_GENDER_BLOCK] = construct_block(G_NEUTER, 4)
	if(ishuman(holder))
		var/mob/living/carbon/human/H = holder
		if(!GLOB.hair_styles_list.len)
			init_sprite_accessory_subtypes(/datum/sprite_accessory/hair,GLOB.hair_styles_list, GLOB.hair_styles_male_list, GLOB.hair_styles_female_list)
		L[DNA_HAIR_STYLE_BLOCK] = construct_block(GLOB.hair_styles_list.Find(H.hair_style), GLOB.hair_styles_list.len)
		L[DNA_HAIR_COLOR_BLOCK] = sanitize_hexcolor(H.hair_color)
		if(!GLOB.facial_hair_styles_list.len)
			init_sprite_accessory_subtypes(/datum/sprite_accessory/facial_hair, GLOB.facial_hair_styles_list, GLOB.facial_hair_styles_male_list, GLOB.facial_hair_styles_female_list)
		L[DNA_FACIAL_HAIR_STYLE_BLOCK] = construct_block(GLOB.facial_hair_styles_list.Find(H.facial_hair_style), GLOB.facial_hair_styles_list.len)
		L[DNA_FACIAL_HAIR_COLOR_BLOCK] = sanitize_hexcolor(H.facial_hair_color)
		L[DNA_SKIN_TONE_BLOCK] = construct_block(GLOB.skin_tones.Find(H.skin_tone), GLOB.skin_tones.len)
		L[DNA_LEFT_EYE_COLOR_BLOCK] = sanitize_hexcolor(H.left_eye_color)
		L[DNA_RIGHT_EYE_COLOR_BLOCK] = sanitize_hexcolor(H.right_eye_color)
		L[DNA_COLOR_ONE_BLOCK] = sanitize_hexcolor(features["mcolor"])
		L[DNA_COLOR_TWO_BLOCK] = sanitize_hexcolor(features["mcolor2"])
		L[DNA_COLOR_THREE_BLOCK] = sanitize_hexcolor(features["mcolor3"])
		if(!GLOB.mam_tails_list.len)
			init_sprite_accessory_subtypes(/datum/sprite_accessory/tails/mam_tails, GLOB.mam_tails_list)
		L[DNA_MUTANTTAIL_BLOCK] = construct_block(GLOB.mam_tails_list.Find(features["mam_tail"]), GLOB.mam_tails_list.len)
		if(!GLOB.mam_ears_list.len)
			init_sprite_accessory_subtypes(/datum/sprite_accessory/ears/mam_ears, GLOB.mam_ears_list)
		L[DNA_MUTANTEAR_BLOCK] = construct_block(GLOB.mam_ears_list.Find(features["mam_ears"]), GLOB.mam_ears_list.len)
		if(!GLOB.mam_body_markings_list.len)
			init_sprite_accessory_subtypes(/datum/sprite_accessory/mam_body_markings, GLOB.mam_body_markings_list)
		L[DNA_MUTANTMARKING_BLOCK] = construct_block(GLOB.mam_body_markings_list.Find(features["mam_body_markings"]), GLOB.mam_body_markings_list.len)
		if(!GLOB.taur_list.len)
			init_sprite_accessory_subtypes(/datum/sprite_accessory/taur, GLOB.taur_list)
		L[DNA_TAUR_BLOCK] = construct_block(GLOB.taur_list.Find(features["taur"]), GLOB.taur_list.len)
		L[DNA_BARK_SOUND_BLOCK] = construct_block(GLOB.bark_list.Find(H.vocal_bark_id), GLOB.bark_list.len)
		L[DNA_BARK_SPEED_BLOCK] = construct_block(H.vocal_speed * 4, 16)
		L[DNA_BARK_PITCH_BLOCK] = construct_block(H.vocal_pitch * 30, 48)
		L[DNA_BARK_VARIANCE_BLOCK] = construct_block(H.vocal_pitch_range * 48, 48)

	for(var/i=1, i<=DNA_UNI_IDENTITY_BLOCKS, i++)
		if(L[i])
			. += L[i]
		else
			. += random_string(DNA_BLOCK_SIZE,GLOB.hex_characters)
	return .

/datum/dna/proc/generate_dna_blocks()
	var/list/mutations_temp = GLOB.good_mutations + GLOB.bad_mutations + GLOB.not_good_mutations
	if(species && species.inert_mutation)
		var/bonus = GET_INITIALIZED_MUTATION(species.inert_mutation)
		if(bonus)
			mutations_temp += bonus
	if(!LAZYLEN(mutations_temp))
		return
	mutation_index.Cut()
	default_mutation_genes.Cut()
	shuffle_inplace(mutations_temp)
	if(ismonkey(holder))
		mutations |= new RACEMUT(MUT_NORMAL)
		mutation_index[RACEMUT] = GET_SEQUENCE(RACEMUT)
	else
		mutation_index[RACEMUT] = create_sequence(RACEMUT, FALSE)
	default_mutation_genes[RACEMUT] = mutation_index[RACEMUT]
	for(var/i in 2 to DNA_MUTATION_BLOCKS)
		var/datum/mutation/human/M = mutations_temp[i]
		mutation_index[M.type] = create_sequence(M.type, FALSE, M.difficulty)
		default_mutation_genes[M.type] = mutation_index[M.type]
	shuffle_inplace(mutation_index)

//Used to generate original gene sequences for every mutation
/proc/generate_gene_sequence(length=4)
	var/static/list/active_sequences = list("AT","TA","GC","CG")
	var/sequence
	for(var/i in 1 to length*DNA_SEQUENCE_LENGTH)
		sequence += pick(active_sequences)
	return sequence

//Used to create a chipped gene sequence
/proc/create_sequence(mutation, active, difficulty)
	if(!difficulty)
		var/datum/mutation/human/A = GET_INITIALIZED_MUTATION(mutation) //leaves the possibility to change difficulty mid-round
		if(!A)
			return
		difficulty = A.difficulty
	difficulty += rand(-2,4)
	var/sequence = GET_SEQUENCE(mutation)
	if(active)
		return sequence
	while(difficulty)
		var/randnum = rand(1, length(sequence))
		sequence = copytext(sequence, 1, randnum) + "X" + copytext(sequence, randnum+1, length(sequence)+1)
		difficulty--
	return sequence

/datum/dna/proc/generate_unique_enzymes()
	. = ""
	if(istype(holder))
		real_name = holder.real_name
		. += md5(holder.real_name)
	else
		. += random_string(DNA_UNIQUE_ENZYMES_LEN, GLOB.hex_characters)
	return .

/datum/dna/proc/update_ui_block(blocknumber)
	SHOULD_CALL_PARENT(TRUE)
	if(!blocknumber || !ishuman(holder))
		return
	var/mob/living/carbon/human/H = holder
	switch(blocknumber)
		if(DNA_HAIR_COLOR_BLOCK)
			setblock(uni_identity, blocknumber, sanitize_hexcolor(H.hair_color))
		if(DNA_FACIAL_HAIR_COLOR_BLOCK)
			setblock(uni_identity, blocknumber, sanitize_hexcolor(H.facial_hair_color))
		if(DNA_SKIN_TONE_BLOCK)
			setblock(uni_identity, blocknumber, construct_block(GLOB.skin_tones.Find(H.skin_tone), GLOB.skin_tones.len))
		if(DNA_LEFT_EYE_COLOR_BLOCK)
			setblock(uni_identity, blocknumber, sanitize_hexcolor(H.left_eye_color))
		if(DNA_RIGHT_EYE_COLOR_BLOCK)
			setblock(uni_identity, blocknumber, sanitize_hexcolor(H.right_eye_color))
		if(DNA_GENDER_BLOCK)
			switch(H.gender)
				if(MALE)
					setblock(uni_identity, blocknumber, construct_block(G_MALE, 4))
				if(FEMALE)
					setblock(uni_identity, blocknumber, construct_block(G_FEMALE, 4))
				if(PLURAL)
					setblock(uni_identity, blocknumber, construct_block(G_PLURAL, 4))
				else
					setblock(uni_identity, blocknumber, construct_block(G_NEUTER, 4))
		if(DNA_FACIAL_HAIR_STYLE_BLOCK)
			setblock(uni_identity, blocknumber, construct_block(GLOB.facial_hair_styles_list.Find(H.facial_hair_style), GLOB.facial_hair_styles_list.len))
		if(DNA_HAIR_STYLE_BLOCK)
			setblock(uni_identity, blocknumber, construct_block(GLOB.hair_styles_list.Find(H.hair_style), GLOB.hair_styles_list.len))
		if(DNA_COLOR_ONE_BLOCK)
			setblock(uni_identity, blocknumber, sanitize_hexcolor(features["mcolor"]))
		if(DNA_COLOR_TWO_BLOCK)
			setblock(uni_identity, blocknumber, sanitize_hexcolor(features["mcolor2"]))
		if(DNA_COLOR_THREE_BLOCK)
			setblock(uni_identity, blocknumber, sanitize_hexcolor(features["mcolor3"]))
		if(DNA_MUTANTTAIL_BLOCK)
			setblock(uni_identity, blocknumber, construct_block(GLOB.mam_tails_list.Find(features["mam_tail"]), GLOB.mam_tails_list.len))
		if(DNA_MUTANTEAR_BLOCK)
			setblock(uni_identity, blocknumber, construct_block(GLOB.mam_ears_list.Find(features["mam_ears"]), GLOB.mam_ears_list.len))
		if(DNA_MUTANTMARKING_BLOCK)
			setblock(uni_identity, blocknumber, construct_block(GLOB.mam_body_markings_list.Find(features["mam_body_markings"]), GLOB.mam_body_markings_list.len))
		if(DNA_TAUR_BLOCK)
			setblock(uni_identity, blocknumber, construct_block(GLOB.taur_list.Find(features["taur"]), GLOB.taur_list.len))
			SEND_SIGNAL(holder, COMSIG_HUMAN_BODY_FORM_CHANGED)
		if(DNA_BARK_SOUND_BLOCK)
			setblock(uni_identity, blocknumber, construct_block(GLOB.bark_list.Find(H.vocal_bark_id), GLOB.bark_list.len))
		if(DNA_BARK_SPEED_BLOCK)
			setblock(uni_identity, blocknumber, construct_block(H.vocal_speed * 4, 16))
		if(DNA_BARK_PITCH_BLOCK)
			setblock(uni_identity, blocknumber, construct_block(H.vocal_pitch * 30, 48))
		if(DNA_BARK_VARIANCE_BLOCK)
			setblock(uni_identity, blocknumber, construct_block(H.vocal_pitch_range * 48, 48))

//Please use add_mutation or activate_mutation instead
/datum/dna/proc/force_give(datum/mutation/human/HM)
	if(holder && HM)
		if(HM.class == MUT_NORMAL)
			set_se(1, HM)
		. = HM.on_acquiring(holder)
		if(.)
			qdel(HM)
		update_instability()

//Use remove_mutation instead
/datum/dna/proc/force_lose(datum/mutation/human/HM)
	if(holder && (HM in mutations))
		set_se(0, HM)
		. = HM.on_losing(holder)
		update_instability(FALSE)
		return

/datum/dna/proc/is_same_as(datum/dna/D)
	if(uni_identity != D.uni_identity || mutation_index != D.mutation_index || real_name != D.real_name || nameless != D.nameless || custom_species != D.custom_species)
		return FALSE
	if(species.type != D.species.type || features != D.features || blood_type != D.blood_type || skin_tone_override != D.skin_tone_override)
		return FALSE
	return TRUE

/datum/dna/proc/update_instability(alert=TRUE)
	stability = 100
	for(var/datum/mutation/human/M in mutations)
		if(M.class == MUT_EXTRA)
			stability -= M.instability * GET_MUTATION_STABILIZER(M)
	if(holder)
		var/message
		if(alert)
			switch(stability)
				if(70 to 90)
					message = "<span class='warning'>You shiver.</span>"
				if(60 to 69)
					message = "<span class='warning'>You feel cold.</span>"
				if(40 to 59)
					message = "<span class='warning'>You feel sick.</span>"
				if(20 to 39)
					message = "<span class='warning'>It feels like your skin is moving.</span>"
				if(1 to 19)
					message = "<span class='warning'>You can feel your cells burning.</span>"
				if(-INFINITY to 0)
					message = "<span class='boldwarning'>You can feel your DNA exploding, we need to do something fast!</span>"
		if(stability <= 0)
			holder.apply_status_effect(STATUS_EFFECT_DNA_MELT)
		if(message)
			to_chat(holder, message)


//used to update dna UI, UE, and dna.real_name.
/datum/dna/proc/update_dna_identity()
	uni_identity = generate_uni_identity()
	unique_enzymes = generate_unique_enzymes()

/// Old genetic records can still contain the discontinued lizard group.
/datum/dna/proc/set_blood_type(new_blood_type)
	blood_type = new_blood_type == "L" ? (species?.exotic_bloodtype || random_blood_type()) : new_blood_type

/datum/dna/proc/initialize_dna(newblood_type, skip_index = FALSE)
	if(newblood_type)
		set_blood_type(newblood_type)
	unique_enzymes = generate_unique_enzymes()
	uni_identity = generate_uni_identity()
	if(!skip_index) //I hate this
		generate_dna_blocks()
	features = random_features(species?.id, holder?.gender)


/datum/dna/stored //subtype used by brain mob's stored_dna

/datum/dna/stored/add_mutation(mutation_name) //no mutation changes on stored dna.
	return

/datum/dna/stored/remove_mutation(mutation_name)
	return

/datum/dna/stored/check_mutation(mutation_name)
	return

/datum/dna/stored/remove_all_mutations(list/classes = list(MUT_NORMAL, MUT_EXTRA, MUT_OTHER), mutadone = FALSE)
	return

/datum/dna/stored/remove_mutation_group(list/group, list/classes = list(MUT_NORMAL, MUT_EXTRA, MUT_OTHER), mutadone = FALSE)
	return

/////////////////////////// DNA MOB-PROCS //////////////////////

/mob/proc/set_species(datum/species/mrace, icon_update = 1)
	return

/mob/living/brain/set_species(datum/species/mrace, icon_update = 1)
	var/datum/species/selected = resolve_species_form(mrace)
	if(!selected || QDELETED(stored_dna))
		return FALSE
	stored_dna.species = ispath(selected) ? new selected : selected
	return TRUE

/mob/living/carbon/set_species(datum/species/mrace, icon_update = TRUE, pref_load = FALSE)
	if(mrace && has_dna() && !QDELETED(dna) && !dna.losing_species)
		var/datum/species/selected = resolve_species_form(mrace)
		if(!selected)
			return FALSE
		var/datum/species/new_race = ispath(selected) ? new selected : selected
		var/datum/dna/original_dna = dna
		var/datum/species/old_species = original_dna.species
		original_dna.losing_species = TRUE
		// Некорректная схема или запрет на установку не должны снимать прежние эффекты и оборудование.
		if(!new_race.sync_limb_layout(src, old_species) || QDELETED(src) || QDELETED(original_dna) || dna != original_dna || dna.species != old_species)
			if(!QDELETED(original_dna))
				original_dna.losing_species = FALSE
			if(ispath(selected) && new_race != dna?.species)
				qdel(new_race)
			return FALSE
		old_species.on_species_loss(src, new_race, pref_load)
		if(QDELETED(original_dna))
			return
		original_dna.losing_species = FALSE
		if(QDELETED(src) || dna != original_dna || dna.species != old_species)
			return
		dna.species = new_race
		dna.species.on_species_gain(src, old_species, pref_load)
		// Вложенный set_species() уже создал языки окончательного вида.
		if(ishuman(src) && !QDELETED(src) && !QDELETED(original_dna) && dna == original_dna && dna.species == new_race)
			var/datum/language_holder/lang_holder = new
			lang_holder.copy_languages(get_language_holder())
			lang_holder.remove_all_languages(source = LANGUAGE_SPECIES)

			qdel(language_holder)
			var/species_holder = new_race.species_language_holder
			language_holder = new species_holder(src)

			language_holder.copy_languages(lang_holder)
			qdel(lang_holder)
		if(selected != mrace && new_race.is_active_on(src))
			new_race.on_form_selected(src)
		return new_race.is_active_on(src)
	return FALSE

/mob/living/carbon/human/set_species(datum/species/mrace, icon_update = TRUE, pref_load = FALSE)
	. = ..()
	if(!. || QDELETED(src) || QDELETED(dna) || dna.losing_species)
		return
	// copy_to() синхронизирует анатомию вместе с моторикой после загрузки всех настроек.
	if(!pref_load)
		sync_innate_features()
	//вид может отменять гравитацию (species.negates_gravity), но применять её
	//прямо здесь нельзя: set_species идёт и при создании моба, а update_gravity
	//там навешивает FLOATING ещё до того, как моб вообще где-то оказался.
	//Помечаем кэш - ближайший тик Life пересчитает.
	gravity_cache_dirty = TRUE
	if(icon_update)
		update_body()
		update_hair()
		update_body_parts()
		update_mutations_overlay()// no lizard with human hulk overlay please.


/mob/proc/has_dna()
	return

/mob/living/carbon/has_dna()
	return dna

// Сам объект ДНК нужен даже синтетикам для хранения вида и внешности.
/mob/proc/has_genes()
	return has_dna() && !HAS_TRAIT(src, TRAIT_GENELESS) && !HAS_TRAIT(src, TRAIT_ROBOTIC_ORGANISM)

/mob/living/carbon/human/proc/on_geneless_change(datum/source, change)
	SIGNAL_HANDLER
	if(change != COMPONENT_ADD_TRAIT || !length(dna?.mutations))
		return
	// Отключаем активные гены и временные инъекции, сохраняя способности от ролей и снаряжения.
	for(var/datum/mutation/human/mutation as anything in dna.mutations.Copy())
		if(mutation.class != MUT_OTHER || mutation.timed)
			dna.force_lose(mutation)


/mob/living/carbon/human/proc/hardset_dna(ui, list/mutation_index, newreal_name, newblood_type, datum/species/mrace, list/newfeatures, list/default_mutation_genes)
	SHOULD_CALL_PARENT(TRUE)
	if(QDELETED(src) || QDELETED(dna) || (mrace && !ispath(mrace, /datum/species) && (!istype(mrace) || QDELETED(mrace))))
		return FALSE
	if(newreal_name)
		real_name = newreal_name
		dna.unique_enzymes = dna.generate_unique_enzymes()

	if(newblood_type)
		dna.set_blood_type(newblood_type)

	if(ui)
		dna.uni_identity = ui
		updateappearance(icon_update=FALSE)

	if(newfeatures)
		var/old_size = dna.features["body_size"]
		dna.features = newfeatures.Copy()
		update_size(get_size(src), old_size)

	if(mrace)
		var/datum/species/newrace
		if(ispath(mrace, /datum/species) || initial(mrace.form_selector))
			newrace = ispath(mrace) ? mrace : mrace.type
		else
			newrace = new mrace.type
			newrace.copy_properties_from(mrace)
		if(!set_species(newrace, icon_update = FALSE))
			if(!ispath(newrace) && !QDELETED(newrace) && newrace != dna?.species)
				qdel(newrace)
			return FALSE

	if(QDELETED(src) || QDELETED(dna))
		return FALSE
	var/datum/species/applied = dna.species
	if(LAZYLEN(mutation_index))
		dna.mutation_index = mutation_index.Copy()
		if(LAZYLEN(default_mutation_genes))
			dna.default_mutation_genes = default_mutation_genes.Copy()
		else
			dna.default_mutation_genes = mutation_index.Copy()
		domutcheck()

	if(!applied?.is_active_on(src))
		return FALSE
	SEND_SIGNAL(src, COMSIG_HUMAN_HARDSET_DNA, ui, mutation_index, newreal_name, newblood_type, mrace, newfeatures)
	if(!applied?.is_active_on(src))
		return FALSE
	sync_innate_features()
	if(!applied.is_active_on(src))
		return FALSE

	if(mrace || newfeatures || ui)
		update_body()
		update_hair()
		update_body_parts()
		update_mutations_overlay()
	return applied.is_active_on(src)

/mob/living/carbon/proc/create_dna()
	dna = new /datum/dna(src)
	if(!dna.species)
		dna.species = new_roundstart_species()

//proc used to update the mob's appearance after its dna UI has been changed
/mob/living/carbon/proc/updateappearance(icon_update=1, mutcolor_update=0, mutations_overlay_update=0, restore_hair_paint = FALSE)
	if(!has_dna())
		return

	switch(deconstruct_block(getblock(dna.uni_identity, DNA_GENDER_BLOCK), 4))
		if(G_MALE)
			set_gender(MALE, TRUE, forced = TRUE)
		if(G_FEMALE)
			set_gender(FEMALE, TRUE, forced = TRUE)
		if(G_PLURAL)
			set_gender(PLURAL, TRUE, forced = TRUE)
		else
			set_gender(NEUTER, TRUE, forced = TRUE)

/mob/living/carbon/human/updateappearance(icon_update=1, mutcolor_update=0, mutations_overlay_update=0, restore_hair_paint = FALSE)
	..()
	var/structure = dna.uni_identity
	hair_color = sanitize_hexcolor(getblock(structure, DNA_HAIR_COLOR_BLOCK))
	facial_hair_color = sanitize_hexcolor(getblock(structure, DNA_FACIAL_HAIR_COLOR_BLOCK))
	skin_tone = dna.skin_tone_override || GLOB.skin_tones[deconstruct_block(getblock(structure, DNA_SKIN_TONE_BLOCK), GLOB.skin_tones.len)]
	left_eye_color = sanitize_hexcolor(getblock(structure, DNA_LEFT_EYE_COLOR_BLOCK))
	right_eye_color = sanitize_hexcolor(getblock(structure, DNA_RIGHT_EYE_COLOR_BLOCK))
	facial_hair_style = GLOB.facial_hair_styles_list[deconstruct_block(getblock(structure, DNA_FACIAL_HAIR_STYLE_BLOCK), GLOB.facial_hair_styles_list.len)]
	hair_style = GLOB.hair_styles_list[deconstruct_block(getblock(structure, DNA_HAIR_STYLE_BLOCK), GLOB.hair_styles_list.len)]
	if(restore_hair_paint)
		restore_hair_paint_appearance()
	if(icon_update)
		update_body()
		update_hair()
		if(mutcolor_update)
			update_body_parts()
		if(mutations_overlay_update)
			update_mutations_overlay()
		set_bark(GLOB.bark_list[deconstruct_block(getblock(structure, DNA_BARK_SOUND_BLOCK), GLOB.bark_list.len)])
		vocal_speed = (deconstruct_block(getblock(structure, DNA_BARK_SPEED_BLOCK), 16) / 4)
		vocal_pitch = (deconstruct_block(getblock(structure, DNA_BARK_PITCH_BLOCK), 48) / 30)
		vocal_pitch_range = (deconstruct_block(getblock(structure, DNA_BARK_VARIANCE_BLOCK), 48) / 48)


/mob/proc/domutcheck()
	return

/mob/living/carbon/domutcheck()
	if(!has_dna() || HAS_TRAIT(src, TRAIT_GENELESS))
		return

	for(var/mutation in dna.mutation_index)
		if(ismob(dna.check_block(mutation)))
			return //we got monkeyized/humanized, this mob will be deleted, no need to continue.

	update_mutations_overlay()

/datum/dna/proc/check_block(mutation)
	var/datum/mutation/human/HM = get_mutation(mutation)
	if(check_block_string(mutation))
		if(!HM)
			. = add_mutation(mutation, MUT_NORMAL)
		return
	return force_lose(HM)

//Return the active mutation of a type if there is one
/datum/dna/proc/get_mutation(A)
	for(var/datum/mutation/human/HM in mutations)
		if(HM.type == A)
			return HM

/datum/dna/proc/check_block_string(mutation)
	if((LAZYLEN(mutation_index) > DNA_MUTATION_BLOCKS) || !(mutation in mutation_index))
		return FALSE
	return is_gene_active(mutation)

/datum/dna/proc/is_gene_active(mutation)
	if(holder && HAS_TRAIT(holder, TRAIT_GENELESS))
		return FALSE
	return (mutation_index[mutation] == GET_SEQUENCE(mutation))

/datum/dna/proc/set_se(on=TRUE, datum/mutation/human/HM)
	if(on && holder && HAS_TRAIT(holder, TRAIT_GENELESS))
		return FALSE
	if(!HM || !(HM.type in mutation_index) || (LAZYLEN(mutation_index) < DNA_MUTATION_BLOCKS))
		return
	. = TRUE
	if(on)
		mutation_index[HM.type] = GET_SEQUENCE(HM.type)
		default_mutation_genes[HM.type] = mutation_index[HM.type]
	else if(GET_SEQUENCE(HM.type) == mutation_index[HM.type])
		mutation_index[HM.type] = create_sequence(HM.type, FALSE, HM.difficulty)
		default_mutation_genes[HM.type] = mutation_index[HM.type]


/datum/dna/proc/activate_mutation(mutation) //note that this returns a boolean and not a new mob
	if(!mutation)
		return FALSE
	var/mutation_type = mutation
	if(istype(mutation, /datum/mutation/human))
		var/datum/mutation/human/M = mutation
		mutation_type = M.type
	if(!mutation_in_sequence(mutation_type)) //cant activate what we dont have, use add_mutation
		return FALSE
	add_mutation(mutation, MUT_NORMAL)
	return TRUE



/////////////////////////// DNA HELPER-PROCS //////////////////////////////

/proc/getleftblocks(input,blocknumber,blocksize)
	if(blocknumber > 1)
		return copytext_char(input,1,((blocksize*blocknumber)-(blocksize-1)))

/proc/getrightblocks(input,blocknumber,blocksize)
	if(blocknumber < (length(input)/blocksize))
		return copytext_char(input,blocksize*blocknumber+1,length(input)+1)

/proc/getblock(input, blocknumber, blocksize=DNA_BLOCK_SIZE)
	return copytext_char(input, blocksize*(blocknumber-1)+1, (blocksize*blocknumber)+1)

/proc/setblock(istring, blocknumber, replacement, blocksize=DNA_BLOCK_SIZE)
	if(!istring || !blocknumber || !replacement || !blocksize)
		return FALSE
	return getleftblocks(istring, blocknumber, blocksize) + replacement + getrightblocks(istring, blocknumber, blocksize)

/datum/dna/proc/mutation_in_sequence(mutation)
	if(!mutation || (holder && HAS_TRAIT(holder, TRAIT_GENELESS)))
		return FALSE
	if(istype(mutation, /datum/mutation/human))
		var/datum/mutation/human/HM = mutation
		if(HM.type in mutation_index)
			return TRUE
	else if(mutation in mutation_index)
		return TRUE

/mob/living/carbon/proc/randmut(list/candidates, difficulty = 2)
	if(!has_genes())
		return
	var/list/random_candidates = list()
	for(var/mutation_candidate in candidates)
		var/datum/mutation/human/mutation = mutation_candidate
		if(!istype(mutation))
			mutation = GET_INITIALIZED_MUTATION(mutation_candidate)
		if(mutation?.random_mutation)
			random_candidates += mutation.type
	if(!length(random_candidates))
		return
	var/mutation = pick(random_candidates)
	. = dna.add_mutation(mutation)

/mob/living/carbon/proc/easy_randmut(quality = POSITIVE + NEGATIVE + MINOR_NEGATIVE, scrambled = TRUE, sequence = TRUE, exclude_monkey = TRUE)
	if(!has_genes())
		return
	var/list/mutations = list()
	if(quality & POSITIVE)
		mutations += GLOB.good_mutations
	if(quality & NEGATIVE)
		mutations += GLOB.bad_mutations
	if(quality & MINOR_NEGATIVE)
		mutations += GLOB.not_good_mutations
	var/list/possible = list()
	for(var/datum/mutation/human/A in mutations)
		if(A.random_mutation && (!sequence || dna.mutation_in_sequence(A.type)) && !dna.get_mutation(A.type))
			possible += A.type
	if(exclude_monkey)
		possible.Remove(RACEMUT)
	if(LAZYLEN(possible))
		var/mutation = pick(possible)
		. = dna.activate_mutation(mutation)
		if(scrambled)
			var/datum/mutation/human/HM = dna.get_mutation(mutation)
			if(HM)
				HM.scrambled = TRUE
		return TRUE


/mob/living/carbon/proc/randmuti()
	if(!has_genes())
		return
	var/num = rand(1, DNA_UNI_IDENTITY_BLOCKS)
	var/newdna = setblock(dna.uni_identity, num, random_string(DNA_BLOCK_SIZE, GLOB.hex_characters))
	dna.uni_identity = newdna
	updateappearance(mutations_overlay_update=1)

/mob/living/carbon/proc/clean_dna()
	if(!has_dna())
		return
	dna.remove_all_mutations()

/mob/living/carbon/proc/clean_randmut(list/candidates, difficulty = 2)
	if(!has_genes())
		return
	clean_dna()
	randmut(candidates, difficulty)

/proc/scramble_dna(mob/living/carbon/M, ui=FALSE, se=FALSE, probability)
	if(!M.has_genes())
		return FALSE
	if(se)
		for(var/i=1, i<=DNA_MUTATION_BLOCKS, i++)
			if(prob(probability))
				M.dna.generate_dna_blocks()
		M.domutcheck()
	if(ui)
		for(var/i=1, i<=DNA_UNI_IDENTITY_BLOCKS, i++)
			if(prob(probability))
				M.dna.uni_identity = setblock(M.dna.uni_identity, i, random_string(DNA_BLOCK_SIZE, GLOB.hex_characters))
		M.updateappearance(mutations_overlay_update=1)
	return TRUE

//value in range 1 to values. values must be greater than 0
//all arguments assumed to be positive integers
/proc/construct_block(value, values, blocksize=DNA_BLOCK_SIZE)
	var/width = round((16**blocksize)/values)
	if(value < 1)
		value = 1
	value = (value * width) - rand(1,width)
	return num2hex(value, blocksize)

//value is hex
/proc/deconstruct_block(value, values, blocksize=DNA_BLOCK_SIZE)
	var/width = round((16**blocksize)/values)
	value = round(hex2num(value) / width) + 1
	if(value > values)
		value = values
	return value

/////////////////////////// DNA HELPER-PROCS

/mob/living/carbon/human/proc/something_horrible()
	if(!has_genes() || dna.stability > 0)
		return
	var/instability = - dna.stability
	dna.remove_all_mutations()
	dna.stability = 100
	if(prob(max(70 - instability,0)))
		switch(rand(0,3)) //not complete and utter death
			if(0)
				monkeyize()
			if(1)
				gain_trauma(/datum/brain_trauma/severe/paralysis)
			if(2)
				unequip_everything()
				drop_all_held_items()
				corgize()
			if(3)
				to_chat(src, "<span class='notice'>Oh, we actually feel quite alright!</span>")
	else
		switch(rand(0,3))
			if(0)
				unequip_everything()
				drop_all_held_items()
				gib()
			if(1)
				unequip_everything()
				drop_all_held_items()
				dust()
			if(2)
				unequip_everything()
				drop_all_held_items()
				death()
				petrify(INFINITY)
			if(3)
				var/obj/item/bodypart/BP = get_bodypart(pick(BODY_ZONE_CHEST,BODY_ZONE_HEAD))
				if(BP)
					BP.dismember()
				else
					unequip_everything()
					drop_all_held_items()
					gib()
/* BLUEMOON CHANGE полное переписывание этого чудовища (modular_bluemoon\code\datums\dna.dm)
/datum/dna/proc/update_body_size(old_size)
	if(!holder || features["body_size"] == old_size)
		return
	//new size detected
	holder.resize = features["body_size"] / old_size
	holder.maptext_height = 32 * features["body_size"] // Adjust runechat height
	holder.update_transform()
	if(iscarbon(holder))
		var/mob/living/carbon/C = holder
		var/penalty_threshold = CONFIG_GET(number/threshold_body_size_penalty)
		if(features["body_size"] < penalty_threshold && old_size >= penalty_threshold)
			C.maxHealth -= 10 //reduce the maxhealth
			var/slowdown = (1 - round(features["body_size"] / penalty_threshold, 0.1)) * CONFIG_GET(number/body_size_slowdown_multiplier)
			holder.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/small_stride, TRUE, slowdown)
		else
			if(old_size < penalty_threshold && features["body_size"] >= penalty_threshold)
				C.maxHealth  += 10 //give the maxhealth back
				holder.remove_movespeed_modifier(/datum/movespeed_modifier/small_stride) //remove the slowdown
*/

