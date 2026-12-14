/datum/disease/wizarditis
	name = "Wizarditis"
	max_stages = 4
	spread_text = "Воздушно-капельный"
	cure_text = "Мужественный гном"
	cures = list(/datum/reagent/consumable/ethanol/manly_dorf)
	cure_chance = 100
	agent = "Rincewindus Vulgaris"
	viable_mobtypes = list(/mob/living/carbon/human)
	disease_flags = CAN_CARRY|CAN_RESIST|CURABLE
	permeability_mod = 0.75
	desc = "Некоторые полагают, что этот вирус — причина существования Федерации космических волшебников. Заражённые проявляют признаки ментальной истерии, выкрикивая неясные фразы или полный бред. На поздних стадиях субъекты иногда испытывают чувство внутренней силы и, цитата, 'способности управлять силами космоса!' Глоток крепких, мужественных спиртных напитков обычно возвращает их в нормальное, человеческое состояние."
	severity = DISEASE_SEVERITY_HARMFUL
	required_organs = list(/obj/item/bodypart/head)

/*
BIRUZ BENNAR
SCYAR NILA - teleport
NEC CANTIO - dis techno
EI NATH - shocking grasp
AULIE OXIN FIERA - knock
TARCOL MINTI ZHERI - forcewall
STI KALY - blind
*/

/datum/disease/wizarditis/stage_act()
	..()
	if(QDELETED(src) || carrier || QDELETED(affected_mob))
		return

	switch(stage)
		if(2)
			if(prob(1)&&prob(50))
				affected_mob.say(pick("Ты не пройдёшь!", "Экспеллиармус!", "Клянусь бородой Мерлина!", "Познай мощь тёмной стороны!"), forced = "wizarditis")
			if(prob(1)&&prob(50))
				to_chat(affected_mob, span_notice(pick("Вам не хватает маны.", "Куда подевались ветры магии?", "Вам хочется призвать фамильяра.")))

		if(3)
			if(prob(1)&&prob(50))
				affected_mob.say(pick("NEC CANTIO!","AULIE OXIN FIERA!", "STI KALY!", "TARCOL MINTI ZHERI!"), forced = "wizarditis")
			if(prob(1)&&prob(50))
				to_chat(affected_mob, span_notice(pick("В ваших венах бурлит магия.", "Кажется, это место даёт +1 к интеллекту.", "Вам хочется призвать фамильяра.")))

		if(4)

			if(prob(1))
				affected_mob.say(pick("NEC CANTIO!","AULIE OXIN FIERA!","STI KALY!","EI NATH!"), forced = "wizarditis")
				return
			if(prob(1)&&prob(50))
				to_chat(affected_mob, "<span class='danger'>Вы чувствуете [pick("прилив сырой силы внутри","что это место даёт +2 к INT и +1 к WIS","тягу телепортироваться")].</span>")
				spawn_wizard_clothes(50)
			if(prob(1)&&prob(1))
				teleport()
	return



/datum/disease/wizarditis/proc/spawn_wizard_clothes(chance = 0)
	if(ishuman(affected_mob))
		var/mob/living/carbon/human/H = affected_mob
		if(prob(chance))
			if(!istype(H.head, /obj/item/clothing/head/wizard))
				if(!H.dropItemToGround(H.head))
					qdel(H.head)
				H.equip_to_slot_or_del(new /obj/item/clothing/head/wizard(H), ITEM_SLOT_HEAD)
			return
		if(prob(chance))
			if(!istype(H.wear_suit, /obj/item/clothing/suit/wizrobe))
				if(!H.dropItemToGround(H.wear_suit))
					qdel(H.wear_suit)
				H.equip_to_slot_or_del(new /obj/item/clothing/suit/wizrobe(H), ITEM_SLOT_OCLOTHING)
			return
		if(prob(chance))
			if(!istype(H.shoes, /obj/item/clothing/shoes/sandal/magic))
				if(!H.dropItemToGround(H.shoes))
					qdel(H.shoes)
			H.equip_to_slot_or_del(new /obj/item/clothing/shoes/sandal/magic(H), ITEM_SLOT_FEET)
			return
	else
		var/mob/living/carbon/H = affected_mob
		if(prob(chance))
			var/obj/item/staff/S = new(H)
			if(!H.put_in_hands(S))
				qdel(S)


/datum/disease/wizarditis/proc/teleport()
	var/list/theareas = get_areas_in_range(80, affected_mob)
	for(var/area/space/S in theareas)
		theareas -= S

	if(!theareas||!theareas.len)
		return

	var/area/thearea = pick(theareas)

	var/list/L = list()
	for(var/turf/T in thearea)
		if(T.z != affected_mob.z)
			continue
		if(T.name == "space")
			continue
		if(!T.density)
			var/clear = 1
			for(var/obj/O in T)
				if(O.density)
					clear = 0
					break
			if(clear)
				L+=T

	if(!L)
		return

	affected_mob.say("SCYAR NILA [uppertext(thearea.name)]!", forced = "wizarditis teleport")
	affected_mob.forceMove(pick(L))

	return
