/datum/surgery/advanced/bioware/vein_threading
	name = "Vein Threading"
	desc = "Хирургическая процедура, которая значительно уменьшает количество крови, теряемой в случае травмы."
	steps = list(/datum/surgery_step/incise,
				/datum/surgery_step/retract_skin,
				/datum/surgery_step/clamp_bleeders,
				/datum/surgery_step/incise,
				/datum/surgery_step/incise,
				/datum/surgery_step/thread_veins,
				/datum/surgery_step/close)
	possible_locs = list(BODY_ZONE_CHEST)
	bioware_target = BIOWARE_CIRCULATION
	icon = 'icons/mob/screen_alert.dmi'
	icon_state = "panacea"

/datum/surgery_step/thread_veins
	name = "Сделать сетку на венах"
	accept_hand = TRUE
	time = 125

/datum/surgery_step/thread_veins/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	display_results(user, target, "<span class='notice'>You start weaving [target]'s circulatory system.</span>",
		"[user] starts weaving [target]'s circulatory system.",
		"[user] starts manipulating [target]'s circulatory system.")

/datum/surgery_step/thread_veins/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	display_results(user, target, "<span class='notice'>You weave [target]'s circulatory system into a resistant mesh!</span>",
		"[user] weaves [target]'s circulatory system into a resistant mesh!",
		"[user] finishes manipulating [target]'s circulatory system.")
	new /datum/bioware/threaded_veins(target)
	return TRUE

/datum/bioware/threaded_veins
	name = "Threaded Veins"
	desc = "The circulatory system is woven into a mesh, severely reducing the amount of blood lost from wounds."
	mod_type = BIOWARE_CIRCULATION
/datum/bioware/threaded_veins/on_gain()
	..()
	owner.physiology.set_modifier(src, "threaded_veins", list("bleed_mod" = 0.25))
/datum/bioware/threaded_veins/on_lose()
	..()
	owner.physiology?.remove_modifier(src, "threaded_veins")
