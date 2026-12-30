#define SPECIES_DIONA_POD "diomorph"
#define RAD_EAT_AMOUNT 4
#define RAD_EAT_MESSAGE_PROB 10
#define NYMPH_DEATH_MIN 2
#define NYMPH_DEATH_MAX 3
#define PESTICIDE_TOX_DAMAGE 6
#define DIONA_REGROW_LIGHT 0.4
#define DIONA_REGROW_DELAY 6 MINUTES
#define DIONA_SHOE_SLOWDOWN 0.6
/// Сколько кровотока в тик закрывает фотосинтез при свете и сытости
#define DIONA_WOUND_SAP_FLOW 0.5
/// Сколько повреждений плоти/заражения снимает за тик лечение соками
#define DIONA_WOUND_SAP_FLESH 0.5
/// Базовое число тиков "срастания" на единицу тяжести перелома
#define DIONA_WOUND_MEND_BASE 60
/// Сколько урона органа (включая глаза) лечит за тик лечение соками
#define DIONA_ORGAN_SAP_HEAL 0.5

/datum/species/diona
	name = "Diona"
	id = SPECIES_DIONA
	say_mod = "chirps"
	default_color = "59CE00"
	heatmod = 3
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/plant
	exotic_blood_color = BLOOD_COLOR_PLANT
	damage_overlay_type = "human"
	attack_verb = "claw"
	attack_sound = 'sound/weapons/slice.ogg'
	miss_sound = 'sound/weapons/slashmiss.ogg'
	liked_food = VEGETABLES | FRUIT | GRAIN
	disliked_food = MEAT | DAIRY
	species_traits = list(MUTCOLORS, EYECOLOR, CAN_SCAR, HAS_FLESH, HAS_BONE, HAIR)
	inherent_biotypes = MOB_ORGANIC|MOB_HUMANOID
	mutant_bodyparts = list(
		"mcolor" = "59CE00",
		"mcolor2" = "59CE00",
		"mcolor3" = "59CE00",
		"mam_tail" = "None",
		"mam_ears" = "None",
		"mam_snouts" = "None",
		"insect_wings" = "None",
		"deco_wings" = "None",
		"horns" = "None",
		"taur" = "None",
		"mam_body_markings" = list()
	)
	tail_type = "mam_tail"
	wagging_type = "mam_waggingtail"
	override_bp_icon = 'modular_bluemoon/diona/icons/mob/human_parts_diona.dmi'
	limbs_id = SPECIES_DIONA
	species_language_holder = /datum/language_holder/diona
	languagewhitelist = list("Rootsong")
	species_category = SPECIES_CATEGORY_PLANT
	speedmod = 1.25
	inherent_traits = list(CAN_BE_OPERATED_WITHOUT_PAIN, TRAIT_RESISTLOWPRESSURE, TRAIT_RESISTHIGHPRESSURE, TRAIT_NOBREATH)

	inherent_factions = list("plants", "vines")
	inherent_elements = list(
		list(/datum/element/stackable/photosynthesis, -1, -1, -1, -1, 10, 0.5, 0.2, -1000),
		list(/datum/element/stackable/diona_regrowth, DIONA_REGROW_DELAY),
	)
	species_signals = list(COMSIG_CARBON_POST_BIOLOGY = PROC_REF(on_diona_life))
	reagent_reactions = list(
		/datum/reagent/nitrogen = PROC_REF(metabolize_nutrients),
		/datum/reagent/phosphorus = PROC_REF(metabolize_nutrients),
		/datum/reagent/diethylamine = PROC_REF(metabolize_nutrients),
		/datum/reagent/water = PROC_REF(metabolize_nutrients),
		/datum/reagent/blood = PROC_REF(metabolize_nutrients),
	)
	reagent_family_reactions = list(
		/datum/reagent/toxin/plantbgone = PROC_REF(metabolize_pesticide),
		/datum/reagent/medicine = PROC_REF(metabolize_medicine),
	)
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/diona),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/diona),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/diona),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/diona),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/pod),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix/diona),
			),
		),
	)
	var/pod_grown = FALSE

/datum/species/diona/random_name(gender, unique, lastname)
	var/new_name = "[pick(list("To Sleep Beneath", "Wind Over", "Embrace of", "Dreams of", "Witnessing", "To Walk Beneath", "Approaching the", "Song of"))]"
	new_name += " [pick(list("the Void", "the Sky", "Encroaching Night", "Planetsong", "Starsong", "the Wandering Star", "the Empty Day", "Daybreak", "Nightfall", "the Rain"))]"
	return new_name

/datum/species/diona/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	. = ..()
	if(!is_active_on(C) || !ishuman(C))
		return
	sync_shoe_slowdown(C)
	C.grant_ability_from_source(list(INNATE_ABILITY_HUMANOID_CUSTOMIZATION), ABILITY_SOURCE_SPECIES)

/datum/species/diona/on_species_loss(mob/living/carbon/C, datum/species/new_species, pref_load)
	if(!istype(new_species, /datum/species/diona))
		for(var/mob/living/simple_animal/diona_nymph/inner in C.contents)
			inner.split(forced = TRUE)
	. = ..()
	if(!QDELETED(C))
		C.remove_movespeed_modifier(/datum/movespeed_modifier/diona_shoes)
		C.remove_ability_from_source(list(INNATE_ABILITY_HUMANOID_CUSTOMIZATION), ABILITY_SOURCE_SPECIES)

/datum/species/diona/on_clothing_changed(mob/living/carbon/human/body, obj/item/item, slot)
	. = ..()
	if(slot == ITEM_SLOT_FEET && is_active_on(body))
		sync_shoe_slowdown(body)

/datum/species/diona/proc/sync_shoe_slowdown(mob/living/carbon/human/body)
	if(body.shoes)
		body.add_movespeed_modifier(/datum/movespeed_modifier/diona_shoes)
	else
		body.remove_movespeed_modifier(/datum/movespeed_modifier/diona_shoes)

/datum/species/diona/on_hit(obj/item/projectile/P, mob/living/carbon/human/H)
	switch(P.type)
		if(/obj/item/projectile/energy/floramut)
			P.nodamage = TRUE
			H.DefaultCombatKnockdown(1 SECONDS)
			if(prob(80))
				H.easy_randmut(NEGATIVE + MINOR_NEGATIVE)
			else
				H.easy_randmut(POSITIVE)
			H.domutcheck()
			H.visible_message(span_warning("[H] корчится, пока нимфы внутри извиваются и мутируют."), span_userdanger("Вы все неприятно извиваетесь, ощущая, как меняются ваши гены!"))
		if(/obj/item/projectile/energy/florayield)
			P.nodamage = TRUE
			H.heal_overall_damage(5, 5)
			H.visible_message(span_notice("[H] словно наполняется силой, когда [P] попадает в его тело."), span_notice("Твоё тело жадно впитывает [P]."))
	return ..()

/datum/species/diona/proc/on_diona_life(mob/living/carbon/human/body, delta_time, times_fired)
	SIGNAL_HANDLER
	if(!is_active_on(body) || body.stat == DEAD)
		return
	if(body.GetComponent(/datum/component/nanites))
		body.adjustToxLoss(0.17)
		if(is_active_on(body) && prob(5))
			to_chat(body, span_noticealien("Мы чувствуем внутри паразитов. Они вредят нам, нужно от них избавиться."))
	on_plant_life(body, delta_time, times_fired)

/datum/species/diona/metabolize_pesticide(mob/living/carbon/human/body, delta_time, times_fired, function_signal, datum/reagent/chem)
	body.adjustToxLoss(PESTICIDE_TOX_DAMAGE)
	return consume_reagent_dose(body, chem)

/datum/species/diona/proc/metabolize_medicine(mob/living/carbon/human/body, delta_time, times_fired, function_signal, datum/reagent/chem)
	return consume_reagent_dose(body, chem)

/datum/species/diona/proc/metabolize_nutrients(mob/living/carbon/human/body, delta_time, times_fired, function_signal, datum/reagent/chem)
	switch(chem.type)
		if(/datum/reagent/nitrogen)
			body.adjustFireLoss(-2 * REM)
		if(/datum/reagent/phosphorus)
			body.adjustBruteLoss(-2 * REM)
		if(/datum/reagent/diethylamine, /datum/reagent/water)
			body.adjust_nutrition(2 * REM, NUTRITION_LEVEL_WELL_FED)
		if(/datum/reagent/blood)
			body.adjustCloneLoss(-2 * REM)
	return consume_reagent_dose(body, chem)

/datum/species/diona/handle_mutations_and_radiation(mob/living/carbon/human/H)
	var/radiation = H.radiation
	if(radiation <= 0)
		return TRUE
	H.radiation = max(radiation - RAD_EAT_AMOUNT, 0)
	H.adjust_nutrition(RAD_EAT_AMOUNT * 2, NUTRITION_LEVEL_WELL_FED)
	H.adjustBruteLoss(-RAD_EAT_AMOUNT * 0.5)
	H.adjustFireLoss(-RAD_EAT_AMOUNT * 0.5)
	if(prob(RAD_EAT_MESSAGE_PROB))
		to_chat(H, span_notice("Ты чувствуешь разливающееся по коре тепло, впитывая радиацию."))
	return TRUE

/datum/species/diona/proc/can_split_on_death(mob/living/carbon/human/body, mob/living/simple_animal/diona_nymph/heir, turf/position)
	return is_active_on(body) && body.mob_transforming && body.stat == DEAD && get_turf(body) == position && !QDELETED(heir) && heir.loc == position && heir.stat != DEAD

/datum/species/diona/spec_death(gibbed, mob/living/carbon/human/H)
	if(gibbed || H.stat != DEAD || H.mob_transforming)
		return ..()
	var/turf/position = get_turf(H)
	if(!position)
		return ..()
	H.mob_transforming = TRUE
	var/inhabited = H.mind || H.key
	var/mob/living/simple_animal/diona_nymph/heir = new(position)
	if(inhabited)
		heir.name = "diona nymph ([H.real_name])"
		heir.real_name = heir.name
		if(H.vocal_bark_id)
			heir.set_bark(H.vocal_bark_id)
		heir.vocal_speed = H.vocal_speed
		heir.vocal_pitch = H.vocal_pitch
		heir.vocal_pitch_range = H.vocal_pitch_range
	var/datum/callback/validate = CALLBACK(src, PROC_REF(can_split_on_death), H, heir, position)
	if(!H.try_transformation_transfer(heir, force_key_move = !!H.key, validate = validate) || !validate.Invoke() || H.mind || H.key)
		if(!QDELETED(H))
			H.mob_transforming = FALSE
		return FALSE
	H.visible_message(span_danger("[H] распадается с тихим скрипом, обнажая клубок извивающихся дионных нимф!"))
	playsound(position, 'modular_bluemoon/diona/sound/diona_crunch.ogg', 60, TRUE)
	for(var/mob/living/simple_animal/diona_nymph/inner in H.contents)
		inner.split(forced = TRUE)
	var/count = rand(NYMPH_DEATH_MIN, NYMPH_DEATH_MAX)
	for(var/i in 2 to count)
		new /mob/living/simple_animal/diona_nymph(position)
	if(inhabited)
		log_game("Разум [key_name(heir)] переселился в нимфу-наследника при смерти в [AREACOORD(position)].")
		to_chat(heir, span_noticealien("Отголоски твоего расщепившегося сознания собираются в одном маленьком теле. Ты выжил — в каком-то смысле."))
	else
		poll_ghost_for_nymph(heir)
	if(is_active_on(H) && H.stat == DEAD && !H.mind && !H.key)
		H.dust(TRUE, TRUE)
	else if(!QDELETED(H))
		H.mob_transforming = FALSE
	return TRUE

/datum/species/diona/pod
	name = "Diomorph"
	id = SPECIES_DIONA_POD
	pod_grown = TRUE

/datum/movespeed_modifier/diona_shoes
	multiplicative_slowdown = DIONA_SHOE_SLOWDOWN

/datum/element/stackable/diona_regrowth
	element_flags = ELEMENT_BESPOKE | ELEMENT_DETACH
	id_arg_index = 2
	var/regrow_delay = DIONA_REGROW_DELAY
	var/list/growth

/datum/element/stackable/diona_regrowth/Attach(datum/target, delay)
	if(!iscarbon(target))
		return ELEMENT_INCOMPATIBLE
	. = ..()
	if(. == ELEMENT_INCOMPATIBLE || QDELETED(target) || !ishuman(target) || growth?[target])
		return
	regrow_delay = delay
	if(!growth)
		growth = list()
		START_PROCESSING(SSobj, src)
	growth[target] = new /datum/diona_growth(target)

/datum/element/stackable/diona_regrowth/Detach(datum/target)
	. = ..()
	if(!growth?[target] || LAZYACCESS(attached_atoms, target))
		return
	var/datum/diona_growth/state = growth[target]
	LAZYREMOVE(growth, target)
	if(!growth)
		STOP_PROCESSING(SSobj, src)
	qdel(state)

/datum/element/stackable/diona_regrowth/process()
	for(var/mob/living/carbon/human/body as anything in growth)
		var/datum/diona_growth/state = growth?[body]
		if(QDELETED(body) || QDELETED(state) || body.stat == DEAD)
			continue
		var/turf/floor = body.loc
		var/light_ok = isturf(floor) && floor.get_lumcount() >= DIONA_REGROW_LIGHT
		var/nourished = body.nutrition >= NUTRITION_LEVEL_WELL_FED || body.reagents?.has_reagent(/datum/reagent/water)
		state.recover(body, light_ok && nourished, regrow_delay)

// Экземпляр на одно тело. При смене формы прекращаются и рост, и накопление прогресса переломов.
/datum/diona_growth
	var/next_regrowth = 0
	var/growing_id
	var/datum/limb_slot/growing_place
	var/list/mend_progress

/datum/diona_growth/New(mob/living/carbon/human/body)
	. = ..()
	RegisterSignal(body, COMSIG_CARBON_LOSE_WOUND, PROC_REF(forget_wound))
	RegisterSignal(body, COMSIG_CARBON_POST_ATTACH_LIMB, PROC_REF(on_attached))

/datum/diona_growth/Destroy()
	growing_place = null
	mend_progress = null
	return ..()

/datum/diona_growth/proc/forget_wound(mob/living/carbon/body, datum/wound/wound)
	SIGNAL_HANDLER
	LAZYREMOVE(mend_progress, wound)

/datum/diona_growth/proc/on_attached(mob/living/carbon/body, obj/item/bodypart/part, special, id)
	SIGNAL_HANDLER
	if(id == growing_id)
		growing_id = null
		growing_place = null

// Сначала кисти, затем опоры и голова. Псевдонимы одной опоры в список мест не входят.
/datum/diona_growth/proc/missing_limb(mob/living/carbon/human/body)
	var/support_id
	var/head_id
	for(var/id in body.limb_slots)
		var/datum/limb_slot/place = body.limb_slots[id]
		if(!place.regenerates || body.limbs_by_id[id])
			continue
		if(place.hand_index)
			return id
		if(place.support && !support_id)
			support_id = id
		else if(place.zone == BODY_ZONE_HEAD && !head_id)
			head_id = id
	return support_id || head_id

/datum/diona_growth/proc/recover(mob/living/carbon/human/body, can_grow, delay)
	if(QDELETED(src) || QDELETED(body) || body.stat == DEAD)
		return
	if(can_grow)
		mend_wounds(body)
		if(QDELETED(src) || QDELETED(body) || body.stat == DEAD)
			return
		mend_organs(body)
	if(QDELETED(src) || QDELETED(body) || body.stat == DEAD || world.time < next_regrowth)
		return
	if(!can_grow)
		if(growing_id)
			to_chat(body, span_warning("Соки отливают от раны — рост конечности приостановлен."))
			growing_id = null
			growing_place = null
		return
	if(!growing_id || body.limb_slots[growing_id] != growing_place || !growing_place.regenerates || body.limbs_by_id[growing_id])
		growing_id = missing_limb(body)
		growing_place = growing_id ? body.limb_slots[growing_id] : null
		if(growing_id)
			next_regrowth = world.time + delay
			to_chat(body, span_notice("Вы чувствуете, как соки стекают к ране. Утраченная конечность начала медленно расти заново."))
		return
	var/id = growing_id
	growing_id = null
	growing_place = null
	next_regrowth = world.time + delay
	if(!body.grow_limb_in_slot(id, add_scar = TRUE) || QDELETED(src) || QDELETED(body))
		return
	var/obj/item/bodypart/regrown = body.limbs_by_id[id]
	if(!QDELETED(regrown) && regrown.owner == body)
		body.visible_message(span_notice("На месте утраченной конечности [body] проклёвывается свежий побег."), span_notice("Новая конечность полностью сформировалась."))

/**
 * Медленное заживление ран соками: требуется и свет (DIONA_REGROW_LIGHT), и питание
 * (сытость либо вода в организме). Порезы и колотые раны просто теряют кровоток -
 * их собственный процесс довершает свёртывание и понижение тяжести. Ожоги теряют
 * повреждения плоти и заражение. Переломы копят прогресс и срастаются сами,
 * по тем же правилам неспешности, что и отращивание конечностей.
 */
/datum/diona_growth/proc/mend_wounds(mob/living/carbon/human/H)
	var/list/finished_mends
	for(var/obj/item/bodypart/BP as anything in H.bodyparts)
		if(QDELETED(src) || QDELETED(H) || H.stat == DEAD)
			return
		if(QDELETED(BP) || BP.owner != H || BP.is_robotic_limb())
			continue
		for(var/datum/wound/W as anything in BP.wounds)
			if(QDELETED(src) || QDELETED(H) || H.stat == DEAD)
				return
			if(QDELETED(W) || W.victim != H || W.limb != BP)
				continue
			if(istype(W, /datum/wound/slash))
				var/datum/wound/slash/cut = W
				if(cut.blood_flow <= 0)
					continue
				cut.blood_flow = max(cut.blood_flow - DIONA_WOUND_SAP_FLOW, 0)
				BP.update_part_wound_overlay()
				if(prob(10))
					to_chat(H, span_notice("Соки стекаются к ране на [BP.ru_name_v], медленно затягивая её."))
			else if(istype(W, /datum/wound/pierce))
				var/datum/wound/pierce/puncture = W
				if(puncture.blood_flow <= 0)
					continue
				puncture.blood_flow = max(puncture.blood_flow - DIONA_WOUND_SAP_FLOW, 0)
				BP.update_part_wound_overlay()
				if(prob(10))
					to_chat(H, span_notice("Соки стекаются к ране на [BP.ru_name_v], медленно затягивая её."))
			else if(istype(W, /datum/wound/burn))
				var/datum/wound/burn/scorch = W
				var/mended = FALSE
				if(scorch.flesh_damage > 0)
					scorch.flesh_damage = max(scorch.flesh_damage - DIONA_WOUND_SAP_FLESH, 0)
					mended = TRUE
				if(scorch.infestation > 0)
					scorch.infestation = max(scorch.infestation - DIONA_WOUND_SAP_FLESH, 0)
					mended = TRUE
				if(mended && prob(10))
					to_chat(H, span_notice("Обожжённая кора на [BP.ru_name_v] размягчается и нарастает заново."))
			else if(istype(W, /datum/wound/blunt))
				if(mend_bone(H, W, BP))
					LAZYADD(finished_mends, W)
	for(var/datum/wound/W as anything in finished_mends)
		if(QDELETED(src) || QDELETED(H) || H.stat == DEAD)
			return
		if(QDELETED(W) || W.victim != H)
			continue
		log_wound(H, W)
		W.remove_wound()

/**
 * Медленное восстановление органов соками, включая глаза-узлы: те же условия,
 * что и для ран - свет и питание. Лечит и отказавшие органы: отрицательный
 * applyOrganDamage() сам снимает флаг ORGAN_FAILING.
 */
/datum/diona_growth/proc/mend_organs(mob/living/carbon/human/H)
	for(var/obj/item/organ/O in H.internal_organs)
		if(QDELETED(src) || QDELETED(H) || H.stat == DEAD)
			return
		if(O.owner != H || O.organ_flags & ORGAN_SYNTHETIC)
			continue
		if(O.damage <= 0)
			continue
		O.applyOrganDamage(-DIONA_ORGAN_SAP_HEAL)
		if(prob(3))
			to_chat(H, span_notice("Ты чувствуешь разливающееся тепло - соки восстанавливают твои внутренние органы."))

/**
 * Срастание переломов/вывихов силами самого растения. Скорость привязана к
 * регенерации конечностей: базовые DIONA_WOUND_MEND_BASE тиков SSobj (2 сек.)
 * за каждую ступень тяжести, т.е. вывих ~4 минуты, тяжёлый перелом ~6,
 * открытый ~8 минут при свете и сытости. Возвращает TRUE, когда рана полностью
 * срослась и её можно снять (снятие - вне цикла по списку ран).
 */
/datum/diona_growth/proc/mend_bone(mob/living/carbon/human/H, datum/wound/blunt/W, obj/item/bodypart/BP)
	LAZYINITLIST(mend_progress)
	var/progress = ++mend_progress[W]
	if(progress == 1)
		to_chat(H, span_notice("Нимфы в глубине твоей [BP.ru_name] принимаются стягивать разошедшиеся волокна, заполняя трещины свежей древесиной."))
		return FALSE
	if(progress < DIONA_WOUND_MEND_BASE * W.severity)
		if(prob(5))
			to_chat(H, span_notice("Повреждение в твоей [BP.ru_name] потрескивает, срастаясь под напором соков..."))
		return FALSE
	LAZYREMOVE(mend_progress, W)
	to_chat(H, span_green("Волокна твоей [BP.ru_name] сплелись заново — повреждение больше не грозит тебе!"))
	return TRUE

#undef RAD_EAT_AMOUNT
#undef RAD_EAT_MESSAGE_PROB
#undef NYMPH_DEATH_MIN
#undef NYMPH_DEATH_MAX
#undef DIONA_WOUND_SAP_FLOW
#undef DIONA_WOUND_SAP_FLESH
#undef DIONA_WOUND_MEND_BASE
#undef DIONA_ORGAN_SAP_HEAL
