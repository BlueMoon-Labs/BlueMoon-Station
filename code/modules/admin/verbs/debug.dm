/client/proc/Debug2()
	set category = "Debug.7) Testing"
	set name = "Debug-Game"
	if(!check_rights(R_DEBUG))
		return

	if(GLOB.Debug2)
		GLOB.Debug2 = 0
		message_admins("[key_name(src)] toggled debugging off.")
		log_admin("[key_name(src)] toggled debugging off.")
	else
		GLOB.Debug2 = 1
		message_admins("[key_name(src)] toggled debugging on.")
		log_admin("[key_name(src)] toggled debugging on.")

	SSblackbox.record_feedback("tally", "admin_verb", 1, "Toggle Debug Two") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/toggle_ntnet_debug()
	set category = "Debug.7) Testing"
	set name = "Toggle NTNet Global Signal"
	if(!check_rights(R_DEBUG))
		return

	SSnetworks.ntnet_debug_global_signal = !SSnetworks.ntnet_debug_global_signal
	var/state = SSnetworks.ntnet_debug_global_signal ? "ON" : "OFF"
	message_admins("[key_name(src)] toggled NTNet global debug signal [state].")
	log_admin("[key_name(src)] toggled NTNet global debug signal [state].")
	to_chat(src, span_notice("NTNet global debug signal: [state]."))
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Toggle NTNet Global Signal")

/client/proc/allow_browser_inspect()
	set category = "Debug.2) Info"
	set name = "Allow Browser Inspect"
	if(!check_rights(R_DEBUG))
		return

	if(byond_version < 516)
		to_chat(src, span_warning("Эта функция доступна только на BYOND 516 и выше!"))
		return

	to_chat(src, span_notice("Теперь вы можете использовать инспектор браузера через правый клик."))
	winset(src, null, "browser-options=+devtools")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Allow Browser Inspect") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/Cell()
	set category = "Debug.9) Debug Verbs"
	set name = "Air Status in Location"
	if(!mob)
		return
	var/turf/T = get_turf(mob)
	if(!isturf(T))
		return
	show_air_status_to(T, usr)
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Air Status In Location") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/cmd_admin_robotize(mob/M = null)
	set category = "Admin.Fun"
	set name = "Make Robot"
	if(isnull(M))
		if(!check_rights(0))
			return
		var/datum/admins/target_holder = holder
		M = tgui_input_list(src, "Выберите моба.", "Превращение в киборга", GLOB.mob_list)
		if(QDELETED(M) || !target_holder?.can_continue_admin_action(src, 0))
			return

	if(!SSticker.HasRoundStarted())
		tgui_alert(usr, "Дождитесь начала игры.", null, list("Ok"))
		return
	if(ishuman(M))
		log_admin("[key_name(src)] has robotized [M.key].")
		var/mob/living/carbon/human/H = M
		spawn(0)
			H.Robotize()

	else
		tgui_alert(usr, "Недопустимый моб.", null, list("Ok"))

/client/proc/cmd_admin_blobize(mob/M = null)
	set category = "Admin.Fun"
	set name = "Make Blob"
	if(isnull(M))
		if(!check_rights(0))
			return
		var/datum/admins/target_holder = holder
		M = tgui_input_list(src, "Выберите моба.", "Превращение в блоба", GLOB.mob_list)
		if(QDELETED(M) || !target_holder?.can_continue_admin_action(src, 0))
			return

	if(!SSticker.HasRoundStarted())
		tgui_alert(usr, "Дождитесь начала игры.", null, list("Ok"))
		return
	if(ishuman(M))
		log_admin("[key_name(src)] has blobized [M.key].")
		var/mob/living/carbon/human/H = M
		H.become_overmind()
	else
		tgui_alert(usr, "Недопустимый моб.", null, list("Ok"))


/client/proc/cmd_admin_animalize(mob/M = null)
	set category = "Admin.Fun"
	set name = "Make Simple Animal"
	if(isnull(M))
		if(!check_rights(0))
			return
		var/datum/admins/target_holder = holder
		M = tgui_input_list(src, "Выберите моба.", "Превращение в животное", GLOB.mob_list)
		if(QDELETED(M) || !target_holder?.can_continue_admin_action(src, 0))
			return

	if(!SSticker.HasRoundStarted())
		tgui_alert(usr, "Дождитесь начала игры.", null, list("Ok"))
		return

	if(!M)
		tgui_alert(usr, "Этот моб больше не существует. Закройте панель и попробуйте снова.", null, list("Ok"))
		return

	if(isnewplayer(M))
		tgui_alert(usr, "Нельзя выбрать моба из лобби (new_player).", null, list("Ok"))
		return

	log_admin("[key_name(src)] has animalized [M.key].")
	spawn(0)
		M.Animalize()


/client/proc/makepAI(turf/T in GLOB.mob_list)
	set category = "Admin.Fun"
	set name = "Make pAI"
	set desc = "Укажите место для создания устройства пИИ, затем имя игрока, который будет им управлять."

	if(!check_rights(0))
		return FALSE
	var/datum/admins/action_holder = holder
	var/list/available = list()
	for(var/mob/C in GLOB.mob_list)
		if(C.key)
			available.Add(C)
	var/mob/choice = tgui_input_list(usr, "Выберите игрока для роли пИИ.", "Создание пИИ", available)
	if(QDELETED(choice) || !choice.client || !action_holder?.can_continue_admin_action(src, 0))
		return FALSE
	var/client/target_client = choice.client
	if(!isobserver(choice))
		var/confirm = tgui_input_list(usr, "Игрок [choice.key] сейчас не призрак. Извлечь его из текущего тела и поместить в пИИ?", "Подтверждение создания пИИ", list("Yes", "No"), "No", localize = TRUE)
		if(confirm != "Yes")
			return FALSE
	if(QDELETED(choice) || choice.client != target_client || !action_holder?.can_continue_admin_action(src, 0))
		return FALSE
	var/pai_name = tgui_input_text(choice, "Введите имя своего пИИ:", "Имя пИИ", "Personal AI", trim_input = FALSE)
	if(isnull(pai_name) || QDELETED(choice) || choice.client != target_client || QDELETED(T) || !action_holder?.can_continue_admin_action(src, 0))
		return FALSE
	var/obj/item/paicard/card = new(T)
	var/mob/living/silicon/pai/pai = new(card)
	pai.name = pai_name
	pai.real_name = pai.name
	choice.transfer_ckey(pai)
	card.setPersonality(pai)
	for(var/datum/paiCandidate/candidate in SSpai.candidates)
		if(candidate.key == pai.key) // после transfer_ckey() ключ уже на pAI, а призрак мог быть уничтожен
			SSpai.candidates.Remove(candidate)
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Make pAI") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/cmd_admin_alienize(mob/M = null)
	set category = "Admin.Fun"
	set name = "Make Alien"
	if(isnull(M))
		if(!check_rights(0))
			return
		var/datum/admins/target_holder = holder
		M = tgui_input_list(src, "Выберите моба.", "Превращение в ксеноморфа", GLOB.mob_list)
		if(QDELETED(M) || !target_holder?.can_continue_admin_action(src, 0))
			return

	if(!SSticker.HasRoundStarted())
		tgui_alert(usr, "Дождитесь начала игры.", null, list("Ok"))
		return
	if(ishuman(M))
		INVOKE_ASYNC(M, TYPE_PROC_REF(/mob/living/carbon/human, Alienize))
		SSblackbox.record_feedback("tally", "admin_verb", 1, "Make Alien") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
		log_admin("[key_name(usr)] made [key_name(M)] into an alien at [AREACOORD(M)].")
		message_admins("<span class='adminnotice'>[key_name_admin(usr)] made [ADMIN_LOOKUPFLW(M)] into an alien.</span>")
	else
		tgui_alert(usr, "Недопустимый моб.", null, list("Ok"))

/client/proc/cmd_admin_slimeize(mob/M = null)
	set category = "Admin.Fun"
	set name = "Make slime"
	if(isnull(M))
		if(!check_rights(0))
			return
		var/datum/admins/target_holder = holder
		M = tgui_input_list(src, "Выберите моба.", "Превращение в слайма", GLOB.mob_list)
		if(QDELETED(M) || !target_holder?.can_continue_admin_action(src, 0))
			return

	if(!SSticker.HasRoundStarted())
		tgui_alert(usr, "Дождитесь начала игры.", null, list("Ok"))
		return
	if(ishuman(M))
		INVOKE_ASYNC(M, TYPE_PROC_REF(/mob/living/carbon/human, slimeize))
		SSblackbox.record_feedback("tally", "admin_verb", 1, "Make Slime") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
		log_admin("[key_name(usr)] made [key_name(M)] into a slime at [AREACOORD(M)].")
		message_admins("<span class='adminnotice'>[key_name_admin(usr)] made [ADMIN_LOOKUPFLW(M)] into a slime.</span>")
	else
		tgui_alert(usr, "Недопустимый моб.", null, list("Ok"))

//TODO: merge the vievars version into this or something maybe mayhaps
/client/proc/cmd_debug_del_all(object = null)
	set category = "Debug.8) Misc"
	set name = "Del-All"

	if(!check_rights(R_DEBUG | R_SERVER))
		return
	var/datum/admins/action_holder = holder
	if(isnull(object))
		object = tgui_input_text(src, "Укажите фильтр типов; пустая строка покажет все типы.", "Удаление всех экземпляров", trim_input = FALSE)
	if(isnull(object) || !action_holder?.can_continue_admin_action(src, R_DEBUG | R_SERVER))
		return

	var/list/matches = get_fancy_list_of_atom_types()
	if (!isnull(object) && object!="")
		matches = filter_fancy_list(matches, object)

	if(matches.len==0)
		return
	var/hsbitem = tgui_input_list(usr, "Выберите объект для удаления.", "Удаление", matches)
	if(!action_holder?.can_continue_admin_action(src, R_DEBUG | R_SERVER))
		return
	if(hsbitem)
		hsbitem = matches[hsbitem]
		var/counter = 0
		for(var/atom/O in world)
			if(istype(O, hsbitem))
				counter++
				qdel(O)
			CHECK_TICK
		log_admin("[key_name(src)] has deleted all ([counter]) instances of [hsbitem].")
		message_admins("[key_name_admin(src)] has deleted all ([counter]) instances of [hsbitem].")
		SSblackbox.record_feedback("tally", "admin_verb", 1, "Delete All") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!


/client/proc/cmd_debug_make_powernets()
	set category = "Debug.3) Fixing"
	set name = "Make Powernets"
	SSmachines.makepowernets()
	log_admin("[key_name(src)] has remade the powernet. makepowernets() called.")
	message_admins("[key_name_admin(src)] has remade the powernets. makepowernets() called.")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Make Powernets") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/cmd_admin_grantfullaccess(mob/M = null)
	set category = "Admin.Game"
	set name = "Grant Full Access"
	if(isnull(M))
		if(!check_rights(0))
			return
		var/datum/admins/target_holder = holder
		M = tgui_input_list(src, "Выберите моба.", "Выдача полного доступа", GLOB.mob_list)
		if(QDELETED(M) || !target_holder?.can_continue_admin_action(src, 0))
			return

	if(!SSticker.HasRoundStarted())
		tgui_alert(usr, "Дождитесь начала игры.", null, list("Ok"))
		return
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		var/obj/item/worn = H.wear_id
		var/obj/item/card/id/id = null
		if(worn)
			id = worn.GetID()
		if(id)
			id.icon_state = "gold"
			id.access = get_all_accesses()+get_all_centcom_access()+get_all_syndicate_access()
		else
			id = new /obj/item/card/id/gold(H.loc)
			id.access = get_all_accesses()+get_all_centcom_access()+get_all_syndicate_access()
			id.registered_name = H.real_name
			id.assignment = "Captain"
			id.update_label()

			if(worn)
				if(istype(worn, /obj/item/modular_computer/pda))
					var/obj/item/modular_computer/pda/PDA = worn
					PDA.id = id
					id.forceMove(PDA)
				else if(istype(worn, /obj/item/storage/wallet))
					var/obj/item/storage/wallet/W = worn
					W.front_id = id
					id.forceMove(W)
					W.update_icon()
			else
				H.equip_to_slot(id,ITEM_SLOT_ID)

	else
		tgui_alert(usr, "Недопустимый моб.", null, list("Ok"))
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Grant Full Access") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
	log_admin("[key_name(src)] has granted [M.key] full access.")
	message_admins("<span class='adminnotice'>[key_name_admin(usr)] has granted [M.key] full access.</span>")

/client/proc/cmd_assume_direct_control(mob/M = null)
	set category = "Admin.Game"
	set name = "Assume direct control"
	set desc = "Прямое вмешательство"
	if(!check_rights(0))
		return
	var/datum/admins/action_holder = holder
	var/mob/action_mob = mob
	if(isnull(M))
		if(!check_rights(0))
			return
		var/datum/admins/target_holder = holder
		M = tgui_input_list(src, "Выберите моба.", "Получение управления", GLOB.mob_list)
		if(QDELETED(M) || !target_holder?.can_continue_admin_action(src, 0))
			return

	if(QDELETED(M))
		return
	var/client/target_client = M.client
	var/datum/mind/target_mind = M.mind
	if(M.ckey)
		if(tgui_alert(src, "Этим мобом управляет [M.key]. Забрать управление? Игрок [M.key] станет призраком.", "Получение управления", list("Да", "Нет")) != "Да")
			return
	if(QDELETED(M) || M.client != target_client || M.mind != target_mind || mob != action_mob || !action_holder?.can_continue_admin_action(src, 0))
		return
	if(M.ckey)
		var/mob/dead/observer/ghost = new/mob/dead/observer(get_turf(M), M)
		ghost.ckey = M.ckey
	message_admins("<span class='adminnotice'>[key_name_admin(usr)] assumed direct control of [M].</span>")
	log_admin("[key_name(usr)] assumed direct control of [M].")
	var/mob/adminmob = src.mob
	adminmob.transfer_ckey(M, send_signal = FALSE)
	if( isobserver(adminmob) )
		qdel(adminmob)
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Assume Direct Control") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/cmd_give_direct_control(mob/M = null)
	set category = "Admin.Game"
	set name = "Give direct control"
	if(!check_rights(0))
		return
	var/datum/admins/action_holder = holder
	if(isnull(M))
		if(!check_rights(0))
			return
		var/datum/admins/target_holder = holder
		M = tgui_input_list(src, "Выберите моба.", "Передача управления", GLOB.mob_list)
		if(QDELETED(M) || !target_holder?.can_continue_admin_action(src, 0))
			return

	if(QDELETED(M))
		return
	var/client/target_client = M.client
	var/datum/mind/target_mind = M.mind
	if(M.ckey)
		if(tgui_alert(src, "Этим мобом управляет [M.key]. Передать управление другому игроку? Игрок [M.key] станет призраком.", "Передача управления", list("Да", "Нет")) != "Да")
			return
	if(QDELETED(M) || M.client != target_client || M.mind != target_mind || !action_holder?.can_continue_admin_action(src, 0))
		return
	var/client/newkey = tgui_input_list(src, "Выберите игрока, которому передать управление.", "Новый игрок", sort_list(GLOB.clients))
	if(!newkey || QDELETED(M) || M.client != target_client || M.mind != target_mind || !action_holder?.can_continue_admin_action(src, 0))
		return
	var/mob/oldmob = newkey.mob
	if(QDELETED(oldmob) || oldmob == M)
		return
	var/delmob = isobserver(oldmob)
	if(!delmob)
		var/delete_choice = tgui_alert(src, "Удалить прежнего моба игрока [newkey]?", "Удаление прежнего тела", list("Да", "Нет"))
		if(isnull(delete_choice))
			return
		delmob = delete_choice == "Да"
	if(!newkey || QDELETED(oldmob) || newkey.mob != oldmob || QDELETED(M) || M.client != target_client || M.mind != target_mind || !action_holder?.can_continue_admin_action(src, 0))
		return
	if(M.ckey)
		M.ghostize(FALSE)
	M.ckey = newkey.key
	M.client?.init_verbs()
	if(delmob)
		qdel(oldmob)
	message_admins("<span class='adminnotice'>[key_name_admin(usr)] gave away direct control of [M] to [newkey].</span>")
	log_admin("[key_name(usr)] gave away direct control of [M] to [newkey].")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Give Direct Control") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/cmd_admin_test_atmos_controllers()
	set category = "Mapping"
	set name = "Test Atmos Monitoring Consoles"

	var/list/dat = list()

	if(SSticker.current_state == GAME_STATE_STARTUP)
		to_chat(usr, "Game still loading, please hold!")
		return

	message_admins("<span class='adminnotice'>[key_name_admin(usr)] used the Test Atmos Monitor debug command.</span>")
	log_admin("[key_name(usr)] used the Test Atmos Monitor debug command.")

	var/bad_shit = 0
	for(var/obj/machinery/computer/atmos_control/tank/console in GLOB.atmos_air_controllers)
		dat += "<h1>[console] at [AREACOORD(console)]:</h1><br>"
		if(console.input_tag == console.output_tag)
			dat += "Error: input_tag is the same as the output_tag, \"[console.input_tag]\"!<br>"
			bad_shit++
		if(!LAZYLEN(console.input_info))
			dat += "Failed to find a valid outlet injector as an input with the tag [console.input_tag].<br>"
			bad_shit++
		if(!LAZYLEN(console.output_info))
			dat += "Failed to find a valid siphon pump as an outlet with the tag [console.output_tag].<br>"
			bad_shit++
		if(!bad_shit)
			dat += "<B>STATUS:</B> NORMAL"
		else
			bad_shit = 0
		dat += "<br>"
		CHECK_TICK

	var/datum/browser/popup = new(usr, "testatmoscontroller", "Test Atmos Monitoring Consoles", 500, 750)
	popup.set_content(dat.Join())
	popup.open()

/client/proc/cmd_admin_areatest(on_station)
	set category = "Mapping"
	set name = "Test Areas"

	var/list/dat = list()
	var/list/areas_all = list()
	var/list/areas_with_APC = list()
	var/list/areas_with_multiple_APCs = list()
	var/list/sub_areas_APC = list()
	var/list/areas_with_air_alarm = list()
	var/list/sub_areas_air_alarm = list()
	var/list/areas_with_RC = list()
	var/list/areas_with_light = list()
	var/list/areas_with_LS = list()
	var/list/areas_with_intercom = list()
	var/list/areas_with_camera = list()
	var/list/station_areas_blacklist = typecacheof(list(/area/holodeck/rec_center, /area/shuttle, /area/engineering/supermatter, /area/science/test_area, /area/space, /area/solars, /area/mine, /area/ruin, /area/asteroid))

	if(SSticker.current_state == GAME_STATE_STARTUP)
		to_chat(usr, "Game still loading, please hold!", confidential = TRUE)
		return

	var/log_message
	if(on_station)
		dat += "<b>Only checking areas on station z-levels.</b><br><br>"
		log_message = "station z-levels"
	else
		log_message = "all z-levels"

	message_admins("<span class='adminnotice'>[key_name_admin(usr)] used the Test Areas debug command checking [log_message].</span>")
	log_admin("[key_name(usr)] used the Test Areas debug command checking [log_message].")

	for(var/area/A in world)
		if(on_station)
			var/list/area_turfs = get_area_turfs(A.type)
			if (!length(area_turfs))
				continue
			var/turf/picked = pick(area_turfs)
			if(is_station_level(picked.z))
				if(!(A.type in areas_all) && !is_type_in_typecache(A, station_areas_blacklist))
					areas_all.Add(A.type)
		else if(!(A.type in areas_all))
			areas_all.Add(A.type)
		CHECK_TICK

	for(var/obj/machinery/power/apc/APC in GLOB.apcs_list)
		var/area/A = APC.area
		if(!A)
			dat += "Skipped over [APC] in invalid location, [APC.loc]."
			continue
		LAZYSET(sub_areas_APC, A.type, get_sub_areas(A, FALSE))
		if(!(A.type in areas_with_APC))
			areas_with_APC.Add(A.type)
		else if(A.type in areas_all)
			areas_with_multiple_APCs.Add(A.type)
		CHECK_TICK

	for(var/obj/machinery/airalarm/AA in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/airalarm))
		var/area/A = get_base_area(AA)
		if(!A) //Make sure the target isn't inside an object, which results in runtimes.
			dat += "Skipped over [AA] in invalid location, [AA.loc].<br>"
			continue
		LAZYSET(sub_areas_air_alarm, A.type, get_sub_areas(A, FALSE))
		if(!(A.type in areas_with_air_alarm))
			areas_with_air_alarm.Add(A.type)
		CHECK_TICK

	for(var/obj/machinery/requests_console/RC in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/requests_console))
		var/area/A = get_area(RC)
		if(!A)
			dat += "Skipped over [RC] in invalid location, [RC.loc].<br>"
			continue
		if(!(A.type in areas_with_RC))
			areas_with_RC.Add(A.type)
		CHECK_TICK

	for(var/obj/machinery/light/L in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/light))
		var/area/A = get_area(L)
		if(!A)
			dat += "Skipped over [L] in invalid location, [L.loc].<br>"
			continue
		if(!(A.type in areas_with_light))
			areas_with_light.Add(A.type)
		CHECK_TICK

	for(var/obj/machinery/light_switch/LS in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/light_switch))
		var/area/A = get_area(LS)
		if(!A)
			dat += "Skipped over [LS] in invalid location, [LS.loc].<br>"
			continue
		if(!(A.type in areas_with_LS))
			areas_with_LS.Add(A.type)
		CHECK_TICK

	// Интеркомы являются предметами, а не машинерией; это разовая диагностика карты.
	for(var/obj/item/radio/intercom/I in world)
		var/area/A = get_area(I)
		if(!A)
			dat += "Skipped over [I] in invalid location, [I.loc].<br>"
			continue
		if(!(A.type in areas_with_intercom))
			areas_with_intercom.Add(A.type)
		CHECK_TICK

	for(var/obj/machinery/camera/C in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/camera))
		var/area/A = get_area(C)
		if(!A)
			dat += "Skipped over [C] in invalid location, [C.loc].<br>"
			continue
		if(!(A.type in areas_with_camera))
			areas_with_camera.Add(A.type)
		CHECK_TICK

	var/list/areas_without_APC = areas_all - (areas_with_APC + flatten_list(sub_areas_APC))
	var/list/areas_without_air_alarm = areas_all - (areas_with_air_alarm + flatten_list(sub_areas_air_alarm))
	var/list/areas_without_RC = areas_all - areas_with_RC
	var/list/areas_without_light = areas_all - areas_with_light
	var/list/areas_without_LS = areas_all - areas_with_LS
	var/list/areas_without_intercom = areas_all - areas_with_intercom
	var/list/areas_without_camera = areas_all - areas_with_camera

	if(areas_without_APC.len)
		dat += "<h1>AREAS WITHOUT AN APC:</h1>"
		for(var/areatype in areas_without_APC)
			dat += "[areatype]<br>"
			CHECK_TICK

	if(areas_with_multiple_APCs.len)
		dat += "<h1>AREAS WITH MULTIPLE APCS:</h1>"
		for(var/areatype in areas_with_multiple_APCs)
			dat += "[areatype]<br>"
			if(sub_areas_APC[areatype])
				dat += "&nbsp;&nbsp;SUB-AREAS:<br>&nbsp;&nbsp;"
				dat += jointext(sub_areas_APC[areatype], "<br>&nbsp;&nbsp;")
			CHECK_TICK

	if(areas_without_air_alarm.len)
		dat += "<h1>AREAS WITHOUT AN AIR ALARM:</h1>"
		for(var/areatype in areas_without_air_alarm)
			dat += "[areatype]<br>"
			if(sub_areas_air_alarm[areatype])
				dat += "&nbsp;&nbsp;SUB-AREAS:<br>&nbsp;&nbsp;"
				dat += jointext(sub_areas_air_alarm[areatype], "<br>&nbsp;&nbsp;")
			CHECK_TICK

	if(areas_without_RC.len)
		dat += "<h1>AREAS WITHOUT A REQUEST CONSOLE:</h1>"
		for(var/areatype in areas_without_RC)
			dat += "[areatype]<br>"
			CHECK_TICK

	if(areas_without_light.len)
		dat += "<h1>AREAS WITHOUT ANY LIGHTS:</h1>"
		for(var/areatype in areas_without_light)
			dat += "[areatype]<br>"
			CHECK_TICK

	if(areas_without_LS.len)
		dat += "<h1>AREAS WITHOUT A LIGHT SWITCH:</h1>"
		for(var/areatype in areas_without_LS)
			dat += "[areatype]<br>"
			CHECK_TICK

	if(areas_without_intercom.len)
		dat += "<h1>AREAS WITHOUT ANY INTERCOMS:</h1>"
		for(var/areatype in areas_without_intercom)
			dat += "[areatype]<br>"
			CHECK_TICK

	if(areas_without_camera.len)
		dat += "<h1>AREAS WITHOUT ANY CAMERAS:</h1>"
		for(var/areatype in areas_without_camera)
			dat += "[areatype]<br>"
			CHECK_TICK

	if(!(areas_with_APC.len || areas_with_multiple_APCs.len || areas_with_air_alarm.len || areas_with_RC.len || areas_with_light.len || areas_with_LS.len || areas_with_intercom.len || areas_with_camera.len))
		dat += "<b>No problem areas!</b>"

	var/datum/browser/popup = new(usr, "testareas", "Test Areas", 500, 750)
	popup.set_content(dat.Join())
	popup.open()


/client/proc/cmd_admin_areatest_station()
	set category = "Mapping"
	set name = "Test Areas (STATION Z)"
	cmd_admin_areatest(TRUE)

/client/proc/cmd_admin_areatest_all()
	set category = "Mapping"
	set name = "Test Areas (ALL)"
	cmd_admin_areatest(FALSE)

/client/proc/robust_dress_shop()

	var/list/baseoutfits = list("Naked","Custom","As Job...", "As Plasmaman...")
	var/list/outfits = list()
	var/list/paths = subtypesof(/datum/outfit) - typesof(/datum/outfit/job) - typesof(/datum/outfit/plasmaman)

	for(var/path in paths)
		var/datum/outfit/O = path //not much to initalize here but whatever
		outfits[initial(O.name)] = path

	var/dresscode = tgui_input_list(usr, "Выберите комплект одежды.", "Быстрая экипировка", baseoutfits + sort_list(outfits), localize = baseoutfits)
	if (isnull(dresscode))
		return

	if (outfits[dresscode])
		dresscode = outfits[dresscode]

	if(dresscode == "Cancel")
		return FALSE // Sandstorm change

	if (dresscode == "As Job...")
		var/list/job_paths = subtypesof(/datum/outfit/job)
		var/list/job_outfits = list()
		for(var/path in job_paths)
			var/datum/outfit/O = path
			job_outfits[initial(O.name)] = path

		dresscode = tgui_input_list(usr, "Выберите должностное снаряжение.", "Быстрая экипировка", sort_list(job_outfits))
		dresscode = job_outfits[dresscode]
		if(isnull(dresscode))
			return

	if (dresscode == "As Plasmaman...")
		var/list/plasmaman_paths = typesof(/datum/outfit/plasmaman)
		var/list/plasmaman_outfits = list()
		for(var/path in plasmaman_paths)
			var/datum/outfit/O = path
			plasmaman_outfits[initial(O.name)] = path

		dresscode = tgui_input_list(usr, "Выберите снаряжение плазмамена.", "Быстрая экипировка", sort_list(plasmaman_outfits))
		dresscode = plasmaman_outfits[dresscode]
		if(isnull(dresscode))
			return

	if (dresscode == "Custom")
		var/list/custom_names = list()
		for(var/datum/outfit/D in GLOB.custom_outfits)
			custom_names[D.name] = D
		var/selected_name = tgui_input_list(usr, "Выберите комплект одежды.", "Быстрая экипировка", sort_list(custom_names))
		dresscode = custom_names[selected_name]
		if(isnull(dresscode))
			return

	return dresscode

/client/proc/cmd_admin_rejuvenate(mob/living/M = null)
	set category = "Debug.8) Misc"
	set name = "Rejuvenate"
	if(isnull(M))
		if(!check_rights(R_ADMIN))
			return
		var/datum/admins/target_holder = holder
		var/list/targets = list()
		for(var/mob/living/target in GLOB.mob_list)
			targets += target
		M = tgui_input_list(src, "Выберите моба.", "Восстановление моба", targets)
		if(QDELETED(M) || !target_holder?.can_continue_admin_action(src, R_ADMIN))
			return

	if(!check_rights(R_ADMIN))
		return

	if(!mob)
		return
	if(!istype(M))
		tgui_alert(usr, "Нельзя оживить призрака.", null, list("Ok"))
		return
	M.revive(full_heal = 1, admin_revive = 1)

	log_admin("[key_name(usr)] healed / revived [key_name(M)]")
	var/msg = "<span class='danger'>Admin [key_name_admin(usr)] healed / revived [ADMIN_LOOKUPFLW(M)]!</span>"
	message_admins(msg)
	admin_ticket_log(M, msg)
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Rejuvinate") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/startSinglo()

	set category = "Debug.9) Debug Verbs"
	set name = "Start Singularity"
	set desc = "Настраивает сингулярность и все машины для подачи энергии через станцию."

	if(tgui_alert(usr, "Это запустит двигатель. Используйте только для отладки! Продолжить?", null, list("Да", "Нет")) != "Да")
		return

	for(var/obj/machinery/power/emitter/E in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/power/emitter))
		if(E.anchored)
			E.active = 1

	for(var/obj/machinery/field/generator/F in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/field/generator))
		if(F.active == 0)
			F.active = 1
			F.state = 2
			F.power = 250
			F.anchored = TRUE
			F.warming_up = 3
			F.start_fields()
			F.update_icon()

	spawn(30)
		for(var/obj/machinery/the_singularitygen/G in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/the_singularitygen))
			if(G.anchored)
				var/obj/singularity/gravitational/S = new /obj/singularity/gravitational (get_turf(G), 50)
//				qdel(G)
				S.energy = 1750
				S.current_size = 7
				S.icon = 'icons/effects/224x224.dmi'
				S.icon_state = "singularity_s7"
				S.pixel_x = -96
				S.pixel_y = -96
				S.grav_pull = 0
				//S.consume_range = 3
				S.dissipate = 0
				//S.dissipate_delay = 10
				//S.dissipate_track = 0
				//S.dissipate_strength = 10

	for(var/obj/machinery/power/rad_collector/Rad in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/power/rad_collector))
		if(Rad.anchored)
			if(!Rad.loaded_tank)
				var/obj/item/tank/internals/plasma/Plasma = new/obj/item/tank/internals/plasma(Rad)
				Plasma.air_contents.set_moles(GAS_PLASMA,70)
				Rad.drainratio = 0
				Rad.loaded_tank = Plasma
				Plasma.forceMove(Rad)

			if(!Rad.active)
				Rad.toggle_power()

	for(var/obj/machinery/power/smes/SMES in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/power/smes))
		if(SMES.anchored)
			SMES.input_attempt = 1

/client/proc/cmd_debug_mob_lists()
	set category = "Debug.2) Info"
	set name = "Debug Mob Lists"
	set desc = "Когда тебе просто нужно знать"

	switch(tgui_input_list(usr, "Какой список показать?", items = list("Players","Admins","Mobs","Living Mobs","Dead Mobs","Clients","Joined Clients"), localize = TRUE))
		if("Players")
			to_chat(usr, jointext(GLOB.player_list,","))
		if("Admins")
			to_chat(usr, jointext(GLOB.admins,","))
		if("Mobs")
			to_chat(usr, jointext(GLOB.mob_list,","))
		if("Living Mobs")
			to_chat(usr, jointext(GLOB.alive_mob_list,","))
		if("Dead Mobs")
			to_chat(usr, jointext(GLOB.dead_mob_list,","))
		if("Clients")
			to_chat(usr, jointext(GLOB.clients,","))
		if("Joined Clients")
			to_chat(usr, jointext(GLOB.joined_player_list,","))

/client/proc/cmd_display_del_log()
	set category = "Debug.1) Logs"
	set name = "Display del() Log"
	set desc = "Отобразить журнал del всего, что через него прошло."

	var/list/dellog = list("<B>List of things that have gone through qdel this round</B><BR><BR><ol>")
	sortTim(SSgarbage.items, cmp=GLOBAL_PROC_REF(cmp_qdel_item_time), associative = TRUE)
	for(var/path in SSgarbage.items)
		var/datum/qdel_item/I = SSgarbage.items[path]
		dellog += "<li><u>[path]</u><ul>"
		if (I.failures)
			dellog += "<li>Failures: [I.failures]</li>"
		dellog += "<li>qdel() Count: [I.qdels]</li>"
		dellog += "<li>Destroy() Cost: [I.destroy_time]ms</li>"
		if (I.hard_deletes)
			dellog += "<li>Total Hard Deletes [I.hard_deletes]</li>"
			dellog += "<li>Time Spent Hard Deleting: [I.hard_delete_time]ms</li>"
		if (I.slept_destroy)
			dellog += "<li>Sleeps: [I.slept_destroy]</li>"
		if (I.no_respect_force)
			dellog += "<li>Ignored force: [I.no_respect_force]</li>"
		if (I.no_hint)
			dellog += "<li>No hint: [I.no_hint]</li>"
		dellog += "</ul></li>"

	dellog += "</ol>"

	var/datum/browser/popup = new(usr, "dellog", "Deletion Log")
	popup.set_content(dellog.Join())
	popup.open()

/client/proc/cmd_display_gc_queue()
	set category = "Debug.1) Logs"
	set name = "Display GC Queue"
	set desc = "Отображение текущего содержимого очереди GC по типу."

	var/list/queue_names = list(
		"Softcheck Queue (GC_QUEUE_SOFTCHECK, [GC_SOFTCHECK_TIMEOUT / 10]s)",
		"Warnfail Queue (GC_QUEUE_WARNFAIL, +[GC_WARNFAIL_TIMEOUT / 10]s)",
		"Hard Delete Queue (GC_QUEUE_HARDDELETE, +[GC_HARDDEL_TIMEOUT / 10]s)"
	)
	var/list/output = list("<B>Current GC Queue Contents</B>")
	output += " — <A href='byond://?src=[REF(holder)];[HrefToken()];gc_queue_refresh=1'>Refresh</A>"
	output += " | Confirmed leak avg: [round(SSgarbage.leak_rate_avg, 0.01)]/мин | Hard-del avg: [round(SSgarbage.harddel_ms_avg, 0.1)]мс<BR>"

	// --- Queues by type ---
	for (var/level in 1 to GC_QUEUE_COUNT)
		var/list/refs  = SSgarbage.queue_refs[level]
		var/head       = SSgarbage.queue_heads[level]
		var/pending_slots = SSgarbage.GetQueueDepth(level)
		var/processed_slots = SSgarbage.GetProcessedQueueSlots(level)
		output += "<BR><h3>[queue_names[level]] — [pending_slots] pending slots (peak: [SSgarbage.peak_queue_depths[level]])</h3>"

		if (pending_slots <= 0)
			output += "<i>Пусто</i>"
			continue

		var/list/type_counts = list()
		var/live_sample = 0
		var/invalid_sample = 0
		var/scanned_slots = 0
		var/list/type_strings = SSgarbage.queue_types[level]

		for (var/i in head to length(refs))
			if (scanned_slots >= GC_QUEUE_PREVIEW_SCAN_LIMIT)
				break
			if (isnull(refs[i]))
				continue // Tombstoned slot — skip without counting toward scan limit
			scanned_slots++
			var/datum/D = SSgarbage.GetQueuedDatum(level, i, held_only = TRUE)
			var/tpath
			if (D)
				live_sample++
				tpath = "[D.type]"
			else
				invalid_sample++
				// Use stored type string for already-GC'd objects
				if (i <= length(type_strings))
					tpath = type_strings[i]
			if (tpath)
				type_counts[tpath] = (type_counts[tpath] || 0) + 1

		sortTim(type_counts, cmp = GLOBAL_PROC_REF(cmp_numeric_dsc), associative = TRUE)

		output += "<b>Обработано: [processed_slots]</b>"
		output += "<br><i>Сэмпл первых [scanned_slots] ожидающих слотов: живые [live_sample] | невалидные [invalid_sample]</i><ol>"
		var/shown = 0
		for (var/tpath in type_counts)
			output += "<li><u>[tpath]</u> — [type_counts[tpath]]</li>"
			shown++
			if (shown >= 50)
				output += "<li><i>...и ещё [length(type_counts) - 50] типов</i></li>"
				break
		if (pending_slots > GC_QUEUE_PREVIEW_SCAN_LIMIT)
			output += "<li><i>Показан только сэмпл первых [GC_QUEUE_PREVIEW_SCAN_LIMIT] ожидающих слотов.</i></li>"
		output += "</ol>"

	// --- Costly types (from qdel_item stats) ---
	output += "<BR><h3>Top types by Destroy() cost</h3>"
	var/list/destroy_cost = list()
	for(var/path in SSgarbage.items)
		var/datum/qdel_item/I = SSgarbage.items[path]
		if(I.destroy_time > 0)
			destroy_cost["[path]"] = I.destroy_time
	sortTim(destroy_cost, cmp = GLOBAL_PROC_REF(cmp_numeric_dsc), associative = TRUE)
	output += "<ol>"
	var/shown_cost = 0
	for(var/path in destroy_cost)
		var/datum/qdel_item/I = SSgarbage.items[path]
		var/extra = ""
		if (I.failures)
			extra += " | Soft fails: [I.failures]"
		if (I.warnfail_count)
			extra += " | Warnfail: [I.warnfail_count]"
		if (I.hard_deletes)
			extra += " | Hard dels: [I.hard_deletes] ([I.hard_delete_time]ms, max [I.hard_delete_max]ms)"
		if (I.slept_destroy)
			extra += " | Sleeps: [I.slept_destroy]"
		output += "<li><u>[path]</u> — Destroy: [I.destroy_time]ms / [I.qdels] calls ([round(I.destroy_time / max(I.qdels, 1), 0.01)]ms avg)[extra]</li>"
		shown_cost++
		if(shown_cost >= 30)
			output += "<li><i>...and [length(destroy_cost) - 30] more types</i></li>"
			break
	output += "</ol>"

	var/datum/browser/popup = new(usr, "gcqueue", "GC Queue Contents", 700, 600)
	popup.set_content(output.Join())
	popup.open()

/client/proc/cmd_display_overlay_log()
	set category = "Debug.1) Logs"
	set name = "Display overlay Log"
	set desc = "Отобразить журнал SSoverlays всего, что через него прошло."

	SSoverlays.stats_enabled = TRUE
	render_stats(SSoverlays.stats, src)

/client/proc/cmd_display_init_log()
	set category = "Debug.1) Logs"
	set name = "Display Initialize() Log"
	set desc = "Отображает список вещей, которые неправильно обработали Initialize()."

	var/datum/browser/popup = new(usr, "initlog", "Initialize Log")
	popup.set_content(replacetext(SSatoms.InitLog(), "\n", "<br>"))
	popup.open(FALSE)

/client/proc/debug_huds(i = null)
	set category = "Debug.4) VV"
	set name = "Debug HUDs"
	set desc = "Отладка информационных HUD или HUD антагонистов"

	if(!holder)
		return
	var/datum/admins/action_holder = holder
	if(isnull(i))
		i = tgui_input_number(src, "Укажите индекс HUD.", "Отладка HUD", min_value = 1, max_value = length(GLOB.huds), round_value = TRUE)
	if(!isnum(i) || i < 1 || i > length(GLOB.huds) || !action_holder?.can_continue_admin_action(src, 0))
		return
	debug_variables(GLOB.huds[i])

/client/proc/jump_to_ruin()
	set category = "Debug.8) Misc"
	set name = "Jump to Ruin"
	set desc = "Отображает список всех размещенных руин, к которым можно телепортироваться."
	if(!holder)
		return
	var/list/names = list()
	for(var/i in GLOB.ruin_landmarks)
		var/obj/effect/landmark/ruin/ruin_landmark = i
		var/datum/map_template/ruin/template = ruin_landmark.ruin_template

		var/count = 1
		var/name = template.name
		var/original_name = name

		while(name in names)
			count++
			name = "[original_name] ([count])"

		names[name] = ruin_landmark

	var/ruinname = tgui_input_list(usr, "Выберите руины.", "Переход к руинам", names)


	var/obj/effect/landmark/ruin/landmark = names[ruinname]

	if(istype(landmark))
		var/datum/map_template/ruin/template = landmark.ruin_template
		usr.forceMove(get_turf(landmark))
		to_chat(usr, "<span class='name'>[template.name]</span>")
		to_chat(usr, "<span class='italics'>[template.description]</span>")

/client/proc/place_ruin()
	set category = "Debug.9) Debug Verbs"
	set name = "Spawn Ruin"
	set desc = "Попытайтесь случайным образом разместить определенные руины."
	if (!holder)
		return

	var/list/exists = list()
	for(var/landmark in GLOB.ruin_landmarks)
		var/obj/effect/landmark/ruin/L = landmark
		exists[L.ruin_template] = landmark

	var/list/names = list()
	names += "---- Space Ruins ----"
	for(var/name in SSmapping.space_ruins_templates)
		names[name] = list(SSmapping.space_ruins_templates[name], ZTRAIT_SPACE_RUINS, list(/area/space))
	names += "---- Lava Ruins ----"
	for(var/name in SSmapping.lava_ruins_templates)
		names[name] = list(SSmapping.lava_ruins_templates[name], ZTRAIT_LAVA_RUINS, /area/lavaland/surface/outdoors/unexplored)
		names[name] = list(SSmapping.lava_ruins_templates[name], ZTRAIT_LAVA_RUINS, list(/area/lavaland/surface/outdoors/unexplored))
	names += "---- Ice Ruins ----"
	for(var/name in SSmapping.ice_ruins_templates)
		names[name] = list(SSmapping.ice_ruins_templates[name], ZTRAIT_ICE_RUINS, list(/area/icemoon/surface/outdoors/unexplored, /area/icemoon/underground/unexplored))
	names += "---- Ice Underground Ruins ----"
	for(var/name in SSmapping.ice_ruins_underground_templates)
		names[name] = list(SSmapping.ice_ruins_underground_templates[name], ZTRAIT_ICE_RUINS_UNDERGROUND, list(/area/icemoon/underground/unexplored))

	var/ruinname = tgui_input_list(usr, "Выберите руины.", "Создание руин", names)
	var/data = names[ruinname]
	if (!data)
		return
	var/datum/map_template/ruin/template = data[1]
	if (exists[template])
		var/response = tgui_alert(usr, "Экземпляр [template] уже существует.", "Создание руин", list("Jump", "Place Another", "Cancel"))
		if (response == "Jump")
			usr.forceMove(get_turf(exists[template]))
			return
		else if (response != "Place Another")
			return

	var/len = GLOB.ruin_landmarks.len
	seedRuins(SSmapping.levels_by_trait(data[2]), max(1, template.cost), data[3], list(ruinname = template))
	if (GLOB.ruin_landmarks.len > len)
		var/obj/effect/landmark/ruin/landmark = GLOB.ruin_landmarks[GLOB.ruin_landmarks.len]
		log_admin("[key_name(src)] randomly spawned ruin [ruinname] at [COORD(landmark)].")
		usr.forceMove(get_turf(landmark))
		to_chat(src, "<span class='name'>[template.name]</span>")
		to_chat(src, "<span class='italics'>[template.description]</span>")
	else
		to_chat(src, "<span class='warning'>Failed to place [template.name].</span>")

/client/proc/clear_dynamic_transit()
	set category = "Debug.3) Fixing"
	set name = "Clear Dynamic Turf Reservations"
	set desc = "Освобождает все зарезервированное пространство, восстанавливая его до условий начала раунда."
	if(!holder)
		return
	var/datum/admins/action_holder = holder
	var/answer = tgui_alert(usr, "ВНИМАНИЕ: ВСЁ ЗАРЕЗЕРВИРОВАННОЕ ПРОСТРАНСТВО БУДЕТ ОЧИЩЕНО! ДВИЖУЩИЕСЯ ШАТТЛЫ, ЛИФТЫ И НЕЗАВЕРШЁННЫЕ ФОТОГРАФИИ БУДУТ УДАЛЕНЫ!", "Очистить динамические тайлы?", list("YES", "NO"))
	if(answer != "YES" || !action_holder?.can_continue_admin_action(src, 0))
		return
	message_admins("<span class='adminnotice'>[key_name_admin(src)] cleared dynamic transit space.</span>")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Clear Dynamic Transit") // If...
	log_admin("[key_name(src)] cleared dynamic transit space.")
	SSmapping.wipe_reservations()				//this goes after it's logged, incase something horrible happens.

/client/proc/toggle_medal_disable()
	set category = "Debug.6) Tweak"
	set name = "Toggle Medal Disable"
	set desc = "Включает или отключает блокировку обращений к серверу медалей."

	if(!check_rights(R_DEBUG))
		return

	SSachievements.achievements_enabled = !SSachievements.achievements_enabled

	message_admins("<span class='adminnotice'>[key_name_admin(src)] [SSachievements.achievements_enabled ? "disabled" : "enabled"] the medal hub lockout.</span>")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Toggle Medal Disable") // If...
	log_admin("[key_name(src)] [SSachievements.achievements_enabled ? "disabled" : "enabled"] the medal hub lockout.")


/client/proc/view_runtimes()
	set category = "Debug.1) Logs"
	set name = "View Runtimes"
	set desc = "Просмотр, поиск и экспорт рантаймов текущего раунда."

	if(!holder)
		return

	if(!GLOB.error_cache)
		to_chat(src, span_warning("Сбор рантаймов недоступен в этой сборке."))
		return
	GLOB.error_cache.show_to(src)

/client/proc/view_gc_failures()
	set category = "Debug.1) Logs"
	set name = "View GC Failures"
	set desc = "Откройте средство просмотра ошибок GC."

	if(!holder)
		return

	GLOB.gc_failure_cache.show_to(src)

/client/proc/pump_random_event()
	set category = "Debug.5) Spawn"
	set name = "Pump Random Event"
	set desc = "Планирует запуск этапа события или набора правил при следующем срабатывании подсистемы режиссёра. Некоторые события могут запускаться без уведомления."
	if(!holder)
		return

	SSdirector.fires_until_beat = 0

	message_admins("<span class='adminnotice'>[key_name_admin(src)] pumped a random event.</span>")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Pump Random Event")
	log_admin("[key_name(src)] pumped a random event.")

/client/proc/start_line_profiling()
	set category = "Profile"
	set name = "Start Line Profiling"
	set desc = "Начинает отслеживать построчное профилирование строк кода, которые его поддерживают."

	LINE_PROFILE_START

	message_admins("<span class='adminnotice'>[key_name_admin(src)] started line by line profiling.</span>")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Start Line Profiling")
	log_admin("[key_name(src)] started line by line profiling.")

/client/proc/stop_line_profiling()
	set category = "Profile"
	set name = "Stops Line Profiling"
	set desc = "Останавливает отслеживание построчного профилирования для строк кода, которые его поддерживают."

	LINE_PROFILE_STOP

	message_admins("<span class='adminnotice'>[key_name_admin(src)] stopped line by line profiling.</span>")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Stop Line Profiling")
	log_admin("[key_name(src)] stopped line by line profiling.")

/client/proc/show_line_profiling()
	set category = "Profile"
	set name = "Show Line Profiling"
	set desc = "Показывает отслеживаемую информацию о профилировании из строк кода, которые ее поддерживают."

	var/sort_list = list(
		"Avg time"		=	GLOBAL_PROC_REF(cmp_profile_avg_time_dsc),
		"Total Time"	=	GLOBAL_PROC_REF(cmp_profile_time_dsc),
		"Call Count"	=	GLOBAL_PROC_REF(cmp_profile_count_dsc)
	)
	var/sort = tgui_input_list(src, "Выберите способ сортировки.", "Сортировка", sort_list, "Avg time", localize = TRUE)
	if (!sort)
		return
	sort = sort_list[sort]
	profile_show(src, sort)

/client/proc/reload_configuration()
	set category = "Debug.3) Fixing"
	set name = "Reload Configuration"
	set desc = "Принудительно перезагрузить конфигурацию, вернув настройки мира по умолчанию"
	if(!check_rights(R_DEBUG))
		return
	var/datum/admins/action_holder = holder
	if(tgui_alert(usr, "Перезагрузить конфигурацию из стандартного файла на диске? Все изменения настроек текущего раунда будут потеряны.", "Сброс конфигурации", list("No", "Yes")) == "Yes")
		if(!action_holder?.can_continue_admin_action(src, R_DEBUG))
			return
		config.admin_reload()
