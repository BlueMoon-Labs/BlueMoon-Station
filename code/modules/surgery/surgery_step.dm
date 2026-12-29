/datum/surgery_step
	var/name
	var/list/implements = list()	//format is path = probability of success. alternatively
	var/implement_type = null		//the current type of implement used. This has to be stored, as the actual typepath of the tool may not match the list type.
	var/accept_hand = FALSE				//does the surgery step require an open hand? If true, ignores implements. Compatible with accept_any_item.
	var/accept_any_item = FALSE			//does the surgery step accept any item? If true, ignores implements. Compatible with require_hand.
	var/time = 10					//how long does the step take?
	var/repeatable = FALSE				//can this step be repeated? Make shure it isn't last step, or it used in surgery with `can_cancel = 1`. Or surgion will be stuck in the loop
	var/list/chems_needed = list()  //list of chems needed to complete the step. Even on success, the step will have no effect if there aren't the chems required in the mob.
	var/require_all_chems = TRUE    //any on the list or all on the list?
	var/silicons_obey_prob = FALSE
	var/preop_sound //Sound played when the step is started
	var/success_sound //Sound played if the step succeeded
	var/failure_sound //Sound played if the step fails
	var/stop_implements = FALSE // Stop chain of use implements (like stops the mesh from being applied during the operation etc.)
	var/static/list/_max_chance_implements = list() // cache for proc get_max_chance_implements()

	var/changes_limb = FALSE

// TRUE означает, что клик использован хирургией. Успех самого этапа возвращает initiate().
/datum/surgery_step/proc/try_op(mob/user, mob/living/target, target_zone, obj/item/tool, datum/surgery/surgery, try_to_fail = FALSE, step_index)
	target_zone = get_surgery_zone(target, target_zone)
	if(QDELETED(surgery) || surgery.target != target || surgery.location != target_zone)
		return FALSE
	var/original_status = surgery.status
	if(!step_index)
		step_index = original_status
	var/accepted = accept_hand && (!tool || iscyborg(user))
	if(tool)
		if(!accept_any_item)
			implement_type = get_implement_type(tool)
		if((accept_any_item || implement_type) && tool_check(user, tool))
			accepted = TRUE
	if(accepted)
		if(!surgery.ignore_clothes && !get_location_accessible(target, target_zone, surgery.operated_bodypart))
			target.balloon_alert(user, "Одежда мешает!")
			return TRUE
		surgery.status = step_index
		var/applied = initiate(user, target, target_zone, tool, surgery, try_to_fail)
		if(!applied && !QDELETED(surgery) && surgery.status == step_index)
			surgery.status = original_status
		return TRUE
	if(repeatable && step_index < length(surgery.steps))
		var/datum/surgery_step/following = surgery.get_surgery_step(step_index + 1)
		if(following)
			var/handled = following.try_op(user, target, target_zone, tool, surgery, try_to_fail, step_index + 1)
			qdel(following)
			if(handled || QDELETED(surgery))
				return TRUE
	if(step_index == original_status && tool?.tool_behaviour != TOOL_CAUTERY)
		to_chat(user, span_warning("Для этого этапа нужен другой инструмент!"))
	return implement_type && (stop_implements || implement_type != /obj/item)

/datum/surgery_step/proc/initiate(mob/user, mob/living/target, target_zone, obj/item/tool, datum/surgery/surgery, try_to_fail = FALSE)
	if(QDELETED(surgery) || surgery.step_in_progress || surgery.target != target || surgery.location != target_zone)
		return FALSE
	surgery.step_in_progress = TRUE
	var/initial_status = surgery.status
	do
		. = perform_step(user, target, target_zone, tool, surgery, try_to_fail)
		if(!. || !repeatable || QDELETED(src) || QDELETED(surgery) || !surgery.can_work(user, tool, target_zone, initial_status) || !surgery.has_current_target())
			break
	while(should_repeat(user, target, tool, surgery))
	if(!QDELETED(surgery))
		surgery.step_in_progress = FALSE

// Автоповтор и возможность вручную вернуться к тому же этапу задаются независимо.
/datum/surgery_step/proc/should_repeat(mob/user, mob/living/carbon/target, obj/item/tool, datum/surgery/surgery)
	return FALSE

/datum/surgery_step/proc/can_resume(mob/user, mob/living/target, target_zone, obj/item/tool, datum/surgery/surgery, expected_status)
	if(QDELETED(src) || QDELETED(surgery) || surgery.target != target || !surgery.can_work(user, tool, target_zone, expected_status))
		return FALSE
	if(!surgery.validate_target(user, tool) || QDELETED(src) || QDELETED(surgery) || surgery.target != target || !surgery.can_work(user, tool, target_zone, expected_status))
		return FALSE
	if(!surgery.ignore_clothes && !get_location_accessible(target, target_zone, surgery.operated_bodypart))
		return FALSE
	if(tool && implement_type && (get_implement_type(tool) != implement_type || !tool_check(user, tool)))
		return FALSE
	return selection_valid(user, target, target_zone, tool, surgery) && !QDELETED(src) && !QDELETED(surgery) && surgery.can_work(user, tool, target_zone, expected_status) && surgery.has_current_target()

// Проверка выбранного содержимого не расходует ресурсы. Вызывается после меню и ожидания.
/datum/surgery_step/proc/selection_valid(mob/user, mob/living/target, target_zone, obj/item/tool, datum/surgery/surgery)
	return TRUE

// Только для материалов, которые тратятся и при игровом провале, но не при отмене.
/datum/surgery_step/proc/consume_attempt(mob/user, mob/living/target, obj/item/tool, datum/surgery/surgery)
	return TRUE

/datum/surgery_step/proc/next_status(datum/surgery/surgery)
	return surgery.status + 1

/datum/surgery_step/proc/perform_step(mob/user, mob/living/target, target_zone, obj/item/tool, datum/surgery/surgery, try_to_fail)
	SHOULD_CALL_PARENT(TRUE)
	var/speed_mod = 1
	var/advance = FALSE
	var/succeeded = FALSE
	var/expected_status = surgery.status
	if(preop(user, target, target_zone, tool, surgery) == -1)
		return FALSE
	if(!can_resume(user, target, target_zone, tool, surgery, expected_status))
		return FALSE

	play_preop_sound(user, target, target_zone, tool, surgery) // Here because most steps overwrite preop

	if(tool)
		speed_mod = tool.toolspeed //faster tools mean faster surgeries, but also less experience.
	if(user.mind)
		speed_mod = user.mind.action_skill_mod(/datum/skill/numerical/surgery, speed_mod, THRESHOLD_UNTRAINED, FALSE)
	// BLUEMOON ADD START - если операцию умышленно пытаются провалить, игроку стоит знать об этом
	if(try_to_fail)
		to_chat(user, span_warning("Вы действуете так, что незаметно провалите этот этап!"))
	// BLUEMOON ADD END
	if(HAS_TRAIT(user, TRAIT_PROTEAN_SURGERY))
		speed_mod /= PROTEAN_SERVO_SURGERY_FACTOR
	var/delay = time * speed_mod
	if(target == user && !HAS_TRAIT(target, TRAIT_ROBOTIC_ORGANISM)) // BLUEMOON EDIT - добавлена проверка на роботизированный организм
		if(HAS_TRAIT(target, TRAIT_PAINKILLER))
			display_results(user, self_message = "<span class='notice'>You begin performing a surgery on yourself with painkillers, you'll be able to do it faster than without it.</span>")
			delay = delay * 7
		else
			display_results(user, self_message = "<span class='warning'>You begin performing a surgery on yourself without any painkillers, you take your time due to the pain.</span>")
			delay = delay * 15
	if(HAS_TRAIT(target, TRAIT_BLUEMOON_COMPLEX_MAINTENANCE)) // Если оперируется синтет с квирком сложного обслуживания - необученному персоналу будет дольше
		if(!user?.mind || (!HAS_TRAIT(user.mind, TRAIT_QUALIFIED_ROBOTIC_MAINTER) && !user.mind.antag_datums)) // гост роли и обученный персонал могут оперировать таких синтов
			if(user?.mind && HAS_TRAIT(user.mind, TRAIT_GUIDED_ROBOTIC_MAINTER))
				delay = delay * 4
	var/datum/surgery_animation/motion
	if(user?.client && delay > 0 && !QDELETED(surgery) && surgery.target == target)
		motion = new(user, surgery, src, tool, delay * user.cached_multiplicative_actions_slowdown)
	var/finished = do_after(user, delay, target = target)
	QDEL_NULL(motion)
	if(!finished)
		if(!QDELETED(target) && target.stat == DEAD && !QDELETED(user) && user.client)
			user.client.give_award(/datum/award/achievement/misc/sandman, user)
		return FALSE
	if(!can_resume(user, target, target_zone, tool, surgery, expected_status))
		return FALSE
	var/prob_chance = get_chance(target, user, surgery = surgery, silent = FALSE)
	if(prob_chance <= 0 && !try_to_fail)
		to_chat(user, span_warning("Условия операции слишком ужасны, ничего не выйдет!"))
	// BLUEMOON ADD END

	if(QDELETED(src) || QDELETED(surgery) || !surgery.can_work(user, tool, target_zone, expected_status) || !surgery.has_current_target())
		return FALSE
	var/passed = (prob(prob_chance) || (iscyborg(user) && !silicons_obey_prob)) && chem_check(target) && !try_to_fail
	if(!consume_attempt(user, target, tool, surgery) || QDELETED(src) || QDELETED(surgery) || QDELETED(user) \
		|| surgery.target != target || surgery.status != expected_status || !surgery.has_current_target())
		return FALSE
	if(passed)
		// Отсечение и замена меняют собственную цель. Только последний шаг может завершить такой разрез.
		surgery.committing_step = changes_limb && !repeatable && expected_status == length(surgery.steps)
		var/applied = success(user, target, target_zone, tool, surgery)
		if(QDELETED(surgery))
			return FALSE
		surgery.committing_step = FALSE
		if(QDELETED(src) || QDELETED(target) || QDELETED(user) || surgery.target != target || surgery.status != expected_status)
			return FALSE
		if(applied)
			if(!isnull(incision_stage) && !QDELETED(surgery) && !QDELETED(target))
				surgery.update_incision(incision_stage)
			play_success_sound(user, target, target_zone, tool, surgery)
			var/multi = (delay/SKILL_GAIN_DELAY_DIVISOR)
			if(repeatable)
				multi *= 0.5 //Spammable surgeries award less experience.
			user.mind?.auto_gain_experience(/datum/skill/numerical/surgery, SKILL_GAIN_SURGERY_PER_STEP * multi)
			advance = TRUE
			succeeded = TRUE
			SEND_SIGNAL(target, COMSIG_MOB_SURGERY_STEP_SUCCESS, surgery, src, user, tool)
	else
		// BLUEMOON ADD START - небольшое количество урон за провал этапа для избежания лёгкого брутфорса низкого шанса операций
		if(!QDELETED(tool))
			var/obj/item/bodypart/affecting = surgery.operated_bodypart
			target.apply_damage(tool.force / 2, tool.damtype, affecting, wound_bonus = tool.wound_bonus, bare_wound_bonus = tool.bare_wound_bonus, sharpness = tool.sharpness)
		// BLUEMOON ADD END
		if(QDELETED(src) || QDELETED(surgery) || QDELETED(target) || QDELETED(user) || !surgery.has_current_target() || !selection_valid(user, target, target_zone, tool, surgery))
			return FALSE
		if(failure(user, target, target_zone, tool, surgery))
			play_failure_sound(user, target, target_zone, tool, surgery)
			advance = TRUE
	if(QDELETED(src) || QDELETED(surgery) || QDELETED(target) || surgery.target != target || !(surgery in target.surgeries) || surgery.status != expected_status)
		return FALSE
	if(advance && !repeatable)
		surgery.status = next_status(surgery)
		if(surgery.status > length(surgery.steps))
			surgery.complete(succeeded && !QDELETED(user) ? user : null)
	return succeeded

/datum/surgery_step/proc/preop(mob/user, mob/living/target, target_zone, obj/item/tool, datum/surgery/surgery)
	display_results(user, target, "<span class='notice'>You begin to perform surgery on [target]...</span>",
		"[user] begins to perform surgery on [target].",
		"[user] begins to perform surgery on [target].")

/datum/surgery_step/proc/play_preop_sound(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(!preop_sound)
		return
	playsound(get_turf(target), preop_sound, 75, TRUE, falloff_exponent = 12, falloff_distance = 1)

/datum/surgery_step/proc/success(mob/user, mob/living/target, target_zone, obj/item/tool, datum/surgery/surgery)
	display_results(user, target, "<span class='notice'>You succeed.</span>",
		"[user] succeeds!",
		"[user] finishes.")
	return TRUE

/datum/surgery_step/proc/play_success_sound(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(!success_sound)
		return
	playsound(get_turf(target), success_sound, 75, TRUE, falloff_exponent = 12, falloff_distance = 1)

/datum/surgery_step/proc/failure(mob/user, mob/living/target, target_zone, obj/item/tool, datum/surgery/surgery)
	target.balloon_alert(user, span_balloon_warning("[pick("Ошибка!", "Провал!", "Неудача!")]"))
	return FALSE

/datum/surgery_step/proc/play_failure_sound(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(!failure_sound)
		return
	playsound(get_turf(target), failure_sound, 75, TRUE, falloff_exponent = 12, falloff_distance = 1)

/datum/surgery_step/proc/tool_check(mob/user, obj/item/tool)
	return TRUE

/datum/surgery_step/proc/chem_check(mob/living/target)
	if(!LAZYLEN(chems_needed))
		return TRUE
	if(require_all_chems)
		. = TRUE
		for(var/R in chems_needed)
			if(!target.reagents.has_reagent(R))
				return FALSE
	else
		. = FALSE
		for(var/R in chems_needed)
			if(target.reagents.has_reagent(R))
				return TRUE
/datum/surgery_step/proc/get_chem_list()
	if(!LAZYLEN(chems_needed))
		return
	var/list/chems = list()
	for(var/R in chems_needed)
		var/datum/reagent/temp = GLOB.chemical_reagents_list[R]
		if(temp)
			var/chemname = temp.name
			chems += chemname
	return english_list(chems, and_text = require_all_chems ? " and " : " or ")

//Replaces visible_message during operations so only people looking over the surgeon can tell what they're doing, allowing for shenanigans.
/datum/surgery_step/proc/display_results(mob/user, mob/living/carbon/target, self_message, detailed_message, vague_message, target_detailed = FALSE)
	var/list/detailed_mobs = get_hearers_in_view(1, user) //Only the surgeon and people looking over his shoulder can see the operation clearly
	if(!target_detailed && user != target)
		detailed_mobs -= target //The patient can't see well what's going on, unless it's something like getting cut
	else //If the patient is the surgeon, they can see the results of the operation.
		target_detailed = TRUE
	user.visible_message(detailed_message, self_message, vision_distance = 1, ignored_mobs = target_detailed ? null : target)
	user.visible_message(vague_message, "", ignored_mobs = detailed_mobs)

/datum/surgery_step/proc/get_max_chance_implements()
	if(_max_chance_implements[type])
		return _max_chance_implements[type]

	var/list/result = list()
	if(accept_hand)
		result += "Рука"
	else
		for(var/k in get_max_chance_implement_keys())
			result += capitalize(ispath(k) ? initial(k:name) : k)

	_max_chance_implements[type] = result
	return result

/// Keys of the implements with the highest success chance (empty when a hand is required).
/datum/surgery_step/proc/get_max_chance_implement_keys()
	var/static/list/keys_cache = list()
	if(keys_cache[type])
		return keys_cache[type]

	var/list/result = list()
	if(!accept_hand)
		var/maxval = get_max_chance()
		for(var/k in implements)
			if(implements[k] == maxval)
				result += k

	keys_cache[type] = result
	return result

/datum/surgery_step/proc/get_max_chance_implements_preview()
	var/list/result = list()
	if(accept_hand)
		result += list(list("name" = "Рука", "icon" = null))
	else
		for(var/k in get_max_chance_implement_keys())
			result += list(get_implement_preview(k))
	return result

/// Builds a UI-friendly {name, icon} entry for one implement key.
/datum/surgery_step/proc/get_implement_preview(key)
	var/static/list/behaviour_previews = list(
		TOOL_SCALPEL = /obj/item/scalpel,
		TOOL_HEMOSTAT = /obj/item/hemostat,
		TOOL_RETRACTOR = /obj/item/retractor,
		TOOL_CAUTERY = /obj/item/cautery,
		TOOL_DRILL = /obj/item/surgicaldrill,
		TOOL_SAW = /obj/item/circular_saw,
		TOOL_SCREWDRIVER = /obj/item/screwdriver,
		TOOL_WIRECUTTER = /obj/item/wirecutters,
		TOOL_WRENCH = /obj/item/wrench,
		TOOL_CROWBAR = /obj/item/crowbar,
		TOOL_WELDER = /obj/item/weldingtool,
		TOOL_MULTITOOL = /obj/item/multitool,
		TOOL_BONESET = /obj/item/bonesetter,
		TOOL_BLOODFILTER = /obj/item/blood_filter,
	)
	var/atom/preview_type
	if(ispath(key, /atom))
		preview_type = key
	else
		preview_type = behaviour_previews[key]

	var/tool_name
	if(preview_type)
		tool_name = initial(preview_type.name)
	else if(ispath(key))
		tool_name = "[key]" // unknown path: show the path instead of crashing on capitalize()
	else
		tool_name = key
	return list(
		"name" = tool_name ? capitalize(tool_name) : null,
		"icon" = preview_type ? get_preview_icon(preview_type) : null
	)

/// Base64 sprite for a preview type. Only successful renders are cached, so a
/// transient icon2base64() failure is retried on the next UI update.
/datum/surgery_step/proc/get_preview_icon(atom/preview_type)
	var/static/list/icon_cache = list()
	if(icon_cache[preview_type])
		return icon_cache[preview_type]

	var/icon_file = initial(preview_type.icon)
	var/icon_state = initial(preview_type.icon_state)
	// Abstract base organs have no icon_state of their own (e.g. /obj/item/organ),
	// so fall back to the generic "innards" sprite already present in the file.
	if(icon_file && !icon_state && ispath(preview_type, /obj/item/organ) && icon_exists(icon_file, "innards"))
		icon_state = "innards"
	if(!icon_file || !icon_state || !icon_exists(icon_file, icon_state))
		return null

	var/encoded = icon2base64(icon(icon_file, icon_state, dir = SOUTH, frame = 1))
	if(!encoded)
		return null

	icon_cache[preview_type] = encoded
	return encoded

/datum/surgery_step/proc/get_max_chance()
	var/maxval = 0
	if(!accept_hand)
		for(var/k in implements)
			if(implements[k] > maxval)
				maxval = implements[k]
	else
		maxval = 100
	return maxval

/datum/surgery_step/proc/get_implement_type(obj/item/tool)
	for(var/key in implements)
		var/match = FALSE
		if(ispath(key) && istype(tool, key))
			match = TRUE
		else if(tool.tool_behaviour == key)
			match = TRUE
		if(match)
			return key

/datum/surgery_step/proc/get_chance(mob/living/target, mob/living/user, obj/item/tool, datum/surgery/surgery, silent = TRUE)
	var/prob_chance = get_max_chance()
	if(tool) // if we want check chance for any item (like for operating computer)
		var/tool_imlp_type = get_implement_type(tool)
		if(tool_imlp_type && (tool_imlp_type in implements) && tool_imlp_type != /obj/item) // if the item is not suitable for the operation, then there will be a warning in try_op, and we will show the maximum value for implements
			prob_chance = implements[tool_imlp_type]
	else if(implement_type)	// this means it isn't a require hand or any item step.
		prob_chance = implements[implement_type]
	prob_chance *= surgery.get_propability_multiplier(silent)

	// BLUEMOON ADD START - самооперирование - чертовски сложное дело
	if(HAS_TRAIT(target, TRAIT_BLUEMOON_COMPLEX_MAINTENANCE)) // только роботехники, РД и борги могут ремонтировать таких роботов
		if(HAS_TRAIT(target, TRAIT_ROBOTIC_ORGANISM))
			if(!user?.mind || (!HAS_TRAIT(user.mind, TRAIT_QUALIFIED_ROBOTIC_MAINTER) && !user.mind.antag_datums)) // гост роли и обученный персонал могут оперировать таких синтов
				if(!silent)
					to_chat(user, span_warning("Этот протез выглядит слишком сложно... Здесь необходим специалист!"))
				if(user?.mind && HAS_TRAIT(user.mind, TRAIT_GUIDED_ROBOTIC_MAINTER)) // при наличии роботик процессора
					prob_chance = min(prob_chance, 90)
				else
					prob_chance = 0
	if(target == user)
		if(HAS_TRAIT(target, CAN_BE_OPERATED_WITHOUT_PAIN)) // Роботам и некоторым другим расам даётся проще. Они не чувствуют боли
			if(!silent)
				display_results(target, self_message = "<span class='notice'>Вы пытаетесь [HAS_TRAIT(target, TRAIT_ROBOTIC_ORGANISM) ? "отремонтироваться" : "оперироваться"] самостоятельно. Это не так сложно, как было бы [HAS_TRAIT(target, TRAIT_ROBOTIC_ORGANISM) ? "органикам" : "другим видам"], но неудобно.</span>")
			prob_chance = min(prob_chance, 80)
		else if(HAS_TRAIT(target, TRAIT_BLUEMOON_FEAR_OF_SURGEONS))
			if(!silent)
				to_chat(target, span_danger("Я НЕ СПРАВЛЮСЬ! Я НЕ СМОГУ! Я НЕ СПРАВЛЮСЬ!"))
			prob_chance = 0
		else
			prob_chance = min(prob_chance, 20)

	return prob_chance
