// Аватар: временное тело, переносящее урон и слушающее сигналы домена.
/datum/component/avatar_connection
	var/datum/weakref/old_body_ref
	var/datum/weakref/old_mind_ref
	var/datum/weakref/server_ref
	var/datum/weakref/netpod_ref
	var/datum/weakref/self_ref
	var/datum/avatar_help_text/help_datum
	var/nohit = TRUE
	var/disconnecting = FALSE
	var/linked_damage_multiplier = 0.5

/datum/component/avatar_connection/Initialize(
	datum/mind/old_mind,
	mob/living/old_body,
	obj/machinery/quantum_server/server,
	obj/machinery/netpod/pod,
	help_text,
	copy_body,
	)

	if(!isliving(parent) || !isliving(old_body) || !old_mind || isnull(server) || isnull(pod) || !server.is_operational || !pod.is_operational)
		return COMPONENT_INCOMPATIBLE

	var/mob/living/avatar = parent

	netpod_ref = WEAKREF(pod)
	old_body_ref = WEAKREF(old_body)
	old_mind_ref = WEAKREF(old_mind)
	pod.avatar_ref = WEAKREF(avatar)
	server_ref = WEAKREF(server)
	self_ref = WEAKREF(src)
	server.avatar_connection_refs.Add(self_ref)
	linked_damage_multiplier = get_linked_damage_multiplier(server.generated_domain)

	var/mob/living/carbon/human/human_avatar
	if(copy_body && ishuman(avatar) && ishuman(old_body))
		human_avatar = avatar
		var/mob/living/carbon/human/human_old_body = old_body
		if(!isnull(human_old_body.dna))
			human_old_body.dna.transfer_identity(human_avatar, transfer_SE = TRUE, copy_clothing = TRUE)
			human_avatar.copy_painted_hair_from(human_old_body)
		human_avatar.real_name = human_old_body.real_name
		human_avatar.name = human_old_body.real_name
		human_avatar.updateappearance(mutcolor_update = TRUE, restore_hair_paint = TRUE)
		var/datum/component/simple_bodycam/bodycam = human_avatar.GetComponent(/datum/component/simple_bodycam)
		if(bodycam?.bodycam)
			bodycam.bodycam.c_tag = "Avatar [human_avatar.real_name]"

	ADD_TRAIT(old_body, TRAIT_MIND_TEMPORARILY_GONE, REF(src))
	avatar.PossessByPlayer(old_body.key)
	GLOB.ssd_mob_list -= old_body
	if(!QDELETED(human_avatar))
		// Ограничения на раскраску учитывают игрока, который управляет аватаром.
		if(appearance_paint_banned(resolve_mob_ban_ckey(human_avatar)))
			human_avatar.icon_render_key = null
		human_avatar.update_body()
		human_avatar.update_hair()
	start_virtual_ambience(avatar)
	ADD_TRAIT(avatar, TRAIT_NO_MINDSWAP, REF(src))

#ifndef UNIT_TESTS
	RegisterSignal(avatar.mind, COMSIG_MIND_TRANSFER, PROC_REF(on_mind_transfer))
#endif

	var/datum/action/avatar_domain_info/help_action = locate(/datum/action/avatar_domain_info) in avatar.actions
	if(isnull(help_action))
		help_datum = new(help_text)
		help_action = new(help_datum)
		help_action.Grant(avatar)
	else
		help_datum = help_action.target
		if(help_datum && help_text)
			help_datum.help_text = help_text

	if(!locate(/datum/action/bitrunning_emergency_disconnect) in avatar.actions)
		var/datum/action/bitrunning_emergency_disconnect/emergency_action = new()
		emergency_action.Grant(avatar)

	update_avatar_id()
	avatar.mind.assigned_role = "Bit Avatar"

	avatar.playsound_local(avatar, 'sound/magic/blink.ogg', 25, TRUE)
	avatar.set_blurriness(4)
	avatar.set_blindness(1)

/datum/component/avatar_connection/Destroy(force)
	var/mob/living/avatar = parent
	if(isliving(avatar) && !QDELETED(avatar.mind))
		UnregisterSignal(avatar.mind, COMSIG_MIND_TRANSFER)

	var/obj/machinery/quantum_server/server = server_ref?.resolve()
	if(!QDELETED(server) && self_ref)
		server.avatar_connection_refs.Remove(self_ref)
	self_ref = null
	return ..()

/datum/component/avatar_connection/PostTransfer()
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE

	var/obj/machinery/netpod/pod = netpod_ref?.resolve()
	if(!QDELETED(pod))
		pod.avatar_ref = WEAKREF(parent)

/datum/component/avatar_connection/RegisterWithParent()
	ADD_TRAIT(parent, TRAIT_TEMPORARY_BODY, REF(src))
	ADD_TRAIT(parent, TRAIT_NO_MINDSWAP, REF(src))
	RegisterSignals(parent, list(COMSIG_BITRUNNER_ALERT_SEVER, COMSIG_BITRUNNER_CACHE_SEVER, COMSIG_BITRUNNER_LADDER_SEVER), PROC_REF(on_safe_disconnect))
	RegisterSignal(parent, COMSIG_LIVING_PILL_CONSUMED, PROC_REF(disconnect_if_red_pill))
	RegisterSignal(parent, COMSIG_LIVING_DEATH, PROC_REF(on_avatar_death))
	RegisterSignal(parent, COMSIG_QDELETING, PROC_REF(on_sever_connection))
	RegisterSignal(parent, COMSIG_MOB_APPLY_DAMAGE, PROC_REF(on_linked_damage))
	RegisterSignal(parent, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(on_pre_move))

	var/mob/living/old_body = old_body_ref?.resolve()
	if(!QDELETED(old_body))
		ADD_TRAIT(old_body, TRAIT_MIND_TEMPORARILY_GONE, REF(src))
		RegisterSignals(old_body, list(COMSIG_LIVING_DEATH, COMSIG_MOVABLE_MOVED, COMSIG_LIVING_STATUS_UNCONSCIOUS), PROC_REF(on_sever_connection))

	var/obj/machinery/netpod/pod = netpod_ref?.resolve()
	if(!QDELETED(pod))
		RegisterSignal(pod, COMSIG_BITRUNNER_CROWBAR_ALERT, PROC_REF(on_netpod_crowbar))
		RegisterSignal(pod, COMSIG_BITRUNNER_NETPOD_INTEGRITY, PROC_REF(on_netpod_damaged))
		RegisterSignal(pod, COMSIG_BITRUNNER_NETPOD_SEVER, PROC_REF(on_sever_connection))

	var/obj/machinery/quantum_server/server = server_ref?.resolve()
	if(!QDELETED(server))
		RegisterSignal(server, COMSIG_BITRUNNER_DOMAIN_COMPLETE, PROC_REF(on_domain_completed))
		RegisterSignal(server, COMSIG_BITRUNNER_QSRV_SEVER, PROC_REF(on_sever_connection))
		RegisterSignal(server, COMSIG_BITRUNNER_SHUTDOWN_ALERT, PROC_REF(on_shutting_down))
		RegisterSignal(server, COMSIG_BITRUNNER_THREAT_CREATED, PROC_REF(on_threat_created))
		RegisterSignal(server, COMSIG_BITRUNNER_STATION_SPAWN, PROC_REF(on_station_spawn))

/datum/component/avatar_connection/UnregisterFromParent()
	REMOVE_TRAIT(parent, TRAIT_TEMPORARY_BODY, REF(src))
	REMOVE_TRAIT(parent, TRAIT_NO_MINDSWAP, REF(src))
	var/mob/living/old_body = old_body_ref?.resolve()
	if(!QDELETED(old_body))
		REMOVE_TRAIT(old_body, TRAIT_MIND_TEMPORARILY_GONE, REF(src))
		UnregisterSignal(old_body, list(COMSIG_LIVING_DEATH, COMSIG_MOVABLE_MOVED, COMSIG_LIVING_STATUS_UNCONSCIOUS))

	var/obj/machinery/netpod/pod = netpod_ref?.resolve()
	if(!QDELETED(pod))
		UnregisterSignal(pod, list(COMSIG_BITRUNNER_CROWBAR_ALERT, COMSIG_BITRUNNER_NETPOD_INTEGRITY, COMSIG_BITRUNNER_NETPOD_SEVER))

	var/obj/machinery/quantum_server/server = server_ref?.resolve()
	if(!QDELETED(server))
		UnregisterSignal(server, list(
			COMSIG_BITRUNNER_DOMAIN_COMPLETE,
			COMSIG_BITRUNNER_QSRV_SEVER,
			COMSIG_BITRUNNER_SHUTDOWN_ALERT,
			COMSIG_BITRUNNER_THREAT_CREATED,
			COMSIG_BITRUNNER_STATION_SPAWN,
		))

	UnregisterSignal(parent, list(
		COMSIG_BITRUNNER_ALERT_SEVER,
		COMSIG_BITRUNNER_CACHE_SEVER,
		COMSIG_BITRUNNER_LADDER_SEVER,
		COMSIG_LIVING_PILL_CONSUMED,
		COMSIG_LIVING_DEATH,
		COMSIG_QDELETING,
		COMSIG_MOB_APPLY_DAMAGE,
		COMSIG_MOVABLE_PRE_MOVE,
	))

/datum/component/avatar_connection/proc/on_pre_move(atom/movable/source, atom/new_location)
	SIGNAL_HANDLER

	var/area/destination_area = get_area(new_location)
	if(isnull(destination_area) || !(destination_area.area_flags & VIRTUAL_AREA))
		source.balloon_alert(source, "за границами домена!")
		return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

/datum/component/avatar_connection/proc/update_avatar_id()
	var/mob/living/avatar = parent
	var/obj/item/card/id/our_id = locate(/obj/item/card/id) in avatar.GetAllContents()
	if(isnull(our_id))
		return

	our_id.registered_name = avatar.real_name
	our_id.update_label()
	our_id.update_icon()
	if(our_id.registered_account)
		our_id.registered_account.account_holder = avatar.real_name

/datum/component/avatar_connection/proc/full_avatar_disconnect(cause_damage = FALSE, datum/source)
	if(disconnecting)
		return
	disconnecting = TRUE

	var/mob/living/avatar = parent
#ifndef UNIT_TESTS
	return_to_old_body()
#endif
	// Отключение приходит и из урона, Life() или речи самого аватара: тело удаляем на следующем тике, а не посреди его же вызова.
	if(!QDELETED(avatar) && !avatar.client)
		QDEL_IN(avatar, 0)

	var/obj/machinery/netpod/hosting_netpod = netpod_ref?.resolve()
	if(isnull(hosting_netpod) && istype(source, /obj/machinery/netpod))
		hosting_netpod = source
	if(!QDELETED(hosting_netpod))
		hosting_netpod.avatar_ref = null

	hosting_netpod?.disconnect_occupant(cause_damage)

	var/obj/machinery/quantum_server/server = server_ref?.resolve()
	if(!QDELETED(server) && self_ref)
		server.avatar_connection_refs.Remove(self_ref)

	qdel(src)

/// Аварийный перезапуск: аватар умирает, носитель получает brain damage.
/datum/component/avatar_connection/proc/emergency_disconnect()
	if(disconnecting)
		return

	var/mob/living/avatar = parent
	if(isliving(avatar) && avatar.stat != DEAD)
		avatar.death()
	else
		full_avatar_disconnect(cause_damage = TRUE)

/datum/component/avatar_connection/proc/on_domain_completed(datum/source, atom/entered)
	SIGNAL_HANDLER

	var/mob/living/avatar = parent
	avatar.playsound_local(avatar, 'sound/machines/terminal_success.ogg', 50, vary = TRUE)
	avatar.throw_alert(
		ALERT_BITRUNNER_COMPLETED,
		/atom/movable/screen/alert/bitrunning/qserver_domain_complete,
		new_master = entered,
	)

/datum/component/avatar_connection/proc/on_linked_damage(datum/source, damage, damage_type, def_zone, blocked, ...)
	SIGNAL_HANDLER

	var/mob/living/carbon/old_body = old_body_ref?.resolve()
	if(isnull(old_body) || QDELETED(old_body) || damage_type == STAMINA || damage_type == OXYLOSS)
		return

	if(domain_has_no_linked_damage())
		nohit = FALSE
		return

	// Смертельный хит проверяем до снижения передаваемого урона, чтобы
	// отключение произошло сразу, а не после асинхронного apply_damage.
	// Ядро Protean схлопывает тело уже в полном крите, раньше обычного порога смерти.
	var/death_threshold = isprotean(old_body) ? HEALTH_THRESHOLD_FULLCRIT : -old_body.maxHealth
	if(damage >= old_body.health - death_threshold)
		full_avatar_disconnect(cause_damage = TRUE)
		return

	damage *= linked_damage_multiplier

	if(damage > 30 && prob(30))
		INVOKE_ASYNC(old_body, TYPE_PROC_REF(/mob/living, emote), "scream")

	var/zone = def_zone
	if(isbodypart(def_zone))
		var/obj/item/bodypart/avatar_bodypart = def_zone
		zone = avatar_bodypart.body_zone

	INVOKE_ASYNC(src, PROC_REF(apply_linked_damage), old_body, damage, damage_type, zone, blocked)

	nohit = FALSE

/datum/component/avatar_connection/proc/apply_linked_damage(mob/living/carbon/old_body, damage, damage_type, def_zone, blocked)
	if(QDELETED(src) || QDELETED(old_body) || disconnecting)
		return

	old_body.apply_damage(damage, damage_type, def_zone, blocked, wound_bonus = CANT_WOUND)

	if(old_body.stat > SOFT_CRIT)
		full_avatar_disconnect(cause_damage = TRUE)

/datum/component/avatar_connection/proc/on_mind_transfer(datum/mind/source, mob/living/new_body, mob/living/previous_body)
	SIGNAL_HANDLER

	if(disconnecting || QDELETED(src) || QDELETED(parent))
		return

	if(QDELETED(new_body) || !isliving(new_body))
		return
	if(QDELETED(previous_body) || !isliving(previous_body))
		return

	var/datum/action/avatar_domain_info/action = locate(/datum/action/avatar_domain_info) in previous_body.actions
	if(action)
		action.Grant(new_body)

	var/area/new_area = get_area(new_body)
	if((new_area?.area_flags & VIRTUAL_AREA) && !HAS_TRAIT(new_body, TRAIT_MIND_TEMPORARILY_GONE))
		var/datum/action/bitrunning_emergency_disconnect/emergency_action = locate(/datum/action/bitrunning_emergency_disconnect) in previous_body.actions
		if(emergency_action)
			emergency_action.Grant(new_body)

	new_body.TakeComponent(src)

/datum/component/avatar_connection/proc/on_netpod_crowbar(datum/source, mob/living/intruder)
	SIGNAL_HANDLER

	var/mob/living/avatar = parent
	avatar.playsound_local(avatar, 'sound/machines/terminal_alert.ogg', 50, vary = TRUE)
	var/atom/movable/screen/alert/bitrunning/alert = avatar.throw_alert(
		ALERT_BITRUNNER_CROWBAR,
		/atom/movable/screen/alert/bitrunning,
		new_master = intruder,
	)
	if(!alert)
		return
	alert.name = "Netpod Breached"
	alert.desc = "Кто-то вскрывает нетпод. Найдите выход."

/datum/component/avatar_connection/proc/on_netpod_damaged(datum/source)
	SIGNAL_HANDLER

	var/mob/living/avatar = parent
	var/atom/movable/screen/alert/bitrunning/alert = avatar.throw_alert(
		ALERT_BITRUNNER_INTEGRITY,
		/atom/movable/screen/alert/bitrunning,
		new_master = source,
	)
	if(!alert)
		return
	alert.name = "Integrity Compromised"
	alert.desc = "Нетпод повреждён. Найдите выход."

/datum/component/avatar_connection/proc/disconnect_if_red_pill(datum/source, obj/item/pill, mob/feeder)
	SIGNAL_HANDLER
	if(pill?.icon_state == "pill4")
		full_avatar_disconnect()

/datum/component/avatar_connection/proc/on_safe_disconnect(datum/source)
	SIGNAL_HANDLER

	full_avatar_disconnect()

/datum/component/avatar_connection/proc/on_avatar_death(datum/source)
	SIGNAL_HANDLER

	full_avatar_disconnect(cause_damage = TRUE, source = source)

/datum/component/avatar_connection/proc/on_sever_connection(datum/source)
	SIGNAL_HANDLER

	full_avatar_disconnect(cause_damage = TRUE, source = source)

/datum/component/avatar_connection/proc/get_linked_damage_multiplier(datum/lazy_template/virtual_domain/domain)
	if(isnull(domain))
		return 0.5
	if(domain.cost >= BITRUNNER_COST_EXTREME)
		return 1.1
	switch(domain.difficulty)
		if(BITRUNNER_DIFFICULTY_NONE, BITRUNNER_DIFFICULTY_LOW)
			return 0.5
		if(BITRUNNER_DIFFICULTY_MEDIUM)
			return 0.8
		if(BITRUNNER_DIFFICULTY_HIGH)
			return 1
	return 1.1

/datum/component/avatar_connection/proc/domain_has_no_linked_damage()
	var/obj/machinery/quantum_server/server = server_ref?.resolve()
	var/datum/lazy_template/virtual_domain/domain = server?.generated_domain
	return !isnull(domain) && (domain.domain_flags & DOMAIN_NO_LINKED_DAMAGE)

/datum/component/avatar_connection/proc/on_shutting_down(datum/source, mob/living/hackerman)
	SIGNAL_HANDLER

	if(disconnecting || QDELETED(src) || QDELETED(parent))
		return

	var/mob/living/avatar = parent
	var/area/avatar_area = get_area(avatar)
	if(isnull(avatar_area) || !(avatar_area.area_flags & VIRTUAL_AREA))
		return

	avatar.playsound_local(avatar, 'sound/machines/terminal_alert.ogg', 50, vary = TRUE)
	var/atom/movable/screen/alert/bitrunning/alert = avatar.throw_alert(
		ALERT_BITRUNNER_SHUTDOWN,
		/atom/movable/screen/alert/bitrunning,
		new_master = hackerman,
	)
	if(!alert)
		return
	alert.name = "Domain Rebooting"
	alert.desc = "Домен перезагружается. Найдите выход."

/datum/component/avatar_connection/proc/on_station_spawn(datum/source)
	SIGNAL_HANDLER

	var/mob/living/avatar = parent
	avatar.playsound_local(avatar, 'sound/machines/terminal_alert.ogg', 50, vary = TRUE)
	var/atom/movable/screen/alert/bitrunning/alert = avatar.throw_alert(
		ALERT_BITRUNNER_BREACH,
		/atom/movable/screen/alert/bitrunning,
		new_master = source,
	)
	if(!alert)
		return
	alert.name = "Security Breach"
	alert.desc = "Враждебная сущность прорывается в сейфхаус. Найдите выход."

/datum/component/avatar_connection/proc/on_threat_created(datum/source)
	SIGNAL_HANDLER

	var/mob/living/avatar = parent
	var/atom/movable/screen/alert/bitrunning/alert = avatar.throw_alert(
		ALERT_BITRUNNER_THREAT,
		/atom/movable/screen/alert/bitrunning,
		new_master = source,
	)
	if(!alert)
		return
	alert.name = "Threat Detected"
	alert.desc = "Обнаружены аномалии потока данных."

/datum/component/avatar_connection/proc/return_to_old_body()
	var/datum/mind/old_mind = old_mind_ref?.resolve()
	var/mob/living/old_body = old_body_ref?.resolve()
	var/mob/living/avatar = parent

	// Носителя уже нет — аватар не должен остаться трупом в домене/на станции.
	if(isnull(old_mind) || isnull(old_body))
		if(!QDELETED(avatar) && !avatar.client)
			qdel(avatar)
		return

	var/mob/dead/observer/ghost = avatar.ghostize()
	if(isnull(ghost))
		ghost = avatar.get_ghost()

	if(isnull(ghost))
		stack_trace("[src], принадлежащий [parent], не смог найти призрака для возвращения в тело!")
		if(!QDELETED(avatar) && !avatar.client)
			qdel(avatar)
		return

	ghost.mind = old_mind
	if(old_body.stat != DEAD)
		old_mind.transfer_to(old_body, force_key_move = TRUE)
	else
		old_mind.set_current(old_body)
		ghost.forceMove(get_turf(old_body))

	GLOB.ssd_mob_list -= old_body
	REMOVE_TRAIT(old_body, TRAIT_MIND_TEMPORARILY_GONE, REF(src))

// Копит очки и открывает крэйт при достижении порога.
/datum/component/bitrunning_points
	var/points_goal = 10
	var/points_received = 0

/datum/component/bitrunning_points/Initialize(datum/lazy_template/virtual_domain/domain)
	if(!isturf(parent) || isnull(domain))
		return COMPONENT_INCOMPATIBLE

	RegisterSignal(domain, COMSIG_BITRUNNER_GOAL_POINT, PROC_REF(on_add_points))

/datum/component/bitrunning_points/proc/on_add_points(datum/source, points_to_add)
	SIGNAL_HANDLER

	points_received += points_to_add

	if(points_received < points_goal)
		return

	reveal()

/datum/component/bitrunning_points/proc/reveal()
	var/turf/tile = parent
	playsound(tile, 'sound/magic/blink.ogg', 50, TRUE)
	var/obj/structure/closet/crate/secure/bitrunning/encrypted/crate = new()
	crate.forceMove(tile)
	do_sparks(5, FALSE, tile)
	qdel(src)

/datum/component/glitch
	var/datum/weakref/forge_ref
	var/datum/weakref/distort_component
	var/datum/weakref/server_ref
	var/activated = FALSE

/datum/component/glitch/Initialize(obj/machinery/quantum_server/server, obj/machinery/byteforge/forge)
	if(!isliving(parent) || isnull(server))
		return COMPONENT_INCOMPATIBLE

	if(forge)
		RegisterSignal(forge, COMSIG_MACHINERY_POWER_RESTORED, PROC_REF(on_forge_power_restored))
		RegisterSignals(forge, list(COMSIG_MACHINERY_BROKEN, COMSIG_MACHINERY_POWER_LOST), PROC_REF(on_forge_broken))
		forge_ref = WEAKREF(forge)
	server_ref = WEAKREF(server)

/datum/component/glitch/proc/activate()
	if(activated || QDELETED(parent))
		return FALSE

	var/obj/machinery/quantum_server/server = server_ref?.resolve()
	if(QDELETED(server))
		return FALSE

	var/mob/living/owner = parent
	var/health_boost = 0

	if(forge_ref)
		server.remove_threat(owner)
		health_boost = ROUND_UP(server.threat * 0.2)

	owner.set_faction(list(ROLE_GLITCH))
	owner.maxHealth = clamp(owner.maxHealth + health_boost, 200, 500)
	owner.fully_heal()
	owner.create_digital_aura()
	activated = TRUE
	return TRUE

/datum/component/glitch/RegisterWithParent()
	RegisterSignal(parent, COMSIG_LIVING_DEATH, PROC_REF(on_death))

/datum/component/glitch/UnregisterFromParent()
	UnregisterSignal(parent, COMSIG_LIVING_DEATH)

/datum/component/glitch/proc/on_death()
	SIGNAL_HANDLER

	if(QDELETED(parent))
		return

	var/mob/living/owner = parent
	to_chat(owner, span_userdanger("Вы ощущаете странное чувство..."))

	var/obj/machinery/byteforge/forge = forge_ref?.resolve()
	forge?.setup_particles()

	owner.fade_into_nothing(3 SECONDS, 2 SECONDS)

/datum/component/glitch/proc/on_forge_broken(datum/source)
	SIGNAL_HANDLER

	var/mob/living/player = parent
	var/atom/movable/screen/alert/bitrunning/alert = player.throw_alert(
		ALERT_BITRUNNER_GLITCH,
		/atom/movable/screen/alert/bitrunning,
		new_master = source,
	)
	if(!alert)
		return
	alert.name = "Source Broken"
	alert.desc = "Наш байтфордж сломан."

	if(!iscarbon(parent))
		return

	player.add_movespeed_modifier(/datum/movespeed_modifier/status_effect/glitch_slowdown)
	to_chat(player, span_danger("Ваше тело кажется вялым..."))

/datum/component/glitch/proc/on_forge_power_restored(datum/source)
	SIGNAL_HANDLER

	var/obj/machinery/byteforge/forge = source
	forge.setup_particles(angry = TRUE)

	if(!iscarbon(parent))
		return

	var/mob/living/player = parent
	player.clear_alert(ALERT_BITRUNNER_GLITCH)
	player.remove_movespeed_modifier(/datum/movespeed_modifier/status_effect/glitch_slowdown)

/datum/movespeed_modifier/status_effect/glitch_slowdown
	multiplicative_slowdown = 1.5

#define BASE_HEAL 4

/datum/component/netpod_healing

/datum/component/netpod_healing/Initialize(obj/machinery/netpod/pod)
	if(!iscarbon(parent) || isnull(pod))
		return COMPONENT_INCOMPATIBLE

	RegisterSignals(
		pod,
		list(COMSIG_MACHINERY_BROKEN, COMSIG_QDELETING, COMSIG_BITRUNNER_NETPOD_OPENED),
		PROC_REF(on_remove),
	)

	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(on_remove))

	var/mob/living/carbon/player = parent
	ADD_TRAIT(player, TRAIT_STASIS, REF(src))

	START_PROCESSING(SSprocessing, src)

/datum/component/netpod_healing/Destroy(force)
	STOP_PROCESSING(SSprocessing, src)

	var/mob/living/carbon/player = parent
	if(!QDELETED(player))
		REMOVE_TRAIT(player, TRAIT_STASIS, REF(src))

	return ..()

/datum/component/netpod_healing/process(seconds_per_tick)
	var/mob/living/carbon/owner = parent
	if(QDELETED(owner))
		qdel(src)
		return

	var/need_mob_update = FALSE
	need_mob_update += owner.adjustBruteLoss(-BASE_HEAL * seconds_per_tick, updating_health = FALSE)
	need_mob_update += owner.adjustFireLoss(-BASE_HEAL * seconds_per_tick, updating_health = FALSE)
	need_mob_update += owner.adjustToxLoss(-BASE_HEAL * seconds_per_tick, updating_health = FALSE, forced = TRUE)

	owner.blood_volume = min(owner.blood_volume + BASE_HEAL * seconds_per_tick, BLOOD_VOLUME_NORMAL)

	if(need_mob_update)
		owner.updatehealth()

/datum/component/netpod_healing/proc/on_remove()
	SIGNAL_HANDLER

	qdel(src)

#undef BASE_HEAL

/datum/component/npc_friendly
	var/static/list/npc_factions = list(
		FACTION_BOSS,
		FACTION_CARP,
		FACTION_HIVEBOT,
		FACTION_HOSTILE,
		FACTION_MIMIC,
		FACTION_PIRATE,
		FACTION_SPIDER,
		FACTION_STICKMAN,
		ROLE_ABDUCTOR,
		ROLE_ALIEN,
		ROLE_GLITCH,
		ROLE_SYNDICATE,
	)
	var/list/previous_factions

/datum/component/npc_friendly/Initialize()
	. = ..()

	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE

	var/mob/living/player = parent

	previous_factions = player.get_faction()
	player.add_faction(npc_factions)
	ADD_TRAIT(player, TRAIT_NPC_FRIENDLY, REF(src))

/datum/component/npc_friendly/Destroy(force)
	var/mob/living/player = parent
	if(!QDELETED(player))
		REMOVE_TRAIT(player, TRAIT_NPC_FRIENDLY, REF(src))
		if(!isnull(previous_factions))
			player.set_faction(previous_factions)
	return ..()

/datum/component/heretic_sacrifice
	var/datum/weakref/domain_ref
	var/points_value = 1

/datum/component/heretic_sacrifice/Initialize(datum/lazy_template/virtual_domain/heretic_hunt/domain, points_value = 1)
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE

	domain_ref = WEAKREF(domain)
	src.points_value = points_value
	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))

/datum/component/heretic_sacrifice/proc/on_moved(datum/source)
	SIGNAL_HANDLER

	if(QDELETED(src) || QDELETED(parent))
		return

	var/mob/living/carbon/human/body = parent
	var/turf/body_turf = get_turf(body)
	if(isnull(body_turf))
		return

	var/obj/effect/heretic_rune/big/rune = locate(/obj/effect/heretic_rune/big) in body_turf
	if(isnull(rune))
		return

	var/datum/lazy_template/virtual_domain/heretic_hunt/domain = domain_ref?.resolve()
	if(domain)
		domain.add_points(points_value)

	body.balloon_alert_to_viewers("жертва принята")
	rune.visible_message(span_notice("Руна вспыхивает, принимая жертву."))
	playsound(rune, 'sound/magic/CastSummon.ogg', 50, TRUE, extrarange = SILENCED_SOUND_EXTRARANGE)
	qdel(src)
	body.gib()

// Виртуальные сущности не могут входить в защищённые зоны.
/datum/component/virtual_entity
	COOLDOWN_DECLARE(OOB_cooldown)

/datum/component/virtual_entity/Initialize(obj/machinery/quantum_server)
	if(isnull(quantum_server))
		return COMPONENT_INCOMPATIBLE

	if(quantum_server.obj_flags & EMAGGED)
		jailbreak_mobs()
		return COMPONENT_INCOMPATIBLE

	var/atom/movable/movable_parent = parent
	var/area/current_area = get_area(movable_parent)
	if(current_area && (current_area.area_flags & VIRTUAL_SAFE_AREA))
		var/turf/destination = get_nearest_non_safe_turf(get_turf(movable_parent))
		if(destination)
			movable_parent.forceMove(destination)

	RegisterSignal(parent, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(on_parent_pre_move))
	RegisterSignal(quantum_server, COMSIG_ATOM_EMAG_ACT, PROC_REF(on_emagged))

/datum/component/virtual_entity/proc/jailbreak_mobs()
	to_chat(parent, span_bolddanger("Вы на миг вздрагиваете, ощущая небывалую ясность."))
	to_chat(parent, span_notice("Вы можете отправиться <i>куда угодно</i> и делать <i>что угодно</i>! Можете прямо сейчас покинуть эту симуляцию, если захотите!"))
	to_chat(parent, span_danger("Но учтите: квантовая запутанность помешает любым прошлым жизням."))
	to_chat(parent, span_notice("У вас будет только один шанс устроить вспышку, и пути назад не будет."))

/datum/component/virtual_entity/proc/on_emagged(datum/source)
	SIGNAL_HANDLER

	jailbreak_mobs()
	qdel(src)

/datum/component/virtual_entity/proc/on_parent_pre_move(atom/movable/source, atom/new_location)
	SIGNAL_HANDLER

	var/area/location_area = get_area(new_location)
	if(!location_area)
		stack_trace("Виртуальная сущность попала в локацию без зоны!")
		return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

	if(location_area.area_flags & VIRTUAL_SAFE_AREA)
		source.balloon_alert(source, "за границами домена!")
		COOLDOWN_START(src, OOB_cooldown, 2 SECONDS)
		return COMPONENT_MOVABLE_BLOCK_PRE_MOVE
