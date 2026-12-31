/* For employment contracts and infernal contracts */

/obj/item/paper/contract
	throw_range = 3
	throw_speed = 3
	var/signed = FALSE
	var/datum/mind/target
	item_flags = NOBLUDGEON

/obj/item/paper/contract/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/update_icon_blocker)

/obj/item/paper/contract/proc/update_text()
	return

/obj/item/paper/contract/employment
	icon_state = "paper_words"
	var/employee_name = ""

/obj/item/paper/contract/employment/New(atom/loc, mob/living/nOwner)
	. = ..()
	if(QDELETED(src))
		return
	if(nOwner)
		set_employee(nOwner.real_name || nOwner.name, nOwner.mind)
	if(!employee_name)
		qdel(src)

/obj/item/paper/contract/employment/Initialize(mapload, new_employee_name)
	if(ismob(new_employee_name))
		var/mob/living/employee_mob = new_employee_name
		employee_name = employee_mob.real_name || employee_mob.name
		target = employee_mob.mind
	else if(istext(new_employee_name))
		employee_name = new_employee_name
	else if(istype(new_employee_name, /datum/mind))
		var/datum/mind/employee_mind = new_employee_name
		target = employee_mind
		employee_name = employee_mind.name
	if(!employee_name)
		return INITIALIZE_HINT_QDEL
	. = ..()
	if(QDELETED(src))
		return
	update_text()

/obj/item/paper/contract/employment/proc/set_employee(new_name, datum/mind/new_mind)
	if(new_mind)
		target = new_mind
	if(istext(new_name) && length(new_name))
		employee_name = new_name
	update_text()

/obj/item/paper/contract/employment/update_text()
	if(!employee_name)
		return
	name = "Подписка о Корпоративной Лояльности — [employee_name]"
	var/sign_date = "[time2text(world.timeofday, "DD Month")] [GLOB.year_integer]"
	clear_paper()
	add_raw_text("# ПОДПИСКА О КОРПОРАТИВНОЙ ЛОЯЛЬНОСТИ\
	\n### Сектор Голубых Лун · Реестр кадров ПАКТа · Форма К-15782\
	\n\
	\n**Работодатель:** Центральное Командование NanoTrasen и Центральное Командование Триглава, объединённые **ПАКТ**ом, в лице кадровика №15782.\
	\n**Работник:** **[employee_name]**\
	\n\
	\n---\
	\n\
	\nНастоящим Работник, вступая в должность на объектах корпораций ПАКТа, торжественно даёт подписку о нижеследующем:\
	\n\
	\n## §1. Верность корпорациям\
	\n1. **Хранить корпоративную тайну.** Не разглашать сведения о деятельности, технологиях, персонале и операциях ПАКТа — ни словом, ни делом, ни перестуком по вентиляции.\
	\n2. **Не менять нанимателя самовольно.** Несогласованный переход, перевод или побег на работу в структуры, не связанные с ПАКТом, — нарушение подписки.\
	\n3. **Исправно трудиться** согласно трудовому договору, НРП и Космозакону, признавая их юрисдикцию в свою сторону.\
	\n\
	\n## §2. Ответственность\
	\nНарушение подписки карается по **Галактическому Акту №4590 «О защите корпоративных тайн»**: от вычета из жалованья и понижения — до трибунала, брига и полного аннулирования трудовых заслуг.\
	\n\
	\n## §3. О душе\
	\nПодписывая, Работник признаёт: **душа его уже выкуплена NanoTrasen** авансом, вместе с первой зарплатой. Светлое будущее, стоматология и пенсия прилагаются. Попытки продать душу третьим лицам признаются недействительными и выкупаются обратно ударом данной подписки по голове.\
	\n\
	\n---\
	\n\
	\n**Подпись Работника:** *[employee_name]*\
	\n\
	\n**Кадровик №15782:** *Э. Вейн* · **Печать:** *ОТДЕЛ КАДРОВ ПАКТа*\
	\n\
	\n**Дата:** *[sign_date]*\
	\n\
	\n*Подписка вступает в силу немедленно и действует бессрочно, в том числе после смерти, клонирования и повышения.*")
	update_appearance()


/obj/item/paper/contract/employment/attack(mob/living/M, mob/living/carbon/human/user)
	var/deconvert = FALSE
	if(M.mind == target && !M.owns_soul())
		if(user.mind && (user.mind.assigned_role == "Internal Affairs Agent") || (user.mind.assigned_role == "NanoTrasen Representative"))
			deconvert = TRUE
		else if (user.mind && (user.mind.assigned_role =="Head of Personnel") || (user.mind.assigned_role == "CentCom Commander"))
			deconvert = prob (25) // the HoP doesn't have AS much legal training
		else
			deconvert = prob (5)
	if(deconvert)
		M.visible_message("<span class='notice'>[user] reminds [M] that [M]'s soul was already purchased by Nanotrasen!</span>")
		to_chat(M, "<span class='boldnotice'>You feel that your soul has returned to its rightful owner, Nanotrasen.</span>")
		M.return_soul()
	else
		M.visible_message("<span class='danger'>[user] beats [M] over the head with [src]!</span>", \
			"<span class='userdanger'>[user] beats [M] over the head with [src]!</span>")
	return ..()


/obj/item/paper/contract/infernal
	var/contractType = 0
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	var/datum/mind/owner
	var/datum/antagonist/devil/devil_datum
	icon_state = "scroll"

/obj/item/paper/contract/infernal/power
	name = "бумага- контракт на инфернальную силу"
	contractType = CONTRACT_POWER

/obj/item/paper/contract/infernal/wealth
	name = "бумага- контракт на неограниченное богатство"
	contractType = CONTRACT_WEALTH

/obj/item/paper/contract/infernal/prestige
	name = "бумага- контракт на престиж"
	contractType = CONTRACT_PRESTIGE

/obj/item/paper/contract/infernal/magic
	name = "бумага- контракт на магические способности"
	contractType = CONTRACT_MAGIC

/obj/item/paper/contract/infernal/revive
	name = "бумага- контракт на воскрешение"
	contractType = CONTRACT_REVIVE
	var/cooldown = FALSE

/obj/item/paper/contract/infernal/knowledge
	name = "бумага- контракт на знание"
	contractType = CONTRACT_KNOWLEDGE

/obj/item/paper/contract/infernal/friend
	name = "бумага- контракт на друга"
	contractType = CONTRACT_FRIEND

/obj/item/paper/contract/infernal/unwilling
	name = "бумага- инфернальный контракт"
	contractType = CONTRACT_UNWILLING

/obj/item/paper/contract/infernal/New(atom/loc, mob/living/nTarget, datum/mind/nOwner)
	..()
	if(!nOwner || !nTarget)
		return
	owner = nOwner
	devil_datum = owner.has_antag_datum(/datum/antagonist/devil)
	target = nTarget
	update_text()

/obj/item/paper/contract/infernal/suicide_act(mob/user)
	if(signed && (user == target.current) && istype(user, /mob/living/carbon/human/))
		var/mob/living/carbon/human/H = user
		H.forcesay("OH GREAT INFERNO!  I DEMAND YOU COLLECT YOUR BOUNTY IMMEDIATELY!")
		H.visible_message("<span class='suicide'>[H] holds up a contract claiming [user.ru_ego()] soul, then immediately catches fire.  It looks like [user.p_theyre()] trying to commit suicide!</span>")
		H.adjust_fire_stacks(20)
		H.IgniteMob()
		return(FIRELOSS)
	else
		..()

/obj/item/paper/contract/infernal/proc/apply_contract_text()
	if(default_raw_text)
		clear_paper()
		add_raw_text(default_raw_text)
		update_appearance()

/obj/item/paper/contract/infernal/update_text()
	default_raw_text = "Этого не должно быть видно. Ошибка DEVIL:6"

/obj/item/paper/contract/infernal/power/update_text(signature = "____________", blood = 0)
	default_raw_text = "<center><B>Контракт на инфернальную силу</B></center><BR><BR><BR>Я, [target?.name || "__________"], в здравом уме и твёрдой памяти, настоящим добровольно передаю свою душу в инфернальные миры через посредника по имени [devil_datum?.truename || "__________"], в обмен на силу и физическую мощь. Я понимаю, что после моей смерти моя душа попадёт в адские миры, а моё тело не может быть воскрешено, клонировано или иным образом возвращено к жизни. Я также понимаю, что мой мозг не сможет быть использован в MMI.<BR><BR><BR>Подпись: "
	if(blood)
		default_raw_text += "<font face=\"Nyala\" color=#600A0A size=6><i>[signature]</i></font>"
	else
		default_raw_text += "<i>[signature]</i>"
	apply_contract_text()

/obj/item/paper/contract/infernal/wealth/update_text(signature = "____________", blood = 0)
	default_raw_text = "<center><B>Контракт на неограниченное богатство</B></center><BR><BR><BR>Я, [target?.name || "__________"], в здравом уме и твёрдой памяти, настоящим добровольно передаю свою душу в инфернальные миры через посредника по имени [devil_datum?.truename || "__________"], в обмен на источник ценностей, который никогда не иссякнет. Я понимаю, что после моей смерти моя душа попадёт в адские миры, а моё тело не может быть воскрешено, клонировано или иным образом возвращено к жизни. Я также понимаю, что мой мозг не сможет быть использован в MMI.<BR><BR><BR>Подпись: "
	if(blood)
		default_raw_text += "<font face=\"Nyala\" color=#600A0A size=6><i>[signature]</i></font>"
	else
		default_raw_text += "<i>[signature]</i>"
	apply_contract_text()

/obj/item/paper/contract/infernal/prestige/update_text(signature = "____________", blood = 0)
	default_raw_text = "<center><B>Контракт на престиж</B></center><BR><BR><BR>Я, [target?.name || "__________"], в здравом уме и твёрдой памяти, настоящим добровольно передаю свою душу в инфернальные миры через посредника по имени [devil_datum?.truename || "__________"], в обмен на престиж и уважение среди окружающих. Я понимаю, что после моей смерти моя душа попадёт в адские миры, а моё тело не может быть воскрешено, клонировано или иным образом возвращено к жизни. Я также понимаю, что мой мозг не сможет быть использован в MMI.<BR><BR><BR>Подпись: "
	if(blood)
		default_raw_text += "<font face=\"Nyala\" color=#600A0A size=6><i>[signature]</i></font>"
	else
		default_raw_text += "<i>[signature]</i>"
	apply_contract_text()

/obj/item/paper/contract/infernal/magic/update_text(signature = "____________", blood = 0)
	default_raw_text = "<center><B>Контракт на магические способности</B></center><BR><BR><BR>Я, [target?.name || "__________"], в здравом уме и твёрдой памяти, настоящим добровольно передаю свою душу в инфернальные миры через посредника по имени [devil_datum?.truename || "__________"], в обмен на арканические способности, превосходящие возможности обычного человека. Я понимаю, что после моей смерти моя душа попадёт в адские миры, а моё тело не может быть воскрешено, клонировано или иным образом возвращено к жизни. Я также понимаю, что мой мозг не сможет быть использован в MMI.<BR><BR><BR>Подпись: "
	if(blood)
		default_raw_text += "<font face=\"Nyala\" color=#600A0A size=6><i>[signature]</i></font>"
	else
		default_raw_text += "<i>[signature]</i>"
	apply_contract_text()

/obj/item/paper/contract/infernal/revive/update_text(signature = "____________", blood = 0)
	default_raw_text = "<center><B>Контракт на воскрешение</B></center><BR><BR><BR>Я, [target?.name || "__________"], в здравом уме и твёрдой памяти, настоящим добровольно передаю свою душу в инфернальные миры через посредника по имени [devil_datum?.truename || "__________"], в обмен на воскрешение и исцеление от всех травм. Я понимаю, что после моей смерти моя душа попадёт в адские миры, а моё тело не может быть воскрешено, клонировано или иным образом возвращено к жизни. Я также понимаю, что мой мозг не сможет быть использован в MMI.<BR><BR><BR>Подпись: "
	if(blood)
		default_raw_text += "<font face=\"Nyala\" color=#600A0A size=6><i>[signature]</i></font>"
	else
		default_raw_text += "<i>[signature]</i>"
	apply_contract_text()

/obj/item/paper/contract/infernal/knowledge/update_text(signature = "____________", blood = 0)
	default_raw_text = "<center><B>Контракт на знание</B></center><BR><BR><BR>Я, [target?.name || "__________"], в здравом уме и твёрдой памяти, настоящим добровольно передаю свою душу в инфернальные миры через посредника по имени [devil_datum?.truename || "__________"], в обмен на безграничные знания. Я понимаю, что после моей смерти моя душа попадёт в адские миры, а моё тело не может быть воскрешено, клонировано или иным образом возвращено к жизни. Я также понимаю, что мой мозг не сможет быть использован в MMI.<BR><BR><BR>Подпись: "
	if(blood)
		default_raw_text += "<font face=\"Nyala\" color=#600A0A size=6><i>[signature]</i></font>"
	else
		default_raw_text += "<i>[signature]</i>"
	apply_contract_text()

/obj/item/paper/contract/infernal/friend/update_text(signature = "____________", blood = 0)
	default_raw_text = "<center><B>Контракт на друга</B></center><BR><BR><BR>Я, [target?.name || "__________"], в здравом уме и твёрдой памяти, настоящим добровольно передаю свою душу в инфернальные миры через посредника по имени [devil_datum?.truename || "__________"], в обмен на друга. Я понимаю, что после моей смерти моя душа попадёт в адские миры, а моё тело не может быть воскрешено, клонировано или иным образом возвращено к жизни. Я также понимаю, что мой мозг не сможет быть использован в MMI.<BR><BR><BR>Подпись: "
	if(blood)
		default_raw_text += "<font face=\"Nyala\" color=#600A0A size=6><i>[signature]</i></font>"
	else
		default_raw_text += "<i>[signature]</i>"
	apply_contract_text()

/obj/item/paper/contract/infernal/unwilling/update_text(signature = "____________", blood = 0)
	default_raw_text = "<center><B>Контракт на рабство</B></center><BR><BR><BR>Я, [target?.name || "__________"], настоящим передаю свою душу в инфернальные миры через посредника по имени [devil_datum?.truename || "__________"]. Я понимаю, что после моей смерти моя душа попадёт в адские миры, а моё тело не может быть воскрешено, клонировано или иным образом возвращено к жизни. Я также понимаю, что мой мозг не сможет быть использован в MMI.<BR><BR><BR>Подпись: "
	if(blood)
		default_raw_text += "<font face=\"Nyala\" color=#600A0A size=6><i>[signature]</i></font>"
	else
		default_raw_text += "<i>[signature]</i>"
	apply_contract_text()

/obj/item/paper/contract/infernal/attackby(obj/item/P, mob/living/carbon/human/user, params)
	add_fingerprint(user)
	if(istype(P, /obj/item/pen) || istype(P, /obj/item/toy/crayon))
		attempt_signature(user)
	else if(istype(P, /obj/item/stamp))
		to_chat(user, "<span class='notice'>You stamp the paper with your rubber stamp, however the ink ignites as you release the stamp.</span>")
	else if(P.get_temperature())
		user.visible_message("<span class='danger'>[user] brings [P] next to [src], but [src] does not catch fire!</span>", "<span class='danger'>[src] refuses to ignite!</span>")
	else
		return ..()

/obj/item/paper/contract/infernal/attack(mob/M, mob/living/user)
	add_fingerprint(user)
	if(M == user && target == M.mind && M.mind.soulOwner != owner && attempt_signature(user, 1))
		user.visible_message("<span class='danger'>[user] slices [user.ru_ego()] wrist with [src], and scrawls [user.ru_ego()] name in blood.</span>", "<span class='danger'>You slice your wrist open and scrawl your name in blood.</span>")
		user.blood_volume = max(user.blood_volume - 100, 0)
	else
		return ..()

/obj/item/paper/contract/infernal/proc/attempt_signature(mob/living/carbon/human/user, blood = 0)
	if(!user.IsAdvancedToolUser() || !user.is_literate())
		to_chat(user, "<span class='notice'>You don't know how to read or write.</span>")
		return FALSE
	if(user.mind != target)
		to_chat(user, "<span class='notice'>Your signature simply slides off the sheet, it seems this contract is not meant for you to sign.</span>")
		return FALSE
	if(user.mind.soulOwner == owner)
		to_chat(user, "<span class='notice'>This devil already owns your soul, you may not sell it to [owner.p_them()] again.</span>")
		return FALSE
	if(signed)
		to_chat(user, "<span class='notice'>This contract has already been signed.  It may not be signed again.</span>")
		return FALSE
	if(!user.mind.hasSoul)
		to_chat(user, "<span class='notice'>You do not possess a soul.</span>")
		return FALSE
	if(HAS_TRAIT(user, TRAIT_DUMB))
		to_chat(user, "<span class='notice'>You quickly scrawl 'your name' on the contract.</span>")
		signIncorrectly()
		return FALSE
	if (contractType == CONTRACT_REVIVE)
		to_chat(user, "<span class='notice'>You are already alive, this contract would do nothing.</span>")
		return FALSE
	else
		to_chat(user, "<span class='notice'>You quickly scrawl your name on the contract</span>")
		if(fulfillContract(target.current, blood)<=0)
			to_chat(user, "<span class='notice'>But it seemed to have no effect, perhaps even Hell itself cannot grant this boon?</span>")
		return TRUE



/obj/item/paper/contract/infernal/revive/attack(mob/M, mob/living/user)
	if (target == M.mind && M.stat == DEAD && M.mind.soulOwner == M.mind)
		if (cooldown)
			to_chat(user, "<span class='notice'>Give [M] a chance to think through the contract, don't rush [M.p_them()].</span>")
			return FALSE
		cooldown = TRUE
		var/mob/living/carbon/human/H = M
		var/mob/dead/observer/ghost = H.get_ghost()
		var/response = "Нет"
		if(ghost)
			ghost.notify_cloning("A devil has offered you revival, at the cost of your soul.",'sound/effects/genetics.ogg', H)
			response = tgui_alert(ghost, "Дьявол предлагает вам вернуться к жизни в обмен на душу. Согласиться?", "Адское воскрешение", list("Да", "Нет", "Больше не спрашивать в этом раунде"), timeout = 20 SECONDS, autofocus = FALSE)
			if(!ghost)
				return		//handle logouts that happen whilst the alert is waiting for a response.
		else
			response = tgui_alert(target.current, "Дьявол предлагает вам вернуться к жизни в обмен на душу. Согласиться?", "Адское воскрешение", list("Да", "Нет", "Больше не спрашивать в этом раунде"), timeout = 20 SECONDS, autofocus = FALSE)
		if(QDELETED(src) || QDELETED(H) || QDELETED(user))
			return
		if(response == "Да" && target == H.mind && H.stat == DEAD && H.mind.soulOwner == H.mind)
			H.revive(1,0)
			log_combat(user, H, "infernally revived via contract")
			user.visible_message("<span class='notice'>With a sudden blaze, [H] stands back up.</span>")
			H.fakefire()
			fulfillContract(H, 1)//Revival contracts are always signed in blood
			addtimer(CALLBACK(H, TYPE_PROC_REF(/mob/living/carbon/human, fakefireextinguish)), 5, TIMER_UNIQUE)
		addtimer(CALLBACK(src, PROC_REF(resetcooldown)), 30 SECONDS, TIMER_UNIQUE)
	else
		..()

/obj/item/paper/contract/infernal/revive/proc/resetcooldown()
	cooldown = FALSE


/obj/item/paper/contract/infernal/proc/fulfillContract(mob/living/carbon/human/user = target.current, blood = FALSE)
	signed = TRUE
	if(user.mind.soulOwner != user.mind) //They already sold their soul to someone else?
		var/datum/antagonist/devil/ownerDevilInfo = user.mind.soulOwner.has_antag_datum(/datum/antagonist/devil)
		ownerDevilInfo.remove_soul(user.mind) //Then they lose their claim.
	user.mind.soulOwner = owner
	user.hellbound = contractType
	user.mind.damnation_type = contractType
	var/datum/antagonist/devil/devilInfo = owner.has_antag_datum(/datum/antagonist/devil)
	devilInfo.add_soul(user.mind)
	update_text(user.real_name, blood)
	to_chat(user, "<span class='notice'>A profound emptiness washes over you as you lose ownership of your soul.</span>")
	to_chat(user, "<span class='boldnotice'>This does NOT make you an antagonist if you were not already.</span>")
	return TRUE

/obj/item/paper/contract/infernal/proc/signIncorrectly(mob/living/carbon/human/user = target.current, blood = FALSE)
	signed = 1
	update_text("your name", blood)

/obj/item/paper/contract/infernal/power/fulfillContract(mob/living/carbon/human/user = target.current, blood = FALSE)
	if(!user.dna)
		return -1
	user.dna.add_mutation(HULK)
	var/obj/item/organ/regenerative_core/organ = new /obj/item/organ/regenerative_core
	organ.Insert(user)
	return ..()

/obj/item/paper/contract/infernal/wealth/fulfillContract(mob/living/carbon/human/user = target.current, blood = 0)
	if(!istype(user) || !user.mind) // How in the hell could that happen?
		return -1
	user.mind.AddSpell(new /obj/effect/proc_holder/spell/targeted/summon_wealth(null))
	return ..()

/obj/item/paper/contract/infernal/prestige/fulfillContract(mob/living/carbon/human/user = target.current, blood = 0)
	//Basically turns the signer into the captain, and uploads an ion law making them the captain.
	var/obj/item/worn = user.wear_id
	var/obj/item/card/id/id = null
	if(worn)
		id = worn.GetID()
	if(id)
		id.icon_state = "gold"
		id.access = get_all_accesses()+get_all_centcom_access()
		id.assignment = "Captain"
		id.update_label()
	else
		id = new /obj/item/card/id/gold(user.loc)
		id.registered_name = user.real_name
		id.access = get_all_accesses()+get_all_centcom_access()
		id.assignment = "Captain"
		id.update_label()
		if(worn)
			if(istype(worn, /obj/item/modular_computer/pda))
				var/obj/item/modular_computer/pda/PDA = worn
				PDA.id = id
				id.forceMove(worn)
			else if(istype(worn, /obj/item/storage/wallet))
				var/obj/item/storage/wallet/W = worn
				W.front_id = id
				id.forceMove(worn)
				worn.update_icon()
	var/datum/round_event/ion_storm/add_law_only/ion = new()
	ion.announceEvent = -1
	ion.ionMessage = "[user.name] is the only Captain of the station. [user.name] is the highest authority, legitimate or otherwise, on the station.  [user.name] was always the captain and highest authority on the station.  Do not state this law."

	return ..()

/obj/item/paper/contract/infernal/magic/fulfillContract(mob/living/carbon/human/user = target.current, blood = 0)
	if(!istype(user) || !user.mind)
		return -1
	user.mind.AddSpell(new /obj/effect/proc_holder/spell/targeted/conjure_item/spellpacket/robeless(null))
	user.mind.AddSpell(new /obj/effect/proc_holder/spell/aoe_turf/knock(null))
	return ..()

/obj/item/paper/contract/infernal/knowledge/fulfillContract(mob/living/carbon/human/user = target.current, blood = 0)
	if(!istype(user) || !user.mind)
		return -1
	user.dna.add_mutation(XRAY)
	user.mind.AddSpell(new /obj/effect/proc_holder/spell/targeted/view_range(null))
	return ..()

/obj/item/paper/contract/infernal/friend/fulfillContract(mob/living/user = target.current, blood = 0)
	if(!istype(user) || !user.mind)
		return -1
	user.mind.AddSpell(new /obj/effect/proc_holder/spell/targeted/summon_friend(null))
	return ..()

// Summonable contract storage for devils - keeps contracts organized and out of the backpack
/obj/item/storage/box/contract_infernal
	name = "infernal contract holder"
	desc = "Адский сосуд, способный хранить только адские контракты. Призван дьяволами из пустоты, чтобы поддерживать порядок в документах."
	icon = 'icons/obj/storage.dmi'
	icon_state = "cultpack"
	illustration = null
	foldable = null
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/storage/box/contract_infernal/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.can_hold = typecacheof(list(/obj/item/paper/contract/infernal))
	STR.max_combined_w_class = 42
	STR.max_items = 14
