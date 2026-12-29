#define ILLEGAL_LOOT_DELAY_MIN 210 SECONDS // Минимум времени на спавн теховской контрабанде
#define ILLEGAL_LOOT_DELAY_MAX 1200 SECONDS // Максимум времени
#define ILLEGAL_LOOT_DELAY_ROUND 30 SECONDS // Для округления рандомно выбранного числа из значений выше. Округляет до цельной половины минуты
#define ILLEGAL_LOOT_DELAY_CHANCE 25 // С каким шансом лут будет доступен раундстарт

/obj/effect/spawner/lootdrop/mod_bite
	loot = list(/obj/item/mod/module/springlock/bite_of_87 = 1, "" = 9)

/obj/effect/spawner/lootdrop
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "random_loot"
	layer = OBJ_LAYER
	var/spawn_on_init = TRUE
	var/spawn_on_turf = TRUE
	var/lootcount = 1		//how many items will be spawned
	var/lootdoubles = TRUE	//if the same item can be spawned twice
	var/list/loot			//a list of possible items to spawn e.g. list(/obj/item, /obj/structure, /obj/effect)
	var/fan_out_items = FALSE //Whether the items should be distributed to offsets 0,1,-1,2,-2,3,-3.. This overrides pixel_x/y on the spawner itself

	/// Является ли лутспавн отложенным во времени
	var/delayed_spawn = FALSE
	/// Кешированный турф для лутдропа с отложенным спавном
	var/x_cached
	var/y_cached
	var/z_cached
	/// Время отложенного спавна
	var/item_spawn_delay = null

/obj/effect/spawner/lootdrop/Initialize(mapload)
	// . = ..(), а не голый ..(): возврат родителя выбрасывался, и ветка отложенного спавна
	// проваливалась за конец прока с null - SSatoms писал в initialize.log "Didn't return an
	// Initialize hint" (в раунде 9831 на /obj/effect/spawner/lootdrop/syndicate_present,
	// который с вероятностью 75% как раз остаётся отложенным).
	. = ..()
	if(!src.x || !src.y || !src.z)
		return INITIALIZE_HINT_QDEL // Failcheck на случай ублюдочного маппинга "Внутри коробки, которая внутри шкафчика"
	if(delayed_spawn && should_spawn_on_init())
		x_cached = src.loc.x ///
		y_cached = src.loc.y // Кешируем координаты турфа
		z_cached = src.loc.z ///
		layer = MID_LANDMARK_LAYER // Это и ниже - для неинтерактивности объекта при отложенности
		anchored = TRUE
		invisibility = INVISIBILITY_ABSTRACT
		addtimer(CALLBACK(src, PROC_REF(do_delayed_spawn)), item_spawn_delay)
	else if (should_spawn_on_init())
		spawn_loot()
		return INITIALIZE_HINT_QDEL

/obj/effect/spawner/lootdrop/proc/should_spawn_on_init()
	return spawn_on_init

/// Работает с аддтаймером для доппроверок
/obj/effect/spawner/lootdrop/proc/do_delayed_spawn()
	var/turf/cached_turf = locate(x_cached, y_cached, z_cached)
	if(!cached_turf || istype(cached_turf, /turf/open/space) || cached_turf.density)
		return qdel(src) // Если у спавнера после таймера под жопой космос или стена - удаляем
	if(spawner_is_observed(cached_turf))
		addtimer(CALLBACK(src, PROC_REF(do_delayed_spawn)), 3 SECONDS) // Есть наблюдатели? Откладываем на 3 секунды спавн
		return
	spawn_loot(turf_cache = cached_turf)
	qdel(src)

/// Проверяет, наблюдает ли кто-нибудь за спавнером
/obj/effect/spawner/lootdrop/proc/spawner_is_observed(cached_turf)
	for(var/mob/living/M in fov_viewers(9, cached_turf))
		if(M.stat == CONSCIOUS && M.key)
			return TRUE
	return FALSE

/obj/effect/spawner/lootdrop/proc/spawn_loot(lootcount_override, turf/turf_cache)
	var/lootcount = isnull(lootcount_override) ? src.lootcount : lootcount_override
	if(loot && loot.len)
		var/atom/A
		if(delayed_spawn)
			A = turf_cache
		else
			A = spawn_on_turf ? get_turf(src) : loc
		var/loot_spawned = 0
		while((lootcount-loot_spawned) > 0 && loot.len)
			var/lootspawn = pickweight(loot)
			if(!lootdoubles)
				loot.Remove(lootspawn)

			if(lootspawn)
				var/atom/movable/spawned_loot = new lootspawn(A)
				if(delayed_spawn)
					for(var/obj/structure/closet/container in A) // Проверка на то, находится ли закрытый шкаф/крейт на турфе. Если да - лут будет там
						if(container.opened)
							continue
						spawned_loot.forceMove(container)
						break
				if (!fan_out_items)
					if (pixel_x != 0)
						spawned_loot.pixel_x = pixel_x
					if (pixel_y != 0)
						spawned_loot.pixel_y = pixel_y
				else
					if (loot_spawned)
						spawned_loot.pixel_x = spawned_loot.pixel_y = ((!(loot_spawned%2)*loot_spawned/2)*-1)+((loot_spawned%2)*(loot_spawned+1)/2*1)
			loot_spawned++

/obj/effect/spawner/lootdrop/bedsheet
	icon = 'icons/obj/bedsheets.dmi'
	icon_state = "random_bedsheet"
	name = "random dorms bedsheet"
	loot = list(/obj/item/bedsheet = 8, /obj/item/bedsheet/blue = 8, /obj/item/bedsheet/green = 8,
				/obj/item/bedsheet/grey = 8, /obj/item/bedsheet/orange = 8, /obj/item/bedsheet/purple = 8,
				/obj/item/bedsheet/red = 8, /obj/item/bedsheet/yellow = 8, /obj/item/bedsheet/brown = 8,
				/obj/item/bedsheet/black = 8, /obj/item/bedsheet/patriot = 3, /obj/item/bedsheet/rainbow = 3,
				/obj/item/bedsheet/ian = 3, /obj/item/bedsheet/runtime = 3, /obj/item/bedsheet/nanotrasen = 3,
				/obj/item/bedsheet/pirate = 1, /obj/item/bedsheet/cosmos = 1, /obj/item/bedsheet/gondola = 1,
				/obj/item/bedsheet/vulp = 1, /obj/item/bedsheet/vulp/vulp2 = 1, /obj/item/bedsheet/vulp/vulp3,
				/obj/item/bedsheet/vulp/vulp4 = 1
				)

/obj/effect/spawner/lootdrop/armory_contraband
	name = "armory contraband gun spawner"
	lootdoubles = FALSE
	loot = list(
				/obj/item/gun/ballistic/automatic/pistol = 8,
				/obj/item/gun/ballistic/shotgun/automatic/combat = 5,
				/obj/item/kitchen/knife/combat = 5,
				/obj/item/clothing/gloves/tackler/combat/insulated = 3,
				/obj/item/storage/box/syndie_kit/throwing_weapons = 3)

/obj/effect/spawner/lootdrop/armory_contraband/metastation
	loot = list(/obj/item/gun/ballistic/automatic/pistol = 8,
				/obj/item/gun/ballistic/shotgun/automatic/combat = 5,
				/obj/item/kitchen/knife/combat = 5,
				/obj/item/clothing/gloves/tackler/combat/insulated = 3,
				/obj/item/storage/box/syndie_kit/throwing_weapons = 3)

/obj/effect/spawner/lootdrop/syndicate_present
	name = "Syndicate Present from Technical Tunnels"
	icon_state = "esword_dual"
	lootdoubles = FALSE
	delayed_spawn = TRUE
	loot = list(
				/obj/item/poster/random_contraband = 120,
				/obj/item/poster/random_contraband/inteq = 100,
//				/obj/item/reagent_containers/hypospray/medipen/magillitis = 2, / BLUEMOON REMOVAL - убираем манчерские вещи из техов
				/obj/item/storage/box/syndie_kit/space = 3,
				/obj/item/storage/toolbox/syndicate = 5,
				/obj/item/storage/toolbox/inteq = 5,
//				/obj/item/clothing/shoes/chameleon/noslip = 6, / BLUEMOON REMOVAL - убираем манчерские вещи из техов
//				/obj/item/grenade/clusterbuster/soap/inteq = 6, / BLUEMOON REMOVAL - убираем манчерские вещи из техов
				/obj/item/soap/syndie = 8,
//				/obj/item/pen/sleepy = 12, / BLUEMOON REMOVAL - убираем манчерские вещи из техов
				/obj/item/storage/backpack/duffelbag/syndie = 3,
				/obj/item/storage/box/syndie_kit/chameleon = 4,
				/obj/item/storage/backpack/duffelbag/syndie = 2,
				/obj/item/storage/box/syndie_kit/space/inteq = 3,
				/obj/item/soap/inteq = 4,
				/obj/item/sign/flag/inteq = 1,
				/obj/item/sign/flag/syndicate = 2,
				/obj/item/storage/fancy/cigarettes/cigpack_inteq = 2,
				/obj/item/storage/backpack/guitarbag/loaded = 2,
				/obj/structure/reagent_dispensers/kvass_barrel = 2,
				/obj/structure/reagent_dispensers/beerkeg = 12,
				/obj/item/reagent_containers/pill/labebium = 12,
				/obj/item/gun/ballistic/automatic/pistol = 2,
				/obj/item/ammo_box/magazine/m10mm = 8,
				/obj/item/storage/secure/briefcase/syndie = 7,
				/obj/item/storage/belt/military/green = 3,
				/obj/item/clothing/accessory/padding = 5,
				/obj/item/clothing/accessory/kevlar = 5,
				/obj/item/clothing/accessory/plastics = 5,
				/obj/item/cartridge/virus/detomatix = 2,
				/obj/item/multitool/ai_detect = 2,
				/obj/item/pen/edagger = 3,
				/obj/item/storage/box/inteq_kit/conversion_kit = 1,
				/obj/item/headsetupgrader = 6,
				/obj/item/storage/box/syndie_kit/imp_storage = 1,
				/obj/item/storage/box/syndie_kit/cutouts = 8
				)

/obj/effect/spawner/lootdrop/syndicate_present/Initialize(mapload)
	if(prob(ILLEGAL_LOOT_DELAY_CHANCE)) // Четверть всего лута будет доступна раундстарт
		delayed_spawn = FALSE
	else
		item_spawn_delay = round(rand(ILLEGAL_LOOT_DELAY_MIN, ILLEGAL_LOOT_DELAY_MAX), ILLEGAL_LOOT_DELAY_ROUND)
	. = ..()

/obj/effect/spawner/lootdrop/prison_contraband
	name = "prison contraband loot spawner"
	loot = list(/obj/item/clothing/mask/cigarette/space_cigarette = 4,
				/obj/item/clothing/mask/cigarette/robust = 2,
				/obj/item/clothing/mask/cigarette/carp = 3,
				/obj/item/clothing/mask/cigarette/uplift = 2,
				/obj/item/clothing/mask/cigarette/dromedary = 3,
				/obj/item/clothing/mask/cigarette/robustgold = 1,
				/obj/item/storage/fancy/cigarettes/cigpack_uplift = 3,
				/obj/item/storage/fancy/cigarettes = 3,
				/obj/item/clothing/mask/cigarette/rollie/cannabis = 4,
				/obj/item/toy/crayon/spraycan = 2,
				/obj/item/crowbar = 1,
				/obj/item/assembly/flash/handheld = 1,
				/obj/item/restraints/handcuffs/cable/zipties = 1,
				/obj/item/restraints/handcuffs = 1,
				/obj/item/radio/off = 1,
				/obj/item/lighter = 3,
				/obj/item/storage/box/matches = 3,
				/obj/item/reagent_containers/syringe/contraband/space_drugs = 1,
				/obj/item/reagent_containers/syringe/contraband/krokodil = 1,
				/obj/item/reagent_containers/syringe/contraband/crank = 1,
				/obj/item/reagent_containers/syringe/contraband/methamphetamine = 1,
				/obj/item/reagent_containers/syringe/contraband/bath_salts = 1,
				/obj/item/reagent_containers/syringe/contraband/fentanyl = 1,
				/obj/item/reagent_containers/syringe/contraband/morphine = 1,
				/obj/item/reagent_containers/syringe/contraband/labebium = 1,
				/obj/item/reagent_containers/syringe/contraband/pendosovka = 1,
				/obj/item/reagent_containers/syringe/contraband/zvezdochka = 1,
				/obj/item/reagent_containers/syringe/contraband/heroin = 1,
				/obj/item/storage/pill_bottle/happy = 1,
				/obj/item/storage/pill_bottle/lsd = 1,
				/obj/item/storage/pill_bottle/psicodine = 1,
				/obj/item/reagent_containers/food/drinks/beer = 4,
				/obj/item/reagent_containers/food/drinks/bottle/whiskey = 1,
				/obj/item/paper/fluff/jobs/prisoner/letter = 1,
				/obj/item/grenade/smokebomb = 1,
				/obj/item/flashlight/seclite = 1,
				/obj/item/tailclub = 1, //want to buy makeshift wooden club sprite
				/obj/item/kitchen/knife/shiv = 4,
				/obj/item/kitchen/knife/shiv/carrot = 1,
				/obj/item/kitchen/knife = 1,
				/obj/item/storage/wallet/random = 1,
				/obj/item/modular_computer/pda = 1
				)

/obj/effect/spawner/lootdrop/gambling
	name = "gambling valuables spawner"
	loot = list(
				/obj/item/gun/ballistic/revolver/russian = 5,
				/obj/item/storage/box/syndie_kit/throwing_weapons = 1,
				/obj/item/toy/cards/deck/syndicate = 2
				)

/obj/effect/spawner/lootdrop/grille_or_trash
	name = "maint grille or trash spawner"
	loot = list(/obj/structure/grille = 5,
			/obj/item/cigbutt = 1,
			/obj/item/trash/cheesie = 1,
			/obj/item/trash/candy = 1,
			/obj/item/trash/chips = 1,
			/obj/item/reagent_containers/food/snacks/deadmouse = 1,
			/obj/item/trash/pistachios = 1,
			/obj/item/trash/plate = 1,
			/obj/item/trash/popcorn = 1,
			/obj/item/trash/raisins = 1,
			/obj/item/trash/sosjerky = 1,
			/obj/item/trash/syndi_cakes = 1)

/obj/effect/spawner/lootdrop/trashbin
	name = "trash spawner"
	loot = list(/obj/item/cigbutt = 1,
			/obj/item/trash/cheesie = 1,
			/obj/item/trash/candy = 1,
			/obj/item/trash/chips = 1,
			/obj/item/reagent_containers/food/snacks/deadmouse = 1,
			/obj/item/trash/pistachios = 1,
			/obj/item/trash/plate = 1,
			/obj/item/trash/popcorn = 1,
			/obj/item/trash/raisins = 1,
			/obj/item/trash/sosjerky = 1,
			/obj/item/reagent_containers/food/snacks/grown/poppy = 1,
			/obj/item/trash/syndi_cakes = 1,
			/obj/item/broken_bottle = 1)

/obj/effect/spawner/lootdrop/tanks
	name = "reagent tank spawner"
	icon_state = "random_tanks"
	lootdoubles = FALSE

	loot = list(
			/obj/structure/reagent_dispensers/fueltank = 5,
			/obj/structure/reagent_dispensers/watertank = 5,
			/obj/structure/reagent_dispensers/watertank/high = 3,
			/obj/structure/reagent_dispensers/foamtank = 1,
		)

/obj/effect/spawner/lootdrop/tanks/lowchance
	name = "rare reagent tank spawner"
	lootdoubles = FALSE

	loot = list(
			"" = 50,
			/obj/structure/reagent_dispensers/fueltank = 5,
			/obj/structure/reagent_dispensers/watertank = 5,
			/obj/structure/reagent_dispensers/watertank/high = 3,
			/obj/structure/reagent_dispensers/foamtank = 1,
		)

/obj/effect/spawner/lootdrop/tanks/midchance
	name = "common reagent tank spawner"
	lootdoubles = FALSE

	loot = list(
			"" = 15,
			/obj/structure/reagent_dispensers/fueltank = 5,
			/obj/structure/reagent_dispensers/watertank = 5,
			/obj/structure/reagent_dispensers/watertank/high = 3,
			/obj/structure/reagent_dispensers/foamtank = 1,
		)

/obj/effect/spawner/lootdrop/tanks/highchance
	name = "frequent reagent tank spawner"
	lootdoubles = FALSE

	loot = list(
			"" = 5,
			/obj/structure/reagent_dispensers/fueltank = 5,
			/obj/structure/reagent_dispensers/watertank = 5,
			/obj/structure/reagent_dispensers/watertank/high = 3,
			/obj/structure/reagent_dispensers/foamtank = 1,
		)

/obj/effect/spawner/lootdrop/tanks/highquality
	name = "highcap water/foam tank spawner"
	lootdoubles = FALSE

	loot = list(
			/obj/structure/reagent_dispensers/watertank/high = 5,
			/obj/structure/reagent_dispensers/foamtank = 5,
		)

/obj/effect/spawner/lootdrop/tanks/fuelonly
	name = "guaranteed fuel tank spawner"
	lootdoubles = FALSE

	loot = list(
			/obj/structure/reagent_dispensers/fueltank = 5,
		)

/obj/effect/spawner/lootdrop/three_course_meal
	name = "three course meal spawner"
	lootcount = 3
	lootdoubles = FALSE
	var/soups = list(
			/obj/item/reagent_containers/food/snacks/soup/beet,
			/obj/item/reagent_containers/food/snacks/soup/sweetpotato,
			/obj/item/reagent_containers/food/snacks/soup/stew,
			/obj/item/reagent_containers/food/snacks/soup/hotchili,
			/obj/item/reagent_containers/food/snacks/soup/nettle,
			/obj/item/reagent_containers/food/snacks/soup/meatball)
	var/salads = list(
			/obj/item/reagent_containers/food/snacks/salad/herbsalad,
			/obj/item/reagent_containers/food/snacks/salad/validsalad,
			/obj/item/reagent_containers/food/snacks/salad/fruit,
			/obj/item/reagent_containers/food/snacks/salad/jungle,
			/obj/item/reagent_containers/food/snacks/salad/aesirsalad)
	var/mains = list(
			/obj/item/reagent_containers/food/snacks/bearsteak,
			/obj/item/reagent_containers/food/snacks/enchiladas,
			/obj/item/reagent_containers/food/snacks/stewedsoymeat,
			/obj/item/reagent_containers/food/snacks/burger/bigbite,
			/obj/item/reagent_containers/food/snacks/burger/superbite,
			/obj/item/reagent_containers/food/snacks/burger/fivealarm)

/obj/effect/spawner/lootdrop/three_course_meal/Initialize(mapload)
	loot = list(pick(soups) = 1,pick(salads) = 1,pick(mains) = 1)
	. = ..()

/obj/effect/spawner/lootdrop/maintenance
	name = "maintenance loot spawner"
	// see code/_globalvars/lists/maintenance_loot.dm for loot table

/obj/effect/spawner/lootdrop/maintenance/Initialize(mapload)
	loot = GLOB.maintenance_loot
	lootcount = 1
	. = ..()

/obj/effect/spawner/lootdrop/maintenance/two
	name = "2 x maintenance loot spawner"
	lootcount = 2

/obj/effect/spawner/lootdrop/maintenance/three
	name = "3 x maintenance loot spawner"
	lootcount = 3

/obj/effect/spawner/lootdrop/maintenance/four
	name = "4 x maintenance loot spawner"
	lootcount = 4

/obj/effect/spawner/lootdrop/maintenance/five
	name = "5 x maintenance loot spawner"
	lootcount = 5

/obj/effect/spawner/lootdrop/maintenance/six
	name = "6 x maintenance loot spawner"
	lootcount = 6

/obj/effect/spawner/lootdrop/maintenance/seven
	name = "7 x maintenance loot spawner"
	lootcount = 7

/obj/effect/spawner/lootdrop/maintenance/eight
	name = "8 x maintenance loot spawner"
	lootcount = 8

/obj/effect/spawner/lootdrop/maintenance/spawn_loot(lootcount_override, turf_cache)
	if(isnull(lootcount_override))
		if(HAS_TRAIT(SSstation, STATION_TRAIT_FILLED_MAINT))
			lootcount_override = round(lootcount * 1.5)

		else if(HAS_TRAIT(SSstation, STATION_TRAIT_EMPTY_MAINT))
			lootcount_override = round(lootcount * 0.5)
	. = ..()

/obj/effect/spawner/lootdrop/maintenance/two
	name = "2 x maintenance loot spawner"
	lootcount = 2

/obj/effect/spawner/lootdrop/maintenance/three
	name = "3 x maintenance loot spawner"
	lootcount = 3

/obj/effect/spawner/lootdrop/maintenance/four
	name = "4 x maintenance loot spawner"
	lootcount = 4

/obj/effect/spawner/lootdrop/maintenance/five
	name = "5 x maintenance loot spawner"
	lootcount = 5

/obj/effect/spawner/lootdrop/maintenance/six
	name = "6 x maintenance loot spawner"
	lootcount = 6

/obj/effect/spawner/lootdrop/maintenance/seven
	name = "7 x maintenance loot spawner"
	lootcount = 7

/obj/effect/spawner/lootdrop/maintenance/eight
	name = "8 x maintenance loot spawner"
	lootcount = 8

/obj/effect/spawner/lootdrop/glowstick
	name = "random colored glowstick"
	icon = 'icons/obj/lighting.dmi'
	icon_state = "random_glowstick"

/obj/effect/spawner/lootdrop/glowstick/Initialize(mapload)
	loot = typesof(/obj/item/flashlight/glowstick)
	. = ..()

/obj/effect/spawner/lootdrop/gloves
	name = "random gloves"
	desc = "These gloves are supposed to be a random color..."
	icon = 'icons/obj/clothing/gloves.dmi'
	icon_state = "random_gloves"
	loot = list(
		/obj/item/clothing/gloves/color/orange = 1,
		/obj/item/clothing/gloves/color/red = 1,
		/obj/item/clothing/gloves/color/blue = 1,
		/obj/item/clothing/gloves/color/purple = 1,
		/obj/item/clothing/gloves/color/green = 1,
		/obj/item/clothing/gloves/color/grey = 1,
		/obj/item/clothing/gloves/color/light_brown = 1,
		/obj/item/clothing/gloves/color/brown = 1,
		/obj/item/clothing/gloves/color/white = 1,
		/obj/item/clothing/gloves/color/rainbow = 1)

/obj/effect/spawner/lootdrop/crate_spawner
	name = "lootcrate spawner" //USE PROMO CODE "SELLOUT" FOR 20% OFF!
	lootdoubles = FALSE
	loot = list(
				/obj/structure/closet/crate/secure/loot = 20,
				"" = 80
				)

/obj/effect/spawner/lootdrop/organ_spawner
	name = "organ spawner"
	loot = list(
		/obj/item/organ/heart/cybernetic = 3,
		/obj/item/organ/heart/cybernetic/tier2 = 4,
		/obj/item/organ/heart/cybernetic/tier3 = 7,
		/obj/item/organ/appendix = 5,
		/obj/item/organ/cyberimp/eyes/hud/medical = 5,
		/obj/item/organ/genital/penis = 5,
		/obj/item/organ/lungs/cybernetic = 3,
		/obj/item/organ/lungs/cybernetic/tier2 = 4,
		/obj/item/organ/lungs/cybernetic/tier3 = 7,
		/obj/item/organ/infection/romerol = 3,
		/obj/item/organ/liver/cybernetic = 3,
		/obj/item/organ/liver/cybernetic/tier2 = 4,
		/obj/item/organ/liver/cybernetic/tier3 = 7,
		/obj/item/organ/body_egg/alien_embryo = 1,
		/obj/item/organ/regenerative_core = 2)
	lootcount = 3

/obj/effect/spawner/lootdrop/two_percent_xeno_egg_spawner
	name = "2% chance xeno egg spawner"
	loot = list(
		/obj/effect/decal/remains/xeno = 49,
		/obj/effect/spawner/xeno_egg_delivery = 1)

/obj/effect/spawner/lootdrop/costume
	name = "random costume spawner"

/obj/effect/spawner/lootdrop/costume/Initialize(mapload)
	loot = list()
	for(var/path in subtypesof(/obj/effect/spawner/bundle/costume))
		loot[path] = TRUE
	. = ..()

// Minor lootdrops follow

/obj/effect/spawner/lootdrop/minor/beret_or_rabbitears
	name = "beret or rabbit ears spawner"
	loot = list(
		/obj/item/clothing/head/beret = 1,
		/obj/item/clothing/head/rabbitears = 1)

/obj/effect/spawner/lootdrop/minor/bowler_or_that
	name = "bowler or top hat spawner"
	loot = list(
		/obj/item/clothing/head/bowler = 1,
		/obj/item/clothing/head/that = 1)

/obj/effect/spawner/lootdrop/minor/kittyears_or_rabbitears
	name = "kitty ears or rabbit ears spawner"
	loot = list(
		/obj/item/clothing/head/kitty = 1,
		/obj/item/clothing/head/rabbitears = 1)

/obj/effect/spawner/lootdrop/minor/pirate_or_bandana
	name = "Pirate hat or bandana spawner"
	loot = list(
		/obj/item/clothing/head/pirate = 1,
		/obj/item/clothing/head/bandana = 1)

/obj/effect/spawner/lootdrop/minor/twentyfive_percent_cyborg_mask
	name = "25% cyborg mask spawner"
	loot = list(
		/obj/item/clothing/mask/gas/cyborg = 25,
		"" = 75)

/obj/effect/spawner/lootdrop/ai_module_harmless // These shouldn't allow the AI to start butchering people
	name = "harmless AI module spawner"
	loot = list(
				/obj/item/ai_module/core/full/asimov,
				/obj/item/ai_module/core/full/asimovpp,
				/obj/item/ai_module/core/full/hippocratic,
				/obj/item/ai_module/core/full/paladin_devotion,
				/obj/item/ai_module/core/full/paladin
				)

/obj/effect/spawner/lootdrop/ai_module_neutral // These shouldn't allow the AI to start butchering people without reason
	name = "neutral AI module spawner"
	loot = list(
				/obj/item/ai_module/core/full/corp,
				/obj/item/ai_module/core/full/maintain,
				/obj/item/ai_module/core/full/drone,
				/obj/item/ai_module/core/full/peacekeeper,
				/obj/item/ai_module/core/full/reporter,
				/obj/item/ai_module/core/full/robocop,
				/obj/item/ai_module/core/full/liveandletlive,
				/obj/item/ai_module/core/full/hulkamania,
				/obj/item/ai_module/core/full/gentleman
				)

/obj/effect/spawner/lootdrop/ai_module_harmful // These will get the shuttle called
	name = "harmful AI module spawner"
	loot = list(
				/obj/item/ai_module/core/full/antimov,
				/obj/item/ai_module/core/full/balance,
				/obj/item/ai_module/core/full/tyrant,
				/obj/item/ai_module/core/full/thermurderdynamic,
				/obj/item/ai_module/core/full/damaged
				)

/obj/effect/spawner/lootdrop/mre
	name = "random MRE"
	icon = 'icons/obj/storage.dmi'
	icon_state = "mre"

/obj/effect/spawner/lootdrop/mre/Initialize(mapload)
	for(var/A in subtypesof(/obj/item/storage/box/mre))
		var/obj/item/storage/box/mre/M = A
		var/our_chance = initial(M.spawner_chance)
		if(our_chance)
			LAZYSET(loot, M, our_chance)
	return ..()

// Tech storage circuit board spawners
// For these, make sure that lootcount equals the number of list items

/obj/effect/spawner/lootdrop/techstorage
	name = "generic circuit board spawner"
	lootdoubles = FALSE
	fan_out_items = TRUE

/obj/effect/spawner/lootdrop/techstorage/service
	name = "service circuit board spawner"
	lootcount = 10
	loot = list(
				/obj/item/circuitboard/computer/arcade/battle,
				/obj/item/circuitboard/computer/arcade/orion_trail,
				/obj/item/circuitboard/machine/autolathe,
				/obj/item/circuitboard/computer/mining,
				/obj/item/circuitboard/machine/ore_redemption,
				/obj/item/circuitboard/machine/mining_equipment_vendor,
				/obj/item/circuitboard/machine/microwave,
				/obj/item/circuitboard/machine/chem_dispenser/drinks,
				/obj/item/circuitboard/machine/chem_dispenser/drinks/beer,
				/obj/item/circuitboard/computer/slot_machine
				)

/obj/effect/spawner/lootdrop/techstorage/rnd
	name = "RnD circuit board spawner"
	lootcount = 8
	loot = list(
				/obj/item/circuitboard/computer/aifixer,
				/obj/item/circuitboard/machine/rdserver,
				/obj/item/circuitboard/computer/pandemic,
				/obj/item/circuitboard/machine/mechfab,
				/obj/item/circuitboard/machine/circuit_imprinter/department,
				/obj/item/circuitboard/computer/teleporter,
				/obj/item/circuitboard/machine/destructive_analyzer,
				/obj/item/circuitboard/computer/rdconsole
				)

/obj/effect/spawner/lootdrop/techstorage/security
	name = "security circuit board spawner"
	lootcount = 3
	loot = list(
				/obj/item/circuitboard/computer/secure_data,
				/obj/item/circuitboard/computer/security,
				/obj/item/circuitboard/computer/prisoner
				)

/obj/effect/spawner/lootdrop/techstorage/engineering
	name = "engineering circuit board spawner"
	lootcount = 3
	loot = list(
				/obj/item/circuitboard/computer/atmos_alert,
				/obj/item/circuitboard/computer/stationalert,
				/obj/item/circuitboard/computer/powermonitor
				)

/obj/effect/spawner/lootdrop/techstorage/tcomms
	name = "tcomms circuit board spawner"
	lootcount = 9
	loot = list(
				/obj/item/circuitboard/computer/message_monitor,
				/obj/item/circuitboard/machine/telecomms/broadcaster,
				/obj/item/circuitboard/machine/telecomms/bus,
				/obj/item/circuitboard/machine/telecomms/server,
				/obj/item/circuitboard/machine/telecomms/receiver,
				/obj/item/circuitboard/machine/telecomms/processor,
				/obj/item/circuitboard/machine/announcement_system,
				/obj/item/circuitboard/computer/comm_server,
				/obj/item/circuitboard/computer/comm_monitor
				)

/obj/effect/spawner/lootdrop/techstorage/medical
	name = "medical circuit board spawner"
	lootcount = 8
	loot = list(
				/obj/item/circuitboard/computer/cloning,
				/obj/item/circuitboard/machine/clonepod,
				/obj/item/circuitboard/machine/chem_dispenser,
				/obj/item/circuitboard/computer/scan_consolenew,
				/obj/item/circuitboard/computer/med_data,
				/obj/item/circuitboard/machine/smoke_machine,
				/obj/item/circuitboard/machine/chem_master,
				/obj/item/circuitboard/machine/clonescanner
				)

/obj/effect/spawner/lootdrop/techstorage/AI
	name = "secure AI circuit board spawner"
	lootcount = 3
	loot = list(
				/obj/item/circuitboard/computer/aiupload,
				/obj/item/circuitboard/computer/borgupload,
				/obj/item/circuitboard/aicore
				)

/obj/effect/spawner/lootdrop/techstorage/command
	name = "secure command circuit board spawner"
	lootcount = 2
	loot = list(
				/obj/item/circuitboard/computer/crew,
				/obj/item/circuitboard/computer/communications
				)

/obj/effect/spawner/lootdrop/techstorage/RnD_secure
	name = "secure RnD circuit board spawner"
	lootcount = 3
	loot = list(
				/obj/item/circuitboard/computer/mecha_control,
				/obj/item/circuitboard/computer/apc_control,
				/obj/item/circuitboard/computer/robotics
				)

/obj/effect/spawner/lootdrop/keg
	name = "random keg spawner"
	lootcount = 1
	loot = list(/obj/structure/reagent_dispensers/keg/mead = 5,
		/obj/structure/reagent_dispensers/keg/aphro = 2,
		/obj/structure/reagent_dispensers/keg/aphro/strong = 2,
		/obj/structure/reagent_dispensers/keg/gargle = 1,
		/obj/structure/reagent_dispensers/keg/catnip = 3)

/obj/effect/spawner/lootdrop/coin
	lootcount = 1
	loot = list(
				/obj/item/coin/silver = 30,
				/obj/item/coin/iron = 30,
				/obj/item/coin/gold = 10,
				/obj/item/coin/diamond = 10,
				/obj/item/coin/plasma = 10,
				/obj/item/coin/uranium = 10,
				)

/obj/effect/spawner/lootdrop/cig_packs
	lootcount = 1
	loot = list(
				/obj/item/storage/fancy/cigarettes = 20,
				/obj/item/storage/fancy/cigarettes/dromedaryco = 10,
				/obj/item/storage/fancy/cigarettes/cigpack_robust = 5,
				/obj/item/storage/fancy/cigarettes/cigpack_robustgold = 5,
				/obj/item/storage/fancy/cigarettes/cigpack_carp = 15,
				/obj/item/storage/fancy/cigarettes/cigpack_syndicate = 2,
				/obj/item/storage/fancy/cigarettes/cigpack_midori = 10,
				/obj/item/storage/fancy/cigarettes/cigpack_shadyjims = 5,
				/obj/item/storage/fancy/cigarettes/cigpack_xeno = 3,
				/obj/item/storage/fancy/cigarettes/cigpack_cannabis = 10,
				/obj/item/storage/fancy/cigarettes/cigpack_mindbreaker = 10,
				/obj/item/storage/fancy/rollingpapers = 10,
				/obj/item/storage/fancy/cigarettes/cigpack_inteq = 2 // Bluemoon Changes
				)

/obj/effect/spawner/lootdrop/cigars_cases
	lootcount = 1
	loot = list(
				/obj/item/storage/fancy/cigarettes/cigars = 50,
				/obj/item/storage/fancy/cigarettes/cigars/cohiba = 25,
				/obj/item/storage/fancy/cigarettes/cigars/havana = 25,
				)

/obj/effect/spawner/lootdrop/space_cash
	lootcount = 1
	loot = list(
				/obj/item/stack/spacecash/c1    = 1,
				/obj/item/stack/spacecash/c10   = 9,
				/obj/item/stack/spacecash/c20   = 10,
				/obj/item/stack/spacecash/c50   = 15,
				/obj/item/stack/spacecash/c100  = 25,
				/obj/item/stack/spacecash/c200  = 20,
				/obj/item/stack/spacecash/c500  = 19,
				/obj/item/stack/spacecash/c1000 = 1,
				)

/obj/effect/spawner/lootdrop/druggie_pill
	lootcount = 1
	loot = list(
				/obj/item/reagent_containers/pill/stimulant    = 1,
				/obj/item/reagent_containers/pill/zoom   = 9,
				/obj/item/reagent_containers/pill/happy   = 10,
				/obj/item/reagent_containers/pill/lsd   = 15,
				/obj/item/reagent_containers/pill/aranesp  = 25,
				/obj/item/reagent_containers/pill/psicodine  = 20,
				/obj/item/reagent_containers/pill/mannitol  = 19,
				/obj/item/reagent_containers/pill/happiness = 1,
				)

/obj/effect/spawner/lootdrop/low_loot_toilet
	name = "random low toilet spawner"
	lootcount = 1
	spawn_on_turf = FALSE
//Note this is out of a 100 - Meaning the number you see is also the percent its going to pick that
//This is meant for "low" loot that anyone could find in a toilet, for better gear use high loot toilet
	loot = list("" = 30,
		/obj/item/lighter = 2,
		/obj/item/tape/random = 1,
		/obj/item/poster/random_contraband = 1,
		/obj/item/clothing/glasses/sunglasses/blindfold = 4,
		/obj/item/clothing/glasses/sunglasses = 1,
		/obj/item/toy/plush/random = 5,
		/obj/effect/spawner/lootdrop/gloves/no_turf = 5,
		/obj/effect/spawner/lootdrop/glowstick/no_turf = 5,
		/obj/effect/spawner/lootdrop/coin/no_turf = 3,
		/obj/effect/spawner/lootdrop/cig_packs/no_turf = 10,
		/obj/effect/spawner/lootdrop/cigars_cases/no_turf = 2,
		/obj/effect/spawner/lootdrop/space_cash/no_turf = 5,
		/obj/item/reagent_containers/food/snacks/grown/cannabis = 5,
		/obj/item/storage/dice = 5,
		/obj/item/toy/cards/deck = 5,
		/obj/effect/spawner/lootdrop/druggie_pill/no_turf = 5
		)

/obj/effect/spawner/lootdrop/prison_loot_toilet
	name = "random prison toilet spawner"
	lootcount = 1
	spawn_on_turf = FALSE
//Note this is out of a 100 - Meaning the number you see is also the percent its going to pick that
//This is meant for "prison" loot that is rather rare and meant for "prisoners if they get a crowbar to fine, or sec.
	loot = list("" = 10,
		/obj/item/lighter = 5,
		/obj/item/poster/random_contraband = 5,
		/obj/item/clothing/glasses/sunglasses = 5,
		/obj/effect/spawner/lootdrop/coin/no_turf = 5,
		/obj/effect/spawner/lootdrop/cig_packs/no_turf = 10,
		/obj/effect/spawner/lootdrop/cigars_cases/no_turf = 5,
		/obj/item/reagent_containers/food/snacks/grown/cannabis = 5,
		/obj/item/storage/dice = 5,
		/obj/item/toy/cards/deck = 5,
		/obj/effect/spawner/lootdrop/druggie_pill/no_turf = 5,
		/obj/item/kitchen/knife = 5,
		/obj/item/screwdriver = 5,
		/obj/item/crowbar/red = 1, //Dont you need a crowbar to open this?
		/obj/item/stack/medical/suture = 3,
		/obj/item/reagent_containers/food/drinks/bottle/vodka = 2,
		/obj/item/radio = 5,
		/obj/item/flashlight = 4,
		/obj/item/clothing/mask/breath = 2,
		/obj/item/tank/internals/emergency_oxygen = 3,
		/obj/item/storage/box/mre/menu4/safe = 3,
		/obj/item/grenade/smokebomb = 2
		)

/obj/effect/spawner/lootdrop/high_loot_toilet
	name = "random high toilet spawner"
	lootcount = 1
	spawn_on_turf = FALSE
//Note this is out of a 100 - Meaning the number you see is also the percent its going to pick that
//The items inside are always going to be something usefull, illegal and likely traitorous.
	loot = list(
		/obj/item/clothing/glasses/sunglasses = 5,
		/obj/effect/spawner/lootdrop/coin/no_turf = 5,
		/obj/effect/spawner/lootdrop/space_cash/no_turf = 5,
		/obj/effect/spawner/lootdrop/druggie_pill/no_turf = 5,
		/obj/item/storage/fancy/cigarettes/cigpack_syndicate = 5,
		/obj/item/suppressor = 5,
		/obj/item/toy/cards/deck/syndicate = 5,
		/obj/item/clothing/under/syndicate = 5,
		/obj/item/clothing/mask/gas/syndicate = 5,
		/obj/item/grenade/smokebomb = 10,
		/obj/item/gun/ballistic/automatic/toy/pistol = 5,
		/obj/item/firing_pin = 5,
		/obj/item/grenade/empgrenade = 15,
		/obj/item/clothing/gloves/tackler/combat/insulated = 10,
		/obj/item/clothing/shoes/sneakers/noslip = 10
		)

/obj/effect/spawner/lootdrop/low_tools
	name = "random basic tool(s) spawner"
	lootcount = 1
	loot = list(
		/obj/item/screwdriver = 1,
		/obj/item/wrench = 1,
		/obj/item/weldingtool/mini = 1,
		/obj/item/crowbar = 1,
		/obj/item/wirecutters = 1,
		/obj/item/analyzer = 1,
		/obj/item/t_scanner = 1
		)

/obj/effect/spawner/lootdrop/high_tools
	name = "random adv tool(s) spawner"
	lootcount = 1
	loot = list(
		/obj/item/screwdriver/power = 1,
		/obj/item/weldingtool/experimental = 1,
		/obj/item/crowbar/power = 1,
		/obj/item/analyzer = 1,
		/obj/item/multitool/tricorder = 1
		)

/obj/effect/spawner/lootdrop/welder_tools
	name = "random safe welder tool(s) spawner"
	lootcount = 1
	loot = list(
		/obj/item/weldingtool = 1,
		/obj/item/weldingtool/mini = 1,
		/obj/item/weldingtool/hugetank = 1,
		/obj/item/weldingtool/largetank = 1
		)

/obj/effect/spawner/lootdrop/tool_box
	name = "random safe tool box(es) spawner"
	lootcount = 1
	loot = list(
		/obj/item/storage/toolbox/mechanical = 1,
		/obj/item/storage/toolbox/mechanical/old = 1,
		/obj/item/storage/toolbox/emergency = 1,
		/obj/item/storage/toolbox/emergency/old = 1,
		/obj/item/storage/toolbox/electrical = 1,
		/obj/item/storage/toolbox/syndicate = 1,
		/obj/item/storage/toolbox/artistic = 1,
		/obj/item/storage/toolbox/gold_fake = 1,
		/obj/item/storage/toolbox/rubber = 1
		)

/obj/effect/spawner/lootdrop/healing_kits
	name = "random safe medical kit(s) spawner"
	lootcount = 1
	loot = list(
		/obj/item/storage/firstaid/regular = 1,
		/obj/item/storage/firstaid/ancient = 1,
		/obj/item/storage/firstaid/fire = 1,
		/obj/item/storage/firstaid/toxin = 1,
		/obj/item/storage/firstaid/radbgone = 1,
		/obj/item/storage/firstaid/o2 = 1,
		/obj/item/storage/firstaid/brute = 1
		)

/obj/effect/spawner/lootdrop/breathing_tanks
	name = "random internal tank(s) spawner"
	lootcount = 1
	loot = list(
		/obj/item/tank/internals/oxygen = 1,
		/obj/item/tank/internals/oxygen/yellow = 1,
		/obj/item/tank/internals/oxygen/red = 1,
		/obj/item/tank/internals/air = 1,
		/obj/item/tank/internals/plasmaman = 1,
		/obj/item/tank/internals/plasmaman/belt = 1,
		/obj/item/tank/internals/emergency_oxygen = 1,
		/obj/item/tank/internals/emergency_oxygen/engi = 1,
		/obj/item/tank/internals/emergency_oxygen/double = 1
		)

/obj/effect/spawner/lootdrop/breathing_masks
	name = "random internal mask(s) spawner"
	lootcount = 1
	loot = list(
		/obj/item/clothing/mask/gas = 2,
		/obj/item/clothing/mask/gas/glass = 4,
		/obj/item/clothing/mask/breath = 5,
		/obj/item/clothing/mask/breath/medical = 1
		)

/obj/effect/spawner/lootdrop/welder_tools/no_turf
	spawn_on_turf = FALSE

/obj/effect/spawner/lootdrop/low_tools/no_turf
	spawn_on_turf = FALSE

/obj/effect/spawner/lootdrop/breathing_tanks/no_turf
	spawn_on_turf = FALSE

/obj/effect/spawner/lootdrop/breathing_masks/no_turf
	spawn_on_turf = FALSE

/obj/effect/spawner/lootdrop/coin/no_turf
	spawn_on_turf = FALSE

/obj/effect/spawner/lootdrop/space_cash/no_turf
	spawn_on_turf = FALSE

/obj/effect/spawner/lootdrop/druggie_pill/no_turf
	spawn_on_turf = FALSE

/obj/effect/spawner/lootdrop/gloves/no_turf
	spawn_on_turf = FALSE

/obj/effect/spawner/lootdrop/cig_packs/no_turf
	spawn_on_turf = FALSE

/obj/effect/spawner/lootdrop/cigars_cases/no_turf
	spawn_on_turf = FALSE

/obj/effect/spawner/lootdrop/glowstick/no_turf
	spawn_on_turf = FALSE

// Random Parts

/obj/effect/spawner/lootdrop/stock_parts
	name = "random stock parts spawner"
	lootcount = 1
	loot = list(
				/obj/item/stock_parts/capacitor,
				/obj/item/stock_parts/scanning_module,
				/obj/item/stock_parts/manipulator,
				/obj/item/stock_parts/micro_laser,
				/obj/item/stock_parts/matter_bin,
				/obj/item/stock_parts/cell
				)

// Random Weapon Parts

/obj/effect/spawner/lootdrop/weapon_parts
	name = "random weapon parts spawner 50%"
	lootcount = 1
	spawn_on_turf = FALSE
	loot = list("" = 50,
		/obj/item/weaponcrafting/receiver = 25,
		/obj/item/weaponcrafting/stock = 25,
		)

/obj/effect/spawner/lootdrop/weapon_parts
	name = "random weapon parts spawner 20%"
	lootcount = 1
	spawn_on_turf = FALSE
	loot = list("" = 80,
		/obj/item/weaponcrafting/receiver = 5,
		/obj/item/weaponcrafting/stock = 5,
		)

/obj/effect/spawner/lootdrop/ammo
	name = "random ammo 75%"
	lootcount = 1
	spawn_on_turf = FALSE
	loot = list("" = 25,
		/obj/item/ammo_box/magazine/wt550m9 = 1,
		/obj/item/ammo_casing/shotgun/buckshot = 7,
		/obj/item/ammo_casing/shotgun/rubbershot = 7,
		/obj/item/ammo_casing/a762 = 15,
		/obj/item/ammo_box/a762 = 15,
		)

/obj/effect/spawner/lootdrop/ammo/fiftypercent
	name = "random ammo 50%"
	lootcount = 1
	spawn_on_turf = FALSE
	loot = list("" = 50,
		/obj/item/ammo_box/magazine/wt550m9 = 2,
		/obj/item/ammo_casing/shotgun/buckshot = 10,
		/obj/item/ammo_casing/shotgun/rubbershot = 10,
		/obj/item/ammo_casing/a762 = 7,
		/obj/item/ammo_box/a762 = 7,
		)

/obj/effect/spawner/lootdrop/ammo/shotgun
	name = "random ammo 50%"
	lootcount = 1
	spawn_on_turf = FALSE
	loot = list("" = 50,
		/obj/item/ammo_box/shotgun/loaded/buckshot = 5,
		/obj/item/ammo_box/shotgun/loaded/beanbag = 5,
		/obj/item/ammo_box/shotgun/loaded/incendiary = 5,
		/obj/item/ammo_casing/shotgun/buckshot = 8,
		/obj/item/ammo_casing/shotgun/rubbershot = 9,
		/obj/item/ammo_casing/shotgun = 8,
		/obj/item/ammo_casing/shotgun/incendiary = 10,
		)

/obj/effect/spawner/lootdrop/melee
	name = "Random Melee Weapon"
	desc = "This is a random melee weapon."
	icon_state = "esword_dual"
	lootcount = 1
	loot = list(
		/obj/item/kitchen/knife/combat = 1,
		/obj/item/kitchen/knife/butcher = 1,
		/obj/item/kitchen/rollingpin = 1,
		/obj/item/melee/baton = 1,
		/obj/item/melee/classic_baton = 1,
		/obj/item/kitchen/knife = 1,
		/obj/item/melee/classic_baton/telescopic/contractor_baton = 1,
		/obj/item/melee/chainofcommand = 1,
		/obj/item/melee/powerfist = 1,
		/obj/item/spear = 1,
		/obj/item/hatchet = 1,
		/obj/item/melee/transforming/energy/sword = 1,
		/obj/item/extinguisher = 1,
		/obj/item/dualsaber = 1,
		/obj/item/fireaxe = 1,
		/obj/item/inteq_sledgehammer = 1,
		/obj/item/circular_saw = 1,
		/obj/item/claymore = 1,
		/obj/item/scalpel = 1,
		/obj/item/broken_bottle = 1,
		/obj/item/scythe = 1,
		/obj/item/melee/arm_blade = 1,
		/obj/item/melee/transforming/energy/axe = 1,
		/obj/item/melee/transforming/energy/blade = 1,
		/obj/item/banhammer = 1,
		)

/// Mail loot spawner. Some sort of random and rare building tool. No alien tech here.
/obj/effect/spawner/lootdrop/space/fancytool/engineonly
	loot = list(
		/obj/item/wrench/caravan = 1,
		/obj/item/wirecutters/caravan = 1,
		/obj/item/screwdriver/caravan = 1,
		/obj/item/crowbar/red/caravan = 1
	)

/// Mail loot spawner. Drop pool of advanced medical tools typically from research. Not endgame content.
/obj/effect/spawner/lootdrop/space/fancytool/advmedicalonly
	loot = list(
		/obj/item/scalpel/advanced = 1,
		/obj/item/retractor/advanced = 1,
		/obj/item/surgicaldrill/advanced = 1
	)

/// Mail loot spawner. Some sort of random and rare surgical tool. Alien tech found here.
/obj/effect/spawner/lootdrop/space/fancytool/raremedicalonly
	loot = list(
		/obj/item/scalpel/alien = 1,
		/obj/item/hemostat/alien = 1,
		/obj/item/retractor/alien = 1,
		/obj/item/circular_saw/alien = 1,
		/obj/item/surgicaldrill/alien = 1,
		/obj/item/cautery/alien = 1
	)

#undef ILLEGAL_LOOT_DELAY_MIN
#undef ILLEGAL_LOOT_DELAY_MAX
#undef ILLEGAL_LOOT_DELAY_ROUND
#undef ILLEGAL_LOOT_DELAY_CHANCE

/obj/effect/spawner/random/armory/laser_gun
	parent_type = /obj/effect/spawner/lootdrop/armory_contraband

/obj/effect/spawner/random/contraband/grenades/dangerous
	parent_type = /obj/effect/spawner/lootdrop
	loot = list(
		/obj/item/grenade/frag = 3,
		/obj/item/grenade/smokebomb = 3,
		/obj/item/grenade/empgrenade = 2,
	)

/obj/effect/spawner/random/medical/medkit
	parent_type = /obj/effect/spawner/lootdrop/healing_kits
	loot = list(
		/obj/item/storage/firstaid/regular = 4,
		/obj/item/storage/firstaid/brute = 2,
		/obj/item/storage/firstaid/fire = 2,
		/obj/item/storage/firstaid/toxin = 2,
	)

/obj/effect/spawner/random/medical/minor_healing
	parent_type = /obj/effect/spawner/lootdrop
	loot = list(
		/obj/item/reagent_containers/hypospray/medipen = 3,
		/obj/item/stack/medical/bruise_pack = 2,
		/obj/item/stack/medical/ointment = 2,
	)

/obj/effect/spawner/random/trash/garbage
	parent_type = /obj/effect/spawner/lootdrop/trashbin
