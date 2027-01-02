#define EGG_INCUBATION_TIME 120

/mob/living/simple_animal/hostile/headslug
	name = "headslug"
	desc = "Absolutely not de-beaked or harmless. Keep away from corpses."
	icon_state = "headcrab"
	icon_living = "headcrab"
	icon_dead = "headcrab_dead"
	gender = NEUTER
	health = 50
	maxHealth = 50
	melee_damage_lower = 5
	melee_damage_upper = 5
	attack_verb_continuous = "chomps"
	attack_verb_simple = "chomp"
	attack_sound = 'sound/weapons/bite.ogg'
	faction = list("creature")
	robust_searching = 1
	stat_attack = DEAD
	obj_damage = 0
	environment_smash = ENVIRONMENT_SMASH_NONE
	speak_emote = list("squeaks")
	var/datum/mind/origin
	var/egg_lain = 0
	gold_core_spawnable = NO_SPAWN //are you sure about this?? // CITADEL CHANGE, Yes.

/mob/living/simple_animal/hostile/headslug/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/ventcrawling, given_tier = VENTCRAWLER_ALWAYS)

/mob/living/simple_animal/hostile/headslug/proc/Infect(mob/living/carbon/victim)
	var/obj/item/organ/body_egg/changeling_egg/egg = new(victim)
	egg.Insert(victim)
	if(origin)
		egg.origin = origin
	else if(mind) // Let's make this a feature
		egg.origin = mind
	for(var/obj/item/organ/I in src)
		I.forceMove(egg)
	visible_message("<span class='warning'>[src] plants something in [victim]'s flesh!</span>", \
					"<span class='danger'>We inject our egg into [victim]'s body!</span>")
	egg_lain = 1

/mob/living/simple_animal/hostile/headslug/AttackingTarget()
	. = ..()
	if(. && !egg_lain && iscarbon(target) && !ismonkey(target))
		// Changeling egg can survive in aliens!
		var/mob/living/carbon/C = target
		if(C.stat == DEAD)
			if(HAS_TRAIT(C, TRAIT_XENO_HOST))
				to_chat(src, "<span class='userdanger'>A foreign presence repels us from this body. Perhaps we should try to infest another?</span>")
				return
			Infect(target)
			to_chat(src, "<span class='userdanger'>With our egg laid, our death approaches rapidly...</span>")
			addtimer(CALLBACK(src, PROC_REF(death)), 100)

/obj/item/organ/body_egg/changeling_egg
	name = "changeling egg"
	desc = "Twitching and disgusting."
	var/datum/mind/origin
	var/time
	var/hatching = FALSE

/obj/item/organ/body_egg/changeling_egg/egg_process()
	// Яйца генокрада продолжают развиваться в мёртвом теле.
	if(hatching)
		return
	time++
	if(time >= EGG_INCUBATION_TIME)
		hatching = TRUE
		INVOKE_ASYNC(src, PROC_REF(hatch), owner)

/obj/item/organ/body_egg/changeling_egg/proc/hatch(mob/living/carbon/host)
	if(QDELETED(src) || QDELETED(host) || owner != host)
		return
	Pop(host)
	if(QDELETED(src) || (owner && owner != host))
		return
	Remove()
	qdel(src)

/obj/item/organ/body_egg/changeling_egg/proc/Pop(mob/living/carbon/host = owner)
	if(QDELETED(src) || QDELETED(host) || owner != host)
		return
	var/mob/living/carbon/monkey/M = new(host)
	host.add_to_stomach(M)

	for(var/obj/item/organ/I in src)
		I.Insert(M, 1)

	if(origin && (origin.current ? (origin.current.stat == DEAD) : origin.get_ghost()))
		origin.transfer_to(M)
		var/datum/antagonist/changeling/C = origin.has_antag_datum(/datum/antagonist/changeling)
		if(!C)
			C = origin.add_antag_datum(/datum/antagonist/changeling/xenobio)
		if(QDELETED(src) || QDELETED(host) || owner != host || QDELETED(M) || QDELETED(C))
			return
		if(C.can_absorb_dna(host))
			C.add_new_profile(host)

		var/datum/action/changeling/humanform/hf = new
		C.purchasedpowers += hf
		C.regain_powers()
		if(QDELETED(src) || QDELETED(host) || owner != host || QDELETED(M) || QDELETED(origin))
			return
		M.key = origin.key
	if(!QDELETED(src) && !QDELETED(host) && owner == host)
		host.gib()

#undef EGG_INCUBATION_TIME
