/datum/outfit/job/assistant/hitchhiker
	name = "Assistant — hitchhiker"
	mask = /obj/item/clothing/mask/breath
	suit = /obj/item/clothing/suit/space/eva
	head = /obj/item/clothing/head/helmet/space/eva
	suit_store = /obj/item/tank/internals/emergency_oxygen
	r_hand = /obj/item/spear/grey_tide
	internals_slot = ITEM_SLOT_SUITSTORE

/datum/shuttle_event/simple_spawner/hitchhiker
	name = "Автостопом по гиперпространству"
	admin_forceable = TRUE
	spawning_list = list(/mob/living/carbon/human = 1)
	spawning_flags = SHUTTLE_EVENT_HIT_SHUTTLE
	event_probability = 50
	spawn_probability_per_process = 5
	activation_fraction = 0.2
	remove_from_list_when_spawned = TRUE
	self_destruct_when_empty = TRUE

/datum/shuttle_event/simple_spawner/hitchhiker/post_spawn(atom/movable/spawnee)
	. = ..()
	if(ishuman(spawnee))
		var/mob/living/carbon/human/H = spawnee
		H.equipOutfit(/datum/outfit/job/assistant/hitchhiker)
