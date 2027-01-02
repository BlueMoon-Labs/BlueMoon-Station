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

/obj/effect/proc_holder/alien/proc/granted_to(mob/living/carbon/user)
	return !QDELETED(src) && !QDELETED(user) && (src in user.abilities) && (!has_action || action?.owner == user)

/obj/effect/proc_holder/alien/Trigger(mob/living/carbon/user, skip_cost_check = FALSE)
	if(!istype(user) || !granted_to(user))
		return FALSE
	if(skip_cost_check || cost_check(check_turf, user))
		fire(user)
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
	if(!granted_to(user))
		return FALSE
	if(user.stat)
		if(!silent)
			to_chat(user, "<span class='noticealien'>You must be conscious to do this.</span>")
		return FALSE
	if(plasma_cost && user.getPlasma() < plasma_cost)
		if(!silent)
			to_chat(user, "<span class='noticealien'>Not enough plasma stored.</span>")
		return FALSE
	if(check_turf && (!isturf(user.loc) || isspaceturf(user.loc)))
		if(!silent)
			to_chat(user, "<span class='noticealien'>Bad place for a garden!</span>")
		return FALSE
	return granted_to(user)

// Списываем непосредственно перед эффектом, после всех меню и согласований.
/obj/effect/proc_holder/alien/proc/pay_cost(mob/living/carbon/user)
	if(!granted_to(user) || user.stat != CONSCIOUS)
		return FALSE
	if(!plasma_cost)
		return TRUE
	var/datum/body_store/plasma/storage = user.plasma_storage()
	return storage && granted_to(user) && storage.adjust(user, -plasma_cost, TRUE)

/obj/effect/proc_holder/alien/proc/can_lead_hive(mob/living/carbon/alien/user, silent = FALSE)
	if(!granted_to(user))
		return FALSE
	var/capabilities = SEND_SIGNAL(user, COMSIG_LIVING_XENO_CAPABILITIES)
	if(!(capabilities & XENO_HIVE_NODE))
		if(!silent)
			to_chat(user, span_danger("Без связи с ульем вы не сможете его возглавить!"))
		return FALSE
	if(capabilities & XENO_HIVE_DISCONNECTED)
		if(!silent)
			to_chat(user, span_danger("Вы ещё не оправились после гибели королевы."))
		return FALSE
	return cost_check(check_turf, user, silent)

/obj/effect/proc_holder/alien/proc/check_vent_block(mob/living/user)
	var/obj/machinery/atmospherics/components/unary/atmos_thing = locate() in user.loc
	if(atmos_thing)
		var/rusure = tgui_alert(user, "Яйца и смоляные постройки здесь перекроют доступ к [atmos_thing]. Продолжить?", "Перекрытие атмосферного оборудования", list("Yes", "No"))
		if(rusure != "Yes")
			return FALSE
	return TRUE

/obj/effect/proc_holder/alien/plant
	name = "Plant Weeds"
	desc = "Plants Alien weeds which spread resin which heals any alien. These weeds also regenerate plasma faster. Costs 50 Plasma."
	plasma_cost = 50
	check_turf = TRUE
	action_icon_state = "alien_plant"

/obj/effect/proc_holder/alien/plant/fire(mob/living/carbon/user)
	if(locate(/obj/structure/alien/weeds/node) in get_turf(user))
		to_chat(user, "There's already a weed node here.")
		return FALSE
	if(!pay_cost(user))
		return FALSE
	user.visible_message(span_alertalien("[user] сажает инопланетную поросль!"))
	new/obj/structure/alien/weeds/node(user.loc)
	return TRUE

/obj/effect/proc_holder/alien/whisper
	name = "Whisper"
	desc = "Whisper to someone through the hivemind. Costs 10 Plasma."
	plasma_cost = 10
	action_icon_state = "alien_whisper"

/obj/effect/proc_holder/alien/whisper/fire(mob/living/carbon/user)
	var/list/mob_options = list()
	for(var/mob/living/recipient in oview(user))
		if(recipient.training_origin == user.training_origin)
			mob_options += recipient
	var/mob/living/M = tgui_input_list(user, "Выберите получателя шёпота.", "Получатель шёпота", mob_options, null)
	if(QDELETED(M) || !(M in mob_options) || !cost_check(check_turf, user) || M.training_origin != user.training_origin)
		return FALSE
	if(M.anti_magic_check(FALSE, FALSE, TRUE, 0))
		to_chat(user, "<span class='noticealien'>As you try to communicate with [M], you're suddenly stopped by a vision of a massive tinfoil wall that streches beyond visible range. It seems you've been foiled.</span>")
		return FALSE
	var/msg = sanitize(tgui_input_text(user, "Сообщение", "Шёпот ксеноморфа", trim_input = FALSE))
	if(msg && !QDELETED(M) && cost_check(check_turf, user) && M.training_origin == user.training_origin)
		if(M.anti_magic_check(FALSE, FALSE, TRUE, 0))
			to_chat(user, "<span class='notice'>As you try to communicate with [M], you're suddenly stopped by a vision of a massive tinfoil wall that streches beyond visible range. It seems you've been foiled.</span>")
			return
		if(QDELETED(M) || !granted_to(user) || M.training_origin != user.training_origin || !pay_cost(user))
			return FALSE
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
	desc = "Transfer Plasma to another alien."
	plasma_cost = 0
	action_icon_state = "alien_transfer"

/obj/effect/proc_holder/alien/transfer/fire(mob/living/carbon/user)
	var/datum/body_store/plasma/source = user.plasma_storage()
	if(!source || !granted_to(user))
		return FALSE
	var/list/targets = list()
	for(var/mob/living/carbon/candidate in oview(user))
		if(candidate.training_origin != user.training_origin)
			continue
		var/datum/body_store/plasma/storage = candidate.plasma_storage()
		if(storage)
			targets[candidate] = storage
	var/mob/living/carbon/recipient = tgui_input_list(user, "Выберите получателя плазмы.", "Передача плазмы", targets)
	if(QDELETED(recipient) || !targets[recipient] || !granted_to(user) || !source.connected_to(user))
		return FALSE
	var/requested = tgui_input_number(user, "Сколько плазмы передать?", "Передача плазмы для [recipient]")
	if(!isnum(requested) || !requested || QDELETED(recipient) || !granted_to(user) || !cost_check(check_turf, user))
		return FALSE
	var/datum/body_store/plasma/destination = targets[recipient]
	if(user.plasma_storage() != source || recipient.plasma_storage() != destination || !granted_to(user) || QDELETED(recipient))
		return FALSE
	if(user.training_origin != recipient.training_origin || !user.Adjacent(recipient))
		to_chat(user, span_noticealien("Подойдите ближе к получателю."))
		return FALSE
	var/moved = source.transfer(user, recipient, destination, abs(round(requested)))
	if(!moved)
		return FALSE
	to_chat(recipient, span_noticealien("[user] передаёт вам [moved] ед. плазмы."))
	to_chat(user, span_noticealien("Вы передаёте [moved] ед. плазмы [recipient]."))
	return TRUE

/obj/effect/proc_holder/alien/acid
	name = "Corrosive Acid"
	desc = "Drench an object in acid, destroying it over time. Costs 200 Plasma."
	plasma_cost = 200
	action_icon_state = "alien_acid"

/obj/effect/proc_holder/alien/acid/on_gain(mob/living/carbon/user)
	add_verb(user, /mob/living/carbon/proc/corrosive_acid)

/obj/effect/proc_holder/alien/acid/on_lose(mob/living/carbon/user)
	remove_verb(user, /mob/living/carbon/proc/corrosive_acid)

/obj/effect/proc_holder/alien/acid/proc/corrode(atom/target, mob/living/carbon/user)
	if(!granted_to(user) || QDELETED(target) || !(target in oview(1, user)))
		return FALSE
	var/datum/body_store/plasma/payment = user.plasma_storage()
	var/cost = plasma_cost
	if(!payment || !granted_to(user) || QDELETED(target) || !payment.reserve(user, cost))
		return FALSE
	. = target.acid_act(200, 100)
	if(!QDELETED(payment))
		payment.settle(cost, .)
	if(QDELETED(user))
		return
	if(.)
		user.visible_message(span_alertalien("[user] извергает едкую кислоту. Раздаётся шипение!"))
	else
		to_chat(user, span_noticealien("Растворить эту цель не получится."))

/obj/effect/proc_holder/alien/acid/fire(mob/living/carbon/user)
	var/list/dissolve_options = list()
	for(var/atom/option in oview(1, user))
		if(isobj(option) || isturf(option))
			dissolve_options += option
	var/atom/O = tgui_input_list(user, "Выберите, что растворить.", "Растворение", dissolve_options, null)
	if(QDELETED(O) || !(O in dissolve_options) || !cost_check(check_turf, user) || user.incapacitated())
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
	if(user.getPlasma() > A.plasma_cost)
		A.corrode(O, user)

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
	desc = "Activates your Neurotoxin glands. You can shoot paralyzing shots. Each shot costs 50 Plasma."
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
	if(!isturf(U) || !isturf(T) || !granted_to(user) || !user.usePlasma(p_cost))
		return FALSE
	user.DelayNextAction(CLICK_CD_CLICK_ABILITY)// BLUEMOON ADD - задержка перед новым плевком
	user.visible_message("<span class='danger'>[user] spits neurotoxin!", "<span class='alertalien'>You spit neurotoxin.</span>")
	var/obj/item/projectile/bullet/neurotoxin/A = new /obj/item/projectile/bullet/neurotoxin(user.loc)
	A.preparePixelProjectile(target, user, params)
	A.fire()
	user.newtonian_move(get_dir(U, T))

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
	desc = "Secrete tough malleable resin. Costs 55 Plasma."
	plasma_cost = 55
	check_turf = TRUE
	var/busy = FALSE
	var/build_time = 0
	var/build_prompt = "Выберите, что слепить."
	var/list/structures = list(
		"resin wall" = /obj/structure/alien/resin/wall,
		"resin membrane" = /obj/structure/alien/resin/membrane,
		"resin nest" = /obj/structure/bed/nest)

	action_icon_state = "alien_resin"

/obj/effect/proc_holder/alien/resin/fire(mob/living/carbon/user)
	if(locate(/obj/structure/alien/resin) in user.loc)
		to_chat(user, span_danger("Здесь уже есть постройка из смолы."))
		return FALSE
	var/turf/site = user.loc
	if(!istype(site) || busy || !check_vent_block(user) || !can_shape(user, site))
		return FALSE
	var/choice = tgui_input_list(user, build_prompt, "Постройки из смолы", structures)
	if(!choice || QDELETED(src) || busy || !structures[choice] || !can_shape(user, site))
		return FALSE
	if(build_time)
		busy = TRUE
		var/finished = do_after(user, build_time, target = site, extra_checks = CALLBACK(src, PROC_REF(can_shape), user, site))
		busy = FALSE
		if(!finished || !can_shape(user, site))
			return FALSE
	var/structure_type = structures[choice]
	if(!ispath(structure_type, /obj/structure) || !pay_cost(user))
		return FALSE
	user.visible_message(span_notice("[user] выделяет густую фиолетовую смолу и придаёт ей форму."), span_notice("Вы создаёте постройку из смолы."))
	new structure_type(site)
	return TRUE

/obj/effect/proc_holder/alien/resin/proc/can_shape(mob/living/carbon/user, turf/site)
	return granted_to(user) && !QDELETED(site) && user.loc == site && !(locate(/obj/structure/alien/resin) in site) && cost_check(check_turf, user, TRUE)

/obj/effect/proc_holder/alien/regurgitate
	name = "Regurgitate"
	desc = "Empties the contents of your stomach."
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
	desc = "Blend into the shadows to stalk your prey."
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


/datum/body_store/plasma
	storage_signal = COMSIG_CARBON_PLASMA_STORAGE

/datum/body_store/plasma/changed(mob/living/carbon/body, requested, applied)
	body.plasma_changed(requested, applied)

/mob/living/carbon/proc/plasma_storage()
	RETURN_TYPE(/datum/body_store/plasma)
	return find_body_store(src, COMSIG_CARBON_PLASMA_STORAGE)

/mob/living/carbon/proc/getPlasma()
	var/datum/body_store/plasma/storage = plasma_storage()
	return storage?.amount || 0

/mob/living/carbon/proc/adjustPlasma(amount)
	var/datum/body_store/plasma/storage = plasma_storage()
	return storage && storage.adjust(src, amount)

/mob/living/carbon/proc/usePlasma(amount)
	if(!isnum(amount) || amount < 0)
		return FALSE
	if(!amount)
		return TRUE
	var/datum/body_store/plasma/storage = plasma_storage()
	return storage && storage.adjust(src, -amount, TRUE)

/mob/living/carbon/proc/plasma_changed(requested, applied)
	SHOULD_CALL_PARENT(TRUE)
	if(!applied)
		return
	for(var/obj/effect/proc_holder/ability as anything in abilities)
		if(!QDELETED(ability) && ability.has_action && !QDELETED(ability.action))
			ability.action.UpdateButtons()

/mob/living/carbon/alien/plasma_changed(requested, applied)
	. = ..()
	if(applied && !QDELETED(src))
		updatePlasmaDisplay()
