/**
 * Временное тело: хранит ссылки на прежние разум и тело,
 * чтобы вернуть игрока обратно после удаления этого тела.
 */
/datum/component/temporary_body
	/// Прежний разум, в который вернёмся при удалении родителя.
	var/datum/weakref/old_mind_ref
	/// Прежнее тело, в которое вернёмся при удалении родителя.
	var/datum/weakref/old_body_ref
	/// Возвращать разум при смерти родителя.
	var/delete_on_death = FALSE

/datum/component/temporary_body/Initialize(datum/mind/old_mind, mob/living/old_body, delete_on_death = FALSE)
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE
	src.old_mind_ref = WEAKREF(old_mind)
	if(istype(old_body))
		ADD_TRAIT(old_body, TRAIT_MIND_TEMPORARILY_GONE, REF(src))
		src.old_body_ref = WEAKREF(old_body)
	src.delete_on_death = delete_on_death

/datum/component/temporary_body/RegisterWithParent()
	RegisterSignal(parent, COMSIG_QDELETING, PROC_REF(on_parent_destroy))

	if(delete_on_death)
		RegisterSignal(parent, COMSIG_LIVING_DEATH, PROC_REF(on_parent_destroy))

/datum/component/temporary_body/UnregisterFromParent()
	UnregisterSignal(parent, COMSIG_QDELETING)
	if(delete_on_death)
		UnregisterSignal(parent, COMSIG_LIVING_DEATH)

/**
 * Возвращает разум в прежнее тело.
 * Если прежнее тело живо — принудительно переносит в него,
 * иначе оставляет игрока призраком.
 */
/datum/component/temporary_body/proc/on_parent_destroy()
	SIGNAL_HANDLER
	var/datum/mind/old_mind = old_mind_ref?.resolve()
	var/mob/living/old_body = old_body_ref?.resolve() || old_mind?.current
	if(QDELETED(old_body))
		old_body = null
	// Death and deletion may both signal this component. Return the player once.
	old_mind_ref = null
	old_body_ref = null
	if(old_body)
		REMOVE_TRAIT(old_body, TRAIT_MIND_TEMPORARILY_GONE, REF(src))

	if(!old_mind)
		return

	var/mob/living/living_parent = parent
	var/mob/dead/observer/ghost = living_parent.ghostize()
	if(!ghost)
		ghost = living_parent.get_ghost()
	if(!ghost)
		CRASH("[src], принадлежащий [parent], не смог найти призрака для возвращения в тело!")
	ghost.mind = old_mind
	if(old_body && !QDELETED(old_body) && old_body.stat != DEAD)
		old_mind.transfer_to(old_body, force_key_move = TRUE)
	else
		old_mind.set_current(old_body)

	old_mind = null
	old_body = null
