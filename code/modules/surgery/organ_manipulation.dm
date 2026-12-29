#define TYPE_INSERT "insert"
#define TYPE_EXTRACT "extract"
#define TYPE_HEAL "heal"

/datum/surgery/organ_manipulation
	name = "Organ manipulation"
	desc = "Хирургическая процедура, выполняемая для имплантации, извлечения или лечения внутренних органов пациента."
	target_mobtypes = list(/mob/living/carbon/human, /mob/living/carbon/monkey)
	possible_locs = list(BODY_ZONE_CHEST, BODY_ZONE_HEAD)
	requires_bodypart_type = BODYPART_ORGANIC
	requires_real_bodypart = 1
	access_steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/saw,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/incise,
	)
	steps = list(/datum/surgery_step/manipulate_organs)
	closing_steps = list(
		/datum/surgery_step/close,
	)
	special_surgery_traits = list(OPERATION_NEED_FULL_ANESTHETIC) // BLUEMOON ADD - операция требует, чтобы пациент находился без сознания
	icon_state = "hemostat"
	radial_priority = SURGERY_RADIAL_PRIORITY_HEAL_STATIC

/datum/surgery/organ_manipulation/soft
	possible_locs = list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	access_steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/incise,
	)

/datum/surgery/organ_manipulation/alien
	name = "Alien organ manipulation"
	possible_locs = list(BODY_ZONE_CHEST, BODY_ZONE_HEAD, BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	target_mobtypes = list(/mob/living/carbon/alien/humanoid)
	access_steps = list(
		/datum/surgery_step/saw,
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/saw,
	)

/datum/surgery/organ_manipulation/mechanic
	name = "Prosthesis organ manipulation"
	possible_locs = list(BODY_ZONE_CHEST, BODY_ZONE_HEAD)
	requires_bodypart_type = BODYPART_ROBOTIC
	access_steps = list(
		/datum/surgery_step/mechanic_open,
		/datum/surgery_step/open_hatch,
		/datum/surgery_step/mechanic_unwrench,
		/datum/surgery_step/prepare_electronics,
	)
	closing_steps = list(
		/datum/surgery_step/mechanic_wrench,
		/datum/surgery_step/mechanic_close,
	)

/datum/surgery/organ_manipulation/mechanic/soft
	possible_locs = list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	access_steps = list(
		/datum/surgery_step/mechanic_open,
		/datum/surgery_step/open_hatch,
		/datum/surgery_step/prepare_electronics,
	)
	closing_steps = list(
		/datum/surgery_step/mechanic_close,
	)

/datum/surgery_step/manipulate_organs
	time = 64
	name = "Манипулировать с Органами"
	repeatable = 1
	implements = list(/obj/item/organ = 100, /obj/item/organ_storage = 100, /obj/item/implanter = 100, /obj/item/stock_parts/cell = 100)
	accept_any_item = TRUE
	stop_implements = TRUE
	preop_sound = 'sound/surgery/organ2.ogg'
	success_sound = 'sound/surgery/organ1.ogg'
	var/list/implements_extract = list(TOOL_HEMOSTAT = 100, TOOL_CROWBAR = 55)
	var/list/implements_heal = list(/obj/item/stack/medical/mesh = 100, /obj/item/stack/medical/ointment = 75, /obj/item/stack/medical/suture = 65, /obj/item/stack/medical/bone_gel = 35, /obj/item/stack/medical/gauze = 15)
	var/current_type
	var/obj/item/organ/I = null
	var/obj/item/carrier
	var/carrier_name
	var/datum/callback/carrier_contents
	var/datum/callback/carrier_patient
	var/obj/item/implant/implant
	var/datum/limb_mount/mount_plan
	var/list/expected_organs
	var/list/selected_anchors
	var/obj/item/socket_device
	var/datum/component/organ_socket/selected_socket
	var/datum/species/socket_form
	var/device_slot

/datum/surgery_step/manipulate_organs/New()
	..()
	implements = implements + implements_extract + implements_heal

/datum/surgery_step/manipulate_organs/Destroy()
	clear_selection()
	return ..()

/datum/surgery_step/manipulate_organs/proc/clear_selection()
	if(!QDELETED(mount_plan) && !mount_plan.installed)
		qdel(mount_plan)
	mount_plan = null
	expected_organs = null
	selected_anchors = null
	implant = null
	I = null
	carrier = null
	carrier_name = null
	carrier_contents = null
	carrier_patient = null
	current_type = null
	socket_device = null
	selected_socket = null
	socket_form = null
	device_slot = null

// Проверяем компонент конкретного экземпляра. Установка использует штатный шанс пересадки.
/datum/surgery_step/manipulate_organs/get_implement_type(obj/item/tool)
	. = ..()
	if(!. && tool.GetComponent(/datum/component/consciousness_carrier))
		return /obj/item/organ

/datum/surgery_step/manipulate_organs/tool_check(mob/user, obj/item/tool)
	implement_type = get_implement_type(tool)
	return !!implement_type

// Проверяем повторно после выбора органа и после ожидания хирургического этапа.
/datum/surgery_step/manipulate_organs/selection_valid(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(QDELETED(user) || QDELETED(target) || QDELETED(tool) || QDELETED(surgery))
		return FALSE
	if(surgery.target != target || surgery.location != target_zone || !user.Adjacent(target) || user.get_active_held_item() != tool)
		return FALSE
	var/obj/item/bodypart/limb = surgery.operated_bodypart
	if(QDELETED(limb) || limb.owner != target || surgery.get_target_bodypart(target, target_zone) != limb)
		return FALSE
	if(!surgery.ignore_clothes && !get_location_accessible(target, target_zone, limb))
		return FALSE
	if(socket_device)
		return socket_selection_valid(user, target, surgery)
	if(implant)
		var/obj/item/implanter/injector = tool
		return !QDELETED(implant) && istype(injector) && injector.imp == implant && implant.loc == injector && !implant.imp_in \
			&& !QDELETED(mount_plan) && mount_plan.expected_parts?[mount_plan.primary_id] == limb && mount_plan.matches(target)
	if(carrier)
		if(QDELETED(carrier) || !carrier_patient?.Invoke(target, carrier) || !target.dna?.species?.accepts_consciousness_carrier(carrier) || (carrier_contents && !carrier_contents.Invoke()))
			return FALSE
		var/carrier_zone = target.dna.species.resolve_organ_zone(ORGAN_SLOT_BRAIN)
		if(!carrier_zone || get_surgery_zone(target, carrier_zone) != target_zone || target.anatomy_limb_id(ORGAN_SLOT_BRAIN, carrier_zone) != limb.limb_slot_id)
			return FALSE
		if(current_type == TYPE_INSERT)
			return carrier == tool && target.can_install_consciousness_carrier(carrier)
		return current_type == TYPE_EXTRACT && target.consciousness_carrier == carrier && target.get_consciousness_component()
	if(QDELETED(I))
		return FALSE
	if(current_type == TYPE_INSERT)
		if(!surgical_item_matches(tool, I))
			return FALSE
		return can_transplant(user, target, target_zone, limb)
	if(!I.accessible_from_limb(limb, target_zone) || ((selected_anchors || I.limb_mount) && !I.limb_mount?.matches_anchors(target, selected_anchors)))
		return FALSE
	if(current_type == TYPE_EXTRACT)
		return !(I.organ_flags & ORGAN_UNREMOVABLE)
	return current_type == TYPE_HEAL && I.allows_surgical_dressing && I.status == ORGAN_ORGANIC && I.damage > 0 && !(I.organ_flags & ORGAN_FAILING)

// Разъём, опора и выбранная деталь должны пережить меню, ожидание и сигналы установки.
/datum/surgery_step/manipulate_organs/proc/socket_selection_valid(mob/user, mob/living/carbon/target, datum/surgery/surgery)
	if(QDELETED(src) || QDELETED(user) || QDELETED(target) || QDELETED(surgery) || QDELETED(socket_device) || QDELETED(selected_socket) || !socket_form?.is_active_on(target))
		return FALSE
	if(surgery.target != target || !surgery.has_current_target() || !user.Adjacent(target) || target.get_organ_socket(device_slot) != selected_socket || selected_socket.parent != target)
		return FALSE
	var/zone = socket_form.resolve_organ_zone(device_slot)
	if(!zone || get_surgery_zone(target, zone) != surgery.location || target.anatomy_limb_id(device_slot, zone) != surgery.operated_bodypart?.limb_slot_id)
		return FALSE
	if(current_type == TYPE_EXTRACT)
		return selected_socket.item == socket_device && socket_device.loc == target
	return current_type == TYPE_INSERT && !selected_socket.item && selected_socket.accepts(socket_device) && (socket_device.loc == target || (socket_device.loc == user && user.get_active_held_item() == socket_device))

/datum/surgery_step/manipulate_organs/proc/can_transplant(mob/user, mob/living/carbon/target, target_zone, obj/item/bodypart/limb)
	if(QDELETED(I) || I.owner || QDELETED(limb) || limb.owner != target || !I.can_insert_into_zone(target_zone, target))
		return FALSE
	if(I.limb_socket)
		if(QDELETED(mount_plan) || mount_plan.expected_parts?[mount_plan.primary_id] != limb || !mount_plan.matches(target, TRUE))
			return FALSE
	else
		if(!expected_organs || target.anatomy_limb_id(I.slot, target_zone) != limb.limb_slot_id)
			return FALSE
		var/list/roles = I.get_organ_slots()
		if(length(roles) != length(expected_organs))
			return FALSE
		for(var/organ_slot in roles)
			var/obj/item/organ/occupant = target.getorganslot(organ_slot)
			if(!(organ_slot in expected_organs) || occupant != expected_organs[organ_slot] || (occupant && (occupant.organ_flags & ORGAN_UNREMOVABLE)))
				return FALSE
	if(!I.useable)
		to_chat(user, span_warning("[I] слишком повреждён для пересадки!"))
		return FALSE
	return TRUE

// Здесь сам орган уже может быть снят с активной руки, а сумка должна оставаться в ней.
/datum/surgery_step/manipulate_organs/proc/can_commit_transplant(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(QDELETED(src) || QDELETED(user) || QDELETED(target) || QDELETED(surgery) || surgery.target != target || !surgery.has_current_target())
		return FALSE
	if(!surgical_item_matches(tool, I) || !user.Adjacent(target) || I.loc != (tool == I ? user : tool) || (tool != I && user.get_active_held_item() != tool))
		return FALSE
	return can_transplant(user, target, target_zone, surgery.operated_bodypart)

/datum/surgery_step/manipulate_organs/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	clear_selection()
	var/obj/item/bodypart/limb = surgery?.operated_bodypart
	if(QDELETED(limb) || limb.owner != target)
		return -1
	if(istype(tool, /obj/item/stock_parts/cell))
		device_slot = ORGAN_SLOT_POWER_CELL
		selected_socket = target.get_organ_socket(device_slot)
		socket_device = tool
		socket_form = target.dna?.species
		current_type = TYPE_INSERT
		if(!selection_valid(user, target, target_zone, tool, surgery))
			to_chat(user, span_warning("В этой области нет свободного совместимого разъёма аккумулятора."))
			return -1
		display_results(user, target, span_notice("Вы начинаете устанавливать батарею в тело [target]."),
			"[user] начинает устанавливать батарею в тело [target].", "[user] оперирует [target].")
		return
	if(istype(tool, /obj/item/implanter))
		var/obj/item/implanter/injector = tool
		implant = injector.imp
		if(QDELETED(implant) || implant.loc != injector)
			return -1
		current_type = TYPE_INSERT
		mount_plan = implant.choose_limb_mount(limb, user)
		if(!selection_valid(user, target, target_zone, tool, surgery))
			to_chat(user, span_warning("Не выбрано совместимое свободное гнездо для импланта."))
			return -1
		display_results(user, target, span_notice("Вы готовите [implant] к установке в выбранное гнездо."),
			"[user] готовит имплант для [target].", "[user] оперирует [target].")
		return
	var/datum/component/consciousness_carrier/carrier_component = tool?.GetComponent(/datum/component/consciousness_carrier)
	if(carrier_component && !(implement_type in implements_extract) && !(implement_type in implements_heal))
		carrier = tool
		remember_carrier(target, carrier_component)
		carrier_name = carrier_component.display_name || carrier.name
		current_type = TYPE_INSERT
		if(!selection_valid(user, target, target_zone, tool, surgery))
			to_chat(user, span_warning("Здесь нельзя установить «[carrier_name]»."))
			return -1
		display_results(user, target, span_notice("Вы начинаете устанавливать «[carrier_name]» в тело [target]."),
			"[user] начинает устанавливать «[carrier_name]» в тело [target].",
			"[user] оперирует [target].")
		return
	if(istype(tool, /obj/item/organ_storage))
		preop_sound = initial(preop_sound)
		success_sound = initial(success_sound)
		if(length(tool.contents) != 1)
			to_chat(user, span_notice("В [tool] должен находиться ровно один орган."))
			return -1
		I = tool.contents[1]
		if(!isorgan(I))
			to_chat(user, span_notice("Вы не можете поместить [I] в [ru_kogo_zone(target_zone)] [target]!"))
			return -1
	else if(isorgan(tool))
		I = tool
	if(I)
		current_type = TYPE_INSERT
		preop_sound = 'sound/surgery/hemostat1.ogg'
		success_sound = 'sound/surgery/organ2.ogg'
		if(I.limb_socket)
			mount_plan = I.choose_limb_mount(limb, user, TRUE)
		else
			expected_organs = list()
			for(var/role in I.get_organ_slots())
				expected_organs[role] = target.getorganslot(role)
		if(!selection_valid(user, target, target_zone, tool, surgery))
			to_chat(user, span_warning("Не удалось подобрать доступное место для [I]."))
			return -1
		display_results(user, target, span_notice("Вы начинаете пересаживать [I] в [ru_kogo_zone(target_zone)] [target]..."),
			"[user] начинает пересадку [I] в [ru_kogo_zone(target_zone)] [target].",
			"[user] начинает что-то запихивать в [ru_kogo_zone(target_zone)] [target].")
		return

	if(implement_type in implements_extract)
		current_type = TYPE_EXTRACT
	else if(implement_type in implements_heal)
		current_type = TYPE_HEAL
	else
		return -1

	var/list/organs = list()
	var/list/option_counts = list()
	var/list/anchors = list()
	var/list/sockets = list()
	if(current_type == TYPE_EXTRACT)
		for(var/slot in target.dna?.species?.organ_sockets)
			var/datum/component/organ_socket/socket = target.get_organ_socket(slot)
			var/obj/item/device = socket?.item
			var/zone = target.dna.species.resolve_organ_zone(slot)
			if(QDELETED(device) || target.anatomy_limb_id(slot, zone) != limb.limb_slot_id || get_surgery_zone(target, zone) != target_zone)
				continue
			organs[avoid_assoc_duplicate_keys(device.name, option_counts)] = device
			sockets[device] = socket
	var/obj/item/installed_carrier = target.consciousness_carrier
	if(current_type == TYPE_EXTRACT && !QDELETED(installed_carrier) && target.has_brain_in_bodypart(limb.limb_slot_id) && get_surgery_zone(target, target.get_anatomy_zone(ORGAN_SLOT_BRAIN)) == target_zone)
		carrier_component = target.get_consciousness_component()
		if(carrier_component)
			remember_carrier(target, carrier_component)
			carrier_name = target.get_brain_name()
			organs[avoid_assoc_duplicate_keys(carrier_name, option_counts)] = installed_carrier
	for(var/obj/item/organ/organ as anything in target.getorganszone(target_zone))
		if(!organ.accessible_from_limb(limb, target_zone))
			continue
		if(current_type == TYPE_EXTRACT && (organ.organ_flags & ORGAN_UNREMOVABLE))
			continue
		if(current_type == TYPE_HEAL && (organ.status != ORGAN_ORGANIC || !organ.allows_surgical_dressing))
			continue
		organ.on_find(user)
		if(!QDELETED(organ) && organ.owner == target)
			organs[avoid_assoc_duplicate_keys(organ.ru_name || organ.name, option_counts)] = organ
			if(organ.limb_mount)
				anchors[organ] = organ.limb_mount.capture_anchors(target)

	if(!length(organs))
		to_chat(user, span_warning("В выбранной зоне нет доступных органов."))
		return -1
	var/selection = show_radial_menu(user, target, organs, require_near = TRUE, tooltips = TRUE)
	if(!selection)
		return -1
	if(installed_carrier && organs[selection] == installed_carrier)
		carrier = installed_carrier
	else if(sockets[organs[selection]])
		socket_device = organs[selection]
		selected_socket = sockets[socket_device]
		device_slot = selected_socket.slot
		socket_form = target.dna.species
	else
		I = organs[selection]
		selected_anchors = anchors[I]
	if(!selection_valid(user, target, target_zone, tool, surgery))
		return -1

	if(socket_device)
		display_results(user, target, span_warning("Вы начинаете извлекать батарею у [target]. Пациент может потерять питание."),
			"[user] начинает извлекать батарею у [target].", "[user] оперирует [target].")
		return
	if(carrier)
		display_results(user, target, span_warning("Вы начинаете извлекать «[carrier_name]» у [target]. Без этого предмета пациент погибнет!"),
			"[user] начинает извлекать «[carrier_name]» у [target].",
			"[user] оперирует [target].")
		return
	if(current_type == TYPE_EXTRACT)
		display_results(user, target, span_notice("Вы начинаете извлекать [I] у [target] ([ru_parse_zone(target_zone)])..."),
			"[user] начинает извлекать [I] у [target] ([ru_parse_zone(target_zone)]).",
			"[user] начинает извлекать что-то у [target] ([ru_parse_zone(target_zone)]).")
		// Нестабильный базовый киберорган может рвануть уже при попытке извлечения.
		I.try_basic_cybernetic_detonation(25, target)
		return

	if(I.organ_flags & ORGAN_FAILING)
		to_chat(user, span_warning("Некроз проник слишком глубоко в ткани органа, нет надежды на восстановление..."))
		return -1
	if(!I.damage)
		to_chat(user, span_notice("Орган цел и не требует восстановления."))
		return -1
	display_results(user, target, span_notice("Вы пытаетесь исцелить [I], нанося [tool] на повреждения..."),
		"[user] начинает наносить [tool], пытаясь исцелить [I] у [target].",
		"[user] начинает лечить [target] ([ru_parse_zone(target_zone)]).")

// Снимок делается до меню. В подключённом устройстве личность находится у пациента.
/datum/surgery_step/manipulate_organs/proc/remember_carrier(mob/living/carbon/target, datum/component/consciousness_carrier/component)
	carrier_contents = component.capture_contents()
	carrier_patient = CALLBACK(src, PROC_REF(same_carrier_patient), target, target.dna.species, target.mind, target.key, component)

/datum/surgery_step/manipulate_organs/proc/same_carrier_patient(mob/living/carbon/patient, datum/species/species, datum/mind/person, patient_key, datum/component/consciousness_carrier/component, mob/living/carbon/target, obj/item/device)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(patient) || patient != target || QDELETED(species) || target.dna?.species != species || QDELETED(component) || device.GetComponent(/datum/component/consciousness_carrier) != component)
		return FALSE
	return target.mind == person && target.key == patient_key && (!person || (!QDELETED(person) && person.current == target))

/datum/surgery_step/manipulate_organs/proc/can_commit_carrier(mob/user, mob/living/carbon/target, datum/surgery/surgery, obj/item/device, obj/item/tool)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || QDELETED(target) || QDELETED(user) || QDELETED(device) || carrier != device || QDELETED(surgery))
		return FALSE
	if(surgery.target != target || !surgery.has_current_target() || !user.Adjacent(target) || !carrier_patient?.Invoke(target, device))
		return FALSE
	if(!surgery.ignore_clothes && !get_location_accessible(target, surgery.location, surgery.operated_bodypart))
		return FALSE
	if(current_type == TYPE_INSERT)
		return tool == device && (!carrier_contents || carrier_contents.Invoke())
	// При снятии предмет может уже готовить пустого получателя. Его проверяет сам предмет.
	return current_type == TYPE_EXTRACT && device.loc == target && target.consciousness_carrier == device && !QDELETED(tool) && user.get_active_held_item() == tool

/datum/surgery_step/manipulate_organs/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(socket_device)
		if(!selection_valid(user, target, target_zone, tool, surgery))
			return FALSE
		var/obj/item/device = socket_device
		var/title = device.name
		if(current_type == TYPE_INSERT)
			var/datum/callback/check = CALLBACK(src, PROC_REF(socket_selection_valid), user, target, surgery)
			if(!selected_socket.install(device, user, validate = check))
				return FALSE
			log_combat(user, target, "surgically installed [title] in")
			to_chat(user, span_notice("Вы устанавливаете [title] в тело [target]."))
		else
			if(selected_socket.disconnect() != device || !device?.is_unclaimed_in(target))
				return FALSE
			device.forceMove(target.drop_location())
			if(!QDELETED(user) && !QDELETED(device) && user.Adjacent(device))
				user.put_in_hands(device, merge_stacks = FALSE)
			log_combat(user, target, "surgically removed [title] from")
			to_chat(user, span_notice("Вы извлекаете [title] у [target]."))
		if(!QDELETED(src))
			clear_selection()
		return TRUE
	if(!selection_valid(user, target, target_zone, tool, surgery))
		return FALSE
	if(implant)
		var/obj/item/implanter/injector = tool
		var/obj/item/implant/selected = implant
		var/installed = selected.install_limb_module(mount_plan, user)
		if(!QDELETED(injector))
			injector.check_implant(selected)
		if(!installed || QDELETED(src))
			return FALSE
		clear_selection()
		return TRUE
	if(carrier)
		var/obj/item/device = carrier
		var/title = carrier_name
		var/datum/callback/check = CALLBACK(src, PROC_REF(can_commit_carrier), user, target, surgery, device, tool)
		if(current_type == TYPE_INSERT)
			if(!user.temporarilyRemoveItemFromInventory(device) || QDELETED(device) || device.loc != user)
				return FALSE
			if(!check.Invoke() || !target.install_consciousness_carrier(device, validate = check, return_to = user))
				if(!QDELETED(user) && !QDELETED(device) && device.loc == user)
					user.put_in_hands(device, merge_stacks = FALSE)
				return FALSE
			log_combat(user, target, "surgically installed [title] in")
			to_chat(user, span_notice("Вы устанавливаете «[title]» в тело [target]."))
		else
			var/atom/output = target.drop_location()
			if(target.remove_consciousness_carrier(validate = check) != device || QDELETED(device))
				return FALSE
			log_combat(user, target, "surgically removed [title] from")
			if(!QDELETED(user) && device.loc == output && user.Adjacent(device))
				user.put_in_hands(device, merge_stacks = FALSE)
			to_chat(user, span_notice("Вы извлекаете «[title]» у [target]."))
		if(!QDELETED(src))
			clear_selection()
		return TRUE
	switch(current_type)
		if(TYPE_INSERT)
			if(tool == I && !user.temporarilyRemoveItemFromInventory(I, TRUE))
				return FALSE
			var/installed = FALSE
			if(can_commit_transplant(user, target, target_zone, tool, surgery))
				if(mount_plan)
					installed = I.install_limb_module(mount_plan, user, replace_current = TRUE)
				else
					I.prepare_insert(target, target_zone)
					if(can_commit_transplant(user, target, target_zone, tool, surgery))
						// У мозга третий позиционный аргумент управляет переносом личности.
						I.Insert(target, drop_if_replaced = TRUE)
						installed = !QDELETED(I) && I.owner == target && target.getorganslot(I.slot) == I
			if(!installed)
				if(tool == I && !QDELETED(I) && !I.owner && !QDELETED(user) && I.loc == user)
					user.put_in_hands(I)
				return FALSE
			mount_plan = null
			display_results(user, target, span_notice("Вы пересаживаете [I] в [ru_kogo_zone(target_zone)] [target]."),
				"[user] пересаживает [I] в [ru_kogo_zone(target_zone)] [target]!",
				"[user] пересаживает что-то в [ru_kogo_zone(target_zone)] [target]!")
		if(TYPE_EXTRACT)
			I.Remove()
			if(QDELETED(I) || I.owner || QDELETED(user) || QDELETED(target))
				return FALSE
			if(!I.loc || I.loc == target || I.loc == target.drop_location())
				user.put_in_hands(I)
			display_results(user, target, span_notice("Вы успешно извлекаете [I] у [target] ([ru_parse_zone(target_zone)])."),
				"[user] успешно извлекает [I] у [target] ([ru_parse_zone(target_zone)])!",
				"[user] успешно извлекает что-то у [target] ([ru_parse_zone(target_zone)])!")
			log_combat(user, target, "surgically removed [I.name] from", addition="INTENT: [uppertext(user.a_intent)]")
		if(TYPE_HEAL)
			if(!I.apply_surgical_dressing(tool))
				return FALSE
			display_results(user, target, span_notice("Вы завершили лечение [I] у [target]."),
				"[user] завершает лечение [I] у [target]!",
				"[user] закончил что-то делать внутри [target]!")

	return TRUE

#undef TYPE_INSERT
#undef TYPE_EXTRACT
#undef TYPE_HEAL
