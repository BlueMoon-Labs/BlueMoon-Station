GLOBAL_LIST_INIT(antag_training_kits, list(
	"melee" = list("name" = "Ближний бой", "zone" = "melee", "items" = list("baton", "cuffs", "vest", "helmet")),
	"range" = list("name" = "Стрельба", "zone" = "range", "items" = list("pistol", "magazine", "vest", "helmet")),
	"medicine" = list("name" = "Первая помощь", "zone" = "laboratory", "items" = list("health", "firstaid", "burn_kit")),
	"workshop" = list("name" = "Строительство", "zone" = "laboratory", "items" = list("tools", "steel", "glass", "cable")),
	"security" = list("name" = "Сотрудник СБ", "zone" = "pve", "items" = list("baton", "disabler", "flash", "cuffs", "vest", "helmet", "sunglasses")),
	"counter" = list("name" = "Против еретика", "zone" = "melee", "items" = list("nullrod", "holywater", "earmuffs", "flashbang", "cuffs")),
	"engineer" = list("name" = "Инженер", "zone" = "engineering", "items" = list("insulated_gloves", "tools", "cable", "apc_frame", "apc_board", "cell", "plasma"), "hint" = "Наденьте изолированные перчатки: без них провода и щитки бьют током. Плазма - топливо для генератора P.A.C.M.A.N."),
	"atmos" = list("name" = "Атмосферный техник", "zone" = "atmos", "items" = list("mask", "oxygen", "analyzer", "extinguisher", "tools"), "hint" = "Наденьте противогаз и откройте подачу из баллона. Перед тем как открыть дверь, проверьте воздух за ней анализатором."),
	"eva" = list("name" = "Выход в космос", "zone" = "eva", "items" = list("suit", "space_helmet", "jetpack", "magboots", "gps"), "hint" = "Наденьте скафандр, шлем и магнитные ботинки, джетпак - на спину, и откройте подачу воздуха из него. GPS выдан выключенным: включите его в меню."),
	"robotics" = list("name" = "Робототехник", "zone" = "robotics", "items" = list("mmi", "surgery", "cell", "tools"), "hint" = "Создайте учебную цель, извлеките её мозг на операционном столе и вставьте в MMI, а MMI - в учебную раму киборга.")
))

/datum/antag_training_session
	var/preparing = FALSE
	var/practice_id
	var/datum/weakref/practice_target
	var/datum/antag_training_measurement/measurement
	var/practice_complete = FALSE
	var/practice_hint
	var/last_feedback
	var/last_kit
	var/list/recipe_cache
	var/recipe_cache_size = -1
	var/last_duel_result
	var/next_duel_at = 0
	var/datum/heretic_dance_lesson/dance_lesson
	var/datum/heretic_spirit_lesson/spirit_lesson
	var/datum/heretic_lead_lesson/lead_lesson
	var/datum/heretic_sand_lesson/sand_lesson

/datum/antag_training_session/proc/practice_message(message)
	last_feedback = message
	to_chat(current_body, span_notice(message))

/datum/antag_training_session/proc/issue_kit(kit_id)
	var/list/kit = istext(kit_id) ? GLOB.antag_training_kits[kit_id] : null
	if(!kit || !can_control(current_body) || preparing || arena.resetting || world.time < next_supply_at)
		return FALSE
	var/datum/antag_training_sector/sector = arena.sectors[kit["zone"]]
	if(!sector && !arena.zones[kit["zone"]])
		return FALSE
	var/refusal = sector?.entry_refusal(src)
	if(refusal)
		practice_message(refusal)
		return FALSE
	arena.prune_supplies()
	var/list/items = kit["items"]
	if(arena.supply_count + length(items) > arena.limit_for(ANTAG_TRAINING_SUPPLY_LIMIT, src))
		practice_message("Для комплекта не хватает места в общем лимите. Уберите свои ненужные предметы.")
		return FALSE
	preparing = TRUE
	next_supply_at = world.time + ANTAG_TRAINING_PRACTICE_DELAY
	if(sector)
		INVOKE_ASYNC(src, PROC_REF(deliver_kit), kit_id, sector)
		return TRUE
	current_body.forceMove(arena.zones[kit["zone"]]["spawn"])
	return deliver_kit(kit_id)

/datum/antag_training_session/proc/deliver_kit(kit_id, datum/antag_training_sector/sector)
	var/list/kit = GLOB.antag_training_kits[kit_id]
	if(sector && !enter_sector(sector))
		preparing = FALSE
		// Готовый сектор при отказе значит, что за загрузку сменилось тело: новому вещи не нужны.
		if(!QDELETED(src) && !finished && !arena.finished && sector.state != ANTAG_TRAINING_SECTOR_READY)
			practice_message("Сектор «[sector.name]» не удалось загрузить. Попробуйте ещё раз или сбросьте полигон.")
		return FALSE
	var/list/items = kit["items"]
	var/issued = 0
	for(var/item_id in items)
		arena.yield_work()
		if(QDELETED(src) || !can_control(current_body) || arena.resetting)
			break
		var/list/entry = GLOB.antag_training_equipment[item_id]
		if(arena.issue_item(entry["type"], get_turf(current_body), entry["amount"] || 1, src))
			issued++
	preparing = FALSE
	if(!QDELETED(src) && !finished)
		last_kit = kit_id
		practice_message("Комплект «[kit["name"]]»: выдано [issued] из [length(items)]. Вещи лежат рядом с вами. [kit["hint"] || "Наденьте броню и возьмите инструмент в руку."]")
	return issued == length(items)

/datum/antag_training_session/proc/training_recipes()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(current_body)
	if(!heretic)
		return list()
	if(recipe_cache && recipe_cache_size == length(heretic.researched_knowledge))
		return recipe_cache
	recipe_cache = list()
	recipe_cache_size = length(heretic.researched_knowledge)
	for(var/knowledge_type in heretic.researched_knowledge)
		var/datum/eldritch_knowledge/knowledge = heretic.researched_knowledge[knowledge_type]
		if(!length(knowledge.required_atoms) && !length(knowledge.result_atoms))
			continue
		var/list/ingredients = list()
		var/list/counts = list()
		for(var/atom/ingredient_type as anything in knowledge.required_atoms)
			counts[ingredient_type] += knowledge.required_atoms[ingredient_type] || 1
		for(var/atom/ingredient_type as anything in counts)
			ingredients += "[heretic_ritual_ingredient_name(ingredient_type)] ×[counts[ingredient_type]]"
		recipe_cache += list(list("id" = REF(knowledge), "name" = knowledge.name, "ingredients" = jointext(ingredients, ", "), "hint" = knowledge.ritual_hint, "components" = !!length(knowledge.required_atoms), "result" = !!length(knowledge.result_atoms)))
	return recipe_cache

/datum/antag_training_session/proc/issue_recipe(datum/eldritch_knowledge/recipe, components = FALSE)
	var/mob/living/user = current_body
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!can_control(user) || !heretic || QDELETED(recipe) || heretic.get_knowledge(recipe.type) != recipe || preparing || arena.resetting || world.time < next_supply_at)
		return FALSE
	var/list/items = components ? recipe.required_atoms : recipe.result_atoms
	var/item_count = 0
	var/body_count = 0
	for(var/item_type in items)
		var/count = items[item_type] || 1
		if(ispath(item_type, /mob/living/carbon/human) && components)
			body_count += count
		else if(ispath(item_type, /obj/item) || ispath(item_type, /obj/structure) || ispath(item_type, /obj/effect/decal/cleanable))
			item_count += ispath(item_type, /obj/item/stack) ? 1 : count
		else
			practice_message("Для этого рецепта используйте обычный обряд: его результат или условие нельзя выдать как предмет.")
			return FALSE
	if(!item_count && !body_count)
		return FALSE
	arena.prune_supplies()
	arena.prune_targets()
	if(item_count + body_count > ANTAG_TRAINING_BATCH_LIMIT || arena.supply_count + item_count > arena.limit_for(ANTAG_TRAINING_SUPPLY_LIMIT, src) || length(arena.targets) + body_count > arena.limit_for(ANTAG_TRAINING_TARGET_LIMIT, src))
		practice_message("Не хватает места в общих лимитах предметов или целей. Освободите место перед выдачей рецепта.")
		return FALSE
	if(body_count && world.time < arena.next_spawn_at)
		return FALSE
	if(!components && !recipe.training_result_available(user))
		practice_message("Предмет этого рецепта уже существует или достигнут его личный предел. Верните либо удалите прежний предмет.")
		return FALSE
	preparing = TRUE
	next_supply_at = world.time + ANTAG_TRAINING_PRACTICE_DELAY
	if(body_count)
		arena.next_spawn_at = next_supply_at
	var/body_zone = arena.match_zone(user)
	var/bodies_nearby = !(body_zone in list("hub", "corridor"))
	var/issued = 0
	for(var/item_type in items)
		var/count = items[item_type] || 1
		var/is_stack = ispath(item_type, /obj/item/stack)
		for(var/index in 1 to (is_stack ? 1 : count))
			arena.yield_work()
			if(QDELETED(src) || !can_control(user) || arena.resetting || QDELETED(recipe) || heretic.get_knowledge(recipe.type) != recipe)
				preparing = FALSE
				return FALSE
			if(ispath(item_type, /mob/living/carbon/human))
				if(arena.spawn_creature("corpse", bodies_nearby ? body_zone : "laboratory", FALSE, src, bodies_nearby ? get_turf(user) : null))
					issued++
				continue
			if(!components && !recipe.training_result_available(user))
				continue
			var/result_type = item_type
			if(!components && istype(recipe, /datum/eldritch_knowledge/codex_cicatrix))
				var/datum/heretic_path/path = GLOB.heretic_paths[heretic.selected_path]
				result_type = path?.book_type || item_type
			var/obj/item = arena.issue_item(result_type, get_turf(user), is_stack ? count : 1, src)
			if(!item)
				continue
			if(!components)
				recipe.configure_training_result(item, user)
			issued++
	preparing = FALSE
	practice_message("«[recipe.name]»: выдано [issued] из [item_count + body_count]. Предметы рядом с вами[body_count ? "; тела — [bodies_nearby ? "рядом с вами" : "в лаборатории"]" : ""].")
	return issued == item_count + body_count

/datum/eldritch_knowledge/proc/training_result_available(mob/living/user)
	if(blade_limit_reason(user))
		return FALSE
	for(var/result_type in result_atoms)
		if(ispath(result_type, /obj/item/heretic_path_relic) && !new_path_relic_available())
			return FALSE
	return TRUE

/datum/eldritch_knowledge/proc/configure_training_result(obj/result, mob/living/user)
	if(istype(result, /obj/item/clothing/suit/hooded/cultrobes/eldritch))
		var/obj/item/clothing/suit/hooded/cultrobes/eldritch/robes = result
		robes.attune_robes(user)
	if(istype(result, /obj/item/living_heart))
		var/obj/item/living_heart/heart = result
		heart.bind(user.mind)
	if(istype(result, /obj/item/heretic_path_relic))
		var/obj/item/heretic_path_relic/relic = result
		relic.creator = WEAKREF(user.mind)
		relic.knowledge_ref = WEAKREF(src)
		new_path_relic_ref = WEAKREF(relic)
	if(istype(result, /obj/item/melee/sickly_blade))
		track_blade(result, user)

/datum/antag_training_session/proc/prepare_path(path_id, stage)
	var/datum/heretic_path/path = istext(path_id) ? GLOB.heretic_paths[path_id] : null
	var/mob/living/user = current_body
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!path || !heretic || !can_control(current_body) || current_body.incapacitated() || preparing || arena.resetting || world.time < next_supply_at)
		return FALSE
	if(heretic.selected_path && heretic.selected_path != path_id)
		practice_message("Для другого пути сначала начните новым персонажем в разделе «Моя роль».")
		return FALSE
	if(!isnum(stage) || !(stage in list(1, 4, 9)))
		return FALSE
	preparing = TRUE
	next_supply_at = world.time + ANTAG_TRAINING_PRACTICE_DELAY
	heretic.knowledge_points = max(heretic.knowledge_points, ANTAG_TRAINING_POINTS)
	for(var/index in 1 to min(stage, length(path.knowledge) - 1))
		arena.yield_work()
		if(QDELETED(src) || !can_control(user) || arena.resetting || QDELETED(heretic) || IS_HERETIC(user) != heretic)
			break
		var/datum/eldritch_knowledge/knowledge_type = path.knowledge[index]
		heretic.total_sacrifices = max(heretic.total_sacrifices, initial(knowledge_type.sacs_needed))
		if(heretic.get_knowledge(knowledge_type))
			heretic.sync_path_stage()
		else if(!heretic.research_knowledge(knowledge_type, current_body))
			break
	preparing = FALSE
	if(!QDELETED(src) && !finished)
		practice_message("Путь «[path.name]»: изучена ступень [heretic.path_stage]. Ниже выберите рецепт оружия и нажмите «Готовый предмет» либо подготовьте компоненты для обряда.")
	return TRUE

/datum/antag_training_session/proc/stop_practice()
	QDEL_NULL(measurement)
	QDEL_NULL(path_lesson)
	QDEL_NULL(dance_lesson)
	QDEL_NULL(spirit_lesson)
	QDEL_NULL(lead_lesson)
	QDEL_NULL(sand_lesson)
	practice_id = null
	practice_target = null
	practice_complete = FALSE
	practice_hint = null

/datum/antag_training_session/proc/start_practice(id)
	if(!istext(id))
		return FALSE
	if(!((id in list("combat", "hunt", "medicine", "dance", "spirit", "lead", "sand")) || GLOB.heretic_path_lessons[id]) || !can_control(current_body) || preparing || arena.resetting || world.time < arena.next_spawn_at)
		return FALSE
	if(id == "hunt" && !IS_HERETIC(current_body))
		practice_message("Для подношения выберите программу еретика в разделе «Моя роль».")
		return FALSE
	var/datum/heretic_path_lesson/path_lesson_type = GLOB.heretic_path_lessons[id]
	if(path_lesson_type && !path_lesson_knowledge(id))
		practice_message("[initial(path_lesson_type.title)] доступен только на своём пути: выберите этот путь в разделе «Моя роль» и изучите первую ступень.")
		return FALSE
	if(id == "dance" && !dance_knowledge())
		practice_message("Урок Пляски доступен на пути Пляски: выберите его в разделе «Моя роль» и изучите первую ступень.")
		return FALSE
	if(id == "spirit" && !spirit_knowledge())
		practice_message("Урок Духа доступен на пути Духа: выберите его в разделе «Моя роль» и изучите первую ступень.")
		return FALSE
	if(id == "lead" && !lead_knowledge())
		practice_message("Урок Свинца доступен на пути Свинца: выберите его в разделе «Моя роль» и изучите первую ступень.")
		return FALSE
	if(id == "sand" && !sand_knowledge())
		practice_message("Урок Песка доступен на пути Песка: выберите его в разделе «Моя роль» и изучите первую ступень.")
		return FALSE
	var/mob/living/previous = practice_target?.resolve()
	if(previous && (!can_manage_target(previous) || previous.client))
		practice_message("Прежняя цель занята другим участником. Завершите упражнение и выберите новую цель.")
		return FALSE
	arena.prune_targets()
	if(length(arena.targets) >= arena.limit_for(ANTAG_TRAINING_TARGET_LIMIT, src) && !previous)
		practice_message("Достигнут общий предел целей. Удалите свою ненужную цель.")
		return FALSE
	arena.next_spawn_at = world.time + ANTAG_TRAINING_PRACTICE_DELAY
	preparing = TRUE
	stop_practice()
	stop_exercise()
	if(previous)
		QDEL_NULL(previous.mind)
		qdel(previous)
	var/zone_id = ((id in list("combat", "dance", "spirit", "lead", "sand")) || path_lesson_type) ? "range" : "laboratory"
	var/mob/living/carbon/human/target = arena.spawn_creature("human", zone_id, FALSE, src)
	if(!target)
		preparing = FALSE
		return FALSE
	current_body.forceMove(arena.zones[zone_id]["spawn"])
	practice_id = id
	practice_target = WEAKREF(target)
	if(id == "hunt")
		program.target_created(src, target)
	else if(id == "medicine")
		injure_target(target, "brute")
		injure_target(target, "burn")
	measurement = new(target)
	if(path_lesson_type)
		path_lesson = new path_lesson_type(src, path_lesson_knowledge(id), current_body, target)
	if(id == "dance")
		dance_lesson = new(src, dance_knowledge(), current_body, target)
	if(id == "spirit")
		spirit_lesson = new(src, spirit_knowledge(), current_body, target)
	if(id == "lead")
		lead_lesson = new(src, lead_knowledge(), current_body, target)
	if(id == "sand")
		sand_lesson = new(src, sand_knowledge(), current_body, target)
	preparing = FALSE
	update_practice()
	practice_message("Цель «[target.name]» подготовлена. [practice_hint]")
	return TRUE

/datum/antag_training_session/proc/update_practice()
	if(!practice_id || practice_complete)
		return
	var/mob/living/carbon/human/target = practice_target?.resolve()
	if(!target || target.client || !can_manage_target(target) || !arena.owns_area(get_area(heretic_pocket_anchor(get_turf(target)))))
		measurement?.stop()
		practice_hint = "Цель удалена или занята участником. Завершите упражнение, затем подготовьте новую цель."
		return
	if(practice_id == "combat")
		practice_complete = target.health <= HEALTH_THRESHOLD_CRIT
		practice_hint = practice_complete ? "Цель доведена до крита. Посмотрите результат и повторите попытку." : "Возьмите оружие, выйдите на линию стрельбы и доведите цель до крита. Здоровье и лечение учитываются отдельно."
		var/datum/antagonist/heretic/heretic = IS_HERETIC(current_body)
		var/datum/heretic_path/path = GLOB.heretic_paths[heretic?.selected_path]
		if(!practice_complete && path?.combat_practice)
			practice_hint = "[path.name]: [path.combat_practice] Результат упражнения — довести цель до крита; счётчик измеряет весь урон, а не выполнение приёмов."
	else if(GLOB.heretic_path_lessons[practice_id])
		practice_complete = path_lesson?.finished()
		practice_hint = path_lesson?.hint || "Урок прерван: начните его заново."
	else if(practice_id == "dance")
		practice_complete = dance_lesson?.finished()
		practice_hint = dance_lesson?.hint || "Урок прерван: начните его заново."
	else if(practice_id == "spirit")
		practice_complete = spirit_lesson?.finished()
		practice_hint = spirit_lesson?.hint || "Урок прерван: начните его заново."
	else if(practice_id == "lead")
		practice_complete = lead_lesson?.finished()
		practice_hint = lead_lesson?.hint || "Урок прерван: начните его заново."
	else if(practice_id == "sand")
		practice_complete = sand_lesson?.finished()
		practice_hint = sand_lesson?.hint || "Урок прерван: начните его заново."
	else if(practice_id == "medicine")
		practice_complete = target.stat != DEAD && target.health >= target.maxHealth - 1
		practice_hint = practice_complete ? "Здоровье пациента восстановлено." : "Осмотрите пациента анализатором и вылечите обычными средствами. Комплект первой помощи доступен выше."
	else
		var/datum/antagonist/heretic/heretic = IS_HERETIC(current_body)
		if(!heretic)
			return
		practice_complete = (target.mind in heretic.sacrificed_minds)
		if(practice_complete)
			practice_hint = "Учебное подношение принято. Повтор создаст новую душу."
		else if(heretic.hunt_target != target.mind)
			practice_hint = "Назначение изменилось. В разделе «Цели» назначьте эту учебную цель для охоты."
		else if(!heretic.hunt_target_ready(target))
			practice_hint = "Цель назначена. Призовите своё живое сердце. Свяжите, оглушите или сбейте цель с ног: сами или кнопками у мишени в разделе «Цели»; крит тоже подходит."
		else
			practice_hint = "Цель обездвижена. Коснитесь её живым сердцем: если у пути есть дверь, сердце предложит увести цель в изнанку, иначе обряд пройдёт на месте. Можно и положить сердце рядом с ней на руне."
	if(practice_complete)
		measurement?.stop()
		practice_message(practice_hint)

/datum/antag_training_session/proc/dance_knowledge()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(current_body)
	if(heretic?.selected_path != PATH_DANCE)
		return null
	return heretic.get_knowledge(/datum/eldritch_knowledge/base_dance)

/datum/antag_training_session/proc/spirit_knowledge()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(current_body)
	if(heretic?.selected_path != PATH_SPIRIT)
		return null
	return heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)

/datum/antag_training_session/proc/lead_knowledge()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(current_body)
	if(heretic?.selected_path != PATH_LEAD)
		return null
	return heretic.get_knowledge(/datum/eldritch_knowledge/base_lead)

/datum/antag_training_session/proc/sand_knowledge()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(current_body)
	if(heretic?.selected_path != PATH_SAND)
		return null
	return heretic.get_knowledge(/datum/eldritch_knowledge/base_sand)

/datum/antag_training_measurement
	var/datum/weakref/target_ref
	var/previous_health
	var/damage = 0
	var/healing = 0
	var/last_damage = 0
	var/started_at
	var/critical_after
	var/stopped = FALSE

/datum/heretic_path
	var/combat_practice

/datum/heretic_path/ash
	combat_practice = "После изучения Власти Пепла подожгите цель Хваткой и следите за угольками. Угасание оставляет огненный след: отступите через него, затем вернитесь с клинком. На станции готовую цель на своём огне сердце уводит в изнанку, вода и пена гасят огонь; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени."

/datum/heretic_path/rust
	combat_practice = "Хваткой проржавите пол, затем создайте очаг Укоренением и ведите бой клинком на подготовленной территории. Индикатор лечения различает обычный пол, ржавчину и очаг. Ржавой формацией поднимите стену из ржавого пола или клетки рядом с ним - годные клетки обведены рыжим - и пройдите сквозь неё. Сбейте мишень на ржавчине очага и оплетите Ржавыми корнями: они держат до 10 секунд, напарник срывает их ломом, сваркой или нулевым жезлом. На станции готовую цель на ржавчине своего очага сердце уводит в изнанку, оплетённую корнями - из любой клетки очага; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени."

/datum/heretic_path/flesh
	combat_practice = "Изучив Хватку Плоти, извлеките орган из учебного трупа и примените к нему Хватку на разоружении: за 2 биомассы появится ползун. Живым швом укажите врага. Касание ползуна на разоружении велит ему ждать, на помощи - идти за вами; шов по ползуну лечит, возвращает его к вам и обновляет срок до 90 секунд за 1 биомассу. Касание безумия валит мишень на 3 секунды, а ползун в 3 клетках вцепляется в неё и держит до 10 секунд. На станции готовую цель рядом с вашим гулем, мертвецом или ползуном сжатое сердце уводит в изнанку из 7 клеток; если слугу оглушат, скуют или цель оттащат от него, увод сорвётся. Сбросить кожу, указав на себя, за 1 биомассу уводит вас в самого дальнего слугу в 7 клетках, а он встаёт на ваше место. На полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени."

/datum/heretic_path/void
	combat_practice = "Накройте цель Зимним пределом и атакуйте клинком. После изучения Хватки Пустоты обновляйте ею скованность: замедление спадает через четыре секунды без воздействия. Скованную или сбитую цель рядом вморозьте Ледяной темницей. На станции цель из своего шара или готовую цель в своём Зимнем пределе сердце уводит в изнанку; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени."

/datum/heretic_path/blade
	combat_practice = "Пополните Темп ударами своего клинка. Зайдите мишени за спину и коснитесь её Хваткой: удар со спины ещё и парализует. Изучив Выпад, отойдите и сблизьтесь им снова. Парирование проверяйте с нападающим соперником, оставив вторую руку пустой; неподвижная мишень не атакует, а выстрелы Выжидание гасит с любой стороны и только спереди уводит вбок. Изучив Клинок у горла, сбейте мишень Выпадом и, пока она лежит, приставьте клинок: через полсекунды она замрёт до 12 секунд и пойдёт за вами шагом. «Помощь» заложника не освобождает: напарник растолкает его за 2 секунды. Бросьте клинок и нажмите Выжидание с пустой рукой: клинок вернётся с пола. Последний выпад пробуйте по двум мишеням в линию, а напарник пусть попробует сойти с линии за время замаха. На станции цель охоты у горла сердце уводит разрезом в изнанку, а принятый вызов уводит обоих на арену в изнанке; на полигоне изнанка открывается внутри арены: цель охоты назначьте кнопкой «Цель охоты» у мишени, а Вызов бросьте напарнику."

/datum/heretic_path/moon
	combat_practice = "Создайте отражения, указав сам пол, затем ударьте цель лунным клинком, чтобы направить копии в погоню. Изучив Сомнамбулу, коснитесь мишени Хваткой и за 6 секунд наведите Сомнамбулу: мишень уснёт на ходу и пойдёт к вам, проходя сквозь людей. Хваткой в намерении «Помощь» поставьте на пол двойника на посту и включите «Голос двойника». Изучив Сумеречный покров, отойдите от двойника и примените Возвращение в отражение. После изучения Зеркального обмена укажите свою копию или пустой пол и смените позицию. Изучив Лунное безумие, поставьте рядом вторую мишень, помутните первую Хваткой и наведите безумие: она пойдёт с кулаками на ближайшую в 4 клетках, а без соседей через 3 секунды придёт в себя. На полигоне Луна берёт любую мишень, а на станции безумие, Сомнамбула и огонёк забирают волю у любого, чей игрок в теле. На станции цель охоты, уснувшую у вашей ждущей копии или двойника, значок «Увести в отражение» уводит в изнанку с любого места уровня; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени. «Помощь» захват не стряхивает: напарник растолкает мишень за 2 секунды."

/datum/heretic_path/cosmic
	combat_practice = "Нажмите «Зажечь звезду» и укажите пол в 3-4 клетках от себя рядом с целью: загорятся две звезды и нить между ними. Перетащите мишень через нить и сравните урон с обычным ударом. Изучив Притяжение, коснитесь мишени Хваткой и отойдите на 3-4 клетки: через 4 секунды привязь швырнёт её к вашим ногам. Хваткой в намерении «Помощь» по полу зажгите путеводную звезду, отойдите и, изучив Звёздную дорогу, щёлкните ею по себе: через 2 секунды на месте вы у путеводной звезды. Изучив Орбиту, наведите её на мишень, сбитую с ног или задетую нитью, в 2 клетках от своей звезды: 10 секунд мишень кружит у звезды. На станции цель охоты на Орбите или готовую у своей путеводной звезды сердце уводит в изнанку; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени. «Помощь» захват не стряхивает: напарник растолкает мишень за 2 секунды."

/datum/heretic_path/lock
	combat_practice = "Запечатайте свободную клетку рядом с целью и пройдите сквозь свою печать. Изучив Открывающий удар, выберите печать и не двигайтесь секунду: она взорвётся рядом с целью, а снятие печати рукой в «Помощи» возвращает ключ. Хваткой в «Помощи» пометьте два шлюза в лаборатории полигона; изучив Ключницу, возьмите ритуальный ключ, встаньте вплотную к одному порогу и нажмите на него ключом в намерении вреда: через секунду вы в проёме другого. Пусть напарник крепко схватит вас у порога: ключ выпадет из рук, но кнопка «Шагнуть в порог» за секунду на месте всё равно уведёт вас к другому порогу вместе с ключом. Изучив Замок на руках, наведите его на сбитую с ног мишень в 3 клетках: через полсекунды она 3 секунды в призрачных наручниках и роняет всё из рук. Изучив Петли лабиринта, встаньте вплотную к своей печати и нажмите на неё пустой рукой в «Обезоружить»: печать повернётся на клетку дальше и оттолкнёт мишень. Назначенная цель охоты на станции проводит 12 секунд в призрачных наручниках, и у своего порога или у шкафа, открытого Ладонью, сердце уводит её в изнанку; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени. «Помощь» замок не стряхивает: напарник растолкает мишень за 2 секунды."

/datum/heretic_path/tide
	combat_practice = "Примените Сброс давления в двух клетках от мишени: волна притянет её вплотную, а колокол переключит Сброс на отталкивание в стену; ударами гарпунного клинка пополняйте давление между волнами. Изучив Захлебнуться, наведите его на мишень в луже после волны или в своей воде: прорыв открывается Хваткой по раковине в лаборатории полигона, а повторная Хватка по нему продлевает срок; взрыв метки оставляет под мишенью клетку вашей воды, полоса Течения - тоже ваша вода. Вода смыкается секунду: сошедшая с клетки мишень не захлёбывается, а в вашей воде захлёбывающаяся мишень ложится на дно, и Течение уносит её к концу полосы. Уйти в слив доступен сразу: откройте Хваткой два прорыва и уйдите от одного к другому; из слабого захвата напарника уйти можно, из крепкого нет. Изучив Тысячу саженей, постойте 2 секунды в своей воде: на глубине раны затягиваются. На станции захлёбывающуюся цель охоты сердце уводит в изнанку, и там захлёб продолжается; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени. «Помощь» захват не стряхивает: напарник растолкает мишень за 2 секунды. Пошагово главные приёмы ведёт кнопка «Урок Пучины» среди упражнений полигона."

/datum/heretic_path/glass
	combat_practice = "Попадите Преломлённым лучом без подготовки. Изучив призмы, поставьте одну сбоку от цели и повторите выстрел в цель: связанная призма тоже наведётся на выбранную клетку. Выстрел в саму призму использует её стрелку. Хваткой по окну в лаборатории полигона настройте его, а изучив «Сквозь стекло», шагните сквозь это окно. Витраж запирает мишень, сбитую с ног, обессиленную, ослеплённую вашим светом или с вашими трещинами. На станции запертую у вашего стекла цель охоты сердце уводит в изнанку, одну или с вашими трещинами у стекла можно утянуть рукой по другому своему стеклу, пока её никто не держит; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени. «Помощь» захват не стряхивает: напарник растолкает мишень за 2 секунды. Пошагово главные приёмы ведёт кнопка «Урок Стекла» среди упражнений полигона."

/datum/heretic_path/blood
	combat_practice = "Свяжите цель, нанесите несколько ударов клыком для накопления долга и выберите должника значком долга «Связать / взыскать»: его подпись показывает, что сделает нажатие при текущем намерении. Не разрывайте видимость во время предупреждения; на разоружении взыскивается только часть долга, а в намерении «Захват» 8 долга уходят на путы: 3 секунды мишень не отойдёт от вас. Изучив Метку Крови, создайте вторую мишень и коснитесь её Хваткой, пока первая связана: метка - вторая связь на 15 секунд, взыщите её до того, как погаснет. Кровь мишени на полу прочитайте Хваткой в намерении «Помощь»: появится след к мишени, а пятно станет меткой. Изучив Кровопускание, накопите на мишени долг не меньше 16 (связь и удар клыком), наведите его и не теряйте её из виду секунду предупреждения и ещё 6 секунд: эти 6 секунд мишень немая, а в конце упадёт в обморок. На станции со второй секунды Кровопускания сердце уводит цель охоты в изнанку, если вы в трёх клетках; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени. «Помощь» захват не стряхивает: напарник растолкает мишень за 2 секунды. Скользкая кровь на 5 секунд вырывает вас из захвата и оставляет скользкий след. Пошагово главные приёмы ведёт кнопка «Урок Крови» среди упражнений полигона."

/datum/heretic_path/echo
	combat_practice = "Подойдите к цели на две клетки и примените Последний удар. Сравните мгновенный урон с отложенным повтором по кресту; затем повторите попытку так, чтобы цель была за стеной. Хваткой по интеркому в лаборатории полигона поставьте прослушку, а «Прислушаться» покажет мишень рядом с ним. Изучив Колыбельную, наведите её на мишень с Остаточным звоном и держитесь не дальше пяти клеток: 3 секунды она идёт на 40% медленнее, потом уснёт. Унесённая дальше пяти клеток мишень не уснёт, даже на руках или в шкафу. На станции уснувшую цель охоты сердце уводит в изнанку; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени. «Помощь» захват не стряхивает: напарник растолкает мишень за 2 секунды. Изучив «Уйти в эфир», поставьте прослушку на два интеркома лаборатории и встаньте вплотную к одному: через 1,5 секунды вы выйдете из другого, а его динамик захрипит. Вдали от интеркомов та же способность даёт Тишину на 4 секунды; атака, заклинание или урон её рвут. Тишина стряхивает слабую хватку напарника, а из крепкой вырывает за 2 резонанса. Изучив Чужой голос, назовите учебную цель охоты по имени через прослушку: услышав его, она зазвенит, и Колыбельную можно петь без Хватки. Пошагово главные приёмы ведёт кнопка «Урок Эха» среди упражнений полигона."

/datum/heretic_path/sand
	combat_practice = "Встаньте рядом с целью по прямой и примените Осыпь: удар насылает Засуху. Сравните мгновенный удар с взрывом часов на клетке мишени; в повторной попытке оттащите её с отмеченной клетки до взрыва. Хваткой в намерении «Помощь» по полу поставьте засечку, отойдите и сожмите реликвию: Откат вернёт вас к засечке. Стазис останавливает время мишени под Засухой от Осыпи или Сухой ладони, а также увязшей в вашем Зыбуне; стоящая мишень может шагнуть из смыкающегося песка, сбитая ударом часов - нет. На станции застывшую цель охоты сердце уводит в изнанку, а с Течением часа обряд там вдвое быстрее, если вход у вашей засечки; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени. «Помощь» захват не стряхивает: напарник растолкает мишень за 2 секунды. Пошагово цикл Осыпь - Стазис и Откат ведёт кнопка «Урок Песка» среди упражнений полигона."

/datum/heretic_path/wax
	combat_practice = "Повернитесь к цели на расстоянии до трёх клеток и примените Снять печать. Проверьте направление веера, затем подходите с клинком, пока цель замедлена. Изучив Метку Воска, коснитесь мишени Хваткой и ударьте её клинком: взрыв метки бесплатно поставит рядом с вами её двойника, бейте его клинком. Куклу лепят Хваткой в намерении «Помощь» по вещи с отпечатками живого человека с разумом или по его ID-карте и КПК: в дуэли возьмите вещь, которую держал напарник; если вещь трогали несколько людей, цель охоты лепится первой, а остальных выберите в круговом меню. Изучив «Сон по кукле», уберите куклу в сумку и нажмите «Растопить куклу» - кукла сама ляжет в свободную руку; 5 секунд держите куклу в руке и не отпускайте напарника дальше 9 клеток, а он пусть попробует выпить воды. На станции спящую цель охоты кукла в руке за 1,5 секунды утягивает в изнанку; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени. «Помощь» захват не стряхивает: напарник растолкает мишень за 2 секунды. Изучив «Протечь», растекитесь у шлюза в лаборатории полигона и проползите под ним. Пошагово главные приёмы ведёт кнопка «Урок Воска» среди упражнений полигона."

/datum/heretic_path/dance
	combat_practice = "Следите за барабаном справа: первая доля такта сильная. Бейте мишень клинком в долю и смотрите, как растёт Такт; удар в сильную долю даёт акцент Вальса. Пройдите рядом с мишенью вперёд, вправо, назад и влево, по стороне на долю, клавишу можно не отпускать, - Вальс поведёт её за вами. Хваткой в намерении «Помощь» по мишени-человеку заразите её мелодией, затем изучите Приглашение и позовите её из 5-7 клеток. На станции дошедшего партнёра - цель охоты - живое сердце уводит в изнанку; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени. «Помощь» захват не стряхивает: напарник растолкает мишень за 2 секунды. Нажмите на барабан и смените стиль в сильную долю, чтобы проверить связку. Пошагово всё это ведёт кнопка «Урок Пляски» среди упражнений полигона."

/datum/heretic_path/spirit
	combat_practice = "Изучив «Душа на ладони», отойдите от человеческой цели на 2-5 клеток и примените «Притянуть душу» по её телу: кнопка сама отделит душу за обол и рывком притянет к вам, а тело вдали от души будет терять выносливость. Затем Жатва и крюк. Изучив «Удержать душу», встаньте вплотную к цели или её душе, освободите руку и примените ту же кнопку, теперь «Притянуть или взять душу», - через секунду тело мишени замрёт до 12 секунд. Разлучение отделяет душу издалека и ранит. Изучив Метку Духа, взорвите её крюком: душа мишени упадёт за вашей спиной, и её сразу можно взять в руку. На станции щелчок душой по телу цели охоты уводит его в изнанку; на полигоне то же пробуется на учебной цели охоты: кнопка «Первое подношение» или «Цель охоты» у мишени. «Помощь» захват не стряхивает: напарник растолкает мишень за 2 секунды. Бесплотность на 3 секунды пропускает пули и удары; если попробуете ударить, даже предметом по двери или стене, или колдовать, действие пропадёт и плоть сразу вернётся, а дверь рукой открыть можно. Для ремесла призовите «Тело для ритуала» и в намерении «Помощь» коснитесь его Хваткой: монеты лягут на глаза, обол расскажет о последнем миге тела. У такого тела нет призрака, поэтому шёпота и указаний не будет. Дело продвигают и мёртвые животные, тела в морге и пол, где недавно кто-то умер: Хватка в «Помощи» по нему засчитает отдел. Пошагово всё это ведёт кнопка «Урок Духа» среди упражнений полигона."

/datum/antag_training_measurement/New(mob/living/carbon/target)
	target_ref = WEAKREF(target)
	previous_health = target.health
	RegisterSignal(target, COMSIG_CARBON_UPDATEHEALTH, PROC_REF(sample))

/datum/antag_training_measurement/proc/sample(mob/living/carbon/target)
	SIGNAL_HANDLER
	if(stopped || QDELETED(target))
		return
	var/delta = previous_health - target.health
	previous_health = target.health
	if(!delta)
		return
	if(isnull(started_at))
		started_at = world.time
	if(delta > 0)
		damage += delta
		last_damage = delta
	else
		healing -= delta
	if(isnull(critical_after) && target.health <= HEALTH_THRESHOLD_CRIT)
		critical_after = world.time - started_at

/datum/antag_training_measurement/proc/stop()
	stopped = TRUE
	var/mob/living/target = target_ref?.resolve()
	if(target)
		UnregisterSignal(target, COMSIG_CARBON_UPDATEHEALTH)

/datum/antag_training_measurement/Destroy()
	stop()
	target_ref = null
	return ..()
