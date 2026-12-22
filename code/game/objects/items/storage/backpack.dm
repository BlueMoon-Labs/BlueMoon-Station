/* Backpacks
 * Contains:
 *		Backpack
 *		Backpack Types
 *		Satchel Types
 */

/*
 * Backpack
 */

/obj/item/storage/backpack
	name = "backpack"
	desc = "Вы носите это на спине и кладете в него предметы."
	icon_state = "backpack"
	item_state = "backpack"
	lefthand_file = 'icons/mob/inhands/equipment/backpack_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/backpack_righthand.dmi'
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK	//ERROOOOO
	resistance_flags = NONE
	max_integrity = 300

/obj/item/storage/backpack/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.storage_flags = STORAGE_FLAGS_VOLUME_DEFAULT
	STR.max_volume = STORAGE_VOLUME_BACKPACK
	STR.max_w_class = MAX_WEIGHT_CLASS_BACKPACK

/*
 * Backpack Types
 */

/obj/item/storage/backpack/old/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_combined_w_class = 12

/obj/item/storage/backpack/santabag
	name = "Santa's Gift Bag"
	desc = "Космический Санта использует это, чтобы доставить игрушки всем милым детям в космосе на Рождество! Вау, он довольно большой!"
	icon_state = "giftbag0"
	item_state = "giftbag"
	w_class = WEIGHT_CLASS_BULKY
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/item/storage/backpack/santabag/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_w_class = WEIGHT_CLASS_NORMAL
	STR.max_combined_w_class = 60

/obj/item/storage/backpack/santabag/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] places [src] over [user.ru_ego()] head and pulls it tight! It looks like [user.ru_who()] [user.p_are()]n't in the Christmas spirit...</span>")
	return (OXYLOSS)

/obj/item/storage/backpack/cultpack
	name = "trophy rack"
	desc = "Это полезно как для того, чтобы носить с собой дополнительное снаряжение, так и для того, чтобы с гордостью заявить о своем безумии."
	icon_state = "cultpack"
	item_state = "backpack"

/obj/item/storage/backpack/clown
	name = "Giggles von Honkerton"
	desc = "Это рюкзак от Honk! Ко."
	icon_state = "clownpack"
	item_state = "clownpack"

/obj/item/storage/backpack/explorer
	name = "explorer bag"
	desc = "Прочный рюкзак для хранения добычи."
	icon_state = "explorerpack"
	item_state = "explorerpack"

/obj/item/storage/backpack/mime
	name = "Parcel Parceaux"
	desc = "Бесшумный рюкзак, созданный для молчаливых работников. Компания Тишина."
	icon_state = "mimepack"
	item_state = "mimepack"

/obj/item/storage/backpack/medic
	name = "medical backpack"
	desc = "Этот рюкзак специально разработан для использования в стерильной среде."
	icon_state = "medicalpack"
	item_state = "medicalpack"

/obj/item/storage/backpack/security
	name = "security backpack"
	desc = "Это очень прочный рюкзак."
	icon_state = "securitypack"
	item_state = "securitypack"

/obj/item/storage/backpack/captain
	name = "captain's backpack"
	desc = "Это специальный рюкзак, созданный специально для офицеров НаноТрейзен."
	icon_state = "captainpack"
	item_state = "captainpack"
	resistance_flags = FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/item/storage/backpack/captain/ntr
	name = "NanoTrasen Representative backpack"
	desc = "Это специальный рюкзак, созданный специально для офицеров НаноТрейзен."
	icon_state = "ntrpack"
	item_state = "ntrpack"

/obj/item/storage/backpack/industrial
	name = "industrial backpack"
	desc = "Это прочный рюкзак для повседневной рутины станционной жизни."
	icon_state = "engiepack"
	item_state = "engiepack"
	resistance_flags = FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/item/storage/backpack/atmospheric
	name = "atmospheric backpack"
	desc = "Это рюкзак из огнестойких волокон. Пахнет плазмой."
	icon_state = "atmospack"
	item_state = "atmospack"
	resistance_flags = FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/item/storage/backpack/botany
	name = "botany backpack"
	desc = "Это рюкзак из натуральных волокон."
	icon_state = "botpack"
	item_state = "botpack"

/obj/item/storage/backpack/chemistry
	name = "chemistry backpack"
	desc = "Рюкзак, специально разработанный для защиты от пятен и опасных жидкостей."
	icon_state = "chempack"
	item_state = "chempack"

/obj/item/storage/backpack/genetics
	name = "genetics backpack"
	desc = "Сумка спроектирована так, чтобы быть очень прочной, на случай, если кто-нибудь нападет на вас."
	icon_state = "genepack"
	item_state = "genepack"

/obj/item/storage/backpack/science
	name = "science backpack"
	desc = "Специально разработанный рюкзак. Он огнестойкий и слегка пахнет плазмой."
	icon_state = "toxpack"
	item_state = "toxpack"

/obj/item/storage/backpack/virology
	name = "virology backpack"
	desc = "Рюкзак из гипоаллергенного волокна. Он создан, чтобы помочь предотвратить распространение болезней. Пахнет обезьяной."
	icon_state = "viropack"
	item_state = "viropack"

/obj/item/storage/backpack/detective
	name = "detective backpack"
	desc = "Это очень прочный рюкзак. Пахнет сигаретами и нуаром"
	icon_state = "backpack_detective"
	item_state = "backpack_detective"

/*
 * Satchel Types
 */

/obj/item/storage/backpack/satchel
	name = "satchel"
	desc = "Модно выглядящая сумка."
	icon_state = "satchel-norm"

/obj/item/storage/backpack/satchel/leather
	name = "leather satchel"
	desc = "Это очень модная сумка, сделанная из тонкой кожи."
	icon_state = "satchel"

/obj/item/storage/backpack/satchel/leather/withwallet/PopulateContents()
	new /obj/item/storage/wallet/random(src)

/obj/item/storage/backpack/satchel/eng
	name = "industrial satchel"
	desc = "Прочная сумка с дополнительными карманами."
	icon_state = "satchel-eng"
	item_state = "engiepack"
	resistance_flags = FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/item/storage/backpack/satchel/atmospheric
	name = "atmospheric satchel"
	desc = "Прочная сумка из огнестойких волокон. Пахнет плазмой."
	icon_state = "satchel-atmos"
	item_state = "satchel-atmos"
	resistance_flags = FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/item/storage/backpack/satchel/med
	name = "medical satchel"
	desc = "Стерильный ранец, используемый в медицинских учреждениях."
	icon_state = "satchel-med"
	item_state = "medicalpack"

/obj/item/storage/backpack/satchel/vir
	name = "virologist satchel"
	desc = "Стерильная сумка вирусологической расцветки."
	icon_state = "satchel-vir"
	item_state = "satchel-vir"

/obj/item/storage/backpack/satchel/chem
	name = "chemist satchel"
	desc = "Стерильный ранец в аптечных цветах."
	icon_state = "satchel-chem"
	item_state = "satchel-chem"

/obj/item/storage/backpack/satchel/gen
	name = "geneticist satchel"
	desc = "Стерильный ранец генетической расцветки."
	icon_state = "satchel-gen"
	item_state = "satchel-gen"

/obj/item/storage/backpack/satchel/tox
	name = "scientist satchel"
	desc = "Полезно для хранения исследовательских материалов."
	icon_state = "satchel-tox"
	item_state = "satchel-tox"

/obj/item/storage/backpack/satchel/hyd
	name = "botanist satchel"
	desc = "Сумка из натуральных волокон."
	icon_state = "satchel-hyd"
	item_state = "satchel-hyd"

/obj/item/storage/backpack/satchel/sec
	name = "security satchel"
	desc = "Прочная сумка для нужд, связанных с безопасностью."
	icon_state = "satchel-sec"
	item_state = "securitypack"

/obj/item/storage/backpack/satchel/explorer
	name = "explorer satchel"
	desc = "Прочная сумка для хранения добычи."
	icon_state = "satchel-explorer"
	item_state = "securitypack"

/obj/item/storage/backpack/satchel/bone
	name = "bone satchel"
	desc = "Гротескная сумка из сухожилий и костей."
	icon_state = "satchel-bone"
	item_state = "satchel-bone"
	slot_flags = ITEM_SLOT_BACK

/obj/item/storage/backpack/satchel/bone/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_combined_w_class = 20
	STR.max_items = 15

/obj/item/storage/backpack/satchel/cap
	name = "captain's satchel"
	desc = "Эксклюзивный ранец для офицеров НаноТрейзен."
	icon_state = "satchel-cap"
	item_state = "captainpack"
	resistance_flags = FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/item/storage/backpack/satchel/cap/ntr  //BLUEMOON add
	name = "NanoTrasen Representative's satchel"
	desc = "Эксклюзивный ранец для офицеров НаноТрейзен."
	icon_state = "satchel-ntr"
	item_state = "satchel-ntr"

/obj/item/storage/backpack/satchel/detective
	name = "detective satchel"
	desc = "Это очень прочный рюкзак. Пахнет сигаретами и нуаром"
	icon_state = "satchel-detective"
	item_state = "satchel-detective"

/obj/item/storage/backpack/satchel/flat
	name = "smuggler's satchel"
	desc = "Очень тонкая сумка, которая легко помещается в ограниченном пространстве."
	icon_state = "satchel-flat"
	w_class = WEIGHT_CLASS_NORMAL //Can fit in backpacks itself.
	level = 1
	component_type = /datum/component/storage/concrete/secret_satchel

/obj/item/storage/backpack/satchel/flat/Initialize(mapload)
	. = ..()
	SSpersistence.new_secret_satchels += src

/obj/item/storage/backpack/satchel/flat/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_combined_w_class = 6
	var/static/list/flat_cant_hold = typecacheof(list(/obj/item/storage/backpack/satchel/flat)) //muh recursive backpacks
	STR.cant_hold = flat_cant_hold

/obj/item/storage/backpack/satchel/flat/hide(intact)
	if(intact)
		invisibility = INVISIBILITY_MAXIMUM
		anchored = TRUE //otherwise you can start pulling, cover it, and drag around an invisible backpack.
		icon_state = "[initial(icon_state)]2"
	else
		invisibility = initial(invisibility)
		anchored = FALSE
		icon_state = initial(icon_state)

/obj/item/storage/backpack/satchel/flat/PopulateContents()
	var/contraband_list = list(
		/obj/item/storage/belt/utility/syndicate = 1,
		/obj/item/storage/toolbox/syndicate = 7,
		/obj/item/storage/toolbox/inteq = 7,
		/obj/item/card/id/syndicate = 6,
		/obj/item/stack/spacecash/c1000 = 3,
		/obj/item/stack/telecrystal = 2,
		/obj/item/storage/belt/military = 12,
		/obj/item/storage/fancy/cigarettes/cigpack_syndicate = 8,
		/obj/item/storage/box/fireworks/dangerous = 11,
		/obj/item/clothing/mask/gas/syndicate = 10,
		/obj/item/vending_refill/donksoft = 13,
		/obj/item/ammo_box/foambox/riot = 11,
		/obj/item/soap/syndie = 7,
		/obj/item/soap/inteq = 8,
		/obj/item/storage/pill_bottle/stimulant = 9, //ephedrine and coffee. Can actually change whether someone gets out of a runaway situation
		/obj/item/toy/cards/deck/syndicate = 10, //1tc, not balance breaking, small but premium commodity
		/obj/item/reagent_containers/glass/bottle/morphine = 8,
		/obj/item/reagent_containers/syringe/contraband/methamphetamine = 12,
		/obj/item/reagent_containers/syringe/contraband/bath_salts = 12,
		/obj/item/clothing/glasses/sunglasses = 5, //can already be achieved in an arguably better form with just some hacking
		/obj/item/storage/box/syndie_kit/space = 5,
		/obj/item/storage/box/syndie_kit/space/inteq = 5,
		/obj/item/reagent_containers/pill/labebium = 12,
		/obj/item/gun/ballistic/automatic/pistol = 2,
		/obj/item/ammo_box/magazine/m10mm = 8,
	)

	for(var/i in 1 to 3)
		var/contraband_type = pickweight(contraband_list)
		contraband_list -= contraband_type
		new contraband_type(src)

/obj/item/storage/backpack/satchel/flat/with_tools/PopulateContents()
	new /obj/item/stack/tile/plasteel(src)
	new /obj/item/crowbar(src)

/obj/item/storage/backpack/satchel/flat/Destroy()
	SSpersistence.new_secret_satchels -= src
	return ..()

/obj/item/storage/backpack/satchel/flat/secret
	var/list/reward_one_of_these = list() //Intended for map editing
	var/list/reward_all_of_these = list() //use paths!
	var/revealed = FALSE

/obj/item/storage/backpack/satchel/flat/secret/Initialize(mapload)
	. = ..()

	if(isfloorturf(loc) && !isplatingturf(loc))
		hide(1)

/obj/item/storage/backpack/satchel/flat/secret/hide(intact)
	..()
	if(!intact && !revealed)
		if(reward_one_of_these.len > 0)
			var/reward = pick(reward_one_of_these)
			new reward(src)
		for(var/R in reward_all_of_these)
			new R(src)
		revealed = TRUE

/obj/item/storage/backpack/duffelbag
	name = "duffel bag"
	desc = "Большая спортивная сумка для хранения дополнительных вещей."
	icon_state = "duffel"
	item_state = "duffel"
	slowdown = 0.5

/obj/item/storage/backpack/duffelbag/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_volume = STORAGE_VOLUME_DUFFLEBAG

/obj/item/storage/backpack/duffelbag/captain
	name = "captain's duffel bag"
	desc = "Большая спортивная сумка для хранения дополнительных капитанских вещей."
	icon_state = "duffel-captain"
	item_state = "duffel-captain"
	resistance_flags = FIRE_PROOF //BLUEMOON add
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE //BLUEMOON add

/obj/item/storage/backpack/duffelbag/captain/ntr //BLUEMOON add
	name = "NanoTrasen Representative's duffel bag"
	desc = "Большая спортивная сумка для хранения дополнительных капитанских вещей."
	icon_state = "duffel-ntr"
	item_state = "duffel-ntr"

/obj/item/storage/backpack/duffelbag/detective
	name = "detective duffel bag"
	desc = "Большая прочная спортивная сумка для хранения дополнительных вещей... ну, ну, детективных вещей."
	icon_state = "duffel_detective"
	item_state = "duffel_detective"

/obj/item/storage/backpack/duffelbag/med
	name = "medical duffel bag"
	desc = "Большая спортивная сумка для хранения дополнительных медикаментов."
	icon_state = "duffel-med"
	item_state = "duffel-med"

/obj/item/storage/backpack/duffelbag/med/surgery
	name = "surgical tools case"
	desc = "Большой пластиковый ящик для хранения хирургических инструментов или большинства других медицинских принадлежностей, которые вы только можете себе представить."
	icon_state = "firstaid-surgery"
	item_state = "firstaid"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	slot_flags = NONE
	custom_price = PRICE_EXPENSIVE
	custom_premium_price = PRICE_EXPENSIVE*2

/obj/item/storage/backpack/duffelbag/med/surgery/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	var/static/list/can_hold = typecacheof(list(
		/obj/item/healthanalyzer,
		/obj/item/dnainjector,
		/obj/item/reagent_containers/dropper,
		/obj/item/reagent_containers/glass/beaker,
		/obj/item/reagent_containers/glass/bottle,
		/obj/item/reagent_containers/pill,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_containers/medspray,
		/obj/item/lighter,
		/obj/item/storage/fancy/cigarettes,
		/obj/item/storage/pill_bottle,
		/obj/item/stack/medical,
		/obj/item/flashlight/pen,
		/obj/item/extinguisher/mini,
		/obj/item/reagent_containers/hypospray,
		/obj/item/hypospray/mkii,
		/obj/item/sensor_device,
		/obj/item/radio,
		/obj/item/clothing/gloves,
		/obj/item/lazarus_injector,
		/obj/item/bikehorn/rubberducky,
		/obj/item/clothing/mask/surgical,
		/obj/item/clothing/mask/breath,
		/obj/item/clothing/mask/breath/medical,
		/obj/item/surgical_drapes,
		/obj/item/scalpel,
		/obj/item/circular_saw,
		/obj/item/bonesetter,
		/obj/item/surgicaldrill,
		/obj/item/retractor,
		/obj/item/cautery,
		/obj/item/hemostat,
		/obj/item/blood_filter,
		/obj/item/geiger_counter,
		/obj/item/clothing/neck/stethoscope,
		/obj/item/stamp,
		/obj/item/clothing/glasses,
		/obj/item/wrench/medical,
		/obj/item/clothing/mask/muzzle,
		/obj/item/storage/bag/chemistry,
		/obj/item/storage/bag/bio,
		/obj/item/reagent_containers/blood,
		/obj/item/tank/internals/emergency_oxygen,
		/obj/item/gun/syringe/syndicate,
		/obj/item/implantcase,
		/obj/item/implant,
		/obj/item/implanter,
		/obj/item/pinpointer/crew,
		/obj/item/reagent_containers/chem_pack,
		/obj/item/razor,
		/obj/item/stack/sticky_tape
		))
	STR.can_hold = can_hold

/obj/item/storage/backpack/duffelbag/med/surgery/PopulateContents()
	new /obj/item/scalpel(src)
	new /obj/item/hemostat(src)
	new /obj/item/retractor(src)
	new /obj/item/circular_saw(src)
	new /obj/item/surgicaldrill(src)
	new /obj/item/cautery(src)
	new /obj/item/bonesetter(src)
	new /obj/item/blood_filter(src)
	new /obj/item/stack/medical/bone_gel(src)
	new /obj/item/surgical_drapes(src)
	new /obj/item/clothing/mask/surgical(src)
	new /obj/item/reagent_containers/medspray/sterilizine(src)
	new /obj/item/razor(src)

/obj/item/storage/backpack/duffelbag/med/surgery/upgraded
	name = "upgraded surgical tools case"
	desc = "Надёжный кейс из пластика марки Trauma Team. Внутри находится набор высококачественных инструментов."
	icon_state = "firstaid-surgery-upgraded"
	item_state = "firstaid-toxin"
	icon = 'modular_bluemoon/icons/obj/storage.dmi'
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'

/obj/item/storage/backpack/duffelbag/med/surgery/upgraded/PopulateContents()
	new /obj/item/scalpel/upgraded_t2(src)
	new /obj/item/hemostat/upgraded_t2(src)
	new /obj/item/retractor/upgraded_t2(src)
	new /obj/item/circular_saw/upgraded_t2(src)
	new /obj/item/cautery/upgraded_t2(src)
	new /obj/item/surgicaldrill(src)
	new /obj/item/blood_filter(src)
	new /obj/item/bonesetter(src)
	new /obj/item/stack/medical/bone_gel(src)
	new /obj/item/surgical_drapes(src)
	new /obj/item/clothing/mask/surgical(src)
	new /obj/item/reagent_containers/medspray/sterilizine(src)
	new /obj/item/reagent_containers/medspray/synthflesh(src)

/obj/item/storage/backpack/duffelbag/med/surgery_empty
	name = "surgical tools case"
	desc = "Большой пластиковый ящик для хранения хирургических инструментов или большинства других медицинских принадлежностей, которые вы только можете себе представить."
	icon_state = "firstaid-surgery"
	item_state = "firstaid"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	slot_flags = NONE

/obj/item/storage/backpack/duffelbag/med/surgery_empty/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	var/static/list/can_hold = typecacheof(list(
		/obj/item/healthanalyzer,
		/obj/item/dnainjector,
		/obj/item/reagent_containers/dropper,
		/obj/item/reagent_containers/glass/beaker,
		/obj/item/reagent_containers/glass/bottle,
		/obj/item/reagent_containers/pill,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_containers/medspray,
		/obj/item/lighter,
		/obj/item/storage/fancy/cigarettes,
		/obj/item/storage/pill_bottle,
		/obj/item/stack/medical,
		/obj/item/flashlight/pen,
		/obj/item/extinguisher/mini,
		/obj/item/reagent_containers/hypospray,
		/obj/item/hypospray/mkii,
		/obj/item/sensor_device,
		/obj/item/radio,
		/obj/item/clothing/gloves,
		/obj/item/lazarus_injector,
		/obj/item/bikehorn/rubberducky,
		/obj/item/clothing/mask/surgical,
		/obj/item/clothing/mask/breath,
		/obj/item/clothing/mask/breath/medical,
		/obj/item/surgical_drapes,
		/obj/item/scalpel,
		/obj/item/circular_saw,
		/obj/item/bonesetter,
		/obj/item/surgicaldrill,
		/obj/item/retractor,
		/obj/item/cautery,
		/obj/item/hemostat,
		/obj/item/blood_filter,
		/obj/item/geiger_counter,
		/obj/item/clothing/neck/stethoscope,
		/obj/item/stamp,
		/obj/item/clothing/glasses,
		/obj/item/wrench/medical,
		/obj/item/clothing/mask/muzzle,
		/obj/item/storage/bag/chemistry,
		/obj/item/storage/bag/bio,
		/obj/item/reagent_containers/blood,
		/obj/item/tank/internals/emergency_oxygen,
		/obj/item/gun/syringe/syndicate,
		/obj/item/implantcase,
		/obj/item/implant,
		/obj/item/implanter,
		/obj/item/pinpointer/crew,
		/obj/item/reagent_containers/chem_pack,
		/obj/item/razor,
		/obj/item/stack/sticky_tape
		))
	STR.can_hold = can_hold

/obj/item/storage/backpack/duffelbag/med/leather
	name = "Surgery Bag"
	desc = "Кожаная сумка для хирургических инструментов. Довольно маленький, чтобы поместить его в сумку, но не хватает места для всех инструментов."
	icon_state = "surgery_bag"
	item_state = "firstaid"
	w_class = WEIGHT_CLASS_SMALL

/obj/item/storage/backpack/duffelbag/med/leather/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	var/static/list/can_hold = typecacheof(list(
		/obj/item/reagent_containers/dropper,
		/obj/item/reagent_containers/pill,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_containers/medspray,
		/obj/item/storage/pill_bottle,
		/obj/item/stack/medical,
		/obj/item/reagent_containers/hypospray,
		/obj/item/hypospray/mkii,
		/obj/item/lazarus_injector,
		/obj/item/surgical_drapes,
		/obj/item/scalpel,
		/obj/item/circular_saw,
		/obj/item/bonesetter,
		/obj/item/surgicaldrill,
		/obj/item/retractor,
		/obj/item/cautery,
		/obj/item/hemostat,
		/obj/item/blood_filter,
		/obj/item/gun/syringe/syndicate,
		/obj/item/implantcase,
		/obj/item/implant,
		/obj/item/implanter,
		/obj/item/reagent_containers/chem_pack,
		))
	STR.can_hold = can_hold

/obj/item/storage/backpack/duffelbag/med/surgery/alien
	name = "Alien Surgery Kit"
	desc = "Контейнер, предназначенный для хранения и транспортировки хирургических инструментов. Выглядит очень необычно."
	icon_state = "surgerykit_alien"
	item_state = "surgerykit_alien"

/obj/item/storage/backpack/duffelbag/med/surgery/alien/PopulateContents()
	var/static/items_inside = list(
		/obj/item/surgical_drapes/advanced,
		/obj/item/scalpel/advanced/alien,
		/obj/item/retractor/advanced/alien,
		/obj/item/surgicaldrill/advanced/alien,
		/obj/item/bonesetter,
		/obj/item/healthanalyzer/advanced,
		/obj/item/reagent_containers/medspray/sterilizine,
		/obj/item/stack/medical/mesh/advanced,
		/obj/item/stack/medical/suture/medicated,
	)
	generate_items_inside(items_inside, src)

/obj/item/storage/backpack/duffelbag/sec
	name = "security duffel bag"
	desc = "Большая спортивная сумка для хранения дополнительных средств безопасности и боеприпасов."
	icon_state = "duffel-sec"
	item_state = "duffel-sec"

/obj/item/storage/backpack/duffelbag/sec/surgery
	name = "surgical duffel bag"
	desc = "Большая спортивная сумка для хранения дополнительных принадлежностей. В ней имеется материальная вставка с местом для различных острых инструментов."

/obj/item/storage/backpack/duffelbag/sec/surgery/PopulateContents()
	new /obj/item/scalpel/upgraded_t2(src)
	new /obj/item/hemostat/upgraded_t2(src)
	new /obj/item/retractor/upgraded_t2(src)
	new /obj/item/circular_saw/upgraded_t2(src)
	new /obj/item/cautery/upgraded_t2(src)
	new /obj/item/surgicaldrill(src)
	new /obj/item/blood_filter(src)
	new /obj/item/bonesetter(src)
	new /obj/item/surgical_drapes(src)
	new /obj/item/clothing/mask/surgical(src)
	new /obj/item/reagent_containers/medspray/sterilizine(src)

/obj/item/storage/backpack/duffelbag/engineering
	name = "industrial duffel bag"
	desc = "Большая спортивная сумка для хранения дополнительных инструментов и расходных материалов."
	icon_state = "duffel-eng"
	item_state = "duffel-eng"
	resistance_flags = FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/item/storage/backpack/duffelbag/atmospheric
	name = "atmospheric duffel bag"
	desc = "Большая спортивная сумка из огнестойкого волокна. Пахнет плазмой."
	icon_state = "duffel-atmos"
	item_state = "duffel-atmos"
	resistance_flags = FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/item/storage/backpack/duffelbag/durathread
	name = "durathread duffel bag"
	desc = "Легкая спортивная сумка из дюратрида."
	icon_state = "duffel-durathread"
	item_state = "duffel-durathread"
	resistance_flags = FIRE_PROOF
	slowdown = 0

/obj/item/storage/backpack/duffelbag/drone
	name = "drone duffel bag"
	desc = "Большая спортивная сумка для инструментов и головных уборов."
	icon_state = "duffel-drone"
	item_state = "duffel-drone"
	resistance_flags = FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/item/storage/backpack/duffelbag/drone/PopulateContents()
	new /obj/item/screwdriver(src)
	new /obj/item/wrench(src)
	new /obj/item/weldingtool(src)
	new /obj/item/crowbar(src)
	new /obj/item/stack/cable_coil/random(src)
	new /obj/item/wirecutters(src)
	new /obj/item/multitool(src)
	new /obj/item/pipe_dispenser(src)

/obj/item/storage/backpack/duffelbag/clown
	name = "clown's duffel bag"
	desc = "Большая спортивная сумка для хранения множества забавных приколов!"
	icon_state = "duffel-clown"
	item_state = "duffel-clown"

/obj/item/storage/backpack/duffelbag/clown/cream_pie/PopulateContents()
	for(var/i in 1 to 10)
		new /obj/item/reagent_containers/food/snacks/pie/cream(src)

/obj/item/storage/backpack/duffelbag/syndie
	name = "Suspicious Looking Duffel Bag"
	desc = "Вместительная сумка-баул для хранения и транспортировки тактического снаряжения. Продуманный объем позволяет легко разместить всю необходимую экипировку, а фирменные литые шевроны Синдиката по бокам подчеркивают надежность и стиль изделия."
	icon_state = "duffel-syndie"
	item_state = "duffel-syndieammo"
	slowdown = 0
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/item/storage/backpack/duffelbag/syndie/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.silent = TRUE

/obj/item/storage/backpack/duffelbag/syndie/backpack
	name = "Syndicate Backpack"
	desc = "Военный рюкзак для хранения дополнительных тактических принадлежностей вместе с Fashion!."
	icon_state = "syndi_backpack"
	item_state = "duffel-syndieammo"

/obj/item/storage/backpack/duffelbag/syndie/backpack/sci
	icon_state = "syndi_sci_backpack"

/obj/item/storage/backpack/duffelbag/syndie/backpack/eng
	icon_state = "syndi_eng_backpack"
	resistance_flags = FIRE_PROOF
	desc = "Военный рюкзак для хранения дополнительных тактических принадлежностей. Имеет дополнительный сплав, который предотвращает горение"

/obj/item/storage/backpack/duffelbag/syndie/backpack/cargo
	icon_state = "syndi_cargo_backpack"

/obj/item/storage/backpack/duffelbag/syndie/backpack/med
	icon_state = "syndi_med_backpack"

/obj/item/storage/backpack/duffelbag/syndie/backpack/com
	icon_state = "syndi_com_backpack"
	resistance_flags = FIRE_PROOF

/obj/item/storage/backpack/duffelbag/syndie/hitman
	desc = "Большая спортивная сумка для хранения дополнительных вещей. На спине логотип НаноТрейзен."
	icon_state = "duffel-syndieammo"
	item_state = "duffel-syndieammo"

/obj/item/storage/backpack/duffelbag/syndie/hitman/PopulateContents()
	new /obj/item/clothing/under/suit/black(src)
	new /obj/item/clothing/accessory/waistcoat(src)
	new /obj/item/clothing/suit/toggle/lawyer/black(src)
	new /obj/item/clothing/shoes/laceup(src)
	new /obj/item/clothing/gloves/color/black(src)
	new /obj/item/clothing/glasses/sunglasses(src)
	new /obj/item/clothing/head/fedora(src)

/obj/item/storage/backpack/duffelbag/syndie/med
	name = "medical duffel bag"
	desc = "Большая спортивная сумка для хранения дополнительных тактических медикаментов."
	icon_state = "duffel-syndiemed"
	item_state = "duffel-syndiemed"

/obj/item/storage/backpack/duffelbag/syndie/surgery
	name = "surgery duffel bag"
	desc = "Подозрительно выглядящая спортивная сумка для хирургических инструментов."
	icon_state = "duffel-syndiemed"
	item_state = "duffel-syndiemed"

/obj/item/storage/backpack/duffelbag/syndie/surgery/PopulateContents()
	new /obj/item/scalpel/upgraded_t2(src)
	new /obj/item/hemostat/upgraded_t2(src)
	new /obj/item/retractor/upgraded_t2(src)
	new /obj/item/circular_saw/upgraded_t2(src)
	new /obj/item/cautery/upgraded_t2(src)
	new /obj/item/surgicaldrill(src)
	new /obj/item/blood_filter(src)
	new /obj/item/bonesetter(src)
	new /obj/item/surgical_drapes(src)
	new /obj/item/clothing/suit/straight_jacket(src)
	new /obj/item/clothing/mask/muzzle(src)
	new /obj/item/mmi/syndie(src)
	new /obj/item/implantcase(src)
	new /obj/item/implanter(src)
	new /obj/item/reagent_containers/medspray/sterilizine(src)

/obj/item/storage/backpack/duffelbag/syndie/surgery_adv
	name = "advanced surgery duffel bag"
	desc = "Большая спортивная сумка для хранения хирургических инструментов. Имеет логотип передовой медицинской технологической фирмы."

/obj/item/storage/backpack/duffelbag/syndie/surgery_adv/PopulateContents()
	new /obj/item/scalpel/advanced(src)
	new /obj/item/retractor/advanced(src)
	new /obj/item/surgicaldrill/advanced(src)
	new /obj/item/bonesetter(src)
	new /obj/item/blood_filter(src)
	new /obj/item/surgical_drapes(src)
	new /obj/item/clothing/suit/straight_jacket(src)
	new /obj/item/clothing/mask/muzzle(src)
	new /obj/item/mmi/syndie(src)
	new /obj/item/implantcase(src)
	new /obj/item/implanter(src)
	new /obj/item/reagent_containers/medspray/sterilizine(src)

/obj/item/storage/backpack/duffelbag/syndie/ammo
	name = "ammunition duffel bag"
	desc = "Большая спортивная сумка для хранения дополнительных боеприпасов и расходных материалов для оружия."
	icon_state = "duffel-syndieammo"
	item_state = "duffel-syndieammo"

/obj/item/storage/backpack/duffelbag/syndie/ammo/shotgun
	desc = "Большая спортивная сумка, до краев набитая барабанными магазинами для дробовика Bulldog."

/obj/item/storage/backpack/duffelbag/syndie/ammo/shotgun/PopulateContents()
	for(var/i in 1 to 6)
		new /obj/item/ammo_box/magazine/m12g(src)
	new /obj/item/ammo_box/magazine/m12g/flechette(src)
	new /obj/item/ammo_box/magazine/m12g/flechette(src)
	new /obj/item/ammo_box/magazine/m12g/slug(src)
	new /obj/item/ammo_box/magazine/m12g/slug(src)
	new /obj/item/ammo_box/magazine/m12g/frangible(src)
	new /obj/item/ammo_box/magazine/m12g/dragon(src)

/obj/item/storage/backpack/duffelbag/syndie/ammo/smg
	desc = "Большая спортивная сумка, до краев набитая магазинами С-20р."

/obj/item/storage/backpack/duffelbag/syndie/ammo/smg/PopulateContents()
	for(var/i in 1 to 9)
		new /obj/item/ammo_box/magazine/smgm45(src)

/obj/item/storage/backpack/duffelbag/syndie/ammo/dark_gygax
	desc = "Большая спортивная сумка, до краев набитая различными боеприпасами для экзокостюма."

/obj/item/storage/backpack/duffelbag/syndie/ammo/dark_gygax/PopulateContents()
	new /obj/item/mecha_ammo/incendiary(src)
	new /obj/item/mecha_ammo/incendiary(src)
	new /obj/item/mecha_ammo/incendiary(src)
	new /obj/item/mecha_ammo/flashbang(src)
	new /obj/item/mecha_ammo/flashbang(src)
	new /obj/item/mecha_ammo/flashbang(src)

/obj/item/storage/backpack/duffelbag/syndie/ammo/mauler
	desc = "Большая спортивная сумка, до краев набитая различными боеприпасами для экзокостюма."

/obj/item/storage/backpack/duffelbag/syndie/ammo/mauler/PopulateContents()
	new /obj/item/mecha_ammo/lmg(src)
	new /obj/item/mecha_ammo/lmg(src)
	new /obj/item/mecha_ammo/lmg(src)
	new /obj/item/mecha_ammo/scattershot(src)
	new /obj/item/mecha_ammo/scattershot(src)
	new /obj/item/mecha_ammo/scattershot(src)
	new /obj/item/mecha_ammo/missiles_he(src)
	new /obj/item/mecha_ammo/missiles_he(src)
	new /obj/item/mecha_ammo/missiles_he(src)

/obj/item/storage/backpack/duffelbag/syndie/c20rbundle
	desc = "Большая спортивная сумка, в которой находится C-20r, несколько магазинов и дешевый на вид глушитель."

/obj/item/storage/backpack/duffelbag/syndie/c20rbundle/PopulateContents()
	new /obj/item/ammo_box/magazine/smgm45(src)
	new /obj/item/ammo_box/magazine/smgm45(src)
	new /obj/item/gun/ballistic/automatic/c20r(src)
	new /obj/item/suppressor/specialoffer(src)

/obj/item/storage/backpack/duffelbag/syndie/bulldogbundle
	desc = "Большая спортивная сумка с бульдогом, несколькими барабанами и парой тепловизионных очков."

/obj/item/storage/backpack/duffelbag/syndie/bulldogbundle/PopulateContents()
	new /obj/item/ammo_box/magazine/m12g(src)
	new /obj/item/gun/ballistic/automatic/shotgun/bulldog(src)
	new /obj/item/ammo_box/magazine/m12g/stun(src)
	new /obj/item/clothing/glasses/thermal/syndi(src)

/obj/item/storage/backpack/duffelbag/syndie/med/medicalbundle
	desc = "Большая спортивная сумка, в которой лежала тактическая аптечка, пулемет «Донксофт», большая коробка с дротиками для массовых беспорядков и пара поддельных ботинок."

/obj/item/storage/backpack/duffelbag/syndie/med/medicalbundle/PopulateContents()
	new /obj/item/clothing/shoes/magboots/syndie(src)
	new /obj/item/storage/firstaid/tactical/nukeop(src)
	new /obj/item/gun/ballistic/automatic/l6_saw/toy(src)
	new /obj/item/ammo_box/foambox/riot(src)

/obj/item/storage/backpack/duffelbag/syndie/med/bioterrorbundle
	desc = "Большая спортивная сумка со смертоносными химикатами, ручной химический распылитель, пенная граната «Биотеррор», штурмовая винтовка «Донксофт», коробка с дротиками для массовых беспорядков, пистолет с дротиками и коробка со шприцами."

/obj/item/storage/backpack/duffelbag/syndie/med/bioterrorbundle/PopulateContents()
	new /obj/item/reagent_containers/spray/chemsprayer/bioterror(src)
	new /obj/item/storage/box/syndie_kit/chemical(src)
	new /obj/item/gun/syringe/syndicate(src)
	new /obj/item/gun/ballistic/automatic/c20r/toy(src)
	new /obj/item/storage/box/syringes(src)
	new /obj/item/ammo_box/foambox/riot(src)
	new /obj/item/grenade/chem_grenade/bioterrorfoam(src)
	if(prob(5))
		new /obj/item/reagent_containers/food/snacks/pizza/pineapple(src)

/obj/item/storage/backpack/duffelbag/syndie/c4/PopulateContents()
	for(var/i in 1 to 10)
		new /obj/item/grenade/plastic/c4(src)

/obj/item/storage/backpack/duffelbag/syndie/x4/PopulateContents()
	for(var/i in 1 to 3)
		new /obj/item/grenade/plastic/x4(src)

/obj/item/storage/backpack/duffelbag/syndie/firestarter
	desc = "Большая спортивная сумка, в которой находится рюкзак-распылитель «Новый русский», скафандр «Элит», пистолет Стечкина АПС, мини-бомба, патроны и другое снаряжение."

/obj/item/storage/backpack/duffelbag/syndie/firestarter/PopulateContents()
	new /obj/item/clothing/under/syndicate/soviet(src)
	new /obj/item/watertank/op(src)
	new /obj/item/clothing/suit/space/hardsuit/syndi/elite(src)
	new /obj/item/gun/ballistic/automatic/pistol/APS(src)
	new /obj/item/ammo_box/magazine/pistolm9mm(src)
	new /obj/item/ammo_box/magazine/pistolm9mm(src)
	new /obj/item/reagent_containers/food/drinks/bottle/vodka/badminka(src)
	new /obj/item/reagent_containers/hypospray/medipen/stimulants(src)
	new /obj/item/grenade/syndieminibomb(src)

// For ClownOps.
/obj/item/storage/backpack/duffelbag/clown/syndie/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	slowdown = 0
	STR.silent = TRUE

/obj/item/storage/backpack/duffelbag/clown/syndie/PopulateContents()
	new /obj/item/modular_computer/pda/clown(src)
	new /obj/item/clothing/under/rank/civilian/clown(src)
	new /obj/item/clothing/shoes/clown_shoes(src)
	new /obj/item/clothing/mask/gas/clown_hat(src)
	new /obj/item/bikehorn(src)
	new /obj/item/implanter/sad_trombone(src)

/obj/item/storage/backpack/duffelbag/syndie/shredderbundle
	desc = "Большая спортивная сумка, в которой лежат два шредера CX, несколько журналов, элитный скафандр и сундук."

/obj/item/storage/backpack/duffelbag/syndie/shredderbundle/PopulateContents()
	new /obj/item/ammo_box/magazine/flechette/shredder(src)
	new /obj/item/ammo_box/magazine/flechette/shredder(src)
	new /obj/item/ammo_box/magazine/flechette/shredder(src)
	new /obj/item/ammo_box/magazine/flechette/shredder(src)
	new /obj/item/gun/ballistic/automatic/flechette/shredder(src)
	new /obj/item/gun/ballistic/automatic/flechette/shredder(src)
	new /obj/item/storage/belt/military(src)
	new /obj/item/clothing/suit/space/hardsuit/syndi/elite(src)

/obj/item/storage/backpack/snail
	name = "snail shell"
	desc = "Носится улитками как броня и отсек для хранения вещей."
	icon_state = "snailshell"
	item_state = "snailshell"

/obj/item/storage/backpack/henchmen
	name = "wings"
	desc = "Вручается приспешникам, которые этого заслуживают. Вас сюда, вероятно, не касается."
	icon_state = "henchmen"
	item_state = "henchmen"

/obj/item/storage/backpack/duffelbag/cursed
	name = "Cursed Dufflebag"
	icon_state = "duffel-curse"
	item_state = "duffel"
	desc = "Спортивная сумка черного цвета с красной полосой. Выглядит тяжелее обычных сумок."
	force = 24
	throwforce = 38

/obj/item/storage/backpack/duffelbag/cursed/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.silent = TRUE

/obj/item/storage/backpack/duffelbag/cursed/PopulateContents()
	new /obj/item/screwdriver/ashwalker(src)
	new /obj/item/wrench/ashwalker(src)
	new /obj/item/weldingtool/experimental/ashwalker(src)
	new /obj/item/crowbar/ashwalker(src)
	new /obj/item/wirecutters/ashwalker(src, "red")
  // /obj/item/clothing/gloves/tackler/combat/insulated/infiltrator bluemoon removal
