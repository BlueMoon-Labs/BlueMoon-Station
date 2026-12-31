/obj/item/clothing/shoes/archangel_boots
	name = "Archangel Group boots"
	desc = "A pair of fancy boots of Archangel Group."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes.dmi'
	icon_state = "archangel_boots"

/obj/item/clothing/shoes/jackboots/sec/white
	name = "white jackboots"
	desc = "Security jackboots in white colors."
	icon_state = "jackboots_sec_white"
	item_state = "jackboots_sec_white"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/shoes/breadboots
	name = "Breadshoe"
	desc = "Эти ботинки выглядят настолько съедобно, что даже хочется попробовать их на вкус. Правда, компания UniShoesInc не несёт ответственности за попытки поедания реплики булочного изделия."
	icon_state = "breadshoe"
	item_state = "breadshoe"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes_digi.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/shoes/breadboots/Initialize()
	. = ..()
	AddComponent(/datum/component/squeak, list('modular_bluemoon/sound/items/bread_step.ogg' = 1), 75)

/obj/item/clothing/shoes/breadboots/baguette
	name = "Baguetteshoe"
	icon_state = "baguetteshoe"
	item_state = "baguetteshoe"

/obj/item/clothing/shoes/jackboots/tall/soviet_jackboots
	name = "Soviet Black Jackboots"
	desc = "High-quality clothes made of a mixture of fleece and cotton. The logo in the form of an eagle and the caption of the Strategic Assault Tactical Team are visible on the tag. If you inhale the smell, you can smell the slices of a war crime."

/obj/item/clothing/shoes/jackboots/tall/mu88_boots
	name = "M.U. 88 New hope boots"
	desc = "Ботфорты, практически доходящие до бёдер своего носителя. Основной материал или сплав, из которых выполнен данных элемент одежды определить сложно, хоть и по прочности и класса брони напоминает соединение кевлара, лёгкого металла и карбона. Каркас подвижный, не стесняет движения своего носителя, самая подвижная часть расположена в месте колена. Не требует внешней зарядки, несмотря на установленную механическую часть. В незаметной части сапога имеется небольшой логотип в виде чёрной розы, а рядом надпись - Black Rose atelier."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes_digi.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	icon_state = "mu88_boots"
	item_state = "mu88_boots"

///////////////////////////////////////////////

/obj/item/clothing/shoes/exo_legs
	name = "Exo-legs"
	desc = "Адаптирующие вес под собой, современные протезы для ходьбы"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE | STYLE_NO_ANTHRO_ICON
	body_parts_covered = GROIN
	icon_state = "exo_legs"
	item_state = "exo_legs"
	var/list/poly_colors = list("#ffffff")

/obj/item/clothing/shoes/exo_legs/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/effects/footstep/exo_footstep-1.ogg' = 1), 100)
	AddElement(/datum/element/polychromic, poly_colors, 1)

/obj/item/clothing/shoes/blood_boots
	name = "crimson aristocracy boots"
	desc = "Leather boots of burgundy shades, stitched with blood-red thread."
	icon_state = "blood_boots"
	item_state = "blood_boots"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes_digi.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/shoes/black_sneakers
	name = "black sneakers"
	desc = "Black sneakers from limited collection. The label reads: 'Harr'."
	icon_state = "black_sneakers"
	item_state = "black_sneakers"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes.dmi'

/obj/item/modkit/formal_concord_boots_kit
	name = "Formal concord boots Kit"
	desc = "A modkit for making a MOPP boots into a Formal concord boots."
	icon_state = "boots_kit"
	product = /obj/item/clothing/shoes/jackboots/cbrn/mopp/formal_concord_boots
	fromitem = list(/obj/item/clothing/shoes/jackboots/cbrn/mopp)

/obj/item/clothing/shoes/jackboots/cbrn/mopp/formal_concord_boots
	name = "Formal concord boots"
	desc = "Удивительно, но в обувь не напихать ничего, кроме повышенного комфорта - данная обувь обладает отличными характеристиками для длительного ношения - не смотря на защищённость, лапы легко дышат, подошва подстроена под узкую стопу, а внутренние части обиты дорогой синтетикой."
	icon_state = "formal_concord_boots"
	item_state = "formal_concord_boots"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes_digi.dmi'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/clothing/shoes/jackboots/cbrn/mopp/formal_concord_boots)

/obj/effect/decal/cleanable/husky_footprint
	name = "snowy footprints"
	desc = "Frosty little boot prints left in the snow."
	icon = 'modular_bluemoon/fluffs/icons/effects/husky_footprints.dmi'
	icon_state = "husky_step_left"
	alpha = 210
	mergeable_decal = FALSE
	var/lifetime = 3 SECONDS
	var/fade_time = 1 SECONDS

/obj/effect/decal/cleanable/husky_footprint/Initialize(mapload, step_dir, step_state)
	. = ..()
	if(step_dir)
		setDir(step_dir)
	if(step_state)
		icon_state = step_state
	addtimer(CALLBACK(src, PROC_REF(melt)), lifetime - fade_time)

/obj/effect/decal/cleanable/husky_footprint/proc/melt()
	if(QDELETED(src))
		return
	animate(src, alpha = 0, time = fade_time)
	QDEL_IN(src, fade_time)

/datum/action/item_action/toggle_husky_footprints
	name = "Husky Footprints"
	desc = "Toggle the snowy pawprints left by your Husky winter boots."
	icon_icon = 'modular_bluemoon/fluffs/icons/mob/actions/husky_boots_toggle.dmi'
	button_icon_state = "husky_boots_on"

/datum/action/item_action/toggle_husky_footprints/UpdateButton(atom/movable/screen/movable/action_button/button, status_only = FALSE, force = FALSE)
	var/obj/item/clothing/shoes/jackboots/toeless/husky_boots/boots = target
	if(istype(boots))
		button_icon_state = boots.footprints_enabled ? "husky_boots_on" : "husky_boots_off"
		desc = boots.footprints_enabled ? "Snowy footprints are on. Click to turn them off." : "Snowy footprints are off. Click to turn them on."
	return ..()

/obj/item/clothing/shoes/jackboots/toeless/husky_boots
	name = "Husky winter boots"
	desc = "Insulated little boots—soft on the inside, firm on the outside!"
	icon_state = "husky_boots"
	item_state = "husky_boots"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes_digi.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE
	actions_types = list(/datum/action/item_action/toggle_husky_footprints)
	var/next_step_state = "husky_step_left"
	var/footprints_enabled = TRUE

/obj/item/clothing/shoes/jackboots/toeless/husky_boots/ui_action_click(mob/user, actiontype)
	if(istype(actiontype, /datum/action/item_action/toggle_husky_footprints))
		toggle_footprints(user)
		return TRUE
	return ..()

/obj/item/clothing/shoes/jackboots/toeless/husky_boots/proc/toggle_footprints(mob/user)
	footprints_enabled = !footprints_enabled
	if(!footprints_enabled)
		next_step_state = "husky_step_left"
	if(user)
		to_chat(user, span_notice("You [footprints_enabled ? "enable" : "disable"] the snowy footprints of \the [src]."))
		user.balloon_alert(user, "footprints [footprints_enabled ? "on" : "off"]")
	for(var/datum/action/item_action/toggle_husky_footprints/action in actions)
		action.UpdateButtons()
	return footprints_enabled

/obj/item/clothing/shoes/jackboots/toeless/husky_boots/step_action()
	. = ..()
	if(!footprints_enabled)
		return
	var/mob/living/carbon/human/wearer = loc
	if(!istype(wearer) || wearer.lying || wearer.buckled)
		return
	var/turf/open/floor/floor = get_turf(wearer)
	if(!istype(floor) || !wearer.has_gravity(floor))
		return
	var/step_dir = wearer.dir
	if(!(step_dir in list(SOUTH, NORTH, EAST, WEST)))
		step_dir = SOUTH
	new /obj/effect/decal/cleanable/husky_footprint(floor, step_dir, next_step_state)
	next_step_state = next_step_state == "husky_step_left" ? "husky_step_right" : "husky_step_left"

/obj/effect/decal/cleanable/fire_racer_footprint
	name = "blazing bootprints"
	desc = "Fiery boot prints still crackling with embers."
	icon = 'modular_bluemoon/fluffs/icons/effects/fire_racer_footprints.dmi'
	icon_state = "fire_step_left"
	alpha = 235
	mergeable_decal = FALSE
	var/lifetime = 4 SECONDS
	var/fade_time = 1 SECONDS
	var/fading = FALSE
	var/image/emissive_glow

/obj/effect/decal/cleanable/fire_racer_footprint/Initialize(mapload, step_dir, step_state)
	. = ..()
	if(step_dir)
		setDir(step_dir)
	if(step_state)
		icon_state = step_state
	add_emissive_glow()
	addtimer(CALLBACK(src, PROC_REF(melt)), lifetime - fade_time)

/obj/effect/decal/cleanable/fire_racer_footprint/proc/add_emissive_glow()
	if(emissive_glow)
		cut_overlay(emissive_glow)
	emissive_glow = image(icon, icon_state = icon_state, layer = FLOAT_LAYER)
	SET_PLANE_EXPLICIT(emissive_glow, EMISSIVE_PLANE, src)
	emissive_glow.alpha = alpha
	emissive_glow.color = GLOB.emissive_color
	emissive_glow.appearance_flags |= EMISSIVE_APPEARANCE_FLAGS
	emissive_glow.dir = dir
	add_overlay(emissive_glow)

/obj/effect/decal/cleanable/fire_racer_footprint/proc/melt()
	if(QDELETED(src) || fading)
		return
	fading = TRUE
	animate(src, alpha = 0, time = fade_time)
	if(emissive_glow)
		animate(emissive_glow, alpha = 0, time = fade_time)
	QDEL_IN(src, fade_time)

/datum/action/item_action/toggle_fire_racer_footprints
	name = "Fire Racer Footprints"
	desc = "Toggle the blazing bootprints left by your fire racer boots."
	icon_icon = 'modular_bluemoon/fluffs/icons/mob/actions/fire_racer_boots_toggle.dmi'
	button_icon_state = "fire_boots_on"

/datum/action/item_action/toggle_fire_racer_footprints/UpdateButton(atom/movable/screen/movable/action_button/button, status_only = FALSE, force = FALSE)
	var/obj/item/clothing/shoes/jackboots/toeless/fire_racer_boots/boots = target
	if(istype(boots))
		button_icon_state = boots.footprints_enabled ? "fire_boots_on" : "fire_boots_off"
		desc = boots.footprints_enabled ? "Blazing bootprints are on. Click to turn them off." : "Blazing bootprints are off. Click to turn them on."
	return ..()

/obj/item/clothing/shoes/jackboots/toeless/fire_racer_boots
	name = "fire racer boots"
	desc = "Sleek black racing boots with molten soles. Every step leaves a blazing bootprint that flickers like embers."
	icon_state = "fire_racer_boots"
	item_state = "fire_racer_boots"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/shoes_digi.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE
	actions_types = list(/datum/action/item_action/toggle_fire_racer_footprints)
	var/next_step_state = "fire_step_left"
	var/footprints_enabled = TRUE
	/// Максимум одновременно оставленных следов (тайлов) от одной пары ботинок.
	var/footprint_trail_limit = 1
	var/list/obj/effect/decal/cleanable/fire_racer_footprint/trail_footprints = list()

/obj/item/clothing/shoes/jackboots/toeless/fire_racer_boots/dropped(mob/user)
	trail_footprints.Cut()
	return ..()

/obj/item/clothing/shoes/jackboots/toeless/fire_racer_boots/ui_action_click(mob/user, actiontype)
	if(istype(actiontype, /datum/action/item_action/toggle_fire_racer_footprints))
		toggle_footprints(user)
		return TRUE
	return ..()

/obj/item/clothing/shoes/jackboots/toeless/fire_racer_boots/proc/toggle_footprints(mob/user)
	footprints_enabled = !footprints_enabled
	if(!footprints_enabled)
		next_step_state = "fire_step_left"
	if(user)
		to_chat(user, span_notice("You [footprints_enabled ? "enable" : "disable"] the blazing footprints of \the [src]."))
		user.balloon_alert(user, "footprints [footprints_enabled ? "on" : "off"]")
	for(var/datum/action/item_action/toggle_fire_racer_footprints/action in actions)
		action.UpdateButtons()
	return footprints_enabled

/obj/item/clothing/shoes/jackboots/toeless/fire_racer_boots/step_action()
	. = ..()
	if(!footprints_enabled)
		return
	var/mob/living/carbon/human/wearer = loc
	if(!istype(wearer) || wearer.lying || wearer.buckled)
		return
	var/turf/open/floor/floor = get_turf(wearer)
	if(!istype(floor) || !wearer.has_gravity(floor))
		return
	var/step_dir = wearer.dir
	if(!(step_dir in list(SOUTH, NORTH, EAST, WEST)))
		step_dir = SOUTH
	var/use_paws = FALSE
	if(wearer.dna?.species && (DIGITIGRADE in wearer.dna.species.species_traits))
		use_paws = TRUE
	var/step_state = next_step_state
	if(use_paws)
		step_state = next_step_state == "fire_step_left" ? "fire_paw_left" : "fire_paw_right"
	for(var/i = length(trail_footprints) to 1 step -1)
		var/obj/effect/decal/cleanable/fire_racer_footprint/previous = trail_footprints[i]
		if(QDELETED(previous))
			trail_footprints.Cut(i, i + 1)
	var/obj/effect/decal/cleanable/fire_racer_footprint/footprint = new(floor, step_dir, step_state)
	trail_footprints += footprint
	while(length(trail_footprints) > footprint_trail_limit)
		var/obj/effect/decal/cleanable/fire_racer_footprint/oldest = trail_footprints[1]
		trail_footprints.Cut(1, 2)
		if(!QDELETED(oldest))
			oldest.melt()
	next_step_state = next_step_state == "fire_step_left" ? "fire_step_right" : "fire_step_left"
