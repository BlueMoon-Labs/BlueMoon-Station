GLOBAL_VAR_INIT(heretic_plague_strain_serial, 0)

/// Второй реагент лекарства: всё это медбей варит по обычным рецептам.
GLOBAL_LIST_INIT(heretic_plague_cure_pool, list(
	/datum/reagent/medicine/potass_iodide,
	/datum/reagent/medicine/salbutamol,
	/datum/reagent/medicine/pen_acid,
	/datum/reagent/medicine/atropine,
	/datum/reagent/medicine/perfluorodecalin,
	/datum/reagent/medicine/oculine,
	/datum/reagent/medicine/inacusiate,
	/datum/reagent/medicine/sal_acid,
	/datum/reagent/medicine/oxandrolone,
	/datum/reagent/medicine/charcoal,
	/datum/reagent/medicine/mannitol,
	/datum/reagent/medicine/calomel,
	/datum/reagent/medicine/diphenhydramine,
	/datum/reagent/medicine/haloperidol,
))

/proc/heretic_plague_roman(number)
	var/static/list/numerals = list("I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X")
	return number <= length(numerals) ? numerals[number] : "[number]"

/// Кого штамм вообще берёт: живой человек, не еретик и не его слуга. Иммунитет вида и биотип проверяет CanContractDisease().
/proc/heretic_plague_host_allowed(mob/living/target)
	return ishuman(target) && target.stat != DEAD && !IS_HERETIC(target) && !IS_HERETIC_MONSTER(target)

/proc/heretic_plague_of(mob/living/target)
	RETURN_TYPE(/datum/disease/heretic_plague)
	for(var/datum/disease/heretic_plague/strain in target?.diseases)
		return strain
	return null

/proc/heretic_plague_of_serial(mob/living/target, serial)
	RETURN_TYPE(/datum/disease/heretic_plague)
	for(var/datum/disease/heretic_plague/strain in target?.diseases)
		if(strain.strain_serial == serial)
			return strain
	return null

/// Замедление общее для всех штаммов: держится, пока на теле есть хоть один штамм тяжёлой стадии.
/proc/heretic_plague_update_slowdown(mob/living/host)
	for(var/datum/disease/heretic_plague/strain in host.diseases)
		if(strain.stage >= HERETIC_PLAGUE_GRAVE_STAGE)
			host.add_movespeed_modifier(/datum/movespeed_modifier/heretic_plague)
			return
	host.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_plague)

/proc/heretic_plague_miasma_word(count)
	return ru_plural(count, "Миазма", "Миазмы", "Миазм")

/datum/movespeed_modifier/heretic_plague
	multiplicative_slowdown = HERETIC_PLAGUE_SLOWDOWN

/datum/disease/heretic_plague
	form = "Инфекция"
	name = "Чёрный мор"
	desc = "Бактерия ведёт себя как паразит: жар, кашель, бубоны и бред. Сама по себе почти не убивает, но больной разносит её кашлем, рвотой и кровью."
	agent = "Yersinia abyssi"
	spread_text = "Касание, кровь, кашель"
	cure_text = "Spaceacillin и второй реагент - его назовёт анализатор у больного"
	max_stages = HERETIC_PLAGUE_MAX_STAGE
	stage_prob = HERETIC_PLAGUE_STAGE_PROB
	cure_chance = HERETIC_PLAGUE_CURE_CHANCE
	disease_flags = CURABLE|CAN_CARRY|CAN_RESIST
	spread_flags = DISEASE_SPREAD_CONTACT_FLUIDS | DISEASE_SPREAD_CONTACT_SKIN
	viable_mobtypes = list(/mob/living/carbon/human)
	infectable_biotypes = MOB_ORGANIC
	bypasses_immunity = FALSE
	process_dead = FALSE
	visibility_flags = HIDDEN_SCANNER
	severity = DISEASE_SEVERITY_MINOR
	cures = list(/datum/reagent/medicine/spaceacillin, /datum/reagent/medicine/potass_iodide)
	needs_all_cures = TRUE
	/// Номер штамма: один на еретика, по нему штаммы различаются между собой.
	var/strain_serial = 0
	var/datum/weakref/owner_ref
	var/generation = 1
	var/strain_school
	var/cure_reagent = /datum/reagent/medicine/potass_iodide
	/// Поколение, о котором носителю уже подсказали, что он болен.
	var/hinted_generation = 0

/datum/disease/heretic_plague/Copy()
	var/datum/disease/heretic_plague/copy = ..()
	copy.strain_serial = strain_serial
	copy.owner_ref = owner_ref
	copy.generation = generation
	copy.strain_school = strain_school
	copy.cure_reagent = cure_reagent
	return copy

/datum/disease/heretic_plague/IsSame(datum/disease/other)
	var/datum/disease/heretic_plague/plague = other
	return istype(plague) && plague.strain_serial == strain_serial

/datum/disease/heretic_plague/GetDiseaseID()
	return "heretic_plague:[strain_serial]:[generation]"

/datum/disease/heretic_plague/admin_details()
	var/datum/antagonist/heretic/heretic = owner_ref?.resolve()
	return "[name] (штамм [strain_serial] еретика [heretic ? key_name(heretic.owner) : "нет"], поколение [generation], школа [strain_school || "нет"]) : [type]"

/datum/disease/heretic_plague/proc/owner_knowledge()
	RETURN_TYPE(/datum/eldritch_knowledge/base_plague)
	var/datum/antagonist/heretic/heretic = owner_ref?.resolve()
	if(QDELETED(heretic) || heretic.role_removed)
		return null
	var/datum/eldritch_knowledge/base_plague/plague = heretic.get_knowledge(/datum/eldritch_knowledge/base_plague)
	if(QDELETED(plague) || plague.strain?.strain_serial != strain_serial)
		return null
	return plague

/datum/disease/heretic_plague/try_infect(mob/living/infectee, make_copy = TRUE)
	if(!heretic_plague_host_allowed(infectee))
		return FALSE
	var/datum/eldritch_knowledge/base_plague/plague = owner_knowledge()
	if(!plague?.has_room())
		return FALSE
	infect(infectee, make_copy)
	return TRUE

/// Заражает всегда текущим поколением штамма, даже если заразу принесло старое пятно крови.
/datum/disease/heretic_plague/infect(mob/living/infectee, make_copy = TRUE)
	var/datum/disease/heretic_plague/template = owner_knowledge()?.strain
	if(make_copy && template && template != src)
		if(infectee.CanContractDisease(template))
			template.infect(infectee, TRUE)
		return
	return ..()

/datum/disease/heretic_plague/after_add()
	. = ..()
	register_host_signals()
	update_stage(stage)
	owner_knowledge()?.on_host_added(affected_mob, src)

/datum/disease/heretic_plague/proc/register_host_signals()
	RegisterSignal(affected_mob, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(on_host_overlays), override = TRUE)
	RegisterSignal(affected_mob, COMSIG_PARENT_EXAMINE, PROC_REF(on_host_examine), override = TRUE)
	RegisterSignal(affected_mob, COMSIG_LIVING_DEATH, PROC_REF(on_host_death), override = TRUE)
	RegisterSignal(affected_mob, COMSIG_LIVING_REVIVE, PROC_REF(on_host_revived), override = TRUE)

/datum/disease/heretic_plague/proc/on_host_death(mob/living/source, gibbed)
	SIGNAL_HANDLER
	if(gibbed)
		return
	source.update_icon()
	owner_knowledge()?.on_host_died(source, src)

/datum/disease/heretic_plague/proc/on_host_revived(mob/living/source)
	SIGNAL_HANDLER
	source.update_icon()

/datum/disease/heretic_plague/remove_disease()
	var/mob/living/host = affected_mob
	UnregisterSignal(host, list(COMSIG_ATOM_UPDATE_OVERLAYS, COMSIG_PARENT_EXAMINE, COMSIG_LIVING_DEATH, COMSIG_LIVING_REVIVE))
	. = ..()
	if(!QDELETED(host))
		heretic_plague_update_slowdown(host)
		host.update_icon()
	owner_knowledge()?.on_host_removed(host, src)

/datum/disease/heretic_plague/update_stage(new_stage)
	stage = clamp(new_stage, 1, max_stages)
	if(stage < (strain_school == HERETIC_PLAGUE_SCHOOL_SEPTIC ? HERETIC_PLAGUE_SEPTIC_VISIBLE_STAGE : HERETIC_PLAGUE_VISIBLE_STAGE))
		visibility_flags |= HIDDEN_SCANNER
	else
		visibility_flags &= ~HIDDEN_SCANNER
	if(stage >= 5)
		severity = DISEASE_SEVERITY_DANGEROUS
	else if(stage >= 3)
		severity = DISEASE_SEVERITY_HARMFUL
	else if(stage >= 2)
		severity = DISEASE_SEVERITY_MEDIUM
	else
		severity = DISEASE_SEVERITY_MINOR
	if(!affected_mob)
		return
	heretic_plague_update_slowdown(affected_mob)
	if(!(visibility_flags & HIDDEN_SCANNER) && hinted_generation != generation)
		hinted_generation = generation
		to_chat(affected_mob, span_warning("Это зараза. Анализатор в медбее назовёт лекарство, спейсацилин остановит её рост."))
	affected_mob.update_icon()
	affected_mob.med_hud_set_status()
	owner_knowledge()?.check_outbreak()

/datum/disease/heretic_plague/proc/set_stage(new_stage)
	update_stage(new_stage)
	return stage

/// Поднимает стадию на by, но не выше cap; FALSE, если подниматься некуда.
/datum/disease/heretic_plague/proc/raise_stage(by = 1, cap = HERETIC_PLAGUE_MAX_STAGE)
	cap = min(cap, max_stages)
	if(stage >= cap)
		return FALSE
	update_stage(min(stage + by, cap))
	return TRUE

/datum/disease/heretic_plague/proc/set_school(school)
	strain_school = school
	permeability_mod = school == HERETIC_PLAGUE_SCHOOL_BUBONIC ? HERETIC_PLAGUE_BUBONIC_PERMEABILITY : initial(permeability_mod)
	if(affected_mob)
		update_stage(stage)

/datum/disease/heretic_plague/proc/set_generation(new_generation, new_cure)
	generation = new_generation
	cure_reagent = new_cure
	cures = list(/datum/reagent/medicine/spaceacillin, new_cure)
	var/datum/reagent/first = /datum/reagent/medicine/spaceacillin
	var/datum/reagent/second = new_cure
	cure_text = "[initial(first.name)] и [initial(second.name)]"
	name = generation > 1 ? "Чёрный мор, штамм [heretic_plague_roman(generation)]" : initial(name)

/datum/disease/heretic_plague/proc/stage_rate()
	. = stage_prob
	if(strain_school == HERETIC_PLAGUE_SCHOOL_SEPTIC)
		. *= HERETIC_PLAGUE_SEPTIC_STAGE_MULT
	if(owner_knowledge()?.ascension_active)
		. *= HERETIC_PLAGUE_ASCENDED_STAGE_MULT

/datum/disease/heretic_plague/stage_act()
	if(!affected_mob || QDELETED(affected_mob))
		return
	if(!ishuman(affected_mob) || IS_HERETIC(affected_mob) || IS_HERETIC_MONSTER(affected_mob))
		cure(FALSE)
		return
	var/datum/eldritch_knowledge/base_plague/plague = owner_knowledge()
	if(plague && !(affected_mob in plague.hosts))
		register_host_signals()
		plague.register_host(affected_mob)
	var/cure = has_cure()
	if(carrier && !cure)
		return
	if(cure)
		if(prob(cure_chance))
			update_stage(max(stage - 1, 1))
		if(prob(cure_chance))
			cure()
		return
	var/frozen = affected_mob.reagents?.has_reagent(/datum/reagent/medicine/spaceacillin)
	if(frozen)
		affected_mob.reagents.remove_reagent(/datum/reagent/medicine/spaceacillin, HERETIC_PLAGUE_SPACEACILLIN_DRAIN)
	else if((GET_CLIENT(affected_mob) || plague?.in_training()) && prob(stage_rate()))
		update_stage(min(stage + 1, max_stages))
	if(frozen && stage < HERETIC_PLAGUE_FROZEN_FIT_STAGE)
		return
	symptoms()

/datum/disease/heretic_plague/proc/symptoms()
	var/mob/living/carbon/host = affected_mob
	switch(stage)
		if(1)
			if(prob(HERETIC_PLAGUE_THROAT_PROB))
				to_chat(host, span_warning(pick("Першит в горле.", "Хочется откашляться, но не выходит.", "Знобит, хотя вокруг не холодно.")))
			return
		if(2)
			if(prob(HERETIC_PLAGUE_COUGH_PROB))
				fit(HERETIC_PLAGUE_FIT_COUGH)
			if(prob(HERETIC_PLAGUE_HEAT_PROB))
				host.adjust_bodytemperature(HERETIC_PLAGUE_HEAT_TEMP)
				host.adjustStaminaLoss(HERETIC_PLAGUE_HEAT_STAMINA)
				to_chat(host, span_warning(pick("Вас бросает в жар.", "Лоб горит, по спине течёт пот.", "Ломит всё тело.")))
			return
	if(prob(HERETIC_PLAGUE_BUBO_COUGH_PROB))
		fit(HERETIC_PLAGUE_FIT_COUGH)
	if(QDELETED(src))
		return
	if(prob(HERETIC_PLAGUE_VOMIT_PROB))
		fit(HERETIC_PLAGUE_FIT_VOMIT)
	if(QDELETED(src))
		return
	if(prob(HERETIC_PLAGUE_ACHE_PROB))
		sicken(HERETIC_PLAGUE_ACHE_BRUTE)
		to_chat(host, span_warning("Бубон под мышкой дёргает тупой болью."))
	if(stage < HERETIC_PLAGUE_GRAVE_STAGE)
		return
	if(prob(HERETIC_PLAGUE_DELIRIUM_PROB))
		host.confused = max(host.confused, HERETIC_PLAGUE_CONFUSION)
		host.hallucination = max(host.hallucination, HERETIC_PLAGUE_HALLUCINATION)
		to_chat(host, span_warning(pick("Стены плывут.", "В углу кто-то стоит в длинном плаще и клюве.", "Мысли путаются, как в жару.")))
	if(prob(HERETIC_PLAGUE_LUNG_PROB))
		harm_organ(ORGAN_SLOT_LUNGS, HERETIC_PLAGUE_LUNG_DAMAGE)
	if(stage < 5)
		return
	if(prob(HERETIC_PLAGUE_SEIZURE_PROB))
		seizure()
	if(QDELETED(src))
		return
	if(prob(HERETIC_PLAGUE_BURST_PROB * (strain_school == HERETIC_PLAGUE_SCHOOL_BUBONIC ? HERETIC_PLAGUE_BUBONIC_BURST_MULT : 1)))
		fit(HERETIC_PLAGUE_FIT_BURST)

/// Урон стадий не опускает здоровье ниже HERETIC_PLAGUE_DAMAGE_FLOOR: добивают приёмы еретика, а не болезнь.
/datum/disease/heretic_plague/proc/sicken(brute = 0, tox = 0)
	var/room = affected_mob.health - HERETIC_PLAGUE_DAMAGE_FLOOR
	if(room <= 0)
		return 0
	if(HAS_TRAIT(affected_mob, TRAIT_TOXINLOVER))
		brute += tox
		tox = 0
	var/tox_room = max(HERETIC_PLAGUE_TOX_CAP - affected_mob.getToxLoss(), 0)
	if(tox > tox_room)
		brute += tox - tox_room
		tox = tox_room
	brute = min(brute, room)
	tox = min(tox, room - brute)
	if(brute > 0)
		affected_mob.adjustBruteLoss(brute)
	if(tox > 0)
		affected_mob.adjustToxLoss(tox)
	return brute + tox

/datum/disease/heretic_plague/proc/harm_organ(slot, amount)
	if(affected_mob.health <= HERETIC_PLAGUE_DAMAGE_FLOOR)
		return
	var/obj/item/organ/organ = affected_mob.getorganslot(slot)
	var/room = organ ? organ.maxHealth * HERETIC_PLAGUE_ORGAN_CAP / 100 - organ.damage : 0
	if(room > 0)
		affected_mob.adjustOrganLoss(slot, min(amount, room))

/datum/disease/heretic_plague/proc/seizure()
	var/mob/living/carbon/host = affected_mob
	var/mult = strain_school == HERETIC_PLAGUE_SCHOOL_PNEUMONIC ? 1 - HERETIC_PLAGUE_PNEUMONIC_SEIZURE_CUT / 100 : 1
	var/organ = HERETIC_PLAGUE_SEIZURE_ORGAN + (strain_school == HERETIC_PLAGUE_SCHOOL_SEPTIC ? HERETIC_PLAGUE_SEPTIC_ORGAN_BONUS : 0)
	host.visible_message(span_danger("[host] валится на пол, сотрясаясь от кашля, изо рта идёт чёрная пена."), span_userdanger("Чёрная смерть скручивает вас приступом!"))
	host.Knockdown(HERETIC_PLAGUE_SEIZURE_KNOCKDOWN)
	sicken(HERETIC_PLAGUE_SEIZURE_BRUTE * mult, HERETIC_PLAGUE_SEIZURE_TOX * mult)
	harm_organ(ORGAN_SLOT_LUNGS, organ * mult)
	harm_organ(ORGAN_SLOT_LIVER, organ * mult)
	fit(HERETIC_PLAGUE_FIT_COUGH)

/// Приступ по требованию: кашель, рвота или лопнувший бубон. Каждый кормит еретика рядом Миазмами.
/datum/disease/heretic_plague/proc/fit(kind)
	var/mob/living/carbon/host = affected_mob
	if(!host || QDELETED(host) || host.stat == DEAD)
		return FALSE
	switch(kind)
		if(HERETIC_PLAGUE_FIT_COUGH)
			cough()
		if(HERETIC_PLAGUE_FIT_VOMIT)
			if(!vomit())
				return FALSE
		if(HERETIC_PLAGUE_FIT_BURST)
			if(!burst())
				return FALSE
		else
			return FALSE
	if(!QDELETED(src))
		owner_knowledge()?.on_host_fit(host, src, kind)
	return TRUE

/datum/disease/heretic_plague/proc/cough_range()
	. = stage >= 5 ? 3 : (stage >= 3 ? 2 : 1)
	if(strain_school == HERETIC_PLAGUE_SCHOOL_PNEUMONIC)
		. += HERETIC_PLAGUE_PNEUMONIC_COUGH_BONUS

/datum/disease/heretic_plague/proc/cough()
	var/mob/living/carbon/host = affected_mob
	host.visible_message(span_warning("[host] заходится мокрым надсадным кашлем."), span_warning("Вы заходитесь кашлем, во рту привкус гноя."))
	playsound(host, HERETIC_PLAGUE_COUGH_SFX, 40, TRUE)
	new /obj/effect/temp_visual/heretic_plague/cough(get_turf(host))
	spread(cough_range())

/// Кровавая рвота ранит через sicken(), а не через vomit(): иначе она пробивает пол урона.
/datum/disease/heretic_plague/proc/vomit()
	var/mob/living/carbon/host = affected_mob
	if(HAS_TRAIT(host, TRAIT_NOHUNGER))
		return FALSE
	var/bloody = stage >= HERETIC_PLAGUE_GRAVE_STAGE
	if(bloody)
		host.visible_message(span_danger("[host] сгибается пополам и выплёвывает на пол чёрную кровь."), span_userdanger("Вас выворачивает чёрной кровью."))
	else
		host.visible_message(span_warning("[host] сгибается пополам в приступе рвоты."), span_warning("Вас выворачивает, во рту горько и гнилостно."))
	host.vomit(HERETIC_PLAGUE_VOMIT_NUTRITION, bloody, FALSE, message = FALSE, harm = FALSE)
	heretic_plague_sound(host, "vomit", 50, TRUE)
	if(bloody)
		sicken(HERETIC_PLAGUE_VOMIT_BRUTE)
	return TRUE

/datum/disease/heretic_plague/proc/burst()
	var/mob/living/carbon/host = affected_mob
	var/turf/center = get_turf(host)
	if(!center || !isturf(host.loc))
		return FALSE
	for(var/turf/open/spot in range(1, center))
		if(disease_air_spread_walk(center, spot))
			host.add_splatter_floor(spot)
	new /obj/effect/temp_visual/heretic_plague/burst(center)
	heretic_plague_sound(host, "burst", 50, TRUE)
	host.visible_message(span_danger("У [host] с влажным хлопком лопается бубон, брызги разлетаются вокруг."), span_userdanger("Бубон лопается, горячий гной течёт по коже."))
	return TRUE

/// Пассивного заражения по воздуху нет: заражают только приступы и приёмы, и маска носителя глушит его кашель.
/datum/disease/heretic_plague/spread(force_spread = 0)
	var/mob/living/carbon/host = affected_mob
	if(!force_spread || !host || !isturf(host.loc))
		return
	if(host.reagents?.has_reagent(/datum/reagent/medicine/spaceacillin) || !host.CanSpreadAirborneDisease())
		return
	var/turf/source = host.loc
	for(var/mob/living/carbon/human/target in range(force_spread, source))
		if(target != host && disease_air_spread_walk(source, get_turf(target)))
			heretic_plague_breathe_in(target, src)

/// Заразу вдыхают: баллон и отсутствие дыхания спасают всегда, противогаз и биокапюшон - с шансом HERETIC_PLAGUE_MASK_BLOCK, без них заражение верное.
/proc/heretic_plague_breathe_in(mob/living/carbon/target, datum/disease/heretic_plague/strain)
	if(target.internal || HAS_TRAIT(target, TRAIT_NOBREATH))
		return FALSE
	if(!target.CanSpreadAirborneDisease() && prob(HERETIC_PLAGUE_MASK_BLOCK))
		return FALSE
	var/had = heretic_plague_of_serial(target, strain.strain_serial)
	target.ForceContractDisease(strain, TRUE, FALSE)
	return !had && heretic_plague_of_serial(target, strain.strain_serial)

/datum/disease/heretic_plague/proc/on_host_overlays(atom/source, list/overlays)
	SIGNAL_HANDLER
	var/static/list/visuals
	if(!visuals)
		visuals = list()
		for(var/state in list("bubo_1", "bubo_2", "host_flies", "host_haze"))
			visuals[state] = mutable_appearance(HERETIC_PLAGUE_FX_ICON, state, ABOVE_MOB_LAYER)
	if(stage < 3)
		return
	overlays += visuals[stage >= 5 ? "bubo_2" : "bubo_1"]
	// Мух над трупом показывает рассадник, когда тело вздуется.
	if(affected_mob.stat == DEAD)
		return
	overlays += visuals["host_flies"]
	if(stage >= 5)
		overlays += visuals["host_haze"]

/datum/disease/heretic_plague/proc/on_host_examine(atom/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	var/dead = affected_mob.stat == DEAD
	var/text
	if(stage >= 5)
		text = dead ? "Кожа в тёмных пятнах, тянет гнилью." : "Кожа в тёмных пятнах, над телом вьются мухи, тянет гнилью."
	else if(stage >= 3)
		text = dead ? "На шее и под мышками набухли чёрные вздутия." : "На шее и под мышками набухли чёрные вздутия, рядом кружит муха."
	if(text)
		examine_list += span_warning(text)
