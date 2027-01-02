/obj/item/mod/control/pre_equipped/protean/canStrip(mob/stripper, mob/owner)
	return TRUE

/datum/species/mammal/protean/proc/on_physiology_hud(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(is_active_on(body))
		return PHYSIOLOGY_HUD_HIDE_HUNGER | PHYSIOLOGY_HUD_HIDE_THIRST | PHYSIOLOGY_HUD_HIDE_SYNTH_HEALTH | PHYSIOLOGY_HUD_HIDE_CHARGE | PHYSIOLOGY_HUD_HIDE_COOLANT

/obj/item/mod/control/pre_equipped/protean/doStrip(mob/living/stripper, mob/owner)
	if(owner != get_protean())
		REMOVE_TRAIT(src, TRAIT_NODROP, PROTEAN_TRAIT)
		return ..()
	var/datum/component/storage/storage = GetComponent(/datum/component/storage)
	storage?.do_quick_empty(drop_location())
	return TRUE

/datum/element/strippable/protean/Attach(datum/target, list/items, should_strip_proc_path)
	. = ..()
	RegisterSignal(target, COMSIG_CLICK_CTRL_SHIFT, PROC_REF(open_protean))

/datum/element/strippable/protean/Detach(datum/source)
	UnregisterSignal(source, COMSIG_CLICK_CTRL_SHIFT)
	return ..()

/datum/element/strippable/protean/proc/open_protean(obj/item/mod/control/pre_equipped/protean/suit, mob/living/user)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/human = suit.get_protean()
	if(!human || human.loc != suit || human == user || !user.Adjacent(suit) || user.incapacitated())
		return
	if(!user.can_hold_items() && !HAS_TRAIT(user, TRAIT_CAN_STRIP))
		return
	var/datum/strip_menu/protean/menu = LAZYACCESS(strip_menus, suit)
	if(!menu)
		menu = new(human, src)
		LAZYSET(strip_menus, suit, menu)
	INVOKE_ASYNC(menu, TYPE_PROC_REF(/datum, ui_interact), user)

/datum/strip_menu/protean/ui_status(mob/user, datum/ui_state/state)
	var/mob/living/carbon/human/human = owner
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(human)
	if(!suit || human.loc != suit || !user.Adjacent(suit))
		return UI_CLOSE
	if(IsAdminGhost(user))
		return UI_INTERACTIVE
	if(!isliving(user) || user.incapacitated() || (!user.can_hold_items() && !HAS_TRAIT(user, TRAIT_CAN_STRIP)))
		return UI_UPDATE
	return UI_INTERACTIVE

/datum/controller/subsystem/job/proc/store_protean_loadout(mob/living/carbon/human/human, obj/item/item, slot)
	if(slot != ITEM_SLOT_BACK || !isprotean(human))
		return FALSE
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(human)
	// Слот спины у Protean занят собственным МОДом на всём пути спавна:
	// лодаутная сумка уходит внутрь костюма независимо от того, успел ли
	// аутфит вернуть МОД на спину к моменту выдачи лодаута.
	if(QDELETED(suit) || item == suit)
		return FALSE
	if(!SEND_SIGNAL(suit, COMSIG_TRY_STORAGE_INSERT, item, null, TRUE, TRUE))
		item.forceMove(suit)
	return TRUE

/datum/species/mammal/protean/proc/prepare_outfit(mob/living/carbon/human/human)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(human)
	if(QDELETED(suit) || suit.wearer != human || !suit.drop_suit())
		return null
	return suit

/datum/species/mammal/protean/proc/finish_outfit(mob/living/carbon/human/human, obj/item/mod/control/pre_equipped/protean/suit)
	if(QDELETED(suit) || !is_active_on(human) || get_protean_modsuit(human) != suit || suit.wearer || human.back == suit)
		return
	var/obj/item/backpack = human.back
	var/obj/item/mod/control/job_suit = istype(backpack, /obj/item/mod/control) ? backpack : null
	if(job_suit)
		job_suit.finish_activation(FALSE)
		for(var/obj/item/clothing/mod_part/part in job_suit.get_mod_parts(include_cell = FALSE))
			if(part.loc == human)
				job_suit.conceal(human, part, TRUE)
	if(backpack && !human.temporarilyRemoveItemFromInventory(backpack, force = TRUE))
		return
	if(is_active_on(human) && !QDELETED(suit) && get_protean_modsuit(human) == suit && !suit.wearer && !human.back)
		equip_modsuit(human)
	if(!is_active_on(human) || QDELETED(suit) || human.back != suit)
		if(!QDELETED(human) && backpack?.is_unclaimed_in(human) && !human.try_put_in_hands(backpack))
			backpack.forceMove(human.drop_location())
		return
	if(job_suit)
		// Должностной MOD уже снят. Его содержимое переносится вместе с модулями.
		if(!suit.assimilate_modsuit(human, job_suit, TRUE) && !QDELETED(suit) && job_suit.is_unclaimed_in(human))
			job_suit.forceMove(suit)
		return
	if(backpack?.is_unclaimed_in(human))
		var/list/saved_contents = list()
		var/atom/fallback = human.drop_location()
		suit.collect_cargo(backpack, saved_contents)
		suit.restore_cargo(saved_contents, fallback)
		if(backpack.is_unclaimed_in(human))
			qdel(backpack)
	if(!QDELETED(suit) && is_active_on(human))
		apply_job_skin(human, suit)

// Чисто косметика: красим встроенный МОД в скин профессии, тему/характеристики не трогаем.
// Вызывается только когда профессия не выдала настоящий МОД для ассимиляции.
/datum/species/mammal/protean/proc/apply_job_skin(mob/living/carbon/human/human, obj/item/mod/control/pre_equipped/protean/suit)
	if(QDELETED(suit) || suit.is_active() || suit.stored_modsuit)
		return
	var/skin = job_skins[human.mind?.assigned_role]
	if(skin)
		suit.set_visual_skin(skin)

/mob/living/carbon/human/protean/empty/Initialize(mapload)
	. = ..()
	qdel(getorganslot(ORGAN_SLOT_HEART))
	qdel(getorganslot(ORGAN_SLOT_BRAIN))
	adjustBruteLoss(250, forced = TRUE, only_organic = FALSE)

/datum/supply_pack/science/protean_organs
	name = "Protean Organs"
	desc = "Two refactories and two orchestrator modules for Protean crewmembers."
	cost = CARGO_CRATE_VALUE * 6
	contains = list(/obj/item/organ/stomach/protean, /obj/item/organ/stomach/protean, /obj/item/organ/heart/protean, /obj/item/organ/heart/protean)
	crate_name = "protean organs"
	access = ACCESS_ROBOTICS
	crate_type = /obj/structure/closet/crate/secure/science

// Печать протеанских органов доступна после исследования Upgraded Cybernetic Organs:
// рефактори и оркестратор — то, что нужно для реанимации свёрнутого Protean;
// остальные органы мозг восстанавливает сам.
/datum/design/protean_refactory
	name = "Protean Refactory"
	desc = "Рефактори протеана: перерабатывает материалы в массу нанитов и нужен для ремонта свёрнутого Protean."
	id = "protean_refactory"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 50
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500, /datum/material/silver = 600, /datum/material/gold = 600, /datum/material/plasma = 1000, /datum/material/diamond = 2000)
	build_path = /obj/item/organ/stomach/protean
	category = list("Cybernetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/protean_orchestrator
	name = "Protean Orchestrator"
	desc = "Оркестратор протеана: небольшой компьютер для высокопараллельных вычислений, управляющий телом Protean."
	id = "protean_orchestrator"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 50
	materials = list(/datum/material/iron = 500, /datum/material/glass = 500, /datum/material/silver = 600, /datum/material/gold = 600, /datum/material/plasma = 1000, /datum/material/diamond = 2000)
	build_path = /obj/item/organ/heart/protean
	category = list("Cybernetics", "Organs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/supply_pack/science/protean_vessel
	name = "Protean Vessel"
	desc = "A blank Protean body ready to receive a core and an orchestrator module."
	cost = CARGO_CRATE_VALUE * 5
	contains = list(/mob/living/carbon/human/protean/empty)
	crate_name = "protean vessel"
	access = ACCESS_ROBOTICS
	crate_type = /obj/structure/closet/crate/secure/science
