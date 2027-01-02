/datum/surgery/core_removal
	name = "Core removal"
	steps = list(/datum/surgery_step/incise, /datum/surgery_step/extract_core)
	target_mobtypes = list(/mob/living/simple_animal/slime)
	possible_locs = list(BODY_ZONE_R_ARM,BODY_ZONE_L_ARM,BODY_ZONE_R_LEG,BODY_ZONE_L_LEG,BODY_ZONE_CHEST,BODY_ZONE_HEAD)
	lying_required = FALSE
	ignore_clothes = TRUE
	icon_state = "brain-s"
	radial_priority = SURGERY_RADIAL_PRIORITY_HEAL_ADDITIONAL

/datum/surgery/core_removal/has_current_target()
	return ..() && target.stat == DEAD

/datum/surgery/core_removal/can_start(mob/user, mob/living/target, obj/item/tool, limb_id)
	if(target.stat == DEAD)
		return TRUE
	return FALSE
//extract brain
/datum/surgery_step/extract_core
	name = "Изъять Ядро"
	implements = list(TOOL_HEMOSTAT = 100, TOOL_CROWBAR = 100)
	time = 16

/datum/surgery_step/extract_core/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	display_results(user, target, "<span class='notice'>You begin to extract a core from [target]...</span>",
		"[user] begins to extract a core from [target].",
		"[user] begins to extract a core from [target].")

/datum/surgery_step/extract_core/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/mob/living/simple_animal/slime/slime = target
	if(slime.cores > 0)
		slime.cores--
		display_results(user, target, "<span class='notice'>You successfully extract a core from [target]. [slime.cores] core\s remaining.</span>",
			"[user] successfully extracts a core from [target]!",
			"[user] successfully extracts a core from [target]!")

		new slime.coretype(slime.loc)
		var/datum/economy_department/science/science = SSeconomy.get_department(ACCOUNT_SCI)
		science?.note_extract(slime.colour, slime, user)

		if(slime.cores <= 0)
			slime.icon_state = "[slime.colour] baby slime dead-nocore"
			return TRUE
		else
			return FALSE
	else
		to_chat(user, "<span class='warning'>There aren't any cores left in [target]!</span>")
		return TRUE
