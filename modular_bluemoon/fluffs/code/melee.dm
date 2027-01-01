/*
/////////////////////////	ИНФОРМАЦИЯ: /////////////////////////

При добавлении рескина на оружие (или любого предмета, что влияет на геймплей) впишите DONATE_ITEM_TOOLTIP_PARENT(путь) сразу после определения предмета
Пример:

/obj/item/gun/ballistic/automatic/pistol/enforcer/my_reskin
	name = "My personal enforcer"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/my_reskin)

Если предмет из категории HIGHRISK, например мультифазка или антикварка,
	вместо DONATE_ITEM_TOOLTIP_PARENT используйте DONATE_ITEM_TOOLTIP_PARENT_HIGHRISK
*/

/obj/item/modkit/electric_whip
	name = "electric whip modkit"
	desc = "Набор для превращения станбатона в боевую электрическую плеть. Характеристики исходной дубинки сохраняются, меняется только внешний вид."
	product = /obj/item/melee/baton/electric_whip
	fromitem = list(/obj/item/melee/baton, /obj/item/melee/baton/loaded)

/obj/item/modkit/electric_whip/on_item_replace(obj/item/melee/baton/baton, obj/item/melee/baton/electric_whip)
	if(!baton.cell || electric_whip.cell)
		return
	electric_whip.cell = baton.cell
	baton.cell.forceMove(electric_whip)
	baton.cell = null
	electric_whip.update_icon_state()

// Электрическая плеть — визуальный рескин станбатона: рукоять и светящийся контур во включённом состоянии
/obj/item/melee/baton/electric_whip
	name = "electric whip"
	desc = "При включении появляется электрическая плеть. Кто-то явно получает удовольствие от ролевой игры."
	icon = 'modular_bluemoon/fluffs/icons/obj/energy_whip.dmi'
	icon_state = "energy_whip0"
	item_state = "energy_whip0"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/energy_whip_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/energy_whip_righthand.dmi'
	// В icons/mob/clothing/belt.dmi нет стейтов energy_whip0/1, поэтому поясничный слой и suit storage берут спрайт отсюда
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/obj/energy_whip.dmi'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/baton/electric_whip)

/obj/item/melee/baton/electric_whip/update_icon_state()
	icon_state = turned_on ? "energy_whip1" : "energy_whip0"
	item_state = icon_state

/obj/item/melee/baton/electric_whip/switch_status(new_status = FALSE, silent = FALSE)
	var/was_on = turned_on
	..(new_status, TRUE)
	if(!silent && turned_on != was_on)
		playsound(loc, turned_on ? 'sound/weapons/saberon.ogg' : 'sound/weapons/saberoff.ogg', 75, TRUE)

/obj/item/modkit/shigu_kit
	name = "Butcher Knife Kit"
	desc = "Модкомплект для превращения ножа мясника в нож Shigu."
	product = /obj/item/kitchen/knife/butcher/shigu_knife
	fromitem = list(/obj/item/kitchen/knife/butcher)

/obj/item/kitchen/knife/butcher/shigu_knife
	name = "Shigu Butcher Knife"
	desc = "Сверхострый нож мясника. Даже блеск его поверхности способен напугать!"
	icon_state = "Shigu_Knife"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/kitchen/knife/butcher/shigu_knife)

//////////////////////////////////////////////////

/obj/item/modkit/kukri_kit
	name = "Kukri Kit"
	desc = "Модкит для превращения боевого ножа в Кукри."
	product = /obj/item/kitchen/knife/combat/kukri
	fromitem = list(/obj/item/kitchen/knife/combat)

/obj/item/kitchen/knife/combat/kukri
	name = "Кукри-мачете"
	desc = "Традиционное кукри, с разительным отличием, что делает его похожим на мачете, благодаря своему изогнутому клинку и функционалу как режущего инструмента и оружия. Из-за той же формы лещвия с изгибом центр тяжести смещён к острию, что делает его более эффективным для рубки. На рукояти изображён логотип, напоминающий чёрную розу и круговая надпись Black Rose atelier"
	item_state = "kukri"
	icon_state = "kukri"
	icon = 'modular_bluemoon/fluffs/icons/obj/melee.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/melee_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/melee_righthand.dmi'
	unique_reskin = list(
		"Black" = list(
			RESKIN_ICON_STATE = "kukri",
			RESKIN_ITEM_STATE = "kukri"
		),
		"White" = list(
			RESKIN_ICON_STATE = "kukri_w",
			RESKIN_ITEM_STATE = "kukri_w"
		)
	)
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/kitchen/knife/combat/kukri)

//////////////////////////////////////////////////

/obj/item/modkit/impactbaton_kit
	name = "Impact Baton Kit"
	desc = "Модкомплект для превращения полицейской дубинки в дубинку джитте."
	product = /obj/item/melee/classic_baton/impactbaton_jitte
	fromitem = list(/obj/item/melee/classic_baton)

/obj/item/melee/classic_baton/impactbaton_jitte
	name = "Impact Baton 1/62-H"
	desc = "Ударная дубинка модели 1, образца 62-го года, «Твёрдый свет». Стандартная углеволоконная дубинка каткринских правоохранителей Йернелы с клинком-резаком на основе твёрдого света."
	icon = 'modular_bluemoon/fluffs/icons/obj/melee.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/belt.dmi'
	icon_state = "impactbaton"
	item_state = "impact_baton"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/melee_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/melee_righthand.dmi'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/classic_baton/impactbaton_jitte)

/obj/item/modkit/catcrinbaton_kit
	name = "3/51-H Telescopic Baton Kit"
	desc = "Модкит для превращения телескопической дубинки в ударную дубинку."
	product = /obj/item/melee/classic_baton/telescopic/catcrin
	fromitem = list(/obj/item/melee/classic_baton/telescopic)

/obj/item/melee/classic_baton/telescopic/catcrin
	name = "Impact Baton 3/51-H"
	desc = "Ударная дубинка модели 3, 51-го года выпуска, «Твёрдый свет». Легко скрываемая телескопическая дубинка высокопоставленных каткринов с парализующими твердосветовыми элементами на конце и в гарде."
	icon = 'modular_bluemoon/fluffs/icons/obj/melee.dmi'
	icon_state = "hardlightbaton_0"
	item_state = "hardlightbaton_0"
	on_icon_state = "hardlightbaton_1"
	off_icon_state = "hardlightbaton_0"
	on_item_state = "hardlightbaton_1"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/melee_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/melee_righthand.dmi'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/classic_baton/telescopic/catcrin)

////////////////////////////////////////////////////////////////////////////////////////

/obj/item/modkit/portalabomination_kit
	name = "Telescopic Abomination Tool Kit"
	desc = "Модкит для превращения телескопической дубинки в запрещенное Богом оружие. Держи его крепче."
	product = /obj/item/melee/classic_baton/telescopic/portal_abomination
	fromitem = list(/obj/item/melee/classic_baton/telescopic)

/obj/item/melee/classic_baton/telescopic/portal_abomination
	name = "Otherworld Portal Weapon"
	desc = "Портальный инструмент, открывающий часть неописуемой мерзости потустороннего мира. Используйте его осторожно, иначе он будет использовать вас. Кто открыл этому существу ворота?!"
	icon_state = "portalabomination"
	icon = 'modular_bluemoon/fluffs/icons/obj/UngodlyAbomination.dmi'
	item_state = "portalabomination"
	on_icon_state = "portalabomination_active"
	off_icon_state = "portalabomination"
	on_item_state = "portalabomination_active"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	hitsound = 'modular_bluemoon/fluffs/sound/weapon/Abomination.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/classic_baton/telescopic/portal_abomination)

/obj/item/modkit/dark_sabre_kit
	name = "Dark Omen Sword Kit"
	desc = "Модкомплект для превращения энергетического/плазменного меча в Меч Темного Знамения."
	product = /obj/item/melee/transforming/energy/sword/saber/dark_sabre
	fromitem = list(/obj/item/melee/transforming/plasmasword, /obj/item/melee/transforming/energy/sword/saber, /obj/item/melee/transforming/energy/sword/saber/red)

/obj/item/melee/transforming/energy/sword/saber/dark_sabre
	name = "Dark Omen Sword"
	desc = "Необычная рукоять из тяжёлого неизвестного материала. На ней выгравирована мелким шрифтом странная фраза: \n<span class='danger'>«ТАМ, ГДЕ БЫЛ СТРАХ, ОСТАНУСЬ ТОЛЬКО Я»</span>\nПри включении, появляется леденящий душу чёрный клинок. От него исходит низкий, резонирующий гул. Последнее, что слышали многие жертвы этого орудия."
	icon = 'modular_bluemoon/fluffs/icons/obj/melee.dmi'
	icon_state = "dark_sabre0"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/48x32_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/48x32_right.dmi'
	inhand_x_dimension = 48
	transform_on_sound = 'modular_bluemoon/fluffs/sound/weapon/dark_sabre_on.ogg'
	transform_off_sound = 'modular_bluemoon/fluffs/sound/weapon/dark_sabre_off.ogg'
	hitsound_on = 'modular_bluemoon/fluffs/sound/weapon/dark_sabre_hit.ogg'
	light_color = "#3333AA"
	possible_colors = null
	unique_reskin = null
	var/image/transform_overlay
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/transforming/energy/sword/saber/dark_sabre)

#define DARK_SABRE_TRANSFORM_TIME (0.5 SECONDS)

/obj/item/melee/transforming/energy/sword/saber/dark_sabre/transform_weapon(mob/living/user, supress_message_text)
	. = ..()
	flick("dark_sabre[active ? "1" : "0"]_anim", src)
	icon_state = "blank"
	var/mob/living/carbon/human/H = loc
	if(!istype(H))
		icon_state = "dark_sabre[active ? "1" : "0"]"
		return
	transform_overlay = image(H.held_index_to_dir(H.active_hand_index) == "r" ? righthand_file : lefthand_file, H, "dark_sabre[active ? "1" : "0"]_anim")
	transform_overlay = center_image(transform_overlay, inhand_x_dimension, inhand_y_dimension)
	H.flick_overlay_view(transform_overlay, DARK_SABRE_TRANSFORM_TIME)
	addtimer(CALLBACK(src, PROC_REF(change_state)), DARK_SABRE_TRANSFORM_TIME)

#undef DARK_SABRE_TRANSFORM_TIME

/obj/item/melee/transforming/energy/sword/saber/dark_sabre/proc/change_state()
	icon_state = "dark_sabre[active ? "1" : "0"]"
	var/mob/living/carbon/human/H = loc
	if(istype(H))
		H.update_inv_hands()
	qdel(transform_overlay)

/obj/item/modkit/twilight_spike
	name = "Twilight Spike"
	desc = "Модкит для превращения электрошоковой дубинки в Twilight Spike."
	product = /obj/item/melee/baton/twilight_spike
	fromitem = list(/obj/item/melee/baton, /obj/item/melee/baton/loaded)

/obj/item/modkit/twilight_spike/on_item_replace(obj/item/melee/baton/baton, obj/item/melee/baton/twilight_spike)
	if(!baton.cell || twilight_spike.cell)
		return
	twilight_spike.cell = baton.cell
	baton.cell.forceMove(twilight_spike)
	baton.cell = null
	update_icon_state()

/obj/item/melee/baton/twilight_spike
	name = "Twilight Spike"
	desc = "Тонкий, стремительный клинок, напоминающий заострённый шип. Его лезвие будто накапливает энергию, а при ударе высвобождает краткий парализующий импульс. \
	Лёгкий и отлично сбалансированный, он создан для тех, кто предпочитает скорость и точность грубой силе."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "twilight"
	item_state = "twilight"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	turn_on_sound = 'modular_bluemoon/fluffs/sound/twilight_spike_on.ogg'
	hit_sound = 'modular_bluemoon/fluffs/sound/twilight_spike_hit.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/baton/twilight_spike)

/obj/item/melee/baton/twilight_spike/update_icon_state()
	. = ..()
	item_state = "[initial(item_state)][turned_on ? "_active" : ""]"

/obj/item/melee/transforming/energy/sword/energy_sabre/fluff
	name = "Cybersun Energy Sabre"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/transforming/energy/sword/energy_sabre/fluff)

/obj/item/melee/transforming/energy/sword/energy_sabre/fluff/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/sword_point)

/obj/item/melee/transforming/energy/sword/energy_sabre/fluff/toy
	desc = "Элегантное оружие, его концентрированный луч энергии способен прорезать как броню, так и плоть. Судя по всему, это сувенирная версия без боевых свойств."
	force = 0
	throwforce = 0
	throw_range = 7
	sharpness = SHARP_NONE
	embedding = null
	armour_penetration = 0
	item_flags = null
	custom_materials = null
	total_mass = 0.4
	total_mass_on = TOTAL_MASS_TOY_SWORD
	block_parry_data = null
	throwforce_on = 0
	force_on = 0
	clumsy_check = FALSE
	block_chance = 0
	wound_bonus = 0
	bare_wound_bonus = 0

/obj/item/melee/transforming/energy/sword/energy_sabre/fluff/toy/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/sword_point)

/obj/item/melee/transforming/energy/sword/energy_sabre/fluff/syndicate
	desc = "Элегантное оружие, сосредоточенный луч энергии которого способен рассекать и броню, и плоть. Этот экземпляр, похоже, тоньше обычного и покрыт неизвестным ядом."
	force = 10
	throwforce = 15
	throw_speed = 2
	throw_range = 7
	sharpness = SHARP_POINTY
	embedding = null
	custom_materials = null
	armour_penetration = 200
	flags_1 = CONDUCT_1
	attack_verb_on = list("stabs", "punctures", "pierces", "pokes")
	total_mass = 0.4
	total_mass_on = 0.4
	block_parry_data = /datum/block_parry_data/traitor_rapier
	force_on = 15
	throwforce_on = 25
	wound_bonus = 4
	bare_wound_bonus = 0

/obj/item/melee/transforming/energy/sword/energy_sabre/fluff/syndicate/active_parry_reflex_counter(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, list/return_list, parry_efficiency, list/effect_text)
	. = ..()
	if((attack_type & ATTACK_TYPE_PROJECTILE) && (parry_efficiency >= 100))
		. |= BLOCK_SHOULD_REDIRECT
		return_list[BLOCK_RETURN_REDIRECT_METHOD] = REDIRECT_METHOD_DEFLECT

/obj/item/melee/transforming/energy/sword/energy_sabre/fluff/syndicate/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/butchering, 20, 65, 0)
	AddElement(/datum/element/sword_point)

/obj/item/melee/transforming/energy/sword/energy_sabre/fluff/syndicate/attack(mob/living/target, mob/living/user)
	. = ..()
	if(iscarbon(target))
		if(HAS_TRAIT(user, TRAIT_PACIFISM))
			visible_message("<span class='warning'>[user] gently taps [target] with [src].</span>",null,null,COMBAT_MESSAGE_RANGE)
		log_combat(user, target, "slept", src)
		var/mob/living/carbon/H = target
		H.Dizzy(10)
		H.adjustStaminaLoss(30)
		if(CHECK_STAMCRIT(H) != NOT_STAMCRIT)
			H.Sleeping(180)

/obj/item/melee/transforming/energy/sword/energy_sabre/fluff/captain
	desc = "Элегантное оружие, сосредоточенный луч энергии которого способен рассекать и броню, и плоть. Этот экземпляр, похоже, предназначен для капитанов станций."
	flags_1 = CONDUCT_1
	force = 10
	throwforce = 10
	force_on = 18
	throwforce_on = 15
	throw_speed = 2
	throw_range = 7
	embedding = null
	block_chance = 50
	armour_penetration = MELEE_AP_EXCLUSIVE
	sharpness = SHARP_EDGED
	attack_verb_on = list("slashed", "cut")
	custom_materials = list(/datum/material/iron = 1000)
	total_mass = 3.4
	total_mass_on = 3.4
	block_parry_data = /datum/block_parry_data/captain_saber
	wound_bonus = 4
	bare_wound_bonus = 0

/obj/item/melee/transforming/energy/sword/energy_sabre/fluff/captain/directional_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return, override_direction)
	if((attack_type & ATTACK_TYPE_PROJECTILE) && is_bullet_reflectable_projectile(object))
		var/reflect_chance = HAS_TRAIT(owner, TRAIT_FENCER) ? 60 : 20 // Определение шанса на рефлект.
		if(prob(reflect_chance))
			block_return[BLOCK_RETURN_REDIRECT_METHOD] = REDIRECT_METHOD_RETURN_TO_SENDER
			return BLOCK_SUCCESS | BLOCK_REDIRECTED | BLOCK_SHOULD_REDIRECT
	return ..()

/obj/item/melee/transforming/energy/sword/energy_sabre/fluff/captain/on_active_parry(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, list/block_return, parry_efficiency, parry_time)
	. = ..()
	if(parry_efficiency >= 90)		// perfect parry
		block_return[BLOCK_RETURN_REDIRECT_METHOD] = REDIRECT_METHOD_DEFLECT
		. |= BLOCK_SHOULD_REDIRECT

/obj/item/melee/transforming/energy/sword/energy_sabre/fluff/captain/run_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return)
	if(is_bullet_reflectable_projectile(object) && (attack_type & ATTACK_TYPE_PROJECTILE))
		var/reflect_chance = HAS_TRAIT(owner, TRAIT_FENCER) ? 60 : 20 // Определение шанса на рефлект.
		if(prob(reflect_chance))
			block_return[BLOCK_RETURN_REDIRECT_METHOD] = REDIRECT_METHOD_RETURN_TO_SENDER			//no you
			owner.visible_message("<span class='danger'>[owner] redirected the sent projectile with his [src]!</span>")
			playsound(src, pick('sound/weapons/bulletflyby.ogg', 'sound/weapons/bulletflyby2.ogg', 'sound/weapons/bulletflyby3.ogg'), 75, 1)
			return BLOCK_SHOULD_REDIRECT | BLOCK_SUCCESS | BLOCK_REDIRECTED
	return ..()

/obj/item/melee/transforming/energy/sword/energy_sabre/fluff/captain/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/butchering, 30, 95, 5) //fast and effective, but as a sword, it might damage the results.
	AddElement(/datum/element/sword_point)

//////////////////////////////////////////////////

/obj/item/modkit/scream_knife_kit
	name = "Knife of scream Kit"
	desc = "Модкит для превращения боевого ножа в Нож-крик."
	product = /obj/item/kitchen/knife/combat/scream_knife
	fromitem = list(/obj/item/kitchen/knife/combat)

/obj/item/kitchen/knife/combat/scream_knife
	name = "Knife of scream"
	desc = "Крутой охотничий нож, купленный в случайном круглосуточном магазине. По непонятной причине держать его обратным хватом гораздо удобнее."
	item_state = "scream"
	icon_state = "scream"
	icon = 'modular_bluemoon/fluffs/icons/obj/melee.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/melee_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/melee_righthand.dmi'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/kitchen/knife/combat/scream_knife)

//////////////////////////////////////////////////

/obj/item/modkit/trenchknife_kit
	name = "Trench Knife Kit"
	desc = "Модкомплект для превращения кухонного ножа в траншейный нож."
	product = /obj/item/kitchen/knife/trenchknife
	fromitem = list(/obj/item/kitchen/knife)

/obj/item/kitchen/knife/trenchknife
	name = "Trench Knife"
	desc = "Для своего 600-летнего возраста этот артефакт Первой мировой войны сохранился великолепно. Массивная латунная рукоять-кастет покрыта благородной темной патиной, но не имеет ни единой трещины. Четыре кольца с шипами до сих пор идеально ложатся на пальцы"
	icon = 'modular_bluemoon/fluffs/icons/obj/kitchen.dmi'
	icon_state = "knife"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/kitchen/knife/trenchknife)

//////////////////////////////////////////////////

/obj/item/modkit/bowie_kit
	name = "Bowie Knife Kit"
	desc = "Модкит для превращения боевого ножа в нож Боуи."
	product = /obj/item/kitchen/knife/combat/bowie
	fromitem = list(/obj/item/kitchen/knife/combat)

/obj/item/kitchen/knife/combat/bowie
	name = "Bowie Knife"
	desc = "Культовый тяжелый тесак, который спустя шесть веков полностью сохранил свою брутальную функциональность. Характерный хищный скос обуха и массивная стальная гарда не расшатались от времени."
	icon = 'modular_bluemoon/fluffs/icons/obj/kitchen.dmi'
	icon_state = "buckknife"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/kitchen/knife/combat/bowie)

/obj/item/melee/baton/stunsword/melatonin
	name = "Dunwall Folding Stun-Sword"
	desc = "Раритетное оружие, выполненное на заказ по сложной складной схеме, неуловимо напоминающей клинок лорда-защитника Дануолла. Оно оснащено компактной деревянной рукоятью со стальным кольцом на торце для быстрого извлечения из поясных ножен. Внутрь рукояти аккуратно встроены батарея и индикатор заряда. Острое лезвие угрожающе переливается искрами бледно-синей электрической энергии, которая, вопреки хищному и смертоносному виду клинка, предназначена лишь для мгновенного оглушения цели."
	icon = 'modular_bluemoon/fluffs/icons/obj/melee.dmi'
	icon_state = "melatonin_stunsword"
	item_state = "melatonin_stunsword"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	turn_on_sound = 'modular_bluemoon/fluffs/sound/weapon/stunblade.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/baton/stunsword/melatonin)

/obj/item/melee/baton/stunsword/melatonin/update_icon_state()
	. = ..()
	if(turned_on)
		icon_state = "melatonin_stunsword_on"
		item_state = "melatonin_stunsword_on"
	else if(!cell)
		icon_state = "melatonin_stunsword_no_cell"
		item_state = "melatonin_stunsword_no_cell"
	else
		icon_state = "melatonin_stunsword"
		item_state = "melatonin_stunsword"

/obj/item/modkit/melatonin_stunsword_kit
	name = "Dunwall Folding Stun-Sword Kit"
	desc = "Модкомплект для превращения электрошокового меча в складной электрошоковый меч Данволла."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "melatonin_modkit"
	product = /obj/item/melee/baton/stunsword/melatonin
	fromitem = list(/obj/item/melee/baton/stunsword)

/obj/item/modkit/katana_kit
	name = "Stun-Katana Kit"
	desc = "Модкомплект для превращения электрошокового меча в электрошоковую катану."
	icon_state = "stun-katana_kit"
	product = /obj/item/melee/baton/stunsword/stunkatana
	fromitem = list(/obj/item/melee/baton/stunsword)

#define STUNKATANA_BASE_STATE "stunkatana"

/obj/item/melee/baton/stunsword/stunkatana
	name = "\improper Stun-Katana"
	desc = "Оружие специальных подразделений ЧВК \"Конкорд\", способное одним только ударом разрезать мехов словно раскалённый нож масло... Ах, было бы славно, если бы он и оставался таким. К сожалению, из-за политики ПАКТа, максимальная сила режущей энерго-кромки выставлена на 1-2 процента, а предоставляемые энергоячейки едва ли могут сравниться с боевыми образцами, что делает этот поистинне мощный клинок лишь средством нелетального задержания с ноткой хайтека и напыщенности."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = STUNKATANA_BASE_STATE
	item_state = STUNKATANA_BASE_STATE
	turn_on_sound = 'modular_bluemoon/fluffs/sound/weapon/stunblade.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/baton/stunsword/stunkatana)

/obj/item/melee/baton/stunsword/stunkatana/switch_status(new_status, silent)
	var/old_status = turned_on
	. = ..()
	if(turned_on != old_status)
		switch_light()

/obj/item/melee/baton/stunsword/stunkatana/common_baton_melee(mob/M, mob/living/user, shoving = FALSE)
	. = ..()
	// После удара — обновляем иконку и свет по текущему заряду.
	update_icon_state()
	switch_light()

/obj/item/melee/baton/stunsword/stunkatana/update_icon_state()
	if(!cell)
		icon_state = "[STUNKATANA_BASE_STATE]-nocell"
		item_state = STUNKATANA_BASE_STATE
		return

	if(cell.charge <= 0)
		icon_state = "[STUNKATANA_BASE_STATE]-nocharge"
		item_state = STUNKATANA_BASE_STATE
		return

	var/charge_percent = cell.charge / cell.maxcharge
	if(turned_on)
		if(charge_percent > 0.5)
			icon_state = "[STUNKATANA_BASE_STATE]-on"
			item_state = "[STUNKATANA_BASE_STATE]_active"
		else
			icon_state = "[STUNKATANA_BASE_STATE]-on-half"
			item_state = "[STUNKATANA_BASE_STATE]_half"
	else
		icon_state = "[STUNKATANA_BASE_STATE]-off[charge_percent <= 0.5 ? "-half" : ""]"
		item_state = STUNKATANA_BASE_STATE

/obj/item/melee/baton/stunsword/stunkatana/proc/switch_light()
	if(!cell)
		set_light(0)
		return

	if(turned_on)
		if(cell.charge <= 0)
			set_light(3, 0.9, "#ff0000")
		else
			var/charge_percent = cell.charge / cell.maxcharge
			if(charge_percent > 0.5)
				set_light(3, 0.9, "#B6EEE9")
			else
				set_light(3, 0.9, "#D9CD8E")
	else
		set_light(0)

#undef STUNKATANA_BASE_STATE

/obj/item/restraints/legcuffs/bola/energy/melatonin
	name = "Entangling Bola"
	desc = "Грубая самодельная бола, на концах которой вместо грузов закреплены каменные волчьи лапы. Следы ручной работы видны повсюду — неровная обработка камня, потёртая верёвка и крепления, сделанные наспех."
	icon_state = "melatonin_bola"
	item_state = "melatonin_bola"
	hitsound = 'modular_bluemoon/fluffs/sound/Entangling_Bola_hit.ogg'
	icon = 'modular_bluemoon/fluffs/icons/obj/items.dmi'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/restraints/legcuffs/bola/energy/melatonin)

/obj/item/restraints/legcuffs/bola/energy/melatonin/Initialize(mapload)
	. = ..()
	update_icon()

/obj/item/restraints/legcuffs/bola/energy/melatonin/Moved(atom/oldloc, dir, forced)
	. = ..()
	update_icon()

/obj/item/restraints/legcuffs/bola/energy/melatonin/update_icon_state()
	. = ..()
	icon_state = "melatonin_bola[isturf(loc) ? "_flying" : ""]"

/obj/item/restraints/legcuffs/bola/energy/melatonin/ensnare(mob/living/carbon/C) // оверрайд для изменения звука, более ничего не изменено
	if(can_apply_to_legs(C) && !C.legcuffed && C.get_num_legs(FALSE) >= 2)
		visible_message("<span class='danger'>\The [src] опутывает [C]!</span>")
		C.legcuffed = src
		forceMove(C)
		item_state = "melatonin_bola"
		if(ishuman(C))
			if(C.dna?.species && (DIGITIGRADE in C.dna.species.species_traits))
				item_state = "melatonin_bola_digi"
		C.update_equipment_speed_mods()
		C.update_inv_legcuffed()
		SSblackbox.record_feedback("tally", "handcuffs", 1, type)
		to_chat(C, "<span class='userdanger'>\The [src] опутывает вас!</span>")
		C.Knockdown(knockdown)
		playsound(src, 'modular_bluemoon/fluffs/sound/Entangling_Bola_hit.ogg', 50, TRUE)
		C.apply_status_effect(/datum/status_effect/bola_snared)

/obj/item/restraints/legcuffs/bola/energy/melatonin/throw_at(atom/target, range, speed, mob/thrower, spin=1, diagonals_first = 0, datum/callback/callback, quickstart = TRUE) // оверрайд для изменения звука, более ничего не изменено
	if(!..())
		return
	playsound(src.loc,'modular_bluemoon/fluffs/sound/Entangling_Bola_throwing.ogg', 75, 1)

/obj/item/restraints/legcuffs/bola/energy/melatonin/on_removed() // оверрайд, чтобы убрать искры
	qdel(src)

/obj/item/modkit/entangling_bola_kit
	name = "Entangling Bola Kit"
	desc = "Модкит для превращения энергетического бола в опутывающую болу."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "melatonin_modkit"
	product = /obj/item/restraints/legcuffs/bola/energy/melatonin
	fromitem = list(/obj/item/restraints/legcuffs/bola/energy)

/obj/item/modkit/nul_kit
	name = "Nul Kit"
	desc = "Модкит для превращения боевого ножа в Меч Нула."
	product = /obj/item/kitchen/knife/combat/nul
	fromitem = list(/obj/item/kitchen/knife/combat)

/obj/item/kitchen/knife/combat/nul
	name = "\improper Sword of Nul"
	desc = "Короткое прямое бронзовое лезвие, однако оружие слегка позеленело от времени. Он по прежнему острый, очень острый, острее даже тончайшей стали. Фактически, меч острее, чем теоретически возможно для бронзового оружия. На нем отсутствуют какие-либо украшения, за исключение грубо выполненного черепа, вырезанного посередине рукояти. Когда-то рукоять была обернута кожей или тканью, которая со временем сгнила, оставив только голый металл. Поговаривают, его выковал сам Драконскир, могущественный демон, где-то в третьем тысячелетии до нашей эры для защиты города Ур от вторгшихся сил военачальника Урлона из Урука."
	item_state = "sword-nul"
	icon_state = "sword-nul"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/kitchen/knife/combat/nul)

/obj/item/kitchen/knife/combat/nul/Initialize(mapload)
	.=..()
	set_light(3, 0.9, "#1D6416")
