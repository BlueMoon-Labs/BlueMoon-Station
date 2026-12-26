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

/datum/sprite_accessory/proc/uses_taur_icon(list/features, has_taur)
	if(!has_taur || !taur_icon || (feat_taur && !features[feat_taur]))
		return FALSE
	var/datum/sprite_accessory/taur/taur = GLOB.taur_list[features["taur"]]
	return !!(taur?.taur_mode & accepted_taurs)

//DICKS,COCKS,PENISES,WHATEVER YOU WANT TO CALL THEM
/datum/sprite_accessory/penis
	icon = 'icons/obj/genitals/penis_onmob.dmi'
	name = "penis"			//the preview name of the accessory
	color_src = "cock_color"
	alt_aroused = TRUE
	feat_taur = "cock_taur"
	var/ru_name = "человеческий"
	mutant_part_string = "penis"
	var/list/sprite_size_profiles

/datum/sprite_accessory/penis/proc/manual_sprite_arousal(use_taur, aroused)
	// У таврического barbknot кадры обеих поз совпадают, а для размеров 2 и 3 есть только спокойная поза.
	return !!(aroused && alt_aroused && !(use_taur && icon_state == "barbknot" && taur_icon == 'icons/obj/genitals/taur_penis_onmob.dmi'))

/datum/sprite_accessory/penis/proc/get_visible_sprite_state(sprite_size, use_taur, use_skintone, aroused, layer_name)
	var/sprite_icon = use_taur ? taur_icon : icon
	var/state_prefix = "[ORGAN_SLOT_PENIS]_[icon_state]_[sprite_size]"
	var/sprite_arousal = manual_sprite_arousal(use_taur, aroused)
	if(layer_name)
		return resolve_penis_sprite_state(sprite_icon, state_prefix, use_skintone, sprite_arousal, layer_name)
	var/front_state = resolve_penis_sprite_state(sprite_icon, state_prefix, use_skintone, sprite_arousal, "FRONT")
	return front_state || resolve_penis_sprite_state(sprite_icon, state_prefix, use_skintone, sprite_arousal, "BEHIND")

/datum/sprite_accessory/penis/proc/get_sprite_size_aliases(use_taur, use_skintone, aroused)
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

/datum/sprite_accessory/penis/proc/get_sprite_size_profile(use_taur, use_skintone, aroused)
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

/proc/get_cock_sprite_size_profile(shape, list/features, has_taur, use_skintone, aroused)
	var/datum/sprite_accessory/penis/accessory = GLOB.cock_shapes_list[shape]
	if(!accessory)
		var/static/list/auto_only = list("options" = list(COCK_SPRITE_SIZE_AUTO), "size_labels" = list())
		return auto_only
	var/use_taur = accessory.uses_taur_icon(features, has_taur)
	return accessory.get_sprite_size_profile(use_taur, use_skintone, aroused)

/proc/resolve_penis_sprite_state(sprite_icon, state_prefix, use_skintone, aroused, layer_name)
	var/state = "[state_prefix][use_skintone ? "_s" : ""]_[aroused]_[layer_name]"
	if(icon_exists(sprite_icon, state))
		return state
	state = "[state_prefix][use_skintone ? "" : "_s"]_[aroused]_[layer_name]"
	if(icon_exists(sprite_icon, state))
		return state
	return null

/datum/sprite_accessory/penis/teshari
	icon_state = "taperedteshari"
	name = "Teshari (For Teshari Only)"
	ru_name = "тешарьский"
	icon = 'modular_splurt/icons/obj/genitals/teshari_penis.dmi'

/datum/sprite_accessory/penis/human
	icon_state = "human"
	name = "Human"
	ru_name = "человеческий"

/datum/sprite_accessory/penis/human_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "human"
	name = "Human (New Tg)"
	ru_name = "человеческий"

/datum/sprite_accessory/penis/knotted
	icon_state = "knotted"
	name = "Knotted"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "узловатый"

/datum/sprite_accessory/penis/knotted_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "knotted"
	name = "Knotted (New Tg)"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "узловатый"

/datum/sprite_accessory/penis/flared
	icon_state = "flared"
	name = "Flared"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "конический"

/datum/sprite_accessory/penis/flared_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "flared"
	name = "Flared (New Tg)"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "конический"

/datum/sprite_accessory/penis/barbknot

	icon_state = "barbknot"
	name = "Barbed, Knotted"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "узловатый и немного колючий"

/datum/sprite_accessory/penis/barbknot_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "barbknot"
	name = "Barbed, Knotted (New Tg)"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "узловатый и немного колючий"

/datum/sprite_accessory/penis/tapered
	icon_state = "tapered"
	name = "Tapered"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "утончённый к концу"

/datum/sprite_accessory/penis/tapered_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "tapered"
	name = "Tapered (New Tg)"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	taur_dimension_x = 64
	ru_name = "утончённый к концу"

/datum/sprite_accessory/penis/taperedbarbed
	icon_state = "barbtapered"
	name = "Tapered Barbed"
	taur_icon = 'icons/obj/genitals/taur_penis_onmob.dmi'
	ru_name = "утончённый к концу и покрыт шипами"

/datum/sprite_accessory/penis/tentacle
	icon_state = "tentacle"
	name = "Tentacled"
	ru_name = "тентяклевидный"

/datum/sprite_accessory/penis/tentacle_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "tentacle"
	name = "Tentacled (New Tg)"
	ru_name = "тентяклевидный"

/datum/sprite_accessory/penis/hemi
	icon_state = "hemi"
	name = "Hemi"
	ru_name = "двойной"

/datum/sprite_accessory/penis/hemi_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "hemi"
	name = "Hemi (New Tg)"
	ru_name = "двойной"

/datum/sprite_accessory/penis/hemiknot
	icon_state = "hemiknot"
	name = "Knotted Hemi"
	ru_name = "двойной узловатый"

/datum/sprite_accessory/penis/hemiknot_new
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "hemiknot"
	name = "Knotted Hemi (New Tg)"
	ru_name = "двойной узловатый"

/datum/sprite_accessory/penis/barbedhemiknot
	icon_state = "bhemiknot"
	name = "Barbed, Knotted Hemi"
	ru_name = "двойной, узловатый и немного колючий"

/datum/sprite_accessory/penis/thick
	icon_state = "thick"
	name = "Thick"
	ru_name = "обрезанный"

/datum/sprite_accessory/penis/nondescript
	icon = 'modular_bluemoon/icons/obj/genitals/penis_onmob.dmi'
	icon_state = "nondescript"
	name = "Thick (New Tg)"
	ru_name = "обрезанный"

//Testicles
/datum/sprite_accessory/testicles
	icon = 'icons/obj/genitals/testicles_onmob.dmi'
	icon_state = "testicle"
	name = "testicle"		//the preview name of the accessory
	color_src = "balls_color"
	mutant_part_string = "testicles"

/datum/sprite_accessory/testicles/single
	icon_state = "single"
	name = "Single" //Single as "single pair", for clarity.

/datum/sprite_accessory/testicles/single_new
	icon = 'modular_bluemoon/icons/obj/genitals/testicles_onmob.dmi'
	icon_state = "single"
	name = "Single (New Tg)"

/datum/sprite_accessory/testicles/hidden
	icon_state = "hidden"
	name = "Hidden" //not sure why these were missing, but I'm pretty certain people might want these.

/datum/sprite_accessory/testicles/sheath
	icon_state = "sheath"
	name = "Sheath"

/datum/sprite_accessory/testicles/sheath_new
	icon = 'modular_bluemoon/icons/obj/genitals/testicles_onmob.dmi'
	icon_state = "sheath"
	name = "Sheath (New Tg)"

//Vaginas
/datum/sprite_accessory/vagina
	icon = 'icons/obj/genitals/vagina_onmob.dmi'
	name = "vagina"
	color_src = "vag_color"
	alt_aroused = TRUE
	mutant_part_string = "vagina"

/datum/sprite_accessory/vagina/human
	icon_state = "human"
	name = "Human"

/datum/sprite_accessory/vagina/tentacles
	icon_state = "tentacle"
	name = "Tentacle"

/datum/sprite_accessory/vagina/dentata
	icon_state = "dentata"
	name = "Dentata"

/datum/sprite_accessory/vagina/hairy //BlueMoon Edit
	icon_state = "hairy"
	name = "Hairy"

/datum/sprite_accessory/vagina/spade //BlueMoon Edit
	icon_state = "spade"
	name = "Spade"

/datum/sprite_accessory/vagina/furred //BlueMoon Edit
	icon_state = "furred"
	name = "Furred"

/datum/sprite_accessory/vagina/gaping
	icon_state = "gaping"
	name = "Gaping"

/datum/sprite_accessory/vagina/cloaca
	name = "cloaca"
	icon_state = "cloaca"
//BlueMoon Edit
/datum/sprite_accessory/vagina/feline
	icon_state = "furred"
	name = "Feline"

/datum/sprite_accessory/vagina/equine
	icon_state = "gaping"
	name = "Equine"

/datum/sprite_accessory/vagina/cervine
	icon_state = "gaping"
	name = "Cervine"

/datum/sprite_accessory/vagina/sergal
	icon_state = "sergal"
	name = "Sergal"

/datum/sprite_accessory/vagina/hemi
	icon_state = "human"
	name = "Hemi"

/datum/sprite_accessory/vagina/puffy
	icon_state = "hairy"
	name = "Puffy"

/datum/sprite_accessory/vagina/teshari
	name = "Cloaca (For Teshari Only)"
	icon_state = "cloaca_teshari"
//BlueMoon Edit End

//BREASTS BE HERE
/datum/sprite_accessory/breasts
	icon = 'icons/obj/genitals/breasts_onmob.dmi'
	name = "breasts"
	color_src = "breasts_color"
	mutant_part_string = "breasts"

/datum/sprite_accessory/breasts/pair
	icon_state = "pair"
	name = "Pair"

/datum/sprite_accessory/breasts/quad
	icon_state = "quad"
	name = "Quad"

/datum/sprite_accessory/breasts/sextuple
	icon_state = "sextuple"
	name = "Sextuple"

//BUTT
/datum/sprite_accessory/butt
	icon = 'icons/obj/genitals/butt_onmob.dmi'
	icon_state = "butt"
	name = "butt"
	color_src = "butt_color"
	mutant_part_string = "butt"

/datum/sprite_accessory/butt
	icon = 'modular_splurt/icons/obj/genitals/butt_onmob.dmi'

/datum/sprite_accessory/butt/pair
	icon_state = "pair"
	name = "Pair"

// В исходном DMI оба профиля лежат за руками. Для одежды, поверх которой они
// должны быть видны, меняем только боковые кадры между двумя штатными слоями.
/datum/sprite_accessory/butt/pair/proc/raised_profile_icon(state_prefix)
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
/datum/sprite_accessory/belly
	icon = 'modular_splurt/icons/obj/genitals/belly_onmob.dmi'
	icon_state = "belly"
	name = "belly"
	color_src = "belly_color"
	mutant_part_string = "belly"

//there literally shouldn't be any other ass types besides one because that'd be weird, this is just here to keep things consistent for the genital system.
/datum/sprite_accessory/belly/pair
	icon_state = "pair"
	name = "Pair"

/datum/sprite_accessory/anus
	icon = 'modular_splurt/icons/obj/genitals/anus_onmob.dmi'
	icon_state = "anus"
	name = "anus"
	color_src = "anus_color"

/datum/sprite_accessory/anus/donut
	icon_state = DEF_ANUS_SHAPE
	name = DEF_ANUS_SHAPE

/datum/sprite_accessory/anus/squished
	icon_state = "squished"
	name = "squished"
