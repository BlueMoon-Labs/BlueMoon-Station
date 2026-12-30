#define ARACHNID_SPIN_DURATION (10 SECONDS)
#define ARACHNID_WEB_COOLDOWN (20 SECONDS)
#define ARACHNID_SPINNER_RATE 25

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
	species_language_holder = /datum/language_holder/arachnid
	brutemod = 1.1
	wings_icons = SPECIES_WINGS_MOTH //Arachnids' phylum is arthropods, which include butterflies. Might as well hit them with moth wings.
	reagent_reactions = list(/datum/reagent/toxin/pestkiller = PROC_REF(metabolize_pesticide))

	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/night_vision/arachnid),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/arachnid),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/insect),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs/arachnid),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/insect),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/insect),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
				ORGAN_SLOT_SPINNERET = new /datum/organ_socket/organ(/obj/item/organ/spinneret, regenerates = FALSE),
			),
		),
	)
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

// Действиями, выбором цели и таймерами владеет конкретная железа.
/obj/item/organ/spinneret
	name = "spinneret gland"
	desc = "Паутинная железа. Плетение расходует питание; отказ органа прерывает его работу."
	icon_state = "appendix"
	ru_name = "паутинная железа"
	zone = BODY_ZONE_PRECISE_GROIN
	slot = ORGAN_SLOT_SPINNERET
	healing_factor = STANDARD_ORGAN_HEALING
	decay_factor = STANDARD_ORGAN_DECAY
	var/nutrient_cost_multiplier = 1
	var/weaving_time_multiplier = 1
	var/list/weaving_actions
	var/next_web_use = 0
	var/next_cocoon_use = 0

/datum/body_modification/organ_spinneret
	item_type = /obj/item/organ/spinneret
	group = list(
		"label" = "Паутинная железа",
		"base" = /obj/item/organ/spinneret,
		"options" = list(list(
			"id" = "stock",
			"label" = "Штатная",
			"cost" = 0,
		)),
	)
	organ_policy = list(
		"base" = /obj/item/organ/spinneret,
		"modifications" = list(/datum/organ_modification/weaving/economical, /datum/organ_modification/weaving/rapid),
		"replacements" = list(/obj/item/organ/spinneret),
	)

/obj/item/organ/spinneret/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(!. || !installed_in(M) || length(weaving_actions))
		return
	var/mob/living/carbon/human/body = M
	if(istype(body))
		weaving_actions = body.grant_arachnid_actions(src)

/obj/item/organ/spinneret/Remove(special = FALSE)
	QDEL_LAZYLIST(weaving_actions)
	return ..()

/obj/item/organ/spinneret/Destroy()
	QDEL_LAZYLIST(weaving_actions)
	return ..()

/mob/living/carbon/human/proc/grant_arachnid_actions(datum/source)
	var/datum/action/innate/spin_cocoon/cocoon = new(source)
	var/datum/action/innate/spin_web/web = new(source)
	var/obj/item/organ/spinneret/gland = source
	if(istype(gland))
		cocoon.spinner_rate *= gland.nutrient_cost_multiplier
		web.spinner_rate *= gland.nutrient_cost_multiplier
		cocoon.spin_duration *= gland.weaving_time_multiplier
		web.spin_duration *= gland.weaving_time_multiplier
		cocoon.web_cooldown *= gland.weaving_time_multiplier
		web.web_cooldown *= gland.weaving_time_multiplier
		if(gland.next_web_use > world.time)
			web.web_ready = FALSE
			addtimer(CALLBACK(web, TYPE_PROC_REF(/datum/action/innate/spin_web, restore_web)), gland.next_web_use - world.time)
		if(gland.next_cocoon_use > world.time)
			cocoon.web_ready = FALSE
			addtimer(CALLBACK(cocoon, TYPE_PROC_REF(/datum/action/innate/spin_cocoon, restore_web)), gland.next_cocoon_use - world.time)
	cocoon.Grant(src)
	web.Grant(src)
	return list(cocoon, web)

/proc/arachnid_weaving_available(datum/action/action, mob/living/carbon/human/user)
	if(QDELETED(action) || QDELETED(user) || action.owner != user || !action.IsAvailable(TRUE))
		return FALSE
	var/obj/item/organ/spinneret/gland = action.target
	return istype(gland) && gland.installed_in(user) && !(gland.organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP))

/datum/action/innate/spin_web
	name = "Spin Web"
	icon_icon = 'icons/mob/actions/actions_animal.dmi'
	button_icon_state = "lay_web"
	check_flags = AB_CHECK_RESTRAINED|AB_CHECK_STUN|AB_CHECK_CONSCIOUS
	var/web_cooldown = ARACHNID_WEB_COOLDOWN
	var/web_ready = TRUE
	var/spinner_rate = ARACHNID_SPINNER_RATE
	var/spin_duration = ARACHNID_SPIN_DURATION

/datum/action/innate/spin_web/proc/restore_web()
	web_ready = TRUE

/datum/action/innate/spin_web/proc/can_continue(mob/living/carbon/human/user)
	return arachnid_weaving_available(src, user) && web_ready && user.nutrition >= NUTRITION_LEVEL_FED

/datum/action/innate/spin_web/Activate()
	var/mob/living/carbon/human/user = owner
	if(!istype(user) || !arachnid_weaving_available(src, user) || user.stat == DEAD)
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
	if(!do_after(user, spin_duration, location, extra_checks = CALLBACK(src, PROC_REF(can_continue), user)))
		if(!QDELETED(user))
			to_chat(user, span_warning("Плетение паутины прервано!"))
		return
	if(QDELETED(src) || !can_continue(user) || QDELETED(location) || (locate(/obj/structure/spider/stickyweb) in location))
		return
	user.adjust_nutrition(-spinner_rate)
	web_ready = FALSE
	var/obj/item/organ/spinneret/gland = target
	gland.next_web_use = world.time + web_cooldown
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
	var/spin_duration = ARACHNID_SPIN_DURATION
	var/choosing_target = FALSE
	var/atom/movable/wrapping_target

/datum/action/innate/spin_cocoon/proc/restore_web()
	web_ready = TRUE

/datum/action/innate/spin_cocoon/Activate()
	var/mob/living/carbon/human/user = owner
	if(!istype(user) || !arachnid_weaving_available(src, user) || user.stat == DEAD || wrapping_target)
		return
	if(!web_ready)
		to_chat(user, span_warning("Подождите, пока восстановится запас паутины."))
		return
	if(user.nutrition < NUTRITION_LEVEL_FED)
		to_chat(user, span_warning("Вам нужно поесть перед плетением кокона!"))
		return
	to_chat(user, span_warning("Вы вытягиваете нить паутины. Нажмите Alt и щёлкните по цели, чтобы обернуть её в кокон."))
	user.adjust_nutrition(spinner_rate * -0.5)
	web_ready = FALSE
	choosing_target = TRUE
	var/obj/item/organ/spinneret/gland = target
	gland.next_cocoon_use = world.time + web_cooldown
	addtimer(CALLBACK(src, PROC_REF(restore_web)), web_cooldown)
	RegisterSignal(user, COMSIG_MOB_ALTCLICKON, PROC_REF(cocoonAtom), override = TRUE)

/datum/action/innate/spin_cocoon/Remove(mob/remove_from)
	UnregisterSignal(remove_from, COMSIG_MOB_ALTCLICKON)
	choosing_target = FALSE
	wrapping_target = null
	return ..()

/datum/action/innate/spin_cocoon/proc/cocoonAtom(mob/living/carbon/human/user, atom/movable/subject)
	SIGNAL_HANDLER
	UnregisterSignal(user, COMSIG_MOB_ALTCLICKON)
	if(!arachnid_weaving_available(src, user))
		return COMSIG_MOB_CANCEL_CLICKON
	if(!choosing_target)
		return
	choosing_target = FALSE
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
	wrapping_target = subject
	INVOKE_ASYNC(src, PROC_REF(wrap_target), user, subject, victim?.mind, victim?.key)

/datum/action/innate/spin_cocoon/proc/can_continue(mob/living/carbon/human/user, atom/movable/subject, datum/mind/expected_mind, expected_key)
	if(!istype(user) || !arachnid_weaving_available(src, user) || wrapping_target != subject || user.nutrition < max(NUTRITION_LEVEL_FED, spinner_rate * 3))
		return FALSE
	if(QDELETED(subject) || !user.Adjacent(subject))
		return FALSE
	var/mob/living/victim = subject
	if(istype(victim))
		return victim.mind == expected_mind && victim.key == expected_key
	return !subject.anchored

/datum/action/innate/spin_cocoon/proc/wrap_target(mob/living/carbon/human/user, atom/movable/subject, datum/mind/expected_mind, expected_key)
	if(!can_continue(user, subject, expected_mind, expected_key))
		wrapping_target = null
		return
	user.visible_message(span_danger("[user] начинает обматывать [subject] паутиной!"), span_warning("Вы начинаете обматывать [subject] паутиной."))
	var/completed = do_after(user, spin_duration, subject, extra_checks = CALLBACK(src, PROC_REF(can_continue), user, subject, expected_mind, expected_key))
	if(QDELETED(src))
		return
	if(!completed)
		wrapping_target = null
		if(!QDELETED(user))
			to_chat(user, span_warning("Плетение кокона прервано!"))
		return
	if(!can_continue(user, subject, expected_mind, expected_key))
		wrapping_target = null
		return
	user.adjust_nutrition(spinner_rate * -3)
	wrapping_target = null
	var/obj/structure/spider/stickyweb/arachnid/cocoon/cocoon = new(subject.loc)
	if(isliving(subject))
		cocoon.icon_state = pick("cocoon_large1", "cocoon_large2", "cocoon_large3")
	subject.forceMove(cocoon)
	user.visible_message(span_danger("[user] заключает [subject] в [isliving(subject) ? "большой " : ""]кокон!"))

#undef ARACHNID_SPIN_DURATION
#undef ARACHNID_WEB_COOLDOWN
#undef ARACHNID_SPINNER_RATE
