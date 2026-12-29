//Cloning revival method.
//The pod handles the actual cloning while the computer manages the clone profiles

//Potential replacement for genetics revives or something I dunno (?)

#define CLONE_INITIAL_DAMAGE     150    //Clones in clonepods start with 150 cloneloss damage and 150 brainloss damage, thats just logical
#define MINIMUM_HEAL_LEVEL 20

#define SPEAK(message) radio.talk_into(src, message, radio_channel)

/obj/machinery/clonepod
	name = "cloning pod"
	desc = "Капсула с электронно-контролируемым замком для выращивания тканей органической природы."
	density = TRUE
	icon = 'icons/obj/machines/cloning.dmi'
	icon_state = "pod_0"
	req_access = list(ACCESS_CLONING) //FOR PREMATURE UNLOCKING.
	verb_say = "states"
	circuit = /obj/item/circuitboard/machine/clonepod

	var/heal_level //The clone is released once its health reaches this level.
	var/obj/machinery/computer/cloning/connected = null //So we remember the connected clone machine.
	var/mess = FALSE //Need to clean out it if it's full of exploded clone.
	var/attempting = FALSE //One clone attempt at a time thanks
	var/speed_coeff
	var/efficiency

	var/datum/mind/clonemind
	var/get_clone_mind = CLONEPOD_GET_MIND
	var/grab_ghost_when = CLONER_MATURE_CLONE

	var/internal_radio = TRUE
	var/obj/item/radio/radio
	var/radio_key = /obj/item/encryptionkey/headset_med
	var/radio_channel = RADIO_CHANNEL_MEDICAL

	var/obj/effect/countdown/clonepod/countdown

	// Орган → снимок крепления, конечность → признак родной части. ID хранится на самой конечности.
	var/list/unattached_flesh = list()
	var/datum/species/clone_form
	var/flesh_number = 0
	var/datum/bank_account/current_insurance
	fair_market_price = 5 // He nodded, because he knew I was right. Then he swiped his credit card to pay me for arresting him.
	payment_department = ACCOUNT_MED

/obj/machinery/clonepod/Initialize(mapload)
	. = ..()

	countdown = new(src)

	if(internal_radio)
		radio = new(src)
		radio.keyslot = new radio_key
		radio.subspace_transmission = TRUE
		radio.canhear_range = 0
		radio.recalculateChannels()

	update_icon()

/obj/machinery/clonepod/Destroy()
	go_out()
	QDEL_NULL(radio)
	QDEL_NULL(countdown)
	if(connected)
		connected.DetachCloner(src)
	clear_flesh()
	clonemind = null
	current_insurance = null
	. = ..()

/obj/machinery/clonepod/RefreshParts()
	speed_coeff = 0
	efficiency = 0
	for(var/obj/item/stock_parts/scanning_module/S in component_parts)
		efficiency += S.rating
	for(var/obj/item/stock_parts/manipulator/P in component_parts)
		speed_coeff += (P.rating / 2)
	speed_coeff = max(1, speed_coeff)
	heal_level = clamp((efficiency * 10) + 10, MINIMUM_HEAL_LEVEL, 100)

//Clonepod

/obj/machinery/clonepod/examine(mob/user)
	. = ..()
	var/mob/living/mob_occupant = occupant
	. += span_notice("<i>Связующее</i> устройство может быть <i>отсканировано</i> мультитулом.</span>")
	if(mess && in_range(user, src))
		. += "Наполнено кровю и потрохами. Вы покляться можете, что оно двинулось..."
	if(is_operational() && mob_occupant)
		if(mob_occupant.stat != DEAD)
			. += "Текущий цикл клонирования завершён на [round(get_completion())]%"

/obj/machinery/clonepod/examine_display_content(mob/user)
	. += "\
	– Скорость клонирования: <b>[speed_coeff*50]%</b> \n\
	– Ожидаемые клеточные травмы: <b>[100-heal_level]%</b>."
	if(efficiency > 5)
		. += "\nКапсула улучшена и поддерживает автообработку."

/obj/machinery/clonepod/return_air()
	// We want to simulate the clone not being in contact with
	// the atmosphere, so we'll put them in a constant pressure
	// nitrogen. They don't need to breathe while cloning anyway.
	var/static/datum/gas_mixture/immutable/cloner/GM //global so that there's only one instance made for all cloning pods
	if(!GM)
		GM = new
	return GM

/obj/machinery/clonepod/proc/get_completion()
	. = FALSE
	var/mob/living/mob_occupant = occupant
	if(mob_occupant)
		. = (100 * ((mob_occupant.health + 100) / (heal_level + 100)))

/obj/machinery/clonepod/attack_ai(mob/user)
	return examine(user)

//Start growing a human clone in the pod!
/obj/machinery/clonepod/proc/growclone(ckey, clonename, ui, mutation_index, mindref, blood_type, datum/species/mrace, list/features, factions, list/quirks, datum/bank_account/insurance, list/traumas, unique_enzymes, nameless = FALSE)
	if(QDELETED(src) || panel_open || mess || attempting || occupant)
		return FALSE
	var/datum/mind/person
	if(get_clone_mind == CLONEPOD_GET_MIND)
		person = locate(mindref) in SSticker.minds
		if(!istype(person))	//not a mind
			return FALSE
		if(!QDELETED(person.current))
			if(person.current.stat != DEAD)	//mind is associated with a non-dead body
				return FALSE
			if(person.current.suiciding) // Mind is associated with a body that is suiciding.
				return FALSE
			if(AmBloodsucker(person.current)) //If the mind is a bloodsucker
				return FALSE
			// Старый снимок не обходит запрет клонирования после поглощения; улучшенный сканер сохраняет своё исключение.
			if(HAS_TRAIT_FROM(person.current, TRAIT_NOCLONE, CHANGELING_DRAIN) && (!connected?.scanner || connected.scanner.scan_level < 2))
				return FALSE
		if(!QDELETED(person.current) && person.current.client)
			if( ckey(person.key)!=ckey )
				return FALSE
		else
			// get_ghost() will fail if they're unable to reenter their body
			var/mob/dead/observer/G = person.get_ghost()
			if(!G?.client)
				return FALSE
			if(G.suiciding) // The ghost came from a body that is suiciding.
				return FALSE
		if(person.damnation_type) //Can't clone the damned.
			INVOKE_ASYNC(src, PROC_REF(horrifyingsound))
			mess = TRUE
			update_icon()
			return FALSE
		if(!QDELETED(person.current) && !person.current.can_be_medically_revived())
			return FALSE
	var/mob/living/source = person?.current
	clonemind = person
	current_insurance = insurance
	attempting = TRUE //One at a time!!
	countdown.start()

	var/mob/living/carbon/human/H = new /mob/living/carbon/human(src)

	if(!clonename)
		clonename = "clone ([rand(1,999)])"
	if(!H.hardset_dna(ui, mutation_index, clonename, blood_type, mrace, features) || QDELETED(H) || H.loc != src || QDELETED(src) || occupant)
		return cancel_growth(H)
	H.name = clonename
	H.nameless = nameless
	H.dna.nameless = nameless
	if(unique_enzymes)
		H.dna.unique_enzymes = unique_enzymes

	H.easy_randmut(NEGATIVE+MINOR_NEGATIVE) //100% bad mutation. Can be cured with mutadone.
	if(QDELETED(H) || QDELETED(src) || H.loc != src || occupant || H.mind || H.client || H.key)
		return cancel_growth(H)

	H.silent = 20 //Prevents an extreme edge case where clones could speak if they said something at exactly the right moment.
	occupant = H

	//Get the clone body ready
	if(!maim_clone(H))
		return cancel_growth(H)
	ADD_TRAIT(H, TRAIT_MUTATION_STASIS, CLONING_POD_TRAIT)
	ADD_TRAIT(H, TRAIT_STABLEHEART, CLONING_POD_TRAIT)
	ADD_TRAIT(H, TRAIT_STABLELIVER, CLONING_POD_TRAIT)
	ADD_TRAIT(H, TRAIT_EMOTEMUTE, CLONING_POD_TRAIT)
	ADD_TRAIT(H, TRAIT_MUTE, CLONING_POD_TRAIT)
	ADD_TRAIT(H, TRAIT_NOBREATH, CLONING_POD_TRAIT)
	ADD_TRAIT(H, TRAIT_NOCRITDAMAGE, CLONING_POD_TRAIT)
	H.Unconscious(80)

	if(!can_claim_clone(H))
		return cancel_growth(H)
	if(get_clone_mind == CLONEPOD_GET_MIND)
		if(!transfer_clone(H, person, source, mrace))
			return cancel_growth(H)
	else if(get_clone_mind == CLONEPOD_POLL_MIND)
		poll_for_mind(H, clonename)

	if(grab_ghost_when == CLONER_FRESH_CLONE)
		H.grab_ghost()
		if(!is_current_clone(H) || (person && H.mind != person))
			return cancel_growth(H)
		to_chat(H, "<span class='notice'><b>Сознание медленно подкрадывается к вам с регенерацией вашего тела.</b><br><i>Так вот как ощущается клонирование?</i></span>")

	if(grab_ghost_when == CLONER_MATURE_CLONE)
		H.ghostize(TRUE)	//Only does anything if they were still in their old body and not already a ghost
		if(!is_current_clone(H) || (person && H.mind != person))
			return cancel_growth(H)
		to_chat(H.get_ghost(TRUE), "<span class='notice'>Ваше тело начинает регенерировать в капсуле клонирования. Вы придёте в сознание как только это завершится.</span>")

	if(!is_current_clone(H))
		return cancel_growth(H)
	H.add_faction(factions)
	for(var/V in quirks)
		var/datum/quirk/Q = new V(H)
		if(!is_current_clone(H))
			return cancel_growth(H)
		if(!QDELETED(Q))
			Q.on_clone(quirks[V])
		if(!is_current_clone(H))
			return cancel_growth(H)

	for(var/datum/brain_trauma/trauma as anything in traumas)
		if(QDELETED(trauma))
			continue
		var/datum/brain_trauma/cloned_trauma = trauma.on_clone()
		if(cloned_trauma)
			H.gain_trauma(cloned_trauma, trauma.resilience)
		if(!is_current_clone(H))
			return cancel_growth(H)

	H.set_cloned_appearance()
	if(!is_current_clone(H))
		return cancel_growth(H)
	H.give_genitals(TRUE)
	if(!is_current_clone(H) || (person && H.mind != person))
		return cancel_growth(H)
	H.suiciding = FALSE
	attempting = FALSE
	return TRUE

/obj/machinery/clonepod/proc/poll_for_mind(mob/living/carbon/human/H, clonename)
	set waitfor = FALSE
	var/list/candidates = pollCandidatesForMob("Хотите ли взять роль дефективного клона [clonename]? (Не занимайтесь ERP без разрешения оригинала)", null, null, null, 100, H, POLL_IGNORE_CLONE, priority_check = FALSE)
	if(LAZYLEN(candidates) && can_claim_clone(H))
		var/mob/dead/observer/candidate = pick(candidates)
		if(istype(candidate) && !QDELETED(candidate) && candidate.client)
			candidate.transfer_ckey(H, validate = CALLBACK(src, PROC_REF(can_claim_clone), H))

/obj/machinery/clonepod/proc/is_current_clone(mob/living/carbon/human/body)
	return !QDELETED(src) && !QDELETED(body) && occupant == body && body.loc == src && clone_form?.is_active_on(body)

/obj/machinery/clonepod/proc/can_claim_clone(mob/living/carbon/human/body)
	return is_current_clone(body) && !mess && body.stat != DEAD && !body.key && !body.client && !body.mind

/obj/machinery/clonepod/proc/can_transfer_clone(mob/living/carbon/human/body, datum/mind/person, mob/living/source)
	if(!can_claim_clone(body) || QDELETED(person) || clonemind != person || person.current != source || person.damnation_type)
		return FALSE
	if(!source)
		var/mob/dead/observer/ghost = person.get_ghost()
		return ghost?.client && !ghost.suiciding && ghost.ckey == ckey(person.key)
	if(QDELETED(source) || source.mind != person || source.stat != DEAD || source.suiciding || AmBloodsucker(source) || !source.can_be_medically_revived())
		return FALSE
	return !HAS_TRAIT_FROM(source, TRAIT_NOCLONE, CHANGELING_DRAIN) || (connected?.scanner && connected.scanner.scan_level >= 2)

/obj/machinery/clonepod/proc/transfer_clone(mob/living/carbon/human/body, datum/mind/person, mob/living/source, datum/species/record)
	if(!can_transfer_clone(body, person, source))
		return FALSE
	var/datum/callback/validate = CALLBACK(src, PROC_REF(can_transfer_clone), body, person, source)
	if(!person.try_transfer_from(source, body, validate = validate, allow_detached = TRUE) || !is_current_clone(body))
		return FALSE
	SEND_SIGNAL(body, COMSIG_CARBON_CLONE_MIND_RESTORED, person, record)
	return is_current_clone(body) && !QDELETED(person) && person.current == body && body.mind == person

/obj/machinery/clonepod/proc/remove_clone_traits(mob/living/body)
	if(QDELETED(body))
		return
	REMOVE_TRAIT(body, TRAIT_STABLEHEART, CLONING_POD_TRAIT)
	REMOVE_TRAIT(body, TRAIT_MUTATION_STASIS, CLONING_POD_TRAIT)
	REMOVE_TRAIT(body, TRAIT_STABLELIVER, CLONING_POD_TRAIT)
	REMOVE_TRAIT(body, TRAIT_EMOTEMUTE, CLONING_POD_TRAIT)
	REMOVE_TRAIT(body, TRAIT_MUTE, CLONING_POD_TRAIT)
	REMOVE_TRAIT(body, TRAIT_NOCRITDAMAGE, CLONING_POD_TRAIT)
	REMOVE_TRAIT(body, TRAIT_NOBREATH, CLONING_POD_TRAIT)

/obj/machinery/clonepod/proc/cancel_growth(mob/living/carbon/human/body)
	if(QDELETED(src))
		return FALSE
	if(!occupant || occupant == body)
		countdown.stop()
		current_insurance = null
		clonemind = null
		if(!QDELETED(body) && occupant == body && body.loc == src && (body.mind || body.key || body.client))
			finish_flesh(body)
		clear_flesh()
		remove_clone_traits(body)
	if(!QDELETED(body) && body.loc == src)
		if(body.mind || body.key || body.client)
			body.forceMove(get_turf(src))
		else
			qdel(body)
	attempting = FALSE
	update_icon()
	return FALSE

// Рост до готовности и выдача клона.
/obj/machinery/clonepod/process()
	var/mob/living/carbon/human/mob_occupant = occupant
	if(attempting || mess)
		return
	if(mob_occupant && !is_current_clone(mob_occupant))
		go_out()
		return
	if(!is_operational()) //Autoeject if power is lost
		if(mob_occupant)
			go_out(restore_preferences = TRUE)
			connected_message("Клон извлечён: потеряна энергия.")

	else if(mob_occupant && (mob_occupant.loc == src))
		if(SSeconomy.full_ancap)
			if(!current_insurance)
				go_out()
				connected_message("Клон извлечён: нет банковского аккаунта.")
				if(internal_radio)
					SPEAK("Клонирование субъекта [mob_occupant.real_name] было отменено ввиду отсутствия банковского аккаунта для взымания оплаты.")
			else if(!SSeconomy.move(current_insurance, SSeconomy.get_dep_account(payment_department), fair_market_price, ECON_PURCHASE, mob_occupant, "Оплата клонирования"))
				go_out()
				connected_message("CКлон извлечён: недостаточно средств.")
				if(internal_radio)
					SPEAK("Клонирование субъекта [mob_occupant.real_name] было заранее отменено ввиду отсутствия средств для оплаты.")
		if(!is_current_clone(mob_occupant))
			return
		if(mob_occupant.stat == DEAD || mob_occupant.suiciding || mob_occupant.hellbound)
			if(internal_radio)
				SPEAK("Клонирование было \
					отменено ввиду невосстановимого отказа тканей.")
			go_out(restore_preferences = TRUE)

		else if(mob_occupant && mob_occupant.cloneloss > (100 - heal_level))
			mob_occupant.Unconscious(80)
			var/dmg_mult = CONFIG_GET(number/damage_multiplier)
			 //Slowly get that clone healed and finished.
			mob_occupant.adjustCloneLoss(-((speed_coeff / 2) * dmg_mult))
			var/progress = CLONE_INITIAL_DAMAGE - mob_occupant.getCloneLoss()
			// To avoid the default cloner making incomplete clones
			progress += (100 - MINIMUM_HEAL_LEVEL)
			var/remaining = length(unattached_flesh)
			if(remaining && progress * flesh_number >= CLONE_INITIAL_DAMAGE * (flesh_number - remaining))
				restore_flesh(mob_occupant, pick(unattached_flesh))
			if(!is_current_clone(mob_occupant))
				return
			use_power(7500) //This might need tweaking.

		else if((mob_occupant && mob_occupant.cloneloss <= (100 - heal_level)))
			connected_message("Процесс клонирования завершён.")
			if(internal_radio)
				SPEAK("Цикл клонирования завершён.")

			if(!finish_flesh(mob_occupant))
				return
			go_out(restore_preferences = TRUE)

	else if (!mob_occupant || mob_occupant.loc != src)
		occupant = null
		use_power(200)

	update_icon()

//Let's unlock this early I guess.  Might be too early, needs tweaking.
/obj/machinery/clonepod/attackby(obj/item/W, mob/user, params)
	if(!(occupant || mess))
		if(default_deconstruction_screwdriver(user, "[icon_state]_maintenance", "[initial(icon_state)]",W))
			return

	if(default_deconstruction_crowbar(W))
		return

	if(W.tool_behaviour == TOOL_MULTITOOL)
		if(istype(W.buffer, /obj/machinery/computer/cloning))
			if(get_area(W.buffer) != get_area(src))
				to_chat(user, "<font color = #666633>-% Нельзя соединить машинерию между зонами питания. Буфер очищен %-</font color>")
				W.buffer = null
				return
			to_chat(user, "<font color = #666633>-% Успешно соединено [W.buffer] с [src] %-</font color>")
			var/obj/machinery/computer/cloning/comp = W.buffer
			if(connected)
				connected.DetachCloner(src)
			comp.AttachCloner(src)
		else
			W.buffer = src
			to_chat(user, "<font color = #666633>-% Успешно сохранено [REF(W.buffer)] [W.buffer] в буфер обмена %-</font color>")
		return

	var/mob/living/mob_occupant = occupant
	if(W.GetID())
		if(!check_access(W))
			to_chat(user, "<span class='danger'>В доступе отказано.</span>")
			return
		if(!(mob_occupant || mess))
			to_chat(user, "<span class='danger'>Ошибка: капсула не имеет пациента.</span>")
			return
		else
			connected_message("Emergency Ejection")
			SPEAK("Экстренное извлечение текущего клона. Выживание не гарантируется.")
			to_chat(user, "<span class='notice'>Вы вынудили экстренное извлечение. </span>")
			go_out(restore_preferences = TRUE)
	else
		return ..()

/obj/machinery/clonepod/emag_act(mob/user)
	. = ..()
	if(!occupant)
		return
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	to_chat(user, "<span class='warning'>Вы испортили генетические процессы компиляции.</span>")
	malfunction()
	return TRUE

//Put messages in the connected computer's temp var for display.
/obj/machinery/clonepod/proc/connected_message(message)
	if ((isnull(connected)) || (!istype(connected, /obj/machinery/computer/cloning)))
		return FALSE
	if (!message)
		return FALSE

	connected.cloning_message = message
	connected.updateUsrDialog()
	return TRUE

/obj/machinery/clonepod/proc/go_out(restore_preferences = FALSE)
	countdown.stop()
	var/mob/living/mob_occupant = occupant
	var/turf/T = get_turf(src)

	if(mess) //Clean that mess and dump those gibs!
		clear_flesh(eject = TRUE)
		mess = FALSE
		if(mob_occupant)
			mob_occupant.spawn_gibs()
		audible_message("<span class='italics'>Вы слышите шлепок.</span>")
		update_icon()
		return

	if(!mob_occupant)
		return
	current_insurance = null
	remove_clone_traits(mob_occupant)
	if(QDELETED(mob_occupant) || occupant != mob_occupant || mob_occupant.loc != src)
		return
	var/datum/mind/resident = mob_occupant.mind
	if(grab_ghost_when == CLONER_MATURE_CLONE && resident && resident.current == mob_occupant && (!clonemind || resident == clonemind))
		mob_occupant.grab_ghost()
		if(QDELETED(mob_occupant) || occupant != mob_occupant || mob_occupant.loc != src || mob_occupant.mind != resident)
			return
		to_chat(mob_occupant, span_notice("<b>Появляется яркая вспышка!</b><br><i>Вы ощущаете себя новым существом.</i>"))
		mob_occupant.flash_act()
		if(QDELETED(mob_occupant) || occupant != mob_occupant || mob_occupant.loc != src)
			return

	var/list/policies = CONFIG_GET(keyed_list/policy)
	var/policy = policies[POLICYCONFIG_ON_CLONE]
	if(policy)
		to_chat(mob_occupant, policy)
	mob_occupant.log_message("revived using cloning.", LOG_GAME)
	mob_occupant.adjustOrganLoss(ORGAN_SLOT_BRAIN, mob_occupant.getCloneLoss())

	if(!QDELETED(mob_occupant) && occupant == mob_occupant && mob_occupant.loc == src)
		mob_occupant.forceMove(T)
	update_icon()
	if(!QDELETED(mob_occupant) && mob_occupant.loc != src)
		mob_occupant.domutcheck(1)
		if(restore_preferences && !QDELETED(mob_occupant) && mob_occupant.mind == resident && mob_occupant.client?.prefs)
			mob_occupant.copy_from_prefs_vr()

/obj/machinery/clonepod/proc/malfunction()
	var/mob/living/mob_occupant = occupant
	if(mob_occupant)
		connected_message("Критическая ошибка!")
		SPEAK("Критическая ошибка! Пожалуйста, сообщите технику Thinktronic Systems, ввиду возможного случая вашей гарантии.")
		mess = TRUE
		if(!maim_clone(mob_occupant))
			return
		update_icon()
		if(mob_occupant.mind && mob_occupant.mind == clonemind && clonemind.current == mob_occupant)
			mob_occupant.grab_ghost()
		if(!is_current_clone(mob_occupant))
			return
		flash_color(mob_occupant, flash_color="#960000", flash_time=100)
		to_chat(mob_occupant, "<span class='warning'><b>Агония полыхает в сознании, пока ваше тело рвёт на части.</b><br><i>Так вот, каково умирать? Именно так.</i></span>")
		playsound(src.loc, 'sound/machines/warning-buzzer.ogg', 50, 0)
		SEND_SOUND(mob_occupant, sound('sound/hallucinations/veryfar_noise.ogg',0,1,50))
		QDEL_IN(mob_occupant, 40)

/obj/machinery/clonepod/relaymove(mob/user)
	container_resist(user)

/obj/machinery/clonepod/container_resist(mob/living/user)
	if(user.stat == CONSCIOUS)
		go_out()

/obj/machinery/clonepod/emp_act(severity)
	. = ..()
	if (!(. & EMP_PROTECT_SELF))
		var/mob/living/mob_occupant = occupant
		if(mob_occupant && prob((25+severity/1.34)/efficiency))
			connected_message(Gibberish("ЭМИ-спровоцированное случайное извлечение", 0))
			SPEAK(Gibberish("Воздействие электромагнитного возмущения спровоцировало извлечение, ОШИБКА: Ивана Иванова, преждевременно." ,0))
			go_out(restore_preferences = TRUE)

/obj/machinery/clonepod/ex_act(severity, target, origin)
	..()
	if(!QDELETED(src))
		go_out()

/obj/machinery/clonepod/proc/release_stored_part(atom/item)
	if(!(item in unattached_flesh))
		return
	if(isorgan(item))
		var/obj/item/organ/organ = item
		organ.organ_flags &= ~ORGAN_FROZEN
		var/datum/organ_placement/position = unattached_flesh[item]
		qdel(position)
	unattached_flesh -= item

/obj/machinery/clonepod/Exited(atom/movable/departing, atom/new_location)
	var/leaving = departing == occupant
	release_stored_part(departing)
	. = ..()
	if(leaving && !occupant)
		countdown?.stop()
		clonemind = null
		current_insurance = null
		if(!mess)
			clear_flesh()
		if(isliving(departing))
			remove_clone_traits(departing)

/obj/machinery/clonepod/handle_atom_del(atom/A)
	release_stored_part(A)
	if(A == occupant)
		countdown?.stop()
		clonemind = null
		current_insurance = null
		if(!mess)
			clear_flesh()
	return ..()

/obj/machinery/clonepod/proc/horrifyingsound()
	for(var/i in 1 to 5)
		playsound(loc,pick('sound/hallucinations/growl1.ogg','sound/hallucinations/growl2.ogg','sound/hallucinations/growl3.ogg'), 100, rand(0.95,1.05))
		sleep(1)
	sleep(10)
	playsound(loc,'sound/hallucinations/wail.ogg',100,1)

/obj/machinery/clonepod/deconstruct(disassembled = TRUE)
	if(occupant)
		go_out()
	..()

// Капсула владеет только теми заготовками, которые всё ещё находятся внутри.
/obj/machinery/clonepod/proc/clear_flesh(eject = FALSE)
	var/list/pending = unattached_flesh
	unattached_flesh = list()
	flesh_number = 0
	clone_form = null
	var/turf/fallback = get_turf(src)
	for(var/obj/item/item as anything in pending)
		var/owned = !QDELETED(item) && item.loc == src
		var/discard = !eject
		if(isorgan(item))
			var/obj/item/organ/organ = item
			var/datum/organ_placement/position = pending[item]
			owned = owned && !organ.owner
			if(owned)
				organ.organ_flags &= ~ORGAN_FROZEN
				discard = discard && position.organ_origin == ORGAN_ORIGIN_SPECIES && !organ.contains_identity()
			qdel(position)
		else if(isbodypart(item))
			var/obj/item/bodypart/part = item
			owned = owned && !part.owner
			discard = discard && pending[part] && !length(part.contents)
		if(!owned)
			continue
		if(discard)
			qdel(item)
		else if(fallback)
			item.forceMove(fallback)

/obj/machinery/clonepod/proc/maim_clone(mob/living/carbon/human/body)
	clear_flesh()
	var/datum/species/form = body.dna?.species
	if(!form?.is_active_on(body) || occupant != body || body.loc != src)
		return FALSE
	clone_form = form
	body.setCloneLoss(CLONE_INITIAL_DAMAGE)
	if(!is_current_clone(body))
		return FALSE
	// Сначала отделяем органы. Модули сохраняют оба адреса, жизненно важные остаются со своей частью.
	var/list/protected_parts = list()
	for(var/obj/item/organ/organ as anything in body.internal_organs.Copy())
		if(QDELETED(organ) || organ.owner != body)
			continue
		if((organ.organ_flags & ORGAN_VITAL) || organ.slot == ORGAN_SLOT_BRAIN || organ.contains_identity())
			protected_parts |= organ.installed_limb_id(body)
			if(organ.limb_mount?.paired_id)
				protected_parts |= organ.limb_mount.paired_id
			continue
		var/datum/organ_placement/position = new(organ)
		organ.Remove(TRUE)
		if(!QDELETED(organ) && !organ.owner && !organ.loc && !QDELETED(src))
			organ.forceMove(src)
		if(!QDELETED(organ) && !organ.owner && organ.loc == src && !QDELETED(src) && occupant == body)
			organ.organ_flags |= ORGAN_FROZEN
			unattached_flesh[organ] = position
		else
			qdel(position)
		if(!is_current_clone(body))
			return FALSE

	if(!HAS_TRAIT(body, TRAIT_NODISMEMBER))
		var/atom/fallback = body.drop_location()
		for(var/id in body.limb_slots)
			var/datum/limb_slot/place = body.limb_slots[id]
			var/obj/item/bodypart/part = body.limbs_by_id[id]
			if(QDELETED(part) || part.owner != body || (!place.hand_index && !place.support) || part.is_pseudopart || (id in protected_parts) || body.has_brain_in_bodypart(id))
				continue
			var/native = part.native_limb
			part.drop_limb(special = TRUE)
			if(!QDELETED(part) && !part.owner && part.loc == fallback && !QDELETED(src) && occupant == body)
				part.forceMove(src)
				if(!QDELETED(part) && !part.owner && part.loc == src && part.limb_slot_id == id && !QDELETED(src) && occupant == body)
					unattached_flesh[part] = native
			if(!is_current_clone(body))
				return FALSE
	flesh_number = length(unattached_flesh)
	return TRUE

// Обычный тик и ускоренное завершение используют одну установку. Занятое место не вытесняем.
/obj/machinery/clonepod/proc/restore_flesh(mob/living/carbon/human/body, obj/item/item)
	if(!is_current_clone(body) || QDELETED(item) || item.loc != src || !(item in unattached_flesh))
		return FALSE
	var/turf/fallback = get_turf(src)
	if(isbodypart(item))
		var/obj/item/bodypart/part = item
		part.native_limb = unattached_flesh[part]
		unattached_flesh -= part
		if(part.attach_limb(body, TRUE, part.limb_slot_id))
			return TRUE
		if(!QDELETED(part) && !part.owner)
			part.native_limb = FALSE
			if(part.loc == src && fallback)
				part.forceMove(fallback)
		return FALSE
	var/obj/item/organ/organ = item
	var/datum/organ_placement/position = unattached_flesh[organ]
	if(organ.owner || QDELETED(position))
		return FALSE
	if(position.socket_id)
		if(!body.limbs_by_id[position.primary_id] || (position.paired_id && !body.limbs_by_id[position.paired_id]))
			return FALSE
	else if(!clone_form.can_grow_organ(body, organ.slot, organ.type))
		return FALSE
	unattached_flesh -= organ
	organ.organ_flags &= ~ORGAN_FROZEN
	organ.moveToNullspace()
	if(is_current_clone(body))
		. = position.install(body, keep_origin = TRUE)
	if(!.)
		position.finish(null, null, fallback, committed = TRUE, drop_if_replaced = TRUE)
	qdel(position)

/obj/machinery/clonepod/proc/finish_flesh(mob/living/carbon/human/body)
	// После обеих рук можно вернуть парный модуль. Обработчик каждой установки вправе сменить тело.
	if(!is_current_clone(body))
		return FALSE
	for(var/obj/item/bodypart/part in unattached_flesh.Copy())
		restore_flesh(body, part)
		if(!is_current_clone(body))
			return FALSE
	for(var/obj/item/organ/organ in unattached_flesh.Copy())
		restore_flesh(body, organ)
		if(!is_current_clone(body))
			return FALSE
	return TRUE

/obj/machinery/clonepod/update_icon_state()
	if(mess)
		icon_state = "pod_g"
	else if(occupant)
		icon_state = "pod_1"
	else
		icon_state = "pod_0"

	if(panel_open)
		icon_state = "pod_0_maintenance"

/obj/machinery/clonepod/update_overlays()
	. = ..()
	if(mess)
		var/mutable_appearance/gib1 = mutable_appearance(CRYOMOBS, "gibup")
		var/mutable_appearance/gib2 = mutable_appearance(CRYOMOBS, "gibdown")
		gib1.pixel_y = 27 + round(sin(world.time) * 3)
		gib1.pixel_x = round(sin(world.time * 3))
		gib2.pixel_y = 27 + round(cos(world.time) * 3)
		gib2.pixel_x = round(cos(world.time * 3))
		. += gib2
		. += gib1
	else if(occupant)
		var/mutable_appearance/occupant_overlay
		if(!flesh_number || !length(unattached_flesh))
			occupant_overlay = mutable_appearance(occupant.icon, occupant.icon_state)
			occupant_overlay.copy_overlays(occupant)
		else
			occupant_overlay = mutable_appearance(CRYOMOBS, "clone_meat")
			var/matrix/tform = matrix()
			tform.Scale((flesh_number - length(unattached_flesh)) / flesh_number)
			tform.Turn(cos(world.time * 2) * 3)
			occupant_overlay.transform = tform
			occupant_overlay.appearance_flags = NONE

		occupant_overlay.dir = SOUTH
		occupant_overlay.pixel_y = 27 + round(sin(world.time) * 3)
		occupant_overlay.pixel_x = round(sin(world.time * 3))

		. += occupant_overlay
		. += "cover-on"
	. += "panel"

//Experimental cloner; clones a body regardless of the owner's status, letting a ghost control it instead
/obj/machinery/clonepod/experimental
	name = "experimental cloning pod"
	desc = "Древняя капсула клонирования. Выглядит как ранний прототип экспериментальных клонерок, что были на объектах Nanotrasen Stations."
	icon = 'icons/obj/machines/cloning.dmi'
	icon_state = "pod_0"
	req_access = null
	circuit = /obj/item/circuitboard/machine/clonepod/experimental
	internal_radio = FALSE
	get_clone_mind = CLONEPOD_POLL_MIND

/*
 *	Manual -- A big ol' manual.
 */

/obj/item/paper/guides/jobs/medical/cloning
	name = "paper - 'H-87 Cloning Apparatus Manual"
	default_raw_text = {"<h4>Getting Started</h4>
	Congratulations, your station has purchased the H-87 industrial cloning device!<br>
	Using the H-87 is almost as simple as brain surgery! Simply insert the target humanoid into the scanning chamber and select the scan option to create a new profile!<br>
	<b>That's all there is to it!</b><br>
	<i>Notice, cloning system cannot scan inorganic life or small primates.  Scan may fail if subject has suffered extreme brain damage.</i><br>
	<p>Clone profiles may be viewed through the profiles menu. Scanning implants a complementary HEALTH MONITOR IMPLANT into the subject, which may be viewed from each profile.
	Profile Deletion has been restricted to \[Station Head\] level access.</p>
	<h4>Cloning from a profile</h4>
	Cloning is as simple as pressing the CLONE option at the bottom of the desired profile.<br>
	Per your company's EMPLOYEE PRIVACY RIGHTS agreement, the H-87 has been blocked from cloning crewmembers while they are still alive.<br>
	<br>
	<p>The provided CLONEPOD SYSTEM will produce the desired clone.  Standard clone maturation times (With SPEEDCLONE technology) are roughly 90 seconds.
	The cloning pod may be unlocked early with any \[Medical Researcher\] ID after initial maturation is complete.</p><br>
	<i>Please note that resulting clones may have a small DEVELOPMENTAL DEFECT as a result of genetic drift.</i><br>
	<h4>Profile Management</h4>
	<p>The H-87 (as well as your station's standard genetics machine) can accept STANDARD DATA DISKETTES.
	These diskettes are used to transfer genetic information between machines and profiles.
	A load/save dialog will become available in each profile if a disk is inserted.</p><br>
	<i>A good diskette is a great way to counter aforementioned genetic drift!</i><br>
	<br>
	<font size=1>This technology produced under license from Thinktronic Systems, LTD.</font>"}

#undef CLONE_INITIAL_DAMAGE
#undef SPEAK
#undef MINIMUM_HEAL_LEVEL
