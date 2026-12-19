#define FORGE_AFFIX_MASTERWORK_CHANCE 8
#define FORGE_AFFIX_MASTERWORK_STEP 8
#define FORGE_AFFIX_COMBO_CHANCE 8
#define FORGE_AFFIX_QUENCH_CHANCE 7

GLOBAL_LIST_INIT(forge_affixes, init_forge_affixes())

/proc/init_forge_affixes()
	. = list()
	for(var/affix_path in subtypesof(/datum/forge_affix))
		if(affix_path == /datum/forge_affix)
			continue
		var/datum/forge_affix/affix = new affix_path()
		if(affix.id)
			.[affix.id] = affix

/proc/get_forge_affix(affix_id)
	return GLOB.forge_affixes[affix_id]

/proc/roll_forge_affix(quality, best_combo, quench_bonus, kind, obj/item/product, mob/user)
	if(!product)
		return null
	var/chance = 0
	if(quality >= FORGE_QUALITY_MASTERWORK)
		chance += FORGE_AFFIX_MASTERWORK_CHANCE + (quality - FORGE_QUALITY_MASTERWORK) * FORGE_AFFIX_MASTERWORK_STEP
	if(best_combo >= FORGE_CNC_STAGES)
		chance += FORGE_AFFIX_COMBO_CHANCE
	if(quench_bonus > 0)
		chance += FORGE_AFFIX_QUENCH_CHANCE
	var/datum/forge_codex/codex = get_forge_codex(user)
	if(codex)
		chance += codex.get_affix_bonus()
	if(chance <= 0 || !prob(chance))
		return null
	var/list/pool = list()
	for(var/affix_id in GLOB.forge_affixes)
		var/datum/forge_affix/affix = GLOB.forge_affixes[affix_id]
		if(affix.kind != kind || !affix.can_apply(product))
			continue
		pool += affix
	if(!pool.len)
		return null
	return pick(pool)

/datum/forge_affix
	var/id = ""
	var/name = "Руна"
	var/item_name = "Rune"
	var/desc = ""
	var/color = "#d8c08c"
	var/kind = "weapon"

/datum/forge_affix/proc/can_apply(obj/item/product)
	return TRUE

/datum/forge_affix/proc/apply_to_weapon(obj/item/melee/forge/weapon, quality)
	weapon.forge_affix = src
	weapon.name = "[item_name] [weapon.name]"
	weapon.desc = "[weapon.desc] На клинке светится руна «[name]»: [desc]"

/datum/forge_affix/proc/apply_to_armor(obj/item/clothing/armor, quality)
	armor.forge_affix = src
	armor.name = "[item_name] [armor.name]"
	armor.desc = "[armor.desc] На пластине выбита руна «[name]»: [desc]"

/datum/forge_affix/proc/on_hit(obj/item/melee/forge/weapon, mob/living/victim, mob/living/user)
	return

/datum/forge_affix/searing
	id = "searing"
	name = "Пламенный"
	item_name = "Searing"
	desc = "Каждый удар с вероятностью 12% поджигает цель."
	color = "#ff8a4c"
	kind = "weapon"

/datum/forge_affix/searing/on_hit(obj/item/melee/forge/weapon, mob/living/victim, mob/living/user)
	if(prob(12))
		victim.adjust_fire_stacks(3)
		victim.IgniteMob()

/datum/forge_affix/bleeding
	id = "bleeding"
	name = "Кровопускающий"
	item_name = "Bleeding"
	desc = "Кромка оставляет глубокие рваные раны."
	color = "#d95c5c"
	kind = "weapon"

/datum/forge_affix/bleeding/apply_to_weapon(obj/item/melee/forge/weapon, quality)
	. = ..()
	weapon.wound_bonus += 10
	weapon.bare_wound_bonus += 12

/datum/forge_affix/bleeding/on_hit(obj/item/melee/forge/weapon, mob/living/victim, mob/living/user)
	if(prob(18))
		victim.adjustBruteLoss(2)

/datum/forge_affix/static
	id = "static"
	name = "Громовой"
	item_name = "Stormcharged"
	desc = "Разряд бьёт по нервам и сбивает дыхание."
	color = "#8fc8ff"
	kind = "weapon"

/datum/forge_affix/static/on_hit(obj/item/melee/forge/weapon, mob/living/victim, mob/living/user)
	if(prob(12))
		victim.adjustStaminaLoss(16)
		to_chat(victim, span_warning("По телу проходит короткий металлический разряд."))

/datum/forge_affix/vital
	id = "vital"
	name = "Живительный"
	item_name = "Vital"
	desc = "Клинок делится теплом с владельцем."
	color = "#8ee08e"
	kind = "weapon"

/datum/forge_affix/vital/on_hit(obj/item/melee/forge/weapon, mob/living/victim, mob/living/user)
	if(prob(8) && isliving(user))
		user.adjustBruteLoss(-2)
		user.adjustFireLoss(-1)

/datum/forge_affix/piercing
	id = "piercing"
	name = "Пронзающий"
	item_name = "Piercing"
	desc = "Усиленное остриё легче находит щели в броне."
	color = "#d9c27b"
	kind = "weapon"

/datum/forge_affix/piercing/apply_to_weapon(obj/item/melee/forge/weapon, quality)
	. = ..()
	weapon.armour_penetration += 5

/datum/forge_affix/reinforced
	id = "reinforced"
	name = "Укреплённый"
	item_name = "Reinforced"
	desc = "Пластина усилена дополнительными слоями металла."
	color = "#aebbd4"
	kind = "armor"

/datum/forge_affix/reinforced/apply_to_armor(obj/item/clothing/armor, quality)
	. = ..()
	var/datum/armor/current = armor.armor
	if(!current)
		return
	var/list/new_armor = current.getList()
	for(var/armor_key in list(MELEE, BULLET, LASER, ENERGY))
		new_armor[armor_key] = (isnull(new_armor[armor_key]) ? 0 : new_armor[armor_key]) + 8
	armor.normal_set_armor(current.generate_new_with_specific(new_armor))

/datum/forge_affix/lightweight
	id = "lightweight"
	name = "Лёгкий"
	item_name = "Lightweight"
	desc = "Вес перераспределён по пластине, не сковывая движений."
	color = "#9fd6c5"
	kind = "armor"

/datum/forge_affix/lightweight/can_apply(obj/item/product)
	if(!istype(product, /obj/item/clothing))
		return FALSE
	var/obj/item/clothing/clothing = product
	return clothing.slowdown > 0

/datum/forge_affix/lightweight/apply_to_armor(obj/item/clothing/armor, quality)
	. = ..()
	if(armor.slowdown)
		armor.slowdown = max(0, armor.slowdown - 0.2)
