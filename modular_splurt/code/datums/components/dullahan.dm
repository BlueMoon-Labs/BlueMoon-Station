#define HEAD_ACCESSORIES_PATHS list(\
							/obj/item/clothing/head = 'icons/mob/clothing/head.dmi',\
							/obj/item/clothing/glasses = 'icons/mob/clothing/eyes.dmi',\
							/obj/item/reagent_containers/glass/bucket = 'icons/mob/clothing/head.dmi',\
							/obj/item/reagent_containers/rag/towel = 'icons/mob/clothing/head.dmi',\
							/obj/item/paper = 'icons/mob/clothing/head.dmi',\
							/obj/item/nullrod/fedora = 'icons/mob/clothing/head.dmi',\
							)

/obj/item/organ/eyes/dullahan
	tint = 0

/datum/component/neckfire
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS
	var/mutable_appearance/neck_fire

	var/color

	var/obj/effect/dummy/luminescent_glow/glowth
	var/datum/action/neckfire/neck_act

	var/light = 1
	var/is_glowing = FALSE
	// Настройка игрока сохраняется, пока активный источник света погашен смертью.
	var/glow_enabled = FALSE

/datum/component/neckfire/Initialize(fire_color)
	. = ..()
	if(!ishuman(parent) || !HAS_TRAIT(parent, TRAIT_DULLAHAN))
		return COMPONENT_INCOMPATIBLE
	neck_fire = mutable_appearance('modular_splurt/icons/mob/dullahan_neckfire.dmi')
	neck_fire.icon_state = "neckfire"

	src.color = "#[fire_color]"
	lit(color)
	RegisterSignal(parent, COMSIG_MOB_STATCHANGE, PROC_REF(on_status_changed))
	RegisterSignal(parent, list(SIGNAL_TRAIT(TRAIT_DULLAHAN), SIGNAL_REMOVETRAIT(TRAIT_DULLAHAN)), PROC_REF(on_dullahan_lost))

/datum/component/neckfire/InheritComponent(datum/component/neckfire/other, i_am_original, fire_color)
	if(!i_am_original)
		return
	color = other ? other.color : "#[fire_color]"
	if(other)
		// Готовый дубликат больше не должен снимать общий по виду оверлей при удалении.
		other.unlit(parent)
		other.neck_fire = null
	lit(color)

/datum/component/neckfire/proc/on_status_changed(mob/living/carbon/human/body, new_stat, old_stat)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent || body.stat != new_stat)
		return
	if(new_stat == DEAD)
		unlit(body)
	else if(old_stat == DEAD)
		lit(color)

/datum/component/neckfire/proc/on_dullahan_lost(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	if(body == parent && !HAS_TRAIT(body, TRAIT_DULLAHAN))
		qdel(src)

/datum/component/neckfire/proc/lit(fire_color)
	var/mob/living/carbon/human/body = parent

	if(QDELETED(src) || QDELETED(body) || !neck_fire || body.stat == DEAD || !HAS_TRAIT(body, TRAIT_DULLAHAN))
		return

	body.cut_overlay(neck_fire)
	neck_fire.icon_state = "neckfire"
	neck_fire.color = fire_color
	if(QDELETED(neck_act))
		neck_act = new /datum/action/neckfire(src)
		neck_act.Grant(body)
	if(glow_enabled)
		if(QDELETED(glowth))
			glowth = new(body)
		glowth.set_light(light, light, color)
		is_glowing = TRUE

	body.add_overlay(neck_fire)

/datum/component/neckfire/proc/unlit(mob/living/carbon/body)
	if(neck_fire && !QDELETED(body))
		body.cut_overlay(neck_fire)
	QDEL_NULL(neck_act)
	QDEL_NULL(glowth)
	is_glowing = FALSE

/datum/component/neckfire/Destroy(force=FALSE, silent=FALSE)
	UnregisterSignal(parent, list(COMSIG_MOB_STATCHANGE, SIGNAL_TRAIT(TRAIT_DULLAHAN), SIGNAL_REMOVETRAIT(TRAIT_DULLAHAN)))
	unlit(parent)
	neck_fire = null
	return ..()


/datum/action/neckfire
	name = "Toggle Neckfire Glow"
	icon_icon = 'modular_splurt/icons/mob/dullahan_neckfire.dmi'
	button_icon_state = "neckfire_action"

/datum/action/neckfire/Trigger()
	. = ..()
	var/datum/component/neckfire/fire = target
	if(!. || QDELETED(fire) || fire.parent != owner || fire.neck_act != src || !fire.neck_fire || !isliving(owner))
		return FALSE
	var/mob/living/body = owner
	if(body.stat == DEAD || !HAS_TRAIT(body, TRAIT_DULLAHAN))
		return FALSE
	fire.glow_enabled = !fire.glow_enabled
	if(fire.glow_enabled)
		fire.glowth = new(fire.parent)
		fire.glowth.set_light(fire.light, fire.light, fire.color)
		fire.is_glowing = TRUE
	else
		QDEL_NULL(fire.glowth)
		fire.is_glowing = FALSE

/datum/quirk/dullahan/post_add()
	. = ..()
	var/mob/living/carbon/human/H = quirk_holder
	if(H.dna.features["neckfire"] && !istype(H, /mob/living/carbon/human/dummy))
		H.AddComponent(/datum/component/neckfire, H.dna.features["neckfire_color"])

/datum/quirk/dullahan/remove()
	qdel(quirk_holder?.GetComponent(/datum/component/neckfire))
	return ..()

/datum/component/dullahan
	var/obj/item/clothing/head_accessory
	var/mutable_appearance/head_accessory_MA

/datum/component/dullahan/Initialize()
	. = ..()
	RegisterSignal(dullahan_head, COMSIG_MOUSEDROPPED_ONTO, PROC_REF(on_mouse_dropped))
	RegisterSignal(dullahan_head, COMSIG_MOUSEDROP_ONTO, PROC_REF(on_mouse_drop))

/datum/component/dullahan/proc/add_head_accessory(obj/item/clothing/I, item_path)
	head_accessory_MA = mutable_appearance(I.mob_overlay_icon || HEAD_ACCESSORIES_PATHS[item_path])
	head_accessory_MA.icon_state = I.icon_state
	I.forceMove(dullahan_head)

	dullahan_head.add_overlay(head_accessory_MA)
	head_accessory = I

/datum/component/dullahan/proc/remove_head_accessory(obj/item/clothing/I)
	dullahan_head.cut_overlay(head_accessory_MA)
	head_accessory = null

/datum/component/dullahan/proc/on_mouse_dropped(datum/source, obj/item/I, mob/living/user)
	var/mob/living/carbon/owner = dullahan_head.owner
	var/item_path

	for(var/type in HEAD_ACCESSORIES_PATHS)
		if(istype(I, type))
			item_path = type
			break

	if(item_path && !head_accessory)
		if(istype(I, /obj/item/clothing))
			var/obj/item/organ/eyes/dullahan/eyes = owner.getorganslot(ORGAN_SLOT_EYES)
			var/obj/item/clothing/clothing = I

			eyes.flash_protect = clothing.flash_protect
			eyes.tint = clothing.tint
			owner.update_tint()

		add_head_accessory(I, item_path)
	else
		to_chat(user, span_notice("You can't put \the [I.name] on the head of \the [owner.name]"))
		return

/datum/component/dullahan/proc/on_mouse_drop(datum/source, atom/A, mob/living/user)
	var/mob/living/carbon/owner = dullahan_head.owner

	if(head_accessory)
		if(istype(A, /turf/open))
			head_accessory.forceMove(A)
		else if(istype(A, /atom/movable/screen/inventory/hand))
			var/atom/movable/screen/inventory/hand/H = A

			user.put_in_hand(head_accessory, H.held_index)
		else
			return

		var/obj/item/organ/eyes/dullahan/eyes = owner.getorganslot(ORGAN_SLOT_EYES)
		eyes.flash_protect = 0
		eyes.tint = 0
		owner.update_tint()

		remove_head_accessory(head_accessory)

/datum/action/item_action/organ_action/dullahan/proc/toggle_monochromacy()
	var/obj/item/organ/eyes/eyes = owner.getorganslot(ORGAN_SLOT_EYES)

	if(eyes.monochromacy_on)
		owner.remove_client_colour(/datum/client_colour/monochrome)
	else
		owner.add_client_colour(/datum/client_colour/monochrome)

	eyes.monochromacy_on = !eyes.monochromacy_on

/obj/item/organ/eyes
	var/monochromacy_on = FALSE

/datum/action/item_action/organ_action/dullahan/Grant(mob/M)
	. = ..()
	toggle_monochromacy()
