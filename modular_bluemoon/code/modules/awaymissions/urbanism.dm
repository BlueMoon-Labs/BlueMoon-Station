/turf/closed/mineral/mesarock
	name = "rock"
	icon = 'icons/turf/mining.dmi'
	smooth_icon = 'icons/turf/walls/rock_wall.dmi'
	icon_state = "rockyash"
	smooth = SMOOTH_MORE|SMOOTH_BORDER
	canSmoothWith = list (/turf/closed)
	var/resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF
	explosion_block = INFINITY
	wave_explosion_block = INFINITY

/turf/closed/mineral/mesarock/Initialize(mapload)
	. = ..()
	// Сердцевина скалы (все 8 соседей - та же mesarock) никогда не видна
	// и не доступна: убираем TURF_DYNAMIC_LIGHTING, чтобы на ней не создавался
	// lighting_object (17к штук на мёртвой скале жрали ~130 МБ), и не вешаем
	// сигнал телепорта - NOTELEPORT зоны гейта и так режет телепортацию в мезу.
	// Краевая скала (есть не-скальный сосед) свет и сигнал сохраняет.
	var/edge_rock = FALSE
	for(var/dir in GLOB.alldirs)
		if(!istype(get_step(src, dir), /turf/closed/mineral/mesarock))
			edge_rock = TRUE
			break
	if(edge_rock)
		RegisterSignal(src, COMSIG_ATOM_INTERCEPT_TELEPORT, PROC_REF(block_teleport))
	else
		turf_flags &= ~TURF_DYNAMIC_LIGHTING

/turf/closed/mineral/mesarock/proc/block_teleport(datum/source, channel, turf/origin, turf/destination)
	SIGNAL_HANDLER
	return COMPONENT_BLOCK_TELEPORT


/turf/closed/mineral/mesarock/rust_heretic_act()
	return

/turf/closed/mineral/mesarock/TerraformTurf(path, new_baseturf, flags, defer_change = FALSE, ignore_air = FALSE)
	return

/turf/closed/mineral/mesarock/acid_act(acidpwr, acid_volume, acid_id)
	return FALSE

/turf/closed/mineral/mesarock/acid_melt()
	return

/turf/closed/mineral/mesarock/Melt()
	to_be_destroyed = FALSE
	return src

/turf/closed/mineral/mesarock/singularity_act()
	return

/turf/closed/mineral/mesarock/attackby(obj/item/pickaxe/I, mob/user, params)
	return

/turf/closed/mineral/mesarock/attack_hand(mob/user)
	return

/turf/closed/mineral/mesarock/attack_animal(mob/living/simple_animal/user, list/modifiers)
	return

/turf/closed/mineral/mesarock/attack_alien(mob/living/carbon/alien/user, list/modifiers)
	return

/turf/closed/mineral/mesarock/attack_hulk(mob/living/carbon/human/H)
	return

/turf/closed/mineral/mesarock/ex_act(severity, target, origin)
	return

/turf/closed/mineral/mesarock/gets_drilled(user, give_exp = FALSE)
	return

/obj/machinery/power/floodlight/urbanismlight
	name = "Floodlight"
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism.dmi'
	icon_state = "oldfloodlight"
	anchored = TRUE
	armor_type = /datum/armor/urbanism_lights_and_barrels

/obj/machinery/power/floodlight/urbanismlight/mesaspec
	icon_state = "oldfloodlight_on"
	layer = 4
	light_range = 15
	light_color = "#5e737e"
	light_flags = LIGHT_NO_RANGE_CAP
	max_integrity = 9999999


/obj/structure/closet/crate/urbanismcrate
	name = "military crate"
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism.dmi'
	icon_state = "milcrate"

/obj/structure/closet/crate/large/urbanismcratelarge
	name = "big box"
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism.dmi'
	icon_state = "box"

/obj/structure/closet/crate/large/urbanismcratelarge/mil
	name = "big military box"
	icon_state = "boxmil"

/obj/structure/urbanismdamagedbarrel
	name = "Old rusty barrel"
	desc = "Старая бочка с каким-то хламом внутри."
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism.dmi'
	icon_state = "drumfire"
	anchored = TRUE
	density = TRUE
	armor_type = /datum/armor/urbanism_lights_and_barrels

/obj/structure/reagent_dispensers/urbanismbarrel
	name = "Barrel"
	desc = "Типичная бочка. Содержит... Что-то"
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism.dmi'
	icon_state = "barrel"
	anchored = TRUE
	armor_type = /datum/armor/urbanismbarrel

/obj/structure/reagent_dispensers/urbanismbarrel/red
	icon_state = "redbarrel"
	reagent_id = /datum/reagent/fuel
	tank_volume = 300

/obj/structure/barricade/urbanism
	name = "Barricade"
	desc = "Обычная баррикада, предназначенная для защиты таких идиотов, как ты, от опасности."
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism.dmi'
	icon_state = "crowd_barrier"
	anchored = TRUE
	density = TRUE
	pass_flags_self = LETPASSTHROW
	max_integrity = 280
	proj_pass_rate = 20
	climbable = TRUE
	armor_type = /datum/armor/urbanism

/obj/structure/barricade/urbanism/roadblock
	resistance_flags = INDESTRUCTIBLE
	icon_state = "concrete"

/obj/structure/urbanismpile
	name = "Trash Crate"
	desc = "Ящик полный мусора... Нашли кого-нибудь?"
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism.dmi'
	icon_state = "dumpsteropen_halffull"
	resistance_flags = INDESTRUCTIBLE
	anchored = TRUE
	density = TRUE

/obj/structure/urbanismtire
	name = "Tire"
	desc = "Шина для автомобилей и каминов"
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism.dmi'
	icon_state = "shina"
	anchored = TRUE
	density = TRUE
	armor_type = /datum/armor/urbanismtire

/obj/structure/urbanismpower
	name = "Power Line"
	desc = "Эта необычная старая вышка обеспечивает электричеством то место, где вы сейчас находитесь"
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism_structure32x64.dmi'
	icon_state = "powerline"
	anchored = TRUE
	density = TRUE
	armor_type = /datum/armor/urbanism_reinforced
	layer = SPACEVINE_LAYER

/obj/structure/urbanismpower/transformer
	name = "Power transformer"
	desc = "электротехническое устройство в сетях электроснабжения с двумя или более обмотками, который посредством электромагнитной индукции преобразует одну величину переменного напряжения и тока в другую величину переменного напряжения и тока, той же частоты без изменения её передаваемой мощности"
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism_structure32x64.dmi'
	icon_state = "powertransformer"

/obj/structure/urbanismbigcrate
	name = "Big boxes"
	desc = "Одна большая коробка, а на ней — другая, поменьше. По правде говоря, они пусты."
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism_structure32x64.dmi'
	icon_state = "crate"
	anchored = TRUE
	density = TRUE
	armor_type = /datum/armor/urbanism_reinforced
	layer = SPACEVINE_LAYER

/obj/structure/urbanismbigcrate/alt
	name = "heavy boxes"
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism.dmi'
	icon_state = "boxalt"


/obj/structure/urbanismcars
	name = "Damaged car"
	desc = "Просто потерянный во времени сломанный (и немного ржавый) автомобиль"
	icon = 'modular_bluemoon/icons/obj/urbanism/vehicles140x140.dmi'
	icon_state = "car_wreck"
	anchored = TRUE
	density = TRUE
	armor_type = /datum/armor/urbanismcars
	layer = SPACEVINE_LAYER

/obj/structure/urbanismradio
	name = "Radio"
	desc = "Большая ржавая радиовышка"
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism_structure32x64.dmi'
	icon_state = "radio"
	anchored = TRUE
	density = TRUE
	armor_type = /datum/armor/urbanism_reinforced
	layer = SPACEVINE_LAYER


/obj/structure/urbanismdisplay
	name = "Black mesa based display"
	desc = "Похоже, что BIOS Black Mesa - отстой."
	icon = 'modular_bluemoon/icons/obj/urbanism/mesa_display.dmi'
	icon_state = "display_broken"
	anchored = TRUE
	density = FALSE
	armor_type = /datum/armor/urbanism_reinforced
	light_range = 5
	light_color = "#2652e2"
	max_integrity = 9999999
	layer = SPACEVINE_LAYER

/obj/structure/urbanismdisplay/urbanismchalk
	name = "Big chalkboard"
	desc = "Здесь много символов и текста... Эти умные слова и научные формулы едва ли можно понять."
	icon = 'modular_bluemoon/icons/obj/urbanism/mesa_display.dmi'
	icon_state = "chalkboard"
	anchored = TRUE
	density = FALSE
	armor_type = /datum/armor/urbanism_reinforced
	light_range = FALSE
	light_color = FALSE
	max_integrity = 9999999

/obj/structure/urbanismmachines

	name = "old machine"
	desc = "какая-то старая (а иногда и сломанная) машина"
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism.dmi'
	icon_state = "server_desrtoyed"
	anchored = TRUE
	density = TRUE
	armor_type = /datum/armor/urbanism_machinery

/obj/structure/urbanismmachines/hecucamp

	name = "abandoned camp"
	desc = "заброшенный лагерь хеку"
	icon = 'modular_bluemoon/icons/obj/urbanism/camps.dmi'
	icon_state = "camp"
	anchored = TRUE
	density = TRUE
	armor = list(MELEE = 30, BULLET =50, LASER = 30, ENERGY = 20, BOMB = 70, BIO = 15, RAD = 10, FIRE = 40, ACID = 30)

/obj/structure/urbanismmachines/osprey

	name = "crushed osprey"
	desc = "здесь произошло что-то ужасное..."
	icon = 'modular_bluemoon/icons/obj/urbanism/crushedosprey.dmi'
	icon_state = "crushedosprey"
	anchored = TRUE
	density = TRUE
	armor = list(MELEE = 30, BULLET =50, LASER = 30, ENERGY = 20, BOMB = 70, BIO = 15, RAD = 10, FIRE = 40, ACID = 30)


/obj/structure/urbanismmachines/server

	name = "old server"
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism_structure32x64.dmi'
	icon_state = "server"

/obj/structure/urbanismmounted

	name = "Mounted kind of machine"
	desc = "здесь много терминалов и генераторов... Будьте осторожны"
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism.dmi'
	icon_state = "terminal_broken"
	anchored = TRUE
	density = FALSE
	armor_type = /datum/armor/urbanism_machinery


/obj/structure/urbanismbillboard
	name = "Big billboard"
	desc = "ВАШЕ ОБЪЯВЛЕНИЕ МОЖЕТ БЫТЬ ЗДЕСЬ!"
	icon = 'modular_bluemoon/icons/obj/urbanism/bilboards.dmi'
	icon_state = "bilboard1"
	anchored = TRUE
	density = TRUE
	armor_type = /datum/armor/urbanismbillboard
	light_range = FALSE
	light_color = FALSE
	max_integrity = 9999999
	layer = SPACEVINE_LAYER


/obj/structure/rockpilemesa
	name = "large rocks"
	icon_state = "rocks"
	icon = 'modular_bluemoon/icons/obj/urbanism/stone.dmi'
	icon_state = "stone1"
	color = "#f79668"

/obj/effect/turf_decal/misc/brokenwalls
	name = "crushed wall"
	icon = 'modular_bluemoon/icons/obj/urbanism/decals.dmi'
	icon_state = "brokenwall2"

/obj/effect/turf_decal/misc/brokenwalls/alt
	icon_state = "brokenwall1"


/obj/effect/turf_decal/weather/rock
	name = "rocks"
	icon = 'modular_bluemoon/icons/obj/urbanism/decals.dmi'
	icon_state = "rock"

/obj/structure/mesaflora
	name = "bush"
	desc = "Дикое растение, встречающееся в джунглях."
	icon = 'modular_bluemoon/icons/obj/urbanism/flora.dmi'
	icon_state = "flora1"
	anchored = TRUE
	density = FALSE

/obj/structure/deadmesa
	name = "Damaged body"
	desc = "Ужасающие последствия каскадного резонанса."
	icon = 'modular_bluemoon/icons/obj/urbanism/deadhuman.dmi'
	icon_state = "deadhecu"
	anchored = TRUE
	density = FALSE
	armor_type = /datum/armor/urbanism_reinforced
	var/loot_amount = 2
	var/scavenge_time = 5 SECONDS
	var/can_use_hands = TRUE
	var/looted = FALSE
	var/list/loot = list(
		/obj/item/ammo_box/magazine/p90 = 10,
		/obj/item/ammo_box/magazine/mp5 = 10,
		/obj/item/grenade/frag = 5,
		/obj/item/ammo_box/magazine/scar = 8,
		/obj/item/ammo_box/magazine/fal/r10 = 8,
		/obj/item/clothing/shoes/jackboots = 15,
		/obj/item/storage/firstaid/regular = 5,
		/obj/item/ammo_box/magazine/m50 = 7,
		/obj/item/ammo_box/magazine/pistolm9mm = 12,
		/obj/item/clothing/gloves/combat = 10,
		/obj/item/gun/ballistic/automatic/pistol/hl9mm = 3
	)

/obj/structure/deadmesa/ComponentInitialize()
	. = ..()
	if(loot)
		AddElement(/datum/element/scavenging, loot_amount, loot, null, scavenge_time, can_use_hands, null, null, FALSE, NO_LOOT_RESTRICTION, 1)

/obj/structure/deadmesa/hecughost
	name = "Призрак лидера отряда HECU"
	desc = "Он точно потерялся... И он точно перепутал гейт Blackmesa с ihategordon. Появится ли blackmesa и тут? Что значит призрак этого парня? Зачем вы читаете его описание?"
	icon_state = "Hecughost"


/obj/structure/urbanismeffect
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanismmisc.dmi'
	icon_state = "red_big"
	anchored = TRUE
	density = FALSE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT // Prevent mouse interaction
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF
	move_resist = INFINITY
	obj_flags = 0

	vis_flags = VIS_INHERIT_PLANE

/obj/structure/urbanismeffect/take_damage(damage_amount, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, attack_dir)
	return

/obj/structure/urbanismeffect/fire_act(exposed_temperature, exposed_volume)
	return

/obj/structure/urbanismeffect/acid_act()
	return

/obj/structure/urbanismeffect/blob_act(obj/structure/blob/B)
	return

/obj/structure/urbanismeffect/attack_hulk(mob/living/carbon/human/user, does_attack_animation = 0)
	return FALSE

/obj/structure/urbanismeffect/experience_pressure_difference()
	return

/obj/structure/urbanismeffect/singularity_act()
	return FALSE

/obj/structure/urbanismeffect/ex_act(severity, target, origin)
	return

/obj/structure/urbanismeffect/ConveyorMove()
	return

/obj/structure/urbanismeffect/abstract

//заебала эта хуета с сломанными стейтами блять.
/obj/structure/flora/grass/snowgrass
	name = "snowy grass"
	desc = "Клочок заросшей травы."
	icon = 'icons/obj/flora/snowflora.dmi'
	icon_state = "snowgrass"

/obj/structure/urbanismhuge
	name = "huge construction"
	desc = "Боже мой, что это за огромная конструкция?"
	icon = 'modular_bluemoon/icons/obj/urbanism/hugeshit.dmi'
	icon_state = "huge1"
	anchored = TRUE
	density = TRUE
	armor = list(MELEE = 100, BULLET =100, LASER = 100, ENERGY = 100, BOMB = 20, BIO = 100, RAD = 100, FIRE = 100, ACID = 100)
	light_range = FALSE
	light_color = FALSE
	max_integrity = 5000
	layer = SPACEVINE_LAYER


/obj/structure/urbanismmachinery
	name = "heavy machinery"
	desc = "Огромная машина, вероятно, используемая в строительных работах."
	icon = 'modular_bluemoon/icons/obj/urbanism/communication.dmi'
	icon_state = "communication"
	anchored = TRUE
	density = TRUE
	armor = list(MELEE = 100, BULLET =100, LASER = 100, ENERGY = 100, BOMB = 20, BIO = 100, RAD = 100, FIRE = 100, ACID = 100)
	light_range = FALSE
	light_color = FALSE
	max_integrity = 5000
	layer = SPACEVINE_LAYER

/obj/structure/urbanismfabricator
	name = "heavy machinery"
	desc = "Огромная машина, вероятно, используемая в строительных работах."
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanismmachinery.dmi'
	icon_state = "hugem1"
	anchored = TRUE
	density = TRUE
	armor = list(MELEE = 100, BULLET =100, LASER = 100, ENERGY = 100, BOMB = 20, BIO = 100, RAD = 100, FIRE = 100, ACID = 100)
	light_range = FALSE
	light_color = FALSE
	max_integrity = 5000
	layer = SPACEVINE_LAYER

/obj/structure/microwaveexplosive
	name = "suspicious microwave"
	desc = "С этой микроволновкой что-то... не так. Лучше не трогать."
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "mw"
	density = TRUE
	anchored = TRUE
	var/exploded = FALSE

/obj/structure/microwaveexplosive/attack_hand(mob/user)
	if(exploded)
		return
	exploded = TRUE
	. = ..()

	playsound(src, 'modular_bluemoon/sound/creatures/mesa/madsci/microwaveboom.ogg', 100, FALSE)

	for(var/obj/structure/mad_scientist/scientist in range(5, src))
		playsound(scientist, 'modular_bluemoon/sound/creatures/mesa/madsci/microwavefuck.ogg', 150, FALSE)

	explosion(src, 0, 0, 1, 1, flame_range = 1)

	new /obj/effect/hotspot(get_turf(src))

	icon_state = "mwbloodyo"
	new /obj/structure/urbanismeffect(get_turf(src))

// =============================================================================
// REINFORCED BARRICADES
// Barricades that can only be destroyed by bombardment
// =============================================================================

/obj/structure/barricade/wooden/reinforced
	name = "reinforced wooden barricade"
	desc = "Сильно укреплённая деревянная баррикада. Похоже, обычными средствами её не повредить."
	icon = 'modular_bluemoon/icons/obj/barricade.dmi'
	icon_state = "wooden"
	max_integrity = 500
	armor = list(MELEE = 100, BULLET = 100, LASER = 100, ENERGY = 100, BOMB = 0, BIO = 100, RAD = 100, FIRE = 100, ACID = 100)
	resistance_flags = FIRE_PROOF | ACID_PROOF | UNACIDABLE

/obj/structure/barricade/wooden/reinforced/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/sheet/mineral/wood))
		to_chat(user, span_warning("This barricade cannot be repaired."))
		return
	..()

/obj/structure/barricade/wooden/reinforced/crowbar_act(mob/living/user, obj/item/I)
	to_chat(user, span_warning("This barricade is too reinforced to be disassembled with a crowbar."))
	return TRUE

/obj/structure/barricade/wooden/reinforced/take_damage(damage_amount, damage_type, damage_flag, sound_effect, attack_dir, armor_penetration)
	if(damage_flag == BOMB || damage_amount >= 100)
		..()
	else
		return 0

/obj/structure/barricade/wooden/reinforced/ex_act(severity, target, origin)
	// Direct bombardment blasts destroy it outright; the default 100-250
	// chip damage would leave 500 integrity standing after a pod hit.
	if(severity > EXPLODE_NONE && severity <= EXPLODE_HEAVY)
		obj_integrity = 0
		obj_destruction(BOMB)
		return
	..()

/obj/structure/barricade/wooden/crude/reinforced
	name = "reinforced crude wooden barricade"
	desc = "Сильно укреплённая грубая деревянная баррикада. Похоже, обычными средствами её не повредить."
	max_integrity = 400
	armor = list(MELEE = 100, BULLET = 100, LASER = 100, ENERGY = 100, BOMB = 0, BIO = 100, RAD = 100, FIRE = 100, ACID = 100)
	resistance_flags = FIRE_PROOF | ACID_PROOF | UNACIDABLE

/obj/structure/barricade/wooden/crude/reinforced/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/sheet/mineral/wood))
		to_chat(user, span_warning("This barricade cannot be repaired."))
		return
	..()

/obj/structure/barricade/wooden/crude/reinforced/crowbar_act(mob/living/user, obj/item/I)
	to_chat(user, span_warning("This barricade is too reinforced to be disassembled with a crowbar."))
	return TRUE

/obj/structure/barricade/wooden/crude/reinforced/take_damage(damage_amount, damage_type, damage_flag, sound_effect, attack_dir, armor_penetration)
	if(damage_flag == BOMB || damage_amount >= 100)
		..()
	else
		return 0

/obj/structure/barricade/wooden/crude/reinforced/ex_act(severity, target, origin)
	if(severity > EXPLODE_NONE && severity <= EXPLODE_HEAVY)
		obj_integrity = 0
		obj_destruction(BOMB)
		return
	..()

/obj/structure/mad_scientist
	name = "mad scientist"
	desc = "Сумасшедший учёный, который, кажется, работает над чем-то опасным."
	icon = 'modular_bluemoon/icons/mob/mesa_mobs.dmi'
	icon_state = "madscientist"
	density = TRUE
	anchored = TRUE

/obj/structure/mad_scientist/ex_act(severity, target, origin)
	// Any real blast finishes him outright instead of chipping integrity.
	if(severity > EXPLODE_NONE && severity <= EXPLODE_HEAVY)
		obj_integrity = 0
		obj_destruction(BOMB)
		return
	..()

/obj/structure/mad_scientist/attack_hand(mob/user)
	. = ..()

	playsound(src, 'modular_bluemoon/sound/creatures/mesa/madsci/scimad.ogg', 100, FALSE)

/obj/structure/fence/nocut
	name = "reinforced fence"
	desc = "Забор из сетки-рабицы, укреплённый так, чтобы его нельзя было разрезать."
	cuttable = FALSE
	pass_flags_self = PASSFENCE // Allow mobs with PASSFENCE to pass through

/obj/structure/fence/nocut/CanAStarPass(ID, dir, atom/movable/pathing_movable)
	// Allow zombies to path through this fence
	if(istype(pathing_movable, /mob/living/simple_animal/hostile/infected))
		return TRUE
	return ..()

/obj/structure/fence/nocut/CanPass(atom/movable/mover, turf/target)
	// PASSJUMP and PASSFENCE share bit (1<<10), so the jump component's
	// temporary pass_flags would let players hop over this fence. Block actual
	// jumpers here; infected keep their permanent PASSFENCE traversal.
	if(isliving(mover) && HAS_TRAIT(mover, TRAIT_JUMPING) && !istype(mover, /mob/living/simple_animal/hostile/infected))
		return FALSE
	return ..()


/obj/structure/reagent_dispensers/urbanismbarrel/radium
	name = "Radium barrel"
	desc = "Бочка, наполненная радием. Очень опасно."
	icon_state = "radiumbarrel"
	reagent_id = /datum/reagent/radium
	tank_volume = 300
	var/rad_strength = 1000

/obj/structure/reagent_dispensers/urbanismbarrel/radium/Initialize(mapload)
	. = ..()
	var/datum/component/radioactive/Comp
	AddComponent(/datum/component/radioactive, 0, src, 0, TRUE)
	Comp = GetComponent(/datum/component/radioactive)
	Comp.set_strength(rad_strength)


// All urbanism generators self-register here so systems like the zombie
// director can check horde state without scanning the whole world.
GLOBAL_VAR_INIT(urbanism_generators, list())

/obj/structure/urbanism_generator
	name = "generator"
	desc = "Странный генератор. Активируйте его пустой рукой."
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism.dmi'
	icon_state = "generatorold-off"
	anchored = TRUE
	density = TRUE
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF
	max_integrity = 9999999

	var/activation_time = 60 SECONDS
	var/active_duration = 60 SECONDS
	var/damage_threshold = 300

	var/activating = FALSE
	var/active = FALSE
	/// Токен текущей активации: do_after() игрока A может завершиться после
	/// того, как interrupt/reset уже позволил игроку B начать свою активацию.
	/// Без токена запоздавшее завершение A запускало begin_active_phase()
	/// раньше времени или сбрасывало activating у B.
	var/activation_token = 0
	var/waiting_for_fuel = FALSE
	var/activation_start_time = 0
	var/next_mob_spawn_time = 0
	var/damage_taken = 0
	var/next_dead_sound_time = 0
	var/was_activated = FALSE

	var/spawn_mobs = FALSE
	var/list/mob_types = list()
	var/mob_spawn_interval = 10 SECONDS
	var/max_mobs_per_wave = 5
	var/spawn_radius = 5

	// Очередь отложенного спавна волны: до max_mobs_per_wave*2 мобов
	// создавались в одном тике process() - заметный фриз. Спавним
	// батчами по WAVE_SPAWN_BATCH за вызов spawn_wave_batch().
	var/list/wave_spawn_pending = list()
	var/wave_spawn_index = 0
	var/wave_spawned_count = 0
	var/wave_spawn_requested = 0
	#define WAVE_SPAWN_BATCH 4
	#define WAVE_SPAWN_STEP_DS 5

	var/reward_type = null
	var/blastdoor_id = null
	var/required_item_type = null
	var/required_item_count = 0
	var/items_inserted = 0

/turf/open/floor/plating/smooth/grass/urbanism
	name = "urbanism grass"
	desc = "Клочок травы, найденный в городских районах."
	icon_state = "grass"
	base_icon_state = "grass"
	footstep = FOOTSTEP_GRASS
	barefootstep = FOOTSTEP_GRASS
	clawfootstep = FOOTSTEP_GRASS
	heavyfootstep = FOOTSTEP_GENERIC_HEAVY
	layer = 2.1
	smooth_icon = 'modular_bluemoon/icons/turf/grass.dmi'
	canSmoothWith = list(/turf/open/floor/plating/smooth/grass/urbanism, /turf/open/floor/plating/smooth/grass, /turf/closed/indestructible)
	smooth_offset = 8

/obj/structure/urbanism_generator/Initialize(mapload)
	. = ..()
	next_dead_sound_time = world.time + rand(5 SECONDS, 25 SECONDS)
	GLOB.urbanism_generators += src
	START_PROCESSING(SSobj, src)

/obj/structure/urbanism_generator/Destroy()
	STOP_PROCESSING(SSobj, src)
	GLOB.urbanism_generators -= src
	return ..()

/obj/structure/urbanism_generator/process()
	if(activating && damage_taken >= damage_threshold)
		interrupt_activation()
		return

	var/should_spawn_mobs = !istype(src, /obj/structure/urbanism_generator/fuel) && activating
	if(active && istype(src, /obj/structure/urbanism_generator/continuous))
		should_spawn_mobs = TRUE

	if(spawn_mobs && mob_types && mob_types.len && should_spawn_mobs)
		if(world.time >= next_mob_spawn_time)
			spawn_mob_wave()

	if(!active)
		if(!activating && !was_activated && world.time >= next_dead_sound_time)
			next_dead_sound_time = world.time + rand(10 SECONDS, 25 SECONDS)
			playsound(src, 'modular_bluemoon/sound/ambience/mesa/generator_dead.ogg', 70, FALSE, 7, 3)
		return

	if(world.time >= activation_start_time + active_duration)
		finish_activation()
		return

/obj/structure/urbanism_generator/attack_hand(mob/user)
	if(!user)
		return

	if(active)
		to_chat(user, span_warning("Генератор уже активирован!"))
		return

	if(activating)
		to_chat(user, span_warning("Генератор уже запускается!"))
		return

	if(was_activated)
		to_chat(user, span_warning("Генератор полностью разряжен и больше не работает."))
		return

	if(user.get_active_held_item())
		to_chat(user, span_warning("Вам нужны пустые руки для активации генератора."))
		return

	start_activation(user)

/obj/structure/urbanism_generator/proc/start_activation(mob/user)
	if(!src || !user)
		return

	activation_token++
	var/my_token = activation_token
	activating = TRUE
	damage_taken = 0
	next_mob_spawn_time = world.time + mob_spawn_interval
	to_chat(user, span_notice("Вы начинаете активировать генератор..."))

	playsound(src, 'modular_bluemoon/sound/creatures/mesa/generator/generator_start.ogg', 50, TRUE)

	if(do_after(user, activation_time, target = src, timed_action_flags = IGNORE_USER_LOC_CHANGE | IGNORE_HELD_ITEM | IGNORE_INCAPACITATED))
		// Запоздавший do_after чужой/прерванной активации не должен ни
		// запускать фазу, ни сбрасывать activating у нового запуска.
		if(my_token != activation_token)
			return
		if(!activating || QDELETED(src) || QDELETED(user))
			activating = FALSE
			return

		begin_active_phase()
	else
		if(my_token == activation_token)
			activating = FALSE
			to_chat(user, span_warning("Активация прервана!"))

/obj/structure/urbanism_generator/proc/begin_active_phase()
	if(!src)
		return

	activating = FALSE
	active = TRUE
	was_activated = TRUE
	icon_state = "generatorold"
	activation_start_time = world.time
	damage_taken = 0
	next_mob_spawn_time = world.time + mob_spawn_interval

	visible_message(span_boldnotice("Генератор активирован!"))

	if(blastdoor_id)
		open_blastdoor()

	playsound(src, 'modular_bluemoon/sound/creatures/mesa/generator/generator_sputter.ogg', 50, TRUE)

/obj/structure/urbanism_generator/proc/finish_activation()
	if(!src)
		return

	active = FALSE
	icon_state = "generatorold-off"
	visible_message(span_boldnotice("Генератор завершил работу!"))

	if(reward_type)
		spawn_reward()

/obj/structure/urbanism_generator/proc/spawn_reward()
	if(!src || !reward_type)
		return

	var/turf/T = get_turf(src)
	if(!T)
		return

	new reward_type(T)
	visible_message(span_notice("Из генератора выпал предмет!"))

/obj/structure/urbanism_generator/proc/open_blastdoor()
	if(!src || !blastdoor_id)
		return

	var/doors_found = 0
	var/doors_opened = 0

	for(var/obj/machinery/door/poddoor/D in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/door/poddoor))
		if(D && D.id == blastdoor_id)
			doors_found++
			if(D.open())
				doors_opened++

	for(var/obj/machinery/door/window/brigdoor/W in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/door/window/brigdoor))
		if(W && W.id == blastdoor_id)
			doors_found++
			if(W.open())
				doors_opened++

	for(var/obj/machinery/door/airlock/A in GLOB.airlocks)
		if(A && A.id_tag == blastdoor_id)
			doors_found++
			if(A.open())
				doors_opened++

	log_world("open_blastdoor: blastdoor_id=[blastdoor_id], doors_found=[doors_found], doors_opened=[doors_opened]")

	if(doors_opened > 0)
		visible_message(span_notice("Открыто [doors_opened] дверей с ID [blastdoor_id]!"))
	else if(doors_found)
		visible_message(span_warning("Двери с ID [blastdoor_id] найдены, но не открылись (болты/нет питания)!"))
	else
		visible_message(span_warning("Не удалось найти двери с ID [blastdoor_id]!"))

/obj/structure/urbanism_generator/proc/get_spawn_count_for_difficulty()
	if(!src)
		return 1

	var/max_count = max(1, max_mobs_per_wave)
	var/difficulty = 0
	var/datum/ai_director/zombie_mission/director = GLOB.zombie_director
	if(director)
		difficulty = director.difficulty_level

	var/minimum_count
	var/maximum_count
	switch(difficulty)
		if(0)
			minimum_count = 1
			maximum_count = 2
		if(1)
			minimum_count = 1
			maximum_count = 3
		if(2)
			minimum_count = 2
			maximum_count = 4
		if(3)
			minimum_count = 2
			maximum_count = 5
		if(4)
			minimum_count = 3
			maximum_count = 6
		if(5)
			minimum_count = 3
			maximum_count = 7
		else
			minimum_count = 4
			maximum_count = max_count

	minimum_count = min(minimum_count, max_count)
	maximum_count = min(maximum_count, max_count)
	return rand(minimum_count, max(minimum_count, maximum_count))

/obj/structure/urbanism_generator/proc/spawn_mob_wave()
	if(!src)
		return

	var/turf/T = get_turf(src)
	if(!T)
		return

	if(!mob_types || !mob_types.len)
		return

	var/mobs_to_spawn = max(1, get_spawn_count_for_difficulty())
	var/list/spawn_turfs = list()
	for(var/turf/candidate in range(spawn_radius, T))
		var/dist = get_dist(candidate, T)
		if(dist < 2 || dist > spawn_radius)
			continue
		if(candidate.density || candidate.is_blocked_turf())
			continue
		spawn_turfs += candidate

	if(!spawn_turfs.len)
		log_world("[src] Generator could not find a valid spawn turf")
		next_mob_spawn_time = world.time + mob_spawn_interval
		return

	// Пары (турф, тип) считаем сразу, а сам спавн размазываем по тикам -
	// раньше вся волна создавалась синхронно в одном process().
	wave_spawn_pending = list()
	for(var/i = 1; i <= mobs_to_spawn && spawn_turfs.len; i++)
		var/turf/spawn_turf = pick(spawn_turfs)
		spawn_turfs -= spawn_turf
		var/mob_type = pick(mob_types)
		if(!mob_type)
			continue
		// += разворачивает список-аргумент: без лишней обёртки в очередь
		// попадают турф и тип отдельными элементами, а не парой.
		wave_spawn_pending += list(list(spawn_turf, mob_type))

	wave_spawn_index = 0
	wave_spawned_count = 0
	wave_spawn_requested = wave_spawn_pending.len
	next_mob_spawn_time = world.time + mob_spawn_interval

	if(!wave_spawn_pending.len)
		log_world("[src] Generator wave incomplete: requested=[mobs_to_spawn], spawned=0")
		return
	spawn_wave_batch()

/obj/structure/urbanism_generator/proc/spawn_wave_batch()
	if(QDELETED(src))
		return
	// Прерванный/выключенный генератор не должен доигрывать очередь.
	if(!active && !activating)
		wave_spawn_pending = null
		return
	// Запоздавший таймер от уже завершённой/прерванной волны.
	if(!wave_spawn_pending)
		return
	var/batch_end = min(wave_spawn_index + WAVE_SPAWN_BATCH, wave_spawn_pending.len)
	// Списки в DM 1-индексированы: wave_spawn_index хранит число уже
	// обработанных элементов, поэтому элемент очереди - [i + 1].
	for(var/i = wave_spawn_index; i < batch_end; i++)
		var/entry = wave_spawn_pending[i + 1]
		if(spawn_wave_mob(entry[1], entry[2]))
			wave_spawned_count++
	wave_spawn_index = batch_end
	if(wave_spawn_index < wave_spawn_pending.len)
		addtimer(CALLBACK(src, PROC_REF(spawn_wave_batch)), WAVE_SPAWN_STEP_DS)
		return
	if(wave_spawned_count < wave_spawn_requested)
		log_world("[src] Generator wave incomplete: requested=[wave_spawn_requested], spawned=[wave_spawned_count]")
	wave_spawn_pending = null

/obj/structure/urbanism_generator/proc/spawn_wave_mob(turf/spawn_turf, mob_type) as anything
	if(QDELETED(spawn_turf))
		return FALSE
	// Турф мог занять игрок/моб, пока элемент ждал своей партии в очереди.
	if(spawn_turf.density || spawn_turf.is_blocked_turf())
		return FALSE
	var/mob/living/M = new mob_type(spawn_turf)
	if(!M)
		return FALSE

	if(istype(M, /mob/living/simple_animal/hostile/infected) && GLOB.zombie_director)
		var/datum/ai_director/zombie_mission/D = GLOB.zombie_director
		if(D)
			if(D.zombie_hp_multiplier > 1.0)
				M.maxHealth = round(M.maxHealth * D.zombie_hp_multiplier)
				M.health = M.maxHealth
			D.active_zombies += M

	new /obj/effect/temp_visual/dir_setting/ninja/phase(spawn_turf)
	playsound(spawn_turf, 'sound/magic/Teleport_app.ogg', 50, TRUE)
	return TRUE

/obj/structure/urbanism_generator/proc/spawn_zombie_horde()
	if(!src)
		return

	var/turf/T = get_turf(src)
	if(!T)
		return

	var/list/horde_mob_types = mob_types
	if(!horde_mob_types || !horde_mob_types.len)
		horde_mob_types = list(
			/mob/living/simple_animal/hostile/infected/modular,
			/mob/living/simple_animal/hostile/infected/bruiser
		)

	var/horde_size = get_spawn_count_for_difficulty() * 2
	if(horde_size < 3)
		horde_size = 3

	var/list/spawn_offsets = list()
	for(var/x = -7 to 7)
		for(var/y = -7 to 7)
			if(abs(x) <= 1 && abs(y) <= 1)
				continue
			var/dist = sqrt(x*x + y*y)
			if(dist >= 4 && dist <= 8)
				spawn_offsets += list(list(x, y))

	// Как и в spawn_mob_wave: пары (турф, тип) считаем сразу, спавн - батчами.
	wave_spawn_pending = list()
	for(var/i = 1; i <= horde_size && i <= spawn_offsets.len; i++)
		var/list/offset = spawn_offsets[i]
		if(!offset || offset.len < 2)
			continue

		var/turf/spawn_turf = locate(T.x + offset[1], T.y + offset[2], T.z)
		if(!spawn_turf)
			continue

		if(spawn_turf.density || spawn_turf.is_blocked_turf())
			continue

		var/mob_type = pick(horde_mob_types)
		if(!mob_type)
			continue

		wave_spawn_pending += list(list(spawn_turf, mob_type))

	wave_spawn_index = 0
	wave_spawned_count = 0
	wave_spawn_requested = wave_spawn_pending.len

	if(wave_spawn_pending.len)
		visible_message(span_danger("Орда зомби появляется вокруг генератора!"))
		spawn_wave_batch()

/obj/structure/urbanism_generator/bullet_act(obj/item/projectile/P, def_zone, piercing_hit = FALSE)
	if(P && istype(P.firer, /obj/machinery/porta_turret/hecu/infected))
		return BULLET_ACT_FORCE_PIERCE
	return ..()

/obj/structure/urbanism_generator/take_damage(damage_amount, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, attack_dir)
	if(!src)
		return

	if(!active && !activating)
		return ..()

	damage_taken += damage_amount

	if(damage_taken >= damage_threshold)
		interrupt_activation()

	return ..()

/obj/structure/urbanism_generator/proc/interrupt_activation()
	if(!src)
		return

	// Инвалидируем do_after() текущей активации: его завершение не должно
	// ни запустить begin_active_phase(), ни сбросить activating у следующего
	// запуска (см. activation_token в start_activation).
	activation_token++
	active = FALSE
	activating = FALSE
	icon_state = "generatorold-off"
	damage_taken = 0

	visible_message(span_danger("Генератор был повреждён и остановлен!"))
	playsound(src, 'modular_bluemoon/sound/creatures/mesa/generator/generator_sputter.ogg', 50, TRUE)


/obj/structure/urbanism_generator/reward
	name = "supply generator"
	desc = "Генератор, который распределяет припасы при активации."
	reward_type = /obj/item/storage/firstaid/regular
	spawn_mobs = TRUE
	mob_types = list(
		/mob/living/simple_animal/hostile/infected/modular,
		/mob/living/simple_animal/hostile/infected/bruiser
	)

/obj/structure/urbanism_generator/reward/weapon
	name = "weapon generator"
	reward_type = /obj/item/gun/ballistic/automatic/pistol/hl9mm

/obj/structure/urbanism_generator/reward/medical
	name = "medical generator"
	reward_type = /obj/item/storage/firstaid/regular


/obj/structure/urbanism_generator/button
	name = "door generator"
	desc = "Генератор, открывающий гермозатвор при активации."
	blastdoor_id = "urbanism_door_1"
	reward_type = null
	spawn_mobs = TRUE
	mob_types = list(
		/mob/living/simple_animal/hostile/infected/modular,
		/mob/living/simple_animal/hostile/infected/bruiser
	)
	mob_spawn_interval = 10 SECONDS
	max_mobs_per_wave = 6
	damage_threshold = 600

/obj/structure/urbanism_generator/button/alt
	name = "secondary door generator"
	blastdoor_id = "urbanism_door_2"
	spawn_mobs = TRUE
	mob_types = list(
		/mob/living/simple_animal/hostile/infected/modular,
		/mob/living/simple_animal/hostile/infected/bruiser
	)
	mob_spawn_interval = 10 SECONDS
	max_mobs_per_wave = 6

/obj/structure/urbanism_generator/button/safe
	name = "safe door generator"
	desc = "Генератор, который при активации открывает гермозатвор, не создавая мобов."
	blastdoor_id = "urbanism_door_1"
	reward_type = null
	spawn_mobs = FALSE
	mob_types = list()
	active_duration = 30 SECONDS

/obj/structure/urbanism_generator/continuous
	name = "hive generator"
	desc = "Генератор, который постоянно порождает зараженных, пока активен."
	reward_type = null
	spawn_mobs = TRUE
	mob_types = list(
		/mob/living/simple_animal/hostile/infected/modular,
		/mob/living/simple_animal/hostile/infected/bruiser
	)
	mob_spawn_interval = 10 SECONDS
	max_mobs_per_wave = 2
	active_duration = 120 SECONDS

/obj/structure/urbanism_generator/fuel
	name = "fuel generator"
	desc = "Генератор, которому нужны определенные предметы, прежде чем он сможет активироваться."
	required_item_type = /obj/item/stock_parts/cell/mesa_battery
	required_item_count = 8
	waiting_for_fuel = TRUE
	spawn_mobs = FALSE
	var/fuel_started = FALSE

/obj/structure/urbanism_generator/fuel/proc/start_fuel_generator()
	if(QDELETED(src) || fuel_started)
		return FALSE

	fuel_started = TRUE
	visible_message(span_boldnotice("Генератор активирован, но проход заблокирован!"))
	playsound(src, 'modular_bluemoon/sound/creatures/mesa/generator/generator_start.ogg', 50, TRUE)
	playsound(src, 'modular_bluemoon/sound/creatures/mesa/generator/generator_sputter.ogg', 50, TRUE)
	return TRUE

/obj/structure/urbanism_generator/fuel/attack_hand(mob/user)
	if(!user)
		return

	if(!fuel_started)
		if(user.get_active_held_item())
			to_chat(user, span_warning("Вам нужны пустые руки для активации генератора."))
			return

		start_fuel_generator()
		return

	if(waiting_for_fuel)
		balloon_alert(user, "осталось [required_item_count - items_inserted] батарей")
		return
	to_chat(user, span_warning("Генератор уже активирован!"))

/obj/structure/urbanism_generator/fuel/attackby(obj/item/I, mob/user, params)
	if(!waiting_for_fuel || !istype(I, required_item_type))
		return ..()

	if(!fuel_started)
		balloon_alert(user, "сначала активируйте генератор")
		return TRUE

	if(items_inserted >= required_item_count)
		return TRUE

	if(istype(I, /obj/item/stack))
		var/obj/item/stack/stack_item = I
		if(!stack_item.use(1))
			return TRUE
	else
		qdel(I)

	items_inserted++
	balloon_alert(user, "осталось [required_item_count - items_inserted] батарей")

	if(items_inserted >= required_item_count)
		waiting_for_fuel = FALSE
		visible_message(span_boldnotice("Генератор полностью заряжен! Проход открывается!"))
		open_blastdoor()
	return TRUE

/obj/effect/landmark/urbanism_battery_spawn
	name = "urbanism battery spawn"
	icon_state = "x"
	alpha = 0
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/battery_spawned = FALSE

/obj/effect/landmark/urbanism_battery_spawn/proc/spawn_battery()
	if(battery_spawned)
		return FALSE

	var/turf/spawn_turf = get_turf(src)
	if(!spawn_turf)
		log_world("[src] Cannot spawn battery: landmark has no turf")
		return FALSE

	var/obj/item/stock_parts/cell/mesa_battery/battery = new(spawn_turf)
	if(!battery)
		log_world("[src] Failed to spawn battery")
		return FALSE

	battery_spawned = TRUE
	return TRUE

/turf/closed/wall/r_wall/blackmesa
	name = "indestructible reinforced wall"
	desc = "Чрезвычайно усиленная стена, которую невозможно демонтировать никакими способами."
	icon = 'icons/turf/walls/reinforced_wall.dmi'
	icon_state = "r_wall"
	smooth = SMOOTH_TRUE
	canSmoothWith = list(
		/turf/closed/wall,
		/turf/closed/wall/r_wall,
		/turf/closed/wall/r_wall/blackmesa,
		/turf/closed/wall/r_wall/rust,
		/turf/closed/wall/rust
	)
	var/resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF

/turf/closed/wall/r_wall/blackmesa/rcd_vals(mob/user, obj/item/construction/rcd/the_rcd)
	return FALSE

/turf/closed/wall/r_wall/blackmesa/rcd_act(mob/user, obj/item/construction/rcd/the_rcd, passed_mode)
	return FALSE

/turf/closed/wall/r_wall/blackmesa/try_decon(obj/item/W, mob/user, turf/T)
	return FALSE

/turf/closed/wall/r_wall/blackmesa/try_destroy(obj/item/I, mob/user, turf/T)
	return FALSE

/turf/closed/wall/r_wall/blackmesa/dismantle_wall(devastated = 0, explode = 0, silent = FALSE)
	return

/turf/closed/wall/r_wall/blackmesa/ScrapeAway(amount = 1, flags)
	return src

/turf/closed/wall/r_wall/blackmesa/Melt()
	to_be_destroyed = FALSE
	return src

// Keep turf-level effects on the contents without inheriting wall conversion/destruction.
/turf/closed/wall/r_wall/blackmesa/singularity_act()
	if(turf_flags & TURF_INTACT)
		for(var/obj/O in contents)
			if(O.level != 1 || O.invisibility != INVISIBILITY_MAXIMUM)
				continue
			O.singularity_act()
	return 2

/turf/closed/wall/r_wall/blackmesa/narsie_act(force, ignore_mobs, probability = 20)
	. = prob(probability) || force
	for(var/atom/A in src)
		if(ignore_mobs && ismob(A))
			continue
		if(ismob(A) || .)
			A.narsie_act()

/turf/closed/wall/r_wall/blackmesa/ratvar_act(force, ignore_mobs)
	. = prob(40) || force
	for(var/atom/A in src)
		if(ignore_mobs && ismob(A))
			continue
		if(ismob(A) || .)
			A.ratvar_act()

/turf/closed/wall/r_wall/blackmesa/rust_heretic_act()
	return

/turf/closed/wall/r_wall/blackmesa/attack_animal(mob/living/simple_animal/M)
	return


/datum/looping_sound/urbanism_flicker
	mid_sounds = list('modular_bluemoon/sound/ambience/mesa/lights_flicker.ogg' = 1)
	mid_length = 2 SECONDS
	volume = 25
	extra_range = -10
	falloff_exponent = 3
	falloff_distance = 1
	skip_starting_sounds = TRUE

/obj/machinery/light/urbanism_tube
	name = "tube lamp"
	desc = "Светильник с трубчатой лампой, дающей ровный свет."
	bulb_colour = "#5E747F"

/obj/machinery/light/urbanism_flicker
	name = "flickering light fixture"
	desc = "Неисправный светильник, который хаотично мигает."
	flickering = TRUE
	var/datum/looping_sound/urbanism_flicker/sound_loop
	var/flickering_active = FALSE

/obj/machinery/light/urbanism_flicker/Initialize(mapload)
	. = ..()
	sound_loop = new(src, TRUE)
	START_PROCESSING(SSmachines, src)

/obj/machinery/light/urbanism_flicker/Destroy()
	STOP_PROCESSING(SSmachines, src)
	QDEL_NULL(sound_loop)
	return ..()

/obj/machinery/light/urbanism_flicker/process()
	if(!src)
		return PROCESS_KILL
	if(status != LIGHT_OK)
		if(flickering_active)
			flickering_active = FALSE
		return
	if(!on)
		if(flickering_active)
			flickering_active = FALSE
		return
	if(!flickering_active)
		flickering_active = TRUE
		START_Flickering()

/obj/machinery/light/urbanism_flicker/proc/START_Flickering()
	set waitfor = 0
	if(!src)
		return
	while(src && status == LIGHT_OK && on)
		on = !on
		update(FALSE, TRUE)
		sleep(rand(3, 8))
		on = (status == LIGHT_OK)
		update(FALSE, TRUE)
		sleep(rand(3, 8))
	flickering_active = FALSE

/obj/machinery/light/urbanism_flicker/break_light_tube(skip_sound_and_sparks = 0)
	if(!src)
		return
	QDEL_NULL(sound_loop)
	return ..()

/obj/machinery/light/urbanism_flicker/burn_out()
	if(!src)
		return
	QDEL_NULL(sound_loop)
	return ..()

/obj/machinery/light/urbanism_flicker/attackby(obj/item/W, mob/user, params)
	. = ..()
	if(status != LIGHT_OK)
		QDEL_NULL(sound_loop)

/obj/machinery/light/urbanism_flicker/tube
	name = "flickering tube light"
	base_state = "tube"
	fitting = "tube"
	brightness = 9
	icon_state = "tube"
	light_type = /obj/item/light/tube
	cone_angle = LIGHTING_WALL_TUBE_CONE_ANGLE

/obj/machinery/light/urbanism_flicker/small
	name = "flickering bulb light"
	base_state = "bulb"
	fitting = "bulb"
	brightness = 5
	icon_state = "bulb"
	light_type = /obj/item/light/bulb
	cone_angle = LIGHTING_WALL_BULB_CONE_ANGLE


/obj/machinery/light/urbanism_flicker/silent
	name = "silent flickering light fixture"
	desc = "Неисправный светильник, который хаотично мигает без звука."

/obj/machinery/light/urbanism_flicker/silent/Initialize(mapload)
	. = ..()
	QDEL_NULL(sound_loop)

/obj/machinery/light/urbanism_flicker/silent/tube
	name = "silent flickering tube light"
	base_state = "tube"
	fitting = "tube"
	brightness = 9
	icon_state = "tube"
	light_type = /obj/item/light/tube
	cone_angle = LIGHTING_WALL_TUBE_CONE_ANGLE

/obj/machinery/light/urbanism_flicker/silent/small
	name = "silent flickering bulb light"
	base_state = "bulb"
	fitting = "bulb"
	brightness = 5
	icon_state = "bulb"
	light_type = /obj/item/light/bulb
	cone_angle = LIGHTING_WALL_BULB_CONE_ANGLE

/turf/closed/wall/r_wall/blackmesa/attack_hulk(mob/living/carbon/human/H)
	return FALSE


/obj/structure/urbanismmachines/sign
	name = "road sign"
	desc = "Обычный дорожный знак... Впрочем, у тебя всё равно нет машины!"
	icon = 'modular_bluemoon/icons/obj/urbanism/roadsign.dmi'
	icon_state = "roadsign1"


/obj/structure/urbanismmachines/xenplant
	name = "strange plant"
	layer = 5.4
	desc = "Загадочное растение, растущее в городском пейзаже."
	icon = 'modular_bluemoon/icons/obj/urbanism/xensheet.dmi'
	icon_state = "xentree"

// =============================================================================
// TRUCK LANDMARKS
// Invisible landmarks for truck start and end positions
// =============================================================================

/obj/effect/landmark/truck_start
	name = "truck start position"
	icon_state = "x"
	alpha = 0
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/effect/landmark/truck_end
	name = "truck end position"
	icon_state = "x"
	alpha = 0
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

// =============================================================================
// TRUCK GENERATOR
// Generator that activates truck movement
// =============================================================================

/obj/structure/urbanism_generator/truck
	name = "truck generator"
	desc = "Генератор, питающий систему заправки грузовика."
	var/obj/structure/urbanismcars/truck/linked_truck = null
	var/obj/effect/landmark/truck_start/start_landmark = null
	var/obj/effect/landmark/truck_end/end_landmark = null
	var/director_horde_interval = 30 SECONDS
	var/next_director_horde_time = 0
	spawn_mobs = TRUE
	mob_types = list(
		/mob/living/simple_animal/hostile/infected/modular,
		/mob/living/simple_animal/hostile/infected/bruiser
	)
	mob_spawn_interval = 10 SECONDS
	max_mobs_per_wave = 4

/obj/structure/urbanism_generator/truck/Initialize(mapload)
	. = ..()
	find_landmarks()
	spawn_truck()

/obj/structure/urbanism_generator/truck/process()
	..()
	if(!active || world.time < next_director_horde_time)
		return

	if(GLOB.zombie_director)
		var/datum/ai_director/zombie_mission/director = GLOB.zombie_director
		director.trigger_horde(TRUE)
	next_director_horde_time = world.time + director_horde_interval

/obj/structure/urbanism_generator/truck/proc/find_landmarks()
	if(!src)
		return

	var/turf/T = get_turf(src)
	if(!T)
		return

	for(var/obj/effect/landmark/truck_start/L in GLOB.landmarks_list)
		if(L && L.z == T.z)
			start_landmark = L
			break

	for(var/obj/effect/landmark/truck_end/L in GLOB.landmarks_list)
		if(L && L.z == T.z)
			end_landmark = L
			break

	if(!start_landmark)
		log_world("truck_generator: start_landmark not found")
	if(!end_landmark)
		log_world("truck_generator: end_landmark not found")

/obj/structure/urbanism_generator/truck/proc/spawn_truck()
	if(!src || !start_landmark)
		return

	var/turf/start_turf = get_turf(start_landmark)
	if(!start_turf)
		return

	linked_truck = locate(/obj/structure/urbanismcars/truck) in start_turf
	if(!linked_truck)
		linked_truck = new /obj/structure/urbanismcars/truck(start_turf)
	if(!linked_truck)
		log_world("truck_generator: failed to spawn truck")
		return

	linked_truck.anchored = TRUE
	linked_truck.density = TRUE

/obj/structure/urbanism_generator/truck/begin_active_phase()
	if(!src)
		return

	. = ..()
	next_director_horde_time = world.time + director_horde_interval
	if(GLOB.zombie_director)
		var/datum/ai_director/zombie_mission/director = GLOB.zombie_director
		addtimer(CALLBACK(director, TYPE_PROC_REF(/datum/ai_director/zombie_mission, trigger_horde), TRUE), 1)

	if(linked_truck && end_landmark)
		var/turf/end_turf = get_turf(end_landmark)
		if(end_turf)
			linked_truck.charge_to_destination(end_turf)

// =============================================================================
// MOVABLE TRUCK
// Truck with charge movement system based on bubblegum
// =============================================================================

/obj/structure/urbanismcars/truck
	name = "truck"
	desc = "Тяжелый военный грузовик."
	icon = 'modular_bluemoon/icons/obj/urbanism/vehicles140x140.dmi'
	icon_state = "car_wreck"
	anchored = TRUE
	density = TRUE
	var/charging = FALSE
	var/turf/target_turf = null
	var/previous_movement_type
	var/previous_move_force
	var/previous_move_resist

/obj/structure/urbanismcars/truck/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ATOM_ENTERING, PROC_REF(on_entering_atom))

/obj/structure/urbanismcars/truck/Destroy()
	UnregisterSignal(src, COMSIG_ATOM_ENTERING)
	SSmove_manager.stop_looping(src)
	return ..()

/obj/structure/urbanismcars/truck/proc/charge_to_destination(turf/destination)
	if(!src || !destination)
		return

	if(charging)
		return

	target_turf = destination
	var/turf/T = get_turf(src)
	if(!T || T == target_turf)
		return
	if(T.z != destination.z)
		log_world("truck charge rejected: start and destination are on different z-levels")
		target_turf = null
		return

	new /obj/effect/temp_visual/dragon_swoop(target_turf)
	charging = TRUE
	previous_movement_type = movement_type
	previous_move_force = move_force
	previous_move_resist = move_resist
	movement_type = PHASING | FLYING
	move_force = INFINITY
	move_resist = INFINITY
	setDir(get_dir(src, target_turf))
	var/obj/effect/temp_visual/decoy/D = new /obj/effect/temp_visual/decoy(loc, src)
	if(D)
		animate(D, alpha = 0, color = "#FF0000", transform = matrix() * 2, time = 5)

	SSmove_manager.move_towards(src, target_turf, 1, FALSE, INFINITY, SSmovement)

/obj/structure/urbanismcars/truck/proc/on_entering_atom(datum/source, atom/destination, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER
	if(charging && isturf(destination) && destination.density)
		Bump(destination)

/obj/structure/urbanismcars/truck/Moved(atom/old_loc, movement_dir, forced)
	. = ..()
	if(!charging || !loc)
		return

	playsound(loc, 'sound/effects/meteorimpact.ogg', 200, TRUE, 2, 1)
	new /obj/effect/temp_visual/decoy/fading(loc, src)
	for(var/atom/movable/AM in loc)
		if(AM != src && !QDELETED(AM) && (AM.density || isliving(AM)))
			Bump(AM)

	if(!QDELETED(src) && get_turf(src) == target_turf)
		stop_charge()

/obj/structure/urbanismcars/truck/proc/stop_charge()
	if(!charging)
		return
	charging = FALSE
	SSmove_manager.stop_looping(src)
	target_turf = null
	movement_type = previous_movement_type
	move_force = previous_move_force
	move_resist = previous_move_resist
	anchored = TRUE
	density = TRUE
	visible_message(span_notice("The truck comes to a halt."))

/obj/structure/urbanismcars/truck/Bump(atom/A)
	if(!A || QDELETED(src))
		return
	if(!charging)
		return ..()

	if(isliving(A))
		var/mob/living/L = A
		L.visible_message(
			span_danger("[src] slams into [L]!"),
			span_userdanger("[src] slams into you!")
		)
		L.apply_damage(55, BRUTE)
		playsound(get_turf(L), 'sound/effects/meteorimpact.ogg', 100, TRUE)
		shake_camera(L, 4, 3)
		var/turf/throw_target = get_edge_target_turf(L, get_dir(src, L))
		L.throw_at(throw_target, 3)
		return

	if(isturf(A))
		if(A.density)
			A.ex_act(EXPLODE_HEAVY)
		return

	if(isobj(A) && A.density)
		A.ex_act(EXPLODE_HEAVY)
		if(!QDELETED(A))
			qdel(A)
