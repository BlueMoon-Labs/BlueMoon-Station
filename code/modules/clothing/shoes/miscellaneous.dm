/obj/item/clothing/shoes/proc/step_action() //this was made to rewrite clown shoes squeaking
	SEND_SIGNAL(src, COMSIG_SHOES_STEP_ACTION)

/obj/item/clothing/shoes/sneakers/mime
	name = "mime shoes"
	icon_state = "mime"

/obj/item/clothing/shoes/combat //basic syndicate combat boots for nuke ops and mob corpses
	name = "Combat Boots"
	desc = "Лёгкие и удобные боевые ботинки."
	icon_state = "combat"
	item_state = "jackboots"
	lefthand_file = 'icons/mob/inhands/equipment/security_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/security_righthand.dmi'
	armor_type = /datum/armor/shoe_combat
	strip_delay = 70
	resistance_flags = NONE
	permeability_coefficient = 0.05 //Thick soles, and covers the ankle
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/shoes
	lace_time = 12 SECONDS

/obj/item/clothing/shoes/combat/sneakboots
	name = "insidious sneakboots"
	desc = "Пара коварных ботинок на специальной шумопоглощающей подошве, слегка заглушающей ваши шаги. Они были бы абсолютно идеальны для скрытных операций, если бы не культовый стиль Синдиката."
	icon_state = "sneakboots"
	item_state = "sneakboots"
	resistance_flags = FIRE_PROOF |  ACID_PROOF
	clothing_flags = NOSLIP

/obj/item/clothing/shoes/combat/sneakboots/equipped(mob/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_FEET)
		ADD_TRAIT(user, TRAIT_SILENT_STEP, SHOES_TRAIT)

/obj/item/clothing/shoes/combat/sneakboots/dropped(mob/user)
	. = ..()
	REMOVE_TRAIT(user, TRAIT_SILENT_STEP, SHOES_TRAIT)

/obj/item/clothing/shoes/combat/swat //overpowered boots for death squads
	name = "\improper SWAT boots"
	desc = "Лёгкие боевые ботинки, совсем не стесняющие движений."
	permeability_coefficient = 0.01
	clothing_flags = NOSLIP | NOSLIP_ICE
	armor_type = /datum/armor/shoe_swat

/obj/item/clothing/shoes/combat/swat/knife

/obj/item/clothing/shoes/combat/swat/knife/Initialize()
	. = ..()
	new /obj/item/kitchen/knife/combat(src)

/obj/item/clothing/shoes/sandal
	desc = "Пара довольно простых деревянных сандалий."
	name = "sandals"
	icon_state = "wizard"
	custom_materials = list(/datum/material/wood = MINERAL_MATERIAL_AMOUNT * 0.5)
	strip_delay = 50
	equip_delay_other = 50
	permeability_coefficient = 0.9
	can_be_tied = FALSE

/obj/item/clothing/shoes/sandal/marisa
	desc = "Пара волшебных черных туфель."
	name = "magic shoes"
	icon_state = "black"
	resistance_flags = FIRE_PROOF |  ACID_PROOF

/obj/item/clothing/shoes/sandal/magic
	name = "magical sandals"
	desc = "Пара сандалий, пропитанных магией."
	resistance_flags = FIRE_PROOF |  ACID_PROOF

/obj/item/clothing/shoes/galoshes
	desc = "Пара желтых резиновых сапог, предназначенных для предотвращения скольжения на мокрой поверхности."
	name = "galoshes"
	icon_state = "galoshes"
	permeability_coefficient = 0.01
	clothing_flags = NOSLIP
	slowdown = SHOES_SLOWDOWN+1
	strip_delay = 50
	equip_delay_other = 50
	resistance_flags = NONE
	armor_type = /datum/armor/galoshes
	custom_price = PRICE_ABOVE_EXPENSIVE
	can_be_tied = FALSE

/obj/item/clothing/shoes/galoshes/dry
	name = "absorbent galoshes"
	desc = "Пара оранжевых резиновых сапог, которые не дают поскользнуться на мокрой поверхности и заодно высушивают её."
	icon_state = "galoshes_dry"

/obj/item/clothing/shoes/sneakers/noslip
	desc = "Пара черных туфель, подошвы у них как у галош, поэтому поскользнуться на мокрой поверхности невозможно."
	name = "black shoes"
	icon_state = "black"
	permeability_coefficient = 0.30
	clothing_flags = NOSLIP
	strip_delay = 50
	equip_delay_other = 50
	resistance_flags = NONE

/obj/item/clothing/shoes/galoshes/dry/step_action()
	var/turf/open/t_loc = get_turf(src)
	SEND_SIGNAL(t_loc, COMSIG_TURF_MAKE_DRY, TURF_WET_WATER, TRUE, INFINITY)

/obj/item/clothing/shoes/clown_shoes
	desc = "Стандартные клоунские туфли шутника. Блин, они огромные! Ctrl-клик включает или отключает подавление походки вразвалку."
	name = "clown shoes"
	icon_state = "clown_shoes"
	slowdown = SHOES_SLOWDOWN+1
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/shoes/clown
	lace_time = 20 SECONDS // how the hell do these laces even work??
	var/enabled_waddle = TRUE

/obj/item/clothing/shoes/clown_shoes/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/effects/clownstep1.ogg'=1,'sound/effects/clownstep2.ogg'=1), 50)

/obj/item/clothing/shoes/clown_shoes/examine(mob/user)
	. = ..()
	. += span_notice("<b>Ctrl-click</b> to [enabled_waddle ? "disable" : "enable"] waddle dampeners.")

/obj/item/clothing/shoes/clown_shoes/equipped(mob/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_FEET)
		if(enabled_waddle)
			ADD_TRAIT(user, TRAIT_WADDLING, CLOTHING_TRAIT)
			user.LoadComponent(/datum/component/waddling)
		if(user.mind && HAS_TRAIT(user.mind, TRAIT_CLOWN_MENTALITY))
			SEND_SIGNAL(user, COMSIG_CLEAR_MOOD_EVENT, "noshoes")

/obj/item/clothing/shoes/clown_shoes/dropped(mob/user)
	. = ..()
	REMOVE_TRAIT(user, TRAIT_WADDLING, CLOTHING_TRAIT)
	if(!HAS_TRAIT(user, TRAIT_WADDLING))
		var/datum/component/waddling = user.GetComponent(/datum/component/waddling)
		waddling?.RemoveComponent()
	if(user.mind && HAS_TRAIT(user.mind, TRAIT_CLOWN_MENTALITY))
		SEND_SIGNAL(user, COMSIG_ADD_MOOD_EVENT, "noshoes", /datum/mood_event/noshoes)

/obj/item/clothing/shoes/clown_shoes/CtrlClick(mob/living/user)
	if(!isliving(user))
		return
	if(user.get_active_held_item() != src)
		to_chat(user, "<span class='warning'>You must hold the [src] in your hand to do this!</span>")
		return
	if (!enabled_waddle)
		to_chat(user, "<span class='notice'>You switch off the waddle dampeners!</span>")
		enabled_waddle = TRUE
	else
		to_chat(user, "<span class='notice'>You switch on the waddle dampeners!</span>")
		enabled_waddle = FALSE

/obj/item/clothing/shoes/clown_shoes/jester
	name = "jester shoes"
	desc = "Туфли придворного шута, обновленные с использованием современной технологии скрипа."
	icon_state = "jester_shoes"

/obj/item/clothing/shoes/jackboots
	name = "jackboots"
	desc = "Сапоги бренда НаноТрейзен для всех ваших потребностей, связанных с сапогами. От настоящего боя до крутых тактических ролевых игр — удовлетворение гарантировано."
	icon_state = "jackboots"
	lefthand_file = 'icons/mob/inhands/equipment/security_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/security_righthand.dmi'
	strip_delay = 50
	equip_delay_other = 50
	resistance_flags = NONE
	permeability_coefficient = 0.05 //Thick soles, and covers the ankle
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/shoes
	lace_time = 12 SECONDS

/obj/item/clothing/shoes/jackboots/Initialize()
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/effects/footstep/sec_boots-1.ogg' = 1,'sound/effects/footstep/sec_boots-2.ogg' = 1), 75)

/obj/item/clothing/shoes/jackboots/sec
	name = "Security Jackboots"
	desc = "Штатные боевые ботинки СБ производства НаноТрейзен для боевых сценариев или боевых ситуаций. Сплошные боевые действия, без перерыва."
	icon_state = "jackboots_sec"
	armor_type = /datum/armor/shoe_sec// BLUEMOON ADD no armor = applying bare wound bonus. These boots now are between CBRN and MOPP

/obj/item/clothing/shoes/jackboots/black
	name = "dark jackboots"
	desc = "Штатные боевые ботинки СБ производства НаноТрейзен для боевых сценариев или боевых ситуаций. Полностью чёрные."
	icon_state = "blackjack"

/obj/item/clothing/shoes/jackboots/alliance
	name = "Alliance Jackboots"
	desc = "Берцовые Ботинки для представителей Вселенского Союза."
	icon_state = "wjboots"

/obj/item/clothing/shoes/jackboots/alliance/Initialize()
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/effects/suitstep1.ogg' = 1,'sound/effects/suitstep2.ogg' = 1), 75)

/obj/item/clothing/shoes/jackboots/fast
	slowdown = -1

/obj/item/clothing/shoes/winterboots
	name = "winter boots"
	desc = "Сапоги на подкладке из «синтетического» меха животных."
	icon_state = "winterboots"
	permeability_coefficient = 0.15
	cold_protection = FEET|LEGS
	min_cold_protection_temperature = SHOES_MIN_TEMP_PROTECT
	heat_protection = FEET|LEGS
	max_heat_protection_temperature = SHOES_MAX_TEMP_PROTECT
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/shoes
	lace_time = 8 SECONDS

/obj/item/clothing/shoes/winterboots/ice_boots
	name = "ice hiking boots"
	desc = "Пара зимних ботинок со специальными зацепами на подошвах, не дающими поскользнуться на обледенелой поверхности."
	icon_state = "iceboots"
	item_state = "iceboots"
	clothing_flags = NOSLIP_ICE

/obj/item/clothing/shoes/winterboots/christmasbootsr
	name = "red christmas boots"
	desc = "Пара пушистых красных рождественских сапожек!"
	icon_state = "christmasbootsr"

/obj/item/clothing/shoes/winterboots/christmasbootsg
	name = "green christmas boots"
	desc = "Пара пушистых зеленых рождественских сапожек!"
	icon_state = "christmasbootsg"

/obj/item/clothing/shoes/winterboots/santaboots
	name = "santa boots"
	desc = "Пара сапожек Санты! Как традиционно!!"
	icon_state = "santaboots"

/obj/item/clothing/shoes/workboots
	name = "work boots"
	desc = "Штатные рабочие ботинки инженеров НаноТрейзен на шнуровке для настоящих работяг."
	icon_state = "workboots"
	lefthand_file = 'icons/mob/inhands/equipment/security_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/security_righthand.dmi'
	permeability_coefficient = 0.15
	strip_delay = 40
	equip_delay_other = 40
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/shoes
	lace_time = 8 SECONDS

/obj/item/clothing/shoes/workboots/mining
	name = "mining boots"
	desc = "Шахтёрские ботинки со стальными подносками для работы в опасных условиях. Отлично защищают пальцы ног от раздавливания."
	icon_state = "explorer"
	cold_protection = FEET|LEGS
	min_cold_protection_temperature = SHOES_MIN_TEMP_PROTECT
	heat_protection = FEET|LEGS
	max_heat_protection_temperature = SHOES_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF
	lace_time = 10 SECONDS

/obj/item/clothing/shoes/cult
	name = "\improper Nar'Sien invoker boots"
	desc = "Пара ботинок, которые носят последователи Нар'Си."
	icon_state = "cult"
	cold_protection = FEET
	min_cold_protection_temperature = SHOES_MIN_TEMP_PROTECT
	heat_protection = FEET
	max_heat_protection_temperature = SHOES_MAX_TEMP_PROTECT
	lace_time = 10 SECONDS

/obj/item/clothing/shoes/cult/alt
	name = "cultist boots"
	icon_state = "cultalt"

/obj/item/clothing/shoes/cult/alt/ghost
	item_flags = DROPDEL

/obj/item/clothing/shoes/cult/alt/ghost/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CULT_TRAIT)

/obj/item/clothing/shoes/cyborg
	name = "cyborg boots"
	desc = "Туфли для костюма киборга."
	icon_state = "boots"

/obj/item/clothing/shoes/laceup
	name = "laceup shoes"
	desc = "Пик моды, а они уже отполированы!"
	icon_state = "laceups"
	equip_delay_other = 50

/obj/item/clothing/shoes/roman
	name = "roman sandals"
	desc = "Сандалии с кожаными ремешками с пряжками."
	icon_state = "roman"
	strip_delay = 100
	equip_delay_other = 100
	permeability_coefficient = 0.9
	can_be_tied = FALSE

/obj/item/clothing/shoes/griffin
	name = "griffon boots"
	desc = "Пара ботинок для маскарадного костюма в форме птичьих лап с когтями."
	icon_state = "griffinboots"
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/shoes
	lace_time = 8 SECONDS

/obj/item/clothing/shoes/bhop
	name = "jump boots"
	desc = "Специализированная пара боевых ботинок со встроенной двигательной установкой для быстрого движения вперед."
	icon_state = "jetboots"
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/feet_digi.dmi'
	resistance_flags = FIRE_PROOF
	cold_protection = FEET|LEGS
	min_cold_protection_temperature = SHOES_MIN_TEMP_PROTECT
	heat_protection = FEET|LEGS
	max_heat_protection_temperature = SHOES_MAX_TEMP_PROTECT
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/shoes
	actions_types = list(/datum/action/item_action/bhop)
	permeability_coefficient = 0.05
	unique_reskin = list(
		"Explorer" = list("icon_state" = "miningjet"),
		"Jackboot" = list("icon_state" = "jetboots")
	)
	var/jumpdistance = 5 //-1 from to see the actual distance, e.g 4 goes over 3 tiles
	var/jumpspeed = 3
	var/recharging_rate = 60 //default 6 seconds between each dash
	var/recharging_time = 0 //time until next dash
	var/jumping = FALSE //are we mid-jump?

/// Награда кристаллизатора за нитрий. Более быстрый цикл ускорителя отличает её
/// от шахтёрских прыжковых ботинок, но дальность рывка остаётся прежней.
/obj/item/clothing/shoes/bhop/crystallizer
	name = "nitrium impulse boots"
	desc = "Прыжковые ботинки с нитриумным ускорителем. Они совершают такой же рывок, как шахтёрская модель, но восстанавливают импульс за четыре с половиной секунды вместо шести."
	icon_state = "jetboots_nitrium"
	recharging_rate = 45

/obj/item/clothing/shoes/bhop/ui_action_click(mob/user, action)
	if(!isliving(user))
		return

	if(jumping)
		return

	if(isspaceturf(get_turf(user)))
		to_chat(user, span_warning("В открытом космосе не от чего оттолкнуться."))
		return

	if(recharging_time > world.time)
		to_chat(user, "<span class='warning'>The boot's internal propulsion needs to recharge still!</span>")
		return

	var/atom/target = get_edge_target_turf(user, user.dir) //gets the user's direction

	if (user.throw_at(target, jumpdistance, jumpspeed, spin = FALSE, diagonals_first = TRUE))
		playsound(src, 'sound/effects/stealthoff.ogg', 50, 1, 1)
		recharging_time = world.time + recharging_rate
		user.visible_message("<span class='warning'>[usr] dashes forward into the air!</span>")
	else
		to_chat(user, "<span class='warning'>Something prevents you from dashing forward!</span>")

/obj/item/clothing/shoes/singery
	name = "yellow performer's boots"
	desc = "Эти ботинки были созданы для танцев."
	icon_state = "ysing"
	equip_delay_other = 50

/obj/item/clothing/shoes/singerb
	name = "blue performer's boots"
	desc = "Эти ботинки были созданы для танцев."
	icon_state = "bsing"
	equip_delay_other = 50

/obj/item/clothing/shoes/bronze
	name = "bronze boots"
	desc = "Гигантские, неуклюжие туфли, грубо сделанные из бронзы. Зачем кому-то носить это?"
	icon = 'icons/obj/clothing/clockwork_garb.dmi'
	icon_state = "clockwork_treads"
	lace_time = 8 SECONDS

/obj/item/clothing/shoes/bronze/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/machines/clockcult/integration_cog_install.ogg' = 1, 'sound/magic/clockwork/fellowship_armory.ogg' = 1), 50)

/obj/item/clothing/shoes/wheelys
	name = "Wheely-Heels"
	desc = "Использует запатентованную технологию выдвижных колес. Никогда не жертвуйте скоростью ради стиля – хотя это не дает и того, и другого." //Thanks Fel
	icon_state = "wheelys"
	actions_types = list(/datum/action/item_action/wheelys)
	var/wheelToggle = FALSE //False means wheels are not popped out
	var/obj/vehicle/ridden/scooter/wheelys/W

/obj/item/clothing/shoes/wheelys/Initialize(mapload)
	. = ..()
	W = new /obj/vehicle/ridden/scooter/wheelys(null)

/obj/item/clothing/shoes/wheelys/ui_action_click(mob/user, action)
	if(!isliving(user))
		return
	if(!istype(user.get_item_by_slot(ITEM_SLOT_FEET), /obj/item/clothing/shoes/wheelys))
		to_chat(user, "<span class='warning'>You must be wearing the wheely-heels to use them!</span>")
		return
	if(!(W.is_occupant(user)))
		wheelToggle = FALSE
	if(wheelToggle)
		W.unbuckle_mob(user)
		wheelToggle = FALSE
		return
	W.forceMove(get_turf(user))
	W.buckle_mob(user)
	wheelToggle = TRUE

/obj/item/clothing/shoes/wheelys/dropped(mob/user)
	if(wheelToggle)
		if(W.is_occupant(user))
			W.unbuckle_mob(user)
		wheelToggle = FALSE
	..()

/obj/item/clothing/shoes/wheelys/Destroy()
	QDEL_NULL(W)
	. = ..()

/obj/item/clothing/shoes/kindleKicks
	name = "Kindle Kicks"
	desc = "Они обязательно что-то в тебе разожгут, и это не ностальгия по детству..."
	icon_state = "kindleKicks"
	actions_types = list(/datum/action/item_action/kindleKicks)
	var/lightCycle = 0
	var/active = FALSE

/obj/item/clothing/shoes/kindleKicks/ui_action_click(mob/user, action)
	if(active)
		return
	active = TRUE
	set_light(2, 3, rgb(rand(0,255),rand(0,255),rand(0,255)))
	addtimer(CALLBACK(src, PROC_REF(lightUp)), 5)

/obj/item/clothing/shoes/kindleKicks/proc/lightUp(mob/user)
	if(lightCycle < 15)
		set_light(2, 3, rgb(rand(0,255),rand(0,255),rand(0,255)))
		lightCycle += 1
		addtimer(CALLBACK(src, PROC_REF(lightUp)), 5)
	else
		set_light(0)
		lightCycle = 0
		active = FALSE

/obj/item/clothing/shoes/russian
	name = "russian boots"
	desc = "Удобная обувь."
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "rus_shoes"
	item_state = "rus_shoes"
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/shoes
	lace_time = 8 SECONDS

// kevin is into feet
/obj/item/clothing/shoes/wraps
	name = "gilded leg wraps"
	desc = "Обмотки на лодыжки с золотым узором."
	icon_state = "gildedcuffs"
	body_parts_covered = FALSE
	can_be_tied = FALSE

/obj/item/clothing/shoes/wraps/silver
	name = "silver leg wraps"
	desc = "Обмотки на лодыжки. Сделаны не из настоящего серебра."
	icon_state = "silvergildedcuffs"

/obj/item/clothing/shoes/wraps/red
	name = "red leg wraps"
	desc = "Обмотки на лодыжки. Продемонстрируйте свой стиль с этой блестящей красной парой!"
	icon_state = "redcuffs"

/obj/item/clothing/shoes/wraps/blue
	name = "blue leg wraps"
	desc = "Обмотки на лодыжки. Лови волну, брат."
	icon_state = "bluecuffs"

/obj/item/clothing/shoes/cowboyboots
	name = "cowboy boots"
	desc = "Стандартная пара коричневых ковбойских сапог."
	icon_state = "cowboyboots"
	item_state = "cowboyboots"
	permeability_coefficient = 0.05 //these are quite tall
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/shoes
	can_be_tied = FALSE

/obj/item/clothing/shoes/cowboyboots/black
	name = "black cowboy boots"
	desc = "Пара черных ковбойских сапог, которые довольно легко поцарапать."
	icon_state = "cowboyboots_black"
	item_state = "cowboyboots_black"

/obj/item/clothing/shoes/wallwalkers
	name = "wall walking boots"
	desc = "Вопреки распространенному мнению, они не позволяют ходить по стенам. С помощью блюспейс-магии, украденной у организации, которая копит технологии, они просто позволяют вам проскальзывать сквозь атомы, из которых состоит что угодно, но только во время ходьбы, в целях безопасности. Кроме того, они, к сожалению, вызывают незначительную потерю дыхания, поскольку большая часть атомов в ваших легких всасывается в любой твердый объект, через который вы проходите. Следите за тем, чтобы не злоупотреблять ими."
	icon_state = "walkboots"
	var/walkcool = 0
	var/wallcharges = 6
	var/newlocobject = null
	var/recharge_timer = null

/obj/item/clothing/shoes/timidcostume
	name = "timid woman boots"
	desc = "Готовы покачивать бедрами вперед и назад? Эти ботинки имеют полихромную отделку."
	icon_state = "timidwoman"
	item_state = "timidwoman"

/obj/item/clothing/shoes/timidcostume/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#0094FF"), 1)

/obj/item/clothing/shoes/timidcostume/man
	name = "timid man shoes"
	desc = "Готовы заняться картингом? Эти туфли имеют полихромную отделку."
	icon_state = "timidman"
	item_state = "timidman"

/obj/item/clothing/shoes/wallwalkers/equipped(mob/user,slot)
	. = ..()
	if(slot == ITEM_SLOT_FEET)
		RegisterSignal(user, COMSIG_MOB_CLIENT_MOVE, PROC_REF(intercept_user_move))
		recharge_timer = addtimer(CALLBACK(src, PROC_REF(recharge_charges)), 10 SECONDS, TIMER_LOOP | TIMER_STOPPABLE)

/obj/item/clothing/shoes/wallwalkers/dropped(mob/user)
	. = ..()
	if(user)
		UnregisterSignal(user, COMSIG_MOB_CLIENT_MOVE)
	if(recharge_timer)
		deltimer(recharge_timer)
		recharge_timer = null

/obj/item/clothing/shoes/wallwalkers/Destroy()
	if(recharge_timer)
		deltimer(recharge_timer)
		recharge_timer = null
	return ..()

/obj/item/clothing/shoes/wallwalkers/proc/recharge_charges()
	wallcharges = min(wallcharges + 1, 20)

/obj/item/clothing/shoes/wallwalkers/attackby(obj/item/W, mob/user, params)
	. = ..()
	if(!istype(W, /obj/item/bluespacerecharge))
		return
	var/obj/item/bluespacerecharge/ER = W
	if(ER.uses)
		wallcharges += ER.uses
		to_chat(user, "<span class='notice'>You charged the bluespace crystal in the [src]. It now has [wallcharges] charges left.</span>")
		ER.uses = 0
		ER.icon_state = "[initial(ER.icon_state)]0"
	else
		to_chat(user, "<span class='warning'>[ER] has no crystal on it.</span>")

/obj/item/clothing/shoes/wallwalkers/examine(mob/user)
	. = ..()
	. += "<span class='warning'>It has [wallcharges] charges left.</span>"

/obj/item/clothing/shoes/wallwalkers/proc/intercept_user_move(mob/living/m, client/client, dir, newloc, oldloc)
	if (walkcool >= world.time || m.m_intent != MOVE_INTENT_WALK || wallcharges <= 0)
		return
	walkcool = world.time + m.movement_delay()
	var/issolid = FALSE
	var/turf/K = newloc
	if (istype(K))
		if (K.density)
			issolid = TRUE
	if (!issolid)
		for (var/atom/T in newloc) //stuff on the new turf
			if (!T.CanPass(m,newloc) && T != m)
				issolid = TRUE
				newlocobject = T
				break
		if (!issolid)
			for (var/atom/T in oldloc) //directional shit on the old turf
				if (!T.CanPass(m,newloc) && T != m && T != newlocobject)
					issolid = TRUE
					break
			newlocobject = null //stopping structures from using two charges because of how shitty the canpass code is
	m.forceMove(newloc)
	if (!issolid)
		return
	m.adjustOxyLoss(rand(5,13))
	if (prob(15))
		m.adjustBruteLoss(rand(4,7))
		to_chat(m,"<span class='warning'>You feel as if travelling through the solid object left something behind and it hurts!</span>")
	var/datum/effect_system/spark_spread/s = new /datum/effect_system/spark_spread
	s.set_up(5, 1, oldloc)
	s.start()
	flash_lighting_fx(3, 3, LIGHT_COLOR_ORANGE)
	wallcharges--

/obj/item/bluespacerecharge
	name = "bluespace crystal recharging device"
	desc = "Маленький энергоэлемент с кое-как воткнутыми в него двумя штырьками. Похоже, предназначен для замены кристаллов в блюспейс-устройствах."
	icon = 'icons/obj/module.dmi'
	icon_state = "bluespace_charge"
	item_flags = NOBLUDGEON
	w_class = WEIGHT_CLASS_TINY
	var/uses = 6

/obj/item/bluespacerecharge/examine(mob/user)
	. = ..()
	if(uses)
		. += "<span class='notice'>It can add up to [uses] charges to compatible devices.</span>"
	else
		. += "<span class='warning'>The crystal is gone.</span>"

/obj/item/bluespacerecharge/attackby(obj/item/I, mob/user, params)
	..()
	if(!istype(I, /obj/item/stack/ore/bluespace_crystal) || uses)
		return
	var/obj/item/stack/ore/bluespace_crystal/B = I
	if (B.amount < 10)
		return
	uses += 3
	to_chat(user, "<span class='notice'>You insert [I] into [src].</span>")
	B.use(10)
	icon_state = initial(icon_state)

/obj/item/clothing/shoes/swagshoes
	name = "swag shoes"
	desc = "Меня ограбили ради моих кроссовок!"
	icon_state = "SwagShoes"
	item_state = "SwagShoes"

/obj/item/clothing/shoes/phantom
	name = "phantom shoes"
	desc = "Отлично подходят, когда вам нужно сделать крутые эффектные сальто."
	icon_state = "phantom_shoes"
	item_state = "phantom_shoes"
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/feet_digi.dmi'

/obj/item/clothing/shoes/saints
	name = "saints sneakers"
	desc = "Официальные кроссовки Saints. Невероятно ценно!"
	icon_state = "saints_shoes"
	item_state = "saints_shoes"
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/feet_digi.dmi'

/obj/item/clothing/shoes/morningstar
	name = "morningstar boots"
	desc = "Самые дорогие ботинки на этой станции. Их ношение снизило стоимость примерно на 50%."
	icon_state = "morningstar_shoes"
	item_state = "morningstar_shoes"
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/feet_digi.dmi'

/obj/item/clothing/shoes/deckers
	name = "deckers rollerskates"
	desc = "с4мы3 кру7ы3 б07инки, к070ры3 7ы к0гд4-либ0 н4йдёшь."
	icon_state = "decker_shoes"
	item_state = "decker_shoes"
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/feet_digi.dmi'

/obj/item/clothing/shoes/sybil_slickers
	name = "sybil slickers shoes"
	desc = "ФУТБОЛ! АГА!"
	icon_state = "sneakers_blue"
	item_state = "sneakers_blue"
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/feet_digi.dmi'

/obj/item/clothing/shoes/basil_boys
	name = "basil boys shoes"
	desc = "ФУТБОЛ! АГА!"
	icon_state = "sneakers_red"
	item_state = "sneakers_red"
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/feet_digi.dmi'

/obj/item/clothing/shoes/yakuza
	name = "tojo clan shoes"
	desc = "Устрашающие туфли со стальными подносками."
	icon_state = "MajimaShoes"
	item_state = "MajimaShoes_worn"
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/feet_digi.dmi'

/obj/item/clothing/shoes/jackbros
	name = "frosty boots"
	desc = "Когда пора выйти на биту и принять вызов."
	icon_state = "JackFrostShoes"
	item_state = "JackFrostShoes_worn"
	mutantrace_variation = STYLE_DIGITIGRADE
	anthro_mob_worn_overlay = 'icons/mob/clothing/feet_digi.dmi'

/obj/item/clothing/shoes/ducky
	name = "Rubber Ducky Shoes"
	desc = "Эти туфли созданы для того, чтобы крякать, и именно это они и делают."
	icon_state = "ducky"
	item_state = "ducky"

/obj/item/clothing/shoes/ducky/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/items/squeaktoy.ogg' = 1), 50, 35, falloff_exponent = 20)
