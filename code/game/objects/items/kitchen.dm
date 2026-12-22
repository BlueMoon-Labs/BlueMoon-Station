/* Kitchen tools
 * Contains:
 *		Fork
 *		Kitchen knives
 *		Ritual Knife
 *		Bloodletter
 *		Butcher's cleaver
 *		Combat Knife
 *		Rolling Pins
 */

/obj/item/kitchen
	icon = 'icons/obj/kitchen.dmi'
	lefthand_file = 'icons/mob/inhands/equipment/kitchen_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/kitchen_righthand.dmi'

/obj/item/kitchen/fork
	armor_type = /datum/armor/none
	name = "fork"
	desc = "Остроконечный."
	icon_state = "fork"
	force = 4
	w_class = WEIGHT_CLASS_TINY
	throwforce = 0
	throw_speed = 3
	throw_range = 5
	custom_materials = list(/datum/material/iron=80)
	flags_1 = CONDUCT_1
	attack_verb = list("attacked", "stabbed", "poked")
	hitsound = 'sound/weapons/bladeslice.ogg'
	sharpness = SHARP_POINTY
	var/datum/reagent/forkload //used to eat omelette

/obj/item/kitchen/fork/suicide_act(mob/living/carbon/user)
	user.visible_message("<span class='suicide'>[user] stabs \the [src] into [user.ru_ego()] chest! It looks like [user.ru_who()] trying to take a bite out of себя!</span>")
	playsound(src, 'sound/items/eatfood.ogg', 50, 1)
	return BRUTELOSS

/obj/item/kitchen/fork/attack(mob/living/carbon/M, mob/living/carbon/user)
	if(!istype(M))
		return ..()

	if(forkload)
		if(M == user)
			M.visible_message("<span class='notice'>[user] eats a delicious forkful of omelette!</span>")
			M.reagents.add_reagent(forkload.type, 1)
		else
			M.visible_message("<span class='notice'>[user] feeds [M] a delicious forkful of omelette!</span>")
			M.reagents.add_reagent(forkload.type, 1)
		icon_state = "fork"
		forkload = null

	else if(user.zone_selected == BODY_ZONE_PRECISE_EYES)
		return eyestab(M,user)
	else
		return ..()

/obj/item/kitchen/fork/throwing
	name = "throwing fork"
	desc = "Вилка, идеально заточенная, что делает ее отличным оружием для метания."
	throwforce = 15
	throw_speed = 4
	throw_range = 6
	embedding = list("pain_mult" = 2, "embed_chance" = 100, "fall_chance" = 0, "embed_chance_turf_mod" = 15)
	sharpness = SHARP_EDGED

/obj/item/kitchen/spoon
	armor_type = /datum/armor/none
	name = "spoon"
	desc = "Только будьте осторожны, чтобы еда не расплавила ложку раньше."
	icon_state = "spoon"
	w_class = WEIGHT_CLASS_TINY
	flags_1 = CONDUCT_1
	force = 2
	throw_speed = 3
	throw_range = 5
	attack_verb_simple = list("whack", "spoon", "tap")
	attack_verb_continuous = list("whacks", "spoons", "taps")
	custom_materials = list(/datum/material/iron=120)
	tool_behaviour = TOOL_MINING
	toolspeed = 25 // Literally 25 times worse than the base pickaxe

/obj/item/kitchen/knife
	name = "kitchen knife"
	icon_state = "knife"
	desc = "Поварской нож общего назначения производства SpaceCook Incorporated. Гарантированно останется острым на долгие годы."
	flags_1 = CONDUCT_1
	force = 10
	w_class = WEIGHT_CLASS_SMALL
	throwforce = 10
	hitsound = 'sound/weapons/bladeslice.ogg'
	throw_speed = 3
	throw_range = 6
	custom_materials = list(/datum/material/iron=12000)
	attack_verb = list("slashed", "stabbed", "sliced", "torn", "ripped", "diced", "cut")
	sharpness = SHARP_POINTY
	armor_type = /datum/armor/clothing_and_general_objects
	var/bayonet = FALSE	//Can this be attached to a gun?
	wound_bonus = 6
	bare_wound_bonus = 10
	tool_behaviour = TOOL_KNIFE
	custom_price = PRICE_NORMAL

/obj/item/kitchen/knife/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/butchering, 80 - force, 100, force - 10) //bonus chance increases depending on force

/obj/item/kitchen/knife/attack(mob/living/carbon/M, mob/living/carbon/user)
	if(user.zone_selected == BODY_ZONE_PRECISE_EYES)
		return eyestab(M,user)
	else
		return ..()

/obj/item/kitchen/knife/suicide_act(mob/user)
	user.visible_message(pick("<span class='suicide'>[user] is slitting [user.ru_ego()] wrists with the [src.name]! It looks like [user.p_theyre()] trying to commit suicide.</span>", \
						"<span class='suicide'>[user] is slitting [user.ru_ego()] throat with the [src.name]! It looks like [user.p_theyre()] trying to commit suicide.</span>", \
						"<span class='suicide'>[user] is slitting [user.ru_ego()] stomach open with the [src.name]! It looks like [user.ru_who()] trying to commit seppuku.</span>"))
	return (BRUTELOSS)

/obj/item/kitchen/efink
	name = "E-Fink"
	icon_state = "efink"
	desc = "E-Fink — продукт компании Mending Solutions Inc. К сожалению, он может восстанавливать только нарезанное мясо, фрукты и тесто до исходного состояния. Разделка невозможна."
	flags_1 = CONDUCT_1
	force = 10
	w_class = WEIGHT_CLASS_SMALL
	throwforce = 10
	hitsound = 'sound/weapons/bladesliceb.ogg'
	throw_speed = 3
	throw_range = 6
	custom_materials = list(/datum/material/iron=12000)
	attack_verb = list("slashed", "stabbed", "sliced", "torn", "ripped", "diced", "cut")
	sharpness = SHARP_POINTY
	armor_type = /datum/armor/clothing_and_general_objects
	var/bayonet = FALSE	//Can this be attached to a gun?
	wound_bonus = 6
	bare_wound_bonus = 10
	custom_price = PRICE_NORMAL

/obj/item/kitchen/efink/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/butchering, 80 - force, 100, force - 10) //bonus chance increases depending on force

/obj/item/kitchen/efink/attack(mob/living/carbon/M, mob/living/carbon/user)
	if(user.zone_selected == BODY_ZONE_PRECISE_EYES)
		return eyestab(M,user)
	else
		return ..()

/obj/item/kitchen/efink/suicide_act(mob/user)
	user.visible_message(pick("<span class='suicide'>[user] is slitting [user.ru_ego()] wrists with the [src.name]! It looks like [user.p_theyre()] trying to commit suicide.</span>", \
						"<span class='suicide'>[user] is slitting [user.ru_ego()] throat with the [src.name]! It looks like [user.p_theyre()] trying to commit suicide.</span>", \
						"<span class='suicide'>[user] is slitting [user.ru_ego()] stomach open with the [src.name]! It looks like [user.ru_who()] trying to commit seppuku.</span>"))
	return (BRUTELOSS)

/obj/item/kitchen/knife/ritual
	name = "ritual knife"
	desc = "Неземные энергии, которые когда-то питали этот клинок, теперь дремлют."
	icon = 'icons/obj/wizard.dmi'
	icon_state = "render"
	item_state = "knife"
	lefthand_file = 'icons/mob/inhands/equipment/kitchen_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/kitchen_righthand.dmi'
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/kitchen/knife/bloodletter
	name = "bloodletter"
	desc = "Кинжал оккультного вида, холодный на ощупь. Каким-то образом безупречный шар на навершии целиком сделан из жидкой крови."
	icon = 'icons/obj/ice_moon/artifacts.dmi'
	icon_state = "bloodletter"
	w_class = WEIGHT_CLASS_NORMAL
	/// Bleed stacks applied when an organic mob target is hit
	var/bleed_stacks_per_hit = 3

/obj/item/kitchen/knife/bloodletter/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(!isliving(target) || !proximity_flag)
		return
	var/mob/living/M = target
	if(!(M.mob_biotypes & MOB_ORGANIC))
		return
	var/datum/status_effect/stacking/saw_bleed/bloodletting/B = M.has_status_effect(/datum/status_effect/stacking/saw_bleed/bloodletting)
	if(!B)
		M.apply_status_effect(/datum/status_effect/stacking/saw_bleed/bloodletting, bleed_stacks_per_hit)
	else
		B.add_stacks(bleed_stacks_per_hit)

/obj/item/kitchen/knife/butcher
	name = "butcher's cleaver"
	icon_state = "butch"
	desc = "Огромная вещь, используемая для измельчения и измельчения мяса. Сюда входят клоуны и побочные продукты клоунов."
	flags_1 = CONDUCT_1
	force = 15
	throwforce = 10
	custom_materials = list(/datum/material/iron=18000)
	attack_verb = list("cleaved", "slashed", "stabbed", "sliced", "torn", "ripped", "diced", "cut")
	w_class = WEIGHT_CLASS_NORMAL
	wound_bonus = 6
	bare_wound_bonus = 13
	custom_price = PRICE_EXPENSIVE

/obj/item/kitchen/knife/combat
	name = "combat knife"
	icon_state = "buckknife"
	item_state = "knife"
	desc = "Универсальный боевой нож выживания."
	embedding = list("pain_mult" = 4, "embed_chance" = 65, "fall_chance" = 10, "ignore_throwspeed_threshold" = TRUE)
	force = 20
	throwforce = 16
	armour_penetration = MELEE_AP_COMBAT
	wound_bonus = 8
	bare_wound_bonus = 11
	attack_verb = list("slashed", "stabbed", "sliced", "torn", "ripped", "cut")
	bayonet = TRUE

/obj/item/kitchen/knife/combat/survival
	name = "survival knife"
	icon_state = "survivalknife"
	item_state = "knife"
	desc = "Нож выживания охотничьего класса."
	embedding = list("pain_mult" = 4, "embed_chance" = 35, "fall_chance" = 10)
	force = 15
	throwforce = 15
	wound_bonus = 6
	bare_wound_bonus = 11
	bayonet = TRUE

/obj/item/kitchen/knife/combat/survival/knuckledagger
	name = "survival dagger"
	icon_state = "glaive-dagger"
	desc = "Усовершенствованный кинжал для выживания охотничьего уровня с ярким светом и цевьем, которое делает его более удобным для эффективной бойни."
	actions_types = list(/datum/action/item_action/toggle_light)
	light_on = FALSE
	var/brightness_on = 7

/obj/item/kitchen/knife/combat/survival/knuckledagger/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/butchering, 30, 130, 20) // it's good for butchering stuff

/obj/item/kitchen/knife/combat/survival/knuckledagger/ui_action_click(mob/user, actiontype)
	set_light_on(!light_on) // сеттер вместо сырой записи: сигналы + независимость от порядка с update_brightness
	playsound(user, 'sound/weapons/empty.ogg', 100, TRUE)
	update_brightness(user)
	update_icon()

/obj/item/kitchen/knife/combat/survival/knuckledagger/proc/update_brightness(mob/user = null)
	if(light_on)
		set_light(brightness_on)
	else
		set_light(0)

/obj/item/kitchen/knife/combat/survival/knuckledagger/update_overlays()
	. = ..()
	if(light_on)
		. += "[icon_state]_lit"

/obj/item/kitchen/knife/combat/bone
	name = "bone dagger"
	item_state = "bone_knife0"
	icon_state = "bone_knife0"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	desc = "Заостренная кость. Минимум выживания."
	embedding = list("pain_mult" = 4, "embed_chance" = 35, "fall_chance" = 10)
	force = 15
	throwforce = 15
	custom_materials = null

/obj/item/kitchen/knife/combat/bone/ritual
	name = "dueling dagger"
	item_state = "bone_ritual1"
	icon_state = "bone_ritual1"
	desc = "Дуэльный кинжал племени Эшволкеров. Когда слова теряют всякий смысл."

/obj/item/kitchen/knife/combat/bone/plastic
	name = "plastic knife"
	desc = "Пластиковый нож. Достаточно безвреден для чего-либо."
	force = 1
	throwforce = 1
	bayonet = FALSE

/obj/item/kitchen/knife/combat/cyborg
	name = "cyborg knife"
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "knife"
	desc = "Пластиковый нож, установленный на киборгах. Чрезвычайно острый и прочный."

/obj/item/kitchen/knife/shiv
	name = "glass shiv"
	icon = 'icons/obj/shards.dmi'
	icon_state = "shiv"
	item_state = "shiv"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	desc = "Импровизированная стеклянная ножница."
	force = 8
	throwforce = 12//fuck git
	attack_verb = list("shanked", "shivved")
	armor_type = /datum/armor/none
	custom_materials = list(/datum/material/glass=400)

/obj/item/kitchen/knife/shiv/carrot
	name = "carrot shiv"
	icon_state = "carrotshiv"
	item_state = "carrotshiv"
	icon = 'icons/obj/kitchen.dmi'
	desc = "В отличие от другой моркови, вам, вероятно, следует держать ее подальше от глаз."
	custom_materials = null

/obj/item/kitchen/knife/shiv/plasma
	armor_type = /datum/armor/plasma_and_titanium
	name = "plasma shiv"
	icon_state = "plasmashiv"
	item_state = "plasmashiv"
	desc = "Импровизированная плазменная стеклянная заточка."
	force = 9
	throwforce = 13
	custom_materials = list(/datum/material/glass=SHEET_MATERIAL_AMOUNT *4, /datum/material/plasma=SHEET_MATERIAL_AMOUNT * 2)

/obj/item/kitchen/knife/shiv/titanium
	armor_type = /datum/armor/plasma_and_titanium
	name = "titanium shiv"
	icon_state = "titaniumshiv"
	item_state = "titaniumshiv"
	desc = "Импровизированная стеклянная заточка, наполненная титаном."
	throwforce = 14
	throw_range = 7
	wound_bonus = 7
	custom_materials = list(/datum/material/glass=SHEET_MATERIAL_AMOUNT * 4, /datum/material/titanium=SHEET_MATERIAL_AMOUNT * 2)

/obj/item/kitchen/knife/shiv/plastitanium
	armor_type = /datum/armor/plastitanium
	name = "plastitanium shiv"
	icon_state = "plastitaniumshiv"
	item_state = "plastitaniumshiv"
	desc = "Импровизированная заточка для плазменного стекла, наполненная титаном."
	force = 10
	throwforce = 15
	throw_speed = 4
	throw_range = 8
	wound_bonus = 6
	bare_wound_bonus = 16
	custom_materials = list(/datum/material/glass= SHEET_MATERIAL_AMOUNT * 4, /datum/material/alloy/plastitanium= SHEET_MATERIAL_AMOUNT * 2)

/obj/item/kitchen/knife/shiv/carrot/suicide_act(mob/living/carbon/user)
	user.visible_message("<span class='suicide'>[user] forcefully drives \the [src] into [user.ru_ego()] eye! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	return BRUTELOSS

/obj/item/kitchen/rollingpin
	name = "rolling pin"
	desc = "Используется, чтобы вырубить бармена."
	icon_state = "rolling_pin"
	force = 8
	throwforce = 5
	throw_speed = 3
	throw_range = 7
	w_class = WEIGHT_CLASS_NORMAL
	tool_behaviour = TOOL_ROLLINGPIN
	custom_materials = list(/datum/material/wood = MINERAL_MATERIAL_AMOUNT * 1.5)
	attack_verb = list("bashed", "battered", "bludgeoned", "thrashed", "whacked")
	custom_price = PRICE_ALMOST_CHEAP
	pickup_sound = 'sound/items/rolling_pin/rolling_pin_pickup.ogg'
	drop_sound = 'sound/items/rolling_pin/rolling_pin_drop.ogg'

/obj/item/kitchen/rollingpin/suicide_act(mob/living/carbon/user)
	user.visible_message("<span class='suicide'>[user] begins flattening [user.ru_ego()] head with \the [src]! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	return BRUTELOSS

/obj/item/kitchen/unrollingpin
	name = "unrolling pin"
	desc = "На случай, если вы случайно что-то сплющили."
	icon_state = "unrolling_pin"
	force = 8
	throwforce = 5
	throw_speed = 3
	throw_range = 7
	w_class = WEIGHT_CLASS_NORMAL
	tool_behaviour = TOOL_UNROLLINGPIN
	custom_materials = list(/datum/material/wood = MINERAL_MATERIAL_AMOUNT * 1.5)
	attack_verb = list("bashed", "battered", "bludgeoned", "thrashed", "whacked")
	custom_price = PRICE_ALMOST_CHEAP
	pickup_sound = 'sound/items/rolling_pin/rolling_pin_pickup.ogg'
	drop_sound = 'sound/items/rolling_pin/rolling_pin_drop.ogg'

/obj/item/kitchen/unrollingpin/suicide_act(mob/living/carbon/user)
	user.visible_message("<span class='suicide'>[user] begins unflattening [user.ru_ego()] head with \the [src]! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	return BRUTELOSS

/* Trays  moved to /obj/item/storage/bag */

/obj/item/kitchen/knife/scimitar
	name = "scimitar knife"
	desc = "Нож, используемый для чистой разделки мяса. Его острый как бритва край был заточен для разделки мяса, но на протяжении многих лет за ним плохо ухаживали."
	attack_verb = list("cleaved", "slashed", "stabbed", "sliced", "torn", "ripped", "diced", "cut")

/obj/item/kitchen/knife/scimitar/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/butchering, 90 - force, 100, force - 60) //bonus chance increases depending on force
