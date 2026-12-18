// Скорер целей боссов: падальщик (stat_attack != CONSCIOUS), но беспомощные
// (труп, без сознания, тело без игрока) ждут, пока рядом есть живой враг.
// После боя доесть их можно.

///Тело игрока без клиента (вышел, отошёл в госты): за себя не постоит
/proc/ai_boss_target_unattended(mob/living/target)
	return !target.client && (target.key || target.mind)

///Беспомощная цель: без сознания или брошенная игроком
/proc/ai_boss_target_helpless(mob/living/target)
	return target.stat != CONSCIOUS || ai_boss_target_unattended(target)

///Жив ли рядом кто-то, кто ещё дерётся: угрозы в тактическом радиусе или
///записанные обидчики в радиусе обнаружения (стрелок бьёт из-за края радиуса угроз).
///Беспомощные (без сознания, тела без игрока) не в счёт.
/datum/ai_controller/proc/boss_live_enemy_near(atom/exclude)
	for(var/mob/living/threat as anything in get_nearby_threats())
		if(threat != exclude && !ai_boss_target_helpless(threat))
			return TRUE
	var/mob/living/simple_animal/hostile/hostile_pawn = pawn
	if(!istype(hostile_pawn) || !length(hostile_pawn.enemies))
		return FALSE
	var/turf/pawn_turf = get_turf(hostile_pawn)
	if(!pawn_turf)
		return FALSE
	var/aggro_range = blackboard[BB_AI_AGGRO_RANGE] || hostile_pawn.vision_range
	for(var/mob/living/enemy in hostile_pawn.enemies)
		if(enemy == exclude || QDELETED(enemy) || ai_boss_target_helpless(enemy))
			continue
		var/turf/enemy_turf = get_turf(enemy)
		if(enemy_turf?.z == pawn_turf.z && get_dist(pawn_turf, enemy_turf) <= aggro_range)
			return TRUE
	return FALSE

/datum/target_scorer/boss
	prefer_vulnerable = TRUE

///Беспомощная цель (труп, без сознания, тело без игрока) при живом враге уходит
///ниже любой живой цели: ни уязвимость, ни бонус текущей цели, ни старая обида
///не держат над ней босса
/datum/target_scorer/boss/score(datum/ai_controller/controller, atom/candidate, atom/current_target, candidate_distance, list/threat_flags)
	. = ..()
	var/mob/living/living_candidate = candidate
	if(!isliving(living_candidate) || !ai_boss_target_helpless(living_candidate))
		return
	if(controller.boss_live_enemy_near(living_candidate))
		. -= AI_BOSS_ABANDONED_CORPSE_PENALTY

///Беспомощная цель при живом враге пересчитывается каждый план, а не ждёт каданса
/datum/ai_controller/proc/target_needs_rescore(atom/target)
	return FALSE

/datum/ai_controller/hostile_adapter/boss/target_needs_rescore(atom/target)
	var/mob/living/living_target = target
	return isliving(living_target) && ai_boss_target_helpless(living_target) && boss_live_enemy_near(living_target)

/datum/ai_controller/hostile_adapter/boss
	///Прошлая цель: по ней видно, что босс бросил тело ради живого
	var/datum/weakref/boss_last_target
	COOLDOWN_DECLARE(boss_corpse_shun_emote)

/datum/ai_controller/hostile_adapter/boss/on_target_key_set(mob/source)
	var/mob/living/previous_target = boss_last_target?.resolve()
	. = ..()
	var/mob/living/new_target = blackboard[BB_AI_CURRENT_TARGET]
	boss_last_target = new_target ? WEAKREF(new_target) : null
	if(previous_target != new_target)
		announce_corpse_shunned(previous_target, new_target)

///Короткий эмоут, когда мегафауна бросает тело ради живого врага: видно,
///что живые на ногах для неё важнее, а тело пока в безопасности
/datum/ai_controller/hostile_adapter/boss/proc/announce_corpse_shunned(mob/living/previous_target, mob/living/new_target)
	var/mob/living/simple_animal/hostile/megafauna/boss_pawn = pawn
	if(!istype(boss_pawn) || boss_pawn.client || boss_pawn.stat != CONSCIOUS || boss_pawn.stat_attack != DEAD)
		return
	if(!isliving(previous_target) || !isliving(new_target) || previous_target.stat != DEAD || new_target.stat == DEAD)
		return
	//прошлая цель могла давно уйти из виду: бросать можно только тело рядом
	var/turf/boss_turf = get_turf(boss_pawn)
	var/turf/body_turf = get_turf(previous_target)
	if(!boss_turf || body_turf?.z != boss_turf.z || get_dist(boss_turf, body_turf) > (blackboard[BB_AI_AGGRO_RANGE] || boss_pawn.vision_range))
		return
	if(!COOLDOWN_FINISHED(src, boss_corpse_shun_emote))
		return
	COOLDOWN_START(src, boss_corpse_shun_emote, AI_BOSS_CORPSE_SHUN_EMOTE_COOLDOWN)
	boss_pawn.visible_message("<span class='warning'>[boss_pawn] бросает тело и разворачивается к живым!</span>")
