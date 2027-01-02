// Okay so basically it was like any other day. I woke up and got dressed in my favorite hoodie with the gray hoodie strings, and my favorite jeans which were a little faded, and I ate breakfast which was lemon flavored cereal in lemon juice. I was supposed to attend classes today, but I remembered the Area 51 raid was going to happen in a few hours and missing 1 day of class can't be the end of the world, can it? https://www.reddit.com/r/copypasta/comments/cdhlvt/i_fucked_an_alien/

/datum/species/mammal/xenochimera
	name = "Xenochimera"
	id = SPECIES_XENOCHIMERA
	mutant_bodyparts = list("mcolor" = "FFFFFF", "mcolor2" = "FFFFFF", "mcolor3" = "FFFFFF", "mam_snouts" = "None", "mam_tail" = "None", "mam_ears" = "None", "deco_wings" = "None",
						"taur" = "None", "horns" = "None", "legs" = "Plantigrade", "meat_type" = "Mammalian", "mam_body_markings" = list()) // BLUEMOON EDIT - добавлено "mam_body_markingss = list()", чтобы могли использовать маркинги
	species_traits = list(MUTCOLORS,EYECOLOR,HAIR,FACEHAIR,LIPS,WINGCOLOR,HAS_FLESH,HAS_BONE)
	brutemod = 1.05
	burnmod =  1.05	 // jokes aside, they kinda remind me of necromorphs, so I decided to balance them a bit. kinda dumb but somewhat tanky.


	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/night_vision/chimera),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
			),
		),
	)
/obj/item/organ/eyes/night_vision/chimera
	name = "chimeric eyes"
	desc = "These eyes seem to have incredible sensitivity to bright light, offset by basic night vision. It seems that they are actively used by their owner. Almost a perfection for combatants, but won't save them from being harmed without proper protection."
	see_in_dark = 8
	flash_protect = -2
	low_light_cutoff = list(5, 15, 10)
	medium_light_cutoff = list(10, 30, 20)
	high_light_cutoff = list(20, 50, 35)

/datum/species/mammal/xenochimera/on_species_gain(mob/living/carbon/human/body, datum/species/old_species, pref_load)
	. = ..()
	if(ishuman(body) && is_active_on(body))
		grant_species_verbs(body, list(/mob/living/carbon/human/proc/reconstitute_form, /mob/living/carbon/human/proc/sonar_ping, /mob/living/carbon/human/proc/tie_hair))

/datum/species/mammal/xenochimera/on_species_loss(mob/living/carbon/human/body, datum/species/new_species, pref_load)
	if(ishuman(body))
		revoke_species_verbs(body)
		var/datum/component/chimera_regeneration/regen = body.GetComponent(/datum/component/chimera_regeneration)
		if(regen && !regen.cooldown_timer && (!istype(new_species, /datum/species/mammal/xenochimera) || regen.hatching))
			qdel(regen)
	return ..()

/datum/species/mammal/xenochimera/spec_life(mob/living/carbon/human/body)
	var/datum/component/chimera_regeneration/regen = body.GetComponent(/datum/component/chimera_regeneration)
	if(regen && !regen.cooldown_timer && !regen.cancel_if_recovered())
		regen.sustain()
		return
	if(!is_active_on(body))
		return
	var/datum/gas_mixture/environment = body.loc?.return_air()
	if(environment && body.calculate_affecting_pressure(environment.return_pressure()) <= 20)
		body.take_overall_damage(LOW_PRESSURE_DAMAGE, 0)
	if(is_active_on(body) && BODYTEMP_NORMAL - body.bodytemperature >= 50)
		body.eye_blurry = max(5, body.eye_blurry)

/datum/species/mammal/xenochimera/proc/is_uninjured(mob/living/carbon/human/body)
	return !(body.getBruteLoss() || body.getFireLoss() || body.getToxLoss() || body.getOxyLoss())

/datum/species/mammal/xenochimera/proc/begin_regeneration(mob/living/carbon/human/body)
	if(!is_active_on(body))
		return
	var/datum/component/chimera_regeneration/regen = body.GetComponent(/datum/component/chimera_regeneration)
	if(regen)
		if(regen.cooldown_timer)
			to_chat(body, span_warning("Вы ещё не готовы к новой реконструкции."))
		else if(regen.ready_to_hatch)
			to_chat(body, span_notice("Восстановление завершено. Можно покинуть оболочку."))
		else
			to_chat(body, span_notice("Реконструкция уже идёт."))
		return
	var/duration = is_uninjured(body) ? 30 : min(900, 120 + 780 / (1 + body.nutrition / 100))
	if(body.stat == DEAD && !body.nutrition)
		duration *= 2
	return body.AddComponent(/datum/component/chimera_regeneration, duration SECONDS)

/mob/living/carbon/human/proc/reconstitute_form()
	set name = "Reconstitute Form"
	set category = "Abilities"

	var/datum/species/mammal/xenochimera/form = dna?.species
	if(!istype(form) || !form.is_active_on(src) || usr != src)
		return
	var/datum/mind/person = mind
	var/was_dead = stat == DEAD
	var/uninjured = form.is_uninjured(src)
	var/prompt = "Полностью перестроить тело? До 15 минут вы не сможете двигаться. Срок зависит от сытости."
	if(was_dead)
		prompt = "Восстановить тело после смерти? Это может занять до 30 минут."
	else if(uninjured)
		prompt = "Восстановить неповреждённое тело? Это займёт 30 секунд."
	if(tgui_alert(src, prompt, "Реконструкция", list("Да", "Нет")) != "Да")
		return
	if(form.is_active_on(src) && mind == person && (stat == DEAD) == was_dead && form.is_uninjured(src) == uninjured)
		form.begin_regeneration(src)

/mob/living/carbon/human/proc/tie_hair()
	set name = "Tie Hair"
	set desc = "Style your hair."
	set category = "IC"

	if(incapacitated())
		to_chat(src, "<span class='warning'>You can't mess with your hair right now!</span>")
		return

	if(hair_style)
		open_live_hair_style_picker(src, src, src, list("hair"), CALLBACK(src, PROC_REF(apply_tied_hair)))

/mob/living/carbon/human/proc/apply_tied_hair(new_style, tab, new_color)
	if(!(/mob/living/carbon/human/proc/tie_hair in verbs))
		return FALSE
	if(incapacitated())
		to_chat(src, span_warning("You can't mess with your hair right now!"))
		return FALSE
	if(hair_style == new_style && (isnull(new_color) || hair_color == new_color))
		to_chat(src, span_notice("You're already using that style."))
		return FALSE
	hair_style = new_style
	regenerate_icons()
	visible_message(span_notice("[src] pauses a moment to style their hair."))
	return TRUE

// Состояние одной реконструкции остаётся у тела при повторном выборе того же вида.
/datum/component/chimera_regeneration
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/started_stat
	var/finish_time
	var/regen_timer
	var/ready_to_hatch = FALSE
	var/hatching = FALSE
	var/cooldown_timer
	var/datum/weakref/added_paralysis
	var/paralysis_until
	var/paralysis_added = 0
	var/static/list/regen_sounds = list(
		'modular_splurt/sound/effects/regen_1.ogg',
		'modular_splurt/sound/effects/regen_2.ogg',
		'modular_splurt/sound/effects/regen_3.ogg',
		'modular_splurt/sound/effects/regen_4.ogg',
		'modular_splurt/sound/effects/regen_5.ogg',
	)

/datum/component/chimera_regeneration/Initialize(duration)
	var/mob/living/carbon/human/body = parent
	if(!istype(body) || !istype(body.dna?.species, /datum/species/mammal/xenochimera) || duration <= 0)
		return COMPONENT_INCOMPATIBLE
	started_stat = body.stat
	finish_time = world.time + duration
	regen_timer = addtimer(CALLBACK(src, PROC_REF(finish)), duration, TIMER_STOPPABLE)

/datum/component/chimera_regeneration/RegisterWithParent()
	var/mob/living/carbon/human/body = parent
	body.throw_alert("regen", /atom/movable/screen/alert/xenochimera/reconstitution)
	to_chat(body, span_notice("Ваше тело начинает восстанавливаться. Вы не сможете двигаться примерно [round((finish_time - world.time) / (1 SECONDS))] сек."))

/datum/component/chimera_regeneration/Destroy(force, silent)
	if(regen_timer)
		deltimer(regen_timer)
		regen_timer = null
	if(cooldown_timer)
		deltimer(cooldown_timer)
		cooldown_timer = null
	else if(!QDELETED(parent) && !isnull(started_stat))
		var/mob/living/carbon/human/body = parent
		remove_verb(body, /mob/living/carbon/human/proc/hatch)
		body.clear_alert("regen")
		body.clear_alert("hatch")
		release_paralysis(body, TRUE)
	added_paralysis = null
	return ..()

/datum/component/chimera_regeneration/proc/cancel_if_recovered()
	var/mob/living/carbon/human/body = parent
	if(hatching || cooldown_timer || QDELETED(body) || isnull(started_stat))
		return FALSE
	if(started_stat == DEAD ? body.stat == DEAD : (started_stat == CONSCIOUS || body.stat != CONSCIOUS))
		return FALSE
	release_paralysis(body, FALSE)
	to_chat(body, span_notice("Ваше тело восстановилось раньше срока. Реконструкция прервана, вы снова можете двигаться."))
	qdel(src)
	return TRUE

/datum/component/chimera_regeneration/proc/sustain()
	var/mob/living/carbon/human/body = parent
	if(hatching || cooldown_timer || QDELETED(body))
		return
	extend_paralysis(body)
	if(!QDELETED(src) && !QDELETED(body) && prob(2))
		playsound(body, pick(regen_sounds), 30)
		body.visible_message(span_danger("По неподвижному телу [body] пробегает судорога."))

// Учитываем только добавленное время. Лекарства могут сократить общий эффект между тиками.
/datum/component/chimera_regeneration/proc/extend_paralysis(mob/living/carbon/human/body)
	var/datum/status_effect/incapacitating/paralyzed/paralysis = body.IsParalyzed()
	if(paralysis && paralysis.duration < 0)
		return
	if(!paralysis || paralysis != added_paralysis?.resolve() || paralysis.duration > paralysis_until)
		paralysis_added = 0
	var/previous_end = max(world.time, paralysis?.duration)
	paralysis = body.Paralyze(100 SECONDS)
	if(paralysis && !QDELETED(src))
		added_paralysis = WEAKREF(paralysis)
		paralysis_until = paralysis.duration
		paralysis_added += max(0, paralysis.duration - previous_end)

/datum/component/chimera_regeneration/proc/release_paralysis(mob/living/carbon/human/body, species_loss)
	var/datum/status_effect/incapacitating/paralyzed/paralysis = body.IsParalyzed()
	if(paralysis && paralysis.duration >= 0)
		if(!species_loss)
			body.SetParalyzed(0)
		else if(paralysis == added_paralysis?.resolve() && paralysis.duration <= paralysis_until && paralysis_added)
			body.SetParalyzed(max(0, paralysis.duration - world.time - paralysis_added))
	added_paralysis = null
	paralysis_until = null
	paralysis_added = 0

/datum/component/chimera_regeneration/proc/finish()
	var/mob/living/carbon/human/body = parent
	if(QDELETED(src) || !regen_timer || QDELETED(body))
		return
	regen_timer = null
	var/datum/species/mammal/xenochimera/form = body.dna?.species
	if(!istype(form) || !form.is_active_on(body))
		qdel(src)
		return
	if(cancel_if_recovered())
		return
	ready_to_hatch = TRUE
	body.clear_alert("regen")
	add_verb(body, /mob/living/carbon/human/proc/hatch)
	body.throw_alert("hatch", /atom/movable/screen/alert/xenochimera/readytohatch)
	if(started_stat == DEAD || body.stat != DEAD || body.nutrition > 0)
		to_chat(body, span_notice("Сознание возвращается. Новое тело готово покинуть старую оболочку."))
	else
		to_chat(body, span_warning("Сознание возвращается, но ваше истощённое тело с трудом приходит в себя."))

/mob/living/carbon/human/proc/hatch()
	set name = "Hatch"
	set category = "Abilities"

	var/datum/component/chimera_regeneration/regen = GetComponent(/datum/component/chimera_regeneration)
	var/datum/species/mammal/xenochimera/form = dna?.species
	if(!istype(form) || !form.is_active_on(src) || !regen?.ready_to_hatch || usr != src)
		return
	var/datum/mind/person = mind
	if(tgui_alert(src, "Покинуть оболочку сейчас? Все вокруг это заметят.", "Реконструкция", list("Да", "Нет")) != "Да")
		return
	if(form.is_active_on(src) && mind == person && !QDELETED(regen) && regen.parent == src)
		regen.hatch()

/datum/component/chimera_regeneration/proc/hatch()
	var/mob/living/carbon/human/body = parent
	var/datum/species/mammal/xenochimera/form = body?.dna?.species
	if(!ready_to_hatch || !istype(form) || !form.is_active_on(body) || cancel_if_recovered())
		return FALSE
	var/was_dead = body.stat == DEAD
	var/uninjured = form.is_uninjured(body)
	ready_to_hatch = FALSE
	hatching = TRUE
	remove_verb(body, /mob/living/carbon/human/proc/hatch)
	body.clear_alert("hatch")
	if(was_dead && body.nutrition > 0)
		body.adjust_nutrition(-body.nutrition * 0.25)
		if(QDELETED(src) || !form.is_active_on(body))
			return FALSE
	var/old_nutrition = body.nutrition
	body.revive(full_heal = TRUE)
	// Сигнал возрождения может заменить вид или удалить тело до окончания лечения.
	if(QDELETED(src) || !form.is_active_on(body))
		return FALSE
	if(body.stat == DEAD)
		hatching = FALSE
		ready_to_hatch = TRUE
		add_verb(body, /mob/living/carbon/human/proc/hatch)
		body.throw_alert("hatch", /atom/movable/screen/alert/xenochimera/readytohatch)
		return FALSE
	body.cure_husk()
	if(QDELETED(src) || !form.is_active_on(body))
		return FALSE
	for(var/obj/item/organ/organ as anything in body.internal_organs.Copy())
		if(QDELETED(src) || !form.is_active_on(body))
			return FALSE
		if(organ.installed_in(body) && !(organ.organ_flags & ORGAN_SYNTHETIC))
			organ.setOrganDamage(organ.maxHealth * 0.2)
	if(QDELETED(src) || !form.is_active_on(body))
		return FALSE
	body.set_nutrition(old_nutrition * (uninjured ? 0.9 : 0.5))
	if(QDELETED(src) || !form.is_active_on(body))
		return FALSE
	if(!uninjured)
		for(var/obj/item/item in body.contents.Copy())
			if(QDELETED(src) || !form.is_active_on(body))
				return FALSE
			if(!QDELETED(item) && item.loc == body)
				body.dropItemToGround(item, TRUE)
		if(QDELETED(src) || !form.is_active_on(body))
			return FALSE
		new /obj/effect/gibspawner/human(get_turf(body), body)
	if(QDELETED(src) || !form.is_active_on(body))
		return FALSE
	release_paralysis(body, FALSE)
	if(QDELETED(src) || !form.is_active_on(body))
		return FALSE
	hatching = FALSE
	started_stat = null
	// Откат остаётся на этом теле, даже если персонаж на время сменил вид.
	cooldown_timer = QDEL_IN_STOPPABLE(src, 10 MINUTES)
	body.visible_message(span_warning("[body] вырывается из старой оболочки и встаёт на ноги."), span_notice("Вы покидаете старую оболочку в новом теле."))
	return TRUE

/atom/movable/screen/alert/xenochimera/reconstitution
	name = "Reconstructing Form"
	desc = "Ваше тело восстанавливается. Нажмите, чтобы узнать оставшееся время."
	icon_state = "regenerating"

/atom/movable/screen/alert/xenochimera/reconstitution/Click()
	if(!ishuman(usr))
		return
	var/mob/living/carbon/human/body = usr
	var/datum/component/chimera_regeneration/regen = body.GetComponent(/datum/component/chimera_regeneration)
	if(regen?.regen_timer && body.alerts["regen"] == src)
		to_chat(body, span_notice("До завершения реконструкции осталось [max(0, round((regen.finish_time - world.time) / (1 SECONDS)))] сек."))

/atom/movable/screen/alert/xenochimera/readytohatch
	name = "Ready to Hatch"
	desc = "Ваше тело восстановилось. Нажмите, чтобы покинуть оболочку."
	icon_state = "hatch_ready"

/atom/movable/screen/alert/xenochimera/readytohatch/Click()
	if(!ishuman(usr))
		return
	var/mob/living/carbon/human/body = usr
	if(body.alerts["hatch"] == src)
		body.hatch()

