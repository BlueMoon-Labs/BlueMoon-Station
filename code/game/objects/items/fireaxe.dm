/*
 * Fireaxe
 */
/obj/item/fireaxe  // DEM AXES MAN, marker -Agouri
	icon_state = "fireaxe0"
	lefthand_file = 'icons/mob/inhands/weapons/axes_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/axes_righthand.dmi'
	name = "fire axe"
	desc = "Воистину, оружие безумца. Кому придет в голову тушить огонь топором?"
	force = 5
	throwforce = 15
	armour_penetration = MELEE_AP_ANTAGONIST
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	attack_verb = list("attacked", "chopped", "cleaved", "torn", "cut")
	hitsound = 'sound/weapons/bladeslice.ogg'
	sharpness = SHARP_EDGED
	max_integrity = 200
	armor_type = /datum/armor/fireproof_tools_and_weapons
	resistance_flags = FIRE_PROOF
	wound_bonus = 7
	bare_wound_bonus = 12
	tool_behaviour = TOOL_CROWBAR
	can_force_powered = TRUE
	usesound = 'sound/items/crowbar.ogg'
	var/wielded = FALSE // track wielded status on item

/obj/item/fireaxe/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_TWOHANDED_WIELD, PROC_REF(on_wield))
	RegisterSignal(src, COMSIG_TWOHANDED_UNWIELD, PROC_REF(on_unwield))

/obj/item/fireaxe/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/butchering, 100, 80, 0 , hitsound) //axes are not known for being precision butchering tools
	AddComponent(/datum/component/two_handed, force_unwielded=5, force_wielded=28, icon_wielded="fireaxe1")

/// triggered on wield of two handed item
/obj/item/fireaxe/proc/on_wield(obj/item/source, mob/user)
	wielded = TRUE

/// triggered on unwield of two handed item
/obj/item/fireaxe/proc/on_unwield(obj/item/source, mob/user)
	wielded = FALSE

/* Check modular_bluemoon\code\game\objects\items\energy_axe.dm
/obj/item/fireaxe/update_icon_state()
	icon_state = "fireaxe0"
*/

/obj/item/fireaxe/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] axes себя from head to toe! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	return (BRUTELOSS)

/obj/item/fireaxe/afterattack(atom/A, mob/living/user, proximity)
	. = ..()
	if(!proximity || !wielded || IS_STAMCRIT(user))
		return
	if(istype(A, /obj/structure/window)) //destroys windows and grilles in one hit (or more if it has a ton of health like plasmaglass)
		var/obj/structure/window/W = A
		W.take_damage(200, BRUTE, MELEE, 0)
	else if(istype(A, /obj/structure/grille))
		var/obj/structure/grille/G = A
		G.take_damage(40, BRUTE, MELEE, 0)

/*
 * Bone Axe
 */
/obj/item/fireaxe/boneaxe  // Blatant imitation of the fireaxe, but made out of bone.
	icon_state = "bone_axe0"
	name = "bone axe"
	desc = "Большой злобный топор, сделанный из нескольких заточенных костяных пластин и грубо связанных вместе. Сделано из монстров, путем убийства монстров, для убийства монстров."

/obj/item/fireaxe/boneaxe/update_icon_state()
	icon_state = "bone_axe0"

/obj/item/fireaxe/boneaxe/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded=5, force_wielded=23, icon_wielded="bone_axe1")

/obj/item/fireaxe/boneaxe/ShisHar  //An artifact of the Ashwalker tribe, one of a kind.
	icon_state = "bonemetal_axe0"
	name = "ShisHar"
	desc = "Этот топор, выкованный из глубин Лавалэнда, убивает только разумных существ."

/obj/item/fireaxe/boneaxe/ShisHar/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded=12, force_wielded=35, icon_wielded="bonemetal_axe1")

// Металл-водородный топор — мощнее пожарного, можно вешать на слот костюма Elder Atmosian (из WhiteMoon-station)
/obj/item/fireaxe/metal_h2_axe
	icon = 'icons/obj/weapons/fireaxe.dmi'
	icon_state = "metalh2_axe0"
	//В руках спрайт берётся по item_state, а его нет - значит по icon_state, и в общих
	//axes_*hand.dmi стейта metalh2_axe не было: топор был невидим на персонаже. Свои файлы,
	//чтобы не переписывать общий апстримный лист целиком.
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/metalh2_axe_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/metalh2_axe_righthand.dmi'
	name = "metal hydrogen fire axe"
	desc = "Монтировочный топор с очень острым лезвием из металлического водорода — прочнее и опаснее обычного пожарного. Удобно носить в слоте костюма Elder Atmosian, не занимая рюкзак."
	armour_penetration = MELEE_AP_EXCLUSIVE
	wound_bonus = 12
	bare_wound_bonus = 18
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BACK | ITEM_SLOT_SUITSTORE

/obj/item/fireaxe/metal_h2_axe/update_icon_state()
	icon_state = "metalh2_axe0"

/obj/item/fireaxe/metal_h2_axe/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded=8, force_wielded=38, icon_wielded="metalh2_axe1")

/obj/item/fireaxe/energized
	desc = "Кто-то, любящий огненные топоры, решил превратить его в мощное энергетическое оружие. Кажется чрезмерным."
	armour_penetration = MELEE_AP_EXCLUSIVE
	icon_state = "fireaxe_old0"
	icon = 'modular_bluemoon/icons/obj/items_and_weapons.dmi'
	var/charge = 90
	var/max_charge = 90

/obj/item/fireaxe/energized/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded=12, force_wielded=30, icon_wielded="fireaxe_old1")

/obj/item/fireaxe/energized/update_icon_state()
		icon_state = "fireaxe_old0"

/obj/item/fireaxe/energized/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/item/fireaxe/energized/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/fireaxe/energized/process()
	charge = min(charge + 1, max_charge)

/obj/item/fireaxe/energized/attack(mob/M, mob/user)
	. = ..()
	if(wielded && charge == max_charge)
		if(isliving(M))
			var/mob/living/target = M
			charge = 0
			playsound(loc, 'sound/magic/lightningbolt.ogg', 5, 1)
			user.visible_message("<span class='danger'>[user] slams the charged axe into [M.name] with all [user.p_their()] might!</span>")
			do_sparks(1, 1, src)
			target.DefaultCombatKnockdown(60)
			target.confused += 15
			var/atom/throw_target = get_edge_target_turf(M, get_dir(src, get_step_away(M, src)))
			M.throw_at(throw_target, 5, 1)

// boarding axe - оружие варлорда пиратов
/obj/item/fireaxe/boardingaxe
	name = "boarding axe"
	desc = "Огромный тесак, который при одном взгляде на него кажется бременем. Кажется, отлично справляется с уменьшением вдвое препятствий, таких как окна, шлюзы, баррикады и люди."
	icon_state = "boarding_axe0"
	throwforce = 25
	armour_penetration = MELEE_AP_EXCLUSIVE

/obj/item/fireaxe/boardingaxe/update_icon_state()
	icon_state = "boarding_axe0"

/obj/item/fireaxe/boardingaxe/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded=5, force_wielded=30, icon_wielded="boarding_axe1")
