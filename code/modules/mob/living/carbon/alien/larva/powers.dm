/obj/effect/proc_holder/alien/hide
	name = "Hide"
	desc = "Позволяет чужим прятаться под столами или некоторыми предметами. Включается и выключается повторным нажатием."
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
	desc = "Эволюционируйте в высшую касту инопланетян."
	plasma_cost = 0

	action_icon_state = "alien_evolve_larva"

/obj/effect/proc_holder/alien/larva_evolve/fire(mob/living/carbon/alien/user)
	if(!islarva(user))
		return
	var/mob/living/carbon/alien/larva/L = user

	if(L.handcuffed || L.legcuffed) // Cuffing larvas ? Eh ?
		to_chat(user, "<span class='danger'>You cannot evolve when you are cuffed.</span>")
		return

	if(L.amount_grown >= L.max_grown)	//TODO ~Carn
		var/mob/living/carbon/alien/humanoid/new_xeno
		if(IS_XENO_MAID_ROUND)
			to_chat(L, "<span class='name'>You are growing into a beautiful alien! It is time to become a Xeno Maid.</span>")
			to_chat(L, "<span class='info'>On Extended and Dynamic Light, xenomorphs take the form of maids. Maids can maintain the hive and evolve into a Maid Queen if none exists.</span>")
			var/alien_caste = tgui_alert(L, "Пожалуйста, выберите, к какой касте ксеноморфов вы будете принадлежать.", null, list("Maid-Drone"))
			if(user.incapacitated()) //something happened to us while we were choosing.
				return
			if(alien_caste == "Maid-Drone")
				new_xeno = new /mob/living/carbon/alien/humanoid/drone/maid(L.loc)
		else
			to_chat(L, "<span class='name'>You are growing into a beautiful alien! It is time to choose a caste.</span>")
			to_chat(L, "<span class='info'>There are three to choose from:</span>")
			to_chat(L, "<span class='name'>Hunters</span> <span class='info'>are the most agile caste, tasked with hunting for hosts. They are faster than a human and can even pounce, but are not much tougher than a drone.</span>")
			to_chat(L, "<span class='name'>Sentinels</span> <span class='info'>are tasked with protecting the hive. With their ranged spit, invisibility, and high health, they make formidable guardians and acceptable secondhand hunters.</span>")
			to_chat(L, "<span class='name'>Drones</span> <span class='info'>are the weakest and slowest of the castes, but can grow into a praetorian and then queen if no queen exists, and are vital to maintaining a hive with their resin secretion abilities.</span>")
			var/alien_caste = tgui_alert(L, "Пожалуйста, выберите, к какой касте ксеноморфов вы будете принадлежать.", null, list("Hunter", "Sentinel", "Drone"))
			if(user.incapacitated()) //something happened to us while we were choosing.
				return
			switch(alien_caste)
				if("Hunter")
					new_xeno = new /mob/living/carbon/alien/humanoid/hunter(L.loc)
				if("Sentinel")
					new_xeno = new /mob/living/carbon/alien/humanoid/sentinel(L.loc)
				if("Drone")
					new_xeno = new /mob/living/carbon/alien/humanoid/drone(L.loc)

		if(!new_xeno)
			return FALSE
		L.alien_evolve(new_xeno)
		return FALSE
	else
		to_chat(user, "<span class='danger'>You are not fully grown.</span>")
		return FALSE
