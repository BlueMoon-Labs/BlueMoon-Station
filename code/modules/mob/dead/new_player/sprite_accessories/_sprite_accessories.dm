/*

	Hello and welcome to sprite_accessories: For sprite accessories, such as hair,
	facial hair, and possibly tattoos and stuff somewhere along the line. This file is
	intended to be friendly for people with little to no actual coding experience.
	The process of adding in new hairstyles has been made pain-free and easy to do.
	Enjoy! - Doohl


	Notice: This all gets automatically compiled in a list in dna.dm, so you do not
	have to define any UI values for sprite accessories manually for hair and facial
	hair. Just add in new hair types and the game will naturally adapt.

	!!WARNING!!: changing existing hair information can be VERY hazardous to savefiles,
	to the point where you may completely corrupt a server's savefiles. Please refrain
	from doing this unless you absolutely know what you are doing, and have defined a
	conversion in savefile.dm
*/

/proc/init_sprite_accessory_subtypes(prototype, list/L, list/male, list/female, roundstart = FALSE, skip_prototype = TRUE)//Roundstart argument builds a specific list for roundstart parts where some parts may be locked
	if(!istype(L))
		L = list()
	if(!istype(male))
		male = list()
	if(!istype(female))
		female = list()

	for(var/path in typesof(prototype))
		if(path == prototype && skip_prototype)
			continue
		var/datum/sprite_accessory/P = path
		if((roundstart && initial(P.locked)))
			continue
		var/datum/sprite_accessory/D = new path()

		if(!D.name)
			qdel(D)
			continue

		if(D.icon_state)
			L[D.name] = D
		else
			L += D.name

		switch(D.gender)
			if(MALE)
				male += D.name
			if(FEMALE)
				female += D.name
			else
				male += D.name
				female += D.name
	GLOB.sprite_accessory_lists |= list(L)
	return L

/datum/sprite_accessory
	var/icon			//the icon file the accessory is located in
	var/icon_state		//the icon_state of the accessory
	var/name			//the preview name of the accessory
	var/gender = NEUTER	//Determines if the accessory will be skipped or included in random hair generations
	var/gender_specific //Something that can be worn by either gender, but looks different on each
	var/color_src = MUTCOLORS	//Currently only used by mutantparts so don't worry about hair and stuff. This is the source that this accessory will get its color from. Default is MUTCOLOR, but can also be HAIR, FACEHAIR, EYECOLOR and 0 if none.
	var/locked = FALSE		//Is this part locked from roundstart selection? Used for parts that apply effects
	var/dimension_x = 32
	var/dimension_y = 32
	var/center = FALSE	//Should we center the sprite?
	var/list/relevant_layers //list of layers that this accessory uses. As of now only used in species.handle_mutant_bodyparts(), but that's where most sprite accessories are anyway.
	var/mutant_part_string //Also used in species.handle_mutant_bodyparts() to generate the overlay icon state.
	/// Слой оверлея вместо слоя из relevant_layers; иконка и кэш остаются по relevant_layers
	var/overlay_layer
	/// Optional offsets from the resolved overlay layer, keyed by the icon-state layer suffix (e.g. FRONT).
	var/list/overlay_layer_offsets
	var/alpha_mask_state
	var/matrixed_sections = MATRIX_NONE //if color_src is MATRIXED, how many sections does it have? 1-3
	/// Use independent matrix controls in advanced mode and the dedicated single color in basic mode, when available.
	var/use_advanced_matrix_palette = FALSE
	/// Optional initial advanced palette, keyed by primary, secondary and tertiary. Existing colors are preserved.
	var/list/advanced_matrix_palette_defaults
	var/ignore = FALSE //NEVER include in customization if set to TRUE

	//Special / holdover traits for Citadel specific sprites.
	var/extra = FALSE
	var/extra_color_src = MUTCOLORS2						//The color source for the extra overlay.
	var/extra2 = FALSE
	var/extra2_color_src = MUTCOLORS3

	// Display keys, normalized ckeys and enc1 IDs for snowflake/donor specific sprites.
	var/list/ckeys_allowed

	//For soft-restricting markings to species IDs
	var/list/recommended_species

	// set to FALSE if your sprite accecory is already colored and you dont want it to be recolored
	var/do_colouration = TRUE

	var/mutable_category // simply do not worry about this value

	var/alt_aroused = FALSE //CIT CODE if this is TRUE, then the genitals will use an alternate icon_state when aroused.
	var/taur_icon //leave null if the genital doesn't have a taur counterpart.
	var/accepted_taurs = STYLE_HOOF_TAURIC|STYLE_PAW_TAURIC //Types that match with the accessory.
	var/feat_taur //the text string of the dna feature to check for those who want to opt out.
	var/taur_dimension_y = 32
	var/taur_dimension_x = 32
	var/use_custom_mod_icon = FALSE

// Временная поза меняет только выбранный спрайт, исходная форма остаётся в ДНК.
/datum/sprite_accessory/proc/display_variant(mob/living/carbon/human/body)
	return src

/datum/sprite_accessory/proc/is_not_visible(var/mob/living/carbon/human/H, var/tauric) //return if the accessory shouldn't be shown
	return FALSE

/// Дополнительный оверлей части, которая должна лежать поверх головы и рук; null - такой нет.
/datum/sprite_accessory/proc/get_upper_limbs_overlay(mutable_appearance/accessory_overlay, mob/living/carbon/human/owner)
	return null

/datum/sprite_accessory/underwear
	icon = 'icons/mob/clothing/underwear.dmi'
	var/has_color = FALSE
	var/has_digitigrade = FALSE
	var/covers_groin = FALSE
	var/covers_chest = FALSE

/**
 * Доступен ли аксессуар игроку с указанным key/ckey. Поддерживает обычные имена и enc1 ID.
 * Пустой или отсутствующий ckeys_allowed = доступен всем.
 */
/datum/sprite_accessory/proc/is_allowed_for(user_key)
	return is_key_in_whitelist(user_key, ckeys_allowed)
