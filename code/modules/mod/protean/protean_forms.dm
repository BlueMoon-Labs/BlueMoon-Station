/datum/species/mammal/protean/proc/grant_forms(mob/living/carbon/human/human)
	clear_forms()
	form_abilities = list(new /datum/action/innate/ability/humanoid_customization/protean(src), new /datum/action/innate/ability/slime_blobform/protean(src), new /datum/action/innate/ability/protean_beastform(src), new /datum/action/innate/ability/protean_climb_corpse(src))
	for(var/datum/action/ability as anything in form_abilities)
		ability.Grant(human)

/datum/species/mammal/protean/proc/clear_forms()
	QDEL_LIST(form_abilities)

/datum/species/mammal/protean/proc/body_form_available(mob/living/carbon/human/human)
	var/obj/item/organ/brain/protean/brain = human?.getorganslot(ORGAN_SLOT_BRAIN)
	return human && human.dna?.species == src && istype(brain) && !brain.dead && !brain.transform_user && !brain.rebuilding && !busy_action && human.loc != get_protean_modsuit(human) && !human.incapacitated()

/datum/species/mammal/protean/proc/is_puddle()
	var/datum/action/innate/ability/slime_blobform/protean/puddle = locate() in form_abilities
	return puddle?.is_puddle

// Множитель базового расхода металла по форме: применяется в метаболизме желудка к базовому голоду,
// а не к metabolism_modifier органа, чтобы не масштабировать стоимость регенерации и не терять фактор при замене желудка.
/datum/species/mammal/protean/proc/get_form_metabolism_factor()
	if(!is_puddle())
		return 1
	var/datum/action/innate/ability/slime_blobform/protean/blobform = locate() in form_abilities
	return blobform?.beast_state ? PROTEAN_BEAST_METABOLISM_FACTOR : PROTEAN_PUDDLE_METABOLISM_FACTOR

/datum/action/innate/ability/humanoid_customization/protean
	name = "Изменить тело"
	desc = "Изменить внешность своего тела."
	background_icon_state = "bg_tech_blue"

/datum/action/innate/ability/humanoid_customization/protean/IsAvailable(silent = FALSE)
	var/datum/species/mammal/protean/species = target
	return ..() && istype(species) && species.body_form_available(owner) && !species.is_puddle()

/datum/action/innate/ability/humanoid_customization/protean/change_form()
	. = ..()
	var/mob/living/carbon/human/human = owner
	if(QDELETED(src) || !isprotean(human))
		return
	var/obj/item/organ/brain/protean/brain = human.getorganslot(ORGAN_SLOT_BRAIN)
	if(istype(brain))
		brain.cache_limbs(human)

/datum/action/innate/ability/slime_blobform/protean
	name = "Форма лужи"
	desc = "Превратиться в лужу нанитов или восстановить тело. В луже: входящий урон снижен на 25%, расход металла вдвое ниже, но руки не работают и скорость низкая. Гуманоидная форма этих эффектов не имеет."
	background_icon_state = "bg_tech_blue"
	puddle_icon = PROTEAN_ORGAN_SPRITE
	puddle_state = PROTEAN_PUDDLE_STATE
	puddle_state_alt = PROTEAN_PUDDLE_STATE
	puddle_into_effect = /obj/effect/temp_visual/protean_to_suit
	puddle_into_effect_alt = /obj/effect/temp_visual/protean_to_suit
	puddle_from_effect = /obj/effect/temp_visual/protean_from_puddle
	puddle_from_effect_alt = /obj/effect/temp_visual/protean_from_puddle

/datum/action/innate/ability/slime_blobform/protean/IsAvailable()
	var/datum/species/mammal/protean/species = target
	return ..() && istype(species) && species.body_form_available(owner)

/datum/action/innate/ability/slime_blobform/protean
	var/beast_state
	// Какая форма сейчас применена к телу: PROTEAN_FORM_PUDDLE, PROTEAN_FORM_BEAST или null (гуманоид).
	var/applied_form_state

/datum/action/innate/ability/slime_blobform/protean/Activate()
	. = ..()
	apply_form_effects()

/datum/action/innate/ability/slime_blobform/protean/reset_form()
	var/mob/living/carbon/human/human = owner
	. = ..()
	remove_form_effects(human)

// Синхронизирует бафы/дебафы с текущей формой: гуманоид без модификаторов,
// лужа прочнее и экономнее, зверь быстрее лужи, но уязвимее и прожорливее.
// Идемпотентно: повторный вызов в той же форме ничего не меняет.
/datum/action/innate/ability/slime_blobform/protean/proc/apply_form_effects()
	var/mob/living/carbon/human/human = owner
	if(!human || QDELETED(human))
		return
	var/new_state = !is_puddle ? null : (beast_state ? PROTEAN_FORM_BEAST : PROTEAN_FORM_PUDDLE)
	if(new_state == applied_form_state)
		return
	remove_form_effects(human)
	applied_form_state = new_state
	if(!new_state)
		return
	if(new_state == PROTEAN_FORM_BEAST)
		human.physiology.set_modifier(src, "protean_form", additions = list("damage_resistance" = -PROTEAN_BEAST_DAMAGE_VULNERABILITY))
		human.add_movespeed_modifier(/datum/movespeed_modifier/protean_beastform)
		to_chat(human, span_warning("Форма зверя: вы быстрее лужи, но получаете на [PROTEAN_BEAST_DAMAGE_VULNERABILITY]% больше урона и расходуете металл в полтора раза быстрее."))
	else
		human.physiology.set_modifier(src, "protean_form", additions = list("damage_resistance" = PROTEAN_PUDDLE_DAMAGE_RESISTANCE))
		to_chat(human, span_notice("Форма лужи: входящий урон снижен на [PROTEAN_PUDDLE_DAMAGE_RESISTANCE]%, расход металла вдвое ниже. Руки не работают, скорость низкая."))

/datum/action/innate/ability/slime_blobform/protean/proc/remove_form_effects(mob/living/carbon/human/human)
	if(!applied_form_state)
		return
	var/removed_state = applied_form_state
	applied_form_state = null
	if(!human || QDELETED(human))
		return
	human.physiology?.remove_modifier(src, "protean_form")
	if(removed_state == PROTEAN_FORM_BEAST)
		human.remove_movespeed_modifier(/datum/movespeed_modifier/protean_beastform)

/datum/movespeed_modifier/protean_beastform
	multiplicative_slowdown = -PROTEAN_BEAST_SPEEDUP
	blacklisted_movetypes = FLYING | FLOATING

/datum/action/innate/ability/slime_blobform/protean/get_puddle_color(mob/living/carbon/human/human)
	if(beast_state)
		return null
	return BLOOD_COLOR_IRON

/datum/action/innate/ability/slime_blobform/protean/get_puddle_icon()
	if(beast_state)
		return 'icons/mob/pai.dmi'
	var/static/icon/puddle_sprite
	if(!puddle_sprite)
		puddle_sprite = build_puddle_icon()
	return puddle_sprite

/datum/action/innate/ability/slime_blobform/protean/proc/set_beast_form(new_state)
	var/mob/living/carbon/human/human = owner
	beast_state = new_state
	puddle_state = beast_state || PROTEAN_PUDDLE_STATE
	puddle_state_alt = puddle_state
	if(!is_puddle || !human || !tracked_overlay)
		return
	human.cut_overlay(tracked_overlay)
	var/mutable_appearance/puddle_overlay = mutable_appearance(icon = get_puddle_icon(), icon_state = puddle_state)
	if(!beast_state)
		puddle_overlay.color = BLOOD_COLOR_IRON
	tracked_overlay = puddle_overlay
	human.add_overlay(puddle_overlay)
	human.update_antag_overlays()
	apply_form_effects()

/datum/action/innate/ability/slime_blobform/protean/proc/build_puddle_icon()
	var/icon/animation = icon(PROTEAN_ORGAN_SPRITE, PROTEAN_PUDDLE_STATE)
	var/list/palette = get_puddle_palette()
	for(var/original_color in palette)
		animation.SwapColor(original_color, palette[original_color])
	var/icon/puddle_sprite = new()
	puddle_sprite.Insert(animation, PROTEAN_PUDDLE_STATE)
	return puddle_sprite

/datum/action/innate/ability/slime_blobform/protean/proc/get_puddle_palette()
	var/icon/original = icon(PROTEAN_ORGAN_SPRITE, PROTEAN_PUDDLE_STATE, frame = 1)
	var/icon/nanites = icon(PROTEAN_ORGAN_SPRITE, "puddle")
	var/list/palette = list()
	for(var/x in 1 to original.Width())
		for(var/y in 1 to original.Height())
			var/original_color = original.GetPixel(x, y)
			if(original_color)
				palette[original_color] = nanites.GetPixel(x, y)
	return palette

/datum/action/innate/ability/protean_beastform
	name = "Форма зверя"
	desc = "Выбрать спрайт зверя вместо лужи нанитов, как у ПАИ, или вернуться в лужу. Зверь движется с обычной скоростью гуманоида, получает на 25% больше входящего урона и расходует металл в полтора раза быстрее."
	background_icon_state = "bg_tech_blue"
	var/static/list/beast_choices = list(
		"Лужа нанитов" = null,
		"Кошка" = "cat",
		"Мышь" = "mouse",
		"Корги" = "corgi",
		"Лиса" = "fox",
		"Кролик" = "rabbit",
		"Попугай" = "parrot",
		"Медведь" = "bear",
		"Ворона" = "crow",
		"Обезьяна" = "monkey",
		"Змея" = "snake",
		"Паук" = "spiderbot",
		"Гриб" = "mushroom")

/datum/action/innate/ability/protean_beastform/IsAvailable(silent = FALSE)
	var/datum/species/mammal/protean/species = target
	return ..() && istype(species) && species.body_form_available(owner) && species.is_puddle()

/datum/action/innate/ability/protean_beastform/Activate()
	var/mob/living/carbon/human/human = owner
	var/datum/species/mammal/protean/species = target
	if(!human || !istype(species) || !species.is_puddle())
		return
	var/choice = tgui_input_list(human, "Каким зверем ходить вместо лужи?", "Форма зверя", beast_choices)
	if(!choice || QDELETED(src) || QDELETED(human))
		return
	var/datum/action/innate/ability/slime_blobform/protean/blobform = locate() in species.form_abilities
	if(!blobform)
		return
	blobform.set_beast_form(beast_choices[choice])
	to_chat(human, span_notice("Форма зверя: [choice]."))

/datum/action/innate/ability/protean_climb_corpse
	name = "Залезть на труп"
	desc = "В форме лужи или зверя забраться на соседний труп, чтобы спрятаться на нём. Повторное использование — спуститься."
	background_icon_state = "bg_tech_blue"

/datum/action/innate/ability/protean_climb_corpse/IsAvailable(silent = FALSE)
	var/datum/species/mammal/protean/species = target
	if(!istype(species) || !species.is_puddle())
		return FALSE
	var/mob/living/buckled_mob = astype(owner?.buckled, /mob/living)
	if(buckled_mob?.stat == DEAD)
		return ..()
	return ..() && species.body_form_available(owner)

/datum/action/innate/ability/protean_climb_corpse/Activate()
	set waitfor = FALSE
	var/mob/living/carbon/human/human = owner
	var/datum/species/mammal/protean/species = target
	if(!human || !istype(species) || !species.is_puddle())
		return
	var/mob/living/carbon/human/corpse = astype(human.buckled, /mob/living/carbon/human)
	if(corpse?.stat == DEAD)
		corpse.unbuckle_mob(human, force = TRUE)
		human.visible_message(span_notice("[human] спускается с трупа."))
		return
	for(var/mob/living/carbon/human/candidate in range(1, human))
		if(candidate.stat == DEAD && candidate != human)
			corpse = candidate
			break
	if(!corpse)
		to_chat(human, span_warning("Рядом нет трупа, на который можно залезть."))
		return
	human.visible_message(span_notice("[human] начинает забираться на [corpse]..."))
	sleep(1 SECONDS)
	if(QDELETED(src) || QDELETED(human) || QDELETED(corpse) || !species.is_puddle() || corpse.stat != DEAD || !human.Adjacent(corpse) || human.buckled)
		return
	corpse.buckle_mob(human, TRUE, TRUE, hands_needed = 0, target_hands_needed = 0, buckle_type = RIDING_PIGGYBACK)

/obj/item/mod/control/pre_equipped/protean/relaymove(mob/living/carbon/human/user, direction)
	if(user != get_protean() || user.loc != src || anchored || !direction || user.stat != CONSCIOUS)
		return FALSE
	if(wearer ? !isturf(wearer.loc) : !isturf(loc))
		return FALSE
	var/obj/item/organ/brain/protean/brain = user.getorganslot(ORGAN_SLOT_BRAIN)
	if(!istype(brain) || brain.dead || brain.transform_user || brain.rebuilding || !COOLDOWN_FINISHED(src, movement_cooldown))
		return FALSE
	COOLDOWN_START(src, movement_cooldown, PROTEAN_MOD_MOVE_DELAY)
	if(wearer)
		// Контроль тела: с активным сервомодулем Protean внутри костюма
		// ведёт тело носителя, как встроенный ИИ МОДа. Режим ограничен
		// перемещением и оплачивает каждый шаг зарядом ядра.
		var/obj/item/mod/module/protean_servo/servo = locate() in modules
		if(!servo?.active || wearer.pulledby?.grab_state > GRAB_PASSIVE || !servo.check_power(servo.movement_power_cost) || !wearer.Process_Spacemove(direction))
			return FALSE
		if(!step(wearer, direction))
			return FALSE
		servo.drain_power(servo.movement_power_cost)
		return TRUE
	return step(src, direction)

/datum/action/innate/ability/humanoid_customization/protean/Destroy()
	var/datum/species/mammal/protean/species = target
	if(istype(species))
		species.form_abilities -= src
	return ..()

/datum/action/innate/ability/slime_blobform/protean/Destroy()
	var/datum/species/mammal/protean/species = target
	if(istype(species))
		species.form_abilities -= src
	return ..()

/datum/action/innate/ability/protean_beastform/Destroy()
	var/datum/species/mammal/protean/species = target
	if(istype(species))
		species.form_abilities -= src
	return ..()

/datum/action/innate/ability/protean_climb_corpse/Destroy()
	var/datum/species/mammal/protean/species = target
	if(istype(species))
		species.form_abilities -= src
	return ..()

/obj/effect/temp_visual/protean_from_puddle
	parent_type = /obj/effect/temp_visual/protean_from_suit
	duration = 0.7 SECONDS
