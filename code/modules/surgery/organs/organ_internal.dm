/obj/item/organ
	name = "organ"
	icon = 'icons/obj/surgery.dmi'
	var/mob/living/carbon/owner = null
	var/status = ORGAN_ORGANIC
	w_class = WEIGHT_CLASS_SMALL
	throwforce = 0
	var/zone = BODY_ZONE_CHEST
	var/slot
	// DO NOT add slots with matching names to different zones - it will break internal_organs_slot list!
	var/organ_flags = ORGAN_EDIBLE
	var/maxHealth = STANDARD_ORGAN_THRESHOLD
	var/damage = 0		//total damage this organ has sustained
	///Healing factor and decay factor function on % of maxhealth, and do not work by applying a static number per tick
	var/healing_factor 	= 0										//fraction of maxhealth healed per on_life(), set to 0 for generic organs
	var/decay_factor 	= 0										//same as above but when without a living owner, set to 0 for generic organs
	var/high_threshold	= STANDARD_ORGAN_THRESHOLD * 0.45		//when severe organ damage occurs
	var/low_threshold	= STANDARD_ORGAN_THRESHOLD * 0.1		//when minor organ damage occurs
	var/severe_cooldown	//cooldown for severe effects, used for synthetic organ emp effects.
	var/emp_recovery_timer

	///Organ variables for determining what we alert the owner with when they pass/clear the damage thresholds
	var/prev_damage = 0
	var/low_threshold_passed
	var/high_threshold_passed
	var/now_failing
	var/now_fixed
	var/high_threshold_cleared
	var/low_threshold_cleared

	// Пустые on_life не подписываются на живую стадию. Распад обрабатывается отдельно.
	// FALSE допустим только вместе с пустым on_life; это проверяет CI.
	var/processes_on_life = TRUE

	///When you take a bite you cant jam it in for surgery anymore.
	var/useable = TRUE
	var/list/food_reagents = list(/datum/reagent/consumable/nutriment = 5)
	var/ru_name = ""
	var/ru_name_v = ""
	var/ru_name_capital = ""
	// Поступивший извне или повторно установленный орган считается трансплантатом.
	var/organ_origin = ORGAN_ORIGIN_TRANSPLANT
	// Сигналы функций, которые орган может взять на себя вместо обычной обработки тела.
	var/list/life_functions
	// Стадия и абсолютный путь proc доступны по типу, без создания физического органа.
	var/absence_stage
	var/absence_handler
	// Дополнительный орган может следовать за анатомическим местом другой роли.
	var/associated_slot
	// Собственные подписки на тело подключаются и снимаются вместе с местом установки.
	var/list/installed_signals
	// До пересадки орган мог иметь собственную настройку стороны или точной зоны.
	var/zone_before_species
	// По умолчанию орган не реагирует на переполнение хранилища нанитов.
	var/nanite_overflow_stage = NONE
	// Маска вмешательств в этом слоте. Общие операции не требуют разрешающего бита.
	var/supported_operations = NONE
	// Допускает обработку органа перевязочными материалами при открытом доступе.
	var/allows_surgical_dressing = FALSE
	// Вариант принадлежит физическому экземпляру и не переносит личность.
	var/organ_modification
	// Состав общих подписок одинаков для всех органов, в том числе многоместных.
	var/static/list/organ_signal_handlers = list(
		COMSIG_LIVING_MEDICAL_SCAN = PROC_REF(on_medical_scan),
		COMSIG_CARBON_DAMAGE_ALL_ORGANS = PROC_REF(on_all_organs_damage),
		COMSIG_CARBON_HEAL_ORGANS = PROC_REF(on_organs_healed),
		COMSIG_CARBON_STIMULATE_ORGANS = PROC_REF(on_stimulation),
		COMSIG_CARBON_ORGAN_EMP = PROC_REF(on_organ_emp),
	)
	// Штатный обработчик уступает органу, явно заменяющему функцию, независимо от имён слотов.
	var/life_function_priority = LIFE_PRIORITY_ORGAN
	// Тип выбирает ровно одну стадию для своей живой подписки.
	var/organ_life_stage = COMSIG_CARBON_ORGAN_LIFE

/obj/item/organ/Initialize(mapload)
	. = ..()
	if(associated_slot && !installed_signals?[COMSIG_SPECIES_GAIN])
		LAZYSET(installed_signals, COMSIG_SPECIES_GAIN, PROC_REF(on_associated_form_changed))
	if(organ_flags & ORGAN_EDIBLE)
		AddComponent(/datum/component/edible, food_reagents, null, RAW | MEAT | GROSS, null, 10, null, null, null, CALLBACK(src, PROC_REF(OnEatFrom)))
	START_PROCESSING(SSobj, src)

/obj/item/organ/Destroy()
	if(owner)
		// The special flag is important, because otherwise mobs can die
		// while undergoing transformation into different mobs.
		Remove(TRUE)
	QDEL_NULL(limb_mount)
	return ..()

// Редактор может повторно применить выбор к тому же экземпляру без извлечения и лечения.
/obj/item/organ/proc/apply_starting_preferences(mob/living/carbon/human/body, datum/preferences/prefs)
	if(owner)
		return installed_in(body)
	return Insert(body, drop_if_replaced = FALSE)

// Настройка меняет сам предмет до установки и остаётся с ним при пересадке.
/obj/item/organ/proc/apply_organ_modification(modification_type)
	if(owner || organ_modification || !ispath(modification_type, /datum/organ_modification) || contains_identity())
		return FALSE
	var/list/catalogue = GLOB.body_modifications.organs[type]
	var/allowed = FALSE
	for(var/list/option as anything in catalogue?["options"])
		if(option["modification"] == modification_type)
			allowed = TRUE
			break
	if(!allowed || !organ_modification_supported(type, modification_type))
		return FALSE
	var/datum/organ_modification/modification = new modification_type
	modification.apply(src)
	organ_modification = modification_type
	qdel(modification)
	return TRUE

/// Returns the `internal_organs_slot` keys this organ occupies while inside a mob.
/// Most organs take a single `slot`; arm-mounted cyberimplants take both arms at once.
/obj/item/organ/proc/get_organ_slots()
	return list(slot)

// При автоматической выдаче проверяем все места до Insert(), который умеет вытеснять органы.
/obj/item/organ/proc/can_install_automatically(mob/living/carbon/body, obj/item/organ/previous)
	if(QDELETED(body) || QDELETED(src) || owner || (previous && (QDELETED(previous) || previous.owner != body || previous.slot != slot || body.getorganslot(slot) != previous)))
		return FALSE
	if(limb_socket)
		var/obj/item/bodypart/part = body.limbs_by_id?[body.anatomy_limb_id(slot, zone_for_body(body))]
		var/datum/limb_mount/plan = plan_limb_mount(part, limb_socket)
		if(!plan)
			return FALSE
		. = (slot in plan.organ_slots) && plan.matches(body, replace_current = !!previous)
		if(. && previous)
			var/list/occupied = plan.replacements()
			. = length(occupied) == 1 && occupied[1] == previous
		qdel(plan)
		return
	for(var/required_slot in get_organ_slots())
		var/obj/item/organ/current = body.getorganslot(required_slot)
		if(current && current != previous)
			return FALSE
	return TRUE

/// Whether this organ should be treated as being inside `target_zone` (used to list extractable organs).
/obj/item/organ/proc/occupies_zone(target_zone)
	return zone == target_zone

// В теле приоритет имеет анатомия носителя. У внешнего органа остаётся его собственная зона.
/obj/item/organ/proc/zone_for_body(mob/living/carbon/target)
	if(!target || zone == "abstract")
		return zone
	var/datum/species/form = target.dna?.species
	var/role = associated_slot ? form?.placement_role(slot, associated_slot) : slot
	var/target_zone = (role && role != slot && target.get_anatomy_zone(role)) || form?.resolve_organ_zone(role) || zone_before_species || zone
	return get_surgery_zone(target, target_zone)

/obj/item/organ/proc/installed_limb_id(mob/living/carbon/body)
	var/role = associated_slot ? body.dna?.species?.placement_role(slot, associated_slot) : slot
	return limb_mount?.primary_id || body.anatomy_limb_id(role || slot, zone)

/obj/item/organ/proc/accessible_from_limb(obj/item/bodypart/part, target_zone)
	if(QDELETED(part) || QDELETED(owner) || part.owner != owner || !occupies_zone(target_zone))
		return FALSE
	if(limb_mount)
		return part.module_at(limb_mount.socket_id) == src
	return installed_limb_id(owner) == part.limb_slot_id

/obj/item/organ/proc/apply_surgical_dressing(obj/item/stack/stock)
	if(!allows_surgical_dressing || status != ORGAN_ORGANIC || !damage || (organ_flags & ORGAN_FAILING) || !istype(stock) || QDELETED(stock))
		return FALSE
	var/mob/living/carbon/patient = owner
	if(QDELETED(patient) || !stock.use(1) || QDELETED(src) || owner != patient)
		return FALSE
	setOrganDamage(0)
	return TRUE

// У парного модуля или модуля дополнительной руки может не быть глобальной роли.
/obj/item/organ/proc/installed_in(mob/living/carbon/body)
	return ORGAN_INSTALLED_IN(src, body)

// Привязка хранилища к действующей установке, включая парные и дополнительные модули.
/obj/item/organ/proc/installed_owner()
	RETURN_TYPE(/mob/living/carbon)
	if(installed_in(owner))
		return owner

// В том числе для трансплантатов, отсутствующих в штатной схеме нового вида.
/obj/item/organ/proc/on_associated_form_changed(mob/living/carbon/body, datum/species/form, datum/species/previous)
	SIGNAL_HANDLER
	if(installed_in(body) && form?.is_active_on(body))
		apply_species_zone(body)
		associated_form_changed(body, form, previous)

/obj/item/organ/proc/associated_form_changed(mob/living/carbon/body, datum/species/form, datum/species/previous)
	return

/obj/item/organ/proc/apply_species_zone(mob/living/carbon/target)
	var/new_zone = zone_for_body(target)
	if(new_zone == zone)
		return
	if(isnull(zone_before_species))
		zone_before_species = zone
	zone = new_zone

/obj/item/organ/proc/can_insert_into_zone(target_zone, mob/living/carbon/target)
	if(slot == ORGAN_SLOT_BRAIN && target?.dna?.species && !target.dna.species.resolve_organ_type(slot))
		return FALSE
	return zone_for_body(target) == target_zone

/// Last chance for an organ to reconfigure itself for the zone surgery is installing it into.
/obj/item/organ/proc/prepare_insert(mob/living/carbon/target, target_zone)
	return

/obj/item/organ/proc/schedule_emp_recovery()
	if(emp_recovery_timer)
		deltimer(emp_recovery_timer)
	emp_recovery_timer = addtimer(CALLBACK(src, PROC_REF(clear_emp_damage)), rand(5 MINUTES, 15 MINUTES), TIMER_STOPPABLE)

/obj/item/organ/proc/clear_emp_damage()
	if(QDELETED(src))
		return
	emp_recovery_timer = null
	organ_flags &= ~ORGAN_SYNTHETIC_EMP

// Снимок места нужен только при замене или переносе. Новое крепление заново проверяет оба гнезда.
/datum/organ_placement
	var/obj/item/organ/organ
	var/primary_id
	var/paired_id
	var/socket_id
	var/organ_origin

/datum/organ_placement/New(obj/item/organ/installed)
	..()
	organ = installed
	primary_id = organ.limb_mount?.primary_id
	paired_id = organ.limb_mount?.paired_id
	socket_id = organ.limb_mount?.socket_id
	organ_origin = organ.organ_origin

/datum/organ_placement/Destroy()
	organ = null
	return ..()

/datum/organ_placement/proc/install(mob/living/carbon/body, keep_origin)
	if(QDELETED(body) || QDELETED(organ) || organ.owner || organ.loc || (organ.contains_identity() && (body.mind || body.key || body.client)))
		return FALSE
	var/obj/item/bodypart/part
	if(socket_id)
		part = body.limbs_by_id?[primary_id]
		var/datum/limb_slot/place = body.limb_slots?[primary_id]
		if(QDELETED(part) || (paired_id && place?.paired_id != paired_id))
			return FALSE
	else if(!organ.can_install_automatically(body))
		return FALSE
	organ.organ_origin = keep_origin ? organ_origin : ORGAN_ORIGIN_TRANSPLANT
	if(part)
		part.install_module(organ, socket_id, special = TRUE)
	else
		organ.Insert(body, special = TRUE)
	if(QDELETED(organ))
		return FALSE
	if(!organ.owner)
		organ.organ_origin = ORGAN_ORIGIN_TRANSPLANT
	return organ.owner == body

// Обработчик извлечения может самостоятельно забрать орган. Чужое владение не меняем.
/datum/organ_placement/proc/finish(mob/living/carbon/body, datum/species/expected_species, atom/fallback, committed, drop_if_replaced)
	if(QDELETED(organ) || organ.owner || organ.loc)
		return
	if(!committed && !QDELETED(body) && body.dna?.species == expected_species)
		if(install(body, TRUE) || QDELETED(organ) || organ.owner || organ.loc)
			return
	if(committed && !drop_if_replaced && !organ.contains_identity())
		qdel(organ)
	else if(!QDELETED(fallback))
		organ.forceMove(fallback)

// Во время смены формы личность уже перешла в новое тело и остаётся там при снятии органов.
/obj/item/organ/proc/remove_for_transformation()
	return Remove(TRUE)

/obj/item/organ/proc/contains_identity()
	return FALSE

// Временный экземпляр может перейти другому владельцу ещё до возврата из Insert() или Remove().
/obj/item/organ/proc/discard_unclaimed(atom/fallback)
	if(owner || loc || QDELETED(src))
		return
	if(!contains_identity())
		qdel(src)
	else if(!QDELETED(fallback))
		forceMove(fallback)

/obj/item/organ/proc/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = TRUE)
	SHOULD_CALL_PARENT(TRUE)
	if(!iscarbon(M) || owner || QDELETED(M) || QDELETED(src))
		return FALSE
	if(slot == ORGAN_SLOT_BRAIN && M.dna?.species && !M.dna.species.resolve_organ_type(slot))
		return FALSE

	var/datum/species/expected_species = M.dna?.species
	var/atom/original_location = loc
	var/list/taken_slots
	var/list/replacements
	if(limb_socket)
		if(!limb_mount)
			var/id = M.anatomy_limb_id(slot, zone_for_body(M))
			limb_mount = plan_limb_mount(M.limbs_by_id?[id], limb_socket)
		if(!limb_mount || limb_mount.installing)
			return FALSE
		if(!limb_mount.approve(M, TRUE) || QDELETED(src) || owner || M.dna?.species != expected_species)
			if(!owner)
				QDEL_NULL(limb_mount)
			return FALSE
		limb_mount.installing = TRUE
		taken_slots = limb_mount.organ_slots
		replacements = limb_mount.replacements()
	else
		taken_slots = get_organ_slots()
		for(var/organ_slot in taken_slots)
			var/obj/item/organ/replaced = M.getorganslot(organ_slot)
			if(replaced && replaced != src)
				LAZYOR(replacements, replaced)

	var/atom/fallback = length(replacements) ? M.drop_location() : null
	var/list/removed
	for(var/obj/item/organ/replaced as anything in replacements)
		if(QDELETED(replaced) || replaced.owner != M || QDELETED(src) || owner || loc != original_location || QDELETED(M) || M.dna?.species != expected_species)
			break
		var/datum/organ_placement/position = new(replaced)
		LAZYADD(removed, position)
		replaced.Remove(TRUE)
	. = !QDELETED(src) && !owner && loc == original_location && !QDELETED(M) && M.dna?.species == expected_species \
		&& length(removed) == length(replacements) && connect_organ(M, special, drop_if_replaced, taken_slots)
	if(!. && !QDELETED(src) && !owner)
		QDEL_NULL(limb_mount)
		if(!loc && !QDELETED(original_location))
			forceMove(original_location)
	for(var/datum/organ_placement/position as anything in removed)
		position.finish(M, expected_species, fallback, ., drop_if_replaced)
		qdel(position)
	return . && !QDELETED(src) && !QDELETED(M) && owner == M

/obj/item/organ/proc/connect_organ(mob/living/carbon/M, special, drop_if_replaced, list/taken_slots)
	SHOULD_CALL_PARENT(TRUE)
	for(var/organ_slot in taken_slots)
		if(M.getorganslot(organ_slot))
			return FALSE
	if(limb_socket && !limb_mount?.connect(M))
		return FALSE

	organ_flags &= ~ORGAN_FROZEN

	apply_species_zone(M)
	owner = M
	M.internal_organs |= src
	for(var/organ_slot in taken_slots)
		M.internal_organs_slot[organ_slot] = src
	if(processes_on_life)
		RegisterSignal(M, initial(organ_life_stage), PROC_REF(on_body_organ_life))
	RegisterSignal(M, COMSIG_CARBON_ORGAN_DECAY, PROC_REF(on_body_organ_decay))
	for(var/signal in organ_signal_handlers)
		RegisterSignal(M, signal, organ_signal_handlers[signal])
	for(var/signal in installed_signals)
		RegisterSignal(M, signal, installed_signals[signal])
	if(supported_operations)
		RegisterSignal(M, COMSIG_CARBON_CHECK_SURGERY, PROC_REF(on_check_surgery))
	if(length(life_functions))
		register_life_functions(M, life_functions, PROC_REF(on_life_function))
	if(nanite_overflow_stage)
		RegisterSignal(M, COMSIG_CARBON_NANITE_OVERFLOW, PROC_REF(on_nanite_overflow))
	var/atom/previous_location = loc
	SEND_SIGNAL(src, COMSIG_ORGAN_INSERTED)
	if(QDELETED(src) || QDELETED(M) || owner != M)
		return FALSE
	if(loc != previous_location)
		Remove(TRUE)
		return FALSE
	moveToNullspace()
	if(QDELETED(src) || QDELETED(M) || owner != M)
		return FALSE
	for(var/X in actions)
		var/datum/action/A = X
		A.Grant(M)
		if(QDELETED(src) || QDELETED(M) || owner != M)
			return FALSE
	STOP_PROCESSING(SSobj, src)
	if(limb_mount)
		limb_mount.installing = FALSE
		SEND_SIGNAL(M, COMSIG_CARBON_LIMB_MODULE_INSTALLED, src, limb_mount.primary_id, limb_mount.socket_id, limb_mount.paired_id)
	if(QDELETED(src) || QDELETED(M) || owner != M)
		return FALSE
	if(organ_flags & ORGAN_SYNTHETIC)
		register_activation_signals(M)
	if(QDELETED(src) || QDELETED(M) || owner != M)
		return FALSE
	SEND_SIGNAL(M, COMSIG_MOB_ORGAN_ADD, src, special, drop_if_replaced)
	return !QDELETED(src) && !QDELETED(M) && owner == M

//Special is for instant replacement like autosurgeons
/obj/item/organ/proc/Remove(special = FALSE)
	SHOULD_CALL_PARENT(TRUE)
	if(owner && !(src in owner.internal_organs))
		return
	if(owner && signal_procs?[owner]?[COMSIG_MOVABLE_Z_CHANGED])
		UnregisterSignal(owner, COMSIG_MOVABLE_Z_CHANGED)
	deactivate(TRUE)
	organ_origin = ORGAN_ORIGIN_TRANSPLANT
	var/list/taken_slots = limb_mount ? limb_mount.organ_slots : get_organ_slots()
	if(owner)
		UnregisterSignal(owner, organ_signal_handlers)
		if(length(installed_signals))
			UnregisterSignal(owner, installed_signals)
		if(supported_operations)
			UnregisterSignal(owner, COMSIG_CARBON_CHECK_SURGERY)
		if(length(life_functions))
			unregister_life_functions(owner, life_functions)
		if(nanite_overflow_stage)
			UnregisterSignal(owner, COMSIG_CARBON_NANITE_OVERFLOW)
		owner.internal_organs -= src
		UnregisterSignal(owner, list(initial(organ_life_stage), COMSIG_CARBON_ORGAN_DECAY))
		for(var/organ_slot in taken_slots)
			if(owner.internal_organs_slot[organ_slot] == src)
				owner.internal_organs_slot.Remove(organ_slot)
		if((organ_flags & ORGAN_VITAL) && !special && !(owner.status_flags & GODMODE))
			owner.death()
		for(var/X in actions)
			var/datum/action/A = X
			A.Remove(owner)
		. = owner //for possible subtypes specific post-removal code.
	SEND_SIGNAL(src, COMSIG_ORGAN_REMOVED)//SPLURT EDIT ADD - gregnancy
	owner = null
	if(!isnull(zone_before_species))
		zone = zone_before_species
		zone_before_species = null
	START_PROCESSING(SSobj, src)
	for(var/datum/action/action in actions)
		UnregisterSignal(action, list(COMSIG_ACTION_TRIGGER, COMSIG_ACTION_ISAVAILABLE))
	if(signal_procs?[SSsecurity_level]?[COMSIG_SECURITY_LEVEL_CHANGED])
		UnregisterSignal(SSsecurity_level, COMSIG_SECURITY_LEVEL_CHANGED)
	if(limb_mount && .)
		var/datum/limb_mount/previous_mount = limb_mount
		limb_mount = null
		previous_mount.disconnect(.)
		qdel(previous_mount)
	var/mob/living/carbon/previous_owner = .
	if(!QDELETED(previous_owner))
		SEND_SIGNAL(previous_owner, COMSIG_MOB_ORGAN_REMOVE, src, special)

/obj/item/organ/proc/on_organ_emp(mob/living/carbon/body, severity)
	SIGNAL_HANDLER
	if(QDELETED(src) || QDELETED(body) || owner != body)
		return
	// У генокрада мозг может находиться в contents и уже получить этот импульс в living.emp_act().
	if(loc != body)
		emp_act(severity)
	if(!QDELETED(src) && (organ_flags & ORGAN_SYNTHETIC_EMP))
		schedule_emp_recovery()

/obj/item/organ/proc/on_stimulation(mob/living/carbon/body, recovery, list/by_role)
	SIGNAL_HANDLER
	if(QDELETED(src) || QDELETED(body) || owner != body || !(organ_flags & ORGAN_FAILING))
		return
	if(by_role)
		var/amount = by_role[slot]
		if(amount > 0 && !(body.status_flags & GODMODE) && body.get_anatomy_item(slot) == src)
			adjust_installed_damage(-amount)
	else if(recovery > 0)
		applyOrganDamage(-recovery)

/obj/item/organ/proc/on_organs_healed(mob/living/carbon/body, admin_revive)
	SIGNAL_HANDLER
	if(!QDELETED(src) && !QDELETED(body) && owner == body)
		fully_heal_organ(admin_revive)

/obj/item/proc/fully_heal_organ(admin_revive)
	SHOULD_NOT_SLEEP(TRUE)
	if(admin_revive)
		obj_integrity = max_integrity

/obj/item/organ/fully_heal_organ(admin_revive)
	..()
	if(emp_recovery_timer)
		deltimer(emp_recovery_timer)
	clear_emp_damage()
	setOrganDamage(0)

/obj/item/organ/proc/on_check_surgery(mob/living/carbon/body, target_slot, operation, datum/surgery/procedure, target_zone)
	SIGNAL_HANDLER
	if(!QDELETED(src) && !QDELETED(body) && owner == body && body.get_anatomy_item(target_slot) == src && (supported_operations & operation))
		return COMPONENT_SURGERY_ALLOWED
	return NONE

/obj/item/organ/proc/on_all_organs_damage(mob/living/carbon/body, amount, maximum)
	SIGNAL_HANDLER
	// DCS запоминает слушателей до вызова первого из них. К этому моменту орган могли заменить.
	if(QDELETED(src) || QDELETED(body) || owner != body || (body.status_flags & GODMODE))
		return
	adjust_installed_damage(amount, maximum ? min(maximum, maxHealth) : maxHealth)

// Повреждение получает конкретный экземпляр, включая дополнительное гнездо того же протеза.
/obj/item/organ/proc/adjust_installed_damage(amount, maximum)
	if(!maximum)
		maximum = maxHealth
	applyOrganDamage(amount, maximum)
	if(!QDELETED(src))
		onDamage(amount, maximum)

/obj/item/organ/proc/on_nanite_overflow(mob/living/carbon/body, datum/nanite_program/protocol/unsafe_storage/protocol, stage)
	SIGNAL_HANDLER
	if(owner != body || QDELETED(src) || QDELETED(body) || QDELETED(protocol) || protocol.host_mob != body || (body.status_flags & GODMODE))
		return
	if(!nanite_overflow_stage || nanite_overflow_stage > stage)
		return
	// S.L.O.P. наносит урон без дополнительных эффектов onDamage().
	var/overflow_damage = protocol.roll_organ_damage(nanite_overflow_stage)
	if(overflow_damage)
		applyOrganDamage(overflow_damage)

// Каждый слушатель проверяет исходный тик: предыдущий мог сменить вид или пересадить орган.
/obj/item/organ/proc/on_body_organ_life(mob/living/carbon/body, seconds_per_tick, times_fired, datum/biological_tick/tick)
	SIGNAL_HANDLER
	if(tick?.body == body && BIOLOGICAL_TICK_VALID(tick, FALSE) && !QDELETED(src) && ORGAN_PLACEMENT_MATCHES(src, body))
		on_life(seconds_per_tick, times_fired, tick.processed)

/obj/item/organ/proc/on_body_organ_decay(mob/living/carbon/body, seconds_per_tick, times_fired, datum/biological_tick/tick)
	SIGNAL_HANDLER
	if(tick?.body == body && BIOLOGICAL_TICK_VALID(tick, TRUE) && body.stat == DEAD && !QDELETED(src) && ORGAN_PLACEMENT_MATCHES(src, body))
		on_death(seconds_per_tick, times_fired)

/obj/item/organ/proc/on_life_function(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/life_function/request, datum/subject)
	SIGNAL_HANDLER
	if(owner != body || QDELETED(src))
		return
	var/role = limb_mount ? "[limb_mount.primary_id]/[limb_mount.socket_id]" : slot
	request.offer(src, life_functions[function_signal], role, life_function_priority, TYPE_PROC_REF(/datum, can_perform_life_function))

// Переопределения дополняют эту проверку через родителя. Расход разрешён только выбранному исполнителю.
/obj/item/organ/can_perform_life_function(mob/living/carbon/body, function_signal, datum/subject)
	return !QDELETED(src) && owner == body && (limb_mount || (istext(slot) && length(slot))) && !(organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP))

/obj/item/organ/proc/on_find(mob/living/finder)
	return

/obj/item/organ/process()	//runs decay when outside of a person AND ONLY WHEN OUTSIDE (i.e. long obj).
	on_death() //Kinda hate doing it like this, but I really don't want to call process directly.

//Sources; life.dm process_organs
/obj/item/organ/proc/on_death(seconds, times_fired) //Runs when outside AND inside.
	decay(seconds, times_fired)

//Applys the slow damage over time decay
/obj/item/organ/proc/decay(seconds, times_fired)
	if(!can_decay())
		STOP_PROCESSING(SSobj, src)
		return
	is_cold()
	if(organ_flags & ORGAN_FROZEN)
		return
	applyOrganDamage(maxHealth * decay_factor * (seconds * 0.5))

/obj/item/organ/proc/can_decay()
	if(organ_flags & (ORGAN_NO_SPOIL | ORGAN_SYNTHETIC | ORGAN_FAILING))
		return FALSE
	if(owner) //species/effects with stabilized organs (vox, skeletons etc.) keep them from rotting inside the body
		if(slot == ORGAN_SLOT_HEART && HAS_TRAIT(owner, TRAIT_STABLEHEART))
			return FALSE
		if(slot == ORGAN_SLOT_LIVER && HAS_TRAIT(owner, TRAIT_STABLELIVER))
			return FALSE
	return TRUE

//Checks to see if the organ is frozen from temperature
/obj/item/organ/proc/is_cold()
	if(istype(loc, /obj/))//Freezer of some kind, I hope.
		if(is_type_in_typecache(loc, GLOB.freezing_objects))
			if(!(organ_flags & ORGAN_FROZEN))//Incase someone puts them in when cold, but they warm up inside of the thing. (i.e. they have the flag, the thing turns it off, this rights it.)
				organ_flags |= ORGAN_FROZEN
			return TRUE
		return (organ_flags & ORGAN_FROZEN) //Incase something else toggles it

	var/local_temp
	if(istype(loc, /turf/))//Only concern is adding an organ to a freezer when the area around it is cold.
		var/turf/T = loc
		var/datum/gas_mixture/enviro = T.return_air()
		local_temp = enviro.return_temperature()

	else if(!owner && ismob(loc))
		var/mob/M = loc
		if(is_type_in_typecache(M.loc, GLOB.freezing_objects))
			if(!(organ_flags & ORGAN_FROZEN))
				organ_flags |= ORGAN_FROZEN
			return TRUE
		var/datum/gas_mixture/enviro = M.loc?.return_air()
		local_temp = enviro?.return_temperature()

	if(owner)
		//Don't interfere with bodies frozen by structures.
		if(is_type_in_typecache(owner.loc, GLOB.freezing_objects))
			if(!(organ_flags & ORGAN_FROZEN))
				organ_flags |= ORGAN_FROZEN
			return TRUE
		local_temp = owner.bodytemperature

	if(!local_temp)//Shouldn't happen but in case
		return
	if(local_temp < BODYTEMP_FROZEN_THRESHOLD)//I have a pretty shaky citation that states -120 allows indefinite cyrostorage
		organ_flags |= ORGAN_FROZEN
		return TRUE
	organ_flags &= ~ORGAN_FROZEN
	return FALSE

/obj/item/organ/proc/on_life(seconds, times_fired, processed = NONE)	//repair organ damage if the organ is not failing or synthetic
	if(organ_flags & ORGAN_FAILING || !owner)
		return FALSE
	if(organ_flags & ORGAN_SYNTHETIC_EMP) //Synthetic organ has been emped, is now failing.
		applyOrganDamage(maxHealth * decay_factor)
		return FALSE
	if(organ_flags & ORGAN_SYNTHETIC)
		return TRUE
	// damage вперёд is_cold(): у подавляющего большинства органов урона нет, а
	// is_cold() лез в typecache и в bodytemperature владельца на каждом тике.
	// Флаг ORGAN_FROZEN, который is_cold() поддерживает, читает только decay(),
	// а тот зовёт is_cold() сам.
	if(damage && !is_cold())
		///Damage decrements by a percent of its maxhealth
		var/healing_amount = -(maxHealth * healing_factor)
		///Damage decrements again by a percent of its maxhealth, up to a total of 4 extra times depending on the owner's satiety
		healing_amount -= owner.satiety > 0 ? 4 * (maxHealth * healing_factor) * (owner.satiety / MAX_SATIETY) : 0
		if(healing_amount)
			applyOrganDamage(healing_amount) //to FERMI_TWEAK
	return TRUE

/obj/item/organ/examine(mob/user)
	. = ..()

	var/list/insert_slots = get_organ_slots()
	if(length(insert_slots) > 1)
		. += span_notice("Можно вставить в любую подходящую зону — имплант займёт несколько слотов.")
	else
		. += span_notice("Можно вставить в [ru_parse_zone(zone)].")

	if(organ_flags & ORGAN_FAILING)
		if(status == ORGAN_ROBOTIC)
			. += span_warning("[capitalize(src.name)] повреждён.")
			return
		. += span_warning("[capitalize(src.name)] слишком долго разлагался и приобрел болезненный цвет. Без ремонта наверное не заработает.")
		return

	if(damage > high_threshold)
		. += span_warning("[capitalize(src.name)] начинает обесцвечиваться.")

/obj/item/organ/proc/OnEatFrom(eater, feeder)
	useable = FALSE //You can't use it anymore after eating it you spaztic

/obj/item/organ/item_action_slot_check(slot,mob/user)
	return //so we don't grant the organ's action to mobs who pick up the organ.

///Adjusts an organ's damage by the amount "d", up to a maximum amount, which is by default max damage
/obj/item/organ/proc/applyOrganDamage(var/d, var/maximum = maxHealth)	//use for damaging effects
	if(!d || maximum < damage) //Micro-optimization.
		return FALSE
	damage = clamp(damage + d, 0, maximum)
	var/mess = check_damage_thresholds()
	prev_damage = damage
	if(mess && owner)
		to_chat(owner, mess)
	return TRUE

///SETS an organ's damage to the amount "d", and in doing so clears or sets the failing flag, good for when you have an effect that should fix an organ if broken
/obj/item/organ/proc/setOrganDamage(var/d)	//use mostly for admin heals
	applyOrganDamage(d - damage)

/** check_damage_thresholds
  * input: M (a mob, the owner of the organ we call the proc on)
  * output: returns a message should get displayed.
  * description: By checking our current damage against our previous damage, we can decide whether we've passed an organ threshold.
  *				 If we have, send the corresponding threshold message to the owner, if such a message exists.
  */
/obj/item/organ/proc/check_damage_thresholds()
	if(damage == prev_damage)
		return
	var/delta = damage - prev_damage
	if(delta > 0)
		if(damage >= maxHealth)
			organ_flags |= ORGAN_FAILING
			if(owner)
				owner.med_hud_set_status()
			return now_failing
		if(damage > high_threshold && prev_damage <= high_threshold)
			return high_threshold_passed
		if(damage > low_threshold && prev_damage <= low_threshold)
			return low_threshold_passed
	else
		organ_flags &= ~ORGAN_FAILING
		if(owner)
			owner.med_hud_set_status()
		if(!owner)//Processing is stopped when the organ is dead and outside of someone. This hopefully should restart it if a removed organ is repaired outside of a body.
			START_PROCESSING(SSobj, src)
		if(prev_damage > low_threshold && damage <= low_threshold)
			return low_threshold_cleared
		if(prev_damage > high_threshold && damage <= high_threshold)
			return high_threshold_cleared
		if(prev_damage == maxHealth)
			return now_fixed

//Runs some code on the organ when damage is taken/healed
/obj/item/organ/proc/onDamage(var/d, var/maximum = maxHealth)
	return

//Runs some code on the organ when damage is taken/healed
/obj/item/organ/proc/onSetDamage(var/d, var/maximum = maxHealth)
	return

//Looking for brains?
//Try code/modules/mob/living/carbon/brain/brain_item.dm

// Один таймер принадлежит одной непрерывной установке. Повторная вставка в то же тело начинает новую.
/obj/item/organ/proc/while_installed(datum/callback/work, delay, datum/species/form)
	RETURN_TYPE(/datum/organ_task)
	if(QDELETED(src) || QDELETED(owner) || !(src in owner.internal_organs) || (form && !form.is_active_on(owner)))
		return null
	return new /datum/organ_task(src, work, delay, form)

/datum/organ_task
	var/obj/item/organ/organ
	var/mob/living/carbon/body
	var/datum/species/form
	var/datum/callback/work
	var/timer_id

/datum/organ_task/New(obj/item/organ/installed, datum/callback/callback, delay, datum/species/expected_form)
	..()
	organ = installed
	body = installed.owner
	form = expected_form
	work = callback
	RegisterSignals(organ, list(COMSIG_ORGAN_REMOVED, COMSIG_PARENT_QDELETING), PROC_REF(cancel))
	RegisterSignal(body, COMSIG_PARENT_QDELETING, PROC_REF(cancel))
	if(form)
		RegisterSignal(body, COMSIG_SPECIES_LOSS, PROC_REF(cancel))
	timer_id = addtimer(CALLBACK(src, PROC_REF(invoke_work)), delay, TIMER_STOPPABLE)

/datum/organ_task/proc/cancel()
	SIGNAL_HANDLER
	qdel(src)

/datum/organ_task/proc/invoke_work()
	if(QDELETED(src) || !work)
		return
	var/datum/callback/pending = work
	// Извлечение внутри вызова может отменить эту же задачу или поставить новую.
	work = null
	if(!QDELETED(organ) && !QDELETED(body) && organ.owner == body && (organ in body.internal_organs) && (!form || form.is_active_on(body)))
		pending.InvokeAsync()
	if(!QDELETED(src))
		qdel(src)

/datum/organ_task/Destroy()
	if(timer_id)
		deltimer(timer_id)
		timer_id = null
	organ = null
	body = null
	form = null
	work = null
	return ..()

// Генерируем только свободную заготовку. При отказе Insert восстанавливает прежний орган и его адреса.
/mob/living/carbon/proc/grow_organ_in_slot(slot, obj/item/organ/organ_type, obj/item/organ/previous, special = FALSE, drop_if_replaced = FALSE, origin = ORGAN_ORIGIN_SPECIES)
	RETURN_TYPE(/obj/item/organ)
	var/datum/species/form = dna?.species
	if(QDELETED(src) || !ispath(organ_type, /obj/item/organ) || getorganslot(slot) != previous)
		return null
	// Снятие мозга с личностью выполняется отдельной операцией до выдачи пустой заготовки.
	if(previous && (slot == ORGAN_SLOT_BRAIN || previous.contains_identity()))
		return null
	if(form && (!form.is_active_on(src) || !form.can_grow_organ(src, slot, organ_type)))
		return null
	var/obj/item/organ/organ = new organ_type()
	if(QDELETED(organ) || organ.owner || organ.loc)
		return null
	if(organ.slot != slot || QDELETED(src) || dna?.species != form || (form && !form.is_active_on(src)) || getorganslot(slot) != previous || !organ.can_install_automatically(src, previous))
		organ.discard_unclaimed()
		return null
	organ.organ_origin = origin
	if(istype(organ, /obj/item/organ/brain))
		var/obj/item/organ/brain/brain = organ
		brain.Insert(src, special, no_id_transfer = TRUE)
	else
		organ.Insert(src, special, drop_if_replaced = drop_if_replaced)
	if(QDELETED(organ))
		return null
	if(!organ.owner)
		organ.organ_origin = ORGAN_ORIGIN_TRANSPLANT
		organ.discard_unclaimed(QDELETED(src) ? null : drop_location())
		return null
	if(organ.owner == src && !QDELETED(src) && dna?.species == form && (!form || form.is_active_on(src)) && getorganslot(slot) == organ)
		return organ
	return null

/mob/living/proc/regenerate_organs()
	return FALSE

/mob/living/carbon/regenerate_organs(only_one = FALSE)
	var/datum/species/species = dna?.species
	if(species)
		if(!species.is_active_on(src))
			return FALSE
		for(var/obj/item/organ/organ as anything in internal_organs.Copy())
			if(QDELETED(organ) || organ.owner != src || !(organ.organ_flags & ORGAN_FAILING))
				continue
			organ.setOrganDamage(0)
			if(!species.is_active_on(src))
				return FALSE
			if(only_one && !QDELETED(organ) && organ.owner == src && !(organ.organ_flags & ORGAN_FAILING))
				return TRUE

	// Порядок задаёт приоритет восстановления при only_one. Значения нужны только телам без вида.
	// Лечение не отращивает мозг, удалённый аппендикс и слоты, исключённые видом из регенерации.
	var/static/list/recovery_slots = list(
		ORGAN_SLOT_LIVER = null,
		ORGAN_SLOT_STOMACH = null,
		ORGAN_SLOT_LUNGS = /obj/item/organ/lungs,
		ORGAN_SLOT_HEART = /obj/item/organ/heart,
		ORGAN_SLOT_TONGUE = /obj/item/organ/tongue,
		ORGAN_SLOT_EYES = /obj/item/organ/eyes,
		ORGAN_SLOT_EARS = /obj/item/organ/ears,
		ORGAN_SLOT_TAIL = null,
	)
	for(var/slot in recovery_slots)
		var/obj/item/organ/organ = getorganslot(slot)
		if(organ && (only_one || !istype(organ, /obj/item/organ/tongue/fluffy)))
			continue
		var/obj/item/organ/organ_type = species ? species.resolve_organ_type(slot) : recovery_slots[slot]
		if(!organ_type || (species && !species.resolve_organ_socket(slot)?.socket.regenerates))
			continue
		if(species && (initial(organ_type.organ_flags) & ORGAN_VITAL))
			continue
		if(organ && organ.type == organ_type)
			continue
		organ = grow_organ_in_slot(slot, organ_type, organ)
		if(QDELETED(src) || dna?.species != species || (species && !species.is_active_on(src)))
			return FALSE
		if(only_one && !QDELETED(organ) && organ.owner == src && getorganslot(slot) == organ)
			return TRUE

	// Особые слоты восстанавливаем после обычных. Ядро, как и мозг, лечение не создаёт заново.
	for(var/slot in species?.organ_slots())
		if((slot in recovery_slots) || !species.resolve_organ_socket(slot).socket.regenerates || slot == ORGAN_SLOT_BRAIN || slot == ORGAN_SLOT_APPENDIX || getorganslot(slot))
			continue
		var/obj/item/organ/organ_type = species.resolve_organ_type(slot)
		if(!organ_type || (initial(organ_type.organ_flags) & ORGAN_VITAL))
			continue
		var/obj/item/organ/restored = species.grant_species_organ(src, slot)
		if(!species.is_active_on(src))
			return FALSE
		if(only_one && restored && getorganslot(slot) == restored)
			return TRUE
	return FALSE

/obj/item/organ/random
	name = "Illegal organ"
	desc = "Something hecked up"

/obj/item/organ/random/Initialize(mapload)
	. = ..()
	var/static/list/organ_picks = list(/obj/item/organ/tongue, /obj/item/organ/brain, /obj/item/organ/heart, /obj/item/organ/liver, /obj/item/organ/ears, /obj/item/organ/eyes, /obj/item/organ/tail, /obj/item/organ/stomach)
	var/newtype = pick(organ_picks)
	new newtype(loc)
	return INITIALIZE_HINT_QDEL

/// Только базовые киберорганы нестабильны. Проверка точного типа нужна,
/// чтобы tier2/tier3 не унаследовали риск взрыва от базового органа.
/obj/item/organ/proc/is_volatile_basic_cybernetic()
	var/static/list/volatile_types = list(
		/obj/item/organ/heart/cybernetic,
		/obj/item/organ/liver/cybernetic,
		/obj/item/organ/lungs/cybernetic,
		/obj/item/organ/stomach/cybernetic,
	)
	return (type in volatile_types)

/// Малый взрыв поражает только тайл носителя/органа, без heavy/devastation-зон.
/obj/item/organ/proc/try_basic_cybernetic_detonation(chance, atom/epicenter)
	if(!is_volatile_basic_cybernetic() || !prob(chance))
		return FALSE
	var/turf/blast_turf = get_turf(epicenter || owner || src)
	if(!blast_turf)
		return FALSE
	if(owner && !QDELETED(owner))
		owner.visible_message(span_danger("[owner]'s [name] overloads and explodes!"), \
			span_userdanger("Your [name] overloads and explodes!"))
	explosion(blast_turf, 0, 0, 1, 0, 0, 0, 0)
	return TRUE

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////// ПРОКИ ДЛЯ РЕГУЛИРОВАНИЯ ACTIONS У КИБЕРОРГАНОВ/ИМПЛАНТОВ //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

/obj/item/organ
	// Минимальный код для работы органа/импланта в секторе станции
	var/active_security_level
	/// Должен ли орган/имплант автоматически включаться с кода active_security_level (необходимо прописать прок активации code_activate)
	var/auto_sec_level_toggle = TRUE

/obj/item/organ/proc/register_activation_signals(mob/living/carbon/organ_mob)
	for(var/datum/action/action in actions)
		RegisterSignal(action, COMSIG_ACTION_TRIGGER, PROC_REF(action_trigger))
		RegisterSignal(action, COMSIG_ACTION_ISAVAILABLE, PROC_REF(action_available))
		action.UpdateButtons(TRUE)
	if(!isnull(active_security_level))
		RegisterSignal(SSsecurity_level, COMSIG_SECURITY_LEVEL_CHANGED, PROC_REF(on_activation_conditions_change))
		RegisterSignal(organ_mob, COMSIG_MOVABLE_Z_CHANGED, PROC_REF(on_activation_conditions_change))
		if(!activate_allowed(silent = TRUE))
			deactivate()

/obj/item/organ/examine(mob/user)
	. = ..()
	if(!isnull(active_security_level) || !isnull(initial(active_security_level)))
		. += span_warning("Минимальный уровень тревоги для активации в секторе станции: <b>[isnull(active_security_level) ? SECURITY_LEVEL_COLOR_TEXT(SEC_LEVEL_GREEN,"G&R@EE%N") : SECURITY_LEVEL_COLORED_UPPERTEXT(active_security_level)]</b>. Ограничение действует только на станционных и добывающих уровнях и в отеле Гильберта; в остальных секторах космоса оно не работает.")
	if(organ_modification)
		var/datum/organ_modification/modification_type = organ_modification
		. += span_info("Вариант: [initial(modification_type.label)]. [initial(modification_type.description)]")

/obj/item/organ/proc/action_trigger(datum/action/source, obj/item/organ/target, mob/user)
	SIGNAL_HANDLER
	if(!activate_allowed(source, user))
		return COMPONENT_ACTION_BLOCK_TRIGGER

/obj/item/organ/proc/action_available(datum/action/source, obj/item/organ/target, mob/user, silent = TRUE)
	SIGNAL_HANDLER
	if(!activate_allowed(source, user, silent))
		return COMPONENT_ACTION_NOT_AVAILABLE

// action и user, могут быть null
/obj/item/organ/proc/activate_allowed(datum/action/action, mob/user, silent = FALSE)
	. = FALSE
	if(!isnull(active_security_level) && GLOB.security_level < active_security_level)
		var/turf/owner_turf = get_turf(owner)
		if(owner_turf && !(is_station_level(owner_turf.z) || is_mining_level(owner_turf.z) || is_hilbert_hotel_zlevel(owner_turf.z)))
			return TRUE
		if(!silent)
			to_chat(user, span_warning("<b>ОШИБКА:</b> Уровень тревоги для активации: <b>[SECURITY_LEVEL_COLORED_UPPERTEXT(active_security_level)]</b>"))
		return

	return TRUE

// Alert changes and owner z-transitions both affect corporate implant availability.
/obj/item/organ/proc/on_activation_conditions_change(datum/source)
	SIGNAL_HANDLER
	if(QDELETED(owner))
		return
	for(var/datum/action/action in actions)
		action.UpdateButtons(TRUE)
	if(!activate_allowed(silent = TRUE))
		INVOKE_ASYNC(src, PROC_REF(deactivate))
	else if(auto_sec_level_toggle)
		INVOKE_ASYNC(src, PROC_REF(code_activate))

/obj/item/organ/proc/code_activate()
	return

/obj/item/organ/proc/deactivate(removing = FALSE)
	return

/obj/item/organ/emag_act()
	. = ..()
	if(active_security_level)
		active_security_level = null
		UnregisterSignal(SSsecurity_level, COMSIG_SECURITY_LEVEL_CHANGED)
		UnregisterSignal(owner, COMSIG_MOVABLE_Z_CHANGED)
		log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)] and clear sec level restrictions")
		playsound(get_turf(src), 'sound/effects/light_flicker.ogg', 100, 1)

/obj/item/organ/proc/on_medical_scan(mob/living/carbon/body, datum/medical_scan/scan)
	SIGNAL_HANDLER
	if(owner != body)
		return
	if(scan.mode == MEDICAL_SCAN_BRIEF && slot == ORGAN_SLOT_BRAIN)
		scan.offer(src, PROC_REF(read_brief_scan))
	else if(scan.mode & MEDICAL_SCAN_HEALTH)
		scan.offer(src, PROC_REF(read_medical_scan))

/obj/item/organ/proc/read_brief_scan(mob/living/carbon/body, datum/medical_scan/scan)
	SHOULD_NOT_SLEEP(TRUE)
	if(owner == body && body.getorganslot(slot) == src && !body.get_consciousness_component())
		scan.data["brainDamage"] = damage

/obj/item/organ/proc/read_medical_scan(mob/living/carbon/body, datum/medical_scan/scan)
	SHOULD_NOT_SLEEP(TRUE)
	if(owner != body)
		return
	var/status_text = scan_damage(scan)
	var/notes = scan_notes(scan)
	if(scan.advanced && (organ_flags & ORGAN_SYNTHETIC_EMP))
		notes += " " + span_alert("ЭМИ-повреждение. Состояние системы ухудшается.")
	var/title = capitalize(ru_name || name)
	if(organ_modification)
		var/datum/organ_modification/modification_type = organ_modification
		title += " ([initial(modification_type.label)])"
	var/diagnosis = trim("[status_text] [notes]")
	if(!length(diagnosis))
		diagnosis = span_info("Признаков отказа нет.")
	var/critical = !!(organ_flags & ORGAN_FAILING) || (maxHealth > 0 && damage >= maxHealth)
	if(critical)
		diagnosis = scan_failure(diagnosis)
	scan.add_organ(src, title, src, maxHealth > 0 ? round(damage / maxHealth * 100, 1) : null, diagnosis, critical, location = body.anatomy_location(slot, src))

/obj/item/organ/proc/scan_failure(diagnosis)
	return (organ_flags & (ORGAN_SYNTHETIC | ORGAN_NO_SPOIL)) ? "Критический отказ органа. Требуется замена." : "Орган критически разложился и требует замены."

/obj/item/organ/proc/scan_notes(datum/medical_scan/scan)
	return

// Дополнительный орган владеет только своим источником свойства, независимо от квирков.
/obj/item/organ/adaptive_gland
	name = "adaptive gland"
	desc = "Дополнительный орган сенсорной адаптации. При отказе перестаёт работать."
	icon_state = "appendix"
	healing_factor = STANDARD_ORGAN_HEALING
	decay_factor = STANDARD_ORGAN_DECAY
	var/granted_trait

/obj/item/organ/adaptive_gland/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(.)
		update_adaptation()

/obj/item/organ/adaptive_gland/Remove(special = FALSE)
	if(owner && granted_trait)
		REMOVE_TRAIT(owner, granted_trait, REF(src))
		owner.update_sight()
	return ..()

/obj/item/organ/adaptive_gland/applyOrganDamage(d, maximum = maxHealth)
	. = ..()
	if(.)
		update_adaptation()

/obj/item/organ/adaptive_gland/proc/update_adaptation()
	if(QDELETED(owner) || !granted_trait)
		return
	if(organ_flags & ORGAN_FAILING)
		REMOVE_TRAIT(owner, granted_trait, REF(src))
	else
		ADD_TRAIT(owner, granted_trait, REF(src))
	owner.update_sight()

/obj/item/organ/adaptive_gland/emp_act(severity)
	. = ..()
	if((. & EMP_PROTECT_SELF) || !(organ_flags & ORGAN_SYNTHETIC))
		return
	applyOrganDamage(maxHealth / max(1, severity))

/obj/item/organ/adaptive_gland/night_vision
	name = "twilight gland"
	desc = "Светочувствительная железа усиливает зрение в темноте. Для работы нужны глаза; отказ железы отключает усиление."
	icon_state = "eyeballs"
	zone = BODY_ZONE_PRECISE_EYES
	slot = ORGAN_SLOT_ADAPTATION_GLAND
	ru_name = "сумеречная железа"
	associated_slot = ORGAN_SLOT_EYES
	granted_trait = TRAIT_NIGHT_VISION

/datum/body_modification/organ_adaptive_gland_night_vision
	item_type = /obj/item/organ/adaptive_gland/night_vision
	group = list(
		"label" = "Сумеречное зрение",
		"options" = list(list(
			"id" = "none",
			"label" = "Не устанавливать",
			"cost" = 0,
		)),
		"base" = /obj/item/organ/adaptive_gland/night_vision,
	)
	option = list("id" = "organic", "label" = "Сумеречная железа", "cost" = 2, "path" = /obj/item/organ/adaptive_gland/night_vision, "biological" = TRUE)

/obj/item/organ/adaptive_gland/night_vision/synthetic
	name = "twilight coprocessor"
	desc = "Оптический сопроцессор усиливает зрение в темноте. Совместим с биологическими и синтетическими глазами, уязвим к ЭМИ."
	icon_state = "cybernetic_eyeballs"
	status = ORGAN_ROBOTIC
	organ_flags = ORGAN_SYNTHETIC
	ru_name = "сумеречный сопроцессор"

/datum/body_modification/organ_adaptive_gland_night_vision_synthetic
	item_type = /obj/item/organ/adaptive_gland/night_vision/synthetic
	option = list("id" = "synthetic", "label" = "Сумеречный сопроцессор", "cost" = 2, "path" = /obj/item/organ/adaptive_gland/night_vision/synthetic)

/obj/item/organ/adaptive_gland/balance
	name = "vestibular gland"
	desc = "Дополнительный вестибулярный орган помогает удерживать равновесие на мокром полу. Не защищает от масла, банановой кожуры и других причин скольжения."
	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_BALANCE_GLAND
	ru_name = "вестибулярная железа"
	associated_slot = ORGAN_SLOT_EARS
	granted_trait = TRAIT_NOSLIPWATER

/datum/body_modification/organ_adaptive_gland_balance
	item_type = /obj/item/organ/adaptive_gland/balance
	group = list(
		"label" = "Равновесие",
		"options" = list(list(
			"id" = "none",
			"label" = "Не устанавливать",
			"cost" = 0,
		)),
		"base" = /obj/item/organ/adaptive_gland/balance,
	)
	option = list("id" = "organic", "label" = "Вестибулярная железа", "cost" = 2, "path" = /obj/item/organ/adaptive_gland/balance, "biological" = TRUE)

/obj/item/organ/adaptive_gland/balance/synthetic
	name = "vestibular gyroscope"
	desc = "Гироскоп стабилизирует тело на мокром полу. Совместим с биологическим и синтетическим телом, уязвим к ЭМИ. От других причин скольжения не защищает."
	icon_state = "brain_implant"
	status = ORGAN_ROBOTIC
	organ_flags = ORGAN_SYNTHETIC
	ru_name = "вестибулярный гироскоп"

/datum/body_modification/organ_adaptive_gland_balance_synthetic
	item_type = /obj/item/organ/adaptive_gland/balance/synthetic
	option = list("id" = "synthetic", "label" = "Вестибулярный гироскоп", "cost" = 2, "path" = /obj/item/organ/adaptive_gland/balance/synthetic)

/obj/item/organ/proc/scan_damage(datum/medical_scan/scan)
	if(organ_flags & ORGAN_FAILING)
		return span_alert("Отказ [organ_flags & ORGAN_SYNTHETIC ? "системы" : "органа"]. Требуется восстановление или замена.")
	if(damage > high_threshold)
		return span_alert("Высокий риск отказа [organ_flags & ORGAN_SYNTHETIC ? "системы" : "органа"].")
	if(damage > low_threshold && scan.advanced)
		return span_alert("Повреждения требуют [organ_flags & ORGAN_SYNTHETIC ? "ремонта" : "лечения"]. Отказ не обнаружен.")
	if(damage && scan.advanced)
		return span_info("Признаков отказа нет.")
