/*
 *	Everything derived from the common cardboard box.
 *	Basically everything except the original is a kit (starts full).
 *
 *	Contains:
 *		Empty box, starter boxes (survival/engineer),
 *		Latex glove and sterile mask boxes,
 *		Syringe, beaker, dna injector boxes,
 *		Blanks, flashbangs, and EMP grenade boxes,
 *		Tracking and chemical implant boxes,
 *		Prescription glasses and drinking glass boxes,
 *		Condiment bottle and silly cup boxes,
 *		Donkpocket and monkeycube boxes,
 *		ID and security PDA cart boxes,
 *		Handcuff, mousetrap, and pillbottle boxes,
 *		Snap-pops and matchboxes,
 *		Replacement light boxes,
 *		Ammo types,
 *		Action Figure Boxes,
 *		Various paper bags,
 *		Colored boxes
 *
 *		For syndicate call-ins see uplink_kits.dm
 */

/obj/item/storage/box
	name = "Box"
	desc = "Самая обыкновенная коробка."
	icon_state = "box"
	item_state = "box"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	resistance_flags = FLAMMABLE
	drop_sound = 'sound/items/handling/cardboardbox_drop.ogg'
	pickup_sound = 'sound/items/handling/cardboardbox_pickup.ogg'
	var/foldable = /obj/item/stack/sheet/cardboard
	var/illustration = "writing"
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE //exploits ahoy

/obj/item/storage/box/Initialize(mapload)
	. = ..()
	update_icon()

/obj/item/storage/box/suicide_act(mob/living/carbon/user)
	var/obj/item/bodypart/head/myhead = user.get_bodypart(BODY_ZONE_HEAD)
	if(myhead)
		user.visible_message("<span class='suicide'>[user] puts [user.ru_ego()] head into \the [src], and begins closing it! It looks like [user.p_theyre()] trying to commit suicide!</span>")
		myhead.dismember()
		myhead.forceMove(src)//force your enemies to kill themselves with your head collection box!
		playsound(user,pick('sound/misc/desceration-01.ogg','sound/misc/desceration-02.ogg','sound/misc/desceration-01.ogg') ,50, 1, -1)
		return BRUTELOSS
	user.visible_message("<span class='suicide'>[user] beating себя with \the [src]! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	return BRUTELOSS

/obj/item/storage/box/update_overlays()
	. = ..()
	if(illustration)
		. += illustration

/obj/item/storage/box/attack_self(mob/user)
	..()

	if(!foldable)
		return
	if(contents.len)
		to_chat(user, "<span class='warning'>You can't fold this box with items still inside!</span>")
		return
	if(!ispath(foldable))
		return

	to_chat(user, "<span class='notice'>You fold [src] flat.</span>")
	var/obj/item/I = new foldable
	qdel(src)
	user.put_in_hands(I)

/obj/item/storage/box/attackby(obj/item/W, mob/user, params)
	if(istype(W, /obj/item/stack/packageWrap))
		return FALSE
	return ..()

//Disk boxes
/obj/item/storage/box/disks
	name = "diskette box"
	illustration = "disk_kit"

/obj/item/storage/box/disks/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/disk/data(src)

/obj/item/storage/box/disks_plantgene
	name = "plant data disks box"
	illustration = "disk_kit"

/obj/item/storage/box/disks_plantgene/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/disk/plantgene(src)

/obj/item/storage/box/disks_nanite
	name = "nanite program disks box"
	illustration = "disk_kit"

/obj/item/storage/box/disks_nanite/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/disk/nanite_program(src)

// Ordinary survival box
/obj/item/storage/box/survival
	name = "Survival Box"
	desc = "Коробка с самым необходимым для обеспечения выживания вас и других."
	icon_state = "internals"
	illustration = "emergencytank"
	var/mask_type = /obj/item/clothing/mask/breath
	var/internal_type = /obj/item/tank/internals/emergency_oxygen
	var/medipen_type = /obj/item/reagent_containers/hypospray/medipen
	var/give_hook = TRUE

/obj/item/storage/box/survival/PopulateContents()
	// BLUEMOON ADD - у робототов особый набор для выживания
	if(ismob(loc) && HAS_TRAIT(loc, TRAIT_ROBOTIC_ORGANISM))
		mask_type = null
		internal_type = null
		medipen_type = /obj/item/reagent_containers/hypospray/medipen/ferrocortex
	// BLUEMOON ADD END
	if(mask_type == /obj/item/clothing/mask/breath && isvox(loc)) // Bluemoon ADD
		new /obj/item/clothing/mask/vox(src)
	else if(!isnull(mask_type))
		new mask_type(src)
	if(!isnull(medipen_type))
		new medipen_type(src)

	if(isplasmaman(loc))
		new /obj/item/tank/internals/plasmaman/belt(src)
	else if (isvox(loc))
		new /obj/item/tank/internals/emergency_nitrogen(src)
	else
		if(!isnull(internal_type)) // BLUEMOON ADD
			new internal_type(src)

	if(HAS_TRAIT(SSstation, STATION_TRAIT_PREMIUM_INTERNALS))
		new /obj/item/flashlight/flare(src)
		new /obj/item/radio/off(src)

	if(give_hook && SSmapping.config?.give_players_hooks && length(SSmapping.levels_by_trait(ZTRAIT_STATION)) > 1)
		new /obj/item/climbing_hook/emergency(src)

/// Заключённым крюк для побега через дыры не положен.
/obj/item/storage/box/survival/prisoner
	give_hook = FALSE

/obj/item/storage/box/survival/radio/PopulateContents()
	..() // we want the survival stuff too.
	new /obj/item/radio/off(src)

// Mining survival box
/obj/item/storage/box/survival/mining
	mask_type = /obj/item/clothing/mask/gas/explorer

/obj/item/storage/box/survival/mining/PopulateContents()
	..()
	new /obj/item/crowbar/red(src)

	if(isplasmaman(loc))
		new /obj/item/tank/internals/plasmaman/belt(src)
	else if (isvox(loc))
		new /obj/item/tank/internals/emergency_nitrogen(src)
	else
		new /obj/item/tank/internals/emergency_oxygen(src)

// Engineer survival box
/obj/item/storage/box/survival/engineer
	name = "Extended-Capacity Survival Box"
	desc = "Коробка с самым необходимым для обеспечения выживания вас и других. На нем указано, что в нем находится бак увеличенной емкости."
	icon_state = "engibox"
	illustration = "extendedtank"
	internal_type = /obj/item/tank/internals/emergency_oxygen/engi

/obj/item/storage/box/survival/engineer/radio/PopulateContents()
	..() // we want the regular items too.
	new /obj/item/radio/off(src)

// Syndie survival box
/obj/item/storage/box/survival/syndie //why is this its own thing if it's just the engi box with a syndie mask and medipen?
	name = "Extended-Capacity Survival Box"
	desc = "Коробка с самым необходимым для обеспечения выживания вас и других. На нем указано, что в нем находится бак увеличенной емкости."
	illustration = "extendedtank"
	mask_type = /obj/item/clothing/mask/gas/syndicate
	internal_type = /obj/item/tank/internals/emergency_oxygen/engi/syndi
	medipen_type = /obj/item/reagent_containers/hypospray/medipen/atropine

// Security survival box
/obj/item/storage/box/survival/security
	name = "Extended-Capacity Survival Box"
	icon_state = "secbox_xl"
	mask_type = /obj/item/clothing/mask/gas/sechailer
	internal_type = /obj/item/tank/internals/emergency_oxygen/engi/sec

/obj/item/storage/box/survival/security/PopulateContents()
	..() // we want the regular stuff too
	new /obj/item/crowbar/red/sec(src)

/obj/item/storage/box/survival/security/radio/PopulateContents()
	..() // we want the regular stuff too
	new /obj/item/radio/off(src)
	new /obj/item/flashlight/glowstick/red(src)

//Command survival box
/obj/item/storage/box/survival/command
	name = "Extended-Capacity Survival Box"
	icon_state = "ghostcostuming"
	internal_type = /obj/item/tank/internals/emergency_oxygen/engi
	medipen_type = /obj/item/reagent_containers/hypospray/medipen/atropine

/obj/item/storage/box/survival/command/PopulateContents()
	..() // we want the regular stuff too
	new /obj/item/crowbar/red/sec(src)
	new /obj/item/reagent_containers/spray/pepper(src)
	new /obj/item/melee/classic_baton/telescopic(src)

//CentCom survival box
/obj/item/storage/box/survival/centcom
	name = "Extended-Capacity Survival Box"
	icon_state = "ghostcostuming"
	mask_type = /obj/item/clothing/mask/gas/sechailer/swat
	internal_type = /obj/item/tank/internals/emergency_oxygen/double
	medipen_type = /obj/item/reagent_containers/hypospray/medipen/atropine

/obj/item/storage/box/survival/centcom/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 10
	/// Базовый /datum/component/storage ограничивает по `max_w_class` (только SMALL) и сумме w_class (7×SMALL).
	/// При спавне `new(..., src)` проверки обходятся; при ручной укладке ломается — нужны лимиты под набор ERT/CentCom.
	STR.max_w_class = WEIGHT_CLASS_NORMAL
	STR.storage_flags = STORAGE_FLAGS_LEGACY

/obj/item/storage/box/survival/centcom/PopulateContents()
	..() // we want the regular stuff too
	new /obj/item/crowbar/power(src)
	new /obj/item/melee/classic_baton/telescopic/centcom(src)
	new /obj/item/inducer/syndicate(src)
	new /obj/item/extinguisher/mini(src)
	new /obj/item/flashlight/flare(src)
	new /obj/item/hypospray/mkii/CMO/combat/synthflesh(src)
	new /obj/item/pinpointer/nuke(src)

/obj/item/storage/box/survival/centcom_max/PopulateContents()
	..() // we want the regular stuff too
	new /obj/item/crowbar/power(src)
	new /obj/item/melee/classic_baton/telescopic/centcom/plus(src)
	new /obj/item/radio/off(src)
	new /obj/item/extinguisher/mini(src)
	new /obj/item/flashlight/flare(src)
	new /obj/item/hypospray/mkii/CMO/combat/synthflesh(src)

//body cameras implanters box
/obj/item/storage/box/body_camera
	name = "Body cameras kit"

/obj/item/storage/box/body_camera/PopulateContents()
	..()
	for(var/i in 1 to 6)
		new /obj/item/clothing/accessory/bodycamera(src)
	new /obj/item/camera_bug(src)

//death_alert implanters box
/obj/item/storage/box/death_alert
	name = "Death alert implants kit"

/obj/item/storage/box/death_alert/PopulateContents()
	..()
	for(var/i in 1 to 6)
		new /obj/item/implantcase/death_alert(src)
	new /obj/item/implanter/death_alert(src)

//ert commander box
/obj/item/storage/box/ert_commander
	name = "ERT commander kit"
	icon_state = "ghostcostuming"

/obj/item/storage/box/ert_commander/PopulateContents()
	..()
	new /obj/item/camera_bug(src)
	new /obj/item/door_remote/omni(src)
	new /obj/item/pinpointer/crew/centcom(src)
	new /obj/item/stamp/chameleon(src)
	new /obj/item/detective_scanner(src)
	new /obj/item/modular_computer/pda/heads(src)
	new /obj/item/megaphone/command(src)

//blueshield suit box
/obj/item/storage/box/blue_shield_hs
	name = "NT flexible suit"
	icon_state = "ghostcostuming"

/obj/item/storage/box/blue_shield_hs/PopulateContents()
	..()
	new /obj/item/clothing/suit/space/hardsuit/blue_shield(src)
	new /obj/item/clothing/mask/gas/sechailer/swat/blueshield(src)
	new /obj/item/tank/internals/emergency_oxygen/double(src)

//security kit
/obj/item/storage/box/sec_kit
	name = "Security standart kit"
	icon_state = "secbox_xl"

/obj/item/storage/box/sec_kit/PopulateContents()
	..()
	new /obj/item/flashlight/seclite(src)
	new /obj/item/holosign_creator/security(src)
	new /obj/item/reagent_containers/spray/pepper(src)
	new /obj/item/assembly/flash/handheld(src)
	new /obj/item/grenade/flashbang(src)
	new /obj/item/restraints/handcuffs(src)
	new /obj/item/restraints/handcuffs(src)

//ert ammo boxes
/obj/item/storage/box/ammo
	name = "box of ammo"
	desc = "Содержит дополнительные боеприпасы"
	var/ammo = /obj/item/ammo_box/magazine/smgm9mm

/obj/item/storage/box/ammo/smgap
	name = "box of SMG ammo"
	ammo = /obj/item/ammo_box/magazine/smgm9mm/ap

/obj/item/storage/box/ammo/m556
	name = "box of M556 ammo"
	ammo = /obj/item/ammo_box/magazine/m556/ap

/obj/item/storage/box/ammo/wt
	name = "box of WT ammo"
	ammo = /obj/item/ammo_box/magazine/wt550m9/wtap

/obj/item/storage/box/ammo/acr
	name = "box of ACR ammo"
	ammo = /obj/item/ammo_box/magazine/acr5m30/ap

/obj/item/storage/box/ammo/m10mm
	name = "box of M10mm ammo"
	ammo = /obj/item/ammo_box/magazine/m10mm

/obj/item/storage/box/ammo/holy
	name = "box of holy water"
	ammo = /obj/item/reagent_containers/food/drinks/bottle/holywater

/obj/item/storage/box/ammo/cleaning_grenades
	name = "box of cleaning grenades"
	ammo = /obj/item/grenade/chem_grenade/cleaner

/obj/item/storage/box/ammo/PopulateContents()
	..()
	for(var/i in 1 to 7)
		new ammo(src)

/obj/item/storage/box/seclooking
	icon_state = "secbox"
	illustration = null

/obj/item/storage/box/cells
	name = "box of powercells"
	desc = "Содержит силовые элементы."
	illustration = "power_cell"

/obj/item/storage/box/ammoshells
	name = "box of loose ammo"
	desc = "Содержит свободные боеприпасы."
	illustration = "loose_ammo"

/obj/item/storage/box/otwo
	name = "box of o2 supplies"
	desc = "Содержит запасы O2."
	illustration = "02"

/obj/item/storage/box/otwo/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/tank/internals/emergency_oxygen/engi(src)

/obj/item/storage/box/gloves
	name = "box of latex gloves"
	desc = "В комплекте стерильные латексные перчатки."
	illustration = "latex"

/obj/item/storage/box/gloves/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/clothing/gloves/color/latex(src)

/obj/item/storage/box/masks
	name = "box of sterile masks"
	desc = "В этой коробке находятся стерильные медицинские маски."
	illustration = "sterile"

/obj/item/storage/box/masks/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/clothing/mask/surgical(src)

/obj/item/storage/box/syringes
	name = "box of syringes"
	desc = "Коробка полная шприцев."
	illustration = "syringe"

/obj/item/storage/box/syringes/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/reagent_containers/syringe(src)

/obj/item/storage/box/medipens
	name = "box of medipens"
	desc = "Коробка, полная MediPens с адреналином."
	illustration = "syringe"

/obj/item/storage/box/medipens/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/reagent_containers/hypospray/medipen(src)

/obj/item/storage/box/medipens/utility
	name = "stimpack value kit"
	desc = "Коробка с несколькими стимуляторами-медикаментами для экономного шахтера."
	illustration = "syringe"

/obj/item/storage/box/medipens/utility/PopulateContents()
	..() // includes regular medipens.
	for(var/i in 1 to 5)
		new /obj/item/reagent_containers/hypospray/medipen/stimpack(src)

/obj/item/storage/box/beakers
	name = "box of beakers"
	illustration = "beaker"

/obj/item/storage/box/beakers/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/reagent_containers/glass/beaker( src )

/obj/item/storage/box/beakers/bluespace
	name = "box of bluespace beakers"
	illustration = "beaker"

/obj/item/storage/box/beakers/bluespace/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/reagent_containers/glass/beaker/bluespace(src)

/obj/item/storage/box/medsprays
	name = "box of medical sprayers"
	desc = "Коробка, полная медицинских распылителей с отвинчивающимися крышками и точными распылительными головками."

/obj/item/storage/box/medsprays/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/reagent_containers/medspray( src )

/obj/item/storage/box/injectors
	name = "box of DNA injectors"
	desc = "В этой коробке, кажется, форсунки."

/obj/item/storage/box/injectors/PopulateContents()
	for(var/i in 1 to 3)
		new /obj/item/dnainjector/h2m(src)
	for(var/i in 1 to 3)
		new /obj/item/dnainjector/m2h(src)

/obj/item/storage/box/flashbangs
	name = "Box of Flashbangs (WARNING)"
	desc = "<B>ВНИМАНИЕ: Эти устройства чрезвычайно опасны и при многократном использовании могут вызвать слепоту или глухоту.</B>"
	icon_state = "secbox"
	illustration = "flashbang"

/obj/item/storage/box/flashbangs/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/grenade/flashbang(src)

/obj/item/storage/box/flashbangs/super
	name = "Box of Super Flashbangs (WARNING)"
	desc = "<B>ВНИМАНИЕ: Эти устройства чрезвычайно опасны и при многократном использовании могут вызвать слепоту или глухоту.</B>"
	icon_state = "secbox"
	illustration = "flashbang"

/obj/item/storage/box/flashbangs/super/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/grenade/clusterbuster/soap(src)

/obj/item/storage/box/stingbangs
	name = "box of stingbangs (WARNING)"
	desc = "<B>ВНИМАНИЕ: Эти устройства чрезвычайно опасны и при повторном использовании могут привести к серьезным травмам или смерти. </B>"
	icon_state = "secbox"
	illustration = "flashbang"

/obj/item/storage/box/stingbangs/PopulateContents()
	for(var/i in 1 to 5)
		new /obj/item/grenade/stingbang(src)

/obj/item/storage/box/flashes
	name = "box of flashbulbs"
	desc = "<B>ВНИМАНИЕ: Вспышки могут привести к серьезному повреждению глаз, необходимы защитные очки.</B>"
	icon_state = "secbox"
	illustration = "flashbang"

/obj/item/storage/box/flashes/PopulateContents()
	for(var/i in 1 to 6)
		new /obj/item/assembly/flash/handheld(src)

/obj/item/storage/box/wall_flash
	name = "wall-mounted flash kit"
	desc = "В этой коробке содержится все необходимое для сборки настенной вспышки. <B>ВНИМАНИЕ: Вспышки могут привести к серьезному повреждению глаз, необходимы защитные очки.</B>"
	illustration = "flashbang"

/obj/item/storage/box/wall_flash/PopulateContents()
	var/id = rand(1000, 9999)
	// FIXME what if this conflicts with an existing one?

	new /obj/item/wallframe/button(src)
	new /obj/item/electronics/airlock(src)
	var/obj/item/assembly/control/flasher/remote = new(src)
	remote.id = id
	var/obj/item/wallframe/flasher/frame = new(src)
	frame.id = id
	new /obj/item/assembly/flash/handheld(src)
	new /obj/item/screwdriver(src)

/obj/item/storage/box/teargas
	name = "box of tear gas grenades (WARNING)"
	desc = "<B>ВНИМАНИЕ: Эти устройства чрезвычайно опасны и могут вызвать слепоту и раздражение кожи.</B>"
	illustration = "flashbang"

/obj/item/storage/box/teargas/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/grenade/chem_grenade/teargas(src)

/obj/item/storage/box/emps
	name = "box of emp grenades"
	desc = "Ящик с 5 ЭМП гранатами."
	illustration = "flashbang"

/obj/item/storage/box/emps/PopulateContents()
	for(var/i in 1 to 5)
		new /obj/item/grenade/empgrenade(src)

/obj/item/storage/box/minibombs
	name = "box of syndicate minibombs"
	desc = "Коробка с двумя фугасными мини-бомбами синдиката."
	icon_state = "syndiebox"
	illustration = "frag"

/obj/item/storage/box/minibombs/PopulateContents()
	new /obj/item/grenade/syndieminibomb(src)
	new /obj/item/grenade/syndieminibomb(src)

/obj/item/storage/box/bombananas
	name = "box of bombananas"
	desc = "Ящик с двумя взрывоопасными бомбанами. После употребления кожуру выбросьте на врага."
	icon_state = "syndiebox"
	illustration = "frag"

/obj/item/storage/box/bombananas/PopulateContents()
	new /obj/item/reagent_containers/food/snacks/grown/banana/bombanana(src)
	new /obj/item/reagent_containers/food/snacks/grown/banana/bombanana(src)

/obj/item/storage/box/trackimp
	name = "boxed tracking implant kit"
	desc = "Коробка с отслеживающими имплантами для ваших подонков."
	illustration = "implant"

/obj/item/storage/box/trackimp/PopulateContents()
	for(var/i in 1 to 4)
		new /obj/item/implantcase/tracking(src)
	new /obj/item/implanter(src)
	new /obj/item/implantpad(src)
	new /obj/item/locator(src)

/obj/item/storage/box/minertracker
	name = "boxed tracking implant kit"
	desc = "Для нахождения померших на многократно клятом Лаваленде."
	illustration = "implant"

/obj/item/storage/box/minertracker/PopulateContents()
	for(var/i in 1 to 3)
		new /obj/item/implantcase/tracking(src)
	new /obj/item/implanter(src)
	new /obj/item/implantpad(src)
	new /obj/item/locator(src)

/obj/item/storage/box/chemimp
	name = "boxed chemical implant kit"
	desc = "Коробка вещей для имплантации отложенных препаратов."
	illustration = "implant"

/obj/item/storage/box/chemimp/PopulateContents()
	for(var/i in 1 to 5)
		new /obj/item/implantcase/chem(src)
	new /obj/item/implanter(src)
	new /obj/item/implantpad(src)

/obj/item/storage/box/exileimp
	name = "boxed exile implant kit"
	desc = "Коробка с изгнанными имплантатами. Там есть изображение клоуна, которого загружают через Врата."
	illustration = "implant"

/obj/item/storage/box/exileimp/PopulateContents()
	for(var/i in 1 to 5)
		new /obj/item/implantcase/exile(src)
	new /obj/item/implanter(src)

/obj/item/storage/box/bodybags
	name = "body bags"
	desc = "Этикетка даёт знать, что внутри мешки для трупов."
	illustration = "bodybags"

/obj/item/storage/box/bodybags/PopulateContents()
	..()
	for(var/i in 1 to 7)
		new /obj/item/bodybag(src)

/obj/item/storage/box/rxglasses
	name = "box of prescription glasses"
	desc = "В этой коробке полно ботанских очков!"
	illustration = "glasses"

/obj/item/storage/box/rxglasses/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/clothing/glasses/regular(src)

/obj/item/storage/box/drinkingglasses
	name = "box of drinking glasses"
	desc = "На нем изображены стаканы для питья."

/obj/item/storage/box/drinkingglasses/PopulateContents()
	for(var/i in 1 to 6)
		new /obj/item/reagent_containers/food/drinks/drinkingglass(src)

/obj/item/storage/box/condimentbottles
	name = "box of condiment bottles"
	desc = "На нем большое пятно от кетчупа."

/obj/item/storage/box/condimentbottles/PopulateContents()
	for(var/i in 1 to 6)
		new /obj/item/reagent_containers/food/condiment(src)

/obj/item/storage/box/cups
	name = "box of paper cups"
	desc = "На лицевой стороне изображены бумажные стаканчики."

/obj/item/storage/box/cups/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/reagent_containers/food/drinks/sillycup( src )

/obj/item/storage/box/donkpockets
	name = "box of donk-pockets"
	desc = "<B>Инструкция: </B> <I>Нагрейте в микроволновой печи. Продукт остынет, если его не съесть в течение семи минут.</I>"
	icon_state = "donkpocketbox"
	illustration=null
	custom_premium_price = PRICE_ABOVE_NORMAL // git gud

/obj/item/storage/box/donkpockets/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.can_hold = typecacheof(list(/obj/item/reagent_containers/food/snacks/donkpocket))

/obj/item/storage/box/donkpockets/PopulateContents()
	for(var/i in 1 to 6)
		new /obj/item/reagent_containers/food/snacks/donkpocket(src)

/obj/item/storage/box/monkeycubes
	name = "monkey cube box"
	desc = "Кубики обезьянки торговой марки Drymate. Просто добавьте воды!"
	icon_state = "monkeycubebox"
	illustration = null

/obj/item/storage/box/monkeycubes/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 7
	STR.can_hold = typecacheof(list(/obj/item/reagent_containers/food/snacks/cube/monkey))

/obj/item/storage/box/monkeycubes/PopulateContents()
	for(var/i in 1 to 5)
		new /obj/item/reagent_containers/food/snacks/cube/monkey(src)

/obj/item/storage/box/ids
	name = "box of spare IDs"
	desc = "Имеет так много пустых идентификаторов."
	illustration = "id"

/obj/item/storage/box/ids/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/card/id(src)

//Some spare PDAs in a box
/obj/item/storage/box/PDAs
	name = "spare PDAs"
	desc = "Ящик запасных микрокомпьютеров КПК."
	illustration = "pda"

/obj/item/storage/box/PDAs/PopulateContents()
	new /obj/item/modular_computer/pda(src)
	new /obj/item/modular_computer/pda(src)
	new /obj/item/modular_computer/pda(src)
	new /obj/item/modular_computer/pda(src)
	new /obj/item/cartridge/head(src)

	var/newcart = pick(	/obj/item/cartridge/engineering,
						/obj/item/cartridge/security,
						/obj/item/cartridge/medical,
						/obj/item/cartridge/signal/toxins,
						/obj/item/cartridge/quartermaster)
	new newcart(src)

/obj/item/storage/box/silver_ids
	name = "box of spare silver IDs"
	desc = "Блестящие удостоверения личности для важных людей."
	illustration = "id"

/obj/item/storage/box/silver_ids/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/card/id/silver(src)

/obj/item/storage/box/prisoner
	name = "box of prisoner IDs"
	desc = "Отнимите у них последнюю крупицу достоинства, их имя."
	illustration = "id"

/obj/item/storage/box/prisoner/PopulateContents()
	..()
	new /obj/item/card/id/prisoner/one(src)
	new /obj/item/card/id/prisoner/two(src)
	new /obj/item/card/id/prisoner/three(src)
	new /obj/item/card/id/prisoner/four(src)
	new /obj/item/card/id/prisoner/five(src)
	new /obj/item/card/id/prisoner/six(src)
	new /obj/item/card/id/prisoner/seven(src)

/obj/item/storage/box/seccarts
	name = "box of PDA security cartridges"
	desc = "Коробка с патронами КПК, используемыми службой безопасности."
	illustration = "pda"

/obj/item/storage/box/seccarts/PopulateContents()
	new /obj/item/cartridge/detective(src)
	for(var/i in 1 to 6)
		new /obj/item/cartridge/security(src)

/obj/item/storage/box/firingpins
	name = "box of standard firing pins"
	desc = "Коробка, полная стандартных ударников, позволяющих использовать недавно разработанное огнестрельное оружие."
	illustration = "firing_pins"

/obj/item/storage/box/firingpins/PopulateContents()
	for(var/i in 1 to 5)
		new /obj/item/firing_pin(src)

/obj/item/storage/box/lasertagpins
	name = "box of laser tag firing pins"
	desc = "Коробка, полная боек для лазертага, позволяющая использовать недавно разработанное огнестрельное оружие с использованием яркой пластиковой брони."
	illustration = "firing_pins"

/obj/item/storage/box/lasertagpins/PopulateContents()
	for(var/i in 1 to 3)
		new /obj/item/firing_pin/tag/red(src)
		new /obj/item/firing_pin/tag/blue(src)

/obj/item/storage/box/handcuffs
	name = "box of spare handcuffs"
	desc = "Коробка, полная наручников."
	icon_state = "secbox"
	illustration = "handcuff"

/obj/item/storage/box/handcuffs/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/restraints/handcuffs(src)

/obj/item/storage/box/zipties
	name = "box of spare zipties"
	desc = "Коробка, полная молний."
	icon_state = "secbox"
	illustration = "handcuff"

/obj/item/storage/box/zipties/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/restraints/handcuffs/cable/zipties(src)

/obj/item/storage/box/alienhandcuffs
	name = "box of spare handcuffs"
	desc = "Коробка, полная наручников."
	icon_state = "alienbox"
	illustration = "handcuff"

/obj/item/storage/box/alienhandcuffs/PopulateContents()
	for(var/i in 1 to 7)
		new	/obj/item/restraints/handcuffs/alien(src)

/obj/item/storage/box/fakesyndiesuit
	name = "boxed space suit and helmet"
	desc = "Гладкий и прочный ящик, в котором хранились копии скафандров."
	icon_state = "syndiebox"

/obj/item/storage/box/fakesyndiesuit/PopulateContents()
	new /obj/item/clothing/head/syndicatefake(src)
	new /obj/item/clothing/suit/syndicatefake(src)

/obj/item/storage/box/mousetraps
	name = "box of Pest-B-Gon mousetraps"
	desc = "<span class='alert'>Хранить в недоступном для детей месте.</span>"
	illustration = "mousetraps"

/obj/item/storage/box/mousetraps/PopulateContents()
	for(var/i in 1 to 6)
		new /obj/item/assembly/mousetrap(src)

/obj/item/storage/box/pillbottles
	name = "box of pill bottles"
	desc = "На лицевой стороне изображены флаконы с таблетками."
	illustration = "pillbox"

/obj/item/storage/box/pillbottles/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/storage/pill_bottle(src)

/obj/item/storage/box/snappops
	name = "snap pop box"
	desc = "Восемь оберток веселья! Возраст от 8 лет и старше. Не подходит для детей."
	icon = 'icons/obj/toys/toy.dmi'
	icon_state = "spbox"
	illustration = null

/obj/item/storage/box/snappops/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.can_hold = typecacheof(list(/obj/item/toy/snappop))
	STR.max_items = 8

/obj/item/storage/box/snappops/PopulateContents()
	for(var/i in 1 to 8)
		new /obj/item/toy/snappop(src)

/obj/item/storage/box/matches
	name = "matchbox"
	desc = "Небольшая коробка почти, но не совсем плазменных премиум-спичек."
	icon = 'icons/obj/cigarettes.dmi'
	icon_state = "matchbox"
	item_state = "zippo"
	illustration = null
	w_class = WEIGHT_CLASS_TINY
	slot_flags = ITEM_SLOT_BELT
	drop_sound = 'sound/items/handling/matchbox_drop.ogg'
	pickup_sound = 'sound/items/handling/matchbox_pickup.ogg'
	custom_price = PRICE_REALLY_CHEAP

/obj/item/storage/box/matches/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 10
	STR.can_hold = typecacheof(list(/obj/item/match))

/obj/item/storage/box/matches/PopulateContents()
	for(var/i in 1 to 10)
		new /obj/item/match(src)

/obj/item/storage/box/matches/attackby(obj/item/match/W as obj, mob/user as mob, params)
	if(istype(W, /obj/item/match))
		W.matchignite()

/obj/item/storage/box/lights
	name = "box of replacement bulbs"
	icon = 'icons/obj/storage.dmi'
	illustration = "light"
	desc = "Эта коробка имеет такую внутреннюю форму, что в нее помещаются только осветительные трубки и лампочки."
	item_state = "syringe_kit"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	foldable = /obj/item/stack/sheet/cardboard //BubbleWrap

/obj/item/storage/box/lights/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 21
	STR.can_hold = typecacheof(list(/obj/item/light/tube, /obj/item/light/bulb))
	STR.max_combined_w_class = 21
	STR.click_gather = TRUE

/obj/item/storage/box/lights/bulbs/PopulateContents()
	for(var/i in 1 to 21)
		new /obj/item/light/bulb(src)

/obj/item/storage/box/lights/tubes
	name = "box of replacement tubes"
	illustration = "lighttube"

/obj/item/storage/box/lights/tubes/PopulateContents()
	for(var/i in 1 to 21)
		new /obj/item/light/tube(src)

/obj/item/storage/box/lights/mixed
	name = "box of replacement lights"
	illustration = "lightmixed"

/obj/item/storage/box/lights/mixed/PopulateContents()
	for(var/i in 1 to 14)
		new /obj/item/light/tube(src)
	for(var/i in 1 to 7)
		new /obj/item/light/bulb(src)

/obj/item/storage/box/deputy
	name = "box of deputy armbands"
	desc = "Выдается лицам, уполномоченным выполнять функции заместителя по безопасности."

/obj/item/storage/box/deputy/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/clothing/accessory/armband/deputy(src)

/obj/item/storage/box/metalfoam
	name = "box of metal foam grenades"
	desc = "Используется для быстрой герметизации пробоин в корпусе."
	illustration = "flashbang"

/obj/item/storage/box/metalfoam/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/grenade/chem_grenade/metalfoam(src)

/obj/item/storage/box/smart_metal_foam
	name = "box of smart metal foam grenades"
	desc = "Используется для быстрой герметизации пробоин в корпусе. Этот сорт соответствует стенам своей площади."
	illustration = "flashbang"

/obj/item/storage/box/smart_metal_foam/PopulateContents()
	for(var/i in 1 to 7)
		new/obj/item/grenade/chem_grenade/smart_metal_foam(src)

/obj/item/storage/box/hug
	name = "box of hugs"
	desc = "Специальный бокс для чувствительных людей."
	icon_state = "hugbox"
	illustration = "heart"
	foldable = null

/obj/item/storage/box/hug/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] clamps the box of hugs on [user.ru_ego()] jugular! Guess it wasn't such a hugbox after all..</span>")
	return (BRUTELOSS)

/obj/item/storage/box/hug/attack_self(mob/user)
	. = ..()
	user.DelayNextAction(CLICK_CD_MELEE)
	playsound(src, "rustle", 50, 1, -5)
	user.visible_message("<span class='notice'>[user] hugs \the [src].</span>","<span class='notice'>You hug \the [src].</span>")
	SEND_SIGNAL(user, COMSIG_ADD_MOOD_EVENT,"hugbox", /datum/mood_event/hugbox)

/////clown box & honkbot assembly
/obj/item/storage/box/clown
	name = "clown box"
	desc = "Красочная картонная коробка для клоуна."
	illustration = "clown"

/obj/item/storage/box/clown/attackby(obj/item/I, mob/user, params)
	if((istype(I, /obj/item/bodypart/l_arm/robot)) || (istype(I, /obj/item/bodypart/r_arm/robot)))
		if(contents.len) //prevent accidently deleting contents
			to_chat(user, "<span class='warning'>You need to empty [src] out first!</span>")
			return
		if(!user.temporarilyRemoveItemFromInventory(I))
			return
		qdel(I)
		to_chat(user, "<span class='notice'>You add some wheels to the [src]! You've got an honkbot assembly now! Honk!</span>")
		var/obj/item/bot_assembly/honkbot/A = new
		qdel(src)
		user.put_in_hands(A)
	else
		return ..()

//////
/obj/item/storage/box/hug/medical/PopulateContents()
	new /obj/item/stack/medical/suture(src)
	new /obj/item/stack/medical/mesh(src)
	new /obj/item/reagent_containers/hypospray/medipen(src)

// Clown survival box
/obj/item/storage/box/hug/survival/PopulateContents()
	if(isvox(loc)) // Bluemoon EDIT
		new /obj/item/clothing/mask/vox(src)
	else
		new /obj/item/clothing/mask/breath(src)
	new /obj/item/reagent_containers/hypospray/medipen(src)

	if(isplasmaman(loc))
		new /obj/item/tank/internals/plasmaman/belt(src)
	else if (isvox(loc))
		new /obj/item/tank/internals/emergency_nitrogen(src)
	else
		new /obj/item/tank/internals/emergency_oxygen(src)

	if(HAS_TRAIT(SSstation, STATION_TRAIT_PREMIUM_INTERNALS))
		new /obj/item/flashlight/flare(src)
		new /obj/item/radio/off(src)

/obj/item/storage/box/rubbershot
	name = "box of rubber shots"
	desc = "Коробка с резиновыми дробями, предназначенными для дробовиков для массовых беспорядков."
	icon_state = "rubbershot_box"
	illustration = null

/obj/item/storage/box/rubbershot/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/ammo_casing/shotgun/rubbershot(src)

/obj/item/storage/box/lethalshot
	name = "box of buckshot (Lethal)"
	desc = "Коробка со смертоносными патронами, предназначенными для дробовиков для массовых беспорядков."
	icon_state = "lethalshot_box"
	illustration = null

/obj/item/storage/box/lethalshot/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/ammo_casing/shotgun/buckshot(src)

/obj/item/storage/box/beanbag
	name = "box of beanbags"
	desc = "Коробка, полная ракушек-мешков."
	icon_state = "rubbershot_box"
	illustration = null

/obj/item/storage/box/beanbag/PopulateContents()
	for(var/i in 1 to 6)
		new /obj/item/ammo_casing/shotgun/beanbag(src)

/obj/item/storage/box/lethalslugs
	name = "box of 12g shotgun slugs"
	desc = "Коробка со смертоносными пулями весом 12 г, предназначенными для дробовиков для массовых беспорядков."
	icon_state = "12g_box"
	illustration = null

/obj/item/storage/box/lethalslugs/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/ammo_casing/shotgun(src)

/obj/item/storage/box/stunslug
	name = "box of stun slugs"
	desc = "Коробка с оглушающими пулями весом 12 г."
	icon_state = "stunslug_box"
	illustration = null

/obj/item/storage/box/stunslug/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/ammo_casing/shotgun/stunslug(src)

/obj/item/storage/box/techsslug
	name = "box of tech shotgun shells"
	desc = "Коробка, полная патронов для технологического дробовика."
	icon_state = "techslug_box"
	illustration = null

/obj/item/storage/box/techsslug/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/ammo_casing/shotgun/techshell(src)

/obj/item/storage/box/fireshot
	name = "box of incendiary ammo"
	desc = "Коробка с зажигательными патронами."
	icon_state = "fireshot_box"
	illustration = null

/obj/item/storage/box/fireshot/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/ammo_casing/shotgun/incendiary(src)

/obj/item/storage/box/actionfigure
	name = "box of action figures"
	desc = "Новейший набор коллекционных фигурок."
	icon_state = "box"

/obj/item/storage/box/actionfigure/PopulateContents()
	for(var/i in 1 to 4)
		var/randomFigure = pick(subtypesof(/obj/item/toy/figure))
		new randomFigure(src)

/obj/item/storage/box/mechfigures
	name = "box of mech figures"
	desc = "Новейший набор коллекционных фигурок роботов."
	icon_state = "box"

/obj/item/storage/box/mechfigures/PopulateContents()
	for(var/i in 1 to 4)
		var/randomFigure = pick(subtypesof(/obj/item/toy/mecha))
		new randomFigure(src)

/obj/item/storage/box/papersack
	name = "paper sack"
	desc = "Мешочек, аккуратно сделанный из бумаги."
	icon_state = "paperbag_None"
	item_state = "paperbag_None"
	resistance_flags = FLAMMABLE
	foldable = null
	/// A list of all available papersack reskins
	var/list/papersack_designs = list()

/obj/item/storage/box/papersack/Initialize(mapload)
	. = ..()
	papersack_designs = sort_list(list(
		"None" = image(icon = src.icon, icon_state = "paperbag_None"),
		"NanotrasenStandard" = image(icon = src.icon, icon_state = "paperbag_NanotrasenStandard"),
		"SyndiSnacks" = image(icon = src.icon, icon_state = "paperbag_SyndiSnacks"),
		"Heart" = image(icon = src.icon, icon_state = "paperbag_Heart"),
		"SmileyFace" = image(icon = src.icon, icon_state = "paperbag_SmileyFace")
		))

/obj/item/storage/box/papersack/update_icon_state()
	if(contents.len == 0)
		icon_state = "[item_state]"
	else
		icon_state = "[item_state]_closed"


/obj/item/storage/box/papersack/attackby(obj/item/W, mob/user, params)
	if(istype(W, /obj/item/pen))
		var/choice = show_radial_menu(user, src , papersack_designs, custom_check = CALLBACK(src, PROC_REF(check_menu), user, W), radius = 36, require_near = TRUE)
		if(!choice)
			return FALSE
		if(icon_state == "paperbag_[choice]")
			return FALSE
		switch(choice)
			if("None")
				desc = "Мешочек, аккуратно сделанный из бумаги."
			if("NanotrasenStandard")
				desc = "Стандартный бумажный пакет для обеда НаноТрейзен для преданных сотрудников, которые всегда в пути."
			if("SyndiSnacks")
				desc = "Дизайн этого бумажного пакета является остатком пресловутой программы SyndieSnacks."
			if("Heart")
				desc = "Бумажный пакет с выгравированным на боку сердечком."
			if("SmileyFace")
				desc = "Бумажный пакет с выгравированной на боку грубой улыбкой."
			else
				return FALSE
		to_chat(user, "<span class='notice'>You make some modifications to [src] using your pen.</span>")
		icon_state = "paperbag_[choice]"
		item_state = "paperbag_[choice]"
		return FALSE
	else if(W.get_sharpness())
		if(!contents.len)
			if(item_state == "paperbag_None")
				user.show_message("<span class='notice'>You cut eyeholes into [src].</span>", MSG_VISUAL)
				new /obj/item/clothing/head/papersack(user.loc)
				qdel(src)
				return FALSE
			else if(item_state == "paperbag_SmileyFace")
				user.show_message("<span class='notice'>You cut eyeholes into [src] and modify the design.</span>", MSG_VISUAL)
				new /obj/item/clothing/head/papersack/smiley(user.loc)
				qdel(src)
				return FALSE
	return ..()

/**
  * check_menu: Checks if we are allowed to interact with a radial menu
  *
  * Arguments:
  * * user The mob interacting with a menu
  * * P The pen used to interact with a menu
  */
/obj/item/storage/box/papersack/proc/check_menu(mob/user, obj/item/pen/P)
	if(!istype(user))
		return FALSE
	if(user.incapacitated())
		return FALSE
	if(contents.len)
		to_chat(user, "<span class='warning'>You can't modify [src] with items still inside!</span>")
		return FALSE
	if(!P || !user.is_holding(P))
		to_chat(user, "<span class='warning'>You need a pen to modify [src]!</span>")
		return FALSE
	return TRUE

/obj/item/storage/box/ingredients //This box is for the randomly chosen version the chef spawns with, it shouldn't actually exist.
	name = "ingredients box"
	illustration = "fruit"
	var/theme_name

/obj/item/storage/box/ingredients/Initialize(mapload)
	. = ..()
	if(theme_name)
		name = "[name] ([theme_name])"
		desc = "Коробка с дополнительными ингредиентами для начинающего шеф-повара. Тема коробки — «[theme_name]»."
		item_state = "syringe_kit"

/obj/item/storage/box/ingredients/wildcard
	theme_name = "wildcard"

/obj/item/storage/box/ingredients/wildcard/PopulateContents()
	for(var/i in 1 to 7)
		var/randomFood = pick(/obj/item/reagent_containers/food/snacks/grown/chili,
							/obj/item/reagent_containers/food/snacks/grown/tomato,
							/obj/item/reagent_containers/food/snacks/grown/carrot,
							/obj/item/reagent_containers/food/snacks/grown/potato,
							/obj/item/reagent_containers/food/snacks/grown/potato/sweet,
							/obj/item/reagent_containers/food/snacks/grown/apple,
							/obj/item/reagent_containers/food/snacks/chocolatebar,
							/obj/item/reagent_containers/food/snacks/grown/cherries,
							/obj/item/reagent_containers/food/snacks/grown/berries,
							/obj/item/reagent_containers/food/snacks/grown/banana,
							/obj/item/reagent_containers/food/snacks/grown/cabbage,
							/obj/item/reagent_containers/food/snacks/grown/soybeans,
							/obj/item/reagent_containers/food/snacks/grown/corn,
							/obj/item/reagent_containers/food/snacks/grown/mushroom/plumphelmet,
							/obj/item/reagent_containers/food/snacks/grown/mushroom/chanterelle,
							/obj/item/reagent_containers/food/snacks/meatball,
							/obj/item/reagent_containers/food/snacks/grown/citrus/orange,
							/obj/item/reagent_containers/food/snacks/grown/citrus/lemon,
							/obj/item/reagent_containers/food/snacks/grown/citrus/lime,
							/obj/item/reagent_containers/food/snacks/grown/bluecherries,
							/obj/item/reagent_containers/food/snacks/grown/cocoapod,
							/obj/item/reagent_containers/food/snacks/grown/vanillapod,
							/obj/item/reagent_containers/food/snacks/grown/grapes,
							/obj/item/reagent_containers/food/snacks/grown/strawberry,
							/obj/item/reagent_containers/food/snacks/grown/whitebeet,
							/obj/item/reagent_containers/food/snacks/meat/slab/bear,
							/obj/item/reagent_containers/food/snacks/meat/slab/spider,
							/obj/item/reagent_containers/food/snacks/spidereggs,
							/obj/item/reagent_containers/food/snacks/carpmeat,
							/obj/item/reagent_containers/food/snacks/meat/slab/xeno,
							/obj/item/reagent_containers/food/snacks/meat/slab/corgi,
							/obj/item/reagent_containers/food/snacks/grown/oat,
							/obj/item/reagent_containers/food/snacks/grown/wheat,
							/obj/item/reagent_containers/honeycomb,
							/obj/item/reagent_containers/food/snacks/grown/watermelon,
							/obj/item/reagent_containers/food/snacks/grown/melon, // BLUEMOON ADD
							/obj/item/reagent_containers/food/snacks/grown/onion,
							/obj/item/reagent_containers/food/snacks/grown/peach,
							/obj/item/reagent_containers/food/snacks/grown/peanut,
							/obj/item/reagent_containers/food/snacks/grown/pineapple,
							/obj/item/reagent_containers/food/snacks/grown/pumpkin,
							/obj/item/reagent_containers/food/snacks/meat/rawcrab,
							/obj/item/reagent_containers/food/snacks/meat/slab/goliath,
							/obj/item/reagent_containers/food/snacks/meat/slab/chicken,
							/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/slime,
							/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/golem,
							/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/lizard,
							/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/skeleton,
							/obj/item/reagent_containers/food/snacks/egg,
							/obj/item/reagent_containers/food/snacks/grown/eggplant)
		new randomFood(src)

/obj/item/storage/box/ingredients/fiesta
	theme_name = "fiesta"

/obj/item/storage/box/ingredients/fiesta/PopulateContents()
	new /obj/item/reagent_containers/food/snacks/tortilla(src)
	for(var/i in 1 to 2)
		new /obj/item/reagent_containers/food/snacks/grown/corn(src)
		new /obj/item/reagent_containers/food/snacks/grown/soybeans(src)
		new /obj/item/reagent_containers/food/snacks/grown/chili(src)

/obj/item/storage/box/ingredients/italian
	theme_name = "italian"

/obj/item/storage/box/ingredients/italian/PopulateContents()
	for(var/i in 1 to 3)
		new /obj/item/reagent_containers/food/snacks/grown/tomato(src)
		new /obj/item/reagent_containers/food/snacks/meatball(src)
	new /obj/item/reagent_containers/food/drinks/bottle/wine(src)

/obj/item/storage/box/ingredients/vegetarian
	theme_name = "vegetarian"

/obj/item/storage/box/ingredients/vegetarian/PopulateContents()
	for(var/i in 1 to 2)
		new /obj/item/reagent_containers/food/snacks/grown/carrot(src)
	new /obj/item/reagent_containers/food/snacks/grown/eggplant(src)
	new /obj/item/reagent_containers/food/snacks/grown/potato(src)
	new /obj/item/reagent_containers/food/snacks/grown/apple(src)
	new /obj/item/reagent_containers/food/snacks/grown/corn(src)
	new /obj/item/reagent_containers/food/snacks/grown/tomato(src)

/obj/item/storage/box/ingredients/american
	theme_name = "american"

/obj/item/storage/box/ingredients/american/PopulateContents()
	for(var/i in 1 to 2)
		new /obj/item/reagent_containers/food/snacks/grown/potato(src)
		new /obj/item/reagent_containers/food/snacks/grown/tomato(src)
		new /obj/item/reagent_containers/food/snacks/grown/corn(src)
	new /obj/item/reagent_containers/food/snacks/meatball(src)

/obj/item/storage/box/ingredients/fruity
	theme_name = "fruity"

/obj/item/storage/box/ingredients/fruity/PopulateContents()
	for(var/i in 1 to 2)
		new /obj/item/reagent_containers/food/snacks/grown/apple(src)
		new /obj/item/reagent_containers/food/snacks/grown/citrus/orange(src)
	new /obj/item/reagent_containers/food/snacks/grown/citrus/lemon(src)
	new /obj/item/reagent_containers/food/snacks/grown/citrus/lime(src)
	new /obj/item/reagent_containers/food/snacks/grown/watermelon(src)
	new /obj/item/reagent_containers/food/snacks/grown/melon(src)

/obj/item/storage/box/ingredients/sweets
	theme_name = "sweets"

/obj/item/storage/box/ingredients/sweets/PopulateContents()
	for(var/i in 1 to 2)
		new /obj/item/reagent_containers/food/snacks/grown/cherries(src)
		new /obj/item/reagent_containers/food/snacks/grown/banana(src)
	new /obj/item/reagent_containers/food/snacks/chocolatebar(src)
	new /obj/item/reagent_containers/food/snacks/grown/cocoapod(src)
	new /obj/item/reagent_containers/food/snacks/grown/apple(src)

/obj/item/storage/box/ingredients/delights
	theme_name = "delights"

/obj/item/storage/box/ingredients/delights/PopulateContents()
	for(var/i in 1 to 2)
		new /obj/item/reagent_containers/food/snacks/grown/potato/sweet(src)
		new /obj/item/reagent_containers/food/snacks/grown/bluecherries(src)
	new /obj/item/reagent_containers/food/snacks/grown/vanillapod(src)
	new /obj/item/reagent_containers/food/snacks/grown/cocoapod(src)
	new /obj/item/reagent_containers/food/snacks/grown/berries(src)

/obj/item/storage/box/ingredients/grains
	theme_name = "grains"

/obj/item/storage/box/ingredients/grains/PopulateContents()
	for(var/i in 1 to 3)
		new /obj/item/reagent_containers/food/snacks/grown/oat(src)
	new /obj/item/reagent_containers/food/snacks/grown/wheat(src)
	new /obj/item/reagent_containers/food/snacks/grown/cocoapod(src)
	new /obj/item/reagent_containers/honeycomb(src)
	new /obj/item/seeds/poppy(src)

/obj/item/storage/box/ingredients/carnivore
	theme_name = "carnivore"

/obj/item/storage/box/ingredients/carnivore/PopulateContents()
	new /obj/item/reagent_containers/food/snacks/meat/slab/bear(src)
	new /obj/item/reagent_containers/food/snacks/meat/slab/spider(src)
	new /obj/item/reagent_containers/food/snacks/spidereggs(src)
	new /obj/item/reagent_containers/food/snacks/carpmeat(src)
	new /obj/item/reagent_containers/food/snacks/meat/slab/xeno(src)
	new /obj/item/reagent_containers/food/snacks/meat/slab/corgi(src)
	new /obj/item/reagent_containers/food/snacks/meatball(src)

/obj/item/storage/box/ingredients/exotic
	theme_name = "exotic"

/obj/item/storage/box/ingredients/exotic/PopulateContents()
	for(var/i in 1 to 2)
		new /obj/item/reagent_containers/food/snacks/carpmeat(src)
		new /obj/item/reagent_containers/food/snacks/grown/soybeans(src)
		new /obj/item/reagent_containers/food/snacks/grown/cabbage(src)
	new /obj/item/reagent_containers/food/snacks/grown/chili(src)

/obj/item/storage/box/ingredients/sushi
	theme_name = "sushi"

/obj/item/storage/box/ingredients/sushi/PopulateContents()
	for(var/i in 1 to 3)
		new /obj/item/reagent_containers/food/snacks/sea_weed(src)
		new /obj/item/reagent_containers/food/snacks/carpmeat(src)
	new /obj/item/reagent_containers/food/snacks/meat/rawcrab(src)

/obj/item/storage/box/gum
	name = "bubblegum packet"
	desc = "Упаковка, судя по всему, полностью на японском языке. Вы не можете разобрать ни единого слова."
	icon = 'icons/obj/storage/gum.dmi'
	icon_state = "bubblegum_generic"
	w_class = WEIGHT_CLASS_TINY
	illustration = null
	foldable = null
	custom_price = PAYCHECK_MEDIUM

/obj/item/storage/box/gum/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.can_hold = typecacheof(list(/obj/item/reagent_containers/food/snacks/bubblegum))
	STR.max_items = 4

/obj/item/storage/box/gum/PopulateContents()
	for(var/i in 1 to 4)
		new/obj/item/reagent_containers/food/snacks/bubblegum(src)

/obj/item/storage/box/gum/nicotine
	name = "nicotine gum packet"
	desc = "Разработан, чтобы помочь одновременно справиться с никотиновой зависимостью и оральной фиксацией, не разрушая при этом легкие. Со вкусом мяты!"
	icon_state = "bubblegum_nicotine"
	custom_premium_price = PAYCHECK_MEDIUM * 1.5

/obj/item/storage/box/gum/nicotine/PopulateContents()
	for(var/i in 1 to 4)
		new/obj/item/reagent_containers/food/snacks/bubblegum/nicotine(src)

/obj/item/storage/box/gum/happiness
	name = "HP+ gum packet"
	desc = "На вид самодельная упаковка со странным запахом. У него странный рисунок улыбающегося лица, высунувшего язык."
	icon_state = "bubblegum_happiness"
	custom_price = PAYCHECK_COMMAND * 3
	custom_premium_price = PAYCHECK_COMMAND * 3

/obj/item/storage/box/gum/happiness/Initialize(mapload)
	. = ..()
	if (prob(25))
		desc += " Вы можете едва различить, что когда-то на нем было написано слово «Гемопагоприл»."

/obj/item/storage/box/gum/happiness/PopulateContents()
	for(var/i in 1 to 4)
		new/obj/item/reagent_containers/food/snacks/bubblegum/happiness(src)

/obj/item/storage/box/gum/bubblegum
	name = "bubblegum gum packet"
	desc = "Упаковка, судя по всему, полностью в Demonic. Вы чувствуете, что даже открыть это было бы грехом."
	icon_state = "bubblegum_bubblegum"

/obj/item/storage/box/gum/bubblegum/PopulateContents()
	for(var/i in 1 to 4)
		new/obj/item/reagent_containers/food/snacks/bubblegum/bubblegum(src)

/obj/item/storage/box/emptysandbags
	name = "box of empty sandbags"

/obj/item/storage/box/emptysandbags/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/emptysandbag(src)

/obj/item/storage/box/rndboards
	name = "\proper the liberator's legacy"
	desc = "Коробка с подарком для достойных големов."

/obj/item/storage/box/rndboards/PopulateContents()
	new /obj/item/circuitboard/machine/protolathe(src)
	new /obj/item/circuitboard/machine/destructive_analyzer(src)
	new /obj/item/circuitboard/machine/circuit_imprinter/hacked(src)
	new /obj/item/circuitboard/computer/rdconsole(src)
	new /obj/item/circuitboard/machine/mechfab/emagged(src)

/obj/item/storage/box/silver_sulf
	name = "box of silver sulfadiazine patches"
	desc = "Содержит пластыри, используемые для лечения ожогов."

/obj/item/storage/box/silver_sulf/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/reagent_containers/pill/patch/silver_sulf(src)

/obj/item/storage/box/fountainpens
	name = "box of fountain pens"

/obj/item/storage/box/fountainpens/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/pen/fountain(src)

/obj/item/storage/box/holy_grenades
	name = "box of holy hand grenades"
	desc = "Содержит несколько гранат, используемых для быстрого устранения ереси."
	illustration = "flashbang"

/obj/item/storage/box/holy_grenades/PopulateContents()
	for(var/i in 1 to 7)
		new/obj/item/grenade/chem_grenade/holy(src)

/obj/item/storage/box/stockparts/basic //for ruins where it's a bad idea to give access to an autolathe/protolathe, but still want to make stock parts accessible
	name = "box of stock parts"
	desc = "Содержит различные базовые детали."

/obj/item/storage/box/stockparts/basic/PopulateContents()
	new /obj/item/stock_parts/capacitor(src)
	new /obj/item/stock_parts/capacitor(src)
	new /obj/item/stock_parts/capacitor(src)
	new /obj/item/stock_parts/scanning_module(src)
	new /obj/item/stock_parts/scanning_module(src)
	new /obj/item/stock_parts/scanning_module(src)
	new /obj/item/stock_parts/manipulator(src)
	new /obj/item/stock_parts/manipulator(src)
	new /obj/item/stock_parts/manipulator(src)
	new /obj/item/stock_parts/micro_laser(src)
	new /obj/item/stock_parts/micro_laser(src)
	new /obj/item/stock_parts/micro_laser(src)
	new /obj/item/stock_parts/matter_bin(src)
	new /obj/item/stock_parts/matter_bin(src)
	new /obj/item/stock_parts/matter_bin(src)

/obj/item/storage/box/stockparts/deluxe
	name = "box of deluxe stock parts"
	desc = "Содержит множество роскошных стандартных деталей."
	icon_state = "syndiebox"

/obj/item/storage/box/stockparts/deluxe/PopulateContents()
	new /obj/item/stock_parts/capacitor/quadratic(src)
	new /obj/item/stock_parts/capacitor/quadratic(src)
	new /obj/item/stock_parts/capacitor/quadratic(src)
	new /obj/item/stock_parts/scanning_module/triphasic(src)
	new /obj/item/stock_parts/scanning_module/triphasic(src)
	new /obj/item/stock_parts/scanning_module/triphasic(src)
	new /obj/item/stock_parts/manipulator/femto(src)
	new /obj/item/stock_parts/manipulator/femto(src)
	new /obj/item/stock_parts/manipulator/femto(src)
	new /obj/item/stock_parts/micro_laser/quadultra(src)
	new /obj/item/stock_parts/micro_laser/quadultra(src)
	new /obj/item/stock_parts/micro_laser/quadultra(src)
	new /obj/item/stock_parts/matter_bin/bluespace(src)
	new /obj/item/stock_parts/matter_bin/bluespace(src)
	new /obj/item/stock_parts/matter_bin/bluespace(src)

//Colored boxes.
/obj/item/storage/box/green
	icon_state = "box_green"
	illustration = null

/obj/item/storage/box/blue
	icon_state = "box_blue"
	illustration = null

/obj/item/storage/box/purple
	icon_state = "box_purple"
	illustration = null

/obj/item/storage/box/red
	icon_state = "box_red"
	illustration = null

/obj/item/storage/box/yellow
	icon_state = "box_yellow"
	illustration = null

/obj/item/storage/box/brown
	icon_state = "box_brown"
	illustration = null

/obj/item/storage/box/pink
	icon_state = "box_pink"
	illustration = null

/obj/item/storage/box/emergencytank
	name = "emergency oxygen tank box"
	desc = "Ящик с аварийными кислородными баллонами."
	illustration = "emergencytank"

/obj/item/storage/box/emergencytank/PopulateContents()
	..()
	for(var/i in 1 to 7)
		new /obj/item/tank/internals/emergency_oxygen(src) //in case anyone ever wants to do anything with spawning them, apart from crafting the box

/obj/item/storage/box/engitank
	name = "extended-capacity emergency oxygen tank box"
	desc = "Ящик с аварийными кислородными баллонами увеличенной вместимости."
	illustration = "extendedtank"

/obj/item/storage/box/engitank/PopulateContents()
	..()
	for(var/i in 1 to 7)
		new /obj/item/tank/internals/emergency_oxygen/engi(src) //in case anyone ever wants to do anything with spawning them, apart from crafting the box

/obj/item/storage/box/mre //base MRE type.
	name = "Nanotrasen MRE Ration Kit Menu 0"
	desc = "Пакет с едой подвешен в устаревшем блюспейс-кармане, который прослужит века. Если вам повезет, вы даже сможете насладиться едой, не получив пищевого отравления."
	icon_state = "mre"
	illustration = null
	var/can_expire = TRUE
	var/spawner_chance = 2
	var/expiration_date
	var/expiration_date_min = 2300
	var/expiration_date_max = 2700

/obj/item/storage/box/mre/Initialize(mapload)
	. = ..()
	if(can_expire)
		expiration_date = rand(expiration_date_min, expiration_date_max)
		desc += "\n<span_clas='notice'>На нем указан срок годности. Там написано: [expiration_date]</span>."
		var/spess_current_year = GLOB.year_integer
		if(expiration_date < spess_current_year)
			var/gross_risk = min(round(spess_current_year - expiration_date * 0.1), 1)
			var/toxic_risk = min(round(spess_current_year - expiration_date * 0.01), 1)
			for(var/obj/item/reagent_containers/food/snacks/S in contents)
				if(prob(gross_risk))
					S.foodtype |= GROSS
				if(prob(toxic_risk))
					S.foodtype |= TOXIC

/obj/item/storage/box/mre/menu1
	name = "\improper Nanotrasen MRE Ration Kit Menu 1"

/obj/item/storage/box/mre/menu1/safe
	desc = "Пакет с едой, подвешенный в блюспейс-кармане, способен прослужить до скончания веков."
	spawner_chance = 0
	can_expire = FALSE

/obj/item/storage/box/mre/menu1/PopulateContents()
	new /obj/item/reagent_containers/food/snacks/breadslice/plain(src)
	new /obj/item/reagent_containers/food/snacks/breadslice/creamcheese(src)
	new /obj/item/reagent_containers/food/condiment/pack/ketchup(src)
	new /obj/item/reagent_containers/food/snacks/chocolatebar(src)
	new /obj/item/tank/internals/emergency_oxygen/engi(src)

/obj/item/storage/box/mre/menu2
	name = "\improper Nanotrasen MRE Ration Kit Menu 2"

/obj/item/storage/box/mre/menu2/safe
	spawner_chance = 0
	desc = "Пакет с едой, подвешенный в блюспейс-кармане, способен прослужить до скончания веков."
	can_expire = FALSE

/obj/item/storage/box/mre/menu2/PopulateContents()
	new /obj/item/reagent_containers/food/snacks/omelette(src)
	new /obj/item/reagent_containers/food/snacks/meat/cutlet/plain(src)
	new /obj/item/reagent_containers/food/snacks/fries(src)
	new /obj/item/reagent_containers/food/snacks/chocolatebar(src)
	new /obj/item/tank/internals/emergency_oxygen/engi(src)

/obj/item/storage/box/mre/menu3
	name = "\improper Nanotrasen MRE Ration Kit Menu 3"
	desc = "Святой Грааль MRE. Этот предмет содержит легендарную пиццу MRE, острые начос и образец растворимого кофе типа 2. Любой сотрудник NT, которому посчастливилось заполучить один из них, действительно счастлив."
	icon_state = "menu3"
	can_expire = FALSE //always fresh, never expired.
	spawner_chance = 1

/obj/item/storage/box/mre/menu3/PopulateContents()
	new /obj/item/reagent_containers/food/snacks/pizzaslice/pepperoni(src)
	new /obj/item/reagent_containers/food/snacks/breadslice/plain(src)
	new /obj/item/reagent_containers/food/snacks/cubannachos(src)
	new /obj/item/reagent_containers/food/snacks/grown/chili(src)
	new /obj/item/reagent_containers/food/drinks/coffee/type2(src)
	new /obj/item/tank/internals/emergency_oxygen/engi(src)

/obj/item/storage/box/mre/menu4
	name = "\improper Nanotrasen MRE Ration Kit Menu 4"

/obj/item/storage/box/mre/menu4/safe
	spawner_chance = 0
	desc = "Пакет с едой, подвешенный в блюспейс-кармане, способен прослужить до скончания веков."
	can_expire = FALSE

/obj/item/storage/box/mre/menu4/PopulateContents()
	if(prob(66))
		new /obj/item/reagent_containers/food/snacks/salad/boiledrice(src)
	else
		new /obj/item/reagent_containers/food/snacks/salad/ricebowl(src)
	new /obj/item/reagent_containers/food/snacks/burger/tofu(src)
	new /obj/item/reagent_containers/food/snacks/salad/fruit(src)
	new /obj/item/reagent_containers/food/snacks/cracker(src)
	new /obj/item/tank/internals/emergency_oxygen/engi(src)

/obj/item/storage/box/mre/random_safe
	name = "\improper Nanotrasen MRE Ration Kit"
	desc = "Упаковка с едой в блюспейс-кармане. При выдаче подбирается случайное меню из линейки NT (1–4)."
	icon_state = "mre"
	illustration = null
	can_expire = FALSE

/// Не заменяем себя через qdel — иначе лодаут/спавн через `new path` без loc даёт QDELETED и предмет пропадает.
/obj/item/storage/box/mre/random_safe/PopulateContents()
	var/static/list/ration_types = list(
		/obj/item/storage/box/mre/menu1/safe,
		/obj/item/storage/box/mre/menu2/safe,
		/obj/item/storage/box/mre/menu3,
		/obj/item/storage/box/mre/menu4/safe,
	)
	var/picked = pick(ration_types)
	var/obj/item/storage/box/mre/phantom = new picked(null)
	name = phantom.name
	desc = phantom.desc
	icon_state = phantom.icon_state
	for(var/obj/item/I in phantom.contents)
		I.forceMove(src)
	qdel(phantom)

//Where do I put this?
/obj/item/secbat
	name = "Secbat box"
	desc = "Внутри находится секбат для использования правоохранительными органами."
	icon = 'icons/obj/storage.dmi'
	icon_state = "box"
	item_state = "syringe_kit"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'

/obj/item/secbat/attack_self(mob/user)
	new /mob/living/simple_animal/hostile/retaliate/bat/secbat(user.loc)
	to_chat(user, "<span class='notice'>You open the box, releasing the secbat!</span>")
	var/obj/item/stack/sheet/cardboard/I = new(user.drop_location())
	qdel(src)
	user.put_in_hands(I)

/obj/item/storage/box/marshmallow
	name = "box of marshmallows"
	desc = "Коробка зефира."
	illustration = "marshmallow"
	custom_premium_price = PRICE_BELOW_NORMAL

/obj/item/storage/box/marshmallow/PopulateContents()
	for (var/i in 1 to 5)
		new /obj/item/reagent_containers/food/snacks/marshmallow(src)

/obj/item/storage/box/material/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_w_class = MAX_WEIGHT_CLASS_BACKPACK
	STR.storage_flags = STORAGE_FLAGS_LEGACY
	STR.max_volume = STORAGE_VOLUME_BAG_OF_HOLDING_DEBUG
	STR.max_items = 20

/obj/item/storage/box/material/PopulateContents() 	//less uranium because radioactive
	var/static/items_inside = list(
		/obj/item/stack/sheet/metal/fifty=1,\
		/obj/item/stack/sheet/glass/fifty=1,\
		/obj/item/stack/sheet/rglass=50,\
		/obj/item/stack/sheet/plasmaglass=50,\
		/obj/item/stack/sheet/titaniumglass=50,\
		/obj/item/stack/sheet/plastitaniumglass=50,\
		/obj/item/stack/sheet/plasteel=50,\
		/obj/item/stack/sheet/mineral/plastitanium=50,\
		/obj/item/stack/sheet/mineral/titanium=50,\
		/obj/item/stack/sheet/mineral/gold=50,\
		/obj/item/stack/sheet/mineral/silver=50,\
		/obj/item/stack/sheet/mineral/plasma=50,\
		/obj/item/stack/sheet/mineral/uranium=50,\
		/obj/item/stack/sheet/mineral/diamond=50,\
		/obj/item/stack/sheet/bluespace_crystal=50,\
		/obj/item/stack/sheet/mineral/bananium=50,\
		/obj/item/stack/sheet/mineral/wood=50,\
		/obj/item/stack/sheet/plastic/fifty=1,\
		/obj/item/stack/sheet/runed_metal/fifty=1
		)
	generate_items_inside(items_inside, src)

/obj/item/storage/box/debugtools
	name = "box of debug tools"
	icon_state = "syndiebox"

/obj/item/storage/box/debugtools/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_w_class = MAX_WEIGHT_CLASS_BACKPACK
	STR.storage_flags = STORAGE_FLAGS_LEGACY
	STR.max_volume = STORAGE_VOLUME_BAG_OF_HOLDING_DEBUG
	STR.max_items = 26
	STR.allow_big_nesting = TRUE

/obj/item/storage/box/debugtools/PopulateContents()
	var/static/list/items_inside = list(
		/obj/item/flashlight/emp/debug,
		/obj/item/modular_computer/pda,
		/obj/item/modular_computer/tablet/preset/advanced,
		/obj/item/geiger_counter,
		/obj/item/construction/rcd/combat/admin,
		/obj/item/pipe_dispenser/bluespace,
		/obj/item/card/emag/bluespace,
		/obj/item/healthanalyzer/advanced,
		/obj/item/disk/tech_disk/debug,
		/obj/item/uplink/debug,
		/obj/item/uplink/nuclear/debug,
		/obj/item/storage/box/beakers/bluespace,
		/obj/item/storage/box/beakers/variety,
		/obj/item/storage/box/material,
		/obj/item/storage/belt/medical/surgery_belt_adv,
		/obj/item/debug/omnitool,
		/obj/item/door_remote/omni,
		/obj/item/debug/eraser,
		)
	generate_items_inside(items_inside, src)

/obj/item/storage/box/beakers/variety
	name = "beaker variety box"

/obj/item/storage/box/beakers/variety/PopulateContents()
	new /obj/item/reagent_containers/glass/beaker(src)
	new /obj/item/reagent_containers/glass/beaker/large(src)
	new /obj/item/reagent_containers/glass/beaker/plastic(src)
	new /obj/item/reagent_containers/glass/beaker/meta(src)
	new /obj/item/reagent_containers/glass/beaker/noreact(src)
	new /obj/item/reagent_containers/glass/beaker/bluespace(src)

/obj/item/storage/box/strange_seeds_5pack

/obj/item/storage/box/strange_seeds_5pack/PopulateContents()
	for(var/i in 1 to 5)
		new /obj/item/seeds/random(src)

/obj/item/storage/box/shipping
	name = "box of shipping supplies"
	desc = "Содержит несколько сканеров и этикетировщиков для отправки вещей. Оберточная бумага в комплект не входит."
	illustration = "shipping"

/obj/item/storage/box/shipping/PopulateContents()
	var/static/items_inside = list(
		/obj/item/dest_tagger=1,\
		/obj/item/sales_tagger=1,\
		/obj/item/export_scanner=1,\
		/obj/item/stack/packageWrap/small=2,\
		/obj/item/stack/wrapping_paper/small=1
		)
	generate_items_inside(items_inside,src)

/obj/item/storage/box/fireworks
	name = "box of fireworks"
	desc = "Содержит ассортимент фейерверков."
	illustration = "sparkler"

/obj/item/storage/box/fireworks/PopulateContents()
	for(var/i in 1 to 3)
		new/obj/item/sparkler(src)
		new/obj/item/grenade/firecracker(src)
	new /obj/item/toy/snappop(src)

/obj/item/storage/box/fireworks/dangerous
	desc = "На этой коробке есть небольшая этикетка, на которой указано, что она принадлежит Мародерам Горлекса. Содержит ассортимент фейерверков \"\"."

/obj/item/storage/box/fireworks/dangerous/PopulateContents()
	for(var/i in 1 to 3)
		new/obj/item/sparkler(src)
		new/obj/item/grenade/firecracker(src)
	if(prob(20))
		new /obj/item/grenade/frag(src)
	else
		new /obj/item/toy/snappop(src)

/obj/item/storage/box/coffeepack
	name = "Arabica Beans"
	desc = "Пачка свежих, сухих зёрен кофе-арабики. Собранных и упакованных фирмой Waffle Corp с учётом этических норм."
	icon_state = "arabica_beans"
	illustration = null
	icon = 'modular_bluemoon/icons/obj/food/containers.dmi'
	var/beantype = /obj/item/reagent_containers/food/snacks/grown/coffee

/obj/item/storage/box/coffeepack/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 14
	STR.can_hold = typecacheof(list(/obj/item/reagent_containers/food/snacks/grown/coffee))

/obj/item/storage/box/coffeepack/PopulateContents()
	for(var/i in 1 to 14)
		var/obj/item/reagent_containers/food/snacks/grown/coffee/bean = new beantype(src)
		SEND_SIGNAL(bean, COMSIG_ITEM_DRIED)

/obj/item/storage/box/coffeepack/robusta
	name = "Robusta Beans"
	desc = "Пачка свежих, сухих зёрен кофе-робасты. Собранных и упакованных фирмой Waffle Corp с учётом этических норм."
	icon = 'modular_bluemoon/icons/obj/food/containers.dmi'
	icon_state = "robusta_beans"
	beantype = /obj/item/reagent_containers/food/snacks/grown/coffee/robusta

//BLUEMOON ADD

/obj/item/storage/box/acrador_kit
	name = "Acrador kit"
	desc = "Содержит полный комплект оборудования Acrador."
	icon_state = "box"

/obj/item/storage/box/acrador_kit/PopulateContents()
	new /obj/item/modkit/rshield_kit(src)
	new /obj/item/modkit/anstrum_kit(src)
	new /obj/item/modkit/rs14_kit(src)
	new /obj/item/modkit/cmg_kit(src)
	new /obj/item/modkit/tonfa_kit(src)
	new /obj/item/modkit/rs9(src)

/obj/item/storage/box/forensic_cards
	name = "fingerprint card box"
	desc = "Коробка с чистыми картами отпечатков пальцев для судебно-медицинской экспертизы."
	icon_state = "box"

/obj/item/storage/box/forensic_cards/PopulateContents()
	for(var/i in 1 to 7)
		new /obj/item/forensic_card(src)

//BLUEMOON ADD END
