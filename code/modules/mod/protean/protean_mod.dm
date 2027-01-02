/datum/mod_theme/protean
	name = "protean"
	resistance_flags = LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	module_blacklist = list(/obj/item/mod/module/reagent_scanner)

/obj/item/mod/control/pre_equipped/protean
	name = "MOD control unit"
	desc = "An integrated nanomachine housing. Its owner can retreat inside to recover and assist another wearer."
	theme = /datum/mod_theme/protean
	applied_core = /obj/item/mod/core/protean
	equip_cell = null
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	initial_modules = list(/obj/item/mod/module/storage/extended, /obj/item/mod/module/protean_servo, /obj/item/mod/module/protean_kinetic_recharger, /obj/item/mod/module/protean_paint)
	var/modlocked = FALSE
	COOLDOWN_DECLARE(movement_cooldown)
	var/obj/item/mod/control/stored_modsuit
	var/list/cached_modules = list()
	var/list/native_modules = list()
	var/datum/mod_theme/stored_theme
	var/stored_skin
	var/obj/item/modular_computer/pda/protean/integrated_pda

/obj/item/mod/control/pre_equipped/protean/Initialize(mapload, new_theme, new_skin)
	. = ..()
	resistance_flags |= INDESTRUCTIBLE // тема перезаписывает флаги при setup_theme, возвращаем защиту корпуса
	ADD_TRAIT(src, TRAIT_NODROP, PROTEAN_TRAIT)
	AddElement(/datum/element/strippable/protean, GLOB.strippable_human_items)
	integrated_pda = new /obj/item/modular_computer/pda/protean(core)

/obj/item/mod/control/pre_equipped/protean/Destroy()
	QDEL_NULL(integrated_pda)
	var/obj/item/mod/core/protean/protean_core = core
	var/mob/living/carbon/human/human = protean_core?.linked_protean
	if(human)
		if(human.remote_control == src)
			human.remote_control = null
		if(human.loc == src)
			var/obj/item/organ/brain/protean/brain = human.getorganslot(ORGAN_SLOT_BRAIN)
			if(istype(brain))
				brain.set_transform_traits(FALSE)
			release_folded_body(human, drop_location())
			// Свёрнутый Protean не переживает уничтожение своего корпуса:
			// наниты внутри разлетаются вместе с костюмом, а не выбрасываются живыми.
			if(istype(brain) && brain.installed_in(human) && !brain.dead)
				brain.dead = TRUE
				qdel(human.getorganslot(ORGAN_SLOT_STOMACH))
				human.visible_message(span_warning("[human] разлетается облаком нанитов вместе с уничтоженным корпусом!"))
				human.death()
		set_protean_modsuit(human, null)
		// Живой Protean вне костюма восстанавливает корпус из наномассы:
		// МОД нельзя навсегда потерять уничтожением слота сумки.
		var/obj/item/organ/brain/protean/live_brain = human.getorganslot(ORGAN_SLOT_BRAIN)
		if(!QDELING(human) && human.stat != DEAD && isprotean(human) && istype(live_brain) && !live_brain.dead)
			var/datum/species/mammal/protean/species = human.dna?.species
			species?.equip_modsuit(human)
	var/obj/item/mod/control/other = release_stored_modsuit()
	if(!QDELETED(other))
		// Родитель уничтожит всё, что осталось в списке установленных модулей.
		var/atom/fallback = drop_location()
		return_borrowed_modules(other, fallback)
		if(!QDELETED(other) && !other.loc)
			other.forceMove(fallback)
	for(var/obj/item/mod/module/module in take_cached_modules())
		module.forceMove(drop_location())
	cached_modules = null
	native_modules = null
	stored_theme = null
	stored_skin = null
	return ..()

// При уничтожении корпуса тело должно покинуть contents даже вне карты, где forceMove(null) ничего не делает.
/obj/item/mod/control/pre_equipped/protean/proc/release_folded_body(mob/living/carbon/human/body, atom/destination)
	if(QDELETED(body) || body.loc != src)
		return
	if(!QDELETED(destination))
		body.forceMove(destination)
	if(!QDELETED(body) && body.loc == src)
		body.moveToNullspace()
	if(!QDELETED(body))
		body.SetStun(0)

/obj/item/mod/control/pre_equipped/protean/proc/get_protean() as /mob/living/carbon/human
	var/obj/item/mod/core/protean/protean_core = core
	return protean_core?.linked_protean

/obj/item/mod/control/pre_equipped/protean/proc/set_distress_signal(enabled)
	var/mutable_appearance/light = mutable_appearance('modular_bluemoon/icons/mob/protean/distress_light.dmi', "distress")
	cut_overlay(light)
	if(enabled)
		add_overlay(light)

/obj/item/mod/control/pre_equipped/protean/can_replace_cell()
	return FALSE

/obj/item/mod/control/proc/get_module_power_factor()
	return 1

/obj/item/mod/control/pre_equipped/protean/get_module_power_factor()
	return PROTEAN_MODULE_POWER_FACTOR

/obj/item/mod/control/pre_equipped/protean/update_cell_alert()
	wearer?.clear_alert("mod_charge")

/obj/item/mod/control/pre_equipped/protean/emag_act(mob/user, obj/item/card/emag/emag_card)
	return FALSE

/obj/item/mod/control/pre_equipped/protean/equipped(mob/user, slot)
	. = ..()
	if(slot != ITEM_SLOT_BACK)
		return
	if(user == get_protean() || modlocked)
		ADD_TRAIT(src, TRAIT_NODROP, PROTEAN_TRAIT)
	else
		REMOVE_TRAIT(src, TRAIT_NODROP, PROTEAN_TRAIT)

/obj/item/mod/control/pre_equipped/protean/proc/drop_suit()
	// Принудительное снятие обходит NODROP, но его всё ещё может отменить сигнал инвентаря.
	if(wearer && !wearer.dropItemToGround(src, TRUE))
		return FALSE
	if(QDELETED(src) || wearer)
		return FALSE
	REMOVE_TRAIT(src, TRAIT_NODROP, PROTEAN_TRAIT)
	return TRUE

/obj/item/mod/control/pre_equipped/protean/proc/toggle_lock()
	modlocked = !modlocked
	if(modlocked || wearer == get_protean())
		ADD_TRAIT(src, TRAIT_NODROP, PROTEAN_TRAIT)
	else
		REMOVE_TRAIT(src, TRAIT_NODROP, PROTEAN_TRAIT)

/obj/item/mod/control/pre_equipped/protean/proc/obeys(mob/user)
	if(!modlocked || !is_active() || user == get_protean())
		return TRUE
	balloon_alert(user, "refuses to listen!")
	return FALSE

/obj/item/mod/control/pre_equipped/protean/choose_deploy(mob/user)
	if(obeys(user))
		return ..()

/obj/item/mod/control/pre_equipped/protean/quick_toggle_parts(mob/user)
	if(obeys(user))
		return ..()

/obj/item/mod/control/pre_equipped/protean/conceal(mob/user, part, force = FALSE)
	if(force || obeys(user))
		return ..()

/obj/item/mod/control/pre_equipped/protean/toggle_activate(mob/user, force_deactivate = FALSE)
	if(!force_deactivate && !obeys(user))
		return FALSE
	var/mob/living/carbon/human/human = get_protean()
	if(!is_active() && human?.has_status_effect(/datum/status_effect/protean_low_power_mode))
		balloon_alert(user, "энергосбережение или восстановление формы")
		return FALSE
	return ..()

/obj/item/mod/control/pre_equipped/protean/ui_status(mob/user, datum/ui_state/state)
	if(user == get_protean() && user.loc == src)
		return GLOB.protean_internal_state.can_use_topic(src, user)
	return ..()

/obj/item/mod/control/pre_equipped/protean/ui_state(mob/user)
	if(user == get_protean() && user.loc == src)
		return GLOB.protean_internal_state
	return ..()

/obj/item/mod/control/pre_equipped/protean/attackby(obj/item/item, mob/living/user, params)
	if(istype(item, /obj/item/organ/stomach/protean))
		return install_refactory(item, user)
	if(!istype(item, /obj/item/mod/control) && !istype(item, /obj/item/mod/construction/armor))
		return ..()
	if(is_active() || is_activating() || stored_modsuit)
		balloon_alert(user, "deactivate and remove absorbed suit!")
		return TRUE
	if(istype(item, /obj/item/mod/control) && !can_assimilate_modsuit(item))
		balloon_alert(user, "несовместимый MOD")
		return TRUE
	if(!do_after(user, PROTEAN_ASSIMILATE_TIME, src) || QDELETED(item) || !user.is_holding(item) || is_active() || is_activating() || stored_modsuit)
		return TRUE
	if(istype(item, /obj/item/mod/control))
		assimilate_modsuit(user, item)
		return TRUE
	var/obj/item/mod/construction/armor/plating = item
	if(!user.temporarilyRemoveItemFromInventory(plating))
		return TRUE
	change_theme(GLOB.mod_themes[plating.theme])
	qdel(plating)
	return TRUE

/obj/item/mod/control/pre_equipped/protean/proc/install_refactory(obj/item/organ/stomach/protean/stomach, mob/living/user)
	var/mob/living/carbon/human/human = get_protean()
	var/obj/item/organ/brain/protean/brain = human?.getorganslot(ORGAN_SLOT_BRAIN)
	if(!istype(brain) || QDELETED(user) || QDELETED(stomach) || stomach.owner || (stomach.organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)) || !user.is_holding(stomach))
		return TRUE
	var/cycle = brain.transform_cycle
	var/obj/item/organ/previous = human.getorganslot(ORGAN_SLOT_STOMACH)
	var/datum/species/form = human.dna?.species
	var/datum/mind/person = human.mind
	if(!can_install_refactory(human, brain, cycle, previous, form, person) || !do_after(user, PROTEAN_REPAIR_INSTALL_TIME, src))
		return TRUE
	if(!can_install_refactory(human, brain, cycle, previous, form, person) || QDELETED(user) || QDELETED(stomach) || stomach.owner || (stomach.organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)) || !user.is_holding(stomach) || !user.temporarilyRemoveItemFromInventory(stomach))
		return TRUE
	// Сигналы инвентаря могут передать деталь другому получателю или уже занять гнездо.
	if(QDELETED(user) || QDELETED(stomach) || stomach.owner || stomach.loc != user || (stomach.item_flags & IN_INVENTORY))
		return TRUE
	if(!can_install_refactory(human, brain, cycle, previous, form, person) || (stomach.organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)) || !stomach.Insert(human, special = TRUE))
		if(!QDELETED(user) && !QDELETED(stomach) && !stomach.owner && stomach.loc == user && !(stomach.item_flags & IN_INVENTORY))
			user.put_in_hands(stomach)
		return TRUE
	if(!QDELETED(src) && get_protean() == human && human.loc == src && human.dna?.species == form && human.mind == person && brain.installed_in(human) && brain.transform_cycle == cycle && stomach.installed_in(human))
		brain.revive_timer()
	return TRUE

/obj/item/mod/control/pre_equipped/protean/proc/can_install_refactory(mob/living/carbon/human/human, obj/item/organ/brain/protean/brain, cycle, obj/item/organ/previous, datum/species/form, datum/mind/person)
	if(QDELETED(src) || QDELETED(brain) || brain.transform_cycle != cycle || !brain.dead || !brain.installed_in(human) || !brain.can_repair())
		return FALSE
	if(!is_open() || get_protean() != human || human.loc != src || human.dna?.species != form || human.mind != person || human.getorganslot(ORGAN_SLOT_STOMACH) != previous)
		return FALSE
	return !previous || (istype(previous, /obj/item/organ/stomach/protean) && previous.installed_in(human) && (previous.organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)))

/obj/item/mod/control/pre_equipped/protean/proc/retract_parts()
	if(is_active())
		finish_activation(FALSE)
	for(var/obj/item/clothing/mod_part/part in get_mod_parts(include_cell = FALSE))
		part.seal_part(FALSE)
		if(wearer && part.loc == wearer)
			conceal(wearer, part, TRUE)

/obj/item/mod/control/pre_equipped/protean/proc/change_theme(datum/mod_theme/new_theme, new_skin)
	if(!new_theme)
		return FALSE
	retract_parts()
	var/list/armor_modules = list()
	for(var/obj/item/mod/module/armor/plate in modules.Copy())
		armor_modules += plate
		uninstall(plate, deleting = TRUE)
	for(var/obj/item/part in get_mod_parts(include_cell = FALSE, include_mod = TRUE))
		part.name = initial(part.name)
		part.desc = initial(part.desc)
	var/obj/item/clothing/mod_part/suit/chest = get_chestplate()
	chest.allowed = MOD_BASE_ALLOWED
	remove_hardlight()
	QDEL_NULL(hardlight_effect)
	theme = new_theme
	visual_skin = null // косметический скин профессии не должен перекрывать новую тему
	clear_part_skins()
	theme.setup_theme(src, new_skin)
	// Применяем флаги новой темы, чтобы нагрудник не наследовал скрытие формы от старой.
	update_flags()
	update_control_overlay()
	resistance_flags |= INDESTRUCTIBLE // смена темы снова перезаписала флаги частей
	for(var/obj/item/mod/module/armor/plate in armor_modules)
		if(theme.compatible_with_armor_modules)
			install(plate)
		if(plate.mod != src)
			plate.forceMove(drop_location())
	update_speed()
	update_hardlight()
	SStgui.update_uis(src)
	return TRUE

// При снятии хранилище выгружает предметы. Свёрнутое тело внутри MOD к грузу не относится.
/obj/item/mod/control/pre_equipped/protean/proc/collect_cargo(obj/item/container, list/cargo)
	for(var/obj/item/item in container.contents.Copy())
		if(!QDELETED(item) && item.loc == container && item.moveToNullspace())
			cargo += item

/obj/item/mod/control/pre_equipped/protean/proc/restore_cargo(list/cargo, atom/fallback)
	var/atom/destination = !QDELETED(src) && GetComponent(/datum/component/storage) ? src : fallback
	for(var/obj/item/item as anything in cargo)
		if(!QDELETED(item) && !item.loc && !QDELETED(destination))
			item.forceMove(destination)

/obj/item/mod/control/pre_equipped/protean/proc/assimilate_modsuit(mob/living/user, obj/item/mod/control/other, already_removed = FALSE)
	if(QDELETED(user) || stored_modsuit || !can_assimilate_modsuit(other) || is_active() || is_activating())
		return FALSE
	if(other.is_active() || other.is_activating() || other.one_of_parts_deployed())
		return FALSE
	if(other.ai && !ispAI(other.ai))
		balloon_alert(user, "remove the AI first!")
		return FALSE
	if(!already_removed && (!user.is_holding(other) || !user.temporarilyRemoveItemFromInventory(other)))
		return FALSE
	if(QDELETED(user) || QDELETED(other) || other.loc != user || (other.item_flags & IN_INVENTORY) || other.wearer)
		return FALSE
	if(QDELETED(src) || stored_modsuit || is_active() || is_activating() || other.is_active() || other.is_activating() || other.one_of_parts_deployed() || (other.ai && !ispAI(other.ai)))
		if(!already_removed && !user.try_put_in_hands(other))
			other.forceMove(user.drop_location())
		return FALSE
	native_modules = list()
	for(var/obj/item/mod/module/module in modules)
		native_modules += WEAKREF(module)
	stored_modsuit = other
	RegisterSignal(other, COMSIG_PARENT_QDELETING, PROC_REF(on_stored_modsuit_deleted))
	stored_theme = theme
	stored_skin = skin
	other.remove_pai()
	var/atom/fallback = user.drop_location()
	var/list/cargo = list()
	collect_cargo(other, cargo)
	other.moveToNullspace()
	change_theme(other.theme, other.skin)
	var/obj/item/mod/module/storage/new_storage = locate() in other.modules
	if(new_storage)
		collect_cargo(src, cargo)
		var/obj/item/mod/module/storage/old_storage = locate() in modules
		if(old_storage)
			cached_modules += old_storage
			RegisterSignal(old_storage, COMSIG_PARENT_QDELETING, PROC_REF(on_cached_module_deleted))
			uninstall(old_storage)
	for(var/obj/item/mod/module/module in other.modules.Copy())
		other.uninstall(module, deleting = istype(module, /obj/item/mod/module/armor/prebuild))
		install(module)
		if(module.mod != src)
			module.forceMove(user.drop_location())
	restore_cargo(cargo, fallback)
	enforce_complexity_limit(user)
	return TRUE

/obj/item/mod/control/pre_equipped/protean/proc/can_assimilate_modsuit(obj/item/mod/control/other)
	return !QDELETED(other) && other != src && !istype(other, /obj/item/mod/control/pre_equipped/protean) && (other.slot_flags & ITEM_SLOT_BACK)

/obj/item/mod/control/pre_equipped/protean/proc/unassimilate_modsuit(mob/living/user, forced = FALSE)
	var/obj/item/mod/control/other = stored_modsuit
	if(QDELETED(other))
		return FALSE
	if(!forced)
		if(!can_remove_modsuit(user) || !do_after(user, PROTEAN_ASSIMILATE_TIME, src) || !can_remove_modsuit(user))
			return FALSE
	if(QDELETED(src) || QDELETED(other) || stored_modsuit != other)
		return FALSE
	retract_parts()
	if(QDELETED(src) || QDELETED(other) || stored_modsuit != other || (!forced && !can_remove_modsuit(user)))
		return FALSE
	var/atom/fallback = drop_location()
	var/list/cargo = list()
	if(length(cached_modules))
		collect_cargo(src, cargo)
	if(QDELETED(src) || QDELETED(other) || stored_modsuit != other)
		restore_cargo(cargo, fallback)
		return FALSE
	return_borrowed_modules(other, fallback)
	if(QDELETED(src) || QDELETED(other) || stored_modsuit != other)
		restore_cargo(cargo, fallback)
		return FALSE
	change_theme(stored_theme, stored_skin)
	stored_theme = null
	stored_skin = null
	for(var/obj/item/mod/module/module in take_cached_modules())
		install(module)
		if(!QDELETED(module) && !module.mod)
			module.forceMove(fallback)
	native_modules.Cut()
	restore_cargo(cargo, fallback)
	if(stored_modsuit != other || QDELETED(other))
		return FALSE
	release_stored_modsuit()
	if(!other.loc)
		other.forceMove(fallback)
	if(!QDELETED(user) && !QDELETED(other) && other.loc == fallback)
		user.put_in_hands(other)
	return TRUE

/obj/item/mod/control/pre_equipped/protean/proc/can_remove_modsuit(mob/living/carbon/human/user)
	return !QDELETED(src) && !QDELETED(user) && user == get_protean() && user.back == src && wearer == user && get_protean_modsuit(user) == src \
		&& user.has_active_hand() && !user.incapacitated() && !is_active() && !is_activating()

/obj/item/mod/control/pre_equipped/protean/proc/return_borrowed_modules(obj/item/mod/control/other, atom/fallback)
	var/list/retained_modules = list()
	for(var/datum/weakref/module_ref as anything in native_modules)
		var/obj/item/mod/module/module = module_ref.resolve()
		if(module)
			retained_modules += module
	for(var/obj/item/mod/module/module as anything in modules.Copy())
		if(QDELETED(module) || module.mod != src || (module in retained_modules))
			continue
		uninstall(module, deleting = istype(module, /obj/item/mod/module/armor/prebuild))
		if(!QDELETED(other))
			other.install(module)
		if(!QDELETED(module) && !module.mod && !module.loc)
			module.forceMove(fallback)

/obj/item/mod/control/pre_equipped/protean/proc/release_stored_modsuit()
	var/obj/item/mod/control/other = stored_modsuit
	if(other)
		UnregisterSignal(other, COMSIG_PARENT_QDELETING)
	stored_modsuit = null
	return other

/obj/item/mod/control/pre_equipped/protean/proc/take_cached_modules()
	var/list/result = cached_modules.Copy()
	for(var/obj/item/mod/module/module in result)
		UnregisterSignal(module, COMSIG_PARENT_QDELETING)
	cached_modules.Cut()
	return result

/obj/item/mod/control/pre_equipped/protean/proc/on_cached_module_deleted(obj/item/mod/module/module)
	SIGNAL_HANDLER
	cached_modules -= module

/obj/item/mod/control/pre_equipped/protean/proc/on_stored_modsuit_deleted()
	SIGNAL_HANDLER
	release_stored_modsuit()
	stored_theme = null
	stored_skin = null
	native_modules.Cut()
	for(var/obj/item/mod/module/module in take_cached_modules())
		module.forceMove(drop_location())

/obj/item/mod/control/pre_equipped/protean/proc/unassimilate_theme()
	if(is_active() || is_activating() || stored_modsuit)
		return FALSE
	return change_theme(GLOB.mod_themes[/datum/mod_theme/protean])

/obj/item/mod/control/pre_equipped/protean/proc/enforce_complexity_limit(mob/user)
	for(var/obj/item/mod/module/module in modules.Copy())
		if(complexity <= complexity_max)
			break
		if(istype(module, /obj/item/mod/module/protean_servo) || istype(module, /obj/item/mod/module/storage))
			continue
		uninstall(module)
		module.forceMove(drop_location())

/obj/item/mod/control/pre_equipped/protean/examine(mob/user)
	. = ..()
	var/mob/living/carbon/human/human = get_protean()
	var/obj/item/organ/brain/protean/brain = human?.getorganslot(ORGAN_SLOT_BRAIN)
	if(!istype(brain) || !brain.dead)
		return
	if(!brain.can_repair())
		. += span_warning("The core no longer responds to repair attempts.")
	else if(human.getorganslot(ORGAN_SLOT_STOMACH))
		. += span_notice("The refactory is rebuilding the nanomachine mass.")
	else
		. += span_warning("Open the maintenance panel with a screwdriver and insert a replacement refactory.")

/obj/item/mod/control/pre_equipped/protean/proc/stop_for_low_power()
	if(is_activating())
		return FALSE
	if(is_active())
		for(var/obj/item/clothing/mod_part/part as anything in get_mod_parts(include_cell = FALSE))
			part.seal_part(FALSE)
	finish_activation(FALSE)
	return TRUE

/obj/item/mod/control/pre_equipped/protean/proc/stop_servo()
	var/obj/item/mod/module/protean_servo/servo = locate() in modules
	if(servo?.active)
		servo.on_deactivation()

/obj/item/mod/control/pre_equipped/protean/proc/toggle_corpse_mount(mob/living/carbon/human/protean)
	if(protean != get_protean() || protean.loc != src || is_active() || is_activating())
		return FALSE
	if(wearer?.stat == DEAD)
		if(!do_after(protean, 1 SECONDS, src, timed_action_flags = IGNORE_INCAPACITATED, progress_loc = get_turf(src)))
			return FALSE
		if(QDELETED(src) || QDELETED(protean) || get_protean() != protean || protean.loc != src || is_active() || is_activating() || wearer?.stat != DEAD)
			return FALSE
		return drop_suit()
	if(wearer || !isturf(loc))
		return FALSE
	var/mob/living/carbon/human/corpse
	for(var/mob/living/carbon/human/candidate in range(1, src))
		if(candidate == protean || candidate.stat != DEAD || candidate.get_item_by_slot(ITEM_SLOT_BACK))
			continue
		var/mob/dead/observer/candidate_ghost = candidate.get_ghost(TRUE)
		if(candidate_ghost?.can_reenter_corpse)
			continue
		corpse = candidate
		break
	if(!corpse)
		balloon_alert(protean, "рядом нет подходящего трупа")
		return FALSE
	visible_message(span_notice("[src] начинает прикрепляться к [corpse]..."))
	if(!do_after(protean, 1 SECONDS, src, timed_action_flags = IGNORE_INCAPACITATED, progress_loc = get_turf(src)))
		return FALSE
	if(QDELETED(src) || QDELETED(protean) || QDELETED(corpse) || get_protean() != protean || protean.loc != src || wearer || corpse.stat != DEAD || !Adjacent(corpse) || corpse.get_item_by_slot(ITEM_SLOT_BACK))
		return FALSE
	var/mob/dead/observer/corpse_ghost = corpse.get_ghost(TRUE)
	if(corpse_ghost?.can_reenter_corpse)
		return FALSE
	if(!corpse.equip_to_slot_if_possible(src, ITEM_SLOT_BACK, qdel_on_fail = FALSE, disable_warning = TRUE))
		return FALSE
	ADD_TRAIT(src, TRAIT_NODROP, PROTEAN_TRAIT)
	return TRUE

/obj/item/modular_computer/pda/protean
	name = "protean integrated PDA"
	desc = "Встроенный микрокомпьютер Protean для сообщений и доступа к станции."
	parent_type = /obj/item/modular_computer/pda
	cell = null
	has_light = FALSE
	comp_light_luminosity = 0
	has_pda_programs = FALSE
	starting_programs = list(/datum/computer_file/program/messenger)

/obj/item/modular_computer/pda/protean/Initialize(mapload)
	. = ..()
	QDEL_NULL(cell)

/obj/item/modular_computer/pda/protean/use_power(amount = 0)
	var/obj/item/mod/core/protean/core = loc
	var/obj/item/mod/control/pre_equipped/protean/suit = astype(core?.mod, /obj/item/mod/control/pre_equipped/protean)
	var/mob/living/carbon/human/human = suit?.get_protean()
	return !QDELETED(human) && human.stat != DEAD

/obj/item/modular_computer/pda/protean/ui_state(mob/user)
	return GLOB.protean_internal_state

/obj/item/modular_computer/pda/protean/ui_status(mob/user, datum/ui_state/state)
	// Встроенный интерфейс не требует свободных рук, в отличие от обычного предмета.
	return GLOB.protean_internal_state.can_use_topic(src, user)

GLOBAL_DATUM_INIT(protean_internal_state, /datum/ui_state/protean_internal_state, new)

/datum/ui_state/protean_internal_state/can_use_topic(atom/src_object, mob/user)
	if(!isprotean(user))
		return UI_CLOSE
	var/mob/living/carbon/human/human = user
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(human)
	if(QDELETED(suit) || suit.get_protean() != human || (human.loc != suit && suit.wearer != human))
		return UI_CLOSE
	// Разрешение относится только к собственному корпусу и встроенным устройствам.
	if(src_object != human && src_object != suit && src_object != suit.integrated_pda)
		return UI_CLOSE
	if(!user.client)
		return UI_CLOSE
	var/obj/item/organ/brain/protean/brain = human.getorganslot(ORGAN_SLOT_BRAIN)
	if(user.stat != CONSCIOUS || !istype(brain) || brain.dead || brain.transform_user || brain.rebuilding)
		return UI_DISABLED
	if(user.loc != suit)
		return user.shared_ui_interaction(src_object)
	return UI_INTERACTIVE
