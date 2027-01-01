/mob/living/simple_animal/pet/redpanda
	name = "Red panda"
	desc = "Какой придурок."
	icon = 'icons/mob/pets.dmi'
	icon_state = "red_panda"
	icon_living = "red_panda"
	icon_dead = "dead_panda"
	speak = list("Churip","Chuuriip","Cheep-cheep","Chiteurp","squueeaacipt")
	speak_emote = list("chirps", "huff-quacks")
	emote_hear = list("squeak-chrips.", "huff-squacks.")
	emote_see = list("shakes its head.", "rolls about.")
	speak_chance = 1
	turns_per_move = 5
	see_in_dark = 6
	butcher_results = list(/obj/item/reagent_containers/food/snacks/meat/slab = 3)
	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "gently pushes aside"
	response_disarm_simple = "gently push aside"
	response_harm_continuous = "kicks"
	response_harm_simple = "kick"
	gold_core_spawnable = FRIENDLY_SPAWN
	footstep_type = FOOTSTEP_MOB_CLAW

/mob/living/simple_animal/pet/redpanda/stinky
	name = "Stinky"

/mob/living/simple_animal/pet/redpanda/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/pet_bonus, "довольно попискивает!", EMOTE_AUDIBLE)
	AddElement(/datum/element/mob_holder, worn_state = icon_state, inv_slots = mob_size <= MOB_SIZE_SMALL ? (ITEM_SLOT_HEAD | ITEM_SLOT_NECK) : NONE)
