#define GOLEM_COMMON_TRAITS TRAIT_NOBREATH, TRAIT_RESISTCOLD, TRAIT_RESISTHIGHPRESSURE, TRAIT_RESISTLOWPRESSURE, TRAIT_RADIMMUNE, TRAIT_PIERCEIMMUNE, TRAIT_NODISMEMBER, CAN_BE_OPERATED_WITHOUT_PAIN
#define GOLEM_FLAMMABLE_TRAITS GOLEM_COMMON_TRAITS, TRAIT_CHUNKYFINGERS
#define GOLEM_CLOCKWORK_TRAITS GOLEM_COMMON_TRAITS, TRAIT_RESISTHEAT, TRAIT_NOFIRE
#define GOLEM_STANDARD_TRAITS GOLEM_CLOCKWORK_TRAITS, TRAIT_CHUNKYFINGERS

/datum/species/golem
	// Animated beings of stone. They have increased defenses, and do not need to breathe. They're also slow as fuuuck.
	name = "Golem"
	id = SPECIES_GOLEM
	examine_color = "#8b4513"
	species_traits = list(NOBLOOD,MUTCOLORS,NO_UNDERWEAR,NOGENITALS,NOAROUSAL)
	inherent_traits = list(GOLEM_STANDARD_TRAITS)
	inherent_biotypes = MOB_HUMANOID|MOB_MINERAL
	speedmod = 2
	armor = 55
	siemens_coeff = 0
	punchdamagelow = 5
	punchdamagehigh = 14
	punchstunthreshold = 10
	no_equip = list(ITEM_SLOT_MASK, ITEM_SLOT_OCLOTHING, ITEM_SLOT_GLOVES, ITEM_SLOT_FEET, ITEM_SLOT_ICLOTHING, ITEM_SLOT_SUITSTORE)
	nojumpsuit = 1
	sexes = 1
	damage_overlay_type = ""
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/golem
	// To prevent golem subtypes from overwhelming the odds when random species
	// changes, only the Random Golem type can be chosen
	blacklisted = TRUE
	dangerous_existence = TRUE
	limbs_id = "golem"
	fixed_mut_color = "aaa"
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/golem),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/golem),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears/golem),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/golem),
			),
			ORGAN_SLOT_ADAMANTINE_RESONATOR = new /datum/organ_socket/organ(/obj/item/organ/adamantine_resonator, regenerates = FALSE),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/golem),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/golem),
		),
	)
	var/info_text = "As an <span class='danger'>Iron Golem</span>, you don't have any special traits."
	var/random_eligible = TRUE //If false, the golem subtype can't be made through golem mutation toxin

	var/prefix = "Iron"
	var/list/special_names = list("Tarkus")
	var/human_surname_chance = 3
	var/special_name_chance = 5
	var/owner //dobby is a free golem

	species_category = SPECIES_CATEGORY_GOLEM

/datum/species/golem/random_name(gender,unique,lastname)
	var/golem_surname = pick(GLOB.golem_names)
	// 3% chance that our golem has a human surname, because
	// cultural contamination
	if(prob(human_surname_chance))
		golem_surname = pick(GLOB.last_names)
	else if(special_names && special_names.len && prob(special_name_chance))
		golem_surname = pick(special_names)

	var/golem_name = "[prefix] [golem_surname]"
	return golem_name

/datum/species/golem/random
	name = "Golem Mutant"
	blacklisted = FALSE
	dangerous_existence = FALSE
	form_selector = GLOBAL_PROC_REF(random_golem_material)

/proc/random_golem_material()
	var/static/list/materials
	if(isnull(materials))
		materials = list()
		for(var/datum/species/golem/material as anything in subtypesof(/datum/species/golem))
			if(!initial(material.form_selector) && initial(material.random_eligible))
				materials += material
	return length(materials) ? pick(materials) : null

/datum/species/golem/on_form_selected(mob/living/carbon/body)
	to_chat(body, info_text)

/datum/species/golem/adamantine
	name = "Adamantine Golem"
	id = "adamantine golem"
	inherent_traits = list(GOLEM_STANDARD_TRAITS, TRAIT_ANTIMAGIC)
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/golem/adamantine
	fixed_mut_color = "4ed"
	info_text = "As an <span class='danger'>Adamantine Golem</span>, you possess special vocal cords allowing you to \"resonate\" messages to all golems. Your unique mineral makeup makes you immune to most types of magic."
	prefix = "Adamantine"
	special_names = null

	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/golem),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/golem),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears/golem),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/golem),
				ORGAN_SLOT_VOICE = new /datum/organ_socket/organ(/obj/item/organ/vocal_cords/adamantine, regenerates = FALSE),
			),
			ORGAN_SLOT_ADAMANTINE_RESONATOR = new /datum/organ_socket/organ(/obj/item/organ/adamantine_resonator, regenerates = FALSE),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/golem),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/golem),
		),
	)
//The suicide bombers of golemkind
/datum/species/golem/plasma
	name = "Plasma Golem"
	id = "plasma golem"
	fixed_mut_color = "a3d"
	meat = /obj/item/stack/ore/plasma
	//Can burn and takes damage from heat
	inherent_traits = list(GOLEM_FLAMMABLE_TRAITS)
	info_text = "As a <span class='danger'>Plasma Golem</span>, you burn easily. Be careful, if you get hot enough while burning, you'll blow up!"
	heatmod = 0 //fine until they blow up
	prefix = "Plasma"
	special_names = list("Flood","Fire","Bar","Man")
	var/boom_warning = FALSE

/datum/species/golem/plasma/spec_life(mob/living/carbon/human/H)
	if(H.bodytemperature > 750)
		if(!boom_warning && H.on_fire)
			to_chat(H, "<span class='userdanger'>You feel like you could blow up at any moment!</span>")
			boom_warning = TRUE
	else
		if(boom_warning)
			to_chat(H, "<span class='notice'>You feel more stable.</span>")
			boom_warning = FALSE

	if(H.bodytemperature > 850 && H.on_fire && prob(25))
		explosion(get_turf(H),1,2,4,flame_range = 5)
		if(is_active_on(H))
			H.gib()
		return
	if(H.fire_stacks < 2) //flammable
		H.adjust_fire_stacks(1)
		if(!is_active_on(H) || H.stat == DEAD)
			return FALSE
	return ..()

/datum/species/golem/plasma/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	. = ..()
	if(ishuman(C))
		grant_species_action(C, /datum/action/innate/ignite)

/datum/action/innate/ignite
	name = "Ignite"
	desc = "Set yourself aflame, bringing yourself closer to exploding!"
	check_flags = AB_CHECK_CONSCIOUS
	button_icon_state = "sacredflame"

/datum/action/innate/ignite/Activate()
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		if(H.fire_stacks)
			to_chat(owner, "<span class='notice'>You ignite yourself!</span>")
		else
			to_chat(owner, "<span class='warning'>You try to ignite yourself, but fail!</span>")
		H.IgniteMob() //firestacks are already there passively

//Harder to hurt
/datum/species/golem/diamond
	name = "Diamond Golem"
	id = "diamond golem"
	fixed_mut_color = "0ff"
	armor = 70 //up from 55
	meat = /obj/item/stack/ore/diamond
	info_text = "As a <span class='danger'>Diamond Golem</span>, you are more resistant than the average golem."
	prefix = "Diamond"
	special_names = list("Back")

//Faster but softer and less armoured
/datum/species/golem/gold
	name = "Gold Golem"
	id = "gold golem"
	fixed_mut_color = "cc0"
	speedmod = 1
	armor = 25 //down from 55
	meat = /obj/item/stack/ore/gold
	info_text = "As a <span class='danger'>Gold Golem</span>, you are faster but less resistant than the average golem."
	prefix = "Golden"
	special_names = list("Boy")

//Heavier, thus higher chance of stunning when punching
/datum/species/golem/silver
	name = "Silver Golem"
	id = "silver golem"
	inherent_traits = list(GOLEM_STANDARD_TRAITS, TRAIT_HOLY)
	fixed_mut_color = "ddd"
	punchstunthreshold = 9
	meat = /obj/item/stack/ore/silver
	info_text = "As a <span class='danger'>Silver Golem</span>, your attacks have a higher chance of stunning. Being made of silver, your body is immune to most types of magic."
	prefix = "Silver"
	special_names = list("Surfer", "Chariot", "Lining")

//Harder to stun, deals more damage, but it's even slower
/datum/species/golem/plasteel
	name = "Plasteel Golem"
	id = "plasteel golem"
	fixed_mut_color = "bbb"
	stunmod = 0.4
	punchdamagelow = 12
	punchdamagehigh = 21
	punchstunthreshold = 18
	speedmod = 4 //pretty fucking slow
	meat = /obj/item/stack/ore/iron
	info_text = "As a <span class='danger'>Plasteel Golem</span>, you are slower, but harder to stun, and hit very hard when punching."
	attack_verb = "smash"
	attack_sound = 'sound/effects/meteorimpact.ogg' //hits pretty hard
	prefix = "Plasteel"
	special_names = null

//Immune to ash storms
/datum/species/golem/titanium
	name = "Titanium Golem"
	id = "titanium golem"
	inherent_traits = list(GOLEM_STANDARD_TRAITS, TRAIT_ASHSTORM_IMMUNE)
	fixed_mut_color = "fff"
	meat = /obj/item/stack/ore/titanium
	info_text = "As a <span class='danger'>Titanium Golem</span>, you are immune to ash storms, and slightly more resistant to burn damage."
	burnmod = 0.9
	prefix = "Titanium"
	special_names = list("Dioxide")

//Immune to ash storms and lava
/datum/species/golem/plastitanium
	name = "Plastitanium Golem"
	id = "plastitanium golem"
	inherent_traits = list(GOLEM_STANDARD_TRAITS, TRAIT_LAVA_IMMUNE, TRAIT_ASHSTORM_IMMUNE)
	fixed_mut_color = "888"
	meat = /obj/item/stack/ore/titanium
	info_text = "As a <span class='danger'>Plastitanium Golem</span>, you are immune to both ash storms and lava, and slightly more resistant to burn damage."
	burnmod = 0.8
	prefix = "Plastitanium"
	special_names = null

//Fast and regenerates... but can only speak like an abductor
/datum/species/golem/alloy
	name = "Alien Alloy Golem"
	id = "alloy golem"
	fixed_mut_color = "333"
	meat = /obj/item/stack/sheet/mineral/abductor
	speedmod = 1 //faster
	info_text = "As an <span class='danger'>Alloy Golem</span>, you are made of advanced alien materials: you are faster and regenerate over time. You are, however, only able to be heard by other alloy golems."
	prefix = "Alien"
	special_names = list("Outsider", "Technology", "Watcher", "Stranger") //ominous and unknown

	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/golem),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/golem),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears/golem),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/abductor/golem),
			),
			ORGAN_SLOT_ADAMANTINE_RESONATOR = new /datum/organ_socket/organ(/obj/item/organ/adamantine_resonator, regenerates = FALSE),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/golem),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/golem),
		),
	)
//Regenerates because self-repairing super-advanced alien tech
/datum/species/golem/alloy/spec_life(mob/living/carbon/human/H)
	return apply_species_regeneration(H, brute = 2, burn = 2, toxin = 2, oxygen = 2)

//Since this will usually be created from a collaboration between podpeople and free golems, wood golems are a mix between the two races
/datum/species/golem/wood
	name = "Wood Golem"
	id = "wood golem"
	fixed_mut_color = "9E704B"
	meat = /obj/item/stack/sheet/mineral/wood
	//Can burn and take damage from heat
	inherent_traits = list(GOLEM_FLAMMABLE_TRAITS)
	armor = 30
	burnmod = 1.25
	heatmod = 1.5
	info_text = "As a <span class='danger'>Wooden Golem</span>, you have plant-like traits: you take damage from extreme temperatures, can be set on fire, and have lower armor than a normal golem. You regenerate when in the light and wither in the darkness."
	prefix = "Wooden"
	special_names = list("Bark", "Willow", "Catalpa", "Woody", "Oak", "Sap", "Twig", "Branch", "Maple", "Birch", "Elm", "Basswood", "Cottonwood", "Larch", "Aspen", "Ash", "Beech", "Buckeye", "Cedar", "Chestnut", "Cypress", "Fir", "Hawthorn", "Hazel", "Hickory", "Ironwood", "Juniper", "Leaf", "Mangrove", "Palm", "Pawpaw", "Pine", "Poplar", "Redwood", "Redbud", "Sassafras", "Spruce", "Sumac", "Trunk", "Walnut", "Yew")
	human_surname_chance = 0
	special_name_chance = 100
	inherent_factions = list("plants", "vines")
	inherent_elements = list(list(/datum/element/stackable/photosynthesis))
	species_signals = list(COMSIG_CARBON_POST_BIOLOGY = PROC_REF(on_plant_life))
	reagent_reactions = list(/datum/reagent/toxin/plantbgone = PROC_REF(metabolize_pesticide))

//Radioactive
/datum/species/golem/uranium
	name = "Uranium Golem"
	id = "uranium golem"
	fixed_mut_color = "7f0"
	meat = /obj/item/stack/ore/uranium
	info_text = "As an <span class='danger'>Uranium Golem</span>, you emit radiation pulses every once in a while. It won't harm fellow golems, but organic lifeforms will be affected."

	var/last_event = 0
	var/active = null
	prefix = "Uranium"
	special_names = list("Oxide", "Rod", "Meltdown")

/datum/species/golem/uranium/spec_life(mob/living/carbon/human/H)
	if(!active)
		if(world.time > last_event+30)
			active = 1
			radiation_pulse(H, 50)
			last_event = world.time
			active = null
			if(!is_active_on(H) || H.stat == DEAD)
				return FALSE
	return ..()

//Immune to physical bullets and resistant to brute, but very vulnerable to burn damage. Dusts on death.
/datum/species/golem/sand
	name = "Sand Golem"
	id = "sand golem"
	fixed_mut_color = "ffdc8f"
	meat = /obj/item/stack/ore/glass //this is sand
	armor = 0
	burnmod = 3 //melts easily
	brutemod = 0.25
	info_text = "As a <span class='danger'>Sand Golem</span>, you are immune to physical bullets and take very little brute damage, but are extremely vulnerable to burn damage and energy weapons. You will also turn to sand when dying, preventing any form of recovery."
	attack_sound = 'sound/effects/shovel_dig.ogg'
	prefix = "Sand"
	special_names = list("Castle", "Bag", "Dune", "Worm", "Storm")

/datum/species/golem/proc/break_apart(mob/living/carbon/human/body, fragment_type)
	if(!is_active_on(body) || body.stat != DEAD)
		return
	body.unequip_everything()
	if(!is_active_on(body) || body.stat != DEAD)
		return
	var/turf/place = get_turf(body)
	// Сохраняем повторный бросок на каждом шаге для песка и стекла.
	for(var/i = 1, i <= rand(3, 5), i++)
		new fragment_type(place)
	if(is_active_on(body) && body.stat == DEAD)
		qdel(body)

/datum/species/golem/sand/spec_death(gibbed, mob/living/carbon/human/H)
	if(H.stat == DEAD)
		H.visible_message(span_danger("[H] рассыпается в кучу песка!"))
		break_apart(H, /obj/item/stack/ore/glass)

/datum/species/golem/sand/bullet_act(obj/item/projectile/P, mob/living/carbon/human/H)
	if(!(P.original == H && P.firer == H))
		if(P.flag == BULLET || P.flag == BOMB)
			playsound(H, 'sound/effects/shovel_dig.ogg', 70, 1)
			H.visible_message("<span class='danger'>The [P.name] sinks harmlessly in [H]'s sandy body!</span>", \
			"<span class='userdanger'>The [P.name] sinks harmlessly in [H]'s sandy body!</span>")
			return BULLET_ACT_BLOCK
	return ..()

//Reflects lasers and resistant to burn damage, but very vulnerable to brute damage. Shatters on death.
/datum/species/golem/glass
	name = "Glass Golem"
	id = "glass golem"
	fixed_mut_color = "5a96b4aa" //transparent body
	meat = /obj/item/shard
	armor = 0
	brutemod = 3 //very fragile
	burnmod = 0.25
	info_text = "As a <span class='danger'>Glass Golem</span>, you reflect lasers and energy weapons, and are very resistant to burn damage. However, you are extremely vulnerable to brute damage. On death, you'll shatter beyond any hope of recovery."
	attack_sound = 'sound/effects/glassbr2.ogg'
	prefix = "Glass"
	special_names = list("Lens", "Prism", "Fiber", "Bead")

/datum/species/golem/glass/spec_death(gibbed, mob/living/carbon/human/H)
	if(H.stat == DEAD)
		playsound(H, "shatter", 70, TRUE)
		H.visible_message(span_danger("[H] разлетается на осколки!"))
		break_apart(H, /obj/item/shard)

/datum/species/golem/glass/bullet_act(obj/item/projectile/P, mob/living/carbon/human/H)
	if(!(P.original == H && P.firer == H)) //self-shots don't reflect
		if(P.flag == LASER || P.flag == ENERGY)
			H.visible_message("<span class='danger'>The [P.name] gets reflected by [H]'s glass skin!</span>", \
			"<span class='userdanger'>The [P.name] gets reflected by [H]'s glass skin!</span>")
			if(P.starting)
				var/new_x = P.starting.x + pick(0, 0, 0, 0, 0, -1, 1, -2, 2)
				var/new_y = P.starting.y + pick(0, 0, 0, 0, 0, -1, 1, -2, 2)
				var/turf/target = get_turf(P.starting)
				// redirect the projectile
				P.preparePixelProjectile(locate(clamp(target.x + new_x, 1, world.maxx), clamp(target.y + new_y, 1, world.maxy), H.z), H)
			return BULLET_ACT_FORCE_PIERCE
	return ..()

//Teleports when hit or when it wants to
/datum/species/golem/bluespace
	name = "Bluespace Golem"
	id = "bluespace golem"
	fixed_mut_color = "33f"
	meat = /obj/item/stack/ore/bluespace_crystal
	info_text = "As a <span class='danger'>Bluespace Golem</span>, you are spatially unstable: You will teleport when hit, and you can teleport manually at a long distance."
	attack_verb = "bluespace punch"
	attack_sound = 'sound/effects/phasein.ogg'
	prefix = "Bluespace"
	special_names = list("Crystal", "Polycrystal")

	var/teleport_cooldown = 10 SECONDS
	var/last_teleport = 0

/datum/species/golem/bluespace/proc/reactive_teleport(mob/living/carbon/human/H)
	H.visible_message("<span class='warning'>[H] teleports!</span>", "<span class='danger'>You destabilize and teleport!</span>")
	new /obj/effect/particle_effect/sparks(get_turf(H))
	playsound(get_turf(H), "sparks", 50, 1)
	do_teleport(H, get_turf(H), 6, asoundin = 'sound/weapons/emitter2.ogg', channel = TELEPORT_CHANNEL_BLUESPACE)
	last_teleport = world.time

/datum/species/golem/bluespace/spec_hitby(atom/movable/AM, mob/living/carbon/human/H)
	..()
	var/obj/item/I
	if(istype(AM, /obj/item))
		I = AM
		var/mob/thrown_by = I.thrownby?.resolve()
		if(thrown_by == H) //No throwing stuff at yourself to trigger the teleport
			return FALSE
		else
			reactive_teleport(H)

/datum/species/golem/bluespace/spec_attack_hand(mob/living/carbon/human/M, mob/living/carbon/human/H, datum/martial_art/attacker_style, act_intent, unarmed_attack_flags)
	..()
	if(world.time > last_teleport + teleport_cooldown && M != H && act_intent != INTENT_HELP)
		reactive_teleport(H)

/datum/species/golem/bluespace/spec_attacked_by(obj/item/I, mob/living/user, obj/item/bodypart/affecting, intent, mob/living/carbon/human/H)
	. = ..()
	if(world.time > last_teleport + teleport_cooldown && user != H)
		reactive_teleport(H)

/datum/species/golem/bluespace/on_hit(obj/item/projectile/P, mob/living/carbon/human/H)
	..()
	if(world.time > last_teleport + teleport_cooldown)
		reactive_teleport(H)

/datum/species/golem/bluespace/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	. = ..()
	if(ishuman(C) && grant_species_action(C, /datum/action/innate/unstable_teleport, src))
		last_teleport = world.time

/datum/action/innate/unstable_teleport
	name = "Unstable Teleport"
	check_flags = AB_CHECK_CONSCIOUS
	button_icon_state = "jaunt"
	icon_icon = 'icons/mob/actions/actions_spells.dmi'
	var/cooldown = 15 SECONDS
	var/last_teleport = 0
	var/charge_timer

/datum/action/innate/unstable_teleport/IsAvailable(silent = FALSE)
	return !charge_timer && world.time > last_teleport + cooldown && ..()

/datum/action/innate/unstable_teleport/Remove(mob/remove_from)
	if(charge_timer)
		deltimer(charge_timer)
		charge_timer = null
	return ..()

/datum/action/innate/unstable_teleport/Activate()
	var/mob/living/carbon/human/body = owner
	if(!istype(body) || QDELETED(body) || charge_timer || body.stat != CONSCIOUS)
		return
	var/datum/species/form = target
	if(istype(form) && !form.is_active_on(body))
		return
	charge_timer = addtimer(CALLBACK(src, PROC_REF(teleport), body, body.mind, target), 1.5 SECONDS, TIMER_STOPPABLE)
	body.visible_message(span_warning("[body] начинает вибрировать!"), span_danger("Вы начинаете заряжать блюспейс-ядро..."))
	playsound(get_turf(body), 'sound/weapons/flash.ogg', 25, TRUE)
	UpdateButtons()

/datum/action/innate/unstable_teleport/proc/teleport(mob/living/carbon/human/body, datum/mind/person, datum/original_target)
	charge_timer = null
	if(QDELETED(src) || QDELETED(body) || owner != body)
		return
	var/datum/species/form = original_target
	if(body.stat != CONSCIOUS || body.mind != person || target != original_target || (istype(form) && !form.is_active_on(body)))
		UpdateButtons()
		return
	last_teleport = world.time
	body.visible_message(span_warning("[body] исчезает в снопе искр!"), span_danger("Вы телепортируетесь!"))
	var/datum/effect_system/spark_spread/spark_system = new
	spark_system.set_up(10, 0, src)
	spark_system.attach(body)
	spark_system.start()
	do_teleport(body, get_turf(body), 12, asoundin = 'sound/weapons/emitter2.ogg', channel = TELEPORT_CHANNEL_BLUESPACE)
	if(QDELETED(src) || owner != body)
		return
	UpdateButtons()
	addtimer(CALLBACK(src, PROC_REF(UpdateButtons)), cooldown + 0.5 SECONDS)

//honk
/datum/species/golem/bananium
	name = "Bananium Golem"
	id = "bananium golem"
	fixed_mut_color = "ff0"
	say_mod = "honks"
	species_signals = list(COMSIG_MOB_SAY = PROC_REF(on_styled_speech))
	punchdamagelow = 0
	punchdamagehigh = 1
	punchstunthreshold = 2 //Harmless and can't stun
	meat = /obj/item/stack/ore/bananium
	info_text = "As a <span class='danger'>Bananium Golem</span>, you are made for pranking. Your body emits natural honks, and you can barely even hurt people when punching them. Your skin also bleeds banana peels when damaged."
	attack_verb = "honk"
	attack_sound = 'sound/items/airhorn2.ogg'
	prefix = "Bananium"
	special_names = null

	var/last_honk = 0
	var/honkooldown = 0
	var/last_banana = 0
	var/banana_cooldown = 100
	var/active = null

/datum/species/golem/bananium/on_species_gain(mob/living/carbon/C, datum/species/old_species)
	..()
	if(!is_active_on(C))
		return
	last_banana = world.time
	last_honk = world.time

/datum/species/golem/bananium/random_name(gender,unique,lastname)
	var/clown_name = pick(GLOB.clown_names)
	var/golem_name = "[uppertext(clown_name)]"
	return golem_name

/datum/species/golem/bananium/spec_attack_hand(mob/living/carbon/human/M, mob/living/carbon/human/H, datum/martial_art/attacker_style, act_intent, unarmed_attack_flags)
	..()
	if(world.time > last_banana + banana_cooldown && M != H && act_intent != INTENT_HELP)
		new/obj/item/grown/bananapeel/specialpeel(get_turf(H))
		last_banana = world.time

/datum/species/golem/bananium/spec_attacked_by(obj/item/I, mob/living/user, obj/item/bodypart/affecting, intent, mob/living/carbon/human/H)
	. = ..()
	if(world.time > last_banana + banana_cooldown && user != H)
		new/obj/item/grown/bananapeel/specialpeel(get_turf(H))
		last_banana = world.time

/datum/species/golem/bananium/on_hit(obj/item/projectile/P, mob/living/carbon/human/H)
	..()
	if(world.time > last_banana + banana_cooldown)
		new/obj/item/grown/bananapeel/specialpeel(get_turf(H))
		last_banana = world.time

/datum/species/golem/bananium/spec_hitby(atom/movable/AM, mob/living/carbon/human/H)
	..()
	var/obj/item/I
	if(istype(AM, /obj/item))
		I = AM
		if(I.thrownby == H) //No throwing stuff at yourself to make bananas
			return FALSE
		else
			new/obj/item/grown/bananapeel/specialpeel(get_turf(H))
			last_banana = world.time

/datum/species/golem/bananium/spec_life(mob/living/carbon/human/H)
	if(!active)
		if(world.time > last_honk + honkooldown)
			active = 1
			playsound(get_turf(H), 'sound/items/bikehorn.ogg', 50, 1)
			last_honk = world.time
			honkooldown = rand(20, 80)
			active = null
	..()

/datum/species/golem/bananium/spec_death(gibbed, mob/living/carbon/human/H)
	playsound(get_turf(H), 'sound/misc/sadtrombone.ogg', 70, 0)

/datum/species/golem/bananium/style_speech(list/speech_args, imitated = FALSE)
	speech_args[SPEECH_SPANS] |= SPAN_CLOWN

/datum/species/golem/runic
	name = "Runic Golem"
	id = "runic golem"
	limbs_id = "cultgolem"
	sexes = FALSE
	info_text = "As a <span class='danger'>Runic Golem</span>, you possess eldritch powers granted by the Elder Goddess Nar'Sie."
	species_traits = list(NOBLOOD,NO_UNDERWEAR,NOEYES,NOGENITALS,NOAROUSAL) //no mutcolors
	prefix = "Runic"
	reagent_reactions = list(
		/datum/reagent/water/holywater = PROC_REF(metabolize_sacred_water),
		/datum/reagent/fuel/unholywater = PROC_REF(metabolize_sacred_water),
	)
	special_names = null

	inherent_factions = list("cult")
	inherent_spells = list(
		/obj/effect/proc_holder/spell/targeted/ethereal_jaunt/shift/golem = 0,
		/obj/effect/proc_holder/spell/targeted/abyssal_gaze = 0,
		/obj/effect/proc_holder/spell/targeted/dominate = 0,
	)

/datum/species/golem/runic/random_name(gender,unique,lastname)
	var/edgy_first_name = pick("Razor","Blood","Dark","Evil","Cold","Pale","Black","Silent","Chaos","Deadly","Coldsteel")
	var/edgy_last_name = pick("Edge","Night","Death","Razor","Blade","Steel","Calamity","Twilight","Shadow","Nightmare") //dammit Razor Razor
	var/golem_name = "[edgy_first_name] [edgy_last_name]"
	return golem_name

/datum/species/golem/runic/proc/metabolize_sacred_water(mob/living/carbon/human/body, delta_time, times_fired, function_signal, datum/reagent/chem)
	if(chem.type == /datum/reagent/water/holywater)
		body.adjustFireLoss(4)
	else
		body.adjustBruteLoss(-4)
		if(!QDELETED(body))
			body.adjustFireLoss(-4)
	consume_reagent_dose(body, chem)
	// Оставшийся объём по-прежнему действует и как обычная вода соответствующего вида.
	return FALSE

/datum/species/golem/clockwork
	name = "Clockwork Golem"
	id = "clockwork golem"
	say_mod = "clicks"
	species_signals = list(
		COMSIG_MOB_SAY = PROC_REF(on_styled_speech),
		COMSIG_CARBON_POST_DEATH = PROC_REF(on_scrap),
	)
	limbs_id = "clockgolem"
	info_text = "<span class='bold alloy'>As a </span><span class='bold brass'>Clockwork Golem</span><span class='bold alloy'>, you are faster than other types of golems, and are capable of using guns. On death, you will break down into scrap.</span>"
	species_traits = list(NOBLOOD,NO_UNDERWEAR,NOEYES,NOGENITALS,NOAROUSAL,ROBOTIC_LIMBS)
	inherent_biotypes = MOB_ROBOTIC|MOB_HUMANOID
	inherent_traits = list(GOLEM_CLOCKWORK_TRAITS)
	armor = 20 //Reinforced, but much less so to allow for fast movement
	attack_verb = "smash"
	attack_sound = 'sound/magic/clockwork/anima_fragment_attack.ogg'
	sexes = FALSE
	speedmod = 0
	damage_overlay_type = "synth"
	prefix = "Clockwork"
	special_names = list("Remnant", "Relic", "Scrap", "Vestige") //RIP Ratvar
	inherent_factions = list("ratvar")

/datum/species/golem/clockwork/style_speech(list/speech_args, imitated = FALSE)
	speech_args[SPEECH_SPANS] |= SPAN_ROBOT

/datum/species/golem/clockwork/no_scrap/style_speech(list/speech_args, imitated = FALSE)
	if(!imitated)
		return ..()

/datum/species/golem/clockwork/proc/on_scrap(mob/living/carbon/human/body, gibbed)
	SIGNAL_HANDLER
	if(!is_active_on(body) || body.stat != DEAD)
		return
	spec_death(FALSE, body)
	if(!is_active_on(body) || body.stat != DEAD)
		return
	var/turf/place = get_turf(body)
	body.visible_message(span_warning("Экзоскелет [body] рассыпается в кучу лома!"))
	playsound(body, 'sound/magic/clockwork/anima_fragment_death.ogg', 62, TRUE)
	for(var/i in 1 to rand(3, 5))
		new /obj/item/clockwork/alloy_shards/small(place)
	new /obj/item/clockwork/alloy_shards/clockgolem_remains(place)
	if(is_active_on(body) && body.stat == DEAD)
		qdel(body)

/datum/species/golem/clockwork/no_scrap //These golems are created through the herald's beacon and leave normal corpses on death.
	id = "clockwork golem servant"
	species_traits = list(NOBLOOD,NO_UNDERWEAR,NOEYES,NOGENITALS,NOAROUSAL,NOTRANSSTING,ROBOTIC_LIMBS,HAS_BONE)
	inherent_traits = list(GOLEM_CLOCKWORK_TRAITS, TRAIT_NOHUNGER, TRAIT_NOTHIRST)
	armor = 15 //Balance reasons make this armor weak
	no_equip = list()
	nojumpsuit = FALSE
	species_signals = list(COMSIG_MOB_SAY = PROC_REF(on_styled_speech))
	blacklisted = TRUE
	dangerous_existence = TRUE
	random_eligible = FALSE
	info_text = "<span class='bold alloy'>As a </span><span class='bold brass'>Clockwork Golem Servant</span><span class='bold alloy'>, you are faster than other types of golems, and are capable of using guns.</span>" //warcult golems leave a corpse
	gib_types = list(/obj/effect/gibspawner/ipc, /obj/effect/gibspawner/ipc/bodypartless)


	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/golem),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/golem),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears/golem),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/golem),
			),
			ORGAN_SLOT_ADAMANTINE_RESONATOR = new /datum/organ_socket/organ(/obj/item/organ/adamantine_resonator, regenerates = FALSE),
		),
	)
/datum/species/golem/cloth
	name = "Cloth Golem"
	id = "cloth golem"
	limbs_id = "clothgolem"
	sexes = FALSE
	info_text = "As a <span class='danger'>Cloth Golem</span>, you are able to reform yourself after death, provided your remains aren't burned or destroyed. You are, of course, very flammable. \
	Being made of cloth, your body is magic resistant and faster than that of other golems, but weaker and less resilient."
	species_traits = list(NOBLOOD,NO_UNDERWEAR,NOGENITALS,NOAROUSAL) //no mutcolors, and can burn
	inherent_traits = list(GOLEM_FLAMMABLE_TRAITS, TRAIT_HOLY)
	inherent_biotypes = MOB_UNDEAD|MOB_HUMANOID
	armor = 15 //feels no pain, but not too resistant
	burnmod = 2 // don't get burned
	speedmod = 1 // not as heavy as stone
	punchdamagelow = 4
	punchstunthreshold = 7
	punchdamagehigh = 8 // not as heavy as stone
	prefix = "Cloth"
	special_names = null

/datum/species/golem/cloth/check_roundstart_eligible()
	if(SSholidays.holidays && SSholidays.holidays[HALLOWEEN])
		return TRUE
	return ..()

/datum/species/golem/cloth/random_name(gender,unique,lastname)
	var/pharaoh_name = pick("Neferkare", "Hudjefa", "Khufu", "Mentuhotep", "Ahmose", "Amenhotep", "Thutmose", "Hatshepsut", "Tutankhamun", "Ramses", "Seti", \
	"Merenptah", "Djer", "Semerkhet", "Nynetjer", "Khafre", "Pepi", "Intef", "Ay") //yes, Ay was an actual pharaoh
	var/golem_name = "[pharaoh_name] \Roman[rand(1,99)]"
	return golem_name

/datum/species/golem/cloth/spec_life(mob/living/carbon/human/H)
	if(H.fire_stacks < 1)
		H.adjust_fire_stacks(1) //always prone to burning
		if(!is_active_on(H) || H.stat == DEAD)
			return FALSE
	return ..()

/datum/species/golem/cloth/spec_death(gibbed, mob/living/carbon/human/H)
	if(gibbed || H.stat != DEAD || istype(H.loc, /obj/structure/cloth_pile))
		return
	if(H.on_fire)
		H.visible_message(span_danger("[H] сгорает дотла!"))
		H.dust(just_ash = TRUE)
		return
	var/turf/place = get_turf(H)
	if(!place)
		return
	H.visible_message(span_danger("[H] распадается на груду бинтов!"))
	new /obj/structure/cloth_pile(place, H, src)
	if(is_active_on(H))
		return ..()

/obj/structure/cloth_pile
	name = "pile of bandages"
	desc = "От бинтов исходит странная аура. Кажется, в них ещё теплится жизнь."
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "pile_bandages"
	armor_type = /datum/armor/cloth_pile
	max_integrity = 50
	resistance_flags = FLAMMABLE
	var/revive_time = 90 SECONDS
	var/mob/living/carbon/human/cloth_golem
	var/datum/species/golem/cloth/material
	var/reforming = FALSE

/obj/structure/cloth_pile/Initialize(mapload, mob/living/carbon/human/body, datum/species/golem/cloth/original)
	. = ..()
	if(!istype(original) || !original.is_active_on(body) || body.stat != DEAD || get_turf(body) != get_turf(src))
		return INITIALIZE_HINT_QDEL
	var/atom/origin = body.loc
	body.unequip_everything()
	if(QDELETED(src) || !original.is_active_on(body) || body.loc != origin || body.stat != DEAD || get_turf(body) != get_turf(src))
		return INITIALIZE_HINT_QDEL
	body.forceMove(src)
	if(QDELETED(src) || !original.is_active_on(body) || body.loc != src || body.stat != DEAD)
		return INITIALIZE_HINT_QDEL
	cloth_golem = body
	material = original
	RegisterSignals(body, list(COMSIG_PARENT_QDELETING, COMSIG_SPECIES_LOSS), PROC_REF(on_body_lost))
	// COMSIG_LIVING_REVIVE приходит до проверки возможности оживления.
	RegisterSignal(body, COMSIG_MOB_STATCHANGE, PROC_REF(on_status_changed))
	to_chat(body, span_notice("Вы собираете остатки жизненной силы, чтобы вновь восстать..."))
	addtimer(CALLBACK(src, PROC_REF(revive)), revive_time)

/obj/structure/cloth_pile/proc/holds_body()
	return !QDELETED(cloth_golem) && cloth_golem.loc == src && material?.is_active_on(cloth_golem)

/obj/structure/cloth_pile/proc/on_body_lost(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	if(body == cloth_golem)
		cloth_golem = null
		qdel(src)

/obj/structure/cloth_pile/proc/on_status_changed(mob/living/carbon/human/body, new_stat)
	SIGNAL_HANDLER
	if(body == cloth_golem && (reforming ? new_stat == DEAD : new_stat != DEAD))
		on_body_lost(body)

/obj/structure/cloth_pile/Exited(atom/movable/gone, atom/newloc)
	. = ..()
	if(gone == cloth_golem && !QDELETED(src))
		cloth_golem = null
		qdel(src)

/obj/structure/cloth_pile/Destroy()
	// Разрушение бинтов губит только исходный труп. Остальное содержимое переживает контейнер.
	var/mob/living/carbon/human/corpse = (holds_body() && !reforming && cloth_golem.stat == DEAD) ? cloth_golem : null
	cloth_golem = null
	material = null
	if(corpse)
		qdel(corpse)
	var/atom/destination = drop_location()
	for(var/atom/movable/entry as anything in contents.Copy())
		if(QDELETED(entry) || entry.loc != src)
			continue
		if(destination)
			entry.forceMove(destination)
		if(!QDELETED(entry) && entry.loc == src)
			entry.moveToNullspace()
	return ..()

/obj/structure/cloth_pile/burn()
	visible_message(span_danger("[src] сгорает дотла!"))
	new /obj/effect/decal/cleanable/ash(get_turf(src))
	return ..()

/obj/structure/cloth_pile/proc/revive()
	if(QDELETED(src) || reforming)
		return
	if(!holds_body() || cloth_golem.stat != DEAD)
		qdel(src)
		return
	if(cloth_golem.suiciding || HAS_TRAIT(cloth_golem, TRAIT_NOCLONE))
		// Сохраняем безжизненную кучу бинтов.
		var/mob/living/carbon/human/corpse = cloth_golem
		cloth_golem = null
		material = null
		qdel(corpse)
		return
	reforming = TRUE
	invisibility = INVISIBILITY_MAXIMUM
	new /obj/effect/temp_visual/mummy_animation(get_turf(src))
	if(!holds_body() || !cloth_golem.revive(full_heal = TRUE, admin_revive = TRUE) || !holds_body() || cloth_golem.stat == DEAD)
		qdel(src)
		return
	cloth_golem.grab_ghost()
	if(!QDELETED(src))
		addtimer(CALLBACK(src, PROC_REF(finish_reforming)), 2 SECONDS)

/obj/structure/cloth_pile/proc/finish_reforming()
	if(QDELETED(src) || !reforming)
		return
	var/turf/destination = get_turf(src)
	if(holds_body() && cloth_golem.stat != DEAD && destination)
		var/mob/living/carbon/human/body = cloth_golem
		cloth_golem = null
		body.forceMove(destination)
		if(material?.is_active_on(body) && body.stat != DEAD && body.loc == destination)
			body.visible_message(span_danger("Бинты сплетаются, и из них восстаёт [body]!"), span_userdanger("Ваше тело восстановилось!"))
	qdel(src)

/obj/structure/cloth_pile/attackby(obj/item/P, mob/living/carbon/human/user, params)
	. = ..()

	if(QDELETED(src) || QDELETED(P) || (resistance_flags & ON_FIRE))
		return

	if(P.get_temperature())
		visible_message(span_danger("[src] вспыхивает!"))
		fire_act()

/datum/species/golem/plastic
	name = "Plastic Golem"
	id = "plastic golem"
	prefix = "Plastic"
	special_names = null
	fixed_mut_color = "fff"
	info_text = "As a <span class='danger'>Plastic Golem</span>, you are capable of ventcrawling and passing through plastic flaps as long as you are naked."

/datum/species/golem/plastic/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	. = ..()
	if(is_active_on(C))
		C.AddComponent(/datum/component/sourced_effect/ventcrawling, src, VENTCRAWLER_NUDE)

/datum/species/golem/bronze
	name = "Bronze Golem"
	id = "bronze golem"
	prefix = "Bronze"
	special_names = list("Bell")
	fixed_mut_color = "cd7f32"
	info_text = "As a <span class='danger'>Bronze Golem</span>, you are very resistant to loud noises, and make loud noises if something hard hits you, however this ability does hurt your hearing."
	special_step_sounds = list('sound/machines/clockcult/integration_cog_install.ogg', 'sound/magic/clockwork/fellowship_armory.ogg' )
	attack_verb = "bonk"
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/golem),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/golem),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears/bronze/golem),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/golem),
			),
			ORGAN_SLOT_ADAMANTINE_RESONATOR = new /datum/organ_socket/organ(/obj/item/organ/adamantine_resonator, regenerates = FALSE),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/golem),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/golem),
		),
	)
	var/last_gong_time = 0
	var/gong_cooldown = 150

/datum/species/golem/bronze/bullet_act(obj/item/projectile/P, mob/living/carbon/human/H)
	if(!(world.time > last_gong_time + gong_cooldown))
		return ..()
	if(P.flag == BULLET || P.flag == BOMB)
		gong(H)
		return ..()

/datum/species/golem/bronze/spec_hitby(atom/movable/AM, mob/living/carbon/human/H)
	..()
	if(world.time > last_gong_time + gong_cooldown)
		gong(H)

/datum/species/golem/bronze/spec_attack_hand(mob/living/carbon/human/M, mob/living/carbon/human/H, datum/martial_art/attacker_style, act_intent, unarmed_attack_flags)
	..()
	if(world.time > last_gong_time + gong_cooldown && act_intent != INTENT_HELP)
		gong(H)

/datum/species/golem/bronze/spec_attacked_by(obj/item/I, mob/living/user, obj/item/bodypart/affecting, intent, mob/living/carbon/human/H)
	. = ..()
	if(world.time > last_gong_time + gong_cooldown)
		gong(H)

/datum/species/golem/bronze/on_hit(obj/item/projectile/P, mob/living/carbon/human/H)
	..()
	if(world.time > last_gong_time + gong_cooldown)
		gong(H)

/datum/species/golem/bronze/proc/gong(mob/living/carbon/human/H)
	last_gong_time = world.time
	for(var/mob/living/M in get_hearers_in_view(7,H))
		if(M.stat == DEAD)	//F
			return
		if(M == H)
			H.show_message("<span class='narsiesmall'>You cringe with pain as your body rings around you!</span>", MSG_AUDIBLE)
			H.playsound_local(H, 'sound/effects/gong.ogg', 100, TRUE)
			H.soundbang_act(2, 0, 100, 1)
			H.jitteriness += 7
		var/distance = max(0,get_dist(get_turf(H),get_turf(M)))
		switch(distance)
			if(0 to 1)
				M.show_message("<span class='narsiesmall'>GONG!</span>", MSG_AUDIBLE)
				M.playsound_local(H, 'sound/effects/gong.ogg', 100, TRUE)
				M.soundbang_act(1, 0, 30, 3)
				M.confused += 10
				M.jitteriness += 4
				SEND_SIGNAL(M, COMSIG_ADD_MOOD_EVENT, "gonged", /datum/mood_event/loud_gong)
			if(2 to 3)
				M.show_message("<span class='cult'>GONG!</span>", MSG_AUDIBLE)
				M.playsound_local(H, 'sound/effects/gong.ogg', 75, TRUE)
				M.soundbang_act(1, 0, 15, 2)
				M.jitteriness += 3
				SEND_SIGNAL(M, COMSIG_ADD_MOOD_EVENT, "gonged", /datum/mood_event/loud_gong)
			else
				M.show_message("<span class='warning'>GONG!</span>", MSG_AUDIBLE)
				M.playsound_local(H, 'sound/effects/gong.ogg', 50, TRUE)


/datum/species/golem/cardboard //Faster but weaker, can also make new shells on its own
	name = "Cardboard Golem"
	id = "cardboard golem"
	prefix = "Cardboard"
	special_names = list("Box")
	info_text = "As a <span class='danger'>Cardboard Golem</span>, you aren't very strong, but you are a bit quicker and can easily create more brethren by using cardboard on yourself."
	species_traits = list(NOBLOOD,NO_UNDERWEAR,NOGENITALS,NOAROUSAL,MUTCOLORS)
	inherent_traits = list(GOLEM_FLAMMABLE_TRAITS)
	fixed_mut_color = "ffffff"
	limbs_id = "c_golem" //special sprites
	attack_verb = "bash"
	armor = 25
	burnmod = 1.25
	heatmod = 2
	speedmod = 1.5
	punchdamagelow = 4
	punchstunthreshold = 7
	punchdamagehigh = 8
	var/last_creation = 0
	var/brother_creation_cooldown = 30 SECONDS

#define GOLEM_SHELL_SHEETS 10

/datum/species/golem/cardboard/spec_attacked_by(obj/item/I, mob/living/user, obj/item/bodypart/affecting, intent, mob/living/carbon/human/H)
	. = ..()
	var/obj/item/stack/sheet/cardboard/sheets = I
	if(user != H || !istype(sheets) || !is_active_on(H) || QDELETED(sheets) || sheets.loc != H || H.get_active_held_item() != sheets || last_creation + brother_creation_cooldown > world.time)
		return
	if(sheets.amount < GOLEM_SHELL_SHEETS)
		to_chat(H, span_warning("Вам не хватает картона!"))
		return FALSE
	var/datum/mind/person = H.mind
	var/creator = owner
	to_chat(H, span_notice("Вы начинаете собирать оболочку картонного голема."))
	if(!do_after(user, 3 SECONDS, target = H))
		return
	if(!is_active_on(H) || H.mind != person || H.incapacitated() || creator != owner || last_creation + brother_creation_cooldown > world.time)
		return
	if(QDELETED(sheets) || sheets.loc != H || H.get_active_held_item() != sheets || !H.loc)
		return
	var/atom/location = H.loc
	if(sheets.amount < GOLEM_SHELL_SHEETS || !sheets.use(GOLEM_SHELL_SHEETS))
		to_chat(H, span_warning("Вам не хватает картона!"))
		return FALSE
	last_creation = world.time
	new /obj/effect/mob_spawn/human/golem/servant(location, /datum/species/golem/cardboard, creator)
	if(!QDELETED(H))
		to_chat(H, span_notice("Вы собрали оболочку картонного голема."))

#undef GOLEM_SHELL_SHEETS

/datum/species/golem/leather
	name = "Leather Golem"
	id = "leather golem"
	special_names = list("Face", "Man", "Belt") //Ah dude 4 strength 4 stam leather belt AHHH
	inherent_traits = list(GOLEM_FLAMMABLE_TRAITS, TRAIT_STRONG_GRABBER)
	prefix = "Leather"
	fixed_mut_color = "624a2e"
	info_text = "As a <span class='danger'>Leather Golem</span>, you are flammable, but you can grab things with incredible ease, allowing all your grabs to start at a strong level."
	attack_verb = "whipp"
	grab_sound = 'sound/weapons/whipgrab.ogg'
	attack_sound = 'sound/weapons/whip.ogg'

/datum/species/golem/durathread
	name = "Durathread Golem"
	id = "durathread golem"
	prefix = "Cloth"
	limbs_id = "d_golem"
	special_names = list("Boll","Weave")
	species_traits = list(NOBLOOD,NO_UNDERWEAR,NOEYES)
	fixed_mut_color = null
	inherent_traits = list(GOLEM_FLAMMABLE_TRAITS)
	info_text = "As a <span class='danger'>Durathread Golem</span>, your strikes will cause those your targets to start choking, but your woven body won't withstand fire as well."

/datum/species/golem/durathread/spec_unarmedattacked(mob/living/carbon/human/user, mob/living/carbon/human/target)
	. = ..()
	target.apply_status_effect(STATUS_EFFECT_CHOKINGSTRAND)

/datum/species/golem/bone
	name = "Bone Golem"
	id = "bone golem"
	say_mod = "rattles"
	prefix = "Bone"
	limbs_id = "b_golem"
	special_names = list("Head", "Broth", "Fracture", "Rattler", "Appetit")
	liked_food = GROSS | MEAT | RAW
	toxic_food = null
	inherent_biotypes = MOB_UNDEAD|MOB_HUMANOID
	sexes = FALSE
	fixed_mut_color = "ffffff"
	attack_verb = "rattl"
	species_traits = list(NOBLOOD,NO_UNDERWEAR,NOGENITALS,NOAROUSAL,MUTCOLORS)
	inherent_traits = list(GOLEM_STANDARD_TRAITS, TRAIT_FAKEDEATH, TRAIT_CALCIUM_HEALER)
	info_text = "As a <span class='danger'>Bone Golem</span>, You have a powerful spell that lets you chill your enemies with fear, and milk heals you! Just make sure to watch our for bone-hurting juice."

	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/golem),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/golem),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears/golem),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/bone),
			),
			ORGAN_SLOT_ADAMANTINE_RESONATOR = new /datum/organ_socket/organ(/obj/item/organ/adamantine_resonator, regenerates = FALSE),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/golem),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/golem),
		),
	)
/datum/species/golem/bone/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	. = ..()
	if(ishuman(C))
		grant_species_action(C, /datum/action/innate/bonechill)

/datum/action/innate/bonechill
	name = "Bone Chill"
	desc = "Rattle your bones and strike fear into your enemies!"
	check_flags = AB_CHECK_CONSCIOUS
	icon_icon = 'icons/mob/actions/actions_spells.dmi'
	button_icon_state = "bonechill"
	var/cooldown = 600
	var/last_use
	var/snas_chance = 3

/datum/action/innate/bonechill/Activate()
	if(world.time < last_use + cooldown)
		to_chat("<span class='notice'>You aren't ready yet to rattle your bones again</span>")
		return
	owner.visible_message("<span class='warning'>[owner] rattles [owner.ru_ego()] bones harrowingly.</span>", "<span class='notice'>You rattle your bones</span>")
	last_use = world.time
	if(prob(snas_chance))
		playsound(get_turf(owner),'sound/magic/RATTLEMEBONES2.ogg', 100)
		if(ishuman(owner))
			var/mob/living/carbon/human/H = owner
			var/mutable_appearance/badtime = mutable_appearance('icons/mob/human_parts.dmi', "b_golem_eyes", -FIRE_LAYER-0.5)
			badtime.appearance_flags = RESET_COLOR
			H.overlays_standing[FIRE_LAYER+0.5] = badtime
			H.apply_overlay(FIRE_LAYER+0.5)
			addtimer(CALLBACK(H, TYPE_PROC_REF(/mob/living/carbon, remove_overlay), FIRE_LAYER+0.5), 25)
	else
		playsound(get_turf(owner),'sound/magic/RATTLEMEBONES.ogg', 100)
	for(var/mob/living/L in orange(7, get_turf(owner)))
		if((L.mob_biotypes & MOB_UNDEAD) || isgolem(L) || HAS_TRAIT(L, TRAIT_RESISTCOLD))
			return //Do not affect our brothers

		to_chat(L, "<span class='cultlarge'>A spine-chilling sound chills you to the bone!</span>")
		L.apply_status_effect(/datum/status_effect/bonechill)
		SEND_SIGNAL(L, COMSIG_ADD_MOOD_EVENT, "spooked", /datum/mood_event/spooked)

// Материальные узлы сохраняют обычные последствия повреждения и извлечения, но не гниют.
/obj/item/organ/brain/golem
	name = "animating core"
	desc = "Пробуждённое ядро голема. Хранит личность и управляет материальным телом; без него тело не оживить."
	icon_state = "adamantine_resonator"
	organ_flags = ORGAN_VITAL | ORGAN_NO_SPOIL
	ru_name = "одушевляющее ядро"
	ru_name_capital = "Одушевляющее ядро"

/datum/body_modification/organ_brain_golem
	item_type = /obj/item/organ/brain/golem
	organ_policy = list(
		"base" = /obj/item/organ/brain/golem,
	)

/obj/item/organ/eyes/golem
	name = "mineral optical lattice"
	desc = "Светочувствительная решётка голема. Повреждение кристаллов нарушает зрение, а извлечение лишает тело визуального восприятия."
	organ_flags = ORGAN_NO_SPOIL
	blink_animation = FALSE
	ru_name = "минеральная зрительная решётка"
	ru_name_capital = "Минеральная зрительная решётка"

/datum/body_modification/organ_eyes_golem
	item_type = /obj/item/organ/eyes/golem
	organ_policy = list(
		"base" = /obj/item/organ/eyes/golem,
		"modifications" = list(/datum/organ_modification/light_filter, /datum/organ_modification/reinforced),
	)

/obj/item/organ/ears/golem
	name = "mineral acoustic lattice"
	desc = "Чувствительная к колебаниям решётка голема. Позволяет слышать звуки; перегрузка и разрушение нарушают слух."
	organ_flags = ORGAN_NO_SPOIL
	ru_name = "минеральная слуховая решётка"
	ru_name_capital = "Минеральная слуховая решётка"

/datum/body_modification/organ_ears_golem
	item_type = /obj/item/organ/ears/golem
	organ_policy = list(
		"base" = /obj/item/organ/ears/golem,
		"modifications" = list(/datum/organ_modification/hearing, /datum/organ_modification/reinforced),
	)

/obj/item/organ/ears/bronze/golem
	desc = "Бронзовые слуховые резонаторы голема. Устойчивы к громкому звуку, но собственный гонг всё ещё способен перегрузить их."
	organ_flags = ORGAN_NO_SPOIL
	ru_name = "бронзовые слуховые резонаторы"
	ru_name_capital = "Бронзовые слуховые резонаторы"

/datum/body_modification/organ_ears_bronze_golem
	item_type = /obj/item/organ/ears/bronze/golem
	organ_policy = list(
		"base" = /obj/item/organ/ears/bronze/golem,
		"modifications" = list(/datum/organ_modification/reinforced),
	)

/obj/item/organ/tongue/golem
	name = "mineral articulator"
	desc = "Подвижная минеральная структура, превращающая резонанс тела в разборчивую речь. Без неё голем теряет обычную артикуляцию."
	icon_state = "adamantine_cords"
	organ_flags = ORGAN_NO_SPOIL
	ru_name = "минеральный артикулятор"
	ru_name_capital = "Минеральный артикулятор"

/datum/body_modification/organ_tongue_golem
	item_type = /obj/item/organ/tongue/golem
	organ_policy = list(
		"base" = /obj/item/organ/tongue/golem,
		"modifications" = list(/datum/organ_modification/reinforced),
	)

/obj/item/organ/tongue/abductor/golem
	desc = "Минеральная коммуникационная матрица сплавного голема. Сохраняет настройку закрытого канала при извлечении и пересадке."
	organ_flags = ORGAN_NO_SPOIL
	ru_name = "сплавная коммуникационная матрица"
	ru_name_capital = "Сплавная коммуникационная матрица"

/datum/body_modification/organ_tongue_alloy_golem
	item_type = /obj/item/organ/tongue/abductor/golem
	organ_policy = list(
		"base" = /obj/item/organ/tongue/abductor/golem,
		"modifications" = list(/datum/organ_modification/reinforced),
	)

/obj/item/organ/liver/golem
	organ_flags = ORGAN_NO_SPOIL

/obj/item/organ/stomach/golem
	organ_flags = ORGAN_NO_SPOIL

#undef GOLEM_STANDARD_TRAITS
#undef GOLEM_CLOCKWORK_TRAITS
#undef GOLEM_FLAMMABLE_TRAITS
#undef GOLEM_COMMON_TRAITS
