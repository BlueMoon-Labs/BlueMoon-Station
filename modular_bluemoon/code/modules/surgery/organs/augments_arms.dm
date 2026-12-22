/obj/item/organ/cyberimp/arm/mantis_blade
	name = "Mantis blade implant"
	desc = "Имплантат с интегрированным лезвием, предназначенный для установки в руку человека. Стильный и смертоносный; Хотя если вас поймают с этим без надлежащего разрешения, это наверняка привлечет нежелательное внимание."
	contents = newlist(/obj/item/melee/implantarmblade)
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "mantis_dual"
	occupies_both_arms = TRUE

/obj/item/organ/cyberimp/arm/mantis_blade/sec_level
	name = "Corporate Mantis blade implant"
	icon_state = "mantis_corpo_dual"
	contents = newlist(/obj/item/melee/implantarmblade/corpo)
	active_security_level = MANTIS_IMPLANT_SEC_LEVEL

/obj/item/organ/cyberimp/arm/mantis_blade/syndie
	name = "Gorlex Mantis blade implant"
	icon_state = "mantis_syndie_dual"
	contents = newlist(/obj/item/melee/implantarmblade/syndie)

///////////////
//Monostring//
///////////////

/obj/item/organ/cyberimp/arm/monostring
	name = "Monowire implant"
	desc = "Тонкая мономолекулярная нить, спрятанная в предплечье, предназначена для использования в качестве гарроты из колючей проволоки. При установке занимает оба кронштейна."
	contents = newlist(/obj/item/melee/implantmonostring)
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "implant_mono_wire_sec"
	occupies_both_arms = TRUE

/obj/item/organ/cyberimp/arm/monostring/sec_level
	name = "Corporate Monowire implant"
	contents = newlist(/obj/item/melee/implantmonostring/corpo)
	active_security_level = MANTIS_IMPLANT_SEC_LEVEL

/obj/item/organ/cyberimp/arm/monostring/syndie
	name = "Militech Monowire implant"
	icon_state = "implant_mono_wire"
	contents = newlist(/obj/item/melee/implantmonostring/syndie)

///////////////
//Gorilla Arms//
///////////////

/obj/item/organ/cyberimp/arm/gorilla
	name = "Gorilla arms implant"
	desc = "Усиленные миомерные приводы интегрированы в обе руки. Пассивно увеличивает урон от удара, позволяет открыть шлюзы нажатием клавиши Alt и стабилизирует ваши руки, чтобы полностью компенсировать отдачу оружия. При установке занимает оба кронштейна."
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "implant_gorilla_arms_sec"
	occupies_both_arms = TRUE
	actions_types = list() // пассивный имплант, выдвигать нечего
	// Постоянный оверлей на теле: спрайты лежат в inhand-файлах (левая/правая рука - свой файл).
	aug_overlay = "gorilla_arms"
	/// Бонус к урону кулаков.
	var/punch_bonus = 5
	/// Бонус к ранам от кулаков.
	var/punch_wound_bonus = 5
	/// Время вскрытия запитанного шлюза (челюсти жизни — 5 секунд).
	var/door_force_time = 4 SECONDS
	/// Боевой бонус сейчас применён к виду владельца (для корпоративной версии, зависящей от кода тревоги).
	var/punch_bonus_applied = FALSE

/// Оверлей рисуется не из bodypart_overlay_augmentations.dmi, а из inhand-файлов:
/// левой руке - melee_lefthand.dmi, правой - melee_righthand.dmi, стейт gorilla_arms.
/obj/item/organ/cyberimp/arm/gorilla/get_overlay(image_layer, obj/item/bodypart/limb)
	. = list()
	var/icon_file = (limb?.body_zone == BODY_ZONE_L_ARM) ? 'icons/mob/inhands/weapons/melee_lefthand.dmi' : 'icons/mob/inhands/weapons/melee_righthand.dmi'
	. += image(icon = icon_file, icon_state = "gorilla_arms", layer = image_layer)

/// Пассивному импланту нечего выдвигать, поэтому проверка ручного импланта на содержимое пропускается;
/// остаются только общие органные проверки (код тревоги у корпоративной версии) и исправность.
/obj/item/organ/cyberimp/arm/gorilla/activate_allowed(datum/action/action, mob/user, silent = FALSE)
	if(crit_fail || (organ_flags & ORGAN_FAILING))
		return FALSE
	return call(src, /obj/item/organ/proc/activate_allowed)(action, user, silent)

/obj/item/organ/cyberimp/arm/gorilla/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(!.)
		return
	RegisterSignal(M, COMSIG_MOB_ALTCLICKON, PROC_REF(on_door_altclick))
	ADD_TRAIT(M, TRAIT_NO_RECOIL, ORGAN_TRAIT)
	if(activate_allowed(silent = TRUE))
		apply_punch_bonus()

/obj/item/organ/cyberimp/arm/gorilla/Remove(special = FALSE)
	if(owner)
		UnregisterSignal(owner, COMSIG_MOB_ALTCLICKON)
		REMOVE_TRAIT(owner, TRAIT_NO_RECOIL, ORGAN_TRAIT)
	remove_punch_bonus()
	return ..()

/// Кулачный урон и вскрытие дверей зависят от activate_allowed():
/// у корпоративной версии ниже синего кода бонусы отключаются (подавление отдачи остаётся).
/obj/item/organ/cyberimp/arm/gorilla/proc/apply_punch_bonus()
	if(punch_bonus_applied || !ishuman(owner))
		return
	var/mob/living/carbon/human/H = owner
	H.dna.species.punchdamagehigh += punch_bonus
	H.dna.species.punchdamagelow += punch_bonus
	H.dna.species.punchwoundbonus += punch_wound_bonus
	punch_bonus_applied = TRUE

/obj/item/organ/cyberimp/arm/gorilla/proc/remove_punch_bonus()
	if(!punch_bonus_applied || !ishuman(owner))
		punch_bonus_applied = FALSE
		return
	var/mob/living/carbon/human/H = owner
	H.dna.species.punchdamagehigh -= punch_bonus
	H.dna.species.punchdamagelow -= punch_bonus
	H.dna.species.punchwoundbonus -= punch_wound_bonus
	punch_bonus_applied = FALSE

/// Корпоративная версия: автоматически включает/выключает кулачный бонус при смене кода тревоги.
/obj/item/organ/cyberimp/arm/gorilla/code_activate()
	apply_punch_bonus()

/obj/item/organ/cyberimp/arm/gorilla/deactivate(removing = FALSE)
	. = ..()
	remove_punch_bonus()

/obj/item/organ/cyberimp/arm/gorilla/emag_act()
	. = ..()
	if(.)
		INVOKE_ASYNC(src, PROC_REF(apply_punch_bonus))

/// Альт-клик по шлюзу — вскрытие голыми руками, как челюстями жизни.
/obj/item/organ/cyberimp/arm/gorilla/proc/on_door_altclick(datum/source, atom/target)
	SIGNAL_HANDLER
	if(!owner || source != owner || !istype(target, /obj/machinery/door/airlock))
		return
	if(!activate_allowed(silent = TRUE)) // корпоративная версия ниже синего кода не вскрывает двери
		return
	var/mob/living/carbon/human/H = owner
	if(!istype(H) || !H.Adjacent(target) || !CHECK_MOBILITY(H, MOBILITY_USE))
		return
	var/obj/machinery/door/airlock/A = target
	if(A.operating || !A.density || A.prying_so_hard)
		return
	if(A.welded)
		to_chat(H, span_warning("It's welded, it won't budge!"))
		return COMSIG_MOB_CANCEL_CLICKON
	if(A.locked)
		to_chat(H, span_warning("The bolts are down, it won't budge!"))
		return COMSIG_MOB_CANCEL_CLICKON
	if(A.hasPower() && A.isElectrified())
		A.shock(H, 100) // голые руки на электрическом шлюзе — плохая идея
		return COMSIG_MOB_CANCEL_CLICKON
	INVOKE_ASYNC(src, PROC_REF(pry_door), A, H)
	return COMSIG_MOB_CANCEL_CLICKON

/obj/item/organ/cyberimp/arm/gorilla/proc/pry_door(obj/machinery/door/airlock/A, mob/living/carbon/human/H)
	A.prying_so_hard = TRUE
	H.visible_message(span_danger("[H] digs [H.p_their()] fingers into [A] and starts forcing it open!"), \
		span_notice("You dig your fingers into [A] and start forcing it open..."))
	if(A.hasPower())
		playsound(A, 'sound/machines/airlock_alien_prying.ogg', 100, 1)
		if(do_after(H, door_force_time, target = A))
			A.open(2)
	else
		A.open(2) // без питания моторы не сопротивляются
	A.prying_so_hard = FALSE

/obj/item/organ/cyberimp/arm/gorilla/sec_level
	name = "Corporate Gorilla arms implant"
	active_security_level = SEC_LEVEL_BLUE

/obj/item/organ/cyberimp/arm/gorilla/syndie
	name = "Donck Pocket Gorilla arms implant"
	icon_state = "implant_gorilla_arms"
	punch_bonus = 12
	punch_wound_bonus = 12
	door_force_time = 3 SECONDS
	/// Множитель ускорения от комбо ударов (меньше = быстрее). Множится на action_cooldown_mod.
	var/combo_speed_mult = 1
	/// Минимальный множитель скорости (максимальное ускорение).
	var/min_combo_speed_mult = 0.4
	/// Коэффициент ускорения за каждый успешный удар (меньше = быстрее).
	var/combo_decay = 0.95
	/// Время последнего удара
	var/last_punch_time = 0
	/// Таймер сброса комбо
	var/combo_reset_timer

/obj/item/organ/cyberimp/arm/gorilla/syndie/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(!.)
		return
	reset_combo()
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		H.action_cooldown_mod *= combo_speed_mult
	RegisterSignal(M, COMSIG_HUMAN_MELEE_UNARMED_ATTACK, PROC_REF(on_punch))
	RegisterSignal(M, COMSIG_PARENT_QDELETING, PROC_REF(on_owner_deleted))

/obj/item/organ/cyberimp/arm/gorilla/syndie/Remove(special = FALSE)
	if(owner)
		UnregisterSignal(owner, list(COMSIG_HUMAN_MELEE_UNARMED_ATTACK, COMSIG_PARENT_QDELETING))
	// Модификатор скорости восстанавливает reset_combo(), чтобы не делить его дважды.
	reset_combo()
	return ..()

/obj/item/organ/cyberimp/arm/gorilla/syndie/proc/on_owner_deleted(datum/source)
	SIGNAL_HANDLER
	reset_combo()

/obj/item/organ/cyberimp/arm/gorilla/syndie/proc/reset_combo()
	if(combo_reset_timer)
		deltimer(combo_reset_timer)
		combo_reset_timer = null
	if(owner && ishuman(owner) && combo_speed_mult != 1)
		var/mob/living/carbon/human/H = owner
		H.action_cooldown_mod /= combo_speed_mult
	combo_speed_mult = 1
	last_punch_time = 0

/obj/item/organ/cyberimp/arm/gorilla/syndie/proc/start_combo_timer()
	if(combo_reset_timer)
		deltimer(combo_reset_timer)
	combo_reset_timer = addtimer(CALLBACK(src, PROC_REF(on_combo_timeout)), 2 SECONDS, TIMER_STOPPABLE)

/obj/item/organ/cyberimp/arm/gorilla/syndie/proc/on_combo_timeout()
	combo_reset_timer = null
	reset_combo()

/obj/item/organ/cyberimp/arm/gorilla/syndie/proc/on_punch(mob/living/carbon/human/source, atom/target)
	SIGNAL_HANDLER
	if(QDELETED(source) || QDELETED(target) || source != owner)
		return
	if(!ishuman(source))
		return
	last_punch_time = world.time
	start_combo_timer()
	if(combo_speed_mult <= min_combo_speed_mult)
		return
	var/old_mult = combo_speed_mult
	combo_speed_mult = max(min_combo_speed_mult, combo_speed_mult * combo_decay)
	source.action_cooldown_mod = source.action_cooldown_mod / old_mult * combo_speed_mult

///////////////
//Hand Cannon//
///////////////

/obj/item/organ/cyberimp/arm/handgun
	name = "Integrated hand cannon implant"
	desc = "Компактный взрывной гранатомет, встроенный в руку. Ствол выдвигается из цевья и убирается, когда он не используется."
	contents = newlist(/obj/item/gun/energy/implanthandgun)
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "implant_projectile_launcher_sec"
	occupies_both_arms = FALSE

/obj/item/organ/cyberimp/arm/handgun/l
	zone = BODY_ZONE_L_ARM

/obj/item/organ/cyberimp/arm/handgun/sec_level
	name = "Corporate Integrated hand cannon implant"
	contents = newlist(/obj/item/gun/energy/implanthandgun/corpo)
	active_security_level = MANTIS_IMPLANT_SEC_LEVEL

/obj/item/organ/cyberimp/arm/handgun/sec_level/l
	zone = BODY_ZONE_L_ARM

/obj/item/organ/cyberimp/arm/handgun/syndie
	name = "Militech Integrated hand cannon implant"
	icon_state = "implant_projectile_launcher"
	contents = newlist(/obj/item/gun/energy/implanthandgun/syndie)

/obj/item/organ/cyberimp/arm/handgun/syndie/l
	zone = BODY_ZONE_L_ARM

/// ЭМИ заставляет ручную пушку выстрелить в пол под носителем.
/obj/item/organ/cyberimp/arm/handgun/emp_implant_malfunction(severity)
	. = ..()
	if(!owner)
		return
	var/obj/item/gun/energy/implanthandgun/gun = locate() in contents
	if(!gun || !gun.ready_to_fire || !gun.can_shoot())
		return
	INVOKE_ASYNC(src, PROC_REF(emp_fire_at_feet), gun)

/obj/item/organ/cyberimp/arm/handgun/proc/emp_fire_at_feet(obj/item/gun/energy/implanthandgun/gun)
	var/mob/living/carbon/user = owner
	if(QDELETED(src) || QDELETED(gun) || QDELETED(user))
		return
	var/turf/target = get_turf(user)
	if(!target)
		return
	gun.ready_to_fire = FALSE
	var/fired = gun.process_fire(target, user, TRUE)
	if(QDELETED(src) || QDELETED(gun))
		return
	if(fired)
		gun.start_reload(user)
	else
		gun.ready_to_fire = TRUE

/obj/item/organ/cyberimp/arm/ballistic_processor
	name = "Ballistic processor implant"
	desc = "Баллистический процессор с нейронной связью, позволяющий пулям рикошетить от поверхностей и направляться к ближайшим целям."
	icon_state = "ballistic_coprocessor"
	actions_types = list()
	zone = BODY_ZONE_R_ARM
	/// Шанс рикошета
	var/ricochet_chance = 50
	/// Максимальное количество рикошетов
	var/max_ricochets = 2
	/// Угол самонаведения в градусах
	var/homing_angle = 180 //короче я проебался. Изначальный угол рикошета был 330 градусов, триторская повязка. поставлю для начала 180 для импланта - посмотрим что будет
	/// Дальность поиска цели
	var/homing_range = 12

/obj/item/organ/cyberimp/arm/ballistic_processor/l
	zone = BODY_ZONE_L_ARM

/obj/item/organ/cyberimp/arm/ballistic_processor/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(!.)
		return
	ADD_TRAIT(M, TRAIT_BALLISTIC_PROCESSOR, ORGAN_TRAIT)
	RegisterSignal(M, COMSIG_MOD_PROJECTILE_FIRE, PROC_REF(configure_projectile))

/obj/item/organ/cyberimp/arm/ballistic_processor/Remove(special = FALSE)
	if(owner)
		REMOVE_TRAIT(owner, TRAIT_BALLISTIC_PROCESSOR, ORGAN_TRAIT)
		UnregisterSignal(owner, COMSIG_MOD_PROJECTILE_FIRE)
	return ..()

/// Настройки применяются только к снарядам владельца импланта.
/obj/item/organ/cyberimp/arm/ballistic_processor/proc/configure_projectile(mob/source, obj/item/projectile/projectile)
	SIGNAL_HANDLER
	projectile.ballistic_processor = TRUE
	projectile.ballistic_processor_ricochet_chance = ricochet_chance
	projectile.ballistic_processor_max_ricochets = max_ricochets
	projectile.ballistic_processor_homing_angle = homing_angle
	projectile.ballistic_processor_homing_range = homing_range

/obj/item/organ/cyberimp/brain/berserker
	name = "Berserker implant"
	desc = "Боевой имплант, который наполняет систему пользователя стимуляторами, значительно улучшая рукопашный бой за счет временного отключения использования оружия дальнего боя. Занимает тот же слот, что и Сандевистан, заменяя его."
	slot = ORGAN_SLOT_BRAIN_SANDEVISTAN
	icon_state = "moore_berserker"
	actions_types = list(/datum/action/item_action/organ_action/use)
	/// Время действия берсерка
	var/berserk_time = 25 SECONDS
	/// КД берсерка
	var/cooldown_time = 60 SECONDS
	/// Резист урона
	var/armor_mult = 0.4 // 60% сопротивление
	/// Модификатор скорости удара
	var/attack_speed_mult = 0.5 // 50% ускорение
	var/active = FALSE
	var/cooldown_end = 0
	/// Исходный action_cooldown_mod, если при активации его пришлось поднять до attack_speed_mult.
	var/clamped_action_cooldown_mod
	/// Защита от ЭМИ, выданная после перегрузки, пока имплант не перезарядится.
	var/emp_shielded = FALSE
	var/emp_shield_timer

/obj/item/organ/cyberimp/brain/berserker/sec_level
	name = "Corporate Berserker implant"
	active_security_level = SEC_LEVEL_AMBER
	armor_mult = 0.4
	attack_speed_mult = 0.5
	cooldown_time = 60 SECONDS
	berserk_time = 25 SECONDS

/obj/item/organ/cyberimp/brain/berserker/syndie
	name = "Militech Berserker implant"
	armor_mult = 0.2 // 80% сопротивление
	attack_speed_mult = 0.5 // будет удваивать скорость в логике
	berserk_time = 35 SECONDS
	cooldown_time = 45 SECONDS
	icon_state = "militech_berserker"

/obj/item/organ/cyberimp/brain/berserker/ui_action_click()
	if(active)
		to_chat(owner, "<span class='warning'>Berserker mode is already active!</span>")
		return
	if(world.time < cooldown_end)
		var/seconds_left = max(1, round((cooldown_end - world.time) / 10))
		to_chat(owner, "<span class='warning'>[src] is still recharging! [seconds_left] seconds left.</span>")
		return
	activate_berserk()

/obj/item/organ/cyberimp/brain/berserker/proc/activate_berserk()
	if(!owner || active)
		return
	active = TRUE
	cooldown_end = world.time + cooldown_time
	var/mob/living/carbon/human/H = owner
	if(ishuman(H))
		H.physiology.armor.melee += (1 - armor_mult) * 100
		H.physiology.armor.bullet += (1 - armor_mult) * 100
		H.physiology.armor.laser += (1 - armor_mult) * 100
		// Красное свечение по контуру на время действия берсерка.
		H.add_filter("berserker", 2, list("type" = "outline", "color" = "#FF2222", "alpha" = 90, "size" = 1))
		// Запрещаем стрельбу из дальнобойного оружия
		ADD_TRAIT(H, TRAIT_NOGUNS, "berserker")
		// Ускорение удара
		if(istype(src, /obj/item/organ/cyberimp/brain/berserker/syndie))
			H.action_cooldown_mod *= 0.5 // удваивает скорость ударов
		else
			if(H.action_cooldown_mod > attack_speed_mult)
				H.action_cooldown_mod *= attack_speed_mult
			else
				// Запоминаем исходное значение, чтобы вернуть его, а не 1.0 после деления.
				clamped_action_cooldown_mod = H.action_cooldown_mod
				H.action_cooldown_mod = attack_speed_mult
		to_chat(H, "<span class='notice'>You enter berserker mode! You feel unstoppable!</span>")
		addtimer(CALLBACK(src, PROC_REF(deactivate_berserk)), berserk_time)

/// ЭМИ по берсерку: четверть мозга, полный сброс заряда и защита до конца перезарядки.
/obj/item/organ/cyberimp/brain/berserker/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(!owner)
		return
	if(active)
		deactivate_berserk()
	if(!iscarbon(owner))
		return
	var/mob/living/carbon/C = owner
	var/obj/item/organ/brain/brain = C.getorganslot(ORGAN_SLOT_BRAIN)
	// Четверть здоровья мозга (BRAIN_DAMAGE_DEATH = 200), а не четверть текущего урона.
	var/brain_damage = brain ? brain.maxHealth * 0.25 : BRAIN_DAMAGE_DEATH * 0.25
	C.adjustOrganLoss(ORGAN_SLOT_BRAIN, brain_damage)
	// Заряд сгорает полностью: следующий берсерк доступен только после полной перезарядки.
	cooldown_end = world.time + cooldown_time
	C.visible_message(span_danger("[C] convulses as their berserker implant is overloaded!"), span_userdanger("Your berserker implant is fried by the EMP! You lose all charge and your mind reels from the feedback."))
	emp_add_shield()

/// Пока имплант не перезарядится, ЭМИ ему больше не страшен.
/obj/item/organ/cyberimp/brain/berserker/proc/emp_add_shield()
	if(emp_shield_timer)
		deltimer(emp_shield_timer)
	emp_shielded = TRUE
	AddElement(/datum/element/empprotection, EMP_PROTECT_SELF)
	emp_shield_timer = addtimer(CALLBACK(src, PROC_REF(emp_clear_shield)), cooldown_time, TIMER_STOPPABLE)

/obj/item/organ/cyberimp/brain/berserker/proc/emp_clear_shield()
	emp_shield_timer = null
	if(!emp_shielded)
		return
	emp_shielded = FALSE
	RemoveElement(/datum/element/empprotection, EMP_PROTECT_SELF)
	if(owner)
		to_chat(owner, span_notice("[src] finishes recharging and its EMP shielding disengages."))

/obj/item/organ/cyberimp/brain/berserker/proc/deactivate_berserk()
	if(!active || !owner)
		active = FALSE
		clamped_action_cooldown_mod = null
		return
	active = FALSE
	var/mob/living/carbon/human/H = owner
	if(ishuman(H))
		H.remove_filter("berserker")
		REMOVE_TRAIT(H, TRAIT_NOGUNS, "berserker")
		H.physiology.armor.melee -= (1 - armor_mult) * 100
		H.physiology.armor.bullet -= (1 - armor_mult) * 100
		H.physiology.armor.laser -= (1 - armor_mult) * 100
		// Восстанавливаем скорость удара
		if(istype(src, /obj/item/organ/cyberimp/brain/berserker/syndie))
			H.action_cooldown_mod *= 2
		else if(!isnull(clamped_action_cooldown_mod))
			H.action_cooldown_mod = clamped_action_cooldown_mod
			clamped_action_cooldown_mod = null
		else
			H.action_cooldown_mod /= attack_speed_mult
		to_chat(H, "<span class='warning'>Berserker mode subsides...</span>")

/obj/item/organ/cyberimp/brain/berserker/deactivate(removing)
	. = ..()
	if(active)
		deactivate_berserk()

/obj/item/organ/cyberimp/brain/berserker/Remove(special = FALSE)
	if(active)
		deactivate_berserk()
	if(emp_shield_timer)
		deltimer(emp_shield_timer)
		emp_shield_timer = null
	if(emp_shielded)
		emp_shielded = FALSE
		RemoveElement(/datum/element/empprotection, EMP_PROTECT_SELF)
	return ..()

/obj/item/melee/implantarmblade
	name = "Mantis blade"
	desc = "Лезвие, предназначенное для того, чтобы его можно было спрятать под кожей. Мозг напрямую связан с этим плохим парнем, что позволяет ему начать действовать."
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/melee_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/melee_righthand.dmi'
	icon_state = "mantis"
	force = 25
	armour_penetration = MELEE_AP_COMBAT
	flags_1 = CONDUCT_1
	w_class = WEIGHT_CLASS_BULKY
	sharpness = SHARP_POINTY
	// Клинки всех вариантов тратят вдвое меньше стамины на атаку.
	total_mass = TOTAL_MASS_HAND_REPLACEMENT * 0.5
	attack_verb = list("slashed", "cut")
	item_flags = NEEDS_PERMIT //Beepers gets angry if you get caught with this.
	hitsound = 'sound/weapons/bladeslice.ogg'
	tool_behaviour = TOOL_CROWBAR
	can_force_powered = TRUE
	usesound = 'sound/items/jaws_pry.ogg'
	block_chance = 25

/obj/item/melee/implantarmblade/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/ambidextria_attack, /obj/item/melee/implantarmblade)

/obj/item/melee/implantarmblade/corpo
	name = "Corporate Mantis blade"
	icon_state = "mantis_corpo"

/obj/item/melee/implantarmblade/syndie
	name = "Gorlex mantis blade"
	icon_state = "mantis_syndie"
	force = 30
	armour_penetration = MELEE_AP_ANTAGONIST
	block_chance = 10 //больше атаки - меньше защиты

/obj/item/melee/implantmonostring
	name = "Monowire"
	desc = "Почти невидимая мономолекулярная нить, идеально подходящая для разрезания плоти с хирургической точностью. Можно наброситься на удаленные цели или обернуть вокруг шеи ничего не подозревающей жертвы."
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/melee_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/melee_righthand.dmi'
	icon_state = "implant_mono_wire_sec"
	item_state = "mono_wire"
	force = 15
	attack_speed = CLICK_CD_MELEE * 1.2
	armour_penetration = MELEE_AP_COMBAT
	flags_1 = CONDUCT_1
	w_class = WEIGHT_CLASS_BULKY
	sharpness = SHARP_POINTY
	total_mass = TOTAL_MASS_HAND_REPLACEMENT
	reach = 2 // +1 тайл, как у копья
	attack_verb = list("sliced", "severed")
	/// Между ударами струны проходит 1 секунда.
	attack_speed = 0.5 SECONDS
	item_flags = NEEDS_PERMIT
	hitsound = 'sound/weapons/bladeslice.ogg'
	/// Жертва, которую сейчас душат этой струной.
	var/mob/living/carbon/strangling
	/// Удушающий, который держит захват.
	var/mob/living/carbon/strangler
	/// Окси-урон за тик удушения, пока цель удерживается захватом.
	var/garrote_oxy_damage = 12

/obj/item/melee/implantmonostring/attack(mob/living/M, mob/living/user, attackchain_flags = NONE, damage_multiplier = 1)
	// Удушение — только на интенте захвата и только в упор; на дистанции (reach) струна просто режет.
	if(iscarbon(M) && istype(user) && M != user && user.a_intent == INTENT_GRAB && !user.pulling && user.Adjacent(M) && (M.lying || M.dir == user.dir))
		// Щит/парирование не даёт накинуть струну на шею: гаррота — это тоже захват.
		if(try_block(M, user))
			return TRUE
		var/mob/living/carbon/C = M
		var/victimdir = C.dir
		C.grabbedby(user, 1)
		if(user.pulling != C) // захват не удался (сверхтяж, иммунитет и т.п.) — бьём как обычно
			return ..()
		C.dir = victimdir
		user.setGrabState(GRAB_KILL)
		C.AdjustSilence(6 SECONDS)
		C.drop_all_held_items()
		C.visible_message("<span class='danger'>[user] wraps [user.p_their()] [src] around [C]'s neck and pulls it tight!</span>", \
			"<span class='userdanger'>[user] wraps [user.p_their()] [src] around your neck and pulls it tight! You are unable to speak!</span>", \
			"You hear struggling and wire strain against flesh!")
		playsound(src.loc, 'sound/weapons/cablecuff.ogg', 15, 1, -1)
		log_combat(user, C, "started choking", addition="monostring garrote")
		start_garrote(C, user)
		return TRUE
	return ..()

/// Проверяет, блокирует ли цель удар струны. real_attack = FALSE только спрашивает шанс
/// и не тратит заряды щита — нужно для разряда агентской струны.
/obj/item/melee/implantmonostring/proc/try_block(mob/living/victim, mob/living/user, real_attack = TRUE)
	if(!istype(victim))
		return FALSE
	var/list/block_return = list()
	if(real_attack)
		return !!(victim.mob_run_block(src, force, "the [name]", ATTACK_TYPE_MELEE, armour_penetration, user, user?.zone_selected, block_return) & BLOCK_SUCCESS)
	victim.mob_check_block(src, force, "the [name]", ATTACK_TYPE_MELEE, armour_penetration, user, user?.zone_selected, block_return)
	return block_return[BLOCK_RETURN_NORMAL_BLOCK_CHANCE] >= 100

/// Начинает удушение: пока захват держится, струна наносит окси-урон через process().
/obj/item/melee/implantmonostring/proc/start_garrote(mob/living/carbon/victim, mob/living/carbon/user)
	if(QDELETED(victim) || QDELETED(user))
		return
	stop_garrote()
	strangling = victim
	strangler = user
	START_PROCESSING(SSobj, src)

/// Завершает удушение и очищает ссылки. Сам захват не трогает: его отпускает игрок.
/obj/item/melee/implantmonostring/proc/stop_garrote()
	if(strangling || strangler)
		STOP_PROCESSING(SSobj, src)
	strangling = null
	strangler = null

/// Генерическое удушение в life() даёт считанные единицы окси-урона, поэтому душим явно.
/obj/item/melee/implantmonostring/process()
	var/valid = !QDELETED(strangling) && !QDELETED(strangler) \
		&& strangler.pulling == strangling && strangling.pulledby == strangler \
		&& strangler.grab_state >= GRAB_KILL && (src in strangler.held_items) \
		&& strangling.stat != DEAD
	if(!valid)
		stop_garrote()
		return
	strangling.adjustOxyLoss(garrote_oxy_damage)
	strangling.Silence(6 SECONDS)

/obj/item/melee/implantmonostring/Destroy()
	stop_garrote()
	return ..()

/obj/item/melee/implantmonostring/corpo
	name = "Corporate Monowire"

/obj/item/melee/implantmonostring/syndie
	name = "Agent Monowire"
	icon_state = "implant_mono_wire"
	force = 20
	armour_penetration = MELEE_AP_ANTAGONIST
	reach = 3 // +2 тайла
	/// Шанс разряда тока по цели при ударе.
	attack_speed = CLICK_CD_MELEE * 1.5
	var/shock_chance = 5

/obj/item/melee/implantmonostring/syndie/attack(mob/living/M, mob/living/user, attackchain_flags = NONE, damage_multiplier = 1)
	// Разряд не должен проходить сквозь щит, даже если сам удар поглощён.
	var/blocked = try_block(M, user, FALSE)
	. = ..()
	if(blocked || QDELETED(M) || !isliving(M) || !prob(shock_chance))
		return
	M.Paralyze(1 SECONDS) // станящий шок: секунда без действий
	M.Jitter(20)
	SEND_SIGNAL(M, COMSIG_LIVING_MINOR_SHOCK)
	do_sparks(3, FALSE, M)
	playsound(M, 'sound/weapons/egloves.ogg', 50, 1, -1)
	M.visible_message("<span class='danger'>Electric current surges down [user]'s [src], shocking [M]!</span>", \
		"<span class='userdanger'>Electric current surges down [user]'s [src], shocking you!</span>")
	if(user)
		log_combat(user, M, "shocked", addition="agent monostring discharge")

/obj/item/gun/energy/implanthandgun
	name = "Integrated hand cannon"
	desc = "Компактный взрывной гранатомет, встроенный в руку. Никакого видимого ствола, пока он не развернут."
	icon = 'modular_bluemoon/icons/obj/surgery.dmi'
	icon_state = "implant_projectile_launcher_sec_laser"
	item_state = "projectile_launcher"
	lefthand_file = 'icons/mob/inhands/weapons/melee_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/melee_righthand.dmi'
	ammo_type = list(/obj/item/ammo_casing/energy/implanthandgun)
	cell_type = /obj/item/stock_parts/cell/emproof
	can_charge = FALSE
	w_class = WEIGHT_CLASS_BULKY
	item_flags = NEEDS_PERMIT | NO_MAT_REDEMPTION
	force = 5
	selfcharge = 0
	/// Таймер перезарядки
	var/reload_timer
	/// Доступна ли пушка для выстрела
	var/ready_to_fire = TRUE
	/// Время перезарядки
	var/reload_time = 25 SECONDS
	/// Время зарядки перед выстрелом
	var/charge_time = 1.5 SECONDS
	/// Модификатор разброса при стрельбе с двух рук
	dual_wield_spread = 12
	/// Улучшенная точность при стрельбе с двух рук
	var/dual_wield_inaccuracy_mult = 0.7

/obj/item/gun/energy/implanthandgun/Initialize()
	. = ..()
	ready_to_fire = TRUE
	update_icon()

/obj/item/gun/energy/implanthandgun/proc/has_dual_wield(mob/living/user)
	if(!istype(user))
		return FALSE
	var/obj/item/gun/energy/implanthandgun/other = null
	if(user.get_active_held_item() == src)
		other = user.get_inactive_held_item()
	else
		other = user.get_active_held_item()
	if(istype(other, /obj/item/gun/energy/implanthandgun))
		return TRUE
	return FALSE

/obj/item/gun/energy/implanthandgun/afterattack(atom/target, mob/living/user, flag, params)
	if(!ready_to_fire)
		to_chat(user, "<span class='warning'>[src] is recharging!</span>")
		return
	if(!can_shoot())
		to_chat(user, "<span class='warning'>[src] is not ready!</span>")
		return
	ready_to_fire = FALSE
	user.visible_message("<span class='warning'>[user] begins charging [src]!</span>", "<span class='notice'>You start charging [src].</span>")
	playsound(user, 'sound/machines/defib_charge.ogg', 50, 1)
	if(do_after(user, charge_time, target = user, timed_action_flags = IGNORE_USER_LOC_CHANGE | IGNORE_TARGET_LOC_CHANGE))
		if(ready_to_fire)
			return
		if(!can_shoot() || !user.is_holding(src))
			to_chat(user, "<span class='warning'>[src] lacks the charge to fire!</span>")
			ready_to_fire = TRUE
			return
		var/dual = has_dual_wield(user)
		if(dual)
			var/obj/item/gun/energy/implanthandgun/other_gun = (user.get_active_held_item() == src ? user.get_inactive_held_item() : user.get_active_held_item())
			if(istype(other_gun) && other_gun.ready_to_fire && other_gun.can_shoot() && user.is_holding(other_gun))
				other_gun.ready_to_fire = FALSE
		if(dual)
			// При стрельбе с двух рук - повышенная точность и меньший разброс
			var/old_inacc = inaccuracy_modifier
			var/old_spread = dual_wield_spread
			inaccuracy_modifier = dual_wield_inaccuracy_mult
			dual_wield_spread = max(6, dual_wield_spread - 12)
			. = ..()
			inaccuracy_modifier = old_inacc
			dual_wield_spread = old_spread
		else
			. = ..()
		// После выстрела начинается перезарядка
		start_reload(user)
		if(dual)
			var/obj/item/gun/energy/implanthandgun/other_gun = (user.get_active_held_item() == src ? user.get_inactive_held_item() : user.get_active_held_item())
			if(istype(other_gun) && !other_gun.ready_to_fire)
				other_gun.start_reload(user)
	else
		ready_to_fire = TRUE
		to_chat(user, "<span class='warning'>Charging interrupted!</span>")

/obj/item/gun/energy/implanthandgun/proc/start_reload(mob/user)
	playsound(user, 'sound/machines/click.ogg', 40, 1)
	if(reload_timer)
		deltimer(reload_timer)
	reload_timer = addtimer(CALLBACK(src, PROC_REF(finish_reload), user), reload_time, TIMER_STOPPABLE)
	update_icon()

/obj/item/gun/energy/implanthandgun/proc/finish_reload(mob/user)
	reload_timer = null
	ready_to_fire = TRUE
	// Перезарядка восстанавливает батарею: один выстрел тратит весь заряд ячейки.
	if(cell)
		cell.charge = cell.maxcharge
	if(user && user.is_holding(src))
		to_chat(user, "<span class='notice'>[src] is ready to fire again.</span>")
		playsound(user, 'sound/machines/ping.ogg', 30, 1)
	update_icon()

/obj/item/gun/energy/implanthandgun/Destroy()
	if(reload_timer)
		deltimer(reload_timer)
	return ..()

/obj/item/gun/energy/implanthandgun/corpo
	name = "Corporate Integrated hand cannon"
	dual_wield_spread = 12
	inaccuracy_modifier = 0.7

/obj/item/gun/energy/implanthandgun/syndie
	name = "Militech Integrated hand cannon"
	icon_state = "implant_projectile_launcher_laser"
	ammo_type = list(/obj/item/ammo_casing/energy/implanthandgun/burst)
	reload_time = 15 SECONDS
	dual_wield_spread = 12
	inaccuracy_modifier = 0.7
	// Агентская версия стреляет не веером, а очередью: 3 выстрела с паузой 0.5 с.
	burst_size = 3
	burst_shot_delay = 0.5 SECONDS
	fire_select = SELECT_BURST_SHOT
	fire_select_index = 2

// Initialize оружия сбрасывает burst_size в 1 (очередь - выбираемый режим); здесь очередь по умолчанию.
/obj/item/gun/energy/implanthandgun/syndie/Initialize()
	. = ..()
	burst_size = initial(burst_size)

/obj/item/ammo_casing/energy/implanthandgun
	projectile_type = /obj/item/projectile/bullet/implanthandgun
	select_name = "explosive"
	e_cost = 500
	fire_sound = 'sound/weapons/rocket_launch.ogg'
	delay = 30

/obj/item/ammo_casing/energy/implanthandgun/burst
	projectile_type = /obj/item/projectile/bullet/implanthandgun/burst
	select_name = "burst"
	// Одиночный снаряд: очередь реализована burst_size пушки. 166*3 = 498 <= 500 заряда батареи.
	e_cost = 166
	fire_sound = 'sound/weapons/laser.ogg'

/obj/item/projectile/bullet/implanthandgun
	name = "explosive charge"
	icon_state = "missile"
	damage = 50
	range = 15
	knockdown = 0
	stun = 0

/obj/item/projectile/bullet/implanthandgun/burst
	name = "mini explosive charge"
	damage = 25
	range = 12

/obj/item/projectile/bullet/implanthandgun/on_hit(atom/target, blocked = FALSE, pierce_hit)
	. = ..()
	// Без heavy-зоны: взрыв не выбивает пол под точкой попадания.
	explosion(target, 0, 0, 2, 0, 0, 0, 0)
	return BULLET_ACT_HIT

/obj/item/projectile/bullet/implanthandgun/burst/on_hit(atom/target, blocked = FALSE, pierce_hit)
	. = ..()
	explosion(target, 0, 0, 1, 0, 0, 0, 0)
	return BULLET_ACT_HIT
