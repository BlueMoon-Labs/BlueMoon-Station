//Crew has to create dna vault
// Cargo can order DNA samplers + DNA vault boards
// DNA vault requires x animals ,y plants, z human dna
// DNA vaults require high tier stock parts and cold
// After completion each crewmember can receive single upgrade chosen out of 2 for the mob.
#define VAULT_TOXIN "Адаптация к токсинам"
#define VAULT_NOBREATH "Гиперфильтрация лёгких"
#define VAULT_FIREPROOF "Терморегуляция"
#define VAULT_STUNTIME "Нейронное перепрошивание"
#define VAULT_ARMOUR "Укрепление костей"
#define VAULT_SPEED "Стимуляция мышц ног"
#define VAULT_QUICK "Стимуляция мышц рук"
#define VAULT_NOSOFTCRIT "Адреностимуляция"
#define VAULT_VENTCRAWL "Суставная суперфлексия"

/datum/station_goal/dna_vault
	name = "DNA Vault"
	var/animal_count
	var/human_count
	var/plant_count

/datum/station_goal/dna_vault/New()
	..()
	animal_count = rand(15,20) //might be too few given ~15 roundstart stationside ones
	human_count = rand(round(0.75 * SSticker.totalPlayersReady) , SSticker.totalPlayersReady) // 75%+ roundstart population.
	var/non_standard_plants = non_standard_plants_count()
	plant_count = rand(round(0.5 * non_standard_plants),round(0.7 * non_standard_plants))

/datum/station_goal/dna_vault/proc/non_standard_plants_count()
	. = 0
	for(var/T in subtypesof(/obj/item/seeds)) //put a cache if it's used anywhere else
		var/obj/item/seeds/S = T
		if(initial(S.rarity) > 0)
			.++

/datum/station_goal/dna_vault/get_report()
	return {" <b>Создание ДНК-Хранилища</b><br>
		Наши системы долгосрочного прогнозирования указывают на 99-процентную вероятность межсистемного катаклизма в ближайшем будущем.
		<br><br>
		Нам нужно, чтобы вы построили Хранилище ДНК на борту вашей станции.
		Хранилище ДНК должно содержать образцы:
		<ul style='margin-top: 10px; margin-bottom: 10px;'>
		<li>[animal_count] уникальных образцов животных.</li>
		<li>[plant_count] уникальных образцов нестандартных растений.</li>
		<li>[human_count] уникальных образцов ДНК разумных гуманоидов.</li>
		</ul>
		Основа для хранилища доступна к заказу в карго."}


/datum/station_goal/dna_vault/on_report()
	var/datum/supply_pack/P = SSshuttle.supply_packs[/datum/supply_pack/engineering/dna_vault]
	P.special_enabled = TRUE

	P = SSshuttle.supply_packs[/datum/supply_pack/engineering/dna_probes]
	P.special_enabled = TRUE

/datum/station_goal/dna_vault/check_completion()
	if(..())
		return TRUE
	for(var/obj/machinery/dna_vault/V in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/dna_vault))
		if(V.animals.len >= animal_count && V.plants.len >= plant_count && V.dna.len >= human_count)
			return TRUE
	return FALSE


/obj/item/dna_probe
	name = "DNA sampler"
	desc = "Позволяет брать химические и генетические образцы практически чего угодно."
	icon = 'icons/obj/syringe.dmi'
	item_state = "sampler"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	icon_state = "sampler"
	item_flags = NOBLUDGEON
	var/list/animals = list()
	var/list/plants = list()
	var/list/dna = list()

/obj/item/dna_probe/proc/clear_data()
	animals = list()
	plants = list()
	dna = list()

/obj/item/dna_probe/afterattack(atom/target, mob/user, proximity)
	. = ..()
	if(!proximity || !target)
		return
	//tray plants
	if(istype(target, /obj/machinery/hydroponics))
		var/obj/machinery/hydroponics/H = target
		if(!H.myseed)
			return
		if(!H.harvest)// So it's bit harder.
			to_chat(user, span_alert("Растение должно полностью созреть для сканирования данных.")) //Because space dna is actually magic
			return
		if(plants[H.myseed.type])
			to_chat(user, span_notice("Данные о растении уже сохранены в локальном хранилище."))
			return
		plants[H.myseed.type] = 1
		to_chat(user, span_notice("Данные о растении добавлены в локальное хранилище."))

	//animals
	var/static/list/non_simple_animals = typecacheof(list(/mob/living/carbon/monkey, /mob/living/carbon/alien))
	if(isanimal(target) || is_type_in_typecache(target,non_simple_animals))
		if(isanimal(target))
			var/mob/living/simple_animal/A = target
			if(!A.healable)//simple approximation of being animal not a robot or similar
				to_chat(user, span_alert("Совместимая ДНК не обнаружена."))
				return
		if(animals[target.type])
			to_chat(user, span_alert("Данные о животном уже сохранены в локальном хранилище."))
			return
		animals[target.type] = 1
		to_chat(user, span_notice("Данные о животном добавлены в локальное хранилище."))

	//humans
	if(ishuman(target))
		var/mob/living/carbon/human/H = target
		if(dna[H.dna.uni_identity])
			to_chat(user, span_notice("Данные о гуманоиде уже сохранены в локальном хранилище."))
			return
		dna[H.dna.uni_identity] = 1
		to_chat(user, span_notice("Данные о гуманоиде добавлены в локальное хранилище."))

/obj/machinery/dna_vault
	name = "DNA Vault"
	desc = "Разбить стекло в случае апокалипсиса."
	icon = 'icons/obj/machines/dna_vault.dmi'
	icon_state = "vault"
	density = TRUE
	anchored = TRUE
	idle_power_usage = 5000
	pixel_x = -32
	pixel_y = -64
	light_range = 3
	light_power = 1.5
	light_color = LIGHT_COLOR_CYAN

	//High defaults so it's not completed automatically if there's no station goal
	var/animals_max = 100
	var/plants_max = 100
	var/dna_max = 100
	var/list/animals = list()
	var/list/plants = list()
	var/list/dna = list()

	var/completed = FALSE
	var/static/list/power_lottery = list()	// BLUEMOON EDIT - Статичный выбор генов.

	var/list/obj/structure/fillers = list()

/obj/machinery/dna_vault/Initialize(mapload)
	//TODO: Replace this,bsa and gravgen with some big machinery datum
	var/list/occupied = list()
	for(var/direct in list(EAST,WEST,SOUTHEAST,SOUTHWEST))
		occupied += get_step(src,direct)
	occupied += locate(x+1,y-2,z)
	occupied += locate(x-1,y-2,z)

	for(var/T in occupied)
		var/obj/structure/filler/F = new(T)
		F.parent = src
		fillers += F

	if(SSticker.mode)
		for(var/datum/station_goal/dna_vault/G in SSticker.mode.station_goals)
			animals_max = G.animal_count
			plants_max = G.plant_count
			dna_max = G.human_count
			break
	. = ..()

/obj/machinery/dna_vault/update_icon_state()
	if(machine_stat & (NOPOWER|BROKEN))
		icon_state = "vault-off"
		return ..()
	icon_state = "vault"
	return ..()

/obj/machinery/dna_vault/Destroy()
	for(var/V in fillers)
		var/obj/structure/filler/filler = V
		filler.parent = null
		qdel(filler)
	. = ..()

/obj/machinery/dna_vault/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		roll_powers(user)
		ui = new(user, src, "DnaVault", name)
		ui.open()

/obj/machinery/dna_vault/proc/roll_powers(mob/user)
	if(!user?.ckey || (user.ckey in power_lottery))
		return
	var/list/L = list()
	var/list/possible_powers = list(
		VAULT_TOXIN,		VAULT_NOBREATH,
		VAULT_FIREPROOF,	VAULT_STUNTIME,
		VAULT_ARMOUR,		VAULT_SPEED,
		VAULT_QUICK,		VAULT_NOSOFTCRIT,
		VAULT_VENTCRAWL
	)
	L += pick_n_take(possible_powers)
	L += pick_n_take(possible_powers)
	power_lottery[user.ckey] = L

/obj/machinery/dna_vault/ui_data(mob/user) //TODO Make it % bars maybe
	var/list/data = list()
	data["plants"] = plants.len
	data["plants_max"] = plants_max
	data["animals"] = animals.len
	data["animals_max"] = animals_max
	data["dna"] = dna.len
	data["dna_max"] = dna_max
	data["completed"] = completed
	data["used"] = TRUE
	data["choiceA"] = ""
	data["choiceB"] = ""
	if(user && completed)
		var/list/L = power_lottery[user.ckey]
		if(L?.len)
			data["used"] = FALSE
			data["choiceA"] = L[1]
			data["choiceB"] = L[2]
	return data

/obj/machinery/dna_vault/ui_act(action, params)
	. = ..()
	if(.)
		return

	switch(action)
		if("gene")
			. = upgrade(usr, params["choice"])

/obj/machinery/dna_vault/proc/check_goal()
	if(plants.len >= plants_max && animals.len >= animals_max && dna.len >= dna_max)
		completed = TRUE


/obj/machinery/dna_vault/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/dna_probe))
		var/obj/item/dna_probe/P = I
		var/uploaded = 0
		for(var/plant in P.plants)
			if(!plants[plant])
				uploaded++
				plants[plant] = 1
		for(var/animal in P.animals)
			if(!animals[animal])
				uploaded++
				animals[animal] = 1
		for(var/ui in P.dna)
			if(!dna[ui])
				uploaded++
				dna[ui] = 1
		check_goal()
		to_chat(user, span_notice("Загружено новых очков данных: [uploaded]."))
	else
		return ..()

/obj/machinery/dna_vault/proc/upgrade(mob/living/carbon/human/H,upgrade_type)
	if(!ishuman(H) || H.stat == DEAD || !completed || !H.ckey)
		return FALSE
	var/list/available_powers = power_lottery[H.ckey]
	if(!length(available_powers) || !(upgrade_type in available_powers))
		return FALSE

	// Consume the lottery before applying the effect so repeated requests
	// cannot claim both choices, even if an effect triggers another UI update.
	power_lottery[H.ckey] = list()
	var/datum/species/S = H.dna.species
	switch(upgrade_type)
		if(VAULT_TOXIN)
			to_chat(H, span_notice("Вы чувствуете устойчивость к токсинам и вирусам в воздухе."))
			if(locate(/obj/item/organ/lungs) in H.internal_organs)
				var/obj/item/organ/lungs/L = H.internal_organs_slot[ORGAN_SLOT_LUNGS]
				L.gas_max -= GAS_PLASMA
			ADD_TRAIT(H, TRAIT_VIRUSIMMUNE, "dna_vault")
		if(VAULT_NOBREATH)
			to_chat(H, span_notice("Ваши лёгкие работают превосходно."))
			ADD_TRAIT(H, TRAIT_NOBREATH, "dna_vault")
		if(VAULT_FIREPROOF)
			to_chat(H, span_notice("Вы чувствуете устойчивость к огню."))
			S.burnmod = 0.5
			ADD_TRAIT(H, TRAIT_RESISTHEAT, "dna_vault")
			ADD_TRAIT(H, TRAIT_NOFIRE, "dna_vault")
		if(VAULT_STUNTIME)
			to_chat(H, span_notice("Ничто не сможет надолго оглушить вас."))
			S.stunmod = 0.5
		if(VAULT_ARMOUR)
			to_chat(H, span_notice("Вы чувствуете себя прочнее."))
			S.armor = 30
			ADD_TRAIT(H, TRAIT_PIERCEIMMUNE, "dna_vault")
		if(VAULT_SPEED)
			to_chat(H, span_notice("Ваши ноги стали быстрее."))
			H.add_movespeed_modifier(/datum/movespeed_modifier/dna_vault_speedup)
		if(VAULT_QUICK)
			to_chat(H, span_notice("Ваши руки двигаются со скоростью молнии."))
			H.action_cooldown_mod = 0.5
		if(VAULT_NOSOFTCRIT)
			to_chat(H, span_notice("Ваше тело отказывается сдаваться."))
			ADD_TRAIT(H, TRAIT_NOSOFTCRIT, "dna_vault")
		if(VAULT_VENTCRAWL)
			to_chat(H, span_notice("Вы ощущаете себя способным втиснуться в вентиляцию."))
			H.AddElement(/datum/element/ventcrawling, given_tier = VENTCRAWLER_NUDE)
	return TRUE

#undef VAULT_TOXIN
#undef VAULT_NOBREATH
#undef VAULT_FIREPROOF
#undef VAULT_STUNTIME
#undef VAULT_ARMOUR
#undef VAULT_SPEED
#undef VAULT_QUICK
#undef VAULT_NOSOFTCRIT
#undef VAULT_VENTCRAWL
