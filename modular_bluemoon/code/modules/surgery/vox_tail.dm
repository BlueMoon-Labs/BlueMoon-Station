// Bluemoon ADD: Vox tail anatomy and HUD adapted from ss220-space/Paradise.
// Tail item and HUD sprites from Paradise RU via Scrubby (CC BY-SA 3.0).

/obj/item/bodypart/vox_tail // Bluemoon ADD
	name = "Vox tail"
	desc = "Отделённый хвост вокса. Его можно пришить обратно."
	ru_name = "хвост"
	ru_name_v = "хвосте"
	ru_name_y = "хвост"
	ru_name_capital = "Хвост"
	icon = 'modular_bluemoon/icons/obj/surgery/vox_tail.dmi'
	icon_state = "vox_tail"
	body_zone = BODY_ZONE_TAIL
	body_part = GROIN
	vox_origin = TRUE // Bluemoon ADD: Recognize even a loose tail created through the admin tools.
	max_damage = 25
	max_stamina_damage = 25
	stam_heal_tick = STAM_RECOVERY_LIMB

/obj/item/bodypart/vox_tail/get_limb_icon(dropped)
	// Bluemoon EDIT: The worn tail is a mutant overlay. The detached limb uses its own icon.
	return list()

/obj/item/bodypart/vox_tail/update_limb(dropping_limb, mob/living/carbon/source)
	. = ..()
	dmg_overlay_type = null

/obj/item/bodypart/vox_tail/update_part_wound_overlay()
	bleed_overlay_icon = null
	return FALSE

/obj/item/bodypart/vox_tail/attack(mob/living/carbon/C, mob/user) // Bluemoon ADD
	if(ishuman(C) && HAS_TRAIT(C, TRAIT_LIMBATTACHMENT) && !isvox(C))
		to_chat(user, span_warning("Хвост не подходит анатомии [C]."))
		return
	return ..()

/obj/item/bodypart/vox_tail/attach_limb(mob/living/carbon/C, special)
	if(QDELETED(C) || !isvox(C) || owner || C.get_bodypart(BODY_ZONE_TAIL))
		return FALSE
	..()
	return owner == C

/obj/item/bodypart/vox_tail/drop_limb(special, dismembered, voluntary)
	var/mob/living/carbon/human/old_owner = owner
	reset_wagging() // Bluemoon ADD: The parent redraws after detaching.
	. = ..()
	if(!QDELETED(old_owner))
		old_owner.updatehealth()

/obj/item/bodypart/vox_tail/Destroy()
	var/mob/living/carbon/human/old_owner = owner
	reset_wagging() // Bluemoon ADD
	. = ..()
	if(!QDELETED(old_owner))
		old_owner.updatehealth()
		old_owner.update_body()

/// Stop wagging without a redraw while the limb is still attached.
/obj/item/bodypart/vox_tail/proc/reset_wagging() // Bluemoon ADD
	var/datum/species/species = owner?.dna?.species
	if(species?.is_wagging_tail())
		species.swap_mutant_bodypart_key(species.wagging_type, species.tail_type)

/// Missing tails have no overlay. Present tails use the standard limb damage buckets.
/obj/item/bodypart/vox_tail/proc/get_doll_state(hide_damage = FALSE, dead = FALSE)
	if(dead)
		return "voxtail_DEAD"
	if(disabled)
		return "voxtail7"
	return "voxtail[hide_damage ? 0 : get_healthdoll_state()]"

/obj/item/bodypart/vox_tail/proc/get_doll_overlay(hide_damage = FALSE, dead = FALSE)
	return get_healthdoll_appearance('modular_bluemoon/icons/mob/hud/vox_tail_health.dmi', get_doll_state(hide_damage, dead))

/// Tail presence and its damage bucket are tracked separately from total health on the HUD.
/mob/living/carbon/human/proc/get_vox_tail_hud_state()
	var/obj/item/bodypart/vox_tail/tail = get_bodypart(BODY_ZONE_TAIL)
	if(istype(tail))
		return tail.get_doll_state(hal_screwyhud == SCREWYHUD_HEALTHY, stat == DEAD)
	return null

/mob/living/carbon/human/proc/can_receive_vox_tail()
	return isvox(src) && !get_bodypart(BODY_ZONE_TAIL)

/mob/living/carbon/human/proc/grow_vox_tail()
	if(!can_receive_vox_tail())
		return FALSE
	var/obj/item/bodypart/vox_tail/tail = new
	if(tail.attach_limb(src, special = TRUE))
		return TRUE
	qdel(tail)
	return FALSE

/mob/living/carbon/human/regenerate_limb(limb_zone, noheal)
	if(limb_zone == BODY_ZONE_TAIL)
		return grow_vox_tail()
	return ..()

/mob/living/carbon/human/regenerate_limbs(noheal = FALSE, list/excluded_limbs = list())
	. = ..()
	if(isvox(src) && !(BODY_ZONE_TAIL in excluded_limbs))
		. += regenerate_limb(BODY_ZONE_TAIL, noheal)

/atom/movable/screen/zone_sel/proc/get_zone_overlay_icon(zone) // Bluemoon ADD
	return zone == BODY_ZONE_TAIL ? 'modular_bluemoon/icons/mob/hud/vox_tail_zone.dmi' : overlay_icon

/datum/surgery/amputation/vox_tail // Bluemoon ADD
	name = "Ампутация хвоста вокса"
	desc = "Удаление хвоста через отдельную зону без вмешательства в ноги."
	target_mobtypes = list(/mob/living/carbon/human)
	possible_locs = list(BODY_ZONE_TAIL)
	requires_bodypart_type = 0

/datum/surgery/amputation/vox_tail/can_start(mob/user, mob/living/carbon/target, obj/item/tool)
	return isvox(target) && istype(target.get_bodypart(BODY_ZONE_TAIL), /obj/item/bodypart/vox_tail) && ..()

/datum/surgery/prosthetic_replacement/vox_tail // Bluemoon ADD
	name = "Пришивание хвоста вокса"
	desc = "Позволяет вернуть отделённый хвост. Урон принесённого хвоста сохраняется."
	target_mobtypes = list(/mob/living/carbon/human)
	possible_locs = list(BODY_ZONE_TAIL)
	steps = list(/datum/surgery_step/incise, /datum/surgery_step/clamp_bleeders, /datum/surgery_step/retract_skin, /datum/surgery_step/attach_vox_tail)
	ignore_clothes = TRUE

/datum/surgery/prosthetic_replacement/vox_tail/can_start(mob/user, mob/living/carbon/target, obj/item/tool)
	var/mob/living/carbon/human/human = target
	return istype(human) && human.can_receive_vox_tail() && ..()

/datum/surgery_step/attach_vox_tail // Bluemoon ADD
	parent_type = /datum/surgery_step/add_prosthetic
	name = "Пришить хвост вокса"
	implements = list(/obj/item/bodypart/vox_tail = 100)

/datum/surgery_step/attach_vox_tail/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/mob/living/carbon/human/human = target
	if(!istype(human) || !human.can_receive_vox_tail())
		return -1
	display_results(user, target, span_notice("Вы начинаете пришивать хвост [target]..."),
		"[user] начинает пришивать хвост [target].",
		"[user] начинает пришивать хвост [target].")

/datum/surgery_step/attach_vox_tail/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/mob/living/carbon/human/human = target
	var/obj/item/bodypart/vox_tail/tail = tool
	if(!istype(human) || !human.can_receive_vox_tail() || !istype(tail) || !user.temporarilyRemoveItemFromInventory(tail))
		return FALSE
	if(!tail.attach_limb(human))
		user.put_in_hands(tail)
		return FALSE
	display_results(user, target, span_notice("Вы пришили хвост [target]."),
		"[user] пришивает хвост [target]!",
		"[user] пришивает хвост [target]!")
	log_combat(user, target, "surgically attached Vox tail")
	return TRUE
