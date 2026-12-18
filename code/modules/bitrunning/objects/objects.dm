/obj/machinery/byteforge
	name = "byteforge"

	circuit = /obj/item/circuitboard/machine/byteforge
	desc = "Машина, используемая квантовым сервером. Квантовый код стекается сюда, материализуя расшифрованные ресурсы из виртуальной бездны."
	icon = 'icons/obj/machines/bitrunning.dmi'
	icon_state = "byteforge"
	base_icon_state = "byteforge"
	obj_flags = BLOCKS_CONSTRUCTION | CAN_BE_HIT
	var/mutable_appearance/byteforge_particles

/obj/machinery/byteforge/Initialize(mapload)
	. = ..()

	register_context()
	setup_particles()

/obj/machinery/byteforge/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = NONE
	if(isnull(held_item))
		return

	if(held_item.tool_behaviour == TOOL_SCREWDRIVER)
		context[SCREENTIP_CONTEXT_LMB] = "[panel_open ? "Закрыть" : "Открыть"] панель"
		return CONTEXTUAL_SCREENTIP_SET
	else if(held_item.tool_behaviour == TOOL_CROWBAR && panel_open)
		context[SCREENTIP_CONTEXT_LMB] = "Разобрать"
		return CONTEXTUAL_SCREENTIP_SET

/obj/machinery/byteforge/examine(mob/user)
	. = ..()

	. += span_notice("Должен находиться в пределах 4 клеток от квантового сервера.")

	. += span_notice("Панель обслуживания можно [EXAMINE_HINT("открутить")] и [panel_open ? "закрыть" : "открыть"].")
	if(panel_open)
		. += span_notice("Корпус можно [EXAMINE_HINT("поддеть")] и разобрать.")

/obj/machinery/byteforge/update_appearance(updates)
	. = ..()

	setup_particles()

/obj/machinery/byteforge/screwdriver_act(mob/living/user, obj/item/screwdriver)
	. = ITEM_INTERACT_FAILURE
	if(default_deconstruction_screwdriver(user, "[base_icon_state]_panel", base_icon_state, screwdriver))
		return ITEM_INTERACT_SUCCESS

/obj/machinery/byteforge/crowbar_act(mob/living/user, obj/item/crowbar)
	. = ITEM_INTERACT_FAILURE
	if(default_deconstruction_crowbar(crowbar))
		return ITEM_INTERACT_SUCCESS

/obj/machinery/byteforge/proc/flash(atom/movable/thing)
	playsound(src, 'sound/magic/blink.ogg', 50, TRUE)

	do_sparks(5, TRUE, loc)
	set_light(l_on = FALSE)

/obj/machinery/byteforge/proc/flicker(angry = FALSE)
	var/mutable_appearance/lighting = mutable_appearance(initial(icon), "on_overlay[angry ? "_angry" : ""]")
	flick_overlay_view(lighting, 1 SECONDS)

	set_light(l_range = 2, l_power = 1.5, l_color = angry ? LIGHT_COLOR_BUBBLEGUM : LIGHT_COLOR_BABY_BLUE, l_on = TRUE)

/obj/machinery/byteforge/proc/setup_particles(angry = FALSE)
	cut_overlay(byteforge_particles)

	byteforge_particles = mutable_appearance(initial(icon), "on_particles[angry ? "_angry" : ""]", ABOVE_MOB_LAYER)

	if(is_operational)
		add_overlay(byteforge_particles)

/obj/machinery/byteforge/proc/spawn_cache(obj/cache, turf/fallback_turf)
	if(QDELETED(cache))
		return

	if(QDELETED(src))
		if(fallback_turf)
			cache.forceMove(fallback_turf)
		return

	flash()

	var/turf/drop_turf = get_turf(src) || fallback_turf
	if(drop_turf?.is_blocked_turf(exclude_mobs = TRUE))
		for(var/direction in GLOB.alldirs)
			var/turf/adjacent = get_step(drop_turf, direction)
			if(adjacent && !adjacent.is_blocked_turf(exclude_mobs = TRUE))
				drop_turf = adjacent
				break
	cache.forceMove(drop_turf || loc)

/obj/machinery/byteforge/proc/start_to_spawn(obj/cache)
	flicker()

	addtimer(CALLBACK(src, PROC_REF(spawn_cache), cache, get_turf(src)), 1 SECONDS)

/obj/item/circuitboard/machine/netpod
	name = "Netpod (Machine Board)"
	desc = "Плата для нетпода."
	icon_state = "supply"
	build_path = /obj/machinery/netpod
	req_components = list(
		/obj/item/stock_parts/manipulator = 1,
		/obj/item/stock_parts/matter_bin = 2,
	)

/obj/item/circuitboard/machine/quantum_server
	name = "Quantum Server (Machine Board)"
	desc = "Плата для квантового сервера."
	icon_state = "supply"
	build_path = /obj/machinery/quantum_server
	req_components = list(
		/obj/item/stock_parts/manipulator = 2,
		/obj/item/stock_parts/scanning_module = 1,
		/obj/item/stock_parts/capacitor = 1,
	)

/obj/item/circuitboard/machine/byteforge
	name = "Byteforge (Machine Board)"
	desc = "Плата для байтфорджа."
	icon_state = "supply"
	build_path = /obj/machinery/byteforge
	req_components = list(
		/obj/item/stock_parts/micro_laser = 1,
	)

/obj/item/circuitboard/computer/quantum_console
	name = "Quantum Console (Computer Board)"
	desc = "Плата для квантовой консоли."
	icon_state = "supply"
	build_path = /obj/machinery/computer/quantum_console

/obj/item/circuitboard/computer/order_console/bitrunning
	name = "Bitrunning Vendor Console (Computer Board)"
	desc = "Плата для автомата снабжения битраннеров."
	icon_state = "supply"
	build_path = /obj/machinery/computer/order_console/bitrunning

// Отладочные платы для тестового стенда Runtime Station: сразу с улучшенными компонентами.
/obj/item/circuitboard/machine/netpod/upgraded
	name = "Netpod (Machine Board, Upgraded)"
	def_components = list(
		/obj/item/stock_parts/manipulator = /obj/item/stock_parts/manipulator/femto,
		/obj/item/stock_parts/matter_bin = /obj/item/stock_parts/matter_bin/bluespace,
	)

/obj/item/circuitboard/machine/quantum_server/upgraded
	name = "Quantum Server (Machine Board, Upgraded)"
	def_components = list(
		/obj/item/stock_parts/manipulator = /obj/item/stock_parts/manipulator/femto,
		/obj/item/stock_parts/scanning_module = /obj/item/stock_parts/scanning_module/triphasic,
		/obj/item/stock_parts/capacitor = /obj/item/stock_parts/capacitor/quadratic,
	)

/obj/item/circuitboard/machine/byteforge/upgraded
	name = "Byteforge (Machine Board, Upgraded)"
	def_components = list(
		/obj/item/stock_parts/micro_laser = /obj/item/stock_parts/micro_laser/quadultra,
	)

/obj/item/clothing/glasses/sunglasses/oval
	name = "oval sunglasses"
	flags_cover = GLASSESCOVERSEYES
	desc = "Винтажные обтекаемые очки. Дают небольшую защиту."
	icon_state = "jensenshades"

/obj/item/clothing/suit/jacket/leather_trenchcoat
	name = "leather trenchcoat"
	desc = "Длинный чёрный плащ. С ним кажется, что вы тот самый, но вы не он."
	icon_state = "leather_trenchcoat"

/obj/item/bitrunning_debug
	name = "bitrunning debug item"
	desc = "Добавляет очки и уменьшает время перезарядки для отладки."
	icon = 'icons/obj/device.dmi'
	base_icon_state = "datadisk"
	icon_state = "scanner"

/obj/item/bitrunning_debug/attack_self(mob/user, modifiers)
	. = ..()

	var/obj/machinery/quantum_server/server = locate(/obj/machinery/quantum_server) in range(4, user)
	if(isnull(server))
		balloon_alert(user, "нужен квантовый сервер рядом")
		return

	server.base_item_interaction(user, src, null)

/obj/item/disk/bitrunning
	name = "generic bitrunning program"
	desc = "Диск с исходным кодом."
	base_icon_state = "datadisk"
	icon_state = "datadisk0"
	var/choice_made

/obj/item/disk/bitrunning/Initialize(mapload)
	. = ..()

	icon_state = "[base_icon_state][rand(0, 6)]"
	update_icon()

/obj/item/disk/bitrunning/examine(mob/user)
	. = ..()
	. += span_infoplain("Этот диск нужно взять с собой в нетпод, чтобы использовать.")

	if(isnull(choice_made))
		. += span_notice("Чтобы сделать выбор, активируйте диск в руке.")
		return

	. += span_info("Уже выбран вариант: <b>[choice_made]</b>.")
	. += span_notice("Повторный выбор невозможен.")

/obj/item/disk/bitrunning/proc/load_onto_avatar(mob/living/carbon/human/neo, mob/living/carbon/human/avatar, domain_flags)
	return NONE

/obj/item/disk/bitrunning/ability
	desc = "Диск с исходным кодом. Позволяет заранее загрузить способности в виртуальный домен. Повторяющиеся способности игнорируются."
	var/obj/effect/proc_holder/spell/granted_spell
	var/list/selectable_spells = list()

/obj/item/disk/bitrunning/ability/load_onto_avatar(mob/living/carbon/human/neo, mob/living/carbon/human/avatar, domain_flags)
	if(domain_flags & DOMAIN_FORBIDS_ABILITIES)
		return BITRUNNER_GEAR_LOAD_BLOCKED

	if(isnull(granted_spell))
		to_chat(neo, span_warning("Диск «[name]» не настроен: активируйте его в руке и выберите способность."))
		return BITRUNNER_GEAR_LOAD_FAILED

	var/list/existing_spells = list()
	if(islist(avatar.mob_spell_list))
		existing_spells += avatar.mob_spell_list
	if(islist(avatar.mind?.spell_list))
		existing_spells += avatar.mind.spell_list
	for(var/obj/effect/proc_holder/spell/existing as anything in existing_spells)
		if(existing.type == granted_spell)
			return BITRUNNER_GEAR_LOAD_FAILED

	avatar.AddSpell(new granted_spell)
	return NONE

/obj/item/disk/bitrunning/ability/attack_self(mob/user, modifiers)

	if(choice_made)
		return

	var/names = list()
	for(var/obj/effect/proc_holder/spell/thing as anything in selectable_spells)
		names += initial(thing.name)

	var/choice = tgui_input_list(user, message = "Выберите способность",  title = "Программа битраннинга", items = names)
	if(isnull(choice) || !user.is_holding(src))
		return

	for(var/obj/effect/proc_holder/spell/thing as anything in selectable_spells)
		if(initial(thing.name) == choice)
			granted_spell = thing

	if(isnull(granted_spell))
		return

	balloon_alert(user, "выбрано")
	playsound(user, 'sound/machines/click.ogg', 50, TRUE)
	choice_made = choice

/obj/item/disk/bitrunning/ability/tier1
	name = "bitrunning program: basic"
	selectable_spells = list(
		/obj/effect/proc_holder/spell/targeted/conjure_item/cheese,
		/obj/effect/proc_holder/spell/self/basic_heal,
	)

/obj/item/disk/bitrunning/ability/tier2
	name = "bitrunning program: complex"
	selectable_spells = list(
		/obj/effect/proc_holder/spell/aimed/fireball,
		/obj/effect/proc_holder/spell/aimed/lightningbolt,
		/obj/effect/proc_holder/spell/targeted/forcewall,
	)

/obj/item/disk/bitrunning/ability/tier3
	name = "bitrunning program: elite"
	selectable_spells = list(
		/obj/effect/proc_holder/spell/targeted/shapeshift/dragon/bitrunning,
		/obj/effect/proc_holder/spell/targeted/shapeshift/polar_bear/bitrunning,
	)

/obj/effect/proc_holder/spell/targeted/shapeshift/dragon/bitrunning
	die_with_shapeshifted_form = FALSE

/obj/effect/proc_holder/spell/targeted/shapeshift/polar_bear/bitrunning
	die_with_shapeshifted_form = FALSE

/obj/effect/proc_holder/spell/targeted/conjure_item/cheese
	name = "Summon Cheese"
	desc = "Призывает круг сыра в ваши руки. Сила богов."
	item_type = /obj/item/reagent_containers/food/snacks/store/cheesewheel
	charge_max = 150
	cooldown_min = 10

/obj/item/disk/bitrunning/item
	desc = "Диск с исходным кодом. Позволяет заранее загрузить предметы в виртуальный домен."
	var/obj/granted_item
	var/list/selectable_items = list()

/obj/item/disk/bitrunning/item/load_onto_avatar(mob/living/carbon/human/neo, mob/living/carbon/human/avatar, domain_flags)
	if(domain_flags & DOMAIN_FORBIDS_ITEMS)
		return BITRUNNER_GEAR_LOAD_BLOCKED

	if(isnull(granted_item))
		to_chat(neo, span_warning("Диск «[name]» не настроен: активируйте его в руке и выберите снаряжение."))
		return BITRUNNER_GEAR_LOAD_FAILED

	avatar.put_in_hands(new granted_item())
	return NONE

/obj/item/disk/bitrunning/item/attack_self(mob/user, modifiers)
	. = ..()

	if(choice_made)
		return

	var/names = list()
	for(var/obj/thing as anything in selectable_items)
		names += initial(thing.name)

	var/choice = tgui_input_list(user, message = "Выберите способность",  title = "Программа битраннинга", items = names)
	if(isnull(choice) || !user.is_holding(src))
		return

	for(var/obj/thing as anything in selectable_items)
		if(initial(thing.name) == choice)
			granted_item = thing

	if(isnull(granted_item))
		return

	balloon_alert(user, "выбрано")
	playsound(user, 'sound/machines/click.ogg', 50, TRUE)
	choice_made = choice

/obj/item/disk/bitrunning/item/tier1
	name = "bitrunning gear: simple"
	selectable_items = list(
		/obj/item/pizzabox/infinite,
		/obj/item/gun/medbeam,
		/obj/item/grenade/c4,
	)

/obj/item/disk/bitrunning/item/tier2
	name = "bitrunning gear: complex"
	selectable_items = list(
		/obj/item/reagent_containers/hypospray/medipen/survival/luxury,
		/obj/item/gun/ballistic/automatic/pistol,
		/obj/item/clothing/suit/armor/vest,
	)

/obj/item/reagent_containers/hypospray/medipen/survival/luxury
	name = "luxury medipen"
	desc = "Продвинутая версия survival medipen: 60 единиц мощной смеси для тяжёлых условий. Не смешивать с эпинефрином или атропином."
	icon_state = "minepen"
	item_state = "minepen"
	volume = 60
	amount_per_transfer_from_this = 60
	list_reagents = list(
		/datum/reagent/medicine/salbutamol = 10,
		/datum/reagent/medicine/oxandrolone = 10,
		/datum/reagent/medicine/sal_acid = 10,
		/datum/reagent/medicine/omnizine = 10,
		/datum/reagent/medicine/leporazine = 10,
		/datum/reagent/medicine/epinephrine = 10,
	)

/obj/item/disk/bitrunning/item/tier3
	name = "bitrunning gear: advanced"
	selectable_items = list(
		/obj/item/gun/energy/e_gun/nuclear/pin,
		/obj/item/dualsaber/green,
		/obj/item/grenade/syndieminibomb,
	)

/obj/item/disk/bitrunning/item/pka_mods
	name = "bitrunning gear: proto-kinetic accelerator mods"
	selectable_items = list(
		/obj/item/borg/upgrade/modkit/range,
		/obj/item/borg/upgrade/modkit/damage,
		/obj/item/borg/upgrade/modkit/cooldown,
		/obj/item/borg/upgrade/modkit/aoe/mobs,
		/obj/item/borg/upgrade/modkit/human_passthrough,
	)

/obj/item/disk/bitrunning/item/pka_mods/premium
	name = "bitrunning gear: premium proto-kinetic accelerator mods"
	selectable_items = list(
		/obj/item/borg/upgrade/modkit/cooldown/repeater,
		/obj/item/borg/upgrade/modkit/lifesteal,
		/obj/item/borg/upgrade/modkit/resonator_blasts,
		/obj/item/borg/upgrade/modkit/bounty,
		/obj/item/borg/upgrade/modkit/indoors,
	)

/obj/item/disk/bitrunning/item/pkc_mods
	name = "bitrunning gear: proto-kinetic crusher mods"
	selectable_items = list(
		/obj/item/crusher_trophy/watcher_wing,
		/obj/item/crusher_trophy/blaster_tubes/magma_wing,
		/obj/item/crusher_trophy/legion_skull,
		/obj/item/crusher_trophy/wolf_ear,
	)

/obj/item/disk/bitrunning/item/pkc_mods/premium
	name = "bitrunning gear: premium proto-kinetic crusher mods"
	selectable_items = list(
		/obj/item/crusher_trophy/watcher_wing/ice_wing,
		/obj/item/crusher_trophy/blaster_tubes,
		/obj/item/crusher_trophy/miner_eye,
		/obj/item/crusher_trophy/tail_spike,
		/obj/item/crusher_trophy/demon_claws,
		/obj/item/crusher_trophy/vortex_talisman,
		/obj/item/crusher_trophy/ice_demon_cube,
	)

/obj/item/disk/bitrunning/item/mini_uzi
	name = "bitrunning gear: mini-uzi"
	selectable_items = list(
		/obj/item/gun/ballistic/automatic/mini_uzi,
	)

/obj/structure/hololadder
	name = "hololadder"

	anchored = TRUE
	desc = "Абстрактное представление способа отключиться от виртуального домена."
	icon = 'icons/obj/structures.dmi'
	icon_state = "ladder11"
	obj_flags = BLOCK_Z_OUT_DOWN
	var/travel_time = 3 SECONDS
	var/datum/weakref/server_ref

/obj/structure/hololadder/Initialize(mapload, obj/machinery/quantum_server/origin)
	. = ..()

	if(loc)
		RegisterSignal(loc, COMSIG_ATOM_ENTERED, PROC_REF(on_enter))
	server_ref = WEAKREF(origin)
	register_context()

/obj/structure/hololadder/Destroy()
	if(loc)
		UnregisterSignal(loc, COMSIG_ATOM_ENTERED)
	return ..()

/obj/structure/hololadder/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()

	context[SCREENTIP_CONTEXT_LMB] = "Disconnect"

/obj/structure/hololadder/examine(mob/user)
	. = ..()

	if(isnull(server_ref?.resolve()))
		. += span_infoplain("Он ни к чему не подключён.")
		return

	if(isobserver(user))
		. += span_notice("Левый клик — посмотреть сервер, к которому подключена лестница.")
		return

	. += span_infoplain("Лестница подключена к серверу. Нажмите на неё или пройдите по ней, чтобы отключиться.")

/obj/structure/hololadder/attack_hand(mob/user, list/modifiers)
	. = ..()
	if(.)
		return

	if(!in_range(src, user))
		return

	disconnect(user)

/obj/structure/hololadder/attack_ghost(mob/dead/observer/ghostie)
	var/our_server = server_ref?.resolve()
	if(isnull(our_server))
		return ..()

	ghostie.abstract_move(get_turf(our_server))

/obj/structure/hololadder/proc/disconnect(mob/user)
	if(isnull(user.mind))
		return

	if(!HAS_TRAIT(user, TRAIT_TEMPORARY_BODY))
		balloon_alert(user, "соединение не обнаружено")
		return

	balloon_alert(user, "отключение...")
	if(do_after(user, travel_time, src))
		SEND_SIGNAL(user, COMSIG_BITRUNNER_LADDER_SEVER)

/obj/structure/hololadder/proc/on_enter(datum/source, atom/movable/arrived, atom/old_loc)
	SIGNAL_HANDLER

	if(!isliving(arrived))
		return

	if(isnull(old_loc))
		return

	var/mob/living/user = arrived
	if(isnull(user.mind))
		return

	INVOKE_ASYNC(src, PROC_REF(disconnect), user)

/obj/item/bitrunning_host_monitor
	name = "host monitor"

	custom_materials = list(/datum/material/iron = 100)
	desc = "Сложное электронное устройство, анализирующее качество связи между хостом и аватаром."
	obj_flags = NONE
	icon = 'icons/obj/device.dmi'
	icon_state = "host_monitor"
	item_state = "electronic"
	lefthand_file = 'icons/mob/inhands/misc/devices_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/devices_righthand.dmi'
	item_flags = NOBLUDGEON
	slot_flags = ITEM_SLOT_BELT
	throw_range = 7
	throw_speed = 3
	throwforce = 3
	w_class = WEIGHT_CLASS_TINY

/obj/item/bitrunning_host_monitor/attack_self(mob/user, modifiers)
	. = ..()

	var/datum/component/avatar_connection/connection = user.GetComponent(/datum/component/avatar_connection)
	if(isnull(connection))
		balloon_alert(user, "данные не распознаны")
		return

	var/mob/living/pilot = connection.old_body_ref?.resolve()
	if(isnull(pilot))
		balloon_alert(user, "хост не распознан")
		return

	to_chat(user, span_notice("Здоровье текущего хоста: [pilot.health / pilot.maxHealth * 100]%"))

/obj/item/toy/plush/abductor
	name = "abductor plushie"
	desc = "Мягкая игрушка, изображающая загадочного абдуктора. Бирка настойчиво утверждает, что это не устройство слежки."
	icon_state = "plushie_abductor"
	attack_verb = list("прощупал", "абдуктировал", "просканировал")
	squeak_override = list('sound/effects/phasein.ogg' = 1)
	can_random_spawn = FALSE

GLOBAL_LIST_EMPTY(bitrunning_landmarks)

/obj/effect/landmark/bitrunning
	name = "Generic bitrunning effect"
	icon = 'icons/effects/bitrunning.dmi'
	icon_state = "crate"

/obj/effect/landmark/bitrunning/Initialize(mapload)
	. = ..()
	GLOB.bitrunning_landmarks += src
	return .

/obj/effect/landmark/bitrunning/Destroy()
	GLOB.bitrunning_landmarks -= src
	return ..()

/obj/effect/landmark/bitrunning/loot_signal
	name = "Mysterious aura"

/obj/effect/landmark/bitrunning/hololadder_spawn
	name = "Bitrunning hololadder spawn"
	icon_state = "hololadder"

/obj/effect/landmark/bitrunning/permanent_exit
	name = "Bitrunning permanent exit"
	icon_state = "perm_exit"

/obj/effect/landmark/bitrunning/cache_goal_turf
	name = "Bitrunning goal turf"
	icon_state = "goal"

/obj/effect/landmark/bitrunning/cache_spawn
	name = "Bitrunning crate spawn"
	icon_state = "crate"

/obj/effect/landmark/bitrunning/curiosity_spawn
	name = "Bitrunning curiosity spawn"
	icon_state = "crate"

/obj/effect/landmark/bitrunning/crate_replacer
	name = "Bitrunning Goal Crate Randomizer"
	icon_state = "crate"

/obj/effect/landmark/bitrunning/crate_replacer/Initialize(mapload)
	. = ..()

#ifdef UNIT_TESTS
	return
#endif

	var/list/crate_list = list()
	var/obj/structure/closet/crate/secure/bitrunning/encrypted/encrypted_crate
	var/area/my_area = get_area(src)
	if(isnull(my_area))
		return

	for (var/turf/area_turf as anything in my_area.contents)
		for(var/obj/structure/closet/crate/crate_to_check in area_turf)
			if(istype(crate_to_check, /obj/structure/closet/crate/secure/bitrunning/encrypted))
				encrypted_crate = crate_to_check
				crate_to_check.desc += span_hypnophrase(" Похоже, это тот самый ящик!")
			else
				crate_list += crate_to_check
			crate_to_check.name = "Unidentified Crate"

	if(!encrypted_crate)
		stack_trace("Рандомизатор целевых ящиков не нашёл зашифрованный ящик для обмена позициями.")
		return
	if(!length(crate_list))
		stack_trace("Рандомизатор целевых ящиков не нашёл обычные ящики для обмена позициями.")
		return

	var/original_location = encrypted_crate.loc
	var/obj/structure/closet/crate/selected_crate = pick(crate_list)

	encrypted_crate.abstract_move(selected_crate.loc)
	selected_crate.abstract_move(original_location)

/obj/effect/landmark/bitrunning/mob_segment
	name = "Bitrunning modular mob segment"
	icon_state = "mob_segment"

/obj/modular_map_root/safehouse
	config_file = "strings/modular_maps/safehouse.toml"
	icon = 'icons/effects/bitrunning.dmi'
	icon_state = "safehouse"

/obj/item/storage/lockbox/bitrunning
	name = "base class curiosity"
	desc = "Поговорите с кодером."
	req_access = list(ACCESS_ARMORY)
	icon_state = "lockbox+l"
	item_state = "syringe_kit"
	icon_locked = "lockbox+l"
	icon_closed = "lockbox"
	icon_broken = "lockbox+b"

/obj/item/storage/lockbox/bitrunning/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_w_class = WEIGHT_CLASS_NORMAL
	STR.max_combined_w_class = 14
	STR.max_items = 4
	STR.locked = TRUE

/obj/item/storage/lockbox/bitrunning/encrypted
	name = "encrypted curiosity"
	desc = "Требуется расшифровка в сейфхаусе, чтобы открыть."
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

/obj/item/storage/lockbox/bitrunning/encrypted/emag_act(mob/user)
	return FALSE

/obj/item/storage/lockbox/bitrunning/decrypted
	name = "decrypted curiosity"
	desc = "Скомпилировано из виртуального домена. Дополнительная награда успешного битраннера."
	var/datum/lazy_template/virtual_domain/source_domain

/obj/item/storage/lockbox/bitrunning/decrypted/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.locked = FALSE

/obj/item/storage/lockbox/bitrunning/decrypted/Initialize(
	mapload,
	datum/lazy_template/virtual_domain/completed_domain,
	)
	if(isnull(completed_domain))
		log_runtime("Расшифрованная находка создана без исходного домена.")
		return INITIALIZE_HINT_QDEL

	if(!istype(completed_domain, /datum/lazy_template/virtual_domain))
		log_runtime("Расшифрованная находка создана с некорректным исходным доменом: [completed_domain.name] ([completed_domain.type]).")
		return INITIALIZE_HINT_QDEL

	source_domain = completed_domain
	. = ..()

	icon_state = icon_closed
	playsound(src, 'sound/magic/blink.ogg', 50, TRUE)

/obj/item/storage/lockbox/bitrunning/decrypted/PopulateContents()
	var/choice = SSbitrunning.pick_secondary_loot(source_domain)
	new choice(src)

#define ORE_MULTIPLIER_IRON 3
#define ORE_MULTIPLIER_GLASS 2
#define ORE_MULTIPLIER_PLASMA 1
#define ORE_MULTIPLIER_SILVER 0.7
#define ORE_MULTIPLIER_GOLD 0.6
#define ORE_MULTIPLIER_TITANIUM 0.5
#define ORE_MULTIPLIER_URANIUM 0.4
#define ORE_MULTIPLIER_DIAMOND 0.3
#define ORE_MULTIPLIER_BLUESPACE_CRYSTAL 0.2

/obj/structure/closet/crate/secure/bitrunning
	name = "base class cache"
	desc = "Поговорите с кодером."
	icon = 'icons/obj/storage/bitrunning.dmi'
	icon_state = "bitrunning"
	base_icon_state = "bitrunning"

/obj/structure/closet/crate/secure/bitrunning/encrypted
	name = "encrypted cache"
	desc = "Требуется расшифровка в сейфхаусе, чтобы открыть."
	locked = TRUE
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

/obj/structure/closet/crate/secure/bitrunning/encrypted/togglelock(mob/living/user, silent)
	return

/obj/structure/closet/crate/secure/bitrunning/decrypted
	name = "decrypted cache"
	desc = "Скомпилировано из виртуального домена. Награда успешного битраннера."
	locked = FALSE
	var/reward_points_cache = 0
	var/list/completion_loot_cache = list()
	var/list/bonus_loot_cache = list()
	var/rewards_multiplier_cache = 1
	var/difficulty_cache = BITRUNNER_DIFFICULTY_LOW

/obj/structure/closet/crate/secure/bitrunning/decrypted/Initialize(
	mapload,
	datum/lazy_template/virtual_domain/completed_domain,
	rewards_multiplier = 1,
	)
	if(!isnull(completed_domain))
		reward_points_cache = completed_domain.reward_points
		completion_loot_cache = completed_domain.completion_loot
		bonus_loot_cache = get_domain_bonus_loot(completed_domain)
		rewards_multiplier_cache = rewards_multiplier
		difficulty_cache = completed_domain.difficulty
	. = ..()
	add_ai_research_archive(completed_domain)
	playsound(src, 'sound/magic/blink.ogg', 50, TRUE)

// Крэйт с наградой: руда зависит от очков домена и множителя.
/obj/structure/closet/crate/secure/bitrunning/decrypted/PopulateContents()
	spawn_loot(completion_loot_cache, TRUE)
	spawn_bonus_rewards()

	new /obj/item/stack/ore/iron(src, calculate_loot(reward_points_cache, rewards_multiplier_cache, ORE_MULTIPLIER_IRON))
	new /obj/item/stack/ore/glass(src, calculate_loot(reward_points_cache, rewards_multiplier_cache, ORE_MULTIPLIER_GLASS))

	if(reward_points_cache > 1)
		new /obj/item/stack/ore/silver(src, calculate_loot(reward_points_cache, rewards_multiplier_cache, ORE_MULTIPLIER_SILVER))
		new /obj/item/stack/ore/titanium(src, calculate_loot(reward_points_cache, rewards_multiplier_cache, ORE_MULTIPLIER_TITANIUM))

	if(reward_points_cache > 2)
		new /obj/item/stack/ore/plasma(src, calculate_loot(reward_points_cache, rewards_multiplier_cache, ORE_MULTIPLIER_PLASMA))
		new /obj/item/stack/ore/gold(src, calculate_loot(reward_points_cache, rewards_multiplier_cache, ORE_MULTIPLIER_GOLD))
		new /obj/item/stack/ore/uranium(src, calculate_loot(reward_points_cache, rewards_multiplier_cache, ORE_MULTIPLIER_URANIUM))

	if(reward_points_cache > 3)
		new /obj/item/stack/ore/diamond(src, calculate_loot(reward_points_cache, rewards_multiplier_cache, ORE_MULTIPLIER_DIAMOND))
		new /obj/item/stack/ore/bluespace_crystal(src, calculate_loot(reward_points_cache, rewards_multiplier_cache, ORE_MULTIPLIER_BLUESPACE_CRYSTAL))

/obj/structure/closet/crate/secure/bitrunning/decrypted/proc/spawn_bonus_rewards()
	var/cash_bills = 2
	switch(difficulty_cache)
		if(BITRUNNER_DIFFICULTY_NONE)
			cash_bills = 1
		if(BITRUNNER_DIFFICULTY_LOW)
			cash_bills = 2
		if(BITRUNNER_DIFFICULTY_MEDIUM)
			cash_bills = 4
		if(BITRUNNER_DIFFICULTY_HIGH)
			cash_bills = 6
	new /obj/item/stack/spacecash/c500(src, max(1, cash_bills + rand(-1, 1)))
	var/medkit_path = pick(
		/obj/item/storage/firstaid/regular,
		/obj/item/storage/firstaid/brute,
		/obj/item/storage/firstaid/fire,
		/obj/item/storage/firstaid/o2,
		/obj/item/storage/firstaid/toxin,
	)
	new medkit_path(src)
	spawn_random_bonus_loot(bonus_loot_cache)

	var/list/rewards = list(
		/obj/item/storage/belt/utility/full,
		/obj/item/storage/firstaid/brute,
		/obj/item/clothing/glasses/hud/health,
		/obj/item/disk/bitrunning/ability/tier1,
		/obj/item/reagent_containers/pill/mannitol,
		/obj/item/reagent_containers/pill/neurine,
		/obj/item/reagent_containers/pill/psicodine,
	)

	var/reward_count = difficulty_cache >= BITRUNNER_DIFFICULTY_HIGH ? 2 : 1
	for(var/i in 1 to reward_count)
		var/reward_path = pick(rewards)
		new reward_path(src)

/obj/structure/closet/crate/secure/bitrunning/decrypted/proc/calculate_loot(reward_points, rewards_multiplier, ore_multiplier)
	PRIVATE_PROC(TRUE)

	var/base = rewards_multiplier + reward_points
	var/random_sum = (rand() + 0.5) * base
	return max(ROUND_UP(random_sum * ore_multiplier), 1)

/obj/structure/closet/crate/secure/bitrunning/decrypted/proc/spawn_loot(list/completion_loot, randomize = FALSE)
	for(var/path in completion_loot)
		if(!ispath(path) || isnull(completion_loot[path]))
			continue

		var/count = completion_loot[path]
		if(randomize && count > 1)
			count = rand(1, count)

		for(var/i in 1 to count)
			new path(src)
	return TRUE

/obj/structure/closet/crate/secure/bitrunning/decrypted/proc/spawn_random_bonus_loot(list/loot)
	if(!length(loot))
		return

	var/list/paths = list()
	for(var/path in loot)
		paths += path

	shuffle_inplace(paths)
	var/count = length(paths) > 1 ? rand(2, length(paths)) : 1
	for(var/i in 1 to count)
		var/path = paths[i]
		for(var/j in 1 to loot[path])
			new path(src)

#undef ORE_MULTIPLIER_IRON
#undef ORE_MULTIPLIER_GLASS
#undef ORE_MULTIPLIER_PLASMA
#undef ORE_MULTIPLIER_SILVER
#undef ORE_MULTIPLIER_GOLD
#undef ORE_MULTIPLIER_TITANIUM
#undef ORE_MULTIPLIER_URANIUM
#undef ORE_MULTIPLIER_DIAMOND
#undef ORE_MULTIPLIER_BLUESPACE_CRYSTAL

/obj/item/disk/bitrunning/prefs
	name = "DeForest biological simulation disk"
	desc = "Диск с данными биологической симуляции, необходимыми для загрузки собственных персонажей в домены битраннинга."
	w_class = WEIGHT_CLASS_SMALL

	var/datum/preferences/loaded_preference
	var/include_loadout = FALSE
	var/appearance_only = TRUE

/obj/item/disk/bitrunning/prefs/examine(mob/user)
	. = ..()
	if(!isnull(loaded_preference))
		. += "Сейчас в нём загружен персонаж [loaded_preference.real_name]."
		. += span_notice("Режим загрузки: [appearance_only ? "только внешность" : "полная копия"].")
		. += span_notice("Ctrl-клик — изменить загрузку экипировки")
		. += span_notice("Alt-клик — переключить режим внешности")

/obj/item/disk/bitrunning/prefs/CtrlClick(mob/user)
	if(!user.canUseTopic(src, BE_CLOSE, NO_DEXTERY) || !user.is_holding(src))
		return ..()
	include_loadout = !include_loadout
	balloon_alert(user, include_loadout ? "загрузка экипировки включена" : "загрузка экипировки отключена")

/obj/item/disk/bitrunning/prefs/AltClick(mob/user)
	if(!user.canUseTopic(src, BE_CLOSE, NO_DEXTERY) || !user.is_holding(src))
		return ..()
	appearance_only = !appearance_only
	balloon_alert(user, appearance_only ? "только внешность" : "полная копия")

/obj/item/disk/bitrunning/prefs/attack_self(mob/user, modifiers)
	. = ..()

	if(!user.client?.prefs)
		return

	var/choice = tgui_input_list(user, "Что загрузить с выбранного персонажа?", "Настройки персонажа", list("Только внешность", "Полная копия", "Отмена"))
	if(isnull(choice) || choice == "Отмена")
		return

	if(!user.is_holding(src))
		return

	appearance_only = (choice == "Только внешность")
	loaded_preference = user.client.prefs
	balloon_alert(user, "персонаж установлен")
	to_chat(user, span_notice("Персонаж [loaded_preference.real_name] успешно установлен! Режим: [appearance_only ? "только внешность" : "полная копия"]."))

/obj/machinery/computer/quantum_console
	name = "quantum console"

	circuit = /obj/item/circuitboard/computer/quantum_console
	icon_keyboard = "mining"
	icon_screen = "bitrunning"
	req_access = list(ACCESS_MINING)
	var/datum/weakref/server_ref

/obj/machinery/computer/quantum_console/Initialize(mapload, obj/item/circuitboard/circuit)
	. = ..()
	desc = "Даже в далёком [CURRENT_STATION_YEAR] году Nanotrasen всё ещё использует REST API. Как мрачно."

/obj/machinery/computer/quantum_console/LateInitialize()
	. = ..()
	find_server()

/obj/machinery/computer/quantum_console/examine(mob/user)
	. = ..()
	if(!server_ref)
		. += span_warning("Установите квантовый сервер на любую соседнюю с консолью клетку.")

/obj/machinery/computer/quantum_console/ui_interact(mob/user, datum/tgui/ui)
	. = ..()

	if(!is_operational)
		return

	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "QuantumConsole")
		ui.open()

/obj/machinery/computer/quantum_console/ui_data(mob/user)
	var/list/data = list()

	var/obj/machinery/quantum_server/server = find_server()
	if(isnull(server))
		data["connected"] = FALSE
		return data

	data["connected"] = TRUE
	data["is_admin"] = !isnull(user?.client) && check_rights_for(user.client, R_ADMIN)
	data["generated_domain"] = server.generated_domain?.key
	data["occupants"] = length(server.get_active_avatar_connections())
	data["points"] = server.points
	data["randomized"] = server.domain_randomized
	data["ready"] = server.is_ready && server.is_operational
	data["scanner_tier"] = server.scanner_tier
	data["retries_left"] = max(0, length(server.exit_turfs) - server.retries_spent)
	data["broadcasting"] = server.broadcasting
	data["broadcasting_on_cd"] = !COOLDOWN_FINISHED(server, broadcast_toggle_cd)

	return data

/obj/machinery/computer/quantum_console/ui_static_data(mob/user)
	var/list/data = list()

	var/obj/machinery/quantum_server/server = find_server()
	if(isnull(server))
		return data

	data["available_domains"] = SSbitrunning.get_available_domains(server.scanner_tier, server.points)
	data["avatars"] = server.get_avatar_data()

	return data

/obj/machinery/computer/quantum_console/ui_act(action, list/params, datum/tgui/ui)
	. = ..()
	if(.)
		return TRUE

	var/obj/machinery/quantum_server/server = find_server()
	if(isnull(server))
		return FALSE

	switch(action)
		if("random_domain")
			server.cold_boot_map(server.get_random_domain_id(), was_random_selection = TRUE)
			return TRUE
		if("refresh")
			ui.send_full_update()
			return TRUE
		if("set_domain")
			server.cold_boot_map(params["id"], was_random_selection = FALSE)
			return TRUE
		if("stop_domain")
			server.begin_shutdown(usr)
			return TRUE
		if("broadcast")
			server.toggle_broadcast()
			return TRUE
		if("admin_add_points")
			if(isnull(usr.client) || !check_rights_for(usr.client, R_ADMIN))
				return TRUE
			server.points += 10
			log_admin("[key_name(usr)] выдал 10 битраннинг-очков через [src].")
			return TRUE

	return FALSE

/obj/machinery/computer/quantum_console/proc/find_server()
	var/obj/machinery/quantum_server/server = server_ref?.resolve()
	if(server)
		return server

	for(var/turf/adjacent as anything in range(1, src))
		var/obj/machinery/quantum_server/nearby_server = locate(/obj/machinery/quantum_server, adjacent)
		if(nearby_server)
			server_ref = WEAKREF(nearby_server)
			return nearby_server

// Упрощённая упаковка на шесть банок: современного датума хранения здесь нет.
/datum/component/storage/concrete/sixpack
	max_items = 6
	max_w_class = WEIGHT_CLASS_NORMAL

/datum/component/storage/concrete/sixpack/Initialize()
	can_hold = typecacheof(list(
		/obj/item/reagent_containers/food/drinks/soda_cans,
	))
	return ..()

/obj/item/storage/cans
	name = "can ring"
	desc = "Вмещает до шести банок напитков и отдельные бутылки."
	icon = 'icons/obj/storage.dmi'
	icon_state = "canholder"
	item_state = "cola"
	w_class = WEIGHT_CLASS_SMALL
	component_type = /datum/component/storage/concrete/sixpack

/obj/item/storage/cans/Initialize(mapload)
	. = ..()
	update_icon()

/obj/item/storage/cans/update_icon_state()
	. = ..()
	icon_state = "canholder[min(length(contents), 6)]"

/obj/item/storage/cans/sixbeer
	name = "six-pack of beer"
	desc = "Вмещает шесть банок пива. Не забудьте сдать тару!"

/obj/item/storage/cans/sixbeer/PopulateContents()
	for(var/i in 1 to 6)
		new /obj/item/reagent_containers/food/drinks/soda_cans/beer(src)

/obj/item/storage/cans/sixsoda
	name = "six-pack of soda"
	desc = "Вмещает шесть банок газировки. Не забудьте сдать тару!"

/obj/item/storage/cans/sixsoda/PopulateContents()
	for(var/i in 1 to 6)
		new /obj/item/reagent_containers/food/drinks/soda_cans/cola(src)

/obj/item/storage/cans/sixenergydrink
	name = "six-pack of energy drinks"
	desc = "Вмещает шесть банок энергетика. Для тех, кто ещё не понял, что сон — это тоже часть игры."

/obj/item/storage/cans/sixenergydrink/PopulateContents()
	for(var/i in 1 to 6)
		new /obj/item/reagent_containers/food/drinks/soda_cans/pwr_game(src)

/obj/item/storage/cans/sixgamerdrink
	name = "six-pack of gamer fuel"
	desc = "Вмещает шесть банок газировки. Комплект настоящего киберспортсмена."

/obj/item/storage/cans/sixgamerdrink/PopulateContents()
	for(var/i in 1 to 6)
		new /obj/item/reagent_containers/food/drinks/soda_cans/grey_bull(src)

/obj/item/reagent_containers/food/drinks/soda_cans/beer
	name = "space beer"
	desc = "Пиво в банке. В космосе."
	icon_state = "space_beer"
	volume = 40
	list_reagents = list(/datum/reagent/consumable/ethanol/beer = 40)
	foodtype = GRAIN

#define BITRUNNING_ORDER_MAX 20

/obj/machinery/computer/order_console
	name = "order console"
	icon_state = "computer"
	req_access = list()

// Упрощённый вендор: на старой базе нет консоли заказов карго.
/obj/machinery/computer/order_console/bitrunning
	name = "bitrunning supplies order console"
	desc = "NexaCache(tm)! Сомнительно подлинное снаряжение для цифрового сорвиголовы."
	icon = 'icons/obj/machines/bitrunning.dmi'
	icon_state = "vendor"
	icon_keyboard = null
	icon_screen = null
	circuit = /obj/item/circuitboard/computer/order_console/bitrunning
	req_access = list(ACCESS_BIT_DEN)
	light_color = LIGHT_COLOR_BABY_BLUE

	var/credit_type = "BP"
	var/cooldown_time = 10 SECONDS
	var/cargo_cost_multiplier = 0.65
	var/express_cost_multiplier = 1
	var/purchase_tooltip = "Заказ будет доставлен из карго через некоторое время.\nНа 35% дешевле экспресс-доставки."
	var/express_tooltip = "Доставляет заказ мгновенно."
	var/list/order_categories = list(
		CATEGORY_BITRUNNING_FLAIR,
		CATEGORY_BITRUNNING_TECH,
		CATEGORY_BEPIS,
	)
	var/list/grocery_list = list()

	COOLDOWN_DECLARE(order_cooldown)

/obj/machinery/computer/order_console/bitrunning/Initialize(mapload)
	. = ..()
	grocery_list = list()

/obj/machinery/computer/order_console/bitrunning/update_overlays()
	. = ..()
	return .

/obj/machinery/computer/order_console/bitrunning/ui_interact(mob/user, datum/tgui/ui)
	if(!is_operational)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BitrunningVendor")
		ui.open()

/obj/machinery/computer/order_console/bitrunning/proc/get_total_cost()
	var/cost = 0
	for(var/datum/orderable_item/item as anything in grocery_list)
		cost += initial(item.cost_per_order) * grocery_list[item]
	return cost

/obj/machinery/computer/order_console/bitrunning/proc/get_item_name(datum/orderable_item/item)
	if(initial(item.name))
		return initial(item.name)
	var/atom/item_prototype = initial(item.purchase_path)
	return item_prototype ? initial(item_prototype.name) : "Неизвестно"

/obj/machinery/computer/order_console/bitrunning/proc/get_item_desc(datum/orderable_item/item)
	if(initial(item.desc))
		return initial(item.desc)
	var/atom/item_prototype = initial(item.purchase_path)
	return item_prototype ? initial(item_prototype.desc) : ""

/obj/machinery/computer/order_console/bitrunning/proc/find_orderable(text)
	var/datum/orderable_item/item_path = text2path("[text]")
	if(!ispath(item_path, /datum/orderable_item))
		return
	if(!(initial(item_path.category_index) in order_categories))
		return
	if(isnull(initial(item_path.purchase_path)) || initial(item_path.cost_per_order) <= 0)
		return
	return item_path

/obj/machinery/computer/order_console/bitrunning/proc/get_item_icon(datum/orderable_item/item)
	var/atom/prototype = initial(item.purchase_path)
	if(!ispath(prototype) || !ispath(prototype, /atom/movable))
		return ""
	var/atom/movable/temp = new prototype()
	var/icon_html = icon2html(temp, GLOB.clients)
	qdel(temp)
	return icon_html || ""

/obj/machinery/computer/order_console/bitrunning/ui_static_data(mob/user)
	var/list/data = list()
	data["credit_type"] = credit_type
	data["express_tooltip"] = express_tooltip
	data["purchase_tooltip"] = purchase_tooltip
	data["cargo_cost_multiplier"] = cargo_cost_multiplier
	data["express_cost_multiplier"] = express_cost_multiplier
	data["order_categories"] = order_categories
	data["order_datums"] = list()

	for(var/category in order_categories)
		for(var/datum/orderable_item/item as anything in get_orderable_items(category))
			data["order_datums"] += list(list(
				"name" = get_item_name(item),
				"desc" = get_item_desc(item),
				"cat" = category,
				"ref" = "[item]",
				"cost" = round(initial(item.cost_per_order) * cargo_cost_multiplier),
				"icon" = get_item_icon(item),
			))

	return data

/obj/machinery/computer/order_console/bitrunning/ui_data(mob/user)
	var/list/data = list()
	data["total_cost"] = get_total_cost()
	data["off_cooldown"] = COOLDOWN_FINISHED(src, order_cooldown)
	data["item_amts"] = list()

	for(var/datum/orderable_item/item as anything in grocery_list)
		data["item_amts"] += list(list(
			"name" = get_item_name(item),
			"amt" = grocery_list[item],
		))

	var/obj/item/card/id/card
	if(isliving(user))
		var/mob/living/living_user = user
		card = living_user.get_idcard(TRUE)
	data["points"] = card?.registered_account?.bitrunning_points || 0
	data["has_card"] = !isnull(card)
	return data

/obj/machinery/computer/order_console/bitrunning/ui_act(action, params)
	. = ..()
	if(.)
		return TRUE
	if(!isliving(usr))
		return TRUE

	switch(action)
		if("add_one")
			change_amount(find_orderable(params["target"]), 1)
			return TRUE
		if("remove_one")
			change_amount(find_orderable(params["target"]), -1)
			return TRUE
		if("cart_set")
			set_amount(find_orderable(params["target"]), text2num(params["amt"]))
			return TRUE
		if("purchase")
			try_purchase(usr, express = FALSE)
			return TRUE
		if("express")
			try_purchase(usr, express = TRUE)
			return TRUE

	return FALSE

/obj/machinery/computer/order_console/bitrunning/proc/change_amount(item_path, delta)
	if(!item_path)
		return
	set_amount(item_path, (grocery_list[item_path] || 0) + delta)

/obj/machinery/computer/order_console/bitrunning/proc/set_amount(item_path, amount)
	if(!item_path)
		return
	amount = clamp(round(text2num("[amount]") || 0), 0, BITRUNNING_ORDER_MAX)
	if(amount <= 0)
		grocery_list -= item_path
		return
	grocery_list[item_path] = amount

/obj/machinery/computer/order_console/bitrunning/proc/try_purchase(mob/user, express)
	if(!is_operational || !length(grocery_list) || !COOLDOWN_FINISHED(src, order_cooldown))
		return FALSE

	var/obj/item/card/id/card = user.get_idcard(TRUE)
	if(isnull(card?.registered_account))
		say("Банковский счёт не найден!")
		return FALSE

	if(!express && isnull(SSshuttle))
		say("Грузовой шаттл недоступен.")
		return FALSE

	var/list/ordered_paths = list()
	for(var/datum/orderable_item/item as anything in grocery_list)
		var/item_path = initial(item.purchase_path)
		if(!ispath(item_path, /atom/movable))
			continue
		for(var/i in 1 to grocery_list[item])
			ordered_paths += item_path
	if(!length(ordered_paths))
		say("В заказе нет корректных предметов.")
		return FALSE

	var/final_cost = round(get_total_cost() * (express ? express_cost_multiplier : cargo_cost_multiplier))
	if(!subtract_points(final_cost, card))
		say("Извините, но у вас недостаточно [credit_type].")
		return FALSE

	grocery_list.Cut()
	COOLDOWN_START(src, order_cooldown, cooldown_time * (express ? express_cost_multiplier : 1))
	playsound(src, 'sound/machines/chime.ogg', 35, TRUE)

	var/delivered
	if(express)
		say("Спасибо за покупку! Капсула уже в пути.")
		delivered = deliver_order(ordered_paths, user)
	else
		say("Заказ принят и добавлен в очередь снабжения. Ожидайте доставки на карго-шаттле.")
		delivered = queue_cargo_order(ordered_paths, user)

	if(!delivered)
		refund_points(final_cost, card)
		say("Доставка не удалась. [credit_type] возвращены на счёт.")
		return FALSE

	return TRUE

/obj/machinery/computer/order_console/bitrunning/proc/build_delivery_pack(list/ordered_paths)
	var/datum/supply_pack/pack = new()
	pack.name = "Bitrunner supply order"
	pack.desc = "Заказ, оформленный через терминал NexaCache."
	pack.contains = ordered_paths.Copy()
	pack.cost = 0
	pack.group = ""
	pack.crate_name = "bitrunner supply crate"
	return pack

/obj/machinery/computer/order_console/bitrunning/proc/build_delivery_order(list/ordered_paths, mob/user)
	var/orderer = user?.real_name || "Bitrunner"
	var/rank = "Bitrunner"
	if(ishuman(user))
		var/mob/living/carbon/human/human_user = user
		orderer = human_user.get_authentification_name() || orderer
		rank = human_user.get_assignment(hand_first = TRUE) || rank
	var/datum/supply_pack/pack = build_delivery_pack(ordered_paths)
	return new /datum/supply_order(pack, orderer, rank, user?.ckey, "Заказ битраннера через NexaCache", null)

/obj/machinery/computer/order_console/bitrunning/proc/queue_cargo_order(list/ordered_paths, mob/user)
	if(isnull(SSshuttle))
		return FALSE
	SSshuttle.shoppinglist += build_delivery_order(ordered_paths, user)
	return TRUE

/obj/machinery/computer/order_console/bitrunning/proc/deliver_order(list/ordered_paths, mob/user)
	var/turf/delivery_turf = get_turf(src)
	if(QDELETED(src) || isnull(delivery_turf))
		return FALSE
	var/datum/supply_order/order = build_delivery_order(ordered_paths, user)
	var/obj/structure/closet/supplypod/bluespacepod/pod = new()
	var/obj/structure/closet/crate/crate = order.generate(pod)
	if(!istype(crate))
		qdel(pod)
		return FALSE
	var/has_cargo = FALSE
	for(var/atom/movable/thing as anything in crate.contents)
		if(!istype(thing, /obj/item/paper/fluff/jobs/cargo/manifest))
			has_cargo = TRUE
			break
	if(!has_cargo)
		qdel(crate)
		qdel(pod)
		return FALSE
	new /obj/effect/pod_landingzone(delivery_turf, pod, crate)
	return TRUE

/obj/machinery/computer/order_console/bitrunning/proc/refund_points(final_cost, obj/item/card/id/card)
	var/datum/bank_account/account = card?.registered_account
	if(isnull(account))
		return FALSE
	account.bitrunning_points += final_cost
	return TRUE

/obj/machinery/computer/order_console/bitrunning/proc/subtract_points(final_cost, obj/item/card/id/card)
	var/datum/bank_account/account = card?.registered_account
	if(isnull(account) || account.bitrunning_points < final_cost)
		return FALSE
	account.bitrunning_points -= final_cost
	return TRUE

// Гиммик-диски загружают готовые наборы снаряжения на аватар.
/obj/item/disk/bitrunning/gimmick
	desc = "Диск с исходным кодом. Его можно использовать для предзагрузки гиммик-наборов в виртуальный домен."
	var/datum/bitrunning_gimmick/granted_loadout
	var/list/selectable_loadouts

/obj/item/disk/bitrunning/gimmick/Destroy()
	QDEL_NULL(granted_loadout)
	return ..()

/obj/item/disk/bitrunning/gimmick/load_onto_avatar(mob/living/carbon/human/neo, mob/living/carbon/human/avatar, domain_flags)
	if(isnull(granted_loadout))
		to_chat(neo, span_warning("Диск «[name]» не настроен: активируйте его в руке и выберите гиммик-набор."))
		return BITRUNNER_GEAR_LOAD_FAILED
	return granted_loadout.grant_loadout(neo, avatar, domain_flags)

/obj/item/disk/bitrunning/gimmick/attack_self(mob/user, modifiers)
	. = ..()

	if(granted_loadout)
		return

	var/names = list()
	for(var/datum/bitrunning_gimmick/loadout as anything in selectable_loadouts)
		names += initial(loadout.name)

	var/choice = tgui_input_list(user, message = "Выберите гиммик-набор",  title = "Программа битраннинга", items = names)
	if(isnull(choice) || !user.is_holding(src))
		return

	for(var/datum/bitrunning_gimmick/loadout as anything in selectable_loadouts)
		if(initial(loadout.name) == choice)
			granted_loadout = new loadout()

	if(isnull(granted_loadout))
		return

	balloon_alert(user, "выбрано")
	playsound(user, 'sound/machines/click.ogg', 50, TRUE)
	choice_made = choice

/datum/bitrunning_gimmick
	var/name = "Gimmick Loadout"
	var/list/obj/effect/proc_holder/spell/granted_spells
	var/list/obj/item/granted_items
	var/obj/item/container_item_type = /obj/item/storage/backpack/duffelbag
	var/prefix_container_name = TRUE

/datum/bitrunning_gimmick/proc/grant_loadout(mob/living/carbon/human/neo, mob/living/carbon/human/avatar, domain_flags)
	var/return_flags = NONE
	return_flags |= grant_items(neo, avatar, domain_flags)
	return_flags |= grant_abilities(neo, avatar, domain_flags)
	return return_flags

/datum/bitrunning_gimmick/proc/grant_items(mob/living/carbon/human/neo, mob/living/carbon/human/avatar, domain_flags)
	if(!length(granted_items))
		return NONE

	if(domain_flags & DOMAIN_FORBIDS_ITEMS)
		return BITRUNNER_GEAR_LOAD_BLOCKED

	var/obj/item/container_item = new container_item_type()
	if(prefix_container_name)
		container_item.name = "[initial(container_item.name)] — [lowertext(name)]"

	for(var/obj/item/granted_item as anything in granted_items)
		new granted_item(container_item)

	avatar.put_in_hands(container_item)

	return NONE

/datum/bitrunning_gimmick/proc/grant_abilities(mob/living/carbon/human/neo, mob/living/carbon/human/avatar, domain_flags)
	if(!length(granted_spells))
		return NONE

	if(domain_flags & DOMAIN_FORBIDS_ABILITIES)
		return BITRUNNER_GEAR_LOAD_BLOCKED

	var/return_flags = NONE

	for(var/obj/effect/proc_holder/spell/granted_spell as anything in granted_spells)
		var/already_known = FALSE
		for(var/obj/effect/proc_holder/spell/existing as anything in avatar.mob_spell_list)
			if(existing.type == granted_spell)
				already_known = TRUE
				break
		if(!already_known && avatar.mind)
			for(var/obj/effect/proc_holder/spell/existing as anything in avatar.mind.spell_list)
				if(existing.type == granted_spell)
					already_known = TRUE
					break

		if(already_known)
			return_flags |= BITRUNNER_GEAR_LOAD_FAILED
			continue

		avatar.AddSpell(new granted_spell)

	return return_flags

/obj/item/disk/bitrunning/gimmick/dungeon
	name = "bitrunning gimmick: dungeon crawling"
	selectable_loadouts = list(
		/datum/bitrunning_gimmick/alchemist,
		/datum/bitrunning_gimmick/rogue,
		/datum/bitrunning_gimmick/healer,
		/datum/bitrunning_gimmick/wizard,
	)

/datum/bitrunning_gimmick/alchemist
	name = "Alchemist"

	granted_items = list(
		/obj/item/clothing/suit/bio_suit/plaguedoctorsuit,
		/obj/item/clothing/head/plaguedoctorhat/plague,
		/obj/item/clothing/mask/gas/plaguedoctor,
		/obj/item/storage/box/alchemist_basic_chems,
		/obj/item/storage/box/alchemist_basic_chems,
		/obj/item/storage/box/alchemist_random_chems,
		/obj/item/storage/box/alchemist_chemistry_kit,
	)

/obj/item/reagent_containers/glass/bottle/alchemist_basic
	name = "unlabeled bottle"
	volume = 50
	desc = "Маленький флакон. Вы не помните, что в него налили."

/obj/item/reagent_containers/glass/bottle/alchemist_basic/add_initial_reagents()
	var/list/possible_reagents = list(
		/datum/reagent/aluminium,
		/datum/reagent/bromine,
		/datum/reagent/carbon,
		/datum/reagent/chlorine,
		/datum/reagent/copper,
		/datum/reagent/consumable/ethanol,
		/datum/reagent/fluorine,
		/datum/reagent/hydrogen,
		/datum/reagent/iodine,
		/datum/reagent/iron,
		/datum/reagent/lithium,
		/datum/reagent/mercury,
		/datum/reagent/nitrogen,
		/datum/reagent/oxygen,
		/datum/reagent/phosphorus,
		/datum/reagent/potassium,
		/datum/reagent/radium,
		/datum/reagent/silicon,
		/datum/reagent/sodium,
		/datum/reagent/stable_plasma,
		/datum/reagent/consumable/sugar,
		/datum/reagent/sulfur,
		/datum/reagent/toxin/acid,
		/datum/reagent/water,
		/datum/reagent/fuel,
		/datum/reagent/toxin/leadacetate,
		/datum/reagent/consumable/liquidgibs,
		/datum/reagent/consumable/nutriment,
		/datum/reagent/consumable/coffee,
	)

	var/our_reagent = pick(possible_reagents)
	reagents.add_reagent(our_reagent, 50)

/obj/item/reagent_containers/glass/bottle/alchemist_random
	name = "skull-labeled bottle"
	volume = 50
	desc = "Маленький флакон. Вы не помните, что в него налили."

	var/static/list/possible_adjectives = list(
		"unlabeled",
		"skull-labeled",
		"heart-labeled",
		"explosion-labeled",
		"fish-labeled",
		"smiley-labeled",
		"frown-labeled",
		"interrobang-labeled",
		"plus-labeled",
		"d20-labeled",
		"unreadably-labeled",
		"black-labeled",
		"empty-labeled",
		"age-yellowed",
		"blood-tinged",
		"ash-marred",
		"claw-scratched",
		"marker-marked",
		"cracked",
		"ominous",
	)

/obj/item/reagent_containers/glass/bottle/alchemist_random/Initialize(mapload)
	. = ..()
	name = "[pick(possible_adjectives)] bottle"

/obj/item/reagent_containers/glass/bottle/alchemist_random/add_initial_reagents()
	var/our_reagent = get_random_reagent_id()
	var/our_amount = rand(20, 50)
	reagents.add_reagent(our_reagent, our_amount)

/obj/item/storage/box/alchemist_basic_chems
	name = "alchemist's basic chemicals"
	desc = "Коробка с простыми реагентами для начинающего алхимика."

/obj/item/storage/box/alchemist_basic_chems/PopulateContents()
	for(var/i in 1 to 4)
		new /obj/item/reagent_containers/glass/bottle/alchemist_basic(src)

/obj/item/storage/box/alchemist_random_chems
	name = "alchemist's strange chemicals"
	desc = "Коробка с флаконами, содержимое которых лучше не нюхать."

/obj/item/storage/box/alchemist_random_chems/PopulateContents()
	for(var/i in 1 to 3)
		new /obj/item/reagent_containers/glass/bottle/alchemist_random(src)

/obj/item/storage/box/alchemist_chemistry_kit
	name = "alchemist's chemistry kit"
	desc = "Набор посуды для смешивания всего, что плохо лежит."

/obj/item/storage/box/alchemist_chemistry_kit/PopulateContents()
	new /obj/item/reagent_containers/glass/beaker(src)
	new /obj/item/reagent_containers/glass/beaker/large(src)
	new /obj/item/reagent_containers/dropper(src)
	new /obj/item/reagent_containers/syringe(src)

/datum/bitrunning_gimmick/rogue
	name = "Rogue"

	granted_items = list(
		/obj/item/clothing/under/color/black,
		/obj/item/clothing/shoes/sneakers/black/rogue,
		/obj/item/clothing/mask/facescarf/rogue,
		/obj/item/clothing/glasses/cover/eyepatch/rogue,
		/obj/item/bedsheet/black/rogue_cape,
		/obj/item/storage/belt/fannypack/black/rogue,
		/obj/item/knife/combat/survival,
	)

/obj/item/clothing/shoes/sneakers/black/rogue
	name = "sneaker of SNEAKING"

/obj/item/bedsheet/black/rogue_cape
	name = "cape of DARKNESS"

/datum/bitrunning_gimmick/healer
	name = "Healer"

	granted_items = list(
		/obj/item/clothing/under/costume/singer/yellow,
		/obj/item/clothing/shoes/singery,
		/obj/item/rod_of_asclepius,
		/obj/item/storage/medkit/surgery,
		/obj/item/emergency_bed,
		/obj/item/food/canned/larvae,
		/obj/item/reagent_containers/dropper,
	)

/obj/item/storage/firstaid/surgery
	name = "surgery kit"
	desc = "Набор для тех, кто предпочитает лечить не молитвой, а скальпелем."

/obj/item/storage/firstaid/surgery/PopulateContents()
	new /obj/item/scalpel(src)
	new /obj/item/cautery(src)
	new /obj/item/hemostat(src)
	new /obj/item/retractor(src)
	new /obj/item/surgical_drapes(src)

/datum/bitrunning_gimmick/wizard
	name = "Wizard"

	granted_items = list(
		/obj/item/clothing/head/wizard/fake,
		/obj/item/clothing/suit/wizrobe/fake,
		/obj/item/clothing/glasses/cover/eyepatch/medical/chuuni,
		/obj/item/staff,
		/obj/item/toy/eightball,
		/obj/item/storage/fancy/cigarettes/cigpack_cannabis,
		/obj/item/storage/box/matches,
	)

	granted_spells = list(
		/obj/effect/proc_holder/spell/aoe_turf/untie_shoes,
		/obj/effect/proc_holder/spell/targeted/smoke,
	)

/obj/effect/proc_holder/spell/aoe_turf/untie_shoes
	name = "Untie Shoelaces"
	desc = "Безобидное заклинание, развязывающее шнурки у всех рядом."
	school = "transmutation"
	charge_max = 100
	clothes_req = NONE
	invocation = "LIGARE NON POTEST"
	invocation_type = "whisper"
	range = 3
	cooldown_min = 20
	action_icon_state = "knock"

/obj/effect/proc_holder/spell/aoe_turf/untie_shoes/cast(list/targets, mob/user = usr)
	SEND_SOUND(user, sound('sound/magic/knock.ogg'))
	for(var/turf/T in targets)
		for(var/mob/living/carbon/victim in T.contents)
			if(victim == user)
				continue
			var/obj/item/clothing/shoes/worn_shoes = victim.shoes
			if(!istype(worn_shoes) || !worn_shoes.can_be_tied || worn_shoes.tied == SHOES_UNTIED)
				continue
			worn_shoes.adjust_laces(SHOES_UNTIED)

/obj/item/disk/bitrunning/gimmick/sports
	name = "bitrunning gimmick: sports"
	selectable_loadouts = list(
		/datum/bitrunning_gimmick/boxer,
		/datum/bitrunning_gimmick/skater,
		/datum/bitrunning_gimmick/archer,
		/datum/bitrunning_gimmick/fisher,
		/datum/bitrunning_gimmick/gamer,
	)

/datum/bitrunning_gimmick/boxer
	name = "Boxer"

	granted_items = list(
		/obj/item/clothing/gloves/boxing/evil,
		/obj/item/clothing/under/shorts/red,
		/obj/item/reagent_containers/food/condiment/protein,
		/obj/item/reagent_containers/food/drinks/drinkingglass/filled/protein_blend,
	)

/obj/item/reagent_containers/food/condiment/protein
	name = "protein powder"
	desc = "Порошок для тех, кто качает не только навыки."
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 30)

/obj/item/reagent_containers/food/condiment/protein/on_reagent_change(changetype)
	. = ..()
	name = "protein powder"
	desc = "Порошок для тех, кто качает не только навыки."
	if(!reagents.total_volume)
		icon_state = "emptycondiment"

/obj/item/reagent_containers/food/drinks/drinkingglass/filled/protein_blend
	name = "Protein Blend"
	list_reagents = list(/datum/reagent/consumable/nutriment = 50)

/obj/item/reagent_containers/food/drinks/drinkingglass/filled/protein_blend/on_reagent_change(changetype)
	. = ..()
	name = "Protein Blend"
	desc = "Стакан протеинового коктейля. Пахнет решимостью и немного бананом."

/datum/bitrunning_gimmick/skater
	name = "Skater"

	granted_items = list(
		/obj/item/clothing/shoes/wheelys,
		/obj/item/melee/skateboard,
		/obj/item/clothing/suit/costume/wellworn_shirt/graphic,
		/obj/item/clothing/head/soft/black,
		/obj/item/clothing/shoes/sneakers/black,
		/obj/item/storage/cans/sixenergydrink,
	)

/datum/bitrunning_gimmick/archer
	name = "Archer"
	container_item_type = /obj/item/storage/backpack/duffelbag

	granted_items = list(
		/obj/item/clothing/under/costume/kimono,
		/obj/item/clothing/shoes/sandal/alt,
		/obj/item/gun/ballistic/bow/longbow,
		/obj/item/storage/bag/quiver/endless,
		/obj/item/ammo_casing/arrow/holy/blazing,
	)

/obj/item/storage/belt/quiver/full/PopulateContents()
	for(var/i in 1 to 15)
		new /obj/item/ammo_casing/caseless/arrow(src)

/datum/bitrunning_gimmick/fisher
	name = "Fisher"
	container_item_type = /obj/item/storage/backpack/duffelbag

	granted_items = list(
		/obj/item/clothing/under/misc/overalls,
		/obj/item/clothing/suit/jacket/miljacket,
		/obj/item/clothing/head/soft/black,
		/obj/item/clothing/shoes/jackboots,
		/obj/item/storage/toolbox/fishing/small,
		/obj/item/bait_can/worm/premium,
		/obj/item/grenade/iedcasing/spawned,
		/obj/item/stock_parts/cell/lead,
		/obj/item/reagent_containers/food/drinks/beer/light,
	)

/datum/bitrunning_gimmick/gamer
	name = "Gamer"

	granted_items = list(
		/obj/item/clothing/under/suit/black_really,
		/obj/item/clothing/shoes/laceup,
		/obj/item/clothing/gloves/color/black,
		/obj/item/clothing/glasses/sunglasses,
		/obj/item/modular_computer/laptop/gamer,
		/obj/item/storage/cans/sixgamerdrink,
	)

/obj/item/modular_computer/laptop/preset/gamer
	desc = "Дорогой ноутбук, который часто используют для метагейминга."
	device_theme = PDA_THEME_TERMINAL
	start_open = FALSE

/obj/item/modular_computer/laptop/preset/gamer/install_programs()
	var/obj/item/computer_hardware/hard_drive/hard_drive = all_components[MC_HDD]
	if(!hard_drive)
		return
	hard_drive.store_file(new /datum/computer_file/program/filemanager)
	hard_drive.store_file(new /datum/computer_file/program/notepad)
