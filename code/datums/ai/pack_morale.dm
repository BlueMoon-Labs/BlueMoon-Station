// Мораль стаи и память о «зонах смерти».
//
// Смерть AI-моба оповещает живых союзников его фракции рядом (грид AI_TARGETS,
// без view/hearers): точка гибели, убийца (последний обидчик) и был ли это
// дальний огонь. Если за короткое окно легла заметная доля стаи, выжившие на
// время уходят в RETREAT штатного FSM (hostile_fsm.dm, should_retreat) и потом
// возвращаются в бой. Клетка, где своего убили дальним огнём, на время
// штрафуется при выборе огневой позиции и тайла подхода.
//
// Ссылок на убитого нет нигде, на убийцу - только трекаемый ключ блэкборда на
// время отхода: потери - это числа, зоны - турфы.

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

///Бесстрашные по типу, а не по биотипу: конструкты, зомби, споры блоба, иллюзии, статуя
GLOBAL_LIST_INIT(ai_morale_fearless_types, typecacheof(list(
	/mob/living/simple_animal/hostile/construct,
	/mob/living/simple_animal/hostile/zombie,
	/mob/living/simple_animal/hostile/blob,
	/mob/living/simple_animal/hostile/illusion,
	/mob/living/simple_animal/hostile/statue,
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

///Способна ли особь вообще на мораль: опт-аут профиля и бесстрашные по природе
/datum/ai_controller/proc/pack_morale_capable()
	if(!pack_morale)
		return FALSE
	var/mob/living/living_pawn = pawn
	if(!isliving(living_pawn))
		return FALSE
	if(living_pawn.mob_biotypes & AI_MORALE_FEARLESS_BIOTYPES)
		return FALSE
	return !is_type_in_typecache(living_pawn, GLOB.ai_morale_fearless_types)

/datum/ai_controller/hostile_adapter/on_stat_changed(mob/living/source, new_stat)
	. = ..()
	if(new_stat != DEAD)
		return
	//труп не держит ни убийцу, ни свой страх
	blackboard[BB_AI_MORALE_BROKEN_UNTIL] = null
	clear_blackboard_key(BB_AI_MORALE_THREAT)
	ai_broadcast_ally_death(source)

///Оповестить живых союзников погибшего. Первый, у кого сломалась мораль, это показывает.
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
	for(var/mob/living/candidate as anything in SSspatial_grid.orthogonal_range_search(death_turf, SPATIAL_GRID_CONTENTS_TYPE_AI_TARGETS, AI_MORALE_ALERT_RANGE))
		if(candidate == dead || candidate.stat == DEAD || candidate.client || QDELETED(candidate))
			continue
		if(get_dist(candidate, death_turf) > AI_MORALE_ALERT_RANGE || !dead.faction_check_mob(candidate))
			continue
		if(!candidate.ai_controller?.pack_morale_capable())
			continue
		survivors += candidate
	var/mob/living/first_broken
	for(var/mob/living/survivor as anything in survivors)
		if(survivor.ai_controller.note_ally_death(death_turf, killer, ranged, length(survivors)) && !first_broken)
			first_broken = survivor
	if(first_broken)
		first_broken.ai_controller.show_morale_break()

///Узнать о гибели союзника. pack_alive - сколько своих живо рядом, включая нас.
///TRUE - мораль сломалась именно сейчас.
/datum/ai_controller/proc/note_ally_death(turf/death_turf, atom/killer, ranged, pack_alive)
	if(ranged)
		remember_death_zone(death_turf)
	LAZYINITLIST(morale_losses)
	var/list/losses = morale_losses
	for(var/loss_index in length(losses) to 1 step -1)
		if(world.time - losses[loss_index] > AI_MORALE_LOSS_WINDOW)
			losses.Cut(loss_index, loss_index + 1)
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
	clear_blackboard_key(BB_AI_MORALE_THREAT)
	AI_TRACE(src, "morale", "мораль восстановлена")
	return AI_MORALE_RECOVERED

///Ключ, от кого бежать: от убийцы, пока мораль сломлена и он рядом, иначе от цели
/datum/ai_controller/proc/morale_flee_key()
	if(!pack_morale_broken())
		return BB_AI_CURRENT_TARGET
	var/atom/threat = blackboard[BB_AI_MORALE_THREAT]
	if(QDELETED(threat) || get_dist(pawn, threat) > AI_MORALE_FLEE_RANGE)
		return BB_AI_CURRENT_TARGET
	return BB_AI_MORALE_THREAT

///Видимый слом: редко и коротко
/datum/ai_controller/proc/show_morale_break()
	var/mob/living/living_pawn = pawn
	if(!isliving(living_pawn) || living_pawn.stat != CONSCIOUS)
		return
	if(world.time < (blackboard[BB_AI_MORALE_EMOTE_AT] || -INFINITY) + AI_MORALE_EMOTE_COOLDOWN)
		return
	blackboard[BB_AI_MORALE_EMOTE_AT] = world.time
	INVOKE_ASYNC(living_pawn, TYPE_PROC_REF(/mob, emote), "me", EMOTE_VISIBLE, pick("пятится, растеряв запал.", "дрогнув, отступает.", "озирается на павших и отходит."))

// ===== Зоны смерти =====

///Запомнить клетку, где своего убили дальним огнём
/datum/ai_controller/proc/remember_death_zone(turf/death_turf)
	if(!death_turf)
		return
	LAZYINITLIST(death_zones)
	var/list/zones = death_zones
	for(var/turf/zone as anything in zones.Copy())
		if(world.time >= zones[zone])
			zones -= zone
	zones -= death_turf
	if(length(zones) >= AI_DEATH_ZONE_MAX)
		zones.Cut(1, 2)
	zones[death_turf] = world.time + AI_DEATH_ZONE_TIME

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
