/// Обычные рыболовные источники для водоёмов и мелких водопроводных объектов.
/datum/fish_source/water
	catalog_description = "Открытая вода"
	fishing_difficulty = FISHING_DEFAULT_DIFFICULTY
	background = "background_default"

/datum/fish_source/water/freshwater
	fish_table = list(
		FISHING_DUD = 20,
		/obj/item/fish/goldfish = 25,
		/obj/item/fish/guppy = 20,
		/obj/item/fish/angelfish = 12,
		/obj/item/fish/plasmatetra = 10,
		/obj/item/fish/catfish = 8,
		/obj/item/fish/perch = 10,
		/obj/item/fish/tadpole = 8,
		/obj/item/fish/sacabambaspis = 4,
		/obj/item/fish/goldfish/three_eyes = 2,
		/obj/item/fish/zipzap = 1,
		/obj/item/fish/sockeye_salmon = 4,
		/obj/item/fish/arctic_char = 3,
		/obj/item/fish/pike = 2,
		/obj/item/fish/lcm/bass = 6,
		/obj/item/fish/lcm/trout = 3,
		/obj/item/fish/lcm/eel = 3,
		/obj/item/fish/lcm/northernpike = 2,
		/obj/item/fish/lcm/salmon = 4,
		/obj/item/fish/lcm/yang = 1,
		/obj/item/fish/lcm/yin = 1,
		/obj/item/fish/lcm/ufo = 1,
		/obj/item/fish/lcm/unidentified_fish_object = 1,
		/obj/item/fish/lcm/waterflea = 3,
		/obj/item/fish/lcm/weever_blue_album = 1,
		/obj/item/fish/lcm/mosb = 1,
		/obj/item/fishing_rod/fiberglass = 1,
		/obj/item/bait_can/worm = 2,
		/obj/item/forge_component/broken_harpoon_tip = 1,
	)
	associated_safe_turfs = list(/turf/open/water)

/datum/fish_source/water/saltwater
	fish_table = list(
		FISHING_DUD = 20,
		/obj/item/fish/clownfish = 22,
		/obj/item/fish/cardinal = 18,
		/obj/item/fish/greenchromis = 18,
		/obj/item/fish/firefish = 12,
		/obj/item/fish/pufferfish = 9,
		/obj/item/fish/lanternfish = 8,
		/obj/item/fish/plaice = 10,
		/obj/item/fish/stingray = 4,
		/obj/item/fish/squid = 4,
		/obj/item/fish/monkfish = 3,
		/obj/item/fish/swordfish = 2,
		/obj/item/fish/clownfish/lube = 1,
		/obj/item/fish/lcm/blue_tang = 10,
		/obj/item/fish/lcm/sheephead = 4,
		/obj/item/fish/lcm/bluefintuna = 2,
		/obj/item/fish/lcm/smolshark = 3,
		/obj/item/fish/lcm/marine_shrimp = 8,
		/obj/item/fish/lcm/lobster = 4,
		/obj/item/fish/lcm/trout = 2,
		/obj/item/fish/lcm/seabunny = 1,
		/obj/item/fish/lcm/fishmael = 1,
		/obj/item/fish/lcm/searabbit = 1,
		/obj/item/fish/lcm/tuna_pallid = 1,
		/obj/item/fish/lcm/deep_fry = 1,
		/obj/item/fish/lcm/pigfish = 1,
		/obj/item/fish/sockeye_salmon = 3,
		/obj/item/fish/armorfish = 3,
		/obj/item/fish/gunner_jellyfish = 2,
		/obj/item/fish/needlefish = 4,
		/obj/item/fish/moonfish = 2,
		/obj/item/fish/moonfish/dwarf = 3,
		/obj/item/fishing_rod/titanium = 1,
		/obj/item/forge_component/broken_harpoon_tip = 1,
	)
	associated_safe_turfs = list(/turf/open/water)

/datum/fish_source/water/anadromous
	fish_table = list(
		FISHING_DUD = 15,
		/obj/item/fish/sockeye_salmon = 30,
		/obj/item/fish/arctic_char = 25,
		/obj/item/fish/pike = 20,
		/obj/item/fish/pike/armored = 4,
		/obj/item/fish/goldfish = 10,
		/obj/item/fish/catfish = 8,
	)
	associated_safe_turfs = list(/turf/open/water)

/datum/fish_source/water/any
	fish_table = list(
		FISHING_DUD = 20,
		/obj/item/fish/goldfish = 10,
		/obj/item/fish/guppy = 10,
		/obj/item/fish/angelfish = 8,
		/obj/item/fish/clownfish = 10,
		/obj/item/fish/cardinal = 8,
		/obj/item/fish/greenchromis = 8,
		/obj/item/fish/plasmatetra = 6,
		/obj/item/fish/catfish = 5,
		/obj/item/fish/perch = 6,
		/obj/item/fish/firefish = 4,
		/obj/item/fish/pufferfish = 3,
		/obj/item/fish/tadpole = 4,
		/obj/item/fish/sacabambaspis = 2,
		/obj/item/fish/goldfish/three_eyes = 1,
		/obj/item/fish/zipzap = 1,
		/obj/item/fish/sockeye_salmon = 3,
		/obj/item/fish/arctic_char = 2,
		/obj/item/fish/pike = 1,
		/obj/item/fish/lanternfish = 2,
		/obj/item/fish/plaice = 2,
		/obj/item/fish/stingray = 1,
		/obj/item/fish/squid = 1,
		/obj/item/fish/monkfish = 1,
		/obj/item/fish/swordfish = 1,
		/obj/item/fish/clownfish/lube = 1,
		/obj/item/fish/lcm/bass = 4,
		/obj/item/fish/lcm/trout = 2,
		/obj/item/fish/lcm/eel = 2,
		/obj/item/fish/lcm/northernpike = 1,
		/obj/item/fish/lcm/salmon = 2,
		/obj/item/fish/lcm/yang = 1,
		/obj/item/fish/lcm/yin = 1,
		/obj/item/fish/lcm/ufo = 1,
		/obj/item/fish/lcm/unidentified_fish_object = 1,
		/obj/item/fish/lcm/waterflea = 2,
		/obj/item/fish/lcm/weever_blue_album = 1,
		/obj/item/fish/lcm/mosb = 1,
		/obj/item/fish/lcm/blue_tang = 3,
		/obj/item/fish/lcm/sheephead = 1,
		/obj/item/fish/lcm/bluefintuna = 1,
		/obj/item/fish/lcm/smolshark = 1,
		/obj/item/fish/lcm/marine_shrimp = 2,
		/obj/item/fish/lcm/lobster = 1,
		/obj/item/fish/lcm/seabunny = 1,
		/obj/item/fish/lcm/fishmael = 1,
		/obj/item/fish/lcm/searabbit = 1,
		/obj/item/fish/lcm/tuna_pallid = 1,
		/obj/item/fish/lcm/deep_fry = 1,
		/obj/item/fish/lcm/pigfish = 1,
		/obj/item/fish/armorfish = 1,
		/obj/item/fish/gunner_jellyfish = 1,
		/obj/item/fish/needlefish = 2,
		/obj/item/fish/moonfish = 1,
		/obj/item/fish/moonfish/dwarf = 1,
		/obj/item/bait_can/worm = 2,
		/obj/item/forge_component/broken_harpoon_tip = 1,
	)
	associated_safe_turfs = list(/turf/open/water)

/datum/fish_source/water/pool
	catalog_description = "Плавательный бассейн"
	fishing_difficulty = FISHING_EASY_DIFFICULTY
	fish_table = list(
		FISHING_DUD = 30,
		/obj/item/fish/goldfish = 20,
		/obj/item/fish/guppy = 20,
		/obj/item/fish/clownfish = 10,
		/obj/item/fish/plasmatetra = 6,
		/obj/item/fish/tadpole = 6,
		/obj/item/fish/starfish = 3,
		/obj/item/stack/spacecash/c10 = 3,
		/obj/item/forge_component/broken_harpoon_tip = 1,
	)

/datum/fish_source/water/sink
	catalog_description = "Раковина"
	fishing_difficulty = FISHING_EASY_DIFFICULTY
	fish_table = list(
		FISHING_DUD = 35,
		/obj/item/fish/goldfish = 18,
		/obj/item/fish/guppy = 12,
		/obj/item/fish/tadpole = 10,
		/obj/item/fish/ratfish = 6,
		/obj/item/fish/sludgefish = 4,
		/obj/item/fish/sludgefish/purple = 1,
		/obj/item/fish/slimefish = 3,
		/obj/item/fish/fryish = 2,
		/obj/item/fish/fryish/fritterish = 1,
		/obj/item/fish/fryish/nessie = 1,
		/obj/item/fish/lcm/boxin_man = 1,
		/obj/item/fish/lcm/walkin_man = 1,
		/obj/item/fish/lcm/unidentified_fish_object = 1,
		/obj/item/fish/lcm/mosb = 1,
		/obj/item/fish/lcm/tuna_pallid = 1,
		/obj/item/fish/lcm/piscine_mermaid = 1,
		/obj/item/fish/lcm/weever_blue_album = 1,
		/obj/item/fish/lcm/siltcurrent = 1,
		/obj/item/stack/spacecash/c1 = 4,
		/obj/item/trash/plate = 4,
		/obj/item/soap = 2,
	)

// Вешаем рыболовные места на водные тайлы и разливы жидкости.
/turf/open/water/Initialize(mapload)
	. = ..()
	if(istype(get_area(src), /area/holodeck))
		return
	AddComponent(/datum/component/fishing_spot, GLOB.preset_fish_sources[/datum/fish_source/water/any])

/turf/open/pool/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/fishing_spot, GLOB.preset_fish_sources[/datum/fish_source/water/pool])

/obj/structure/toilet/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/fishing_spot, GLOB.preset_fish_sources[/datum/fish_source/toilet])

/obj/structure/sink/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/fishing_spot, GLOB.preset_fish_sources[/datum/fish_source/water/sink])

/obj/structure/urinal/Initialize(no_shit = FALSE)
	. = ..()
	AddComponent(/datum/component/fishing_spot, GLOB.preset_fish_sources[/datum/fish_source/toilet])

/obj/machinery/shower/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/fishing_spot, GLOB.preset_fish_sources[/datum/fish_source/water/sink])

/obj/structure/reagent_dispensers/water_cooler/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/fishing_spot, GLOB.preset_fish_sources[/datum/fish_source/water/sink])


/// Главное сокровище любой станции - унитаз.
/datum/fish_source/toilet
	catalog_description = "Мутная вода унитаза"
	fishing_difficulty = FISHING_EASY_DIFFICULTY
	background = "background_dank"
	duds = list("ничего", "просто вода", "крючок пуст")
	fish_table = list(
		FISHING_DUD = 30,
		/obj/item/fish/ratfish = 20,
		/obj/item/fish/sludgefish = 10,
		/obj/item/fish/slimefish = 8,
		/obj/item/fish/donkfish = 5,
		/obj/item/fish/emulsijack = 3,
		/obj/item/fish/baby_carp = 4,
		/obj/item/fish/goldfish = 3,
		/obj/item/stack/spacecash/c1 = 5,
		/obj/item/trash/plate = 3,
		/obj/item/soap = 2,
		/obj/item/reagent_containers/food/snacks/badrecipe = 2,
		/obj/item/shrimp_boat_ticket = 0.2,
	)
	fish_counts = list(
		/obj/item/fish/donkfish = 2,
		/obj/item/fish/emulsijack = 1,
	)
	fish_count_regen = list(
		/obj/item/fish/donkfish = 15 MINUTES,
		/obj/item/fish/emulsijack = 25 MINUTES,
	)

/datum/fish_source/moisture_trap
	catalog_description = "Ловушка влаги"
	fishing_difficulty = FISHING_EASY_DIFFICULTY
	fish_table = list(
		FISHING_DUD = 40,
		/obj/item/fish/tadpole = 20,
		/obj/item/fish/ratfish = 10,
		/obj/item/fish/sludgefish = 8,
		/obj/item/fish/slimefish = 5,
		/obj/item/trash/plate = 5,
		/obj/item/soap = 3,
	)

/datum/fish_source/chasm
	catalog_description = "Бездонная пропасть"
	fishing_difficulty = FISHING_DEFAULT_DIFFICULTY
	background = "background_chasm"
	fish_table = list(
		FISHING_DUD = 20,
		/obj/item/fish/chasm_crab = 25,
		/obj/item/fish/lavaloop = 8,
		/obj/item/fish/skin_crab = 2,
		/obj/item/fish/soul = 1,
		/obj/item/fish/mastodon = 1,
		/obj/item/fish/lcm/siltcurrent = 1,
		/obj/item/stack/sheet/bone = 12,
		/obj/item/stack/ore/slag = 8,
		/obj/item/stack/spacecash/c50 = 3,
	)

/datum/fish_source/space
	catalog_description = "Открытый космос"
	fishing_difficulty = FISHING_DEFAULT_DIFFICULTY + 10
	background = "background_space"
	fish_table = list(
		FISHING_DUD = 12,
		/obj/item/fish/starfish = 16,
		/obj/item/fish/baby_carp = 14,
		/obj/item/fish/sand_surfer = 6,
		/obj/item/fish/sand_crab = 6,
		/obj/item/fish/bumpy = 5,
		/obj/item/stack/ore/bluespace_crystal = 2,
	)
	associated_safe_turfs = list(/turf/open/space)

/datum/fish_source/lava
	catalog_description = "Лавовые потоки"
	fishing_difficulty = FISHING_DEFAULT_DIFFICULTY + 20
	background = "background_lavaland"
	fish_table = list(
		FISHING_DUD = 8,
		/obj/item/fish/chasm_crab = 18,
		/obj/item/fish/lavaloop = 14,
		/obj/item/fish/boned = 6,
		/obj/item/stack/sheet/bone = 8,
		/obj/item/stack/ore/slag = 6,
		/obj/structure/closet/crate/necropolis/tendril = 1,
		/obj/item/stack/sheet/mineral/runite = 1,
	)
	// Сундук из лавы появляется редко и восстанавливается за 27 минут.
	fish_counts = list(
		/obj/structure/closet/crate/necropolis/tendril = 1,
	)
	fish_count_regen = list(
		/obj/structure/closet/crate/necropolis/tendril = 27 MINUTES,
	)
	associated_safe_turfs = list(/turf/open/lava)

/datum/fish_source/lava/reason_we_cant_fish(obj/item/fishing_rod/rod, mob/fisherman, atom/parent)
	if(!istype(rod) || !rod.line || !(rod.line.resistance_flags & LAVA_PROOF))
		return "Для рыбалки в лаве нужна укреплённая или огнеупорная леска."
	return ..()


/// Датум, который вытаскивает всё, что свалилось в пропасть.
/datum/chasm_detritus
	/// Шанс в процентах вытащить что-нибудь из default_contents.
	var/default_contents_chance = 25
	/// Улов, который достанется даже из пустой ямы.
	var/static/list/default_contents = list(
		/obj/item/stack/sheet/bone = 6,
		/obj/item/stack/ore/slag = 4,
		/obj/effect/mob_spawn/human/skeleton = 2,
	)

/datum/chasm_detritus/proc/dispense_detritus(atom/spawn_location, atom/fishing_spot)
	var/default_spawn = pick(default_contents)
	return new default_spawn(spawn_location)

/datum/chasm_detritus/restricted
	var/chasm_storage_restricted_type = /obj

/datum/chasm_detritus/restricted/objects
	default_contents_chance = 12.5

/datum/chasm_detritus/restricted/bodies
	default_contents_chance = 12.5
	chasm_storage_restricted_type = /mob
