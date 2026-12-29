/datum/species/arachnid
	name = "Arachnid"
	id = SPECIES_ARACHNID
	override_bp_icon = 'icons/mob/arachnid_parts.dmi'
	say_mod = "chitters"
	default_color = "00FF00"
	species_traits = list(LIPS, NOEYES, NO_UNDERWEAR, HAS_FLESH, HAS_BONE)
	inherent_biotypes = MOB_ORGANIC|MOB_HUMANOID|MOB_BUG
	mutant_bodyparts = list("arachnid_legs" = "Plain", "arachnid_spinneret" = "Plain", "arachnid_mandibles" = "Plain")
	attack_verb = "claw"
	attack_sound = 'sound/weapons/slash.ogg'
	miss_sound = 'sound/weapons/slashmiss.ogg'
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/spider
	liked_food = MEAT | RAW
	disliked_food = FRUIT | GROSS
	toxic_food = VEGETABLES | DAIRY
	mutanteyes = /obj/item/organ/eyes/night_vision/arachnid
	mutanttongue = /obj/item/organ/tongue/arachnid
	species_language_holder = /datum/language_holder/arachnid
	brutemod = 1.1
	wings_icons = SPECIES_WINGS_MOTH //Arachnids' phylum is arthropods, which include butterflies. Might as well hit them with moth wings.
	reagent_reactions = list(/datum/reagent/toxin/pestkiller = PROC_REF(metabolize_pesticide))
	var/list/weaving_actions

/datum/species/arachnid/random_name(gender,unique,lastname)
	if(unique)
		return random_unique_arachnid_name()

	var/randname = arachnid_name()

	if(lastname)
		randname += " [lastname]"

	return randname

/datum/species/arachnid/metabolize_pesticide(mob/living/carbon/human/body, delta_time, times_fired, function_signal, datum/reagent/chem)
	..()
	// У паукообразного оставшийся инсектицид проходит обычный метаболизм.
	return FALSE

/datum/species/arachnid/check_weakness(obj/item/weapon, mob/living/attacker)
	if(istype(weapon, /obj/item/melee/flyswatter))
		return 9 //flyswatters deal 10x damage to arachnids
	return FALSE

/datum/species/arachnid/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	. = ..()
	// Обработчик COMSIG_SPECIES_GAIN мог уже сменить вид.
	var/mob/living/carbon/human/body = C
	if(istype(body) && is_active_on(body) && !length(weaving_actions))
		weaving_actions = body.grant_arachnid_actions(src)

/datum/species/arachnid/on_species_loss(mob/living/carbon/human/C, datum/species/new_species, pref_load)
	. = ..()
	QDEL_LAZYLIST(weaving_actions)

// Вид и квирк владеют своими экземплярами действий, включая таймеры и выбор цели.
/mob/living/carbon/human/proc/grant_arachnid_actions(datum/source)
	var/datum/action/innate/spin_cocoon/cocoon = new(source)
	var/datum/action/innate/spin_web/web = new(source)
	cocoon.Grant(src)
	web.Grant(src)
	return list(cocoon, web)

#define ARACHNID_SPIN_DURATION (10 SECONDS)
#define ARACHNID_WEB_COOLDOWN (20 SECONDS)
#define ARACHNID_SPINNER_RATE 25

/datum/action/innate/spin_web
	name = "Spin Web"
	icon_icon = 'icons/mob/actions/actions_animal.dmi'
	button_icon_state = "lay_web"
	check_flags = AB_CHECK_RESTRAINED|AB_CHECK_STUN|AB_CHECK_CONSCIOUS
	var/web_cooldown = ARACHNID_WEB_COOLDOWN
	var/web_ready = TRUE
	var/spinner_rate = ARACHNID_SPINNER_RATE

/datum/action/innate/spin_web/proc/restore_web()
	web_ready = TRUE

/datum/action/innate/spin_web/proc/can_continue(mob/living/carbon/human/user)
	return !QDELETED(src) && !QDELETED(user) && owner == user

/datum/action/innate/spin_web/Activate()
	var/mob/living/carbon/human/user = owner
	if(!istype(user) || QDELETED(user) || user.stat == DEAD)
		return
	if(!web_ready)
		to_chat(user, span_warning("Подождите, пока восстановится запас паутины."))
		return
	var/turf/location = get_turf(user)
	if(!location)
		to_chat(user, span_warning("Здесь нет места для паутины!"))
		return
	if(locate(/obj/structure/spider/stickyweb) in location)
		to_chat(user, span_warning("Здесь уже есть паутина!"))
		return
	if(user.nutrition < NUTRITION_LEVEL_FED)
		to_chat(user, span_warning("Вам нужно поесть перед плетением паутины!"))
		return
	to_chat(user, span_italics("Вы начинаете плести паутину..."))
	if(!do_after(user, ARACHNID_SPIN_DURATION, location, extra_checks = CALLBACK(src, PROC_REF(can_continue), user)))
		if(!QDELETED(user))
			to_chat(user, span_warning("Плетение паутины прервано!"))
		return
	if(!can_continue(user) || QDELETED(location))
		return
	user.adjust_nutrition(-spinner_rate)
	addtimer(CALLBACK(src, PROC_REF(restore_web)), web_cooldown)
	to_chat(user, span_italics("Вы тратите немало сил, покрывая пол паутиной!"))
	new /obj/structure/spider/stickyweb/arachnid(location, user)

/datum/action/innate/spin_cocoon
	name = "Spin Cocoon"
	icon_icon = 'icons/mob/actions/actions_animal.dmi'
	button_icon_state = "wrap_0"
	check_flags = AB_CHECK_RESTRAINED|AB_CHECK_STUN|AB_CHECK_CONSCIOUS
	var/web_cooldown = ARACHNID_WEB_COOLDOWN
	var/web_ready = TRUE
	var/spinner_rate = ARACHNID_SPINNER_RATE

/datum/action/innate/spin_cocoon/proc/restore_web()
	web_ready = TRUE

/datum/action/innate/spin_cocoon/Activate()
	var/mob/living/carbon/human/user = owner
	if(!istype(user) || QDELETED(user) || user.stat == DEAD)
		return
	if(!web_ready)
		to_chat(user, span_warning("Подождите, пока восстановится запас паутины."))
		return
	if(user.nutrition < NUTRITION_LEVEL_FED)
		to_chat(user, span_warning("Вам нужно поесть перед плетением кокона!"))
		return
	to_chat(user, span_warning("Вы вытягиваете нить паутины. Нажмите Alt и щёлкните по цели, чтобы обернуть её в кокон."))
	user.adjust_nutrition(spinner_rate * -0.5)
	addtimer(CALLBACK(src, PROC_REF(restore_web)), web_cooldown)
	RegisterSignal(user, COMSIG_MOB_ALTCLICKON, PROC_REF(cocoonAtom), override = TRUE)

/datum/action/innate/spin_cocoon/Remove(mob/remove_from)
	UnregisterSignal(remove_from, COMSIG_MOB_ALTCLICKON)
	return ..()

/datum/action/innate/spin_cocoon/proc/cocoonAtom(mob/living/carbon/human/user, atom/movable/subject)
	SIGNAL_HANDLER
	UnregisterSignal(user, COMSIG_MOB_ALTCLICKON)
	if(QDELETED(user) || user != owner || !isarachnid(user))
		return COMSIG_MOB_CANCEL_CLICKON
	if(!web_ready)
		to_chat(user, span_warning("Подождите, пока восстановится запас паутины."))
		return
	if(!istype(subject) || QDELETED(subject) || !user.Adjacent(subject))
		return
	if(!isliving(subject) && subject.anchored)
		to_chat(user, span_warning("Цель закреплена на месте!"))
		return
	if(istype(subject, /obj/structure/spider/stickyweb/arachnid))
		to_chat(user, span_warning("Нельзя оборачивать цель дважды."))
		return
	if(istype(subject, /obj/effect))
		to_chat(user, span_warning("Эту цель нельзя обернуть в кокон."))
		return
	// Согласие относится к игроку и персонажу в момент выбора цели.
	var/mob/living/victim = astype(subject, /mob/living)
	INVOKE_ASYNC(src, PROC_REF(wrap_target), user, subject, victim?.mind, victim?.key)

/datum/action/innate/spin_cocoon/proc/can_continue(mob/living/carbon/human/user, atom/movable/subject, datum/mind/expected_mind, expected_key)
	if(QDELETED(src) || !istype(user) || QDELETED(user) || owner != user || !isarachnid(user))
		return FALSE
	if(QDELETED(subject) || !user.Adjacent(subject))
		return FALSE
	var/mob/living/victim = subject
	if(istype(victim))
		return victim.mind == expected_mind && victim.key == expected_key
	return !subject.anchored

/datum/action/innate/spin_cocoon/proc/wrap_target(mob/living/carbon/human/user, atom/movable/subject, datum/mind/expected_mind, expected_key)
	if(!can_continue(user, subject, expected_mind, expected_key))
		return
	user.visible_message(span_danger("[user] начинает обматывать [subject] паутиной!"), span_warning("Вы начинаете обматывать [subject] паутиной."))
	if(!do_after(user, ARACHNID_SPIN_DURATION, subject, extra_checks = CALLBACK(src, PROC_REF(can_continue), user, subject, expected_mind, expected_key)))
		if(!QDELETED(user))
			to_chat(user, span_warning("Плетение кокона прервано!"))
		return
	if(!can_continue(user, subject, expected_mind, expected_key))
		return
	user.adjust_nutrition(spinner_rate * -3)
	var/obj/structure/spider/stickyweb/arachnid/cocoon/cocoon = new(subject.loc)
	if(isliving(subject))
		cocoon.icon_state = pick("cocoon_large1", "cocoon_large2", "cocoon_large3")
	subject.forceMove(cocoon)
	user.visible_message(span_danger("[user] заключает [subject] в [isliving(subject) ? "большой " : ""]кокон!"))

#undef ARACHNID_SPIN_DURATION
#undef ARACHNID_WEB_COOLDOWN
#undef ARACHNID_SPINNER_RATE
