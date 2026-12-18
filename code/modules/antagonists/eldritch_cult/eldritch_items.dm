/obj/item/living_heart
	name = "living heart"
	desc = "Сердце, которое бьётся в такт чужой душе. Еретик сжимает его, чтобы найти цель, а Alt-ЛКМ выбирает другую. Касанием поверженного члена экипажа, согласного на охоту, еретик делает целью его, а касанием обезвреженной цели начинает обряд прямо на месте или, если у пути есть дверь, уводит её в изнанку. Если дверь работает издалека, сжатое сердце спросит: найти цель или увести её."
	icon = 'modular_bluemoon/icons/obj/heretic_living_heart.dmi'
	icon_state = "living_heart"
	lefthand_file = 'modular_bluemoon/icons/obj/heretic_living_heart_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/obj/heretic_living_heart_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	var/datum/mind/owner_mind
	COOLDOWN_DECLARE(track_cooldown)

/obj/item/living_heart/Initialize(mapload)
	. = ..()
	GLOB.living_heart_cache |= src

/obj/item/living_heart/Destroy()
	GLOB.living_heart_cache -= src
	if(owner_mind)
		UnregisterSignal(owner_mind, COMSIG_PARENT_QDELETING)
	owner_mind = null
	return ..()

/obj/item/living_heart/proc/bind(datum/mind/new_owner)
	if(QDELETED(src) || QDELETED(new_owner) || !new_owner.has_antag_datum(/datum/antagonist/heretic))
		return FALSE
	if(owner_mind)
		return owner_mind == new_owner
	owner_mind = new_owner
	RegisterSignal(owner_mind, COMSIG_PARENT_QDELETING, PROC_REF(on_owner_qdeleting))
	return TRUE

/obj/item/living_heart/proc/on_owner_qdeleting(datum/mind/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, COMSIG_PARENT_QDELETING)
	owner_mind = null

/obj/item/living_heart/add_context(atom/source, list/context, obj/item/held_item, mob/living/user)
	. = ..()
	if(IS_HERETIC(user) && (!owner_mind || user.mind == owner_mind))
		LAZYSET(context[SCREENTIP_CONTEXT_ALT_LMB], INTENT_ANY, "Сменить цель")
	return CONTEXTUAL_SCREENTIP_SET

/obj/item/living_heart/examine(mob/user)
	. = ..()
	if(!IS_HERETIC(user))
		return
	if(owner_mind && owner_mind != user.mind)
		. += span_warning("Это сердце связано с другим еретиком.")
		return
	var/datum/antagonist/heretic/heretic = user.mind.has_antag_datum(/datum/antagonist/heretic)
	if(heretic.hunt_target?.current)
		. += span_notice("Цель: [heretic.hunt_target.current.real_name]. Живую цель достаточно связать, оглушить или сбить с ног; цель в крите принимается без наручников. Награда - 2 очка знаний и 1 побочное. [heretic.hunt_corpse_note()]")
	else
		. += span_notice("Сожмите сердце, чтобы выбрать цель.")
	. += span_notice("Коснитесь сердцем обезвреженной цели охоты: круг проступит прямо под телом, и обряд займёт [DisplayTimeText(heretic.heart_rite_time(heretic.hunt_target?.current || user), 1)]. На руне трансмутации сердце кладут рядом с целью.")
	. += span_notice("Если у пути есть дверь, сердце предложит увести цель в изнанку; если дверь работает издалека, сжатое сердце спросит, найти цель или увести её.")
	. += span_notice("Сменить цель: Alt+ЛКМ по сердцу, кнопка в кодексе или касание сердцем поверженного члена экипажа. Не чаще раза в [DisplayTimeText(HERETIC_HUNT_REFRESH_COOLDOWN)].")
	. += span_notice("Если цель не дальше [HERETIC_HUNT_HEARTBEAT_RANGE] клеток, сжатое сердце отзывается и в её груди, не чаще раза в [HERETIC_HUNT_HEARTBEAT_COOLDOWN / (1 SECONDS)] с: она поймёт, что её ищут, но не кто и откуда.")
	. += span_notice("Значок слева у ног показывает согласие члена экипажа на охоту: серый перечёркнутый круг - нельзя, синее кольцо - только живым, оранжевый прицел и красный круг - примут и труп.")

/obj/item/living_heart/AltClick(mob/user)
	. = ..()
	if(!user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK) || !bind(user.mind))
		return
	var/datum/antagonist/heretic/heretic = user.mind.has_antag_datum(/datum/antagonist/heretic)
	heretic.ensure_hunt_target(user, force_replace = TRUE)

/obj/item/living_heart/Topic(href, list/href_list)
	. = ..()
	if(!href_list["retarget"])
		return
	var/mob/living/user = usr
	if(!istype(user) || !user.is_holding(src) || !bind(user.mind))
		return
	var/datum/antagonist/heretic/heretic = user.mind.has_antag_datum(/datum/antagonist/heretic)
	heretic.ensure_hunt_target(user, force_replace = TRUE)

/// Своя рука не снимает сердце с идущего обряда; чужая снимает и срывает.
/obj/item/living_heart/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	var/obj/effect/eldritch/rune = GLOB.heretic_ritual_reservations[src]
	if(isturf(loc) && rune && rune.ritual_user == user && !rune.ritual_interrupted)
		balloon_alert(user, "обряд идёт")
		to_chat(user, span_warning("Сердце держит обряд и не поднимется до его конца. Чтобы прервать обряд, отойдите."))
		return TRUE
	return ..()

/obj/item/living_heart/attack(mob/living/target, mob/living/user, attackchain_flags = NONE, damage_multiplier = 1)
	var/datum/antagonist/heretic/heretic = user.mind?.has_antag_datum(/datum/antagonist/heretic)
	if(!heretic || !bind(user.mind))
		return ..()
	if(target.mind && target.mind == heretic.hunt_target)
		INVOKE_ASYNC(heretic, TYPE_PROC_REF(/datum/antagonist/heretic, touch_hunt_target), user, target, src)
		return
	heretic.claim_hunt_target(user, target)

/obj/item/living_heart/attack_self(mob/living/user)
	. = ..()
	if(!bind(user.mind))
		balloon_alert(user, "сердце молчит")
		to_chat(user, span_warning("Сердце не отзывается на ваш зов."))
		return
	var/datum/antagonist/heretic/heretic = user.mind.has_antag_datum(/datum/antagonist/heretic)
	if(!heretic.hunt_target_available(heretic.hunt_target))
		heretic.ensure_hunt_target(user)
		return
	if(heretic.offer_remote_pocket_door(user, heretic.hunt_target.current, src))
		return
	track(user, heretic)

/obj/item/living_heart/proc/track(mob/living/user, datum/antagonist/heretic/heretic)
	var/mob/living/carbon/human/target = heretic.hunt_target?.current
	if(QDELETED(user) || QDELETED(target) || !COOLDOWN_FINISHED(src, track_cooldown))
		return FALSE
	COOLDOWN_START(src, track_cooldown, 4 SECONDS)
	. = TRUE
	var/turf/target_turf = get_turf(target)
	var/turf/user_turf = get_turf(user)
	playsound(src, GLOB.heretic_heart_sounds["track"], 25, FALSE, extrarange = SILENCED_SOUND_EXTRARANGE)
	if(!target_turf || !user_turf || target_turf.z != user_turf.z)
		balloon_alert(user, "на другом уровне")
		to_chat(user, span_notice("[target.real_name] находится на другом уровне станции."))
		return
	var/distance = get_dist(user_turf, target_turf)
	var/direction = get_dir(user_turf, target_turf)
	heretic.hunt_heartbeat_notice(target, distance)
	balloon_alert(user, distance ? "[distance] кл., [dir2text_ru(direction)]" : "прямо здесь")
	to_chat(user, span_notice("[target.real_name]: [distance <= 15 ? "совсем рядом" : distance <= 31 ? "поблизости" : "далеко"], [dir2text_ru(direction)]. [heretic.retarget_hint(src)]"))
	if(!heretic.hunt_stale_hinted && world.time - heretic.hunt_assigned_at >= HERETIC_HUNT_STALE_TIME)
		heretic.hunt_stale_hinted = TRUE
		to_chat(user, span_boldnotice("Охота на [target.real_name] затянулась. Если цель охраняют или прячут, не упирайтесь: выберите другую. [heretic.retarget_hint(src)]"))
	if(target.stat == DEAD)
		to_chat(user, span_notice("Цель погибла. Её труп принимается за 1 очко знаний без побочного; после обряда Мансус выбросит тело в коридор станции. Коснитесь его сердцем или принесите к руне."))
	else if(heretic.hunt_target_ready(target))
		to_chat(user, span_notice("Цель готова к обряду. Коснитесь её живым сердцем или перенесите к руне, сохранив живой."))
	var/datum/hud/user_hud = user.hud_used
	if(!user_hud || !islist(user_hud.infodisplay))
		return
	var/atom/movable/screen/navigate_arrow/arrow = new(null, user_hud)
	arrow.color = distance <= 15 ? COLOR_GREEN : distance <= 31 ? COLOR_YELLOW : COLOR_ORANGE
	arrow.screen_loc = around_player
	arrow.transform = matrix(dir2angle(direction), MATRIX_ROTATE)
	user_hud.infodisplay += arrow
	user_hud.show_hud(user_hud.hud_version)
	QDEL_IN(arrow, 1.6 SECONDS)

/obj/item/melee/sickly_blade
	name = "sickly blade"
	desc = "Серповидный клинок болезненно-зелёного цвета с узором в виде глаза. Кажется, из него за вами наблюдают."
	icon = 'icons/obj/eldritch.dmi'
	icon_state = "eldritch_blade"
	item_state = "eldritch_blade"
	lefthand_file = 'modular_bluemoon/icons/obj/heretic_blades_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/obj/heretic_blades_righthand.dmi'
	inhand_x_dimension = 48
	inhand_y_dimension = 36
	flags_1 = CONDUCT_1
	sharpness = SHARP_EDGED
	w_class = WEIGHT_CLASS_NORMAL
	force = 22
	throwforce = 15
	hitsound = "heretic_blade_hit_common"
	attack_verb = list("атаковал", "рубанул", "уколол", "порезал", "терзал")
	wound_bonus = 5
	bare_wound_bonus = 10
	armour_penetration = MELEE_AP_ANTAGONIST
	actions_types = list(/datum/action/item_action/heretic_escape)
	/// Только соответствующий клинок активирует метку своего пути.
	var/mark_type = /datum/status_effect/eldritch
	var/route = PATH_SIDE
	var/escape_in_progress = FALSE
	/// Чем зовут оружие в сообщениях побега: «Возьмите [escape_noun] в руку».
	var/escape_noun = "клинок"
	var/escape_verb = "разбить"
	/// Урон, который удар донёс до тела, даже если изрубленная до предела часть его не прибавила.
	var/landed_damage = 0

/obj/item/melee/sickly_blade/proc/note_landed_damage(mob/living/source, damage, damagetype)
	SIGNAL_HANDLER
	if(damage > 0 && (damagetype == BRUTE || damagetype == BURN) && !(source.status_flags & GODMODE))
		landed_damage += damage

/obj/item/melee/sickly_blade/attack(mob/living/target, mob/living/user, attackchain_flags = NONE, damage_multiplier = 1)
	if(!(IS_HERETIC(user) || IS_HERETIC_MONSTER(user) || HAS_TRAIT(user, TRAIT_ACT_AS_HERETIC)))
		to_chat(user,"<span class='danger'>Чужая воля пронзает ваш разум!</span>")
		user.DefaultCombatKnockdown(100)
		user.dropItemToGround(src, TRUE)
		if(ishuman(user))
			var/mob/living/carbon/human/H = user
			H.apply_damage(rand(force/2, force), BRUTE, pick(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))
		else
			user.adjustBruteLoss(rand(force/2,force))
		return
	var/damage_before = target.getBruteLoss() + target.getFireLoss()
	var/can_affect_before_hit = heretic_can_affect(user, target, chargecost = 0)
	landed_damage = 0
	RegisterSignal(target, COMSIG_MOB_APPLY_DAMAGE, PROC_REF(note_landed_damage), TRUE)
	. = ..()
	UnregisterSignal(target, COMSIG_MOB_APPLY_DAMAGE)
	if(QDELETED(target) || QDELETED(src))
		return
	var/strike_damage = max(0, target.getBruteLoss() + target.getFireLoss() - damage_before)
	// По живому удар засчитывается, даже если часть тела уже изрублена до предела и урон не вырос.
	if((!strike_damage && (!landed_damage || target.stat == DEAD)) || !heretic_can_affect(user, target) || !can_affect_before_hit)
		return
	var/datum/antagonist/heretic/heretic = user.mind?.has_antag_datum(/datum/antagonist/heretic)
	if(!heretic)
		return
	heretic.hint_hunt_claim(user, target)
	var/list/knowledge = heretic.get_all_knowledge()
	for(var/knowledge_type in knowledge)
		var/datum/eldritch_knowledge/entry = knowledge[knowledge_type]
		if(entry.route == route)
			entry.innate?.blade_hit(target, strike_damage)
			entry.on_eldritch_blade_damage(target, user, strike_damage)
	var/datum/status_effect/eldritch/mark = target.has_status_effect(mark_type)
	if(mark)
		mark.on_effect()
		for(var/knowledge_type in knowledge)
			var/datum/eldritch_knowledge/entry = knowledge[knowledge_type]
			if(entry.route == route)
				entry.on_mark_detonated(user, target)
	for(var/knowledge_type in knowledge)
		var/datum/eldritch_knowledge/entry = knowledge[knowledge_type]
		if(entry.route == route || entry.route == PATH_SIDE)
			entry.on_eldritch_blade(target, user, TRUE, null)

/obj/item/melee/sickly_blade/attack_self(mob/user)
	shatter_escape(user)

/obj/item/melee/sickly_blade/proc/shatter_escape(mob/user)
	if(QDELETED(src) || QDELETED(user) || escape_in_progress)
		return
	if(IS_HERETIC(user) || IS_HERETIC_MONSTER(user) || HAS_TRAIT(user, TRAIT_ACT_AS_HERETIC))
		var/turf/origin = get_turf(user)
		if(!origin)
			return
		if(!(src in user.held_items))
			escape_failure(user, "Возьмите [escape_noun] в руку.")
			return
		if(user.incapacitated())
			escape_failure(user, "Вы не можете действовать. [capitalize(escape_verb)] [escape_noun] нужно до оглушения или потери сознания.")
			return
		var/area/origin_area = get_area(origin)
		if(HAS_TRAIT(user, TRAIT_NO_TELEPORT) || origin_area.area_flags & NOTELEPORT)
			escape_failure(user, "Телепортация заблокирована.")
			return
		var/containment_reason = heretic_containment_reason(user)
		if(containment_reason)
			escape_failure(user, containment_reason)
			return
		if(HAS_TRAIT(user, TRAIT_HERETIC_ASCENDED))
			escape_failure(user, "После вознесения Мансус вас больше не прячет: этот побег закрыт.")
			return
		var/escape_wait = user.mind.heretic_escape_ready_at - world.time
		if(escape_wait > 0)
			escape_failure(user, "Мансус ещё не отпустил вас после прошлого побега: подождите [DisplayTimeText(max(escape_wait, 1 SECONDS), 1)].")
			return
		escape_in_progress = TRUE
		log_game("HERETIC ESCAPE: [key_name(user)] activates [src] at [AREACOORD(origin)].")
		var/turf/safe_turf = find_escape_turf(origin)
		if(QDELETED(src))
			return
		var/turf/current_turf = get_turf(user)
		if(QDELETED(user) || current_turf?.z != origin.z || !(src in user.held_items) || user.incapacitated() || !(IS_HERETIC(user) || IS_HERETIC_MONSTER(user) || HAS_TRAIT(user, TRAIT_ACT_AS_HERETIC)))
			escape_in_progress = FALSE
			if(!QDELETED(user))
				escape_failure(user, "Побег прерван: вы потеряли [escape_noun], возможность действовать или покинули уровень.")
			return
		if(safe_turf && do_teleport(user, safe_turf, forceMove = TRUE, channel = TELEPORT_CHANNEL_MAGIC))
			user.mind.heretic_escape_ready_at = world.time + HERETIC_BLADE_ESCAPE_COOLDOWN
			origin.visible_message(span_warning("[capitalize(escape_noun)] в руке [user] разлетается осколками, воздух расходится тёмным швом, и [user] исчезает в нём."))
			new /obj/effect/temp_visual/eldritch_smoke(origin)
			playsound(origin, "shatter", 70, TRUE)
			new /obj/effect/temp_visual/eldritch_smoke(safe_turf)
			user.visible_message(span_warning("Воздух расходится тёмным швом, и из него шагает [user], сжимая в руке осколки."))
			to_chat(user,"<span class='warning'>Вы успеваете [escape_verb] [escape_noun], и чужая сила подхватывает ваше тело. Ржавые холмы услышали зов.</span>")
			log_game("HERETIC ESCAPE: [key_name(user)] escaped using [src] from [AREACOORD(origin)] to [AREACOORD(user)].")
		else
			escape_in_progress = FALSE
			escape_failure(user, safe_turf ? "Телепортация не удалась." : "Безопасный путь не найден.")
			return
	else
		to_chat(user,"<span class='warning'>Вы разбиваете [src].</span>")
	playsound(src, "shatter", 70, TRUE) //copied from the code for smashing a glass sheet onto the ground to turn it into a shard
	qdel(src)

/obj/item/melee/sickly_blade/proc/find_escape_turf(turf/origin)
	var/turf/destination = SSmapping.level_trait(origin.z, ZTRAIT_ANTAG_TRAINING) ? find_safe_turf(zlevels = list(origin.z), extended_safety_checks = TRUE, dense_atoms = FALSE) : find_heretic_station_turf(for_escape = TRUE)
	if(destination && destination != origin && !destination.is_transition_turf() && is_heretic_escape_area(get_area(destination)))
		return destination
	return find_heretic_escape_fallback(origin)

/obj/item/melee/sickly_blade/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(proximity_flag)
		return
	var/datum/antagonist/heretic/cultie = user.mind?.has_antag_datum(/datum/antagonist/heretic)
	if(!cultie)
		return
	var/list/knowledge = cultie.get_all_knowledge()
	for(var/X in knowledge)
		var/datum/eldritch_knowledge/eldritch_knowledge_datum = knowledge[X]
		if(eldritch_knowledge_datum.route == route || eldritch_knowledge_datum.route == PATH_SIDE)
			eldritch_knowledge_datum.on_ranged_attack_eldritch_blade(target,user,click_parameters)

/obj/item/melee/sickly_blade/examine(mob/user)
	. = ..()
	if(IS_HERETIC(user) || IS_HERETIC_MONSTER(user) || HAS_TRAIT(user, TRAIT_ACT_AS_HERETIC))
		. += span_notice(escape_examine())

/obj/item/melee/sickly_blade/proc/escape_examine()
	return "Возьмите клинок в руку и нажмите «Разбить клинок и отступить» или активируйте его в руке: вы переместитесь в случайное безопасное место станции, потеряв оружие. Успейте до оглушения или потери сознания. Следующий побег возможен только через [DisplayTimeText(HERETIC_BLADE_ESCAPE_COOLDOWN)]. Одновременно у вас держится не больше [HERETIC_BLADE_LIMIT] клинков пути: новый рассыпает старейший из тех, что не при вас. Наручники, смирительная рубашка и щит разума не дают разбить клинок. После вознесения побег клинком закрыт. При неудаче клинок сохранится."

/obj/item/melee/sickly_blade/rust
	name = "rusted blade"
	icon = 'modular_bluemoon/icons/obj/heretic.dmi'
	mark_type = /datum/status_effect/eldritch/rust
	route = PATH_RUST
	desc = "Ветхий серповидный клинок с ржавыми зубцами, которые всё ещё легко рвут плоть."
	icon_state = "rust_blade"
	item_state = "rust_blade"
	embedding = list("pain_mult" = 2, "embed_chance" = 25, "fall_chance" = 10, "ignore_throwspeed_threshold" = TRUE)

/obj/item/melee/sickly_blade/ash
	name = "ashen blade"
	icon = 'modular_bluemoon/icons/obj/heretic_ash.dmi'
	mark_type = /datum/status_effect/eldritch/ash
	route = PATH_ASH
	desc = "Оплавленный кусок металла, с которого сыплются пепел и шлак. Жар проникает в каждую оставленную им рану."
	icon_state = "ash_blade"
	item_state = "ash_blade"
	force = 25

/obj/item/melee/sickly_blade/flesh
	name = "flesh blade"
	icon = 'modular_bluemoon/icons/obj/heretic.dmi'
	mark_type = /datum/status_effect/eldritch/flesh
	route = PATH_FLESH
	desc = "Серповидный клинок из искривлённой живой плоти. Под кожей лезвия что-то судорожно сокращается."
	icon_state = "flesh_blade"
	item_state = "flesh_blade"

/obj/item/melee/sickly_blade/void
	name = "void blade"
	icon = 'modular_bluemoon/icons/obj/heretic.dmi'
	mark_type = /datum/status_effect/eldritch/void
	route = PATH_VOID
	desc = "Гладкий клинок без украшений. В его поверхности не отражается ничего, даже свет."
	icon_state = "void_blade"
	item_state = "void_blade"
	throwforce = 20

/obj/item/clothing/neck/eldritch_amulet
	name = "eldritch medallion"
	desc = "Медальон с живым глазом в оправе. На шее еретика или его слуги глаз приоткрывается и различает тепло живых тел. В чужих руках он спит."
	icon = 'modular_bluemoon/icons/obj/heretic_medallion.dmi'
	icon_state = "watching_eye_closed"
	w_class = WEIGHT_CLASS_SMALL
	///What trait do we want to add upon equipiing
	var/trait = TRAIT_THERMAL_VISION

/obj/item/clothing/neck/eldritch_amulet/equipped(mob/user, slot)
	. = ..()
	if(ishuman(user) && user.mind && slot == ITEM_SLOT_NECK && (IS_HERETIC(user) || IS_HERETIC_MONSTER(user)))
		ADD_TRAIT(user, trait, REF(src))
		user.update_sight()
	update_icon()

/obj/item/clothing/neck/eldritch_amulet/dropped(mob/user)
	. = ..()
	REMOVE_TRAIT(user, trait, REF(src))
	user.update_sight()
	update_icon()

/obj/item/clothing/neck/eldritch_amulet/piercing
	name = "all-seeing medallion"
	desc = "Медальон с широко раскрывающимся глазом. На шее еретика или его слуги он видит сквозь стены; снятый медальон закрывает веко."
	trait = TRAIT_XRAY_VISION

/obj/item/clothing/head/hooded/cult_hoodie/eldritch
	name = "ominous hood"
	icon_state = "eldritch"
	desc = "Пыльный рваный капюшон. Из складок на вас смотрят чужие глаза."
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	flags_cover = HEADCOVERSEYES | HEADCOVERSMOUTH
	flash_protect = 2
	alternate_screams = BLOOD_SCREAMS

/obj/item/clothing/suit/hooded/cultrobes/eldritch
	name = "ominous robes"
	desc = "Рваное пыльное облачение. В складках ткани шевелятся чужие глаза."
	icon_state = "eldritch_armor"
	item_state = "eldritch_armor"
	flags_inv = HIDESHOES|HIDEJUMPSUIT
	body_parts_covered = CHEST|GROIN|LEGS|FEET|ARMS
	allowed = list(/obj/item/melee/sickly_blade, /obj/item/forbidden_book, /obj/item/living_heart)
	hoodtype = /obj/item/clothing/head/hooded/cult_hoodie/eldritch
	// slightly better than normal cult robes
	armor_type = /datum/armor/eldritch
	brc_mitigation_bonus = 15  // BLUEMOON ADD - балахон теперь реально превосходит бронежилет
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_screams = BLOOD_SCREAMS

/obj/item/clothing/suit/hooded/cultrobes/eldritch/equipped(mob/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus

/obj/item/clothing/suit/hooded/cultrobes/eldritch/dropped(mob/user)
	. = ..()
	if(brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)

/obj/item/reagent_containers/glass/beaker/eldritch
	name = "flask of eldritch essence"
	desc = "Яд для непосвящённых и целительный напиток для еретика. При усвоении лечит раны, восстанавливает 30 выносливости и сокращает оглушение и неподвижность на 8 секунд. Лучше выпить перед боем: напиток не защищает от новых попаданий."
	icon = 'modular_bluemoon/icons/obj/heretic_oldpath_items.dmi'
	icon_state = "eldritch_flask"
	list_reagents = list(/datum/reagent/eldritch = 50)

/obj/item/clothing/head/hooded/cult_hoodie/void
	name = "void hood"
	icon_state = "void_cloak"
	flags_inv = NONE
	flags_cover = NONE
	desc = "Чёрный капюшон, который словно поглощает свет. Руны на ткани вспыхивают и ускользают из памяти."
	armor_type = /datum/armor/void
	obj_flags = NONE | EXAMINE_SKIP

/obj/item/clothing/suit/hooded/cultrobes/void
	name = "void cloak"
	desc = "Чёрный плащ, который словно поглощает свет. Руны на ткани вспыхивают и ускользают из памяти."
	icon_state = "void_cloak"
	item_state = "void_cloak"
	allowed = list(/obj/item/melee/sickly_blade, /obj/item/forbidden_book, /obj/item/living_heart)
	hoodtype = /obj/item/clothing/head/hooded/cult_hoodie/void
	flags_inv = NONE
	// slightly worse than normal cult robes
	armor_type = /datum/armor/void
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/void_cloak
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/suit/hooded/cultrobes/void/ToggleHood()
	if(!iscarbon(loc))
		return
	var/mob/living/carbon/carbon_user = loc
	if(IS_HERETIC(carbon_user) || IS_HERETIC_MONSTER(carbon_user))
		. = ..()
		//We need to account for the hood shenanigans, and that way we can make sure items always fit, even if one of the slots is used by the fucking hood.
		if(suittoggled)
			to_chat(carbon_user,"<span class='notice'>Пустота обволакивает вас, скрывая плащ!</span>")
			obj_flags |= EXAMINE_SKIP
		else if(obj_flags & EXAMINE_SKIP) // ensures that it won't toggle visibility if raising the hood failed
			to_chat(carbon_user,"<span class='notice'>Калейдоскоп цветов рушится вокруг вас, когда плащ становится вновь видимым!</span>")
			obj_flags ^= EXAMINE_SKIP
	else
		to_chat(carbon_user,"<span class='danger'>Не удаётся надеть капюшон!</span>")

/obj/item/clothing/mask/gas/void_mask
	name = "mask of madness"
	desc = "Лицо, застывшее в мучительной гримасе. Если заглянуть в его глаза, что-то посмотрит в ответ."
	icon_state = "mad_mask"
	item_state = "mad_mask"
	w_class = WEIGHT_CLASS_SMALL
	flags_cover = MASKCOVERSEYES
	resistance_flags = FLAMMABLE
	flags_inv = HIDEFACE|HIDEFACIALHAIR
	///Who is wearing this
	var/mob/living/carbon/human/local_user
	///Список целей с активным кулдауном
	var/list/mob/living/carbon/human/cooldown_targets = list()
	/// Пока идёт, маска держится на лице неверного
	var/grip_timer

/obj/item/clothing/mask/gas/void_mask/examine(mob/user)
	. = ..()
	. += span_notice("Надетую на неверного маску тот [HERETIC_ASH_MASK_GRIP / (1 SECONDS)] секунд не снимет сам; раньше её может сорвать другой человек, сняв её с него как одежду. На тех, кто не согласен на охоту еретика, маска не держится: её снимут сразу.")
	if(grip_timer)
		. += span_warning("Сейчас маска вцепилась в лицо и отпустит через [round(timeleft(grip_timer) / (1 SECONDS)) + 1] с.")

/obj/item/clothing/mask/gas/void_mask/equipped(mob/user, slot)
	. = ..()
	if(ishuman(user) && user.mind && slot == ITEM_SLOT_MASK)
		local_user = user
		START_PROCESSING(SSobj, src)

		if(IS_HERETIC(user) || IS_HERETIC_MONSTER(user))
			return
		if(!antag_opt_in_allows(user.mind, ANTAG_OPT_IN_HERETIC_HUNT))
			to_chat(user, span_notice("Маска холодит лицо, но не держится: её можно снять в любой момент."))
			return
		ADD_TRAIT(src, TRAIT_NODROP, CLOTHING_TRAIT)
		deltimer(grip_timer)
		grip_timer = addtimer(CALLBACK(src, PROC_REF(release_grip)), HERETIC_ASH_MASK_GRIP, TIMER_STOPPABLE)
		to_chat(user, span_userdanger("Маска впивается в лицо! Сами вы снимете её только через [HERETIC_ASH_MASK_GRIP / (1 SECONDS)] секунд, раньше её может сорвать кто-то другой."))

/// Хватка маски кончилась: теперь неверный снимет её сам.
/obj/item/clothing/mask/gas/void_mask/proc/release_grip()
	deltimer(grip_timer)
	grip_timer = null
	if(!HAS_TRAIT_FROM(src, TRAIT_NODROP, CLOTHING_TRAIT))
		return
	REMOVE_TRAIT(src, TRAIT_NODROP, CLOTHING_TRAIT)
	if(local_user)
		to_chat(local_user, span_notice("Маска ослабла: теперь её можно снять."))

/obj/item/clothing/mask/gas/void_mask/canStrip(mob/stripper, mob/owner)
	return !(item_flags & ABSTRACT) && (stripper != owner || !HAS_TRAIT(src, TRAIT_NODROP))

/obj/item/clothing/mask/gas/void_mask/doStrip(mob/stripper, mob/owner)
	if(stripper != owner)
		release_grip()
	return ..()

/obj/item/clothing/mask/gas/void_mask/dropped(mob/M)
	release_grip()
	local_user = null
	STOP_PROCESSING(SSobj, src)
	for(var/mob/living/carbon/human/target in cooldown_targets)
		REMOVE_TRAIT(target, TRAIT_VOID_MASK_IMMUNE, VOID_MASK_TRAIT)
	cooldown_targets.Cut()
	return ..()

/obj/item/clothing/mask/gas/void_mask/Destroy()
	STOP_PROCESSING(SSobj, src)
	deltimer(grip_timer)
	grip_timer = null
	local_user = null
	for(var/mob/living/carbon/human/target as anything in cooldown_targets)
		REMOVE_TRAIT(target, TRAIT_VOID_MASK_IMMUNE, VOID_MASK_TRAIT)
	cooldown_targets.Cut()
	return ..()

/obj/item/clothing/mask/gas/void_mask/process(delta_time)
	if(QDELETED(local_user) || loc != local_user || local_user.wear_mask != src)
		local_user = null
		return PROCESS_KILL

	if((IS_HERETIC(local_user) || IS_HERETIC_MONSTER(local_user)) && HAS_TRAIT(src,TRAIT_NODROP))
		REMOVE_TRAIT(src, TRAIT_NODROP, CLOTHING_TRAIT)

	for(var/mob/living/carbon/human/human_in_range in viewers(9,local_user))
		if(IS_HERETIC(human_in_range) || IS_HERETIC_MONSTER(human_in_range))
			continue

		if(HAS_TRAIT(human_in_range, TRAIT_VOID_MASK_IMMUNE) || heretic_magic_ward(local_user, human_in_range, chargecost = 0, tinfoil = TRUE))
			continue

		SEND_SIGNAL(human_in_range,COMSIG_VOID_MASK_ACT,rand(-2,-20)*delta_time)

		if(DT_PROB(60,delta_time))
			human_in_range.hallucination += 5

		if(DT_PROB(40,delta_time))
			human_in_range.Jitter(5)

		if(DT_PROB(30,delta_time))
			human_in_range.emote(pick("giggle","laugh"))
			human_in_range.adjustStaminaLoss(6)

		if(DT_PROB(25,delta_time))
			human_in_range.Dizzy(5)

		ADD_TRAIT(human_in_range, TRAIT_VOID_MASK_IMMUNE, VOID_MASK_TRAIT)
		cooldown_targets |= human_in_range
		addtimer(CALLBACK(src, PROC_REF(remove_immunity), human_in_range), 10 SECONDS, TIMER_STOPPABLE)

/obj/item/clothing/mask/gas/void_mask/proc/remove_immunity(mob/living/carbon/human/target)
	if(!target)
		return
	REMOVE_TRAIT(target, TRAIT_VOID_MASK_IMMUNE, VOID_MASK_TRAIT)
	cooldown_targets -= target

/obj/item/melee/rune_knife
	name = "rune carving knife"
	desc = "Холодное стальное лезвие для вырезания рун. Посвящённый может пробудить силу оставленных им знаков."
	icon = 'modular_bluemoon/icons/obj/heretic_oldpath_items.dmi'
	icon_state = "rune_carver"
	lefthand_file = 'modular_bluemoon/icons/obj/heretic_oldpath_items_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/obj/heretic_oldpath_items_righthand.dmi'
	flags_1 = CONDUCT_1
	sharpness = SHARP_EDGED
	w_class = WEIGHT_CLASS_SMALL
	wound_bonus = 30
	force = 35
	throwforce = 30
	embedding = list(embed_chance=75, jostle_chance=2, ignore_throwspeed_threshold=TRUE, pain_stam_pct=0.4, pain_mult=3, jostle_pain_mult=5, rip_time=15)
	hitsound = "heretic_blade_hit_common"
	attack_verb = list("атаковал", "рубанул", "уколол", "порезал", "терзал")
	///turfs that you cannot draw carvings on
	var/static/list/blacklisted_turfs = typecacheof(list(/turf/closed,/turf/open/space,/turf/open/lava))
	///A check to see if you are in process of drawing a rune
	var/drawing = FALSE
	///A list of current runes
	var/list/current_runes = list()
	///Max amount of runes
	var/max_rune_amt = 3
	///Linked action
	var/datum/action/innate/rune_shatter/linked_action

/obj/item/melee/rune_knife/examine(mob/user)
	. = ..()
	. += "Нож поддерживает до трёх рун. При его уничтожении связанные руны исчезают."
	. += "Предупреждающая руна почти невидима. Она сообщает, кто и где на неё наступил, и сохраняется после срабатывания."
	. += "Хватающая руна ранит обе ноги, сбивает с ног на 5 секунд и заставляет выронить предметы из рук."
	. += "Руна безумия вызывает слабость, головокружение, дрожь, временную слепоту, спутанность сознания и потерю голоса."

/obj/item/melee/rune_knife/Initialize(mapload)
	. = ..()
	linked_action = new(src)

/obj/item/melee/rune_knife/Destroy()
	QDEL_NULL(linked_action)
	QDEL_LIST(current_runes)
	. = ..()

/obj/item/melee/rune_knife/pickup(mob/user)
	. = ..()
	linked_action.Grant(user)

/obj/item/melee/rune_knife/dropped(mob/user, silent)
	. = ..()
	linked_action?.Remove(user)

/obj/item/melee/rune_knife/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(!is_type_in_typecache(target,blacklisted_turfs) && !drawing && proximity_flag)
		carve_rune(target,user,proximity_flag,click_parameters)

///Action of carving runes, gives you the ability to click on floor and choose a rune of your need.
/obj/item/melee/rune_knife/proc/carve_rune(atom/target, mob/user, proximity_flag, click_parameters)
	var/obj/structure/trap/eldritch/elder = locate() in range(1,target)
	if(elder)
		to_chat(user,"<span class='notice'>Нельзя вырезать руны так близко друг к другу!</span>")
		return

	if(current_runes.len >= max_rune_amt)
		to_chat(user,"<span class='notice'>Клинок не может поддерживать больше рун!</span>")
		return

	var/list/pick_list = list()
	for(var/E in subtypesof(/obj/structure/trap/eldritch))
		var/obj/structure/trap/eldritch/eldritch = E
		pick_list[initial(eldritch.name)] = eldritch

	drawing = TRUE

	var/type = pick_list[input(user, "Выберите руну", "Вырезание руны") as null|anything in pick_list]
	if(!type)
		drawing = FALSE
		return


	to_chat(user,"<span class='notice'>Вы начинаете вырезать руну...</span>")
	if(!do_after(user,5 SECONDS,target = target))
		drawing = FALSE
		return

	drawing = FALSE
	var/obj/structure/trap/eldritch/eldritch = new type(target)
	eldritch.set_owner(user)
	track_rune(eldritch)

/obj/item/melee/rune_knife/proc/track_rune(obj/structure/trap/eldritch/rune)
	if(QDELETED(rune) || (rune in current_runes))
		return
	current_runes += rune
	RegisterSignal(rune, COMSIG_PARENT_QDELETING, PROC_REF(on_rune_deleted))

/obj/item/melee/rune_knife/proc/on_rune_deleted(obj/structure/trap/eldritch/rune)
	SIGNAL_HANDLER
	current_runes -= rune
	UnregisterSignal(rune, COMSIG_PARENT_QDELETING)

/datum/action/innate/rune_shatter
	name = "Разрушение рун"
	desc = "Уничтожает все руны, привязанные к этому клинку."
	background_icon_state = "bg_ecult"
	button_icon_state = "rune_shatter"
	icon_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	check_flags = AB_CHECK_CONSCIOUS

/datum/action/innate/rune_shatter/Activate()
	var/obj/item/melee/rune_knife/knife = target
	if(QDELETED(knife))
		return
	QDEL_LIST(knife.current_runes)

/obj/item/eldritch_potion
	name = "brew of day and night"
	desc = "Я никогда не должен был видеть этого."
	icon = 'modular_bluemoon/icons/obj/heretic_crucible.dmi'
	lefthand_file = 'modular_bluemoon/icons/obj/heretic_crucible_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/obj/heretic_crucible_righthand.dmi'
	///Typepath to the status effect this is supposed to hold
	var/status_effect

/obj/item/eldritch_potion/attack_self(mob/user)
	. = ..()
	to_chat(user,"<span class='notice'>Вы выпиваете вязкое зелье. Пустой сосуд растворяется в воздухе.</span>")
	effect(user)
	qdel(src)

///The effect of the potion if it has any special one, in general try not to override this and utilize the status_effect var to make custom effects.
/obj/item/eldritch_potion/proc/effect(mob/user)
	if(!iscarbon(user))
		return
	var/mob/living/carbon/carbie = user
	carbie.apply_status_effect(status_effect)

/obj/item/eldritch_potion/crucible_soul
	name = "brew of the crucible soul"
	desc = "Позволяет проходить сквозь стены в течение 15 секунд. Затем вы возвращаетесь туда, где выпили зелье."
	icon_state = "crucible_soul"
	status_effect = /datum/status_effect/crucible_soul

/obj/item/eldritch_potion/duskndawn
	name = "brew of dusk and dawn"
	desc = "Позволяет видеть сквозь стены и предметы в течение 60 секунд."
	icon_state = "clarity"
	status_effect = /datum/status_effect/duskndawn

/obj/item/eldritch_potion/wounded
	name = "brew of the wounded soldier"
	desc = "60 секунд урон вас не замедляет, а раны лечат: каждую секунду умеренная рана снимает 1 единицу урона, тяжёлая - 3, критическая - 6."
	icon_state = "marshal"
	status_effect = /datum/status_effect/marshal

/atom/movable/screen/navigate_arrow
	icon = 'icons/effects/multitool_arrows.dmi'
	icon_state = "navigate_arrow_appear"
	name = "navigate arrow"
	pixel_x = -32
	pixel_y = -32

/atom/movable/screen/navigate_arrow/Destroy()
	if(hud)
		hud.infodisplay -= src
		INVOKE_ASYNC(hud, TYPE_PROC_REF(/datum/hud, show_hud), hud.hud_version)
	return ..()
