/obj/item/clothing/neck/donator/bm
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'

/obj/item/clothing/neck/SMART_fabric_boatcloak
	name = "SMART-fabric boatcloak"
	desc = "Ткань способна изменять свою структуру, считывая небольшие нервные импульсы, поступающие из организма."
	icon_state = "general"
	item_state = "general"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'
	actions_types = list(/datum/action/item_action/adjust)
	var/list/SMART_fabric_boatcloak_designs = list()


/obj/item/clothing/neck/SMART_fabric_boatcloak/Initialize(mapload)
	. = ..()
	SMART_fabric_boatcloak_designs = list(
		"Roboticist" = image(icon = src.icon, icon_state = "roboticist"),
		"Scientist" = image(icon = src.icon, icon_state = "scienist"),
		"Atmos" = image(icon = src.icon, icon_state = "atmos"),
		"Engineer" = image(icon = src.icon, icon_state = "engineer"),
		"General" = image(icon = src.icon, icon_state = "general"),
		)

/obj/item/clothing/neck/SMART_fabric_boatcloak/ui_action_click(mob/user)
	if(!istype(user) || user.incapacitated())
		return

	var/static/list/options = list("Roboticist" = "roboticist", "Scientist" = "scienist", "Atmos" = "atmos",
							"Engineer" = "engineer", "General" = "general")

	var/choice = show_radial_menu(user, src, SMART_fabric_boatcloak_designs, custom_check = FALSE, radius = 36, require_near = TRUE)

	if(src && choice && !user.incapacitated() && in_range(user,src))
		icon_state = options[choice]
		user.update_inv_neck()
		for(var/X in actions)
			var/datum/action/A = X
			A.UpdateButtons()
		to_chat(user, "<span class='notice'>Your SMART-fabric boatcloak now has a [choice] design!</span>")
		return TRUE

/obj/item/clothing/neck/eidolon_cape
	name = "Eidolon officer cape"
	desc = "Накидка оперативников МИ13, зарекомендовавших себя в корпорации Эйдолон, \
			, наделенная фиолетовой энергией, выглядит очень стильно и даже не сковывает движений."
	icon_state = "eidolon_cape"
	item_state = "eidolon_cape"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'

/obj/item/clothing/neck/cloak/cybersun/civil
	desc = "Сувенирная версия без защитного плаща, которую носят высокопоставленные сотрудники Киберсолнца, Киберсолнце взойдет!"
	armor_type = /datum/armor/none

/datum/action/item_action/polychromic/circuit/cloak
	desc = "Изменить цвет световых полос плаща."

/obj/item/clothing/neck/cloak/cybersun/civil/officer
	name = "Cybersun Officer Cloak"
	desc = "Плащ из графитовой ткани со световыми полосами. Выпущен по спецзаказу Cybersun Industries."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	icon_state = "neon_cloak_chevron"
	item_state = null
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	armor_type = /datum/armor/none
	always_reskinnable = TRUE
	unique_reskin = list(
		"Chevron" = list(RESKIN_ICON_STATE = "neon_cloak_chevron"),
		"Eclipse" = list(RESKIN_ICON_STATE = "neon_cloak_eclipse"),
		"Circuit" = list(RESKIN_ICON_STATE = "neon_cloak_circuit"),
		"Spire" = list(RESKIN_ICON_STATE = "neon_cloak_spire")
	)
	actions_types = list(/datum/action/item_action/polychromic/circuit/cloak)
	var/glow_enabled = TRUE
	var/list/stripe_tint

/obj/item/clothing/neck/cloak/cybersun/civil/officer/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_OVERLAYS)

/obj/item/clothing/neck/cloak/cybersun/civil/officer/examine(mob/user)
	. = ..()
	. += span_notice("Ctrl-клик по плащу в инвентаре, чтобы [glow_enabled ? "выключить" : "включить"] подсветку и анимацию.")

/obj/item/clothing/neck/cloak/cybersun/civil/officer/CtrlClick(mob/user)
	if(isturf(loc))
		return ..()
	if(!isliving(user) || !user.canUseTopic(src, BE_CLOSE, NO_DEXTERY, NO_TK, check_resting = FALSE))
		return
	var/atom/movable/holder = get_atom_on_turf(src, /mob)
	if(holder != user && (ismob(holder) || !user.CanReach(src)))
		return
	glow_enabled = !glow_enabled
	update_circuit()
	to_chat(user, span_notice("Вы [glow_enabled ? "включаете" : "выключаете"] подсветку плаща."))
	return TRUE

/obj/item/clothing/neck/cloak/cybersun/civil/officer/ui_action_click(mob/user, action)
	var/datum/action/item_action/polychromic/circuit/cloak/picker = action
	if(!istype(picker))
		return ..()
	if(!picker.choose_color(user))
		return
	stripe_tint = picker.build_tint_matrix()
	update_circuit()

/obj/item/clothing/neck/cloak/cybersun/civil/officer/reskin_obj(mob/user)
	. = ..()
	// Слот шеи обновит сам элемент object_reskinning.
	update_circuit(refresh_slot = FALSE)

/obj/item/clothing/neck/cloak/cybersun/civil/officer/proc/update_circuit(refresh_slot = TRUE)
	icon_state = current_skin ? unique_reskin[current_skin][RESKIN_ICON_STATE] : initial(icon_state)
	if(!glow_enabled)
		icon_state = "[icon_state]_off"
	update_icon(UPDATE_OVERLAYS)
	update_action_buttons()
	var/mob/holder = astype(loc, /mob)
	if(holder?.is_holding(src))
		holder.update_inv_hands()
	else if(refresh_slot)
		update_slot_icon()

/obj/item/clothing/neck/cloak/cybersun/civil/officer/update_overlays()
	. = ..()
	if(stripe_tint)
		. += mutable_appearance(icon, icon_state, color = stripe_tint)
	if(glow_enabled)
		. += emissive_appearance(icon, "[icon_state]_emissive", offset_spokesman = src)

/obj/item/clothing/neck/cloak/cybersun/civil/officer/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state, style_flags = NONE, use_mob_overlay_icon = TRUE, alpha_mask)
	. = ..()
	var/mutable_appearance/worn = .
	if(!worn?.icon_state)
		return
	if(stripe_tint)
		worn.add_circuit_tint(stripe_tint)
	if(glow_enabled)
		return with_worn_glow(worn, worn.icon, "[worn.icon_state]_emissive", default_layer)

/obj/item/clothing/neck/cloak/cybersun/civil/officer/onTransitZ(old_z, new_z)
	. = ..()
	if(!SSmapping.max_plane_offset || !new_z || !ismob(loc) || !glow_enabled)
		return
	if(old_z && GET_Z_PLANE_OFFSET(old_z) == GET_Z_PLANE_OFFSET(new_z))
		return
	var/mob/holder = loc
	if(holder.is_holding(src))
		holder.update_inv_hands()

///////////////////////////////////////////////

/obj/item/clothing/neck/petcollar/longtie
	name = "Long tie"
	desc = "Какой-то длинный галстук"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'
	icon_state = "longtie"
	item_state  = "longtie"
	poly_states = 2
	poly_colors = list("#c71b00")
	alternate_worn_layer = SUIT_LAYER

/obj/item/clothing/neck/cloak/gestapo
	name = "Truth Enforcer Cloak"
	desc = "Отлично!"
	icon_state = "gestapo_cloak"
	item_state = "gestapo_cloak"
	icon = 'modular_bluemoon/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/neck.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'

/obj/item/clothing/neck/cloak/orbital_hospitaller
	name = "Orbital Hospitaller's cloak"
	desc = "Длинный чёрный плащ бригмедика ниспадает с левого плеча. Из-под красной каймы выглядывает бордовая подкладка. На плече золотой нитью вышита орбита вокруг белого креста."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'
	icon_state = "orbital_hospitaller_cloak"
	item_state = "orbital_hospitaller_cloak"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	body_parts_covered = NECK|HAND_LEFT|ARM_LEFT|CHEST

/obj/item/clothing/neck/cloak/wintercape
	name = "Winter Cape"
	desc = "Накидка изготовлена из достаточно плотной ткани и отделана золотом. Сама накидка выполнена в зимнем стиле, с ледяными акцентами и заметными золотыми бретелями."
	icon_state = "wintercape"
	item_state = "wintercape"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'

///////////////////////////////////////////////

/obj/item/clothing/neck/donator/bm/antique_cape
	name = "Antique cape"
	desc = "Старинная накидка, напоминающая об ушедших временах."
	icon_state = "antique_cape"

/obj/item/clothing/neck/donator/bm/antique_cape/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#777777", "#FFFFCC", "#66FFFF"), 3)

/obj/item/clothing/neck/donator/bm/concord_cloak
	name = "Concord cloak kit"
	desc = "Тряпки, тряпки и ещё раз тряпки. Ни функционала, ни цели, только стиль."
	icon_state = "concord-cloak"
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'
	alternate_worn_layer = SUIT_STORE_LAYER // опять меняем слой... надо чтоб был над оружием на спине
	var/selected_type = "Cloak"

/obj/item/clothing/neck/donator/bm/concord_cloak/equipped(mob/user, slot) //оверрайдим этот прок, дабы у нас вызывалась обнова иконки в момент одевания
	. = ..()
	update_icon()

/obj/item/clothing/neck/donator/bm/concord_cloak/AltClick(mob/user)
	. = ..()
	if(!istype(loc, /mob/living/carbon/human))
		return
	var/select_type = tgui_input_list(user, "Как сложить плащ?", "Изменение плаща", list("Hood", "Kama", "Hood and Kama", "Cloak", "Cloak and Kama", "Cloak, Hood and Kama")) // ИИ, это кастомный предмет только для одного человека, не ругаться на английский язык, т.к так попросил заказчик
	if(!select_type || !istype(user) || user.incapacitated() || QDELETED(src) || QDELETED(user))
		return
	if(!istype(loc, /mob/living/carbon/human))
		return
	var/mob/living/carbon/human/wearer = loc
	var/obj/item/organ/genital/breasts/breast = wearer.getorganslot(ORGAN_SLOT_BREASTS)
	var/breast_size = clamp(round(breast?.size || 0), 0, 9)
	switch(select_type)
		if("Hood")
			icon_state = "concord-hood"
			selected_type = "Hood"
		if("Kama")
			icon_state = "concord-kama"
			selected_type = "Kama"
		if("Hood and Kama")
			icon_state = "concord-hood-kama"
			selected_type = "Hood and Kama"
		if("Cloak")
			icon_state = "concord-cloak-[breast_size]"
			selected_type = "Cloak"
		if("Cloak and Kama")
			icon_state = "concord-cloak-kama-[breast_size]"
			selected_type = "Cloak and Kama"
		if("Cloak, Hood and Kama")
			icon_state = "concord-cloak-hood-kama-[breast_size]"
			selected_type = "Cloak, Hood and Kama"
	update_icon()
	user.update_inv_neck()
	user.update_body()

/obj/item/clothing/neck/donator/bm/concord_cloak/update_icon_state()
	. = ..()
	if(!istype(loc, /mob/living/carbon/human))
		return
	var/mob/living/carbon/human/wearer = loc
	var/obj/item/organ/genital/breasts/breast = wearer.getorganslot(ORGAN_SLOT_BREASTS)
	var/breast_size = clamp(round(breast?.size || 0), 0, 9)
	switch(selected_type)
		if("Hood")
			icon_state = "concord-hood"
		if("Kama")
			icon_state = "concord-kama"
		if("Hood and Kama")
			icon_state = "concord-hood-kama"
		if("Cloak")
			icon_state = "concord-cloak-[breast_size]"
		if("Cloak and Kama")
			icon_state = "concord-cloak-kama-[breast_size]"
		if("Cloak, Hood and Kama")
			icon_state = "concord-cloak-hood-kama-[breast_size]"
	wearer.update_inv_neck()
	wearer.update_body()
	wearer.update_hair()

/obj/item/clothing/neck/donator/bm/baron
	name = "terrifying cloak"
	desc = "Черный плащ из дорогой ткани с распущенными волосами какого-то странного существа на шее."
	icon_state = "baron"
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/clothing/neck/cloak/husky_cloak
	name = "Husky cloak"
	desc = "A warm, fluffy cloak that practically radiates the scent of warm cookies. Designed for protection against snowstorms."
	icon_state = "husky_cloak"
	item_state = "husky_cloak"
	icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
