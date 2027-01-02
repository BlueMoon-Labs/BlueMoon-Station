#define GESTALT_ALERT "gestalt screen alert"
#define NYMPH_ALERT "nymph screen alert"
#define NYMPH_EVOLVE_NUTRITION 500
#define NYMPH_EVOLVE_DONORS 3
#define BLOOD_SAMPLE_DELAY 1 SECONDS

/proc/isdiona(mob/target)
	var/mob/living/carbon/human/H = target
	return istype(H) && istype(H.dna?.species, /datum/species/diona)

/mob/living/simple_animal/diona_nymph
	name = "diona nymph"
	desc = "Маленькая составляющая коллективного разума дионы-гештальта."
	icon = 'modular_bluemoon/diona/icons/mob/nymph.dmi'
	icon_state = "nymph"
	icon_living = "nymph"
	icon_dead = "nymph_dead"
	pass_flags = PASSTABLE | PASSMOB
	mob_biotypes = MOB_ORGANIC
	mob_size = MOB_SIZE_SMALL
	initial_language_holder = /datum/language_holder/diona
	atmos_requirements = list("min_oxy" = 0, "max_oxy" = 0, "min_tox" = 0, "max_tox" = 0, "min_co2" = 0, "max_co2" = 0, "min_n2" = 0, "max_n2" = 0)
	minbodytemp = 0
	maxHealth = 50
	health = 50
	speed = 1
	dextrous = TRUE
	held_items = list(null, null)
	wander = TRUE
	stop_automated_movement_when_pulled = TRUE
	speak_chance = 5
	speak_emote = list("chirrups")
	emote_hear = list("chirrups.")
	emote_see = list("chirrups.")
	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "pushes"
	response_disarm_simple = "push"
	response_harm_continuous = "kicks"
	response_harm_simple = "kick"
	melee_damage_lower = 5
	melee_damage_upper = 8
	attack_verb_continuous = "bites"
	attack_verb_simple = "bite"
	attack_sound = 'sound/weapons/bite.ogg'
	harm_intent_damage = 3

	var/list/donors = list()
	var/static/list/edible_types = list(/obj/item/reagent_containers/food/snacks/grown)

/obj/item/carry_nymph
	name = "diona nymph"
	desc = "Маленькая нимфа дионы, устроившаяся на руках."
	icon = 'modular_bluemoon/diona/icons/mob/nymph.dmi'
	icon_state = "nymph"
	w_class = WEIGHT_CLASS_SMALL
	var/mob/living/simple_animal/diona_nymph/nymph

/obj/item/carry_nymph/Destroy()
	if(nymph && !QDELETED(nymph))
		release(get_turf(src))
	return ..()

/obj/item/carry_nymph/Exited(atom/movable/gone, atom/newloc)
	. = ..()
	if(gone == nymph)
		nymph = null
		qdel(src)

/obj/item/carry_nymph/dropped(mob/user, silent = FALSE)
	. = ..()
	if(!QDELETED(src) && nymph && !QDELETED(nymph))
		release(get_turf(src))
		qdel(src)

/obj/item/carry_nymph/attack_self(mob/user)
	release(get_turf(src))
	user.dropItemToGround(src)
	qdel(src)

/obj/item/carry_nymph/proc/release(turf/T)
	if(QDELETED(nymph) || nymph.loc != src)
		nymph = null
		return
	var/mob/living/simple_animal/diona_nymph/N = nymph
	nymph = null
	N.forceMove(T || get_turf(src))

/mob/living/simple_animal/diona_nymph/Initialize(mapload)
	. = ..()
	if(name == initial(name))
		name = "[name] ([rand(1, 1000)])"
		real_name = name
	AddElement(/datum/element/ventcrawling, given_tier = VENTCRAWLER_ALWAYS)
	for(var/action_path in list(/datum/action/innate/diona_nymph/merge, /datum/action/innate/diona_nymph/evolve, /datum/action/innate/diona_nymph/steal_blood))
		var/datum/action/innate/diona_nymph/action = new action_path(src)
		action.Grant(src)

/mob/living/simple_animal/diona_nymph/Destroy()
	if(ishuman(loc))
		detach_gestalt(loc)
	return ..()

/mob/living/simple_animal/diona_nymph/death(gibbed)
	if(istype(loc, /obj/item/carry_nymph))
		var/obj/item/carry_nymph/HI = loc
		HI.release(get_turf(src))
		qdel(HI)
	playsound(get_turf(src), 'modular_bluemoon/diona/sound/nymphchirp.ogg', 40, TRUE)
	..(gibbed)

/datum/action/innate/diona_nymph
	name = "Nymph Action"
	check_flags = AB_CHECK_CONSCIOUS
	icon_icon = 'modular_bluemoon/diona/icons/mob/nymph_alerts.dmi'

/datum/action/innate/diona_nymph/merge
	name = "Слиться с гештальтом"
	button_icon_state = "nymph"

/datum/action/innate/diona_nymph/merge/Activate()
	var/mob/living/simple_animal/diona_nymph/nymph = target
	if(!QDELETED(nymph) && nymph == owner)
		nymph.merge()

/datum/action/innate/diona_nymph/evolve
	name = "Эволюционировать"
	button_icon_state = "gestalt"

/datum/action/innate/diona_nymph/evolve/Activate()
	var/mob/living/simple_animal/diona_nymph/nymph = target
	if(!QDELETED(nymph) && nymph == owner)
		nymph.evolve()

/datum/action/innate/diona_nymph/steal_blood
	name = "Украсть кровь"
	button_icon_state = "nymph_dead"

/datum/action/innate/diona_nymph/steal_blood/Activate()
	var/mob/living/simple_animal/diona_nymph/nymph = target
	if(!QDELETED(nymph) && nymph == owner)
		nymph.steal_blood()

/mob/living/simple_animal/diona_nymph/UnarmedAttack(atom/A, proximity, intent = a_intent, flags = NONE)
	if(stat != CONSCIOUS)
		return ..()
	if(isdiona(A) && loc == A)
		visible_message(span_notice("[src] слегка извивается."))
		return
	if(proximity && is_type_in_list(A, edible_types))
		consume_plant(A)
		return
	return ..()

/mob/living/simple_animal/diona_nymph/proc/consume_plant(obj/item/reagent_containers/food/snacks/grown/plant)
	if(nutrition >= NYMPH_EVOLVE_NUTRITION)
		to_chat(src, span_warning("Ты слишком сыт, чтобы есть это! Может, пора подрасти..."))
		return
	var/found = FALSE
	for(var/datum/reagent/consumable/nutriment/nutrients in plant.reagents?.reagent_list)
		if(nutrients.volume > 0)
			found = TRUE
			adjust_nutrition(nutrients.volume * 2, NYMPH_EVOLVE_NUTRITION)
	if(!found)
		adjust_nutrition(2, NYMPH_EVOLVE_NUTRITION)
	visible_message(span_notice("[src] грызёт [plant]."))
	playsound(get_turf(src), 'modular_bluemoon/diona/sound/diona_crunch.ogg', 30, TRUE)
	qdel(plant)

/mob/living/simple_animal/diona_nymph/attack_hand(mob/living/carbon/human/M)
	if(M.a_intent == INTENT_HELP && stat != DEAD)
		if(isdiona(M))
			do_merge(M)
			return
		if(!M.get_active_held_item())
			pickup_by(M)
			return
	..()

/mob/living/simple_animal/diona_nymph/proc/pickup_by(mob/living/carbon/human/M)
	if(mob_transforming || QDELETED(M) || M.incapacitated() || !Adjacent(M) || isdiona(loc) || istype(loc, /obj/item/carry_nymph))
		return
	var/obj/item/carry_nymph/holder_item = new(get_turf(src))
	forceMove(holder_item)
	if(QDELETED(src) || QDELETED(holder_item) || loc != holder_item)
		qdel(holder_item)
		return
	holder_item.nymph = src
	holder_item.name = name
	if(QDELETED(M) || !M.put_in_hands(holder_item))
		// При занятых руках dropped() уже мог освободить нимфу и удалить оболочку.
		if(!QDELETED(holder_item))
			qdel(holder_item)
		return
	if(QDELETED(src) || QDELETED(holder_item) || loc != holder_item || holder_item.loc != M)
		return
	to_chat(M, span_notice("Ты аккуратно берёшь [src] на руки."))
	to_chat(src, span_notice("[M] бережно берёт тебя на руки."))

/mob/living/simple_animal/diona_nymph/proc/merge()
	if(stat != CONSCIOUS || mob_transforming || isdiona(loc) || istype(loc, /obj/item/carry_nymph))
		return FALSE
	var/datum/mind/person = mind
	var/previous_key = key
	var/list/choices = list()
	for(var/mob/living/carbon/human/H in view(1, src))
		if(!Adjacent(H) || !isdiona(H) || H.stat == DEAD)
			continue
		choices += H
	if(!length(choices))
		to_chat(src, span_warning("Рядом нет подходящей дионы."))
		return FALSE
	var/mob/living/carbon/human/target = tgui_input_list(src, "С кем ты хочешь слиться?", "Слияние нимфы", choices)
	if(QDELETED(src) || mind != person || key != previous_key || !(target in choices))
		return FALSE
	return do_merge(target)

/mob/living/simple_animal/diona_nymph/proc/do_merge(mob/living/carbon/human/target)
	if(stat != CONSCIOUS || mob_transforming || QDELETED(target) || !isdiona(target) || target.stat == DEAD || target.dna.losing_species)
		return FALSE
	if(loc == target)
		return TRUE
	if(!Adjacent(target) || isdiona(loc) || istype(loc, /obj/item/carry_nymph))
		return FALSE
	var/datum/species/form = target.dna.species
	forceMove(target)
	if(QDELETED(src) || loc != target || !form.is_active_on(target) || target.stat == DEAD)
		if(!QDELETED(src) && loc == target && get_turf(src))
			forceMove(get_turf(src))
		return FALSE
	RegisterSignal(target, COMSIG_ATOM_EXITED, PROC_REF(on_gestalt_exit))
	RegisterSignal(target, COMSIG_PARENT_QDELETING, PROC_REF(on_gestalt_deleted))
	to_chat(target, "Ты чувствуешь, как твоё существо сплетается с существом [src], вливающимся в твою биомассу.")
	to_chat(src, "Ты чувствуешь, как твоё существо сплетается с существом [target], когда ты вливаешься в его биомассу.")
	log_game("[key_name(src)] слился с гештальтом [key_name(target)] в [AREACOORD(src)].")
	throw_alert("[GESTALT_ALERT]-[REF(src)]", /atom/movable/screen/alert/nymph, new_master = src)
	target.throw_alert("[NYMPH_ALERT]-[REF(src)]", /atom/movable/screen/alert/gestalt, new_master = src)
	return TRUE

/mob/living/simple_animal/diona_nymph/proc/on_gestalt_exit(mob/living/carbon/human/host, atom/movable/gone)
	SIGNAL_HANDLER
	if(gone == src)
		detach_gestalt(host)

/mob/living/simple_animal/diona_nymph/proc/on_gestalt_deleted(mob/living/carbon/human/host)
	SIGNAL_HANDLER
	detach_gestalt(host)
	if(!QDELETED(src) && loc == host && get_turf(host))
		forceMove(get_turf(host))

/mob/living/simple_animal/diona_nymph/proc/detach_gestalt(mob/living/carbon/human/host)
	UnregisterSignal(host, list(COMSIG_ATOM_EXITED, COMSIG_PARENT_QDELETING))
	if(!QDELETED(host))
		host.clear_alert("[NYMPH_ALERT]-[REF(src)]")
	clear_alert("[GESTALT_ALERT]-[REF(src)]")

/mob/living/simple_animal/diona_nymph/proc/split(forced = FALSE)
	if((stat != CONSCIOUS && !forced) || !isdiona(loc))
		return FALSE
	var/mob/living/carbon/human/host = loc
	var/turf/T = get_turf(src)
	if(!T)
		return FALSE
	to_chat(host, "Ты чувствуешь укол утраты, когда [src] отделяется от твоей биомассы.")
	to_chat(src, "Ты выползаешь из глубин биомассы [host] и шлёпаешься на землю.")
	forceMove(T)
	return !QDELETED(src) && loc == T

/mob/living/simple_animal/diona_nymph/proc/can_sample(mob/living/carbon/human/donor, datum/species/form, datum/mind/person, previous_key, datum/mind/donor_mind, donor_name)
	if(QDELETED(src) || mob_transforming || stat != CONSCIOUS || mind != person || key != previous_key)
		return FALSE
	return !QDELETED(form) && form.is_active_on(donor) && donor.mind == donor_mind && donor.real_name == donor_name && !(NOBLOOD in form.species_traits) && Adjacent(donor)

/mob/living/simple_animal/diona_nymph/proc/steal_blood()
	if(stat != CONSCIOUS || mob_transforming)
		return FALSE
	var/datum/mind/person = mind
	var/previous_key = key
	var/list/choices = list()
	for(var/mob/living/carbon/human/H in oview(1, src))
		if(Adjacent(H) && H.dna && !(NOBLOOD in H.dna.species.species_traits))
			choices += H
	if(!length(choices))
		to_chat(src, span_warning("Рядом нет подходящих доноров крови."))
		return FALSE
	var/mob/living/carbon/human/target = tgui_input_list(src, "У кого взять пробу крови?", "Забор крови", choices)
	if(QDELETED(src) || QDELETED(target) || !(target in choices) || !Adjacent(target) || stat != CONSCIOUS || mind != person || key != previous_key)
		return FALSE
	if(!target.dna || (NOBLOOD in target.dna.species.species_traits))
		to_chat(src, span_warning("У этого донора нечего брать."))
		return FALSE
	to_chat(target, span_warning("Ты чувствуешь лёгкий укол — [src] берёт пробу твоей крови!"))
	var/datum/callback/validate = CALLBACK(src, PROC_REF(can_sample), target, target.dna.species, person, previous_key, target.mind, target.real_name)
	if(!do_after(src, BLOOD_SAMPLE_DELAY, target, extra_checks = validate) || !validate.Invoke())
		if(!QDELETED(src) && mind == person && key == previous_key)
			to_chat(src, span_warning("Ты не смог удержать усик на доноре."))
		return FALSE
	if(donors.Find(target.real_name))
		to_chat(src, span_warning("Этот донор больше не даст тебе ничего нового."))
		return FALSE
	visible_message(span_danger("[src] выбрасывает усик и ловко забирает пробу крови [target]."), span_danger("Ты выбрасываешь усик и ловко забираешь пробу крови [target]."))
	donors += target.real_name
	log_game("[key_name(src)] взял пробу крови у [key_name(target)] в [AREACOORD(src)].")
	var/datum/language_holder/target_holder = target.get_language_holder()
	var/datum/language_holder/my_holder = get_language_holder()
	for(var/lang_type in target_holder.spoken_languages)
		my_holder.grant_language(lang_type, SPOKEN_LANGUAGE|UNDERSTOOD_LANGUAGE, LANGUAGE_ALL)
	addtimer(CALLBACK(src, PROC_REF(update_progression), person, previous_key), 2.5 SECONDS)
	return TRUE

/mob/living/simple_animal/diona_nymph/proc/update_progression(datum/mind/person, previous_key)
	if(QDELETED(src) || stat != CONSCIOUS || !length(donors) || mind != person || key != previous_key)
		return
	if(length(donors) >= NYMPH_EVOLVE_DONORS)
		to_chat(src, span_noticealien("Ты чувствуешь готовность перейти на следующую ступень роста."))
	else
		to_chat(src, span_noticealien("Кровь впитывается в твою маленькую форму, наполняя формирующийся разум отголосками чужих воспоминаний и личностей."))

/mob/living/simple_animal/diona_nymph/proc/can_finish_evolution(mob/living/carbon/human/adult, datum/species/diona/form, atom/previous_loc, turf/position, datum/mind/person, previous_key)
	if(QDELETED(src) || !mob_transforming || stat != CONSCIOUS || mind != person || key != previous_key || loc != previous_loc || get_turf(src) != position)
		return FALSE
	if(length(donors) < NYMPH_EVOLVE_DONORS || nutrition < NYMPH_EVOLVE_NUTRITION)
		return FALSE
	return istype(form) && form.is_active_on(adult) && adult.loc == position && adult.stat != DEAD

/mob/living/simple_animal/diona_nymph/proc/evolve()
	if(stat != CONSCIOUS || mob_transforming)
		return FALSE
	if(length(donors) < NYMPH_EVOLVE_DONORS)
		to_chat(src, span_warning("Тебе нужно больше крови, чтобы подняться на новую ступень сознания..."))
		return FALSE
	if(nutrition < NYMPH_EVOLVE_NUTRITION)
		to_chat(src, span_warning("Тебе нужно наесться растений, чтобы набрать силы для роста. Питание [nutrition]/[NYMPH_EVOLVE_NUTRITION]."))
		return FALSE
	var/turf/position = get_turf(src)
	if(!position)
		return FALSE
	var/atom/previous_loc = loc
	var/datum/mind/person = mind
	var/previous_key = key
	mob_transforming = TRUE
	var/mob/living/carbon/human/adult = new(position)
	var/datum/species/diona/form = new
	if(!adult.set_species(form) || !can_finish_evolution(adult, form, previous_loc, position, person, previous_key))
		if(!QDELETED(adult) && !adult.mind && !adult.key && !adult.client)
			qdel(adult)
		if(!QDELETED(form) && !form.is_active_on(adult))
			qdel(form)
		if(!QDELETED(src))
			mob_transforming = FALSE
		return FALSE
	if(vocal_bark_id)
		adult.set_bark(vocal_bark_id)
	adult.vocal_speed = vocal_speed
	adult.vocal_pitch = vocal_pitch
	adult.vocal_pitch_range = vocal_pitch_range
	adult.real_name = form.random_name(MALE, FALSE)
	adult.name = adult.real_name
	var/list/languages = get_language_holder().spoken_languages?.Copy()
	var/datum/callback/validate = CALLBACK(src, PROC_REF(can_finish_evolution), adult, form, previous_loc, position, person, previous_key)
	if(!try_transformation_transfer(adult, force_key_move = !!previous_key, validate = validate) || QDELETED(src) || QDELETED(adult) || mind || key)
		if(!QDELETED(src))
			mob_transforming = FALSE
		return FALSE
	// Сам перенос меняет языки разума местами. Добавляем выученные языки уже новому владельцу.
	var/datum/language_holder/adult_holder = adult.get_language_holder()
	for(var/lang_type in languages)
		adult_holder.grant_language(lang_type, ALL, LANGUAGE_MIND)
	if(istype(loc, /obj/item/carry_nymph))
		var/obj/item/carry_nymph/carrier = loc
		carrier.release(position)
		qdel(carrier)
	else if(isdiona(loc))
		split(forced = TRUE)
	adult.visible_message(span_danger("[src] дрожит и сбрасывает кору. Клубок нимф срастается в диону-гештальт."), span_danger("Мы поглощаем запасённые питательные вещества и обретаем форму гештальта."))
	playsound(position, 'modular_bluemoon/diona/sound/diona_crunch.ogg', 60, TRUE)
	for(var/obj/item/held_item in held_items.Copy())
		if(held_item.loc == src && dropItemToGround(held_item, TRUE) && !QDELETED(adult) && !QDELETED(held_item) && held_item.loc == position)
			adult.put_in_hands(held_item)
	log_game("[key_name(src)] эволюционировал в диону-гештальт [key_name(adult)] в [AREACOORD(position)].")
	if(!mind && !key)
		qdel(src)
	else
		mob_transforming = FALSE
	return TRUE

/atom/movable/screen/alert/nymph
	name = "Часть гештальта"
	desc = "Ты слился с дионой-гештальтом. Кликни или сопротивляйся, чтобы выбраться."
	icon = 'modular_bluemoon/diona/icons/mob/nymph_alerts.dmi'
	icon_state = "nymph"
	clickable_glow = TRUE

/atom/movable/screen/alert/gestalt
	name = "Нимфа в биомассе"
	desc = "Диона-нимфа слилась с твоей биомассой. Кликни, чтобы выдавить её."
	icon = 'modular_bluemoon/diona/icons/mob/nymph_alerts.dmi'
	icon_state = "gestalt"
	clickable_glow = TRUE

/atom/movable/screen/alert/nymph/Click(location, control, params)
	if(master_ref)
		var/mob/living/simple_animal/diona_nymph/N = master_ref.resolve()
		if(istype(N) && !QDELETED(N) && usr == owner && owner == N && isdiona(N.loc))
			N.split()
			return
	return ..()

/atom/movable/screen/alert/gestalt/Click(location, control, params)
	if(master_ref)
		var/mob/living/simple_animal/diona_nymph/N = master_ref.resolve()
		if(istype(N) && !QDELETED(N) && usr == owner && owner == N.loc)
			N.split()
			return
	return ..()

/mob/living/simple_animal/diona_nymph/resist()
	if(isdiona(loc))
		split()
		return
	if(istype(loc, /obj/item/carry_nymph))
		var/obj/item/carry_nymph/holder_item = loc
		var/turf/T = get_turf(holder_item)
		holder_item.release(T)
		to_chat(src, span_notice("Ты спрыгиваешь с рук и оказываешься на земле."))
		qdel(holder_item)
		return
	..()

/proc/poll_ghost_for_nymph(mob/living/simple_animal/diona_nymph/nymph)
	set waitfor = FALSE
	var/list/candidates = pollCandidatesForMob("Диона-нимфа отделилась от своего гештальта. Стать ею?", null, null, 0, 15 SECONDS, nymph)
	if(QDELETED(nymph) || !length(candidates))
		return
	var/mob/chosen = pick(candidates)
	if(!isobserver(chosen) || QDELETED(chosen) || !chosen.client || !nymph.can_accept_ghost())
		return
	chosen.transfer_ckey(nymph, validate = CALLBACK(nymph, TYPE_PROC_REF(/mob/living/simple_animal/diona_nymph, can_accept_ghost)))

/mob/living/simple_animal/diona_nymph/proc/can_accept_ghost()
	return !QDELETED(src) && stat != DEAD && !mind && !key && !client && !mob_transforming

#undef GESTALT_ALERT
#undef NYMPH_ALERT
#undef NYMPH_EVOLVE_NUTRITION
#undef NYMPH_EVOLVE_DONORS
#undef BLOOD_SAMPLE_DELAY
