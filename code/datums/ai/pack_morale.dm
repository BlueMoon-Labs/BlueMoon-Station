// Мораль стаи и память о «зонах смерти».
//
// Смерть AI-моба оповещает живых союзников его фракции рядом (грид AI_TARGETS,
// без view/hearers), которые видели место гибели: точка, убийца (последний
// обидчик) и был ли это дальний огонь. Если за короткое окно легла заметная доля
// стаи, выжившие на время уходят в RETREAT штатного FSM (hostile_fsm.dm,
// should_retreat) - к ближайшему несломленному своему, а не просто прочь, - и
// потом возвращаются в бой. Створ, где своего убили дальним огнём, на время
// штрафуется при выборе огневой позиции и тайла подхода.
//
// Ссылок на убитого нет нигде, на убийцу и точку сбора - только трекаемые ключи
// блэкборда на время отхода: потери - это числа, зоны - турфы.

/datum/ai_controller
	///Участвует ли контроллер в морали стаи (и сам, и как источник потерь)
	var/pack_morale = FALSE
	///Времена гибели союзников за окно морали. Не в блэкборде: его чистка по qdel
	///индексирует вложенные списки значениями, и список чисел там рантаймит.
	var/list/morale_losses
	///Зоны смерти: турф -> момент протухания
	var/list/death_zones

/datum/ai_controller/hostile_adapter
	pack_morale = TRUE

//Сценарные профили и боссы: их бой написан отдельно, мораль ему чужая
/datum/ai_controller/hostile_adapter/boss
	pack_morale = FALSE
/datum/ai_controller/hostile_adapter/terror_spider //улей дерётся до конца по воле королевы
	pack_morale = FALSE
/datum/ai_controller/hostile_adapter/bee
	pack_morale = FALSE
/datum/ai_controller/hostile_adapter/curseblob
	pack_morale = FALSE
/datum/ai_controller/hostile_adapter/floor_cluwne
	pack_morale = FALSE
/datum/ai_controller/hostile_adapter/decoy_escape
	pack_morale = FALSE
/datum/ai_controller/hostile_adapter/mecha_pilot
	pack_morale = FALSE
/datum/ai_controller/hostile_adapter/insane_clown
	pack_morale = FALSE
/datum/ai_controller/hostile_adapter/minebot
	pack_morale = FALSE
/datum/ai_controller/hostile_adapter/leaper
	pack_morale = FALSE

///Безмозглые и расходные: призывы на таймере, растения, рои, нежить, машины, копии.
///Им чужды и мораль стаи, и уход от гранат (hazard_avoidance.dm).
GLOBAL_LIST_INIT(ai_mindless_types, typecacheof(list(
	/mob/living/simple_animal/hostile/asteroid/hivelordbrood,
	/mob/living/simple_animal/hostile/blob,
	/mob/living/simple_animal/hostile/construct,
	/mob/living/simple_animal/hostile/hivebot,
	/mob/living/simple_animal/hostile/illusion,
	/mob/living/simple_animal/hostile/killertomato,
	/mob/living/simple_animal/hostile/mimic,
	/mob/living/simple_animal/hostile/statue,
	/mob/living/simple_animal/hostile/tree,
	/mob/living/simple_animal/hostile/venus_human_trap,
	/mob/living/simple_animal/hostile/viscerator,
	/mob/living/simple_animal/hostile/zombie,
)))

///Свита игрока-антага (крысы крысиного короля): её бегство ослабляет игрока, а не стаю
GLOBAL_LIST_INIT(ai_morale_retinue_types, typecacheof(list(
	/mob/living/simple_animal/hostile/plaguerat,
	/mob/living/simple_animal/hostile/rat,
)))

///Мораль: множитель доли потерь, при которой особь дрогнет. Меньше = ломается раньше.
/datum/ai_temperament/var/morale_break_mult = 1
/datum/ai_temperament/skittish
	morale_break_mult = 0.7
/datum/ai_temperament/cautious
	morale_break_mult = 0.85
/datum/ai_temperament/stubborn
	morale_break_mult = 1.2
/datum/ai_temperament/bold
	morale_break_mult = 1.4

///Способна ли особь вообще на мораль: опт-аут профиля, бесстрашные и свита игрока
/datum/ai_controller/proc/pack_morale_capable()
	if(!pack_morale)
		return FALSE
	var/mob/living/living_pawn = pawn
	if(!isliving(living_pawn))
		return FALSE
	if(living_pawn.mob_biotypes & AI_MORALE_FEARLESS_BIOTYPES)
		return FALSE
	if(is_type_in_typecache(living_pawn, GLOB.ai_mindless_types))
		return FALSE
	return !is_type_in_typecache(living_pawn, GLOB.ai_morale_retinue_types)

/datum/ai_controller/hostile_adapter/on_stat_changed(mob/living/source, new_stat)
	. = ..()
	if(new_stat != DEAD)
		return
	//труп не держит ни убийцу, ни свой страх
	blackboard[BB_AI_MORALE_BROKEN_UNTIL] = null
	clear_morale_flight()
	ai_broadcast_ally_death(source)

///Оповестить живых союзников погибшего, видевших его смерть. Слом показывает
///первый, кто от него реально отходит.
/proc/ai_broadcast_ally_death(mob/living/dead)
	var/datum/ai_controller/dead_controller = dead?.ai_controller
	if(!dead_controller?.pack_morale_capable())
		return
	var/turf/death_turf = get_turf(dead)
	if(!death_turf)
		return
	var/atom/killer = dead_controller.blackboard[BB_AI_LAST_ATTACKER]
	var/turf/killer_turf = get_turf(killer)
	if(QDELETED(killer) || killer == dead || killer_turf?.z != death_turf.z)
		killer = null
	//дальний огонь: по погибшему стреляли только что, и добили не вплотную
	var/ranged = dead_controller.blackboard[BB_AI_UNDER_FIRE_UNTIL] > world.time && (!killer || get_dist(killer, death_turf) > 1)
	var/list/survivors = list()
	var/strongest_health = 0
	for(var/mob/living/candidate as anything in SSspatial_grid.orthogonal_range_search(death_turf, SPATIAL_GRID_CONTENTS_TYPE_AI_TARGETS, AI_MORALE_ALERT_RANGE))
		if(QDELETED(candidate) || candidate == dead || candidate.stat == DEAD)
			continue
		if(get_dist(candidate, death_turf) > AI_MORALE_ALERT_RANGE || !dead.faction_check_mob(candidate))
			continue
		//стаю ведёт игрок её фракции: свита не разбегается от его войны
		if(GET_CLIENT(candidate))
			return
		if(!candidate.ai_controller?.pack_morale_capable())
			continue
		//о гибели за стеной не знают: мораль ломает только то, что на глазах
		if(!can_see(candidate, death_turf, AI_MORALE_ALERT_RANGE))
			continue
		survivors += candidate
		strongest_health = max(strongest_health, candidate.maxHealth)
	if(!length(survivors))
		return
	//пал вожак - самый крепкий в стае заметно крепче прочих
	var/loss_weight = 1
	if(length(survivors) >= AI_MORALE_LEADER_MIN_PACK && dead.maxHealth >= strongest_health * AI_MORALE_LEADER_HEALTH_MULT)
		loss_weight = AI_MORALE_LEADER_LOSS_WEIGHT
	var/shown = FALSE
	for(var/mob/living/survivor as anything in survivors)
		var/datum/ai_controller/survivor_controller = survivor.ai_controller
		if(survivor_controller.note_ally_death(death_turf, killer, ranged, length(survivors), loss_weight) && !shown)
			shown = survivor_controller.show_morale_break()

///Узнать о гибели союзника. pack_alive - сколько своих живо рядом, включая нас;
///loss_weight - сколько потерь весит эта смерть. TRUE - мораль сломалась именно сейчас.
/datum/ai_controller/proc/note_ally_death(turf/death_turf, atom/killer, ranged, pack_alive, loss_weight = 1)
	if(ranged)
		remember_death_zone(death_turf, killer)
	LAZYINITLIST(morale_losses)
	var/list/losses = morale_losses
	for(var/loss_index in length(losses) to 1 step -1)
		if(world.time - losses[loss_index] > AI_MORALE_LOSS_WINDOW)
			losses.Cut(loss_index, loss_index + 1)
	for(var/weight_step in 1 to loss_weight)
		losses += world.time
	if(world.time < (blackboard[BB_AI_MORALE_STEADY_UNTIL] || 0))
		return FALSE
	var/lost = length(losses)
	if(lost < AI_MORALE_BREAK_MIN_LOSSES)
		return FALSE
	var/datum/ai_temperament/morale_temperament = get_temperament()
	var/lost_frac = lost / (lost + max(pack_alive, 1))
	if(lost_frac < AI_MORALE_BREAK_FRAC * morale_temperament.morale_break_mult)
		return FALSE
	blackboard[BB_AI_MORALE_BROKEN_UNTIL] = world.time + AI_MORALE_BROKEN_TIME
	blackboard[BB_AI_MORALE_STEADY_UNTIL] = world.time + AI_MORALE_BROKEN_TIME + AI_MORALE_REBREAK_COOLDOWN
	losses.Cut()
	if(killer)
		set_blackboard_key(BB_AI_MORALE_THREAT, killer)
	AI_TRACE(src, "morale", "мораль сломлена: [lost] потерь при [pack_alive] живых, отход от [killer || "цели"]")
	return TRUE

///Сломлена ли мораль прямо сейчас
/datum/ai_controller/proc/pack_morale_broken()
	return world.time < (blackboard[BB_AI_MORALE_BROKEN_UNTIL] || 0)

///Раз за план: протухший слом снимается вместе с убийцей. RECOVERED - ровно один раз.
/datum/ai_controller/proc/tick_pack_morale()
	var/broken_until = blackboard[BB_AI_MORALE_BROKEN_UNTIL]
	if(isnull(broken_until))
		return AI_MORALE_STEADY
	if(world.time < broken_until)
		return AI_MORALE_BROKEN
	blackboard[BB_AI_MORALE_BROKEN_UNTIL] = null
	clear_morale_flight()
	AI_TRACE(src, "morale", "мораль восстановлена")
	return AI_MORALE_RECOVERED

///Снять ключи отхода: убийцу и точку сбора
/datum/ai_controller/proc/clear_morale_flight()
	clear_blackboard_key(BB_AI_MORALE_THREAT)
	clear_blackboard_key(BB_AI_MORALE_RALLY)
	blackboard[BB_AI_MORALE_RALLIED] = null
	blackboard[BB_AI_MORALE_RALLY_POS] = null
	blackboard[BB_AI_MORALE_RALLY_BANNED_UNTIL] = null

///Ключ, от кого бежать: от живого убийцы, пока мораль сломлена и он рядом, иначе от цели
/datum/ai_controller/proc/morale_flee_key()
	if(!pack_morale_broken())
		return BB_AI_CURRENT_TARGET
	var/atom/threat = blackboard[BB_AI_MORALE_THREAT]
	if(QDELETED(threat) || get_dist(pawn, threat) > AI_MORALE_FLEE_RANGE)
		return BB_AI_CURRENT_TARGET
	if(isliving(threat))
		var/mob/living/living_threat = threat
		if(living_threat.stat == DEAD)
			return BB_AI_CURRENT_TARGET
	return BB_AI_MORALE_THREAT

///Видимый слом: редко, коротко и только у того, кто правда отходит от цели.
///TRUE - показан.
/datum/ai_controller/proc/show_morale_break()
	var/mob/living/living_pawn = pawn
	if(!isliving(living_pawn) || living_pawn.stat != CONSCIOUS)
		return FALSE
	if(!blackboard_key_exists(BB_AI_CURRENT_TARGET))
		return FALSE
	if(world.time < (blackboard[BB_AI_MORALE_EMOTE_AT] || -INFINITY) + AI_MORALE_EMOTE_COOLDOWN)
		return FALSE
	blackboard[BB_AI_MORALE_EMOTE_AT] = world.time
	INVOKE_ASYNC(living_pawn, TYPE_PROC_REF(/mob, emote), "me", EMOTE_VISIBLE, pick("пятится, растеряв запал.", "дрогнув, отступает к своим.", "озирается на павших и отходит."))
	return TRUE

// ===== Отход к своим =====

///Сломленный бежит не куда глаза глядят, а к ближайшему несломленному своему
///(или к якорю патруля), подальше от угрозы, и ждёт рядом конца слома. Добежав,
///передаёт ему угрозу - в бой они вернутся вместе. FALSE - бежать по-старому.
/datum/ai_controller/proc/plan_morale_rally()
	if(!pack_morale_broken())
		return FALSE
	var/atom/threat = blackboard[morale_flee_key()]
	if(QDELETED(threat) || QDELETED(pawn))
		return FALSE
	//угроза вплотную - сначала оторваться
	if(get_dist(pawn, threat) <= AI_MORALE_RALLY_PANIC_RANGE)
		return FALSE
	var/atom/rally = blackboard[BB_AI_MORALE_RALLY]
	if(!morale_rally_holds(rally, threat))
		//сорванный сбор до конца слома не повторяем
		if(world.time < (blackboard[BB_AI_MORALE_RALLY_BANNED_UNTIL] || 0))
			return FALSE
		rally = find_morale_rally(threat)
		if(!rally)
			clear_blackboard_key(BB_AI_MORALE_RALLY)
			return FALSE
		set_blackboard_key(BB_AI_MORALE_RALLY, rally)
		blackboard[BB_AI_MORALE_RALLIED] = null
		blackboard[BB_AI_MORALE_RALLY_POS] = null
		AI_TRACE(src, "morale", "отход к своим: [rally]")
	if(morale_rally_stalled(rally))
		abandon_morale_rally("не сдвинулся")
		return FALSE
	if(isliving(rally) && !blackboard[BB_AI_MORALE_RALLIED] && get_dist(pawn, rally) <= 1)
		blackboard[BB_AI_MORALE_RALLIED] = TRUE
		var/mob/living/ally = rally
		ally.ai_controller?.receive_combat_contact(threat, get_turf(threat), AI_CONTACT_ALLY)
	queue_behavior(/datum/ai_behavior/travel_towards/morale_rally, BB_AI_MORALE_RALLY)
	return TRUE

///Выбранная точка сбора ещё годится: свой жив и держится, якорь не под угрозой
///и не оказался по ту сторону от неё
/datum/ai_controller/proc/morale_rally_holds(atom/rally, atom/threat)
	if(QDELETED(rally) || get_dist(rally, threat) <= AI_MORALE_RALLY_PANIC_RANGE)
		return FALSE
	var/turf/pawn_turf = get_turf(pawn)
	var/turf/rally_turf = get_turf(rally)
	var/turf/threat_turf = get_turf(threat)
	if(!pawn_turf || !rally_turf || !threat_turf)
		return FALSE
	//добежавшему за спину своего бежать уже некуда - мимо угрозы он не идёт
	if(get_dist(pawn_turf, rally_turf) > 1 && ai_morale_toward_threat(pawn_turf, rally_turf, threat_turf))
		return FALSE
	if(!isliving(rally))
		return isturf(rally)
	var/mob/living/ally = rally
	return ally.stat != DEAD && !ally.client && get_dist(pawn, ally) <= AI_MORALE_RALLY_RANGE && ally.ai_controller && !ally.ai_controller.pack_morale_broken()

///Не сдвинулся несколько планов подряд, не дойдя до точки сбора: путь к ней закрыт
/datum/ai_controller/proc/morale_rally_stalled(atom/rally)
	var/turf/pawn_turf = get_turf(pawn)
	if(get_dist(pawn_turf, rally) <= 1 || blackboard[BB_AI_MORALE_RALLY_POS] != pawn_turf)
		blackboard[BB_AI_MORALE_RALLY_POS] = pawn_turf
		blackboard[BB_AI_MORALE_RALLY_STALLS] = 0
		return FALSE
	var/stalls = (blackboard[BB_AI_MORALE_RALLY_STALLS] || 0) + 1
	blackboard[BB_AI_MORALE_RALLY_STALLS] = stalls
	return stalls >= AI_MORALE_RALLY_STALL_PLANS

///Бросить точку сбора до конца слома и бежать прочь по-старому
/datum/ai_controller/proc/abandon_morale_rally(reason)
	blackboard[BB_AI_MORALE_RALLY_BANNED_UNTIL] = blackboard[BB_AI_MORALE_BROKEN_UNTIL]
	clear_blackboard_key(BB_AI_MORALE_RALLY)
	blackboard[BB_AI_MORALE_RALLIED] = null
	blackboard[BB_AI_MORALE_RALLY_POS] = null
	AI_TRACE(src, "morale", "отход к своим сорван ([reason]) - бегу прочь")

///Лежит ли место в полуплоскости угрозы: бежать туда - значит бежать мимо неё
/proc/ai_morale_toward_threat(turf/from, atom/spot, turf/threat_turf)
	return (spot.x - from.x) * (threat_turf.x - from.x) + (spot.y - from.y) * (threat_turf.y - from.y) > 0

///Ближайший видимый несломленный свой дальше от угрозы, чем мы, и не за её спиной;
///нет такого - якорь патруля
/datum/ai_controller/proc/find_morale_rally(atom/threat)
	var/mob/living/living_pawn = pawn
	var/turf/pawn_turf = get_turf(living_pawn)
	var/turf/threat_turf = get_turf(threat)
	if(!isliving(living_pawn) || !pawn_turf || !threat_turf)
		return null
	var/threat_distance = get_dist(living_pawn, threat)
	var/mob/living/best
	var/best_distance = INFINITY
	for(var/mob/living/ally as anything in SSspatial_grid.orthogonal_range_search(living_pawn, SPATIAL_GRID_CONTENTS_TYPE_AI_TARGETS, AI_MORALE_RALLY_RANGE))
		if(QDELETED(ally) || ally == living_pawn || ally.stat == DEAD || ally.client)
			continue
		var/ally_distance = get_dist(living_pawn, ally)
		if(ally_distance > AI_MORALE_RALLY_RANGE || ally_distance >= best_distance)
			continue
		if(get_dist(ally, threat) <= threat_distance || !living_pawn.faction_check_mob(ally))
			continue
		if(!ally.ai_controller || ally.ai_controller.pack_morale_broken())
			continue
		if(ai_morale_toward_threat(pawn_turf, ally, threat_turf) || !can_see(living_pawn, ally, AI_MORALE_RALLY_RANGE))
			continue
		best = ally
		best_distance = ally_distance
	if(best)
		return best
	var/turf/anchor = blackboard[BB_AI_PATROL_ANCHOR]
	if(isturf(anchor) && anchor.z == living_pawn.z && get_dist(living_pawn, anchor) <= AI_MORALE_RALLY_ANCHOR_RANGE && get_dist(anchor, threat) > threat_distance \
		&& !ai_morale_toward_threat(pawn_turf, anchor, threat_turf) && can_see(living_pawn, anchor, AI_MORALE_RALLY_ANCHOR_RANGE))
		return anchor
	return null

///Бег к своему: доходим вплотную и держимся рядом, планирование не прерываем
/datum/ai_behavior/travel_towards/morale_rally
	required_distance = 1

// ===== Зоны смерти =====

///Запомнить створ, где своего убили дальним огнём: клетку гибели и пару клеток
///дальше по линии к убийце
/datum/ai_controller/proc/remember_death_zone(turf/death_turf, atom/killer)
	if(!death_turf)
		return
	LAZYINITLIST(death_zones)
	var/list/zones = death_zones
	for(var/turf/zone as anything in zones.Copy())
		if(world.time >= zones[zone])
			zones -= zone
	var/list/lane = list(death_turf)
	var/turf/killer_turf = get_turf(killer)
	if(killer_turf?.z == death_turf.z)
		var/turf/lane_turf = death_turf
		for(var/lane_step in 2 to AI_DEATH_ZONE_LANE_TILES)
			lane_turf = get_step_towards(lane_turf, killer_turf)
			if(!lane_turf || lane_turf == killer_turf)
				break
			lane += lane_turf
	for(var/turf/lane_turf as anything in lane)
		zones -= lane_turf
		if(length(zones) >= AI_DEATH_ZONE_MAX)
			zones.Cut(1, 2)
		zones[lane_turf] = world.time + AI_DEATH_ZONE_TIME
	//огневая позиция, выбранная до новой зоны, могла лечь прямо в неё
	blackboard[BB_AI_COVER_CACHE_KEY] = null

///Простреливается ли клетка по свежей памяти о гибели своих
/datum/ai_controller/proc/in_death_zone(turf/tile)
	var/list/zones = death_zones
	if(!tile || !length(zones))
		return FALSE
	var/expires_at = zones[tile]
	if(!expires_at)
		return FALSE
	if(world.time < expires_at)
		return TRUE
	zones -= tile
	return FALSE
