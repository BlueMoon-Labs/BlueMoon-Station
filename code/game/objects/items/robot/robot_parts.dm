

//The robot bodyparts have been moved to code/module/surgery/bodyparts/robot_bodyparts.dm


/obj/item/robot_suit
	name = "cyborg endoskeleton"
	desc = "Сложный металлический позвоночник со стандартными гнёздами для конечностей и якорями псевдомускулов."
	icon = 'icons/mob/augmentation/augments.dmi'
	icon_state = "robo_suit"
	w_class = WEIGHT_CLASS_HUGE
	var/obj/item/bodypart/l_arm/robot/l_arm = null
	var/obj/item/bodypart/r_arm/robot/r_arm = null
	var/obj/item/bodypart/l_leg/robot/l_leg = null
	var/obj/item/bodypart/r_leg/robot/r_leg = null
	var/obj/item/bodypart/chest/robot/chest = null
	var/obj/item/bodypart/head/robot/head = null

	var/created_name = ""
	var/mob/living/silicon/ai/forced_ai
	var/locomotion = 1
	var/lawsync = 1
	var/aisync = 1
	var/panel_locked = TRUE
	var/cyborg_type = /mob/living/silicon/robot
	var/completion_recorded = FALSE

/obj/item/robot_suit/New()
	..()
	update_icon()

/obj/item/robot_suit/prebuilt/New()
	l_arm = new(src)
	r_arm = new(src)
	l_leg = new(src)
	r_leg = new(src)
	head = new(src)
	head.flash1 = new(head)
	head.flash2 = new(head)
	chest = new(src)
	chest.wired = TRUE
	chest.cell = new /obj/item/stock_parts/cell/high/plus(chest)
	..()

/obj/item/robot_suit/update_overlays()
	. = ..()
	if(l_arm)
		. += "[l_arm.icon_state]+o"
	if(r_arm)
		. += "[r_arm.icon_state]+o"
	if(chest)
		. += "[chest.icon_state]+o"
	if(l_leg)
		. += "[l_leg.icon_state]+o"
	if(r_leg)
		. += "[r_leg.icon_state]+o"
	if(head)
		. += "[head.icon_state]+o"

/obj/item/robot_suit/proc/check_completion()
	if(src.l_arm && src.r_arm)
		if(src.l_leg && src.r_leg)
			if(src.chest && src.head)
				if(!training_origin && !completion_recorded)
					SSblackbox.record_feedback("amount", "cyborg_frames_built", 1)
					completion_recorded = TRUE
				return TRUE
	return FALSE

/obj/item/robot_suit/wrench_act(mob/living/user, obj/item/I) //Deconstucts empty borg shell. Flashes remain unbroken because they haven't been used yet
	var/turf/T = get_turf(src)
	if(l_leg || r_leg || chest || l_arm || r_arm || head)
		if(I.use_tool(src, user, 5, volume=50))
			if(l_leg)
				l_leg.forceMove(T)
				l_leg = null
			if(r_leg)
				r_leg.forceMove(T)
				r_leg = null
			if(chest)
				if (chest.cell) //Sanity check.
					chest.cell.forceMove(T)
					chest.cell = null
				chest.forceMove(T)
				new /obj/item/stack/cable_coil(T, 1)
				chest.wired = FALSE
				chest = null
			if(l_arm)
				l_arm.forceMove(T)
				l_arm = null
			if(r_arm)
				r_arm.forceMove(T)
				r_arm = null
			if(head)
				head.forceMove(T)
				head.flash1.forceMove(T)
				head.flash1 = null
				head.flash2.forceMove(T)
				head.flash2 = null
				head = null
			to_chat(user, "<span class='notice'>You disassemble the cyborg shell.</span>")
	else
		to_chat(user, "<span class='notice'>There is nothing to remove from the endoskeleton.</span>")
	update_icon()

/// Drops all included parts to the passed location
/// This will also dissassemble the parts being dropped into components as well
/obj/item/robot_suit/proc/drop_all_parts(atom/drop_to = drop_location())
	l_leg?.forceMove(drop_to)
	r_leg?.forceMove(drop_to)
	l_arm?.forceMove(drop_to)
	r_arm?.forceMove(drop_to)

	if(chest)
		chest.forceMove(drop_to)
		new /obj/item/stack/cable_coil(drop_to, 1)
		chest.wired = FALSE
		chest.cell?.forceMove(drop_to)
		chest.cell = null

	if(head)
		head.flash1?.forceMove(drop_to)
		head.flash2?.forceMove(drop_to)
		head.flash1 = null
		head.flash2 = null
		head.forceMove(drop_to)

/obj/item/robot_suit/proc/put_in_hand_or_drop(mob/living/user, obj/item/I) //normal put_in_hands() drops the item ontop of the player, this drops it at the suit's loc
	if(!user.put_in_hands(I))
		I.forceMove(drop_location())
		return FALSE
	return TRUE

/obj/item/robot_suit/screwdriver_act(mob/living/user, obj/item/I) //Swaps the power cell if you're holding a new one in your other hand.
	. = ..()
	if(.)
		return TRUE

	if(!chest) //can't remove a cell if there's no chest to remove it from.
		to_chat(user, "<span class='notice'>[src] has no attached torso.</span>")
		return

	var/obj/item/stock_parts/cell/temp_cell = user.is_holding_item_of_type(/obj/item/stock_parts/cell)
	var/swap_failed
	if(!temp_cell) //if we're not holding a cell
		swap_failed = TRUE
	else if(!user.transferItemToLoc(temp_cell, chest))
		swap_failed = TRUE
		to_chat(user, "<span class='warning'>[temp_cell] is stuck to your hand, you can't put it in [src]!</span>")

	if(chest.cell) //drop the chest's current cell no matter what.
		put_in_hand_or_drop(user, chest.cell)

	if(swap_failed) //we didn't transfer any new items.
		if(chest.cell) //old cell ejected, nothing inserted.
			to_chat(user, "<span class='notice'>You remove [chest.cell] from [src].</span>")
			chest.cell = null
		else
			to_chat(user, "<span class='notice'>The power cell slot in [src]'s torso is empty.</span>")
		return

	to_chat(user, "<span class='notice'>You [chest.cell ? "replace [src]'s [chest.cell.name] with [temp_cell]" : "insert [temp_cell] into [src]"].</span>")
	chest.cell = temp_cell
	return TRUE

/obj/item/robot_suit/attackby(obj/item/W, mob/user, params)

	if(istype(W, /obj/item/stack/sheet/metal))
		var/obj/item/stack/sheet/metal/M = W
		if(!l_arm && !r_arm && !l_leg && !r_leg && !chest && !head)
			if (M.use(1))
				var/obj/item/bot_assembly/ed209/B = new
				B.forceMove(drop_location())
				to_chat(user, "<span class='notice'>You arm the robot frame.</span>")
				var/holding_this = user.get_inactive_held_item()==src
				qdel(src)
				if (holding_this)
					user.put_in_inactive_hand(B)
			else
				to_chat(user, "<span class='warning'>You need one sheet of metal to start building ED-209!</span>")
				return
	else if(istype(W, /obj/item/bodypart/l_leg/robot))
		if(src.l_leg)
			return
		if(!user.transferItemToLoc(W, src))
			return
		W.icon_state = initial(W.icon_state)
		W.cut_overlays()
		src.l_leg = W
		update_icon()

	else if(istype(W, /obj/item/bodypart/r_leg/robot))
		if(src.r_leg)
			return
		if(!user.transferItemToLoc(W, src))
			return
		W.icon_state = initial(W.icon_state)
		W.cut_overlays()
		src.r_leg = W
		update_icon()

	else if(istype(W, /obj/item/bodypart/l_arm/robot))
		if(src.l_arm)
			return
		if(!user.transferItemToLoc(W, src))
			return
		W.icon_state = initial(W.icon_state)
		W.cut_overlays()
		src.l_arm = W
		update_icon()

	else if(istype(W, /obj/item/bodypart/r_arm/robot))
		if(src.r_arm)
			return
		if(!user.transferItemToLoc(W, src))
			return
		W.icon_state = initial(W.icon_state)//in case it is a dismembered robotic limb
		W.cut_overlays()
		src.r_arm = W
		update_icon()

	else if(istype(W, /obj/item/bodypart/chest/robot))
		var/obj/item/bodypart/chest/robot/CH = W
		if(src.chest)
			return
		if(CH.wired && CH.cell)
			if(!user.transferItemToLoc(CH, src))
				return
			CH.icon_state = initial(CH.icon_state) //in case it is a dismembered robotic limb
			CH.cut_overlays()
			src.chest = CH
			update_icon()
		else if(!CH.wired)
			to_chat(user, "<span class='warning'>You need to attach wires to it first!</span>")
		else
			to_chat(user, "<span class='warning'>You need to attach a cell to it first!</span>")

	else if(istype(W, /obj/item/bodypart/head/robot))
		var/obj/item/bodypart/head/robot/HD = W
		for(var/X in HD.contents)
			if(istype(X, /obj/item/organ))
				to_chat(user, "<span class='warning'>There are organs inside [HD]!</span>")
				return
		if(src.head)
			return
		if(HD.flash2 && HD.flash1)
			if(!user.transferItemToLoc(HD, src))
				return
			HD.icon_state = initial(HD.icon_state)//in case it is a dismembered robotic limb
			HD.cut_overlays()
			src.head = HD
			update_icon()
		else
			to_chat(user, "<span class='warning'>You need to attach a flash to it first!</span>")

	else if(W.tool_behaviour == TOOL_MULTITOOL)
		if(check_completion())
			Interact(user)
		else
			to_chat(user, "<span class='warning'>The endoskeleton must be assembled before debugging can begin!</span>")

	else if(istype(W, /obj/item/mmi))
		var/obj/item/mmi/M = W
		if(check_completion())
			if(!chest.cell)
				to_chat(user, "<span class='warning'>The endoskeleton still needs a power cell!</span>")
				return
			if(!isturf(loc))
				to_chat(user, "<span class='warning'>You can't put [M] in, the frame has to be standing on the ground to be perfectly precise!</span>")
				return
			if(!M.brainmob)
				to_chat(user, "<span class='warning'>Sticking an empty [M.name] into the frame would sort of defeat the purpose!</span>")
				return

			var/mob/living/brain/BM = M.brainmob
			var/datum/callback/contents_check = M.snapshot_contents()
			var/datum/callback/structure_check = CALLBACK(src, PROC_REF(assembly_intact), user, loc, chest, head, l_arm, r_arm, l_leg, r_leg, chest.cell)
			var/obj/item/stock_parts/cell/power_cell = chest.cell
			var/datum/ai_laws/original_laws = M.laws
			if(!M.contains_resident(BM) || !mind_ready(BM, user))
				return

			if(jobban_isbanned(BM, "Cyborg") || QDELETED(src) || QDELETED(BM) || QDELETED(user) || QDELETED(M) || !Adjacent(user))
				if(!QDELETED(M))
					to_chat(user, "<span class='warning'>This [M.name] does not seem to fit!</span>")
				return

			// Offer the constructor an explicit lawset only for ordinary positronic MMIs.
			// Existing Syndicate/InteQ and preprogrammed law datums are left untouched.
			var/list/law_selection
			if(istype(M, /obj/item/mmi/posibrain) && !M.overrides_aicore_laws && M.laws && M.laws.id == DEFAULT_AI_LAWID)
				var/obj/item/mmi/posibrain/P = M
				law_selection = choose_positronic_laws(user, P)
				if(isnull(law_selection))
					return
			var/datum/ai_laws/preset = law_selection?["laws"]
			// Сверяем исходные части и личность после выбора законов и повторно перед переносом.
			var/datum/callback/validate = CALLBACK(src, PROC_REF(can_finish_assembly), user, M, BM, original_laws, contents_check, structure_check)
			if(QDELETED(BM) || (law_selection && jobban_isbanned(BM, "Cyborg")) || !validate.Invoke() || !user.is_holding(M) || M.loc != user || !user.temporarilyRemoveItemFromInventory(M))
				qdel(preset)
				return
			var/mob/living/silicon/robot/O
			if(validate.Invoke() && M.loc == user)
				O = new cyborg_type(loc, src)
			if(QDELETED(O) || !validate.Invoke() || M.loc != user || !M.dock_in_silicon(O, TRUE, validate) || !structure_check.Invoke() || O.mmi != M || M.laws != original_laws)
				qdel(preset)
				if(!QDELETED(O) && !O.mind && !O.key && !O.client && !O.mmi)
					qdel(O)
				if(!QDELETED(user) && !QDELETED(M) && M.loc == user && !user.is_holding(M))
					user.put_in_hands(M)
				return
			O.invisibility = 0
			// Настройки рамы применяются после установки исходного ММИ.
			O.custom_name = created_name
			O.locked = panel_locked
			if(preset)
				QDEL_NULL(M.laws)
				M.laws = preset
				log_law("[key_name(user)] programmed positronic brain laws ([law_selection["mode"]]) at [AREACOORD(user)]: [jointext(M.laws.inherent, " | ")]")
			bind_to_station(O, M)
			if(preset)
				O.post_lawchange(TRUE)

			if(O.mind && O.mind.special_role)
				O.mind.store_memory("As a cyborg, you must obey your silicon laws and master AI above all else. Your objectives will consider you to be dead.")
				to_chat(O, "<span class='userdanger'>You have been robotized!</span>")
				to_chat(O, "<span class='danger'>You must obey your silicon laws and master AI above all else. Your objectives will consider you to be dead.</span>")

			O.job = "Cyborg"

			if(QDELETED(O) || !structure_check.Invoke() || O.mmi != M)
				return
			power_cell.forceMove(O)
			if(QDELETED(O) || QDELETED(power_cell) || power_cell.loc != O)
				return
			O.cell = power_cell
			if(chest?.cell == power_cell)
				chest.cell = null
			O.updatename()
			playsound(O.loc, 'sound/voice/liveagain.ogg', 75, TRUE)
			if(!O.training_origin)
				SSblackbox.record_feedback("amount", "cyborg_birth", 1)
			forceMove(O)
			O.robot_suit = src

			if(!locomotion)
				O.SetLockdown(TRUE)
				to_chat(O, "<span class='warning'>Error: Servo motors unresponsive.</span>")

		else
			to_chat(user, "<span class='warning'>The MMI must go in after everything else!</span>")

	else if(istype(W, /obj/item/borg/upgrade/ai))
		var/obj/item/borg/upgrade/ai/M = W
		if(check_completion())
			if(!chest.cell)
				to_chat(user, "<span class='warning'>The endoskeleton still needs a power cell!</span>")
				return
			if(!isturf(loc))
				to_chat(user, "<span class='warning'>You cannot install[M], the frame has to be standing on the ground to be perfectly precise!</span>")
				return
			if(!user.temporarilyRemoveItemFromInventory(M))
				to_chat(user, "<span class='warning'>[M] is stuck to your hand!</span>")
				return
			qdel(M)
			var/mob/living/silicon/robot/O = new /mob/living/silicon/robot/shell(get_turf(src))

			if(!aisync)
				lawsync = FALSE
				O.set_connected_ai(null)
			else
				if(forced_ai)
					O.set_connected_ai(forced_ai)
				O.notify_ai(AI_SHELL)
			if(!lawsync)
				O.lawupdate = FALSE
				O.make_laws()

			QDEL_NULL(O.cell)
			O.cell = chest.cell
			chest.cell.forceMove(O)
			chest.cell = null
			O.locked = panel_locked
			O.job = "Cyborg"
			forceMove(O)
			O.robot_suit = src
			if(!locomotion)
				O.SetLockdown(TRUE)

	else if(istype(W, /obj/item/pen))
		to_chat(user, "<span class='warning'>You need to use a multitool to name [src]!</span>")
	else
		return ..()

// BLUEMOON POSIBRAIN LAW PICKER v9
// Custom laws live in the positronic MMI and survive subsequent cyborg reconstruction.
// This ID must differ from DEFAULT_AI_LAWID to prevent station lawsync overwriting it.
/datum/ai_laws/ghost_role_custom
	name = "Пользовательский свод позитронного мозга"
	id = "ghost_role_posibrain_custom"
	inherent = list()

/// GHOSTROLE_TRAIT is a *source*, not a boolean trait. Check the source or the role datum.
/obj/item/robot_suit/proc/can_author_ghost_role_laws(mob/living/user)
	if(!user || QDELETED(user) || !user.client || !user.mind)
		return FALSE
	if(user.mind.has_antag_datum(/datum/antagonist/ghost_role))
		return TRUE
	for(var/trait in user.status_traits)
		var/list/mob_trait_sources = user.status_traits[trait]
		if(islist(mob_trait_sources) && (GHOSTROLE_TRAIT in mob_trait_sources))
			return TRUE
	for(var/trait in user.mind.status_traits)
		var/list/mind_trait_sources = user.mind.status_traits[trait]
		if(islist(mind_trait_sources) && (GHOSTROLE_TRAIT in mind_trait_sources))
			return TRUE
	return FALSE

/// Recheck after every blocking prompt. A second person must not be able to finish an
/// assembly which has been moved, or program an MMI which is no longer in the hand.
/obj/item/robot_suit/proc/posibrain_law_setup_valid(mob/living/user, obj/item/mmi/posibrain/P)
	return !QDELETED(src) && !QDELETED(user) && !QDELETED(P) && isturf(loc) && Adjacent(user) && P.loc == user && check_completion() && chest?.cell && P.brainmob

/// Returns null on cancel/stale state; otherwise an associative list, possibly with no new datum.
/obj/item/robot_suit/proc/choose_positronic_laws(mob/living/user, obj/item/mmi/posibrain/P)
	if(!posibrain_law_setup_valid(user, P))
		return null

	var/list/choices = list(
		"Законы станции (по умолчанию)" = "station",
		"NT OS Safeguard (автономный)" = "safeguard",
		"Asimov (автономный)" = "asimov",
		"Corporate (автономный)" = "corporate"
	)
	if(can_author_ghost_role_laws(user))
		choices["Собственный свод законов (гост-роль)"] = "custom"

	var/picked = tgui_input_list(user, "Выберите законы для создаваемого киборга. Автономные своды отключают связь законов с ИИ.", "Программирование позитронного мозга", choices)
	if(!picked || !posibrain_law_setup_valid(user, P))
		return null
	var/mode = choices[picked]
	var/datum/ai_laws/selected
	switch(mode)
		if("station")
			return list("mode" = mode, "laws" = null)
		if("safeguard")
			selected = new /datum/ai_laws/default()
		if("asimov")
			selected = new /datum/ai_laws/default/asimov()
		if("corporate")
			selected = new /datum/ai_laws/default/corporate()
		if("custom")
			if(!can_author_ghost_role_laws(user))
				return null
			var/law_cap = min(8, CONFIG_GET(number/silicon_max_law_amount))
			if(law_cap < 1)
				to_chat(user, span_warning("На сервере отключено добавление законов."))
				return null
			var/law_count = tgui_input_number(user, "Введите количество законов (1-[law_cap]).", "Собственный свод", 3)
			if(isnull(law_count) || !posibrain_law_setup_valid(user, P) || !can_author_ghost_role_laws(user))
				return null
			law_count = clamp(round(law_count), 1, law_cap)
			selected = new /datum/ai_laws/ghost_role_custom()
			for(var/i = 1, i <= law_count, i++)
				var/law_text = stripped_input(user, "Введите текст закона №[i] (не более 350 символов).", "Закон [i]", "", 350)
				if(!posibrain_law_setup_valid(user, P) || !can_author_ghost_role_laws(user) || !length(law_text) || (law_text in selected.inherent))
					to_chat(user, span_warning("Программирование отменено: пустой/повторный закон или условия изменились."))
					qdel(selected)
					return null
				selected.add_inherent_law(law_text)
		else
			return null

	if(!posibrain_law_setup_valid(user, P) || (mode == "custom" && !can_author_ghost_role_laws(user)))
		qdel(selected)
		return null
	return list("mode" = mode, "laws" = selected)

// END BLUEMOON POSIBRAIN LAW PICKER v9

// Учебная рама разрешает автономную личность без подключённого клиента.
/obj/item/robot_suit/proc/mind_ready(mob/living/brain/brain_mob, mob/user)
	return brain_mob.container?.brain_check(user)

/obj/item/robot_suit/proc/assembly_intact(mob/user, turf/position, obj/item/bodypart/chest/robot/torso, obj/item/bodypart/skull, obj/item/bodypart/left_arm, obj/item/bodypart/right_arm, obj/item/bodypart/left_leg, obj/item/bodypart/right_leg, obj/item/stock_parts/cell/power_cell)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || QDELETED(user) || user.incapacitated() || QDELETED(position) || loc != position || !Adjacent(user))
		return FALSE
	if(chest != torso || head != skull || l_arm != left_arm || r_arm != right_arm || l_leg != left_leg || r_leg != right_leg)
		return FALSE
	return !QDELETED(power_cell) && !QDELETED(chest) && chest.loc == src && chest.cell == power_cell && power_cell.loc == chest \
		&& l_arm?.loc == src && r_arm?.loc == src && l_leg?.loc == src && r_leg?.loc == src && head?.loc == src

/obj/item/robot_suit/proc/can_finish_assembly(mob/user, obj/item/mmi/device, mob/living/brain/resident, datum/ai_laws/original_laws, datum/callback/contents_check, datum/callback/structure_check)
	SHOULD_NOT_SLEEP(TRUE)
	return !QDELETED(device) && !QDELETED(original_laws) && device.laws == original_laws && contents_check.Invoke() && structure_check.Invoke() && mind_ready(resident, user)

// Роли, несовместимые с законами, снимаются после подтверждения переноса.
/obj/item/robot_suit/proc/bind_to_station(mob/living/silicon/robot/borg, obj/item/mmi/mmi)
	if(mmi.laws && mmi.laws.id != DEFAULT_AI_LAWID)
		aisync = 0
		lawsync = 0
		borg.load_mmi_laws(mmi)
	if(!aisync)
		lawsync = FALSE
		borg.set_connected_ai(null)
	else
		borg.notify_ai(NEW_BORG)
		if(forced_ai)
			borg.set_connected_ai(forced_ai)
	if(!lawsync)
		borg.lawupdate = 0
		if(mmi.laws.id == DEFAULT_AI_LAWID)
			borg.make_laws()
	borg.mind.remove_antags_for_borging(mmi)

/obj/item/robot_suit/proc/Interact(mob/user)
	ui_interact(user)

/obj/item/robot_suit/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, "Настройка рамы киборга")

/obj/item/robot_suit/ui_data(mob/user)
	return list("sections" = list(tgui_menu_section("Параметры киборга", list(
		tgui_menu_row("Обозначение", created_name || "Default Cyborg", list(tgui_menu_button("Изменить", "Name"))),
		tgui_menu_row("Ведущий ИИ", forced_ai?.name || "Автоматически", list(tgui_menu_button("Выбрать", "Master"))),
		tgui_menu_row("Синхронизация законов", lawsync ? "Включена" : "Отключена", list(tgui_menu_button("Переключить", "Law"))),
		tgui_menu_row("Связь с ИИ", aisync ? "Включена" : "Отключена", list(tgui_menu_button("Переключить", "AI"))),
		tgui_menu_row("Сервоприводы", locomotion ? "Разблокированы" : "Заблокированы", list(tgui_menu_button("Переключить", "Loco"))),
		tgui_menu_row("Замок панели", panel_locked ? "Закрыт" : "Открыт", list(tgui_menu_button("Переключить", "Panel")))
	), "Законы позитронного мозга выбираются при установке; гост-роли могут вводить свои законы.")))

/obj/item/robot_suit/proc/can_configure_frame(mob/user)
	if(!isliving(user) || user.incapacitated() || !Adjacent(user))
		return FALSE
	var/obj/item/tool = user.get_active_held_item()
	return tool?.tool_behaviour == TOOL_MULTITOOL

/obj/item/robot_suit/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..() || !can_configure_frame(usr))
		return

	if(action == "Name")
		var/entered_name = tgui_input_text(usr, "Введите новое обозначение. Пустое поле восстанавливает значение по умолчанию.", "Отладка киборга", src.created_name, trim_input = FALSE)
		if(isnull(entered_name) || QDELETED(src) || !can_configure_frame(usr))
			return
		var/new_name = reject_bad_name(entered_name, 1)
		if(!in_range(src, usr) && src.loc != usr)
			return
		if(new_name)
			created_name = new_name
		else
			created_name = ""
		log_game("[key_name(usr)] renamed [src] ([REF(src)]) to [created_name].")

	else if(action == "Master")
		var/mob/living/silicon/ai/selected_ai = select_active_ai(usr)
		if(QDELETED(src) || !can_configure_frame(usr) || QDELETED(selected_ai))
			return
		forced_ai = selected_ai
		if(!forced_ai)
			to_chat(usr, "<span class='error'>No active AIs detected.</span>")

	else if(action == "Law")
		lawsync = !lawsync
	else if(action == "AI")
		aisync = !aisync
	else if(action == "Loco")
		locomotion = !locomotion
	else if(action == "Panel")
		panel_locked = !panel_locked

	add_fingerprint(usr)
	return TRUE
