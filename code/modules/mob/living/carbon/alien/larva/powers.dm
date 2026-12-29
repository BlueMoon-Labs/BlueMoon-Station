/obj/effect/proc_holder/alien/hide
	name = "Hide"
	desc = "Allows aliens to hide beneath tables or certain items. Toggled on or off."
	plasma_cost = 0

	action_icon_state = "alien_hide"

/obj/effect/proc_holder/alien/hide/fire(mob/living/carbon/alien/user)
	if(user.stat != CONSCIOUS)
		return

	if (user.layer != ABOVE_NORMAL_TURF_LAYER)
		user.layer = ABOVE_NORMAL_TURF_LAYER
		user.visible_message("<span class='name'>[user] scurries to the ground!</span>", \
						"<span class='noticealien'>You are now hiding.</span>")
	else
		user.layer = MOB_LAYER
		user.visible_message("[user] slowly peeks up from the ground...", \
					"<span class='noticealien'>You stop hiding.</span>")
	return TRUE


/obj/effect/proc_holder/alien/larva_evolve
	name = "Evolve"
	desc = "Evolve into a higher alien caste."
	plasma_cost = 0

	action_icon_state = "alien_evolve_larva"

/obj/effect/proc_holder/alien/larva_evolve/fire(mob/living/carbon/alien/user)
	var/mob/living/carbon/alien/larva/larva = user
	if(!istype(larva) || !granted_to(larva))
		return FALSE
	if(larva.handcuffed || larva.legcuffed)
		to_chat(larva, span_danger("Вы не можете эволюционировать в оковах."))
		return FALSE
	if(larva.amount_grown < larva.max_grown)
		to_chat(larva, span_danger("Вы ещё не выросли."))
		return FALSE
	var/datum/mind/person = larva.mind
	var/previous_key = larva.key
	var/list/choices
	if(IS_XENO_MAID_ROUND)
		to_chat(larva, span_info("В этом раунде вам доступна каста горничной. Она обустраивает улей и может стать королевой, если в улье её нет."))
		choices = list("Горничная" = /mob/living/carbon/alien/humanoid/drone/maid)
	else
		to_chat(larva, span_info("Охотник быстр и прыгает на добычу. Часовой защищает улей, маскируется и стреляет нейротоксином. Дрон строит из смолы и может стать преторианцем, а затем королевой."))
		choices = list("Охотник" = /mob/living/carbon/alien/humanoid/hunter, "Часовой" = /mob/living/carbon/alien/humanoid/sentinel, "Дрон" = /mob/living/carbon/alien/humanoid/drone)
	var/selection = tgui_alert(larva, "Выберите свою касту.", "Эволюция", choices)
	if(!selection || !choices[selection] || !can_mature(larva, person, previous_key))
		return FALSE
	return !!larva.alien_evolve(choices[selection], CALLBACK(src, PROC_REF(can_mature), larva, person, previous_key))

/obj/effect/proc_holder/alien/larva_evolve/proc/can_mature(mob/living/carbon/alien/larva/larva, datum/mind/person, previous_key)
	return granted_to(larva) && larva.mind == person && larva.key == previous_key && !larva.handcuffed && !larva.legcuffed \
		&& larva.amount_grown >= larva.max_grown && !larva.incapacitated()
