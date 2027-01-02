/datum/species
	var/skull_type = /obj/item/digestion_remains/skull
/datum/species/lizard
	skull_type = /obj/item/digestion_remains/skull/lizard
/datum/species/mammal
	skull_type = /obj/item/digestion_remains/skull/mammal

// Компактность все дела
/datum/species/jelly/skull_type = null
/datum/species/nucleation/skull_type = null
/datum/species/pod/skull_type = null
/datum/species/mammal/protean/skull_type = null
/datum/species/xeno/skull_type = null
/datum/species/diona/skull_type = null
/datum/species/ethereal/skull_type = null
/datum/species/golem/skull_type = null
/datum/species/mammal/shadekin/skull_type = null
/datum/species/shadow/skull_type = null
/datum/species/mammal/xenochimera/skull_type = null
/datum/species/mush/skull_type = null

/obj/item/digestion_remains
	name = "bone"
	desc = "Выбеленная кость. Ее тяжело описать, как и трудно сказать, к какому виду или части тела она принадлежала."
	icon = 'modular_bluemoon/icons/obj/bones_vr.dmi'
	icon_state = "generic-1"
	item_state = "bone"
	drop_sound = 'modular_bluemoon/sound/items/wooden_drop.ogg'   //sounds kinda like a bone
	w_class = WEIGHT_CLASS_SMALL
	var/pred_ckey
	var/pred_name
	var/prey_size = 1

/obj/item/digestion_remains/Initialize(mapload, mob/living/pred, mob/living/prey)
	. = ..()
	if(mapload)
		return

	pred_ckey = pred?.ckey
	pred_name = pred?.name

	if(istype(prey))
		prey_size = get_size(prey)
		var/matrix/M = matrix()
		M.Scale(prey_size, prey_size)
		transform = M

/obj/item/digestion_remains/digest_act(obj/belly/belly)
	if(istype(belly) && ("Digest Bones" in belly.mode_addons))
		return ..()
	else
		return FALSE

/obj/item/digestion_remains/handle_inventory_transform()
	var/matrix/M = matrix()
	var/transform_size = clamp(prey_size, 0.8, 2)
	M.Scale(transform_size, transform_size)
	transform = M

/obj/item/digestion_remains/handle_turf_transform()
	var/matrix/M = matrix()
	M.Scale(prey_size, prey_size)
	transform = M

/obj/item/digestion_remains/attack_self(mob/user)
	. = ..()
	if(user.a_intent == INTENT_HARM)
		to_chat(user, span_warning("Когда вы сжимаете [name], то сразу рассыпается в пыль!"))
		qdel(src)


/obj/item/digestion_remains/synth
	name = "ruined component"
	desc = "Поврежденный компонент. Похоже, что он принадлежит какому-то роботизированному существу, но неизвестно, какому именно."
	icon_state = "synth-1"
	drop_sound = 'sound/items/door_remote/door_remote_drop1.ogg'   //not organic bones, so they get different sounds
	pickup_sound = 'sound/items/door_remote/door_remote_pick_up1.ogg'

/obj/item/digestion_remains/synth/Initialize(mapload, mob/living/pred, mob/living/prey)
	. = ..()
	if(mapload)
		return
	icon_state = "synth-[rand(1,4)]"

/obj/item/digestion_remains/generic/Initialize(mapload, mob/living/pred, mob/living/prey)
	. = ..()
	if(mapload)
		return
	icon_state = "generic-[rand(1,4)]"

/obj/item/digestion_remains/skull
	name = "skull"
	desc = "Выбеленный череп. Он выглядит очень хрупким."
	icon_state = "skull"

/obj/item/digestion_remains/skull/Initialize(mapload, mob/living/pred, mob/living/carbon/human/prey)
	. = ..()
	if(mapload || !istype(prey))
		return
	if(prey.dna?.species?.name)
		desc += " Видимо он принадлежал [prey.dna.species.name]."

/obj/item/digestion_remains/skull/lizard
	icon_state = "skull_unathi"

/obj/item/digestion_remains/skull/mammal
	icon_state = "skull_taj"

/obj/item/digestion_remains/ribcage
	name = "ribcage"
	desc = "Выбеленная грудная клетка. Она очень блёклая и определенно знавала лучшие времена. Трудно сказать, кому она принадлежала."
	icon_state = "ribcage"

/obj/belly/proc/handle_remains_leaving(mob/living/prey, mob/living/pred)
	if(!isliving(prey))	// sanity check
		return

	var/bones_amount = rand(2,4)

	if(issilicon(prey))
		for(var/i in 1 to bones_amount)
			new /obj/item/digestion_remains/synth(src, owner, prey)
		return

	else if(ismouse(prey)) //Mice dont have massive bones to leave behind
		return

	else if(isanimal(prey)) //If they are a simplemob
		for(var/i in 1 to bones_amount)
			new /obj/item/digestion_remains/generic(src, owner, prey)
		return

	// just a human after all
	var/mob/living/carbon/human/H = prey
	if(!istype(H))
		return

	var/prey_robotic = isrobotic(H)
	var/datum/species/prey_species = H.dna?.species
	if(!prey_species)
		return

	var/skull_type = prey_species.skull_type
	if(!skull_type) // не самая лучшая реализация, но проблем меньше
		return

	if(prob(20) && !prey_robotic)	//ribcage surviving whole is some luck //Edit: no robor
		new /obj/item/digestion_remains/ribcage(src, owner, H)
		bones_amount--

	var/bones = prey_robotic ? /obj/item/digestion_remains/synth : /obj/item/digestion_remains/generic
	for(var/i in 1 to bones_amount)
		new bones(src, owner, H)

	if(prey_robotic)	// TODO: add synth skulls and remove this.
		return

	var/skull_amount = 1
	if(HAS_TRAIT(prey, TRAIT_HYDRA_HEADS))
		var/list/names = splittext(prey.name_archive,"-")
		skull_amount = length(names)
	if(HAS_TRAIT(prey, TRAIT_DULLAHAN))
		skull_amount = 0

	if(skull_amount)
		for(var/i in 1 to skull_amount)
			new skull_type(src, owner, H)
