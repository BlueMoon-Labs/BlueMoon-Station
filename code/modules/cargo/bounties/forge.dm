/datum/bounty/item/forge
	include_subtypes = FALSE
	/// Минимальное качество изделия
	var/min_quality = 0

/datum/bounty/item/forge/completion_string()
	return "[shipped_count]/[required_count] · качество не ниже «[forge_quality_name(min_quality)]»"

/datum/bounty/item/forge/applies_to(obj/O)
	if(!..())
		return FALSE
	return forge_bounty_quality(O) >= min_quality

/proc/forge_bounty_quality(obj/item/I)
	if(istype(I, /obj/item/melee/forge))
		var/obj/item/melee/forge/weapon = I
		return weapon.quality
	if(istype(I, /obj/item/clothing))
		var/obj/item/clothing/clothing = I
		return clothing.forge_quality
	if(istype(I, /obj/item/pickaxe/forge))
		var/obj/item/pickaxe/forge/pickaxe = I
		return pickaxe.forge_quality
	if(istype(I, /obj/item/shovel/forge))
		var/obj/item/shovel/forge/shovel = I
		return shovel.forge_quality
	return -2 // ниже минимального качества любого кованого изделия

/datum/bounty/item/forge/econ_available()
	var/has_furnace = FALSE
	var/has_forge = FALSE
	for(var/obj/machinery/forge_machine/machine in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/forge_machine))
		if(!is_station_level(machine.z))
			continue
		if(istype(machine, /obj/machinery/forge_machine/forge_furnace))
			has_furnace = TRUE
		else if(istype(machine, /obj/machinery/forge_machine/universal_forge))
			has_forge = TRUE
	return has_furnace && has_forge

/datum/bounty/item/forge/knives
	name = "Кованые ножи"
	description = "В дорогой ресторан с мышками-шефами нужны хорошие инструменты. Пришлите пять качественных кованых ножей."
	reward = 3000
	required_count = 5
	min_quality = 1
	wanted_types = list(/obj/item/melee/forge/knife)

/datum/bounty/item/forge/swords
	name = "Кованые клинки"
	description = "Важной шишке нужно срочно предоставить подарок, отличный полуторные мечи или фальшионы как раз подойдут."
	reward = 5500
	required_count = 2
	min_quality = 2
	wanted_types = list(/obj/item/melee/forge/bastard_sword, /obj/item/melee/forge/falchion)

/datum/bounty/item/forge/hammer_axe
	name = "Молот-топор"
	description = "Инженерная бригада придумала что-то новое. Предоставьте два отличных молототопора. Надемся что они не будут бить ими друг другу по голове. Снова."
	reward = 4000
	required_count = 1
	min_quality = 2
	wanted_types = list(/obj/item/melee/forge/hammer_axe)

/datum/bounty/item/forge/spears
	name = "Телескопические копья"
	description = "Служба безопасности одной из колоний заказывает два складных качественных телескопических копья."
	reward = 4500
	required_count = 2
	min_quality = 1
	wanted_types = list(/obj/item/melee/forge/telescopic_spear)

/datum/bounty/item/forge/pickaxes
	name = "Кованые кирки"
	description = "Шахтёрская артель просит три качественные кованые кирки. Чтобы копать и собирать камешки."
	reward = 3500
	required_count = 3
	min_quality = 1
	wanted_types = list(/obj/item/pickaxe/forge)

/datum/bounty/item/forge/shovels
	name = "Кованые лопаты"
	description = "Строительная бригада просит три качественные кованые лопаты."
	reward = 3000
	required_count = 3
	min_quality = 1
	wanted_types = list(/obj/item/shovel/forge)

/datum/bounty/item/forge/helmets
	name = "Уельные шлемы"
	description = "Охранное предприятие заказывает два качественных цельных шлема."
	reward = 3500
	required_count = 2
	min_quality = 1
	wanted_types = list(/obj/item/clothing/head/helmet/forge)

/datum/bounty/item/forge/chestplates
	name = "Цельные кирасы"
	description = "Колониальный гарнизон просит две отличные цельные кирасы."
	reward = 5000
	required_count = 2
	min_quality = 2
	wanted_types = list(/obj/item/clothing/suit/armor/forge)

/datum/bounty/item/forge/gloves
	name = "Кованые перчатки"
	description = "Мастерская другой станции просит две пары качественных кованых перчаток."
	reward = 3000
	required_count = 2
	min_quality = 1
	wanted_types = list(/obj/item/clothing/gloves/forge)

/datum/bounty/item/forge/boots
	name = "Кованые ботинки"
	description = "Спасательная служба просит две пары качественных кованых ботинок."
	reward = 3000
	required_count = 2
	min_quality = 1
	wanted_types = list(/obj/item/clothing/shoes/forge)

/datum/bounty/item/forge/masterwork_blade
	name = "Мастерский клинок"
	description = "ЦК ищет один мастерский клинок для выставки. Подойдет полутонный или фальчион."
	reward = 7000
	required_count = 1
	min_quality = 3
	wanted_types = list(/obj/item/melee/forge/bastard_sword, /obj/item/melee/forge/falchion)
