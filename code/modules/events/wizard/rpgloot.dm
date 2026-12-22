/datum/round_event_control/wizard/rpgloot //its time to minmax your shit
	name = "RPG Loot"
	weight = 3
	typepath = /datum/round_event/wizard/rpgloot
	max_occurrences = 1
	earliest_start = 0 MINUTES
	description = "Every item in the world will have fantastical names."

/datum/round_event/wizard/rpgloot/start()
	var/upgrade_scroll_chance = 0
	for(var/obj/item/I in world)
		if(QDELETED(I))
			continue
		CHECK_TICK
		if(!(I.flags_1 & INITIALIZED_1) || (I.item_flags & ABSTRACT))
			continue

		I.AddComponent(/datum/component/fantasy)

		if(istype(I, /obj/item/storage))
			var/obj/item/storage/S = I
			var/datum/component/storage/STR = S.GetComponent(/datum/component/storage)
			if(prob(upgrade_scroll_chance) && S.contents.len < STR.max_items && !S.invisibility)
				var/obj/item/upgradescroll/scroll = new
				SEND_SIGNAL(S, COMSIG_TRY_STORAGE_INSERT, scroll, null, TRUE, TRUE)
				upgrade_scroll_chance = max(0,upgrade_scroll_chance-100)
			upgrade_scroll_chance += 25

	GLOB.rpg_loot_items = TRUE

/obj/item/upgradescroll
	name = "item fortification scroll"
	desc = "Каким-то образом этот лист бумаги можно применить к предметам, чтобы сделать их \"лучше\". Видимо есть риск потерять предмет, если он уже \" слишком хорош \". <i>Все это кажется таким произвольным...</i>"
	icon = 'icons/obj/wizard.dmi'
	icon_state = "scroll"
	w_class = WEIGHT_CLASS_TINY

	var/upgrade_amount = 1
	var/can_backfire = TRUE
	var/uses = 1

/obj/item/upgradescroll/afterattack(obj/item/target, mob/user , proximity)
	. = ..()
	if(!proximity || !istype(target))
		return

	target.AddComponent(/datum/component/fantasy, upgrade_amount, null, null, can_backfire, TRUE)

	if(--uses <= 0)
		qdel(src)

/obj/item/upgradescroll/unlimited
	name = "unlimited foolproof item fortification scroll"
	desc = "Каким-то образом этот лист бумаги можно применить к предметам, чтобы сделать их \"лучше\". Этот свиток сделан из языков мертвых бумажных волшебников, и его можно использовать неограниченное количество раз без каких-либо недостатков."
	uses = INFINITY
	can_backfire = FALSE
