/datum/antagonist/zombie
	name = "Zombie"
	antagpanel_category = "Zombie"
	antag_hud_name = "zombie"
	antag_hud_type = ANTAG_HUD_ZOMBIE
	show_to_ghosts = TRUE
	var/converts_living = FALSE
	var/obj/item/organ/infection/romerol/zombie_organ
	var/zombie_organ_type = /obj/item/organ/infection/romerol
	var/const/intro_text = "Теперь вы зомби!\n\
		Не стремитесь вылечиться, никоим образом не помогайте людям, не являющимся зомби, не причиняйте вреда своим собратьям-зомби и распространяйте болезнь, убивая других.\n\
		Вы - порождение голода и насилия!"

/datum/antagonist/zombie/greet()
	. = ..()
	var/msg = span_userdanger("ВЫ ГОЛОДНЫ!")
	msg += span_redtext("\n"+intro_text)
	to_chat(owner, examine_block(msg))

/datum/antagonist/zombie/farewell()
	. = ..()
	to_chat(owner, span_greenannounce("Вы излечились от вируса зомби!"))

/datum/antagonist/zombie/admin_add(datum/mind/new_owner, mob/admin)
	converts_living = TRUE
	return ..()

/datum/antagonist/zombie/can_be_owned(datum/mind/new_owner)
	if(!..())
		return FALSE
	var/datum/mind/candidate = new_owner || owner
	var/mob/living/carbon/body = candidate?.current
	if(!istype(body) || QDELETED(body) || candidate.has_antag_datum(/datum/antagonist/zombie))
		return FALSE
	var/obj/item/organ/infection/romerol/infection = body.getorganslot(ORGAN_SLOT_ZOMBIE)
	if(infection)
		return istype(infection) && infection.installed_in(body)
	return body.dna?.species?.can_grow_organ(body, ORGAN_SLOT_ZOMBIE, zombie_organ_type)

/datum/antagonist/zombie/apply_innate_effects(mob/living/mob_override)
	var/mob/living/carbon/body = mob_override || owner.current
	if(!istype(body) || QDELETED(body) || body.mind != owner)
		return
	var/obj/item/organ/infection/romerol/infection = body.getorganslot(ORGAN_SLOT_ZOMBIE)
	var/created = !infection
	if(created)
		infection = implant_infection(body, zombie_organ_type)
	if(!istype(infection) || !infection.installed_in(body) || QDELETED(src) || body.mind != owner)
		return
	zombie_organ = infection
	add_antag_hud(antag_hud_type, antag_hud_name, body)
	// При подъёме роль выдаёт уже установленный орган. Повторно лечить тело нельзя.
	if(created && !QDELETED(src) && infection.installed_in(body) && body.mind == owner)
		infection.zombify(body, allow_living = converts_living)

/datum/antagonist/zombie/proc/remove_infection()
	var/obj/item/organ/infection/romerol/infection = zombie_organ
	zombie_organ = null
	var/mob/living/carbon/body = owner?.current
	if(istype(body) && !QDELETED(infection) && body.mind == owner)
		infection.remove_from_host(body)

/datum/antagonist/zombie/admin_remove(mob/user)
	if(!user)
		return
	remove_infection()
	if(!QDELETED(src))
		return ..()

/datum/antagonist/zombie/remove_innate_effects(mob/living/mob_override)
	zombie_organ = null
	remove_antag_hud(antag_hud_type, mob_override || owner.current)

/datum/antagonist/zombie/Destroy()
	zombie_organ = null
	return ..()
