/obj/item/bodypart/head
	name = BODY_ZONE_HEAD
	ru_name = "голова"
	ru_name_v = "голове"
	ru_name_y = "голову"
	ru_name_capital = "Голова"
	desc = "Didn't make sense not to live for fun, your brain gets smart but your head gets dumb."
	icon = 'icons/mob/human_parts.dmi'
	icon_state = "default_human_head"
	max_damage = 200
	body_zone = BODY_ZONE_HEAD
	body_part = HEAD
	w_class = WEIGHT_CLASS_BULKY //Quite a hefty load
	slowdown = 1 //Balancing measure
	throw_range = 2 //No head bowling
	as_mob_layer = HEAD_PART_LAYER
	px_x = 0
	px_y = -8
	stam_damage_coeff = 1
	max_stamina_damage = 0 //Setting this to 0 since this has the same exact effects as the chest when disabled

	dropped_size = 1.25

	var/mob/living/brain/brainmob = null //The current occupant.
	var/obj/item/organ/brain/brain = null //The brain organ

	//Limb appearance info:
	var/real_name = "" //Replacement name
	//Hair colour and style
	var/hair_color = "000"
	var/hair_style = "Bald"
	var/hair_alpha = 255
	//Facial hair colour and style
	var/facial_hair_color = "000"
	var/facial_hair_style = "Shaved"
	/// Saved with the rest of the head's appearance when it loses its owner.
	var/list/detached_hair_paint
	//Eye Colouring

	var/obj/item/organ/eyes/eyes = null

	var/lip_style = null
	var/lip_color = "white"

	var/stored_lipstick_trait

	//If the head is a special sprite
	var/custom_head

	wound_resistance = 10
	scars_covered_by_clothes = FALSE
	// После отделения головы владельца уже нет, а вид мог хранить мозг в другом месте.
	var/expects_brain = TRUE

/// Отрезанная голова хранит мозг, мозгомоба и глаза жёсткими ссылками. Своего
/// Destroy у неё не было, поэтому qdel головы уводил содержимое в qdel штатным
/// contents-циклом /atom/movable/Destroy, но три поля оставались забиты
/// покойниками - одна голова тянула за собой три hard delete.
/obj/item/bodypart/head/Destroy()
	// Сначала родитель: он и уносит содержимое головы в qdel.
	. = ..()
	brainmob = null
	brain = null
	eyes = null

/obj/item/bodypart/head/can_dismembered()
	if(owner && !((owner.stat == DEAD) || owner.InFullCritical()))
		return FALSE
	return ..()

// Вернуть разум в мозг перед извлечением или пересадкой, даже если его отвергнет реципиент.
/obj/item/bodypart/head/proc/restore_brainmob()
	if(!brainmob)
		return
	brainmob.container = null
	if(brainmob.loc != brain)
		brainmob.doMove(brain)
	brain.brainmob = brainmob
	brainmob = null

/obj/item/bodypart/head/drop_organs(mob/user)
	var/turf/T = get_turf(src)
	if(!is_robotic_limb())
		playsound(T, 'sound/misc/splort.ogg', 50, 1, -1)
	for(var/obj/item/I in src)
		if(I == brain)
			if(user)
				user.visible_message("<span class='warning'>[user] saws [src] open and pulls out a brain!</span>", "<span class='notice'>You saw [src] open and pull out a brain.</span>")
			restore_brainmob()
			brain.forceMove(T)
			brain = null
			update_icon_dropped()
		else
			if(istype(I, /obj/item/reagent_containers/pill))
				for(var/datum/action/item_action/hands_free/activate_pill/AP in I.actions)
					qdel(AP)
			// Глаза уезжают из головы наравне с остальным содержимым, но поле eyes
			// оставалось на них ссылкой: голова жила дальше и держала орган.
			if(I == eyes)
				eyes = null
			I.forceMove(T)

/obj/item/bodypart/head/update_limb(dropping_limb, mob/living/carbon/source)
	var/mob/living/carbon/C
	if(source)
		C = source
	else
		C = owner

	if(!C)
		return

	if(dropping_limb)
		detached_hair_paint = null
		expects_brain = C.brain_in_head()

	real_name = C.real_name
	if(HAS_TRAIT(C, TRAIT_HUSK))
		real_name = "Unknown"
		hair_style = "Bald"
		facial_hair_style = "Shaved"
		lip_style = null
		stored_lipstick_trait = null

	else if(!animal_origin)
		var/mob/living/carbon/human/H = C
		var/datum/species/S = H.dna?.species
		if(S)
			//Facial hair
			if(H.facial_hair_style && (FACEHAIR in S.species_traits) && facial_hair_matches_species(H.facial_hair_style, S.id)) // Bluemoon EDIT
				facial_hair_style = H.facial_hair_style
				if(S.hair_color)
					if(S.hair_color == "mutcolor")
						facial_hair_color = H.dna.features["mcolor"]
					else
						facial_hair_color = S.hair_color
				else
					facial_hair_color = H.facial_hair_color
				hair_alpha = S.hair_alpha
			else
				facial_hair_style = "Shaved"
				facial_hair_color = "000"
				hair_alpha = 255
			//Hair
			if(H.hair_style && (HAIR in S.species_traits))
				hair_style = H.hair_style
				if(S.hair_color)
					if(S.hair_color == "mutcolor")
						hair_color = H.dna.features["mcolor"]
					else
						hair_color = S.hair_color
				else
					hair_color = H.hair_color
				hair_alpha = S.hair_alpha
			else
				hair_style = "Bald"
				hair_color = "000"
				hair_alpha = initial(hair_alpha)
			if(dropping_limb && ishuman(H) && !is_robotic_limb(FALSE))
				detached_hair_paint = list()
				hair_paint_capture(H, detached_hair_paint)
			// lipstick
			if(H.lip_style && (LIPS in S.species_traits))
				lip_style = H.lip_style
				lip_color = H.lip_color
			else
				lip_style = null
				lip_color = "white"
	..()

/obj/item/bodypart/head/update_icon_dropped()
	if(custom_head)
		return
	var/list/standing = get_limb_icon(1)
	if(!standing.len)
		icon_state = initial(icon_state)//no overlays found, we default back to initial icon.
		return
	for(var/image/I in standing)
		I.pixel_x = px_x
		I.pixel_y = px_y
	add_overlay(standing)

/obj/item/bodypart/head/get_limb_icon(dropped, ignore_brain = FALSE)
	if(custom_head)
		return
	cut_overlays()
	. = ..()
	if(dropped) //certain overlays only appear when the limb is being detached from its owner.

		if(!is_robotic_limb(FALSE)) //having a robotic head hides certain features.
			//facial hair
			if(facial_hair_style)
				var/datum/sprite_accessory/S = GLOB.facial_hair_styles_list[facial_hair_style]
				if(S)
					var/mutable_appearance/facial_overlay = mutable_appearance(S.icon, S.icon_state, -HAIR_LAYER)
					facial_overlay.color = "#" + facial_hair_color
					facial_overlay.alpha = hair_alpha
					var/list/paint = detached_hair_paint?["facial_hair_paint"]
					if(paint?["style"] == facial_hair_style)
						facial_overlay.pixel_x = paint["offset_x"]
						facial_overlay.pixel_y = paint["offset_y"]
						appearance_paint_apply(facial_overlay, paint)
						// The dropped head sets pixel_x/y for all overlays after this proc.
						facial_overlay.pixel_w += facial_overlay.pixel_x - paint["offset_x"]
						facial_overlay.pixel_z += facial_overlay.pixel_y - paint["offset_y"]
					. += facial_overlay

			if(expects_brain && !brain && !ignore_brain)
				var/image/debrain_overlay = image(layer = -HAIR_LAYER, dir = SOUTH)
				if(animal_origin == ALIEN_BODYPART)
					debrain_overlay.icon = 'icons/mob/animal_parts.dmi'
					debrain_overlay.icon_state = "debrained_alien"
				else if(animal_origin == LARVA_BODYPART)
					debrain_overlay.icon = 'icons/mob/animal_parts.dmi'
					debrain_overlay.icon_state = "debrained_larva"
				else if(!(NOBLOOD in species_flags_list))
					debrain_overlay.icon = 'icons/mob/human_parts.dmi'
					debrain_overlay.icon_state = "debrained"
				. += debrain_overlay
			else
				var/datum/sprite_accessory/S2 = GLOB.hair_styles_list[hair_style]
				if(S2)
					var/mutable_appearance/hair_overlay = mutable_appearance(S2.icon, S2.icon_state, -HAIR_LAYER)
					hair_overlay.color = "#" + hair_color
					hair_overlay.alpha = hair_alpha
					var/list/paint = detached_hair_paint?["hair_paint"]
					if(paint?["style"] == hair_style)
						hair_overlay.pixel_x = paint["offset_x"]
						hair_overlay.pixel_y = paint["offset_y"]
						appearance_paint_apply(hair_overlay, paint)
						hair_overlay.pixel_w += hair_overlay.pixel_x - paint["offset_x"]
						hair_overlay.pixel_z += hair_overlay.pixel_y - paint["offset_y"]
					. += hair_overlay

		// lipstick
		if(lip_style)
			var/mutable_appearance/lips_overlay = mutable_appearance('icons/mob/lips.dmi', "lips_[lip_style]", -BODY_LAYER, SOUTH)
			lips_overlay.category = "HEAD"
			lips_overlay.color = lip_color
			. += lips_overlay

		// eyes
		if(eyes || ignore_brain)
			var/left_state = DEFAULT_LEFT_EYE_STATE
			var/right_state = DEFAULT_RIGHT_EYE_STATE
			var/eye_type = owner?.dna?.species?.eye_type
			if(eye_type in GLOB.eye_types)
				left_state = eye_type + "_left_eye"
				right_state = eye_type + "_right_eye"
			var/eye_icon = 'icons/mob/hair.dmi' // Bluemoon ADD
			if((!eye_type || eye_type == "vox") && is_organic_limb() && is_vox_body_model_icon(base_bp_icon)) // Bluemoon ADD
				eye_icon = base_bp_icon
				left_state = "vox_left_eye"
				right_state = "vox_right_eye"
			if(left_state != DEFAULT_NO_EYE_STATE)
				var/mutable_appearance/left_eye = mutable_appearance(eye_icon, left_state, -BODY_LAYER, SOUTH) // Bluemoon EDIT
				left_eye.category = "HEAD"
				if(eyes?.left_eye_color)
					left_eye.color = "#" + eyes.left_eye_color
				. += left_eye
			if(right_state != DEFAULT_NO_EYE_STATE)
				var/mutable_appearance/right_eye = mutable_appearance(eye_icon, right_state, -BODY_LAYER, SOUTH) // Bluemoon EDIT
				right_eye.category = "HEAD"
				if(eyes?.right_eye_color)
					right_eye.color = "#" + eyes.right_eye_color
				. += right_eye
		else
			var/eyes_overlay = image('icons/mob/hair.dmi', "eyes_missing", -BODY_LAYER, SOUTH)
			. += eyes_overlay

/// Цвет век: тот же цвет, которым окрашивается голова.
/obj/item/bodypart/head/proc/get_eyelid_color()
	var/draw_color = mutation_color || species_color
	if(draw_color)
		return "#[draw_color]"
	if(skin_tone)
		return SKINTONE2HEX(skin_tone)
	return null

/obj/item/bodypart/head/monkey
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "default_monkey_head"
	animal_origin = MONKEY_BODYPART

/obj/item/bodypart/head/alien
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "alien_head"
	px_x = 0
	px_y = 0
	dismemberable = 0
	max_damage = 500
	animal_origin = ALIEN_BODYPART

/obj/item/bodypart/head/devil
	dismemberable = 0
	max_damage = 5000
	animal_origin = DEVIL_BODYPART

/obj/item/bodypart/head/larva
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "larva_head"
	px_x = 0
	px_y = 0
	dismemberable = 0
	max_damage = 50
	animal_origin = LARVA_BODYPART
