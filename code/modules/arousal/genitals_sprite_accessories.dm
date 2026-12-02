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

//DICKS,COCKS,PENISES,WHATEVER YOU WANT TO CALL THEM
/datum/sprite_accessory/penis
	icon = 'icons/obj/genitals/penis_onmob.dmi'
	name = "penis"			//the preview name of the accessory
	color_src = "cock_color"
	alt_aroused = TRUE
	feat_taur = "cock_taur"
	var/ru_name = "человеческий"
	mutant_part_string = "penis"
	var/list/sprite_sizes
	var/list/taur_sprite_sizes

/datum/sprite_accessory/penis/proc/get_sprite_sizes(use_taur, aroused)
	var/list/sizes = use_taur ? taur_sprite_sizes : sprite_sizes
	if(!sizes)
		var/sprite_icon = use_taur ? taur_icon : icon
		var/list/both = list(COCK_SPRITE_SIZE_AUTO)
		var/list/flaccid = list(COCK_SPRITE_SIZE_AUTO)
		var/list/erect = list(COCK_SPRITE_SIZE_AUTO)
		for(var/sprite_size in GLOB.cock_sprite_sizes)
			if(sprite_size == COCK_SPRITE_SIZE_AUTO)
				continue
			var/state_prefix = "[ORGAN_SLOT_PENIS]_[icon_state]_[sprite_size]"
			var/has_flaccid = resolve_penis_sprite_state(sprite_icon, state_prefix, FALSE, FALSE, "FRONT") || resolve_penis_sprite_state(sprite_icon, state_prefix, FALSE, FALSE, "BEHIND")
			var/has_erect = has_flaccid
			if(alt_aroused)
				has_erect = resolve_penis_sprite_state(sprite_icon, state_prefix, FALSE, TRUE, "FRONT") || resolve_penis_sprite_state(sprite_icon, state_prefix, FALSE, TRUE, "BEHIND")
			if(has_flaccid)
				flaccid += sprite_size
			if(has_erect)
				erect += sprite_size
			if(has_flaccid && has_erect)
				both += sprite_size

		sizes = list("both" = both, "flaccid" = flaccid, "erect" = erect)
		if(use_taur)
			taur_sprite_sizes = sizes
		else
			sprite_sizes = sizes
	return sizes[isnull(aroused) ? "both" : (aroused ? "erect" : "flaccid")]

/proc/get_cock_sprite_sizes(shape, list/features, has_taur, aroused)
	var/datum/sprite_accessory/penis/accessory = GLOB.cock_shapes_list[shape]
	if(!accessory)
		var/static/list/auto_only = list(COCK_SPRITE_SIZE_AUTO)
		return auto_only
	var/use_taur = FALSE
	if(has_taur && accessory.taur_icon && (!accessory.feat_taur || features[accessory.feat_taur]))
		var/datum/sprite_accessory/taur/taur = GLOB.taur_list[features["taur"]]
		use_taur = !!(taur?.taur_mode & accessory.accepted_taurs)
	return accessory.get_sprite_sizes(use_taur, aroused)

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
