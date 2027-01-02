// null оставляет доступ прежним, NONE закрывает его. У каждой операции свой доступ.
#define INCISION_SHALLOW 1
#define INCISION_OPEN 2
#define INCISION_DEEP 3

/datum/surgery_step
	var/incision_stage

/datum/surgery_step/incise
	incision_stage = INCISION_SHALLOW

/datum/surgery_step/retract_skin
	incision_stage = INCISION_OPEN

/datum/surgery_step/saw
	incision_stage = INCISION_DEEP

/datum/surgery_step/close
	incision_stage = NONE

/datum/surgery_step/mechanic_open
	incision_stage = INCISION_SHALLOW

/datum/surgery_step/open_hatch
	incision_stage = INCISION_OPEN

/datum/surgery_step/pry_off_plating
	incision_stage = INCISION_DEEP

/datum/surgery_step/add_plating
	incision_stage = INCISION_SHALLOW

/datum/surgery_step/mechanic_close
	incision_stage = NONE

/datum/surgery
	var/incision_stage = NONE

/datum/surgery/proc/surgery_site()
	if(location in list(BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_PRECISE_GROIN))
		return location
	return check_zone(location)

/datum/surgery/proc/surgery_silhouette()
	switch(operated_bodypart?.dmg_overlay_type)
		if("teshari", "vox", MONKEY_BODYPART)
			return operated_bodypart.dmg_overlay_type
	return "human"

/datum/surgery/proc/uses_service_panel()
	return operated_bodypart?.is_robotic_limb() || operated_bodypart?.dmg_overlay_type == "synth" || (/datum/surgery_step/mechanic_open in steps)

/datum/surgery/proc/access_sprite_file()
	return uses_service_panel() ? 'modular_bluemoon/icons/mob/human/service_panels.dmi' : 'modular_bluemoon/icons/mob/human/incisions.dmi'

// У видов без спрайтов ушибов и ожогов остаётся обычный хирургический доступ.
/datum/surgery/proc/can_show_access()
	if(QDELETED(operated_bodypart) || operated_bodypart.owner != target)
		return FALSE
	if(istype(operated_bodypart, /obj/item/bodypart/l_leg/naga_tail) || istype(operated_bodypart, /obj/item/bodypart/vox_tail))
		return FALSE
	return operated_bodypart.species_id != "husk"

/datum/surgery/proc/access_animation(new_stage)
	if(new_stage <= incision_stage || !can_show_access())
		return
	switch(new_stage)
		if(INCISION_SHALLOW)
			return "cut"
		if(INCISION_OPEN)
			return "spread"
		if(INCISION_DEEP)
			return "expose"

/datum/surgery/proc/update_incision(new_stage)
	if(QDELETED(operated_bodypart) || operated_bodypart.owner != target)
		return
	// При работе внутри полости повторный надрез не сужает наружный разрез.
	if(new_stage && !uses_service_panel())
		new_stage = max(new_stage, incision_stage)
	if(incision_stage == new_stage)
		return
	incision_stage = new_stage
	operated_bodypart.owner.update_surgery_overlays()

/// Слой между кровотечением и повязками. При отмене одной операции остальные остаются видны.
/mob/living/carbon/proc/update_surgery_overlays()
	if(overlays_standing[LOWER_MEDICINE_LAYER])
		remove_overlay(LOWER_MEDICINE_LAYER)
	if(!length(surgeries))
		return
	var/static/list/stages = list("incision", "open", "deep")
	var/hidden_parts = hidden_injury_parts()
	var/list/blood_tint = wound_color_matrix(get_wound_color())
	var/list/incisions = list()
	for(var/datum/surgery/procedure as anything in surgeries)
		if(!procedure.incision_stage || procedure.target != src || !procedure.can_show_access() || (procedure.operated_bodypart.body_part & hidden_parts))
			continue
		var/state = "[procedure.surgery_silhouette()]_[procedure.surgery_site()]_[stages[procedure.incision_stage]]"
		var/mutable_appearance/incision = mutable_appearance(procedure.access_sprite_file(), state, -LOWER_MEDICINE_LAYER)
		if(blood_tint && !procedure.uses_service_panel())
			incision.color = blood_tint
		incisions += incision
	if(length(incisions))
		overlays_standing[LOWER_MEDICINE_LAYER] = incisions
		apply_overlay(LOWER_MEDICINE_LAYER)

#undef INCISION_SHALLOW
#undef INCISION_OPEN
#undef INCISION_DEEP
