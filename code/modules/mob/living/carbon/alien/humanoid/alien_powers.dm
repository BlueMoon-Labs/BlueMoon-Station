/*NOTES:
These are general powers. Specific powers are stored under the appropriate alien creature type.
*/

/*Alien spit now works like a taser shot. It won't home in on the target but will act the same once it does hit.
Doesn't work on other aliens/AI.*/


/obj/effect/proc_holder/alien
	name = "Alien Power"
	panel = "Alien"
	var/plasma_cost = 0
	var/check_turf = FALSE
	has_action = TRUE
	base_action = /datum/action/spell_action/alien
	action_icon = 'icons/mob/actions/actions_xeno.dmi'
	action_icon_state = "spell_default"
	action_background_icon_state = "bg_alien"

/obj/effect/proc_holder/alien/Trigger(mob/living/carbon/user, skip_cost_check = FALSE)
	if(!istype(user))
		return TRUE
	if(skip_cost_check || cost_check(check_turf,user))
		if(fire(user) && user) // Second check to prevent runtimes when evolving
			user.adjustPlasma(-plasma_cost)
	return TRUE

/obj/effect/proc_holder/alien/on_gain(mob/living/carbon/user)
	return

/obj/effect/proc_holder/alien/on_lose(mob/living/carbon/user)
	return

/obj/effect/proc_holder/alien/fire(mob/living/carbon/user)
	return TRUE

/obj/effect/proc_holder/alien/get_panel_text()
	. = ..()
	if(plasma_cost > 0)
		return "[plasma_cost]"

/obj/effect/proc_holder/alien/proc/cost_check(check_turf = FALSE, mob/living/carbon/user, silent = FALSE)
	if(!user || QDELETED(user))
		return FALSE
	if(user.stat)
		if(!silent)
			to_chat(user, "<span class='noticealien'>You must be conscious to do this.</span>")
		return FALSE
	if(user.getPlasma() < plasma_cost)
		if(!silent)
			to_chat(user, "<span class='noticealien'>Not enough plasma stored.</span>")
		return FALSE
	if(check_turf && (!isturf(user.loc) || isspaceturf(user.loc)))
		if(!silent)
			to_chat(user, "<span class='noticealien'>Bad place for a garden!</span>")
		return FALSE
	return TRUE

/obj/effect/proc_holder/alien/proc/check_vent_block(mob/living/user)
	var/obj/machinery/atmospherics/components/unary/atmos_thing = locate() in user.loc
	if(atmos_thing)
		var/rusure = tgui_alert(user, "Яйца и смоляные постройки здесь перекроют доступ к [atmos_thing]. Продолжить?", "Перекрытие атмосферного оборудования", list("Yes", "No"))
		if(rusure != "Yes")
			return FALSE
	return TRUE

/obj/effect/proc_holder/alien/plant
	name = "Plant Weeds"
	desc = "Высаживает сорняки чужих, распространяющие смолу, которая исцеляет любого чужого. Эти сорняки также ускоряют восстановление плазмы. Стоит 50 плазмы."
	plasma_cost = 50
	check_turf = TRUE
	action_icon_state = "alien_plant"

/obj/effect/proc_holder/alien/plant/fire(mob/living/carbon/user)
	if(locate(/obj/structure/alien/weeds/node) in get_turf(user))
		to_chat(user, "There's already a weed node here.")
		return FALSE
	user.visible_message("<span class='alertalien'>[user] has planted some alien weeds!</span>")
	new/obj/structure/alien/weeds/node(user.loc)
	return TRUE

/obj/effect/proc_holder/alien/whisper
	name = "Whisper"
	desc = "Пошепните кому-нибудь через коллективный разум. Стоит 10 Плазмы."
	plasma_cost = 10
	action_icon_state = "alien_whisper"

/obj/effect/proc_holder/alien/whisper/fire(mob/living/carbon/user)
	var/list/options = list()
	for(var/mob/living/Ms in oview(user))
		options += Ms
	var/list/mob_options = list()
	for(var/mob/option in options)
		mob_options += option
	var/mob/living/M = tgui_input_list(usr, "Выберите, кому шепнуть:", "Получатель шёпота", mob_options, null)
	if(!M)
		return FALSE
	if(M.anti_magic_check(FALSE, FALSE, TRUE, 0))
		to_chat(user, "<span class='noticealien'>As you try to communicate with [M], you're suddenly stopped by a vision of a massive tinfoil wall that streches beyond visible range. It seems you've been foiled.</span>")
		return FALSE
	var/msg = sanitize(tgui_input_text(usr, "Сообщение:", "Шёпот ксеноморфа", trim_input = FALSE))
	if(msg)
		if(M.anti_magic_check(FALSE, FALSE, TRUE, 0))
			to_chat(user, "<span class='notice'>As you try to communicate with [M], you're suddenly stopped by a vision of a massive tinfoil wall that streches beyond visible range. It seems you've been foiled.</span>")
			return
		log_directed_talk(user, M, msg, LOG_SAY, tag="alien whisper")
		to_chat(M, "<span class='noticealien'>You hear a strange, alien voice in your head...</span>[msg]")
		to_chat(user, "<span class='noticealien'>You said: \"[msg]\" to [M]</span>")
		for(var/ded in GLOB.dead_mob_list)
			if(!isobserver(ded) || !antag_training_observer_hears(ded, user))
				continue
			var/follow_link_user = FOLLOW_LINK(ded, user)
			var/follow_link_whispee = FOLLOW_LINK(ded, M)
			to_chat(ded, "[follow_link_user] <span class='name'>[user]</span> <span class='alertalien'>Alien Whisper --> </span> [follow_link_whispee] <span class='name'>[M]</span> <span class='noticealien'>[msg]</span>")
	else
		return FALSE
	return TRUE

/obj/effect/proc_holder/alien/transfer
	name = "Transfer Plasma"
	desc = "Перенесите плазму другому инопланетянину."
	plasma_cost = 0
	action_icon_state = "alien_transfer"

/obj/effect/proc_holder/alien/transfer/fire(mob/living/carbon/user)
	var/list/mob/living/carbon/aliens_around = list()
	for(var/mob/living/carbon/A  in oview(user))
		if(A.getorgan(/obj/item/organ/alien/plasmavessel))
			aliens_around.Add(A)
	var/list/mob_options = list()
	for(var/mob/option in aliens_around)
		mob_options += option
	var/mob/living/carbon/M = tgui_input_list(usr, "Выберите получателя плазмы:", "Передача плазмы", mob_options, null)
	if(!M)
		return FALSE
	var/amount = tgui_input_number(usr, "Количество:", "Передача плазмы: [M]")
	if (amount)
		amount = min(abs(round(amount)), user.getPlasma())
		if (get_dist(user,M) <= 1)
			M.adjustPlasma(amount)
			user.adjustPlasma(-amount)
			to_chat(M, "<span class='noticealien'>[user] has transferred [amount] plasma to you.</span>")
			to_chat(user, "<span class='noticealien'>You transfer [amount] plasma to [M]</span>")
		else
			to_chat(user, "<span class='noticealien'>You need to be closer!</span>")
	return

/obj/effect/proc_holder/alien/acid
	name = "Corrosive Acid"
	desc = "Облейте объект кислотой, разрушив его с течением времени. Стоит 200 Плазмы."
	plasma_cost = 200
	action_icon_state = "alien_acid"

/obj/effect/proc_holder/alien/acid/on_gain(mob/living/carbon/user)
	add_verb(user, /mob/living/carbon/proc/corrosive_acid)

/obj/effect/proc_holder/alien/acid/on_lose(mob/living/carbon/user)
	remove_verb(user, /mob/living/carbon/proc/corrosive_acid)

/obj/effect/proc_holder/alien/acid/proc/corrode(atom/target,mob/living/carbon/user = usr)
	if(target in oview(1,user))
		if(target.acid_act(200, 100))
			user.visible_message("<span class='alertalien'>[user] vomits globs of vile stuff all over [target]. It begins to sizzle and melt under the bubbling mess of acid!</span>")
			return TRUE
		else
			to_chat(user, "<span class='noticealien'>You cannot dissolve this object.</span>")


			return FALSE
	else
		to_chat(src, "<span class='noticealien'>[target] is too far away.</span>")
		return FALSE


/obj/effect/proc_holder/alien/acid/fire(mob/living/carbon/alien/user)
	var/list/dissolve_options = list()
	for(var/atom/option in oview(1, user))
		if(isobj(option) || isturf(option))
			dissolve_options += option
	var/O = tgui_input_list(usr, "Выберите, что растворить:", "Растворение", dissolve_options, null)
	if(!O || user.incapacitated())
		return FALSE
	else
		return corrode(O,user)

/mob/living/carbon/proc/corrosive_acid(O as obj|turf in oview(1)) // right click menu verb ugh
	set name = "Corrosive Acid"

	if(!iscarbon(usr))
		return
	var/mob/living/carbon/user = usr
	var/obj/effect/proc_holder/alien/acid/A = locate() in user.abilities
	if(!A)
		return
	if(user.getPlasma() > A.plasma_cost && A.corrode(O))
		user.adjustPlasma(-A.plasma_cost)

//BLUEMOON EDIT START
/obj/effect/proc_holder/alien/set_genital
	name = "Set genital"
	desc = "Пробуждает в вашем ксеноморфском организме мужское, или женское начало. Или оба сразу."
	active = TRUE
	action_icon_state = "set_genital"
	var/list/genitals = list(
		"Член" = 		new /obj/item/organ/genital/penis,
		"Семенники" =	new /obj/item/organ/genital/testicles,
		"Вагина" = 		new /obj/item/organ/genital/vagina,
		"Матка" = 		new /obj/item/organ/genital/womb
	)

/obj/effect/proc_holder/alien/set_genital/fire(mob/living/carbon/user)
	if(active)
		var/genital = tgui_input_list(usr, "Выберите тип гениталий", "Выбор гениталий", genitals)
		if(isnull(genital))
			return FALSE
		var/obj/item/organ/genital/genital_path = genitals[genital]
		if(!user.internal_organs.Find(genital_path)) //Позволяет убрать генеталии, если они уже есть
			genital_path.Insert(usr)
			genital_path.shape = "knotted"
			if(genital_path == /obj/item/organ/genital/womb) //Было бы странно, если бы появление/убирание матки было видно визуально
				to_chat(user,"<span class='lewd'>Вы ощущаете, как ваше лоно обретает матку</span>") //Но самому юзеру можно об этом сказать
				return
			to_chat(user,"<span class='lewd'>У вас между ног вырастает[genital]</span>")
			user.visible_message("<span class='danger'>У [usr] между ног вырастает [genital]!</span>")
			if(genital == "Член")
				var/obj/item/organ/genital/penis/P = user.getorganslot(ORGAN_SLOT_PENIS)
				P.max_length = 120
				var/size = tgui_input_number(user, "Введите желаемый размер полового органа в пределах([P.min_length]-[P.max_length])", "Параметры члена")
				if(size == null)
					return
				if(size >= P.max_length)
					size = P.max_length
				P.length = size
				var/diameter = tgui_input_number(user, "Введите желаемый диаметр полового органа в пределах ([COCK_DIAMETER_RATIO_DEF]-2)", "Параметры члена")
				if(diameter == null && diameter <= COCK_DIAMETER_RATIO_DEF)
					diameter = COCK_DIAMETER_RATIO_DEF
				if(diameter >= 2)
					diameter = 2
				P.diameter = diameter
				P.update()
		else
			genital_path.Remove(usr)//Убирается вот тут
			if(genital_path == /obj/item/organ/genital/womb)
				to_chat(user,"<span class='lewd'>Ваша матка сокращается, прекращая выполнять свои функции</span>")
				return
			to_chat(user,"<span class='lewd'>[genital] пропадает, всасываясь обратно вглубь вашего гибкого тела</span>")
			user.visible_message("<span class='danger'>У [usr] [genital] исчезает куда-то внутрь, больше не представляя угрозы</span>")
//BLUEMOON EDIT END
/obj/effect/proc_holder/alien/neurotoxin
	name = "Spit Neurotoxin"
	desc = "Активирует ваши нейротоксиновые железы. Вы можете стрелять парализующими выстрелами. Каждый выстрел стоит 50 Плазмы."
	action_icon_state = "alien_neurotoxin_0"
	active = FALSE

/obj/effect/proc_holder/alien/neurotoxin/fire(mob/living/carbon/user)
	var/message
	if(active)
		message = "<span class='notice'>You empty your neurotoxin gland.</span>"
		remove_ranged_ability(message)
	else
		message = "<span class='notice'>You prepare your neurotoxin gland. <B>Left-click to fire at a target!</B></span>"
		add_ranged_ability(user, message, TRUE)

/obj/effect/proc_holder/alien/neurotoxin/update_icon()
	. = ..()
	if(action)
		action.button_icon_state = "alien_neurotoxin_[active]"
		action.UpdateButtons()

/obj/effect/proc_holder/alien/neurotoxin/InterceptClickOn(mob/living/caller, params, atom/target)
	if(..())
		return
	var/p_cost = 50
	if(!iscarbon(ranged_ability_user) || ranged_ability_user.lying || ranged_ability_user.stat)
		remove_ranged_ability()
		return

	var/mob/living/carbon/user = ranged_ability_user

	if(!user.CheckActionCooldown(CLICK_CD_CLICK_ABILITY)) // BLUEMOON ADD - проверка задержки перед плевком
		return TRUE
	if(user.getPlasma() < p_cost)
		to_chat(user, "<span class='warning'>You need at least [p_cost] plasma to spit.</span>")
		remove_ranged_ability()
		return

	var/turf/T = user.loc
	var/turf/U = get_step(user, user.dir) // Get the tile infront of the move, based on their direction
	if(!isturf(U) || !isturf(T))
		return FALSE
	user.DelayNextAction(CLICK_CD_CLICK_ABILITY)// BLUEMOON ADD - задержка перед новым плевком
	user.visible_message("<span class='danger'>[user] spits neurotoxin!", "<span class='alertalien'>You spit neurotoxin.</span>")
	var/obj/item/projectile/bullet/neurotoxin/A = new /obj/item/projectile/bullet/neurotoxin(user.loc)
	A.preparePixelProjectile(target, user, params)
	A.fire()
	user.newtonian_move(get_dir(U, T))
	user.adjustPlasma(-p_cost)

	return TRUE

/obj/effect/proc_holder/alien/neurotoxin/on_lose(mob/living/carbon/user)
	remove_ranged_ability()

/obj/effect/proc_holder/alien/neurotoxin/add_ranged_ability(mob/living/user,msg,forced)
	..()
	if(isalienadult(user))
		var/mob/living/carbon/alien/humanoid/A = user
		A.drooling = 1
		A.update_icons()

/obj/effect/proc_holder/alien/neurotoxin/remove_ranged_ability(msg)
	if(isalienadult(ranged_ability_user))
		var/mob/living/carbon/alien/humanoid/A = ranged_ability_user
		A.drooling = 0
		A.update_icons()
	..()

/obj/effect/proc_holder/alien/resin
	name = "Secrete Resin"
	desc = "Выделяет прочную податливую смолу. Стоит 55 плазмы."
	plasma_cost = 55
	check_turf = TRUE
	var/list/structures = list(
		"resin wall" = /obj/structure/alien/resin/wall,
		"resin membrane" = /obj/structure/alien/resin/membrane,
		"resin nest" = /obj/structure/bed/nest)

	action_icon_state = "alien_resin"

/obj/effect/proc_holder/alien/resin/fire(mob/living/carbon/user)
	if(locate(/obj/structure/alien/resin) in user.loc)
		to_chat(user, "<span class='danger'>There is already a resin structure there.</span>")
		return FALSE

	if(!check_vent_block(user))
		return FALSE

	var/choice = tgui_input_list(usr, "Выберите, что слепить.", "Постройки из смолы", structures)
	if(!choice)
		return FALSE
	if (!cost_check(check_turf,user))
		return FALSE
	to_chat(user, "<span class='notice'>You shape a [choice].</span>")
	user.visible_message("<span class='notice'>[user] vomits up a thick purple substance and begins to shape it.</span>")

	choice = structures[choice]
	new choice(user.loc)
	return TRUE

/obj/effect/proc_holder/alien/regurgitate
	name = "Regurgitate"
	desc = "Опорожняет содержимое желудка."
	plasma_cost = 0
	action_icon_state = "alien_barf"

/obj/effect/proc_holder/alien/regurgitate/fire(mob/living/carbon/user)
	if(user.stomach_contents.len)
		for(var/atom/movable/A in user.stomach_contents.Copy())
			user.remove_from_stomach(A)
			A.forceMove(user.drop_location())
			if(isliving(A))
				var/mob/M = A
				M.reset_perspective()
		user.visible_message("<span class='alertealien'>[user] hurls out the contents of their stomach!</span>")
	return

/obj/effect/proc_holder/alien/sneak
	name = "Sneak"
	desc = "Сливайтесь с тенями, чтобы преследовать свою добычу."
	active = 0

	action_icon_state = "alien_sneak"

/obj/effect/proc_holder/alien/sneak/fire(mob/living/carbon/alien/humanoid/user)
	if(!active)
		user.alpha = 75 //Still easy to see in lit areas with bright tiles, almost invisible on resin.
		user.sneaking = 1
		active = 1
		to_chat(user, "<span class='noticealien'>You blend into the shadows...</span>")
	else
		user.alpha = initial(user.alpha)
		user.sneaking = 0
		active = 0
		to_chat(user, "<span class='noticealien'>You reveal yourself!</span>")


/mob/living/carbon/proc/getPlasma()
	var/obj/item/organ/alien/plasmavessel/vessel = getorgan(/obj/item/organ/alien/plasmavessel)
	if(!vessel)
		return FALSE
	return vessel.storedPlasma


/mob/living/carbon/proc/adjustPlasma(amount)
	var/obj/item/organ/alien/plasmavessel/vessel = getorgan(/obj/item/organ/alien/plasmavessel)
	if(!vessel)
		return FALSE
	vessel.storedPlasma = max(vessel.storedPlasma + amount,0)
	vessel.storedPlasma = min(vessel.storedPlasma, vessel.max_plasma) //upper limit of max_plasma, lower limit of 0
	for(var/X in abilities)
		var/obj/effect/proc_holder/alien/APH = X
		if(!APH)
			continue
		if(APH.has_action && APH.action)
			APH.action.UpdateButtons()
	return TRUE

/mob/living/carbon/alien/adjustPlasma(amount)
	. = ..()
	updatePlasmaDisplay()

/mob/living/carbon/proc/usePlasma(amount)
	if(getPlasma() >= amount)
		adjustPlasma(-amount)
		return TRUE

	return FALSE
