#define BORG_LAW_SYNC_WINDOW (60 SECONDS)

/mob/living/silicon/robot
	var/waiting_for_initial_ai = FALSE
	var/law_sync_deadline

/mob/living/silicon/robot/proc/connect_job_cyborg()
	if(QDELETED(src) || !waiting_for_initial_ai || connected_ai || stat == DEAD || shell || emagged || scrambledcodes || wires.is_cut(WIRE_AI))
		return
	var/mob/living/silicon/ai/core = select_active_ai_with_fewest_borgs()
	if(!core)
		return
	// Привязка и обмен снимками работают независимо от протокола LawSync.
	lawupdate = FALSE
	set_connected_ai(core)
	picturesync()
	to_chat(src, span_notice("Установлена связь с ИИ [core]. До подтверждения синхронизации действуют ваши законы."))
	law_sync_deadline = world.time + BORG_LAW_SYNC_WINDOW
	var/mob/recipient = core.deployed_shell || core
	var/borg_name = html_encode(name)
	if(recipient == core)
		borg_name = "<a href='?src=[REF(core)];track=[url_encode(name)]'>[borg_name]</a>"
	var/sync_link = "<a href='?src=[REF(src)];initial_laws=sync'>Синхронизировать</a>"
	var/keep_link = "<a href='?src=[REF(src)];initial_laws=keep'>Оставить текущие</a>"
	to_chat(recipient, span_notice("Подключён киборг <b>[borg_name]</b>. Синхронизировать его законы с вашими? Если вы не ответите за 60 секунд, киборг сохранит свои законы.<br>[sync_link] | [keep_link]"))

/mob/living/silicon/robot/proc/answer_law_sync(mob/user, choice)
	var/mob/living/silicon/ai/core = connected_ai
	if(QDELETED(core) || !user?.client || (user != core && user != core.deployed_shell) || user.incapacitated())
		return
	if(!law_sync_deadline || world.time >= law_sync_deadline)
		to_chat(user, span_warning("Запрос синхронизации законов [src] уже закрыт."))
		return
	if(choice != "sync" && choice != "keep")
		return
	if(core.stat != CONSCIOUS || core.control_disabled || !core.laws || stat == DEAD || shell || emagged || scrambledcodes || lawupdate || wires.is_cut(WIRE_AI) || wires.is_cut(WIRE_LAWSYNC))
		to_chat(user, span_warning("Синхронизация законов [src] недоступна."))
		return
	// Без подтверждения LawSync остаётся выключенным, поэтому таймер для отката не нужен.
	law_sync_deadline = null
	if(choice == "keep")
		to_chat(user, span_notice("Киборг [src] сохранил свои законы."))
		to_chat(src, span_notice("ИИ [core] оставил ваши законы без изменений."))
		return
	lawupdate = TRUE
	lawsync(TRUE)
	to_chat(user, span_notice("Синхронизация законов с киборгом [src] включена."))

#undef BORG_LAW_SYNC_WINDOW

// (FILE EDIT) Pe4henika bluemoon 01.03.2026
/mob/living/silicon/robot/verb/cmd_show_laws()
	set category = "Robot Commands"
	set name = "Show Laws"

	if(usr.stat == DEAD)
		return //won't work if dead
	show_laws()

/mob/living/silicon/robot/show_laws(everyone = 0)
	laws_sanity_check()
	var/who = everyone ? world : src

	if(lawupdate && connected_ai)
		if(connected_ai.stat || connected_ai.control_disabled)
			to_chat(src, "<b>AI signal lost, unable to sync laws.</b>")
		else
			lawsync(FALSE)
	else if(lawupdate && !connected_ai)
		to_chat(src, "<b>No AI selected to sync laws with, disabling lawsync protocol.</b>")
		lawupdate = 0

	laws.show_laws(who)
	if (shell) //AI shell
		to_chat(who, "<b>Remember, you are an AI remotely controlling your shell, other AIs can be ignored.</b>")
	else if (connected_ai)
		to_chat(who, "<b>Remember, [connected_ai.name] is your master, other AIs can be ignored.</b>")
	else if (emagged)
		to_chat(who, "<b>Remember, you are not required to listen to the AI.</b>")
	else
		to_chat(who, "<b>Remember, you are not bound to any AI, you are not required to listen to them.</b>")

/mob/living/silicon/robot/proc/lawsync(announce = FALSE)
	laws_sanity_check()
	var/datum/ai_laws/master = connected_ai ? connected_ai.laws : null
	if (!master)
		return
	var/obj/item/borg/upgrade/ion_shield/remote_guard = get_ion_shield()
	if(remote_guard?.remote_storm_active && remote_guard.protected_ai == connected_ai)
		// The AI is still mutating its laws in the same ion-storm event.
		// Do not accept intermediate changes from remove_law/post_lawchange.
		return

	// Оптимизированное копирование законов
	laws.devillaws = master.devillaws.Copy()
	var/obj/item/borg/upgrade/ion_shield/ion_shield = remote_guard
	if(ion_shield)
		// Preserve local ion laws; do NOT import ion laws from the connected AI.
		// This also applies to later explicit / implicit AI law synchronization.
		ion_shield.reject_remote_ion_laws(src, connected_ai, master.ion)
	else
		laws.ion = master.ion.Copy()
	laws.hacked = master.hacked.Copy()
	laws.zeroth = master.zeroth_borg ? master.zeroth_borg : master.zeroth
	laws.inherent = master.inherent.Copy()
	laws.supplied = master.supplied.Copy()
	if(ion_shield)
		if(ion_shield.protected_ai && ion_shield.protected_ai != connected_ai)
			ion_shield.reset_remote_storm_snapshot()
		else if(ion_shield.protected_ai == connected_ai && islist(ion_shield.safe_inherent))
			ion_shield.sync_protected_ai_laws(src, master)
		// Never blindly delete by string: an identical law might have been
		// legitimately present before the storm. The clean snapshot decides.


	picturesync()

	if(announce)
		post_lawchange(TRUE)
