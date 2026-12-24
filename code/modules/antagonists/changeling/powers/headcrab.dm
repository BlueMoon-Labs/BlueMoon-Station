/datum/action/changeling/headcrab
	name = "Last Resort"
	desc = "В критический момент мы жертвуем нынешним телом и переселяемся в существо, способное внедрить нашу сущность в нового носителя. Стоимость: 20 ед. химикатов."
	helptext = "Мы получим контроль над маленьким и хрупким существом. Атаковав труп, можно отложить яйцо, которое постепенно вырастет в наше новое тело. Применение заметно окружающим и может вызвать опасную реакцию нашей крови на нагрев."
	button_icon_state = "last_resort"
	chemical_cost = 20
	dna_cost = 1
	loudness = 2
	req_human = TRUE
	gamemode_restriction_type = ANTAG_DYNAMIC

/datum/action/changeling/headcrab/sting_action(mob/user)
	set waitfor = FALSE
	if(tgui_alert(usr, "Мы уверены, что хотим убить себя и создать головного слизня?", null, list("Yes", "No")) != "Yes")
		return
	var/datum/mind/M = user.mind
	var/list/organs = user.getorganszone(BODY_ZONE_HEAD, 1)

	for(var/obj/item/organ/I in organs)
		I.Remove(TRUE)

	explosion(get_turf(user), 0, 0, 2, 0, TRUE)
	for(var/mob/living/carbon/human/H in range(2,user))
		to_chat(H, "<span class='userdanger'>You are blinded by a shower of blood!</span>")
		H.Stun(20)
		H.blur_eyes(20)
		var/obj/item/organ/eyes/eyes = H.getorganslot(ORGAN_SLOT_EYES)
		eyes?.applyOrganDamage(5)
		H.confused += 3
	for(var/mob/living/silicon/S in range(2,user))
		to_chat(S, "<span class='userdanger'>Your sensors are disabled by a shower of blood!</span>")
		S.DefaultCombatKnockdown(60)
	var/turf = get_turf(user)
	user.gib()
	. = TRUE
	sleep(5) // So it's not killed in explosion
	var/mob/living/simple_animal/hostile/headslug/crab = new(turf)
	for(var/obj/item/organ/I in organs)
		I.forceMove(crab)
	crab.origin = M
	if(crab.origin)
		crab.origin.active = 1
		crab.origin.transfer_to(crab)
		to_chat(crab, "<span class='warning'>You burst out of the remains of your former body in a shower of gore!</span>")
