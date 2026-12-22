/* Gifts and wrapping paper
 * Contains:
 *		Gifts
 *		Wrapping Paper
 */

/*
 * Gifts
 */

// Список предметов, которые не должны попадаться в подарках «что угодно»:
// служебные и отладочные вещи, антагонистическое снаряжение и слишком сильные предметы.
GLOBAL_LIST_INIT(gift_item_blacklist, typecacheof(list(
	/obj/effect,
	/obj/belly,
	/obj/mafia_game_board,
	/obj/docking_port,
	/obj/shapeshift_holder,
	/atom/movable/screen,
	// Отладочные предметы
	/obj/item/debug,
	/obj/item/uplink,
	/obj/item/card/id/debug,
	/obj/item/storage/box/debugtools,
	/obj/item/bitrunning_debug,
	/obj/item/gps/visible_debug,
	/obj/item/multitool/field_debug,
	/obj/item/clothing/glasses/debug,
	/obj/item/clothing/shoes/combat/debug,
	/obj/item/clothing/shoes/magboots/advance/debug,
	/obj/item/clothing/suit/armor/vest/darkcarapace/debug,
	/obj/item/mod/control/pre_equipped/debug,
	/obj/item/disk/tech_disk/debug,
	/obj/item/disk/surgery/debug,
	/obj/item/melee/bokken/debug,
	/obj/item/melee/smith/hammer/debug,
	/obj/item/coin/gold/debug,
	/obj/item/airlock_painter/decal/debug,
	/obj/item/clockwork/slab/debug,
	/obj/item/clockwork/replica_fabricator/scarab/debug,
	/obj/item/integrated_circuit_printer/debug,
	/obj/item/integrated_circuit_printer/debug_clone,
	/obj/item/gun/energy/beam_rifle/debug,
	/obj/item/gun/blastcannon/debug,
	/obj/item/gun/energy/taser/debug,
	/obj/item/gun/ballistic/rocketlauncher/security/debug,
	/obj/item/gun/magic/wand/death/debug,
	/obj/item/gun/magic/wand/dust/debug,
	/obj/item/gun/magic/wand/resurrection/debug,
	/obj/item/ammo_casing/energy/electrode/debug,
	/obj/item/storage/backpack/holding/duffel/debug,
	/obj/item/storage/belt/military/abductor/full/debug,
	/obj/item/borg/projectile_dampen/debug,
	/obj/item/flashlight/emp/debug,
	// Слишком сильные скафандры и броня
	/obj/item/clothing/suit/space/hardsuit/deathsquad,
	/obj/item/clothing/head/helmet/space/hardsuit/deathsquad,
	/obj/item/clothing/suit/space/hardsuit/teslapa,
	/obj/item/clothing/head/helmet/space/hardsuit/teslapahelmet,
	/obj/item/clothing/suit/space/hardsuit/ert,
	/obj/item/clothing/head/helmet/space/hardsuit/ert,
	/obj/item/clothing/suit/space/hardsuit/shielded/wizard,
	/obj/item/clothing/head/helmet/space/hardsuit/shielded/wizard,
	// Слишком сильное оружие
	/obj/item/melee/supermatter_sword,
	/obj/item/singularityhammer,
	/obj/item/mjollnir,
	/obj/item/gun/energy/laser/instakill,
	// Антагонистические и особо опасные вещи
	/obj/item/spellbook,
	/obj/item/tome,
	/obj/item/voodoo,
	/obj/item/warpwhistle,
	/obj/item/guardiancreator,
	/obj/item/antag_spawner,
	/obj/item/disk/nuclear,
	/obj/item/pinpointer/nuke,
	)))

GLOBAL_LIST_EMPTY(possible_gifts)

/obj/item/a_gift
	name = "gift"
	desc = "ПОДАРКИ!!!! ик!"
	icon = 'icons/obj/storage.dmi'
	icon_state = "giftdeliverypackage3"
	item_state = "gift"
	resistance_flags = FLAMMABLE

/obj/item/a_gift/New()
	..()
	pixel_x = rand(-10,10)
	pixel_y = rand(-10,10)
	icon_state = "giftdeliverypackage[rand(1,5)]"

/obj/item/a_gift/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] peeks inside [src] and cries themself to death! It looks like [user.ru_who()] [user.p_were()] on the naughty list...</span>")
	return (BRUTELOSS)

/obj/item/a_gift/attack_self(mob/M)
	if(M && M.mind && M.mind.special_role == "Santa")
		to_chat(M, "<span class='warning'>You're supposed to be spreading gifts, not opening them yourself!</span>")
		return

	var/gift_type = get_gift_type()

	qdel(src)
	var/obj/item/I = new gift_type(M)
	M.put_in_hands(I)
	I.add_fingerprint(M)

/obj/item/a_gift/proc/get_gift_type()
	var/gift_type_list = list(/obj/item/sord,
		/obj/item/storage/wallet,
		/obj/item/storage/photo_album,
		/obj/item/storage/box/snappops,
		/obj/item/storage/crayons,
		/obj/item/storage/backpack/holding,
		/obj/item/storage/belt/champion,
		/obj/item/soap/deluxe,
		/obj/item/pickaxe/diamond,
		/obj/item/pen/invisible,
		/obj/item/lipstick/random,
		/obj/item/grenade/smokebomb,
		/obj/item/grown/corncob,
		/obj/item/poster/random_contraband,
		/obj/item/poster/random_official,
		/obj/item/book/manual/wiki/barman_recipes,
		/obj/item/book/manual/chef_recipes,
		/obj/item/bikehorn,
		/obj/item/toy/beach_ball,
		/obj/item/toy/beach_ball/holoball,
		/obj/item/banhammer,
		/obj/item/reagent_containers/food/snacks/grown/ambrosia/deus,
		/obj/item/reagent_containers/food/snacks/grown/ambrosia/vulgaris,
		/obj/item/paicard,
		/obj/item/instrument/violin,
		/obj/item/instrument/guitar,
		/obj/item/storage/belt/utility/full,
		/obj/item/clothing/neck/tie/horrible,
		/obj/item/clothing/suit/jacket/leather,
		/obj/item/clothing/suit/jacket/leather/overcoat,
		/obj/item/clothing/suit/poncho,
		/obj/item/clothing/suit/poncho/green,
		/obj/item/clothing/suit/poncho/red,
		/obj/item/clothing/suit/snowman,
		/obj/item/clothing/head/snowman,
		/obj/item/stack/sheet/mineral/coal)

	gift_type_list += subtypesof(/obj/item/clothing/head/collectable)
	gift_type_list += subtypesof(/obj/item/toy) - (((typesof(/obj/item/toy/cards) - /obj/item/toy/cards/deck) + /obj/item/toy/figure + /obj/item/toy/ammo)) //All toys, except for abstract types and syndicate cards.

	var/gift_type = pick(gift_type_list)

	return gift_type


/obj/item/a_gift/anything
	name = "christmas gift"
	desc = "Это может быть что угодно!"

/obj/item/a_gift/anything/get_gift_type()
	if(!GLOB.possible_gifts.len)
		var/list/gift_types_list = subtypesof(/obj/item)
		for(var/V in gift_types_list)
			var/obj/item/I = V
			if((!initial(I.icon_state)) || (!initial(I.item_state)) || (initial(I.item_flags) & ABSTRACT) || (is_type_in_typecache(I, GLOB.gift_item_blacklist)))
				gift_types_list -= V
		GLOB.possible_gifts = gift_types_list
	var/gift_type = pick(GLOB.possible_gifts)

	return gift_type
