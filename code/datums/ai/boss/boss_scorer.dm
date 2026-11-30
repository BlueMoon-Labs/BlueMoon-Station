// Скорер целей боссов: падальщик (stat_attack != CONSCIOUS), но труп ждёт,
// пока рядом есть живой враг. После боя доесть труп по-прежнему можно.

///Жив ли рядом кто-то, кто ещё дерётся: угрозы в тактическом радиусе или
///записанные обидчики в радиусе обнаружения (стрелок бьёт из-за края радиуса угроз)
/datum/ai_controller/proc/boss_live_enemy_near(atom/exclude)
	for(var/mob/living/threat as anything in get_nearby_threats())
		if(threat != exclude && threat.stat != DEAD)
			return TRUE
	var/mob/living/simple_animal/hostile/hostile_pawn = pawn
	if(!istype(hostile_pawn) || !length(hostile_pawn.enemies))
		return FALSE
	var/turf/pawn_turf = get_turf(hostile_pawn)
	if(!pawn_turf)
		return FALSE
	var/aggro_range = blackboard[BB_AI_AGGRO_RANGE] || hostile_pawn.vision_range
	for(var/mob/living/enemy in hostile_pawn.enemies)
		if(enemy == exclude || enemy.stat == DEAD || QDELETED(enemy))
			continue
		var/turf/enemy_turf = get_turf(enemy)
		if(enemy_turf?.z == pawn_turf.z && get_dist(pawn_turf, enemy_turf) <= aggro_range)
			return TRUE
	return FALSE

/datum/target_scorer/boss
	prefer_vulnerable = TRUE

///Труп при живом враге уходит ниже любой живой цели: ни уязвимость, ни бонус
///текущей цели, ни старая обида не держат босса над телом, пока его бьют
/datum/target_scorer/boss/score(datum/ai_controller/controller, atom/candidate, atom/current_target, candidate_distance, list/threat_flags)
	. = ..()
	var/mob/living/living_candidate = candidate
	if(isliving(living_candidate) && living_candidate.stat == DEAD && controller.boss_live_enemy_near(living_candidate))
		. -= AI_BOSS_ABANDONED_CORPSE_PENALTY
