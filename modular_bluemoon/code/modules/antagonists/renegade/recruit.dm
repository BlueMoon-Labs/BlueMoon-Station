// InteQ Recruit из PR #4659: перк вербовки в аплинке ренегата и роль новобранца.
// Один оффер на ckey за раунд; цель сама подтверждает вступление через tgui_alert.

GLOBAL_VAR_INIT(renegade_recruitment_offer_round, -1)
GLOBAL_LIST_EMPTY(renegade_recruitment_offer_ckeys)
GLOBAL_LIST_EMPTY(renegade_recruit_portrait_cache)

/proc/get_renegade_recruit_portrait(mob/living/carbon/human/candidate)
	var/cache_key = REF(candidate)
	if(GLOB.renegade_recruit_portrait_cache[cache_key])
		return GLOB.renegade_recruit_portrait_cache[cache_key]
	var/portrait
	if(length(candidate.dna?.headshot_links))
		portrait = sanitize_headshot_link(candidate.dna.headshot_links[1])
	if(!portrait)
		var/icon/portrait_icon = getFlatIcon(candidate, defdir = SOUTH, no_anim = TRUE)
		var/portrait_data = icon2base64(portrait_icon)
		if(portrait_data)
			portrait = "data:image/png;base64,[portrait_data]"
	if(portrait)
		GLOB.renegade_recruit_portrait_cache[cache_key] = portrait
	return portrait

/proc/renegade_reset_recruitment_offers_if_needed()
	var/round_id = SSticker?.round_start_time
	if(!round_id || GLOB.renegade_recruitment_offer_round == round_id)
		return
	GLOB.renegade_recruitment_offer_round = round_id
	GLOB.renegade_recruitment_offer_ckeys.Cut()

/proc/renegade_recruitment_offer_used(recruiter_ckey)
	if(!recruiter_ckey || !SSticker?.round_start_time)
		return FALSE
	renegade_reset_recruitment_offers_if_needed()
	return recruiter_ckey in GLOB.renegade_recruitment_offer_ckeys

/proc/mark_renegade_recruitment_offer(recruiter_ckey)
	if(!recruiter_ckey || !SSticker?.round_start_time)
		return
	renegade_reset_recruitment_offers_if_needed()
	GLOB.renegade_recruitment_offer_ckeys += recruiter_ckey

/// Список должностей, которые режим трейторов считает защищёнными (как в PR #4659).
/proc/renegade_traitor_mode_protected_jobs()
	var/datum/game_mode/traitor/traitor_mode = new
	. = traitor_mode.restricted_jobs.Copy()
	if(CONFIG_GET(flag/protect_roles_from_antagonist))
		. += traitor_mode.protected_jobs
		var/datum/dynamic_ruleset/midround/autotraitor/traitor_ruleset = new
		. += traitor_ruleset.protected_roles
		qdel(traitor_ruleset)
	if(CONFIG_GET(flag/protect_assistant_from_antagonist))
		. += "Assistant"
	qdel(traitor_mode)

/proc/renegade_candidate_is_protected(datum/mind/candidate_mind, list/protected_jobs)
	if(!candidate_mind)
		return TRUE
	var/mob/living/current = candidate_mind.current
	if(!current || jobban_isbanned(current, ROLE_TRAITOR) || jobban_isbanned(current, ROLE_INTEQ))
		return TRUE
	if((candidate_mind.assigned_role in GLOB.command_positions) || (candidate_mind.assigned_role in GLOB.security_positions))
		return TRUE
	if((candidate_mind.assigned_role in protected_jobs) || candidate_mind.unconvertable || candidate_mind.is_ghost_role())
		return TRUE
	return HAS_TRAIT(current, TRAIT_MINDSHIELD)

/datum/component/uplink/renegade/proc/has_perk(perk_name)
	if(perk_name == "crew_recruit")
		return reputation >= RENEGADE_RECRUIT_REPUTATION
	return FALSE

/datum/component/uplink/renegade/proc/recruitment_offer_used()
	var/datum/mind/owner_mind = resolve_mind()
	if(!owner_mind?.key)
		return FALSE
	return renegade_recruitment_offer_used(ckey(owner_mind.key))

/datum/component/uplink/renegade/proc/get_recruit_candidates(mob/living/user)
	if(!has_perk("crew_recruit"))
		return list()
	var/list/nearby_candidates = list()
	if(user?.client)
		for(var/mob/living/carbon/human/nearby_candidate in view(user.client.view, user))
			nearby_candidates[nearby_candidate] = TRUE
	var/list/protected_jobs = renegade_traitor_mode_protected_jobs()
	var/list/candidates = list()
	var/list/current_candidate_refs = list()
	for(var/mob/living/carbon/human/candidate as anything in GLOB.human_list)
		if(QDELETED(candidate) || candidate.stat == DEAD || !candidate.mind || !candidate.client)
			continue
		if(LAZYLEN(candidate.mind.antag_datums) || renegade_candidate_is_protected(candidate.mind, protected_jobs))
			continue
		if(QDELETED(candidate) || candidate.stat == DEAD || !candidate.client || !candidate.mind || LAZYLEN(candidate.mind.antag_datums))
			continue
		var/datum/job/candidate_job = candidate.mind.assigned_role ? SSjob.GetJob(candidate.mind.assigned_role) : null
		var/portrait = get_renegade_recruit_portrait(candidate)
		current_candidate_refs += REF(candidate)
		candidates += list(list(
			"ref" = REF(candidate),
			"name" = candidate.real_name,
			"role" = candidate_job?.title || candidate.mind.assigned_role || "экипаж",
			"nearby" = !!nearby_candidates[candidate],
			"portrait" = portrait,
		))
	for(var/cache_key, cached_portrait in GLOB.renegade_recruit_portrait_cache.Copy())
		if(isnull(cached_portrait) || !(cache_key in current_candidate_refs))
			GLOB.renegade_recruit_portrait_cache -= cache_key
	return candidates

/datum/component/uplink/renegade/proc/recruit_crew(mob/living/user, target_ref)
	if(!has_perk("crew_recruit"))
		return FALSE
	var/datum/mind/owner_mind = resolve_mind()
	var/mob/living/owner_mob = owner_mind?.current
	if(!owner_mind || !user || user.mind != owner_mind || owner_mob != user)
		return FALSE
	var/recruiter_ckey = owner_mind.key ? ckey(owner_mind.key) : null
	if(!recruiter_ckey || !user.ckey || ckey(user.ckey) != recruiter_ckey)
		return FALSE
	if(renegade_recruitment_offer_used(recruiter_ckey))
		to_chat(user, span_warning("Предложение о вербовке уже отправлено в этом раунде."))
		return FALSE
	if(!istext(target_ref))
		return FALSE
	var/mob/living/carbon/human/target = locate(target_ref)
	if(!ishuman(target) || QDELETED(target) || target == user || target.stat == DEAD || !target.client || !target.mind || LAZYLEN(target.mind.antag_datums))
		return FALSE
	var/list/protected_jobs = renegade_traitor_mode_protected_jobs()
	if(renegade_candidate_is_protected(target.mind, protected_jobs))
		return FALSE
	if(renegade_recruitment_offer_used(recruiter_ckey))
		to_chat(user, span_warning("Предложение о вербовке уже отправлено в этом раунде."))
		return FALSE
	INVOKE_ASYNC(src, PROC_REF(offer_recruitment), user, target)
	return TRUE

/datum/component/uplink/renegade/proc/offer_recruitment(mob/living/user, mob/living/carbon/human/target)
	var/datum/mind/recruiter_mind = resolve_mind()
	if(QDELETED(src) || QDELETED(user) || QDELETED(target) || !recruiter_mind || recruiter_mind.current != user || user.mind != recruiter_mind || user.stat == DEAD || !user.client || !recruiter_mind.has_antag_datum(/datum/antagonist/renegade) || !has_perk("crew_recruit"))
		return
	var/datum/mind/invitee_mind = target.mind
	var/invitee_ckey = target.ckey ? ckey(target.ckey) : null
	if(!resolve_mind() || !invitee_mind || QDELETED(invitee_mind) || invitee_mind.current != target || !invitee_ckey || !target.client || target.stat == DEAD || LAZYLEN(invitee_mind.antag_datums))
		return
	var/list/protected_jobs = renegade_traitor_mode_protected_jobs()
	if(renegade_candidate_is_protected(invitee_mind, protected_jobs))
		return
	if(renegade_recruitment_offer_used(ckey(recruiter_mind.key)))
		return
	mark_renegade_recruitment_offer(ckey(recruiter_mind.key))
	to_chat(target, span_warning("Оперативник InteQ [user.real_name] предлагает вам скрытое сотрудничество."))
	if(tgui_alert(target, "Принять предложение оперативника InteQ [user.real_name]?", "Канал InteQ", list("Принять", "Отказаться")) != "Принять")
		return
	if(QDELETED(src) || QDELETED(user) || QDELETED(target) || resolve_mind() != recruiter_mind || recruiter_mind.current != user || user.mind != recruiter_mind || user.stat == DEAD || !user.client || !recruiter_mind.has_antag_datum(/datum/antagonist/renegade) || !has_perk("crew_recruit") || target.mind != invitee_mind || QDELETED(invitee_mind) || invitee_mind.current != target || !target.client || ckey(target.ckey) != invitee_ckey || ckey(invitee_mind.key) != invitee_ckey || target.stat == DEAD || LAZYLEN(invitee_mind.antag_datums) || renegade_candidate_is_protected(invitee_mind, protected_jobs))
		return
	var/datum/antagonist/inteq_recruit/recruited_agent = new
	recruited_agent.recruiter_ref = WEAKREF(recruiter_mind)
	if(recruited_agent.is_banned(target))
		qdel(recruited_agent)
		if(!QDELETED(target))
			to_chat(target, span_warning("Вы не можете принять роль InteQ из-за действующего запрета."))
		return
	if(!recruited_agent.can_be_owned(invitee_mind))
		qdel(recruited_agent)
		return
	if(QDELETED(src) || QDELETED(user) || QDELETED(target) || resolve_mind() != recruiter_mind || recruiter_mind.current != user || user.mind != recruiter_mind || user.stat == DEAD || !user.client || !recruiter_mind.has_antag_datum(/datum/antagonist/renegade) || !has_perk("crew_recruit") || target.mind != invitee_mind || QDELETED(invitee_mind) || invitee_mind.current != target || !target.client || ckey(target.ckey) != invitee_ckey || ckey(invitee_mind.key) != invitee_ckey || target.stat == DEAD || LAZYLEN(invitee_mind.antag_datums))
		qdel(recruited_agent)
		return
	recruited_agent = invitee_mind.add_antag_datum(recruited_agent)
	if(!recruited_agent)
		return
	var/datum/antagonist/renegade/recruiter_antag = recruiter_mind?.has_antag_datum(/datum/antagonist/renegade)
	if(recruiter_antag)
		recruiter_antag.recruited_agents++
		// Досье читает сохранённый флаг цели, а не результат проверки в конце раунда.
		for(var/datum/objective/renegade/recruit_agent/objective in recruiter_antag.objectives)
			objective.completed = objective.check_completion()
		SStgui.update_uis(recruiter_antag)
	if(user && !QDELETED(user))
		to_chat(user, span_notice("Контакт [target.real_name] принял предложение InteQ."))

/datum/antagonist/inteq_recruit
	name = "InteQ Recruit"
	roundend_category = "InteQ Recruits"
	job_rank = ROLE_INTEQ
	var/datum/component/uplink/uplink
	var/datum/weakref/recruiter_ref
	var/recruit_created_uplink = FALSE

/datum/antagonist/inteq_recruit/can_be_owned(datum/mind/new_owner)
	. = ..()
	if(!.)
		return FALSE
	var/datum/mind/candidate_mind = new_owner || owner
	var/mob/living/carbon/human/candidate = candidate_mind?.current
	if(!ishuman(candidate) || QDELETED(candidate) || candidate.stat == DEAD || !candidate.client)
		return FALSE
	if(renegade_candidate_is_protected(candidate_mind, renegade_traitor_mode_protected_jobs()))
		return FALSE
	if(QDELETED(candidate) || candidate_mind.current != candidate || candidate.stat == DEAD || !candidate.client || LAZYLEN(candidate_mind.antag_datums))
		return FALSE
	var/datum/mind/recruiter_mind = recruiter_ref?.resolve()
	if(recruiter_mind && (!recruiter_mind.current || recruiter_mind.current.stat == DEAD || !recruiter_mind.current.client || !recruiter_mind.has_antag_datum(/datum/antagonist/renegade)))
		return FALSE
	return TRUE

/datum/antagonist/inteq_recruit/on_gain()
	owner.special_role = job_rank
	if(ishuman(owner.current))
		var/mob/living/carbon/human/recruit = owner.current
		var/list/preexisting_uplinks = list()
		for(var/obj/item/item as anything in owner.current.GetAllContents())
			var/datum/component/uplink/existing_uplink = item.GetComponent(/datum/component/uplink)
			if(existing_uplink)
				preexisting_uplinks |= existing_uplink
		for(var/obj/item/implant/implant as anything in recruit.implants)
			var/datum/component/uplink/existing_uplink = implant.GetComponent(/datum/component/uplink)
			if(existing_uplink)
				preexisting_uplinks |= existing_uplink
		// Начисляем бюджет после выдачи, чтобы слияние имплантов не дублировало CR.
		var/atom/movable/uplink_holder = owner.equip_traitor(TRUE, src, 0)
		if(!QDELETED(uplink_holder) && !istype(uplink_holder, /obj/item/implant/uplink/renegade))
			uplink = uplink_holder.GetComponent(/datum/component/uplink)
		else
			for(var/obj/item/implant/implant as anything in recruit.implants)
				var/datum/component/uplink/implant_uplink = implant.GetComponent(/datum/component/uplink)
				if(!implant_uplink || istype(implant_uplink, /datum/component/uplink/renegade))
					continue
				uplink = implant_uplink
				break
		if(!uplink)
			for(var/obj/item/item as anything in recruit.GetAllContents())
				var/datum/component/uplink/item_uplink = item.GetComponent(/datum/component/uplink)
				if(!item_uplink || istype(item_uplink, /datum/component/uplink/renegade))
					continue
				uplink = item_uplink
				break
		if(uplink)
			recruit_created_uplink = !(uplink in preexisting_uplinks)
			uplink.telecrystals += RENEGADE_RECRUIT_START_TC
			uplink.uplink_flag = UPLINK_TRAITORS
			uplink.allow_restricted = FALSE
			uplink.update_items()
	var/datum/objective/renegade_recruit_support/support_objective = new
	support_objective.owner = owner
	var/datum/mind/recruiter_mind = recruiter_ref?.resolve()
	var/recruiter_name = recruiter_mind?.current?.real_name || recruiter_mind?.name || "неизвестному оперативнику"
	support_objective.explanation_text = "Ролевая задача: помогайте оперативнику InteQ [recruiter_name] выполнять его цели."
	objectives += support_objective
	return ..()

/datum/antagonist/inteq_recruit/greet()
	if(!owner?.current)
		return
	var/datum/mind/recruiter_mind = recruiter_ref?.resolve()
	var/recruiter_name = recruiter_mind?.current?.real_name || recruiter_mind?.name || "неизвестному оперативнику"
	to_chat(owner.current, span_notice("Вы завербованы оперативником InteQ [recruiter_name]. Скрытый аплинк активируется штатным способом и содержит [RENEGADE_RECRUIT_START_TC] CR. Помогайте нанимателю выполнять цели; отдельные репутация и досье вам недоступны."))
	owner.announce_objectives()

/datum/antagonist/inteq_recruit/on_removal()
	var/another_antag_uses_job_rank = FALSE
	if(owner?.special_role == job_rank)
		for(var/datum/antagonist/other_antag as anything in owner.antag_datums)
			if(other_antag != src && other_antag.job_rank == job_rank)
				another_antag_uses_job_rank = TRUE
				break
	if(owner?.special_role == job_rank && !another_antag_uses_job_rank)
		owner.special_role = null
	if(recruit_created_uplink && uplink && !QDELETED(uplink))
		var/atom/uplink_parent = uplink.parent
		if(istype(uplink_parent, /obj/item/implant))
			qdel(uplink_parent)
		else
			qdel(uplink)
	uplink = null
	recruit_created_uplink = FALSE
	recruiter_ref = null
	return ..()

/datum/objective/renegade_recruit_support
	name = "recruit_support"
	completable = FALSE
	explanation_text = "Ролевая задача: помогайте своему нанимателю из InteQ выполнять его цели."
