/*
 * This is an example of a penis object in the code.
 * The icon_state of the penis is structured as follows:
 * "penis_human_4_1_FRONT"
 * Where "human" is the type of the penis, "4" is the size stage of the penis, and "1" means it's the erect sprite, while "0" would be the soft one.
 * If the sprite is like this: "penis_human_4_s_1_FRONT", the extra "_s" means it's used by the default skintones (the list of default skin tones that "Albino, Caucasian, etc.").
 * Those "_s" sprites use a more pink-ish tone instead of white, to match the different default skin tones automatically,
 * while the icon states without the "_s" are used by the custom skin tone.
 * In the future, it would be best to solve this, as it creates useless duplicated icon states, and therefore heavier file sizes.
 * It would be best to just have 1 set of icon states that apply themselves normally to both custom skin tone users and match default skin tone users,
 * effectively removing the need of using the extra "_s". - Goku
 */

/datum/sprite_accessory/genitals
	var/sprite_offset_y = 0

/datum/sprite_accessory/genitals/proc/uses_taur_icon(list/features, has_taur)
	if(!has_taur || !taur_icon || (feat_taur && !features[feat_taur]))
		return FALSE
	var/datum/sprite_accessory/taur/taur = GLOB.taur_list[features["taur"]]
	return !!(taur?.taur_mode & accepted_taurs)

/datum/sprite_accessory/genitals/proc/get_visible_sprite_state(sprite_size, use_taur, use_skintone, aroused, layer_name, slot, mob/living/carbon/human/owner)
	return "[slot]_[icon_state]_[sprite_size][use_skintone ? "_s" : ""]_[aroused]_[layer_name]"

/datum/sprite_accessory/genitals/proc/raised_profile_icon(state_prefix, actual_work)
	return FALSE

//DICKS,COCKS,PENISES,WHATEVER YOU WANT TO CALL THEM
/datum/sprite_accessory/genitals/penis
	icon = 'icons/obj/genitals/penis_onmob.dmi'
	name = "penis"			//the preview name of the accessory
	color_src = "cock_color"
	alt_aroused = TRUE
	feat_taur = "cock_taur"
	var/ru_name = "человеческий"
	mutant_part_string = "penis"
	var/list/sprite_size_profiles

/datum/sprite_accessory/genitals/penis/proc/manual_sprite_arousal(use_taur, aroused)
	// У таврического barbknot кадры обеих поз совпадают, а для размеров 2 и 3 есть только спокойная поза.
	return !!(aroused && alt_aroused && !(use_taur && icon_state == "barbknot" && taur_icon == 'icons/obj/genitals/taur_penis_onmob.dmi'))

/datum/sprite_accessory/genitals/penis/get_visible_sprite_state(sprite_size, use_taur, use_skintone, aroused, layer_name)
	var/sprite_icon = use_taur ? taur_icon : icon
	var/state_prefix = "[ORGAN_SLOT_PENIS]_[icon_state]_[sprite_size]"
	var/sprite_arousal = manual_sprite_arousal(use_taur, aroused)
	if(layer_name)
		return resolve_penis_sprite_state(sprite_icon, state_prefix, use_skintone, sprite_arousal, layer_name)
	var/front_state = resolve_penis_sprite_state(sprite_icon, state_prefix, use_skintone, sprite_arousal, "FRONT")
	return front_state || resolve_penis_sprite_state(sprite_icon, state_prefix, use_skintone, sprite_arousal, "BEHIND")

/datum/sprite_accessory/genitals/penis/proc/get_sprite_size_aliases(use_taur, use_skintone, aroused)
	// Номера с одинаковыми силуэтами во всех направлениях. Ключ — дубликат, значение — номер в меню.
	var/static/list/five_to_four = list("5" = "4")
	var/static/list/four_and_five_to_three = list("4" = "3", "5" = "3")
	var/static/list/five_to_three = list("5" = "3")
	var/static/list/doubled_flaccid = list("2" = "1", "3" = "1", "5" = "4")
	var/static/list/teshari_flaccid = list("2" = "1", "4" = "3", "5" = "3")
	if(use_taur)
		if(taur_icon == 'icons/obj/genitals/taur_penis_onmob.dmi')
			switch(icon_state)
				if("barbknot")
					return five_to_four
				if("flared", "knotted", "tapered")
					return four_and_five_to_three
		return null
	if(icon_state == "taperedteshari")
		return aroused || use_skintone ? five_to_four : teshari_flaccid
	if(icon == 'icons/obj/genitals/penis_onmob.dmi' && icon_state == "tentacle")
		return use_skintone ? five_to_three : four_and_five_to_three
	if(!aroused)
		switch(icon_state)
			if("bhemiknot")
				return doubled_flaccid
			if("pede_hemi")
				return use_skintone ? null : doubled_flaccid
			if("hemi", "hemiknot")
				if(!use_skintone && icon == 'icons/obj/genitals/penis_onmob.dmi')
					return doubled_flaccid
	return null

/datum/sprite_accessory/genitals/penis/proc/get_sprite_size_profile(use_taur, use_skintone, aroused)
	// Три режима возбуждения для каждой комбинации таврического и кожного вариантов.
	var/pose_index = isnull(aroused) ? 1 : (aroused ? 3 : 2)
	var/profile_index = pose_index + 3 * (!!use_skintone + 2 * !!use_taur)
	if(!sprite_size_profiles)
		sprite_size_profiles = new /list(12)
	var/list/profile = sprite_size_profiles[profile_index]
	if(profile)
		return profile

	var/first_pose = manual_sprite_arousal(use_taur, aroused)
	var/check_both = isnull(aroused) && manual_sprite_arousal(use_taur, TRUE)
	var/list/aliases = get_sprite_size_aliases(use_taur, use_skintone, first_pose)
	var/list/erect_aliases = check_both ? get_sprite_size_aliases(use_taur, use_skintone, TRUE) : aliases
	var/list/options = list(COCK_SPRITE_SIZE_AUTO)
	var/list/size_labels = list()
	var/list/sizes_by_group = list()
	for(var/sprite_size in GLOB.cock_sprite_sizes)
		if(sprite_size == COCK_SPRITE_SIZE_AUTO)
			continue
		if(!get_visible_sprite_state(sprite_size, use_taur, use_skintone, first_pose))
			continue
		if(check_both && !get_visible_sprite_state(sprite_size, use_taur, use_skintone, TRUE))
			continue
		var/group = aliases?[sprite_size] || sprite_size
		if(check_both)
			group = "[group]:[erect_aliases?[sprite_size] || sprite_size]"
		var/size_label = sizes_by_group[group]
		if(!size_label)
			options += sprite_size
			sizes_by_group[group] = sprite_size
			size_label = sprite_size
		size_labels[sprite_size] = size_label

	profile = list("options" = options, "size_labels" = size_labels)
	sprite_size_profiles[profile_index] = profile
	return profile

// если кто-то найдёт куда это пристроить - будет большим молодцом, пока корневой /proc чтобы можно было вызвать до спавна моба
/proc/get_cock_sprite_size_profile(shape, list/features, has_taur, use_skintone, aroused)
	var/datum/sprite_accessory/genitals/penis/accessory = GLOB.cock_shapes_list[shape]
	if(!accessory)
		var/static/list/auto_only = list("options" = list(COCK_SPRITE_SIZE_AUTO), "size_labels" = list())
		return auto_only
	var/use_taur = accessory.uses_taur_icon(features, has_taur)
	return accessory.get_sprite_size_profile(use_taur, use_skintone, aroused)

/datum/sprite_accessory/genitals/penis/proc/resolve_penis_sprite_state(sprite_icon, state_prefix, use_skintone, aroused, layer_name)
	var/state = "[state_prefix][use_skintone ? "_s" : ""]_[aroused]_[layer_name]"
	if(icon_exists(sprite_icon, state))
		return state
	state = "[state_prefix][use_skintone ? "" : "_s"]_[aroused]_[layer_name]"
	if(icon_exists(sprite_icon, state))
		return state
	return null

/datum/sprite_accessory/genitals/penis/teshari
	icon_state = "taperedteshari"
	name = "Teshari (For Teshari Only)"
	ru_name = "тешарьский"
	icon = 'modular_splurt/icons/obj/genitals/teshari_penis.dmi'

/datum/sprite_accessory/genitals/penis/human
	icon_state = "human"
	name = "Human"
	ru_name = "человеческий"

/datum/sprite_accessory/genitals/penis/human_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "human"
	name = "Human (New Tg)"
	ru_name = "человеческий"

/datum/sprite_accessory/genitals/penis/knotted
	icon_state = "knotted"
	name = "Knotted"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "узловатый"

/datum/sprite_accessory/genitals/penis/knotted_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "knotted"
	name = "Knotted (New Tg)"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "узловатый"

/datum/sprite_accessory/genitals/penis/flared
	icon_state = "flared"
	name = "Flared"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "конический"

/datum/sprite_accessory/genitals/penis/flared_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "flared"
	name = "Flared (New Tg)"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "конический"

/datum/sprite_accessory/genitals/penis/barbknot

	icon_state = "barbknot"
	name = "Barbed, Knotted"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "узловатый и немного колючий"

/datum/sprite_accessory/genitals/penis/barbknot_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "barbknot"
	name = "Barbed, Knotted (New Tg)"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "узловатый и немного колючий"

/datum/sprite_accessory/genitals/penis/tapered
	icon_state = "tapered"
	name = "Tapered"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "утончённый к концу"

/datum/sprite_accessory/genitals/penis/tapered_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "tapered"
	name = "Tapered (New Tg)"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "утончённый к концу"

/datum/sprite_accessory/genitals/penis/taperedbarbed
	icon_state = "barbtapered"
	name = "Tapered Barbed"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	ru_name = "утончённый к концу и покрыт шипами"

/datum/sprite_accessory/genitals/penis/tentacle
	icon_state = "tentacle"
	name = "Tentacled"
	ru_name = "тентяклевидный"

/datum/sprite_accessory/genitals/penis/tentacle_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "tentacle"
	name = "Tentacled (New Tg)"
	ru_name = "тентяклевидный"

/datum/sprite_accessory/genitals/penis/hemi
	icon_state = "hemi"
	name = "Hemi"
	ru_name = "двойной"

/datum/sprite_accessory/genitals/penis/hemi_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "hemi"
	name = "Hemi (New Tg)"
	ru_name = "двойной"

/datum/sprite_accessory/genitals/penis/hemiknot
	icon_state = "hemiknot"
	name = "Knotted Hemi"
	ru_name = "двойной узловатый"

/datum/sprite_accessory/genitals/penis/hemiknot_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "hemiknot"
	name = "Knotted Hemi (New Tg)"
	ru_name = "двойной узловатый"

/datum/sprite_accessory/genitals/penis/barbedhemiknot
	icon_state = "bhemiknot"
	name = "Barbed, Knotted Hemi"
	ru_name = "двойной, узловатый и немного колючий"

/datum/sprite_accessory/genitals/penis/thick
	icon_state = "thick"
	name = "Thick"
	ru_name = "обрезанный"

/datum/sprite_accessory/genitals/penis/nondescript
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "nondescript"
	name = "Thick (New Tg)"
	ru_name = "обрезанный"

//Testicles
/datum/sprite_accessory/genitals/testicles
	icon = 'icons/obj/genitals/testicles_onmob.dmi'
	icon_state = "testicle"
	name = "testicle"		//the preview name of the accessory
	color_src = "balls_color"
	mutant_part_string = "testicles"
	var/max_sprite_size = BALLS_SIZE_DEF_MAX

/datum/sprite_accessory/genitals/testicles/single
	icon_state = "single"
	name = "Single" //Single as "single pair", for clarity.

/datum/sprite_accessory/genitals/testicles/single_new
	icon = 'modular_bluemoon/icons/obj/genitals/testicles_onmob.dmi'
	icon_state = "single"
	name = "Single (New Tg)"
	dimension_y = BALLS_SPRITE_HEIGHT
	sprite_offset_y = BALLS_SPRITE_OFFSET_Y
	max_sprite_size = BALLS_SIZE_NEW_MAX

/datum/sprite_accessory/genitals/testicles/hidden
	icon_state = "hidden"
	name = "Hidden" //not sure why these were missing, but I'm pretty certain people might want these.

/datum/sprite_accessory/genitals/testicles/sheath
	icon_state = "sheath"
	name = "Sheath"

/datum/sprite_accessory/genitals/testicles/sheath_new
	icon = 'modular_bluemoon/icons/obj/genitals/testicles_onmob.dmi'
	icon_state = "sheath"
	name = "Sheath (New Tg)"
	dimension_y = BALLS_SPRITE_HEIGHT
	sprite_offset_y = BALLS_SPRITE_OFFSET_Y
	max_sprite_size = BALLS_SIZE_NEW_MAX

/datum/sprite_accessory/genitals/testicles/get_visible_sprite_state(sprite_size, use_taur, use_skintone, aroused, layer_name, slot, mob/living/carbon/human/owner)
	var/used_size = clamp(round(sprite_size), BALLS_SIZE_MIN, max_sprite_size)
	var/state_prefix = "[slot]_[icon_state]_[used_size]"
	var/state_suffix = "[use_skintone ? "_s" : ""]_[aroused]_[layer_name]"
	if(max_sprite_size == BALLS_SIZE_NEW_MAX && used_size >= BALLS_SIZE_8)
		var/body_variant = get_body_sprite_variant(owner)
		if(body_variant)
			var/body_state = "[state_prefix]_[body_variant][state_suffix]"
			if(icon_exists(icon, body_state))
				return body_state
	return "[state_prefix][state_suffix]"

/datum/sprite_accessory/genitals/testicles/proc/get_body_sprite_variant(mob/living/carbon/human/owner)
	if(!owner || owner.have_tauric_body())
		return null
	var/obj/item/bodypart/left_leg = owner.get_bodypart(BODY_ZONE_L_LEG)
	var/obj/item/bodypart/right_leg = owner.get_bodypart(BODY_ZONE_R_LEG)
	// Вырезы рассчитаны на парные органические ноги из штатного набора.
	if(!left_leg?.is_organic_limb() || !right_leg?.is_organic_limb())
		return null
	if(left_leg.base_bp_icon != DEFAULT_BODYPART_ICON_ORGANIC || right_leg.base_bp_icon != left_leg.base_bp_icon)
		return null
	if(left_leg.species_id != right_leg.species_id || left_leg.use_digitigrade != right_leg.use_digitigrade || left_leg.digitigrade_type != right_leg.digitigrade_type)
		return null
	if(!left_leg.use_digitigrade)
		switch(left_leg.species_id)
			if(SPECIES_HUMAN)
				return "human"
			if(SPECIES_MAMMAL)
				return "mammal_planti"
		return null
	if(left_leg.use_digitigrade != FULL_DIGITIGRADE && left_leg.use_digitigrade != SQUISHED_DIGITIGRADE)
		return null
	switch(left_leg.species_id)
		if(SPECIES_MAMMAL)
			switch(left_leg.digitigrade_type)
				if("digitigrade")
					return "mammal_digi[left_leg.use_digitigrade]"
				if("avian")
					return "mammal_avian[left_leg.use_digitigrade]"
		if("sergal")
			if(left_leg.digitigrade_type == "digitigrade" && left_leg.use_digitigrade == FULL_DIGITIGRADE)
				return "sergal_digi1"
	return null

//Vaginas
/datum/sprite_accessory/genitals/vagina
	icon = 'icons/obj/genitals/vagina_onmob.dmi'
	name = "vagina"
	color_src = "vag_color"
	alt_aroused = TRUE
	mutant_part_string = "vagina"

/datum/sprite_accessory/genitals/vagina/human
	icon_state = "human"
	name = "Human"

/datum/sprite_accessory/genitals/vagina/tentacles
	icon_state = "tentacle"
	name = "Tentacle"

/datum/sprite_accessory/genitals/vagina/dentata
	icon_state = "dentata"
	name = "Dentata"

/datum/sprite_accessory/genitals/vagina/hairy //BlueMoon Edit
	icon_state = "hairy"
	name = "Hairy"

/datum/sprite_accessory/genitals/vagina/spade //BlueMoon Edit
	icon_state = "spade"
	name = "Spade"

/datum/sprite_accessory/genitals/vagina/furred //BlueMoon Edit
	icon_state = "furred"
	name = "Furred"

/datum/sprite_accessory/genitals/vagina/gaping
	icon_state = "gaping"
	name = "Gaping"

/datum/sprite_accessory/genitals/vagina/cloaca
	name = "cloaca"
	icon_state = "cloaca"
//BlueMoon Edit
/datum/sprite_accessory/genitals/vagina/feline
	icon_state = "furred"
	name = "Feline"

/datum/sprite_accessory/genitals/vagina/equine
	icon_state = "gaping"
	name = "Equine"

/datum/sprite_accessory/genitals/vagina/cervine
	icon_state = "gaping"
	name = "Cervine"

/datum/sprite_accessory/genitals/vagina/sergal
	icon_state = "sergal"
	name = "Sergal"

/datum/sprite_accessory/genitals/vagina/hemi
	icon_state = "human"
	name = "Hemi"

/datum/sprite_accessory/genitals/vagina/puffy
	icon_state = "hairy"
	name = "Puffy"

/datum/sprite_accessory/genitals/vagina/teshari
	name = "Cloaca (For Teshari Only)"
	icon_state = "cloaca_teshari"
//BlueMoon Edit End

//BREASTS BE HERE
/datum/sprite_accessory/genitals/breasts
	icon = 'icons/obj/genitals/breasts_onmob.dmi'
	name = "breasts"
	color_src = "breasts_color"
	mutant_part_string = "breasts"

/datum/sprite_accessory/genitals/breasts/get_visible_sprite_state(sprite_size, use_taur, use_skintone, aroused, layer_name, slot, mob/living/carbon/human/owner)
	var/suffix = ""
	if(owner?.dna?.features["breasts_sprite_variant"] == "Old" && icon_state == "pair")
		suffix = "old_"
	return "[slot]_[icon_state]_[suffix][sprite_size][use_skintone ? "_s" : ""]_[aroused]_[layer_name]"

/datum/sprite_accessory/genitals/breasts/pair
	icon_state = "pair"
	name = "Pair"

/datum/sprite_accessory/genitals/breasts/quad
	icon_state = "quad"
	name = "Quad"

/datum/sprite_accessory/genitals/breasts/sextuple
	icon_state = "sextuple"
	name = "Sextuple"

//BUTT
/datum/sprite_accessory/genitals/butt
	icon = 'icons/obj/genitals/butt_onmob.dmi'
	icon_state = "butt"
	name = "butt"
	color_src = "butt_color"
	mutant_part_string = "butt"

/datum/sprite_accessory/genitals/butt
	icon = 'modular_splurt/icons/obj/genitals/butt_onmob.dmi'

/datum/sprite_accessory/genitals/butt/pair
	icon_state = "pair"
	name = "Pair"

// В исходном DMI оба профиля лежат за руками. Для одежды, поверх которой они
// должны быть видны, меняем только боковые кадры между двумя штатными слоями.
/datum/sprite_accessory/genitals/butt/pair/raised_profile_icon(state_prefix, actual_work)
	if(!actual_work) // пустой прогон чисто узнать нужно-ли нам другие проки использовать
		return TRUE
	var/static/list/profiles = list()
	var/key = "[icon]|[state_prefix]"
	if(profiles[key])
		return profiles[key]
	var/front = "[state_prefix]FRONT"
	var/behind = "[state_prefix]BEHIND"
	if(!icon_exists(icon, front) || !icon_exists(icon, behind))
		return icon
	var/icon/result = new
	for(var/direction in GLOB.cardinals)
		var/side = direction == EAST || direction == WEST
		result.Insert(icon(icon, front, direction), side ? behind : front, direction)
		result.Insert(icon(icon, behind, direction), side ? front : behind, direction)
	profiles[key] = fcopy_rsc(result)
	return profiles[key]

//Bellies
/datum/sprite_accessory/genitals/belly
	icon = 'modular_splurt/icons/obj/genitals/belly_onmob.dmi'
	icon_state = "belly"
	name = "belly"
	color_src = "belly_color"
	mutant_part_string = "belly"

//there literally shouldn't be any other ass types besides one because that'd be weird, this is just here to keep things consistent for the genital system.
/datum/sprite_accessory/genitals/belly/pair
	icon_state = "pair"
	name = "Pair"

/datum/sprite_accessory/genitals/anus
	icon = 'modular_splurt/icons/obj/genitals/anus_onmob.dmi'
	icon_state = "anus"
	name = "anus"
	color_src = "anus_color"

/datum/sprite_accessory/genitals/anus/donut
	icon_state = DEF_ANUS_SHAPE
	name = DEF_ANUS_SHAPE

/datum/sprite_accessory/genitals/anus/squished
	icon_state = "squished"
	name = "squished"
