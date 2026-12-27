/obj/item/organ/ears
	name = "ears"
	ru_name = "уши"
	ru_name_capital = "Уши"
	icon_state = "ears"
	desc = "Ухо состоит из трёх частей: внутренней, средней и наружной. В норме видна только одна из них."
	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EARS
	gender = PLURAL

	healing_factor = STANDARD_ORGAN_HEALING
	decay_factor = STANDARD_ORGAN_DECAY

	low_threshold_passed = "<span class='info'>Your ears begin to resonate with an internal ring sometimes.</span>"
	now_failing = "<span class='warning'>You are unable to hear at all!</span>"
	now_fixed = "<span class='info'>Noise slowly begins filling your ears once more.</span>"
	low_threshold_cleared = "<span class='info'>The ringing in your ears has died down.</span>"

	// `deaf` measures "ticks" of deafness. While > 0, the person is unable
	// to hear anything.
	var/deaf = 0

	// `damage` in this case measures long term damage to the ears, if too high,
	// the person will not have either `deaf` or `ear_damage` decrease
	// without external aid (earmuffs, drugs)

	//Resistance against loud noises
	var/bang_protect = 0
	// Multiplier for both long term and short term ear damage
	var/damage_multiplier = 1

/obj/item/organ/ears/on_life()
	. = ..()
	// genetic deafness prevents the body from using the ears, even if healthy
	if(owner && HAS_TRAIT(owner, TRAIT_DEAF))
		deaf = max(deaf, 1)
	else if(.) // if this organ is failing, do not clear deaf stacks.
		deaf = max(deaf - 1, 0)
		if(prob(damage / 20) && (damage > low_threshold))
			adjustEarDamage(0, 4)
			SEND_SOUND(owner, sound('sound/weapons/flash_ring.ogg'))
			to_chat(owner, "<span class='warning'>The ringing in your ears grows louder, blocking out any external noises for a moment.</span>")
	else if(!. && !deaf)
		deaf = 1	//stop being not deaf you deaf idiot

/obj/item/organ/ears/proc/restoreEars()
	deaf = 0
	damage = 0
	prev_damage = 0
	organ_flags &= ~ORGAN_FAILING

	var/mob/living/carbon/C = owner

	if(iscarbon(owner) && HAS_TRAIT(C, TRAIT_DEAF))
		deaf = 1
	var/mess = check_damage_thresholds()
	if(mess && owner)
		to_chat(owner, mess)

/obj/item/organ/ears/proc/adjustEarDamage(ddmg, ddeaf)
	if(owner.status_flags & GODMODE)
		return
	setOrganDamage(max(damage + (ddmg*damage_multiplier), 0))
	deaf = max(deaf + (ddeaf*damage_multiplier), 0)

/obj/item/organ/ears/proc/minimumDeafTicks(value)
	deaf = max(deaf, value)

/obj/item/organ/ears/jelly
	name = "core audiosomes"
	ru_name = "слуховые тельца ядра"
	ru_name_capital = "Слуховые тельца ядра"
	desc = "Группа органоидов в ядре слайма, улавливающих колебания и превращающих их в звук."
	zone = BODY_ZONE_CHEST
	organ_flags = ORGAN_UNREMOVABLE

/obj/item/organ/ears/invincible
	damage_multiplier = 0


/mob/proc/restoreEars()

/mob/living/carbon/restoreEars()
	var/obj/item/organ/ears/ears = getorgan(/obj/item/organ/ears)
	if(ears)
		ears.restoreEars()

/mob/proc/adjustEarDamage()

/mob/living/carbon/adjustEarDamage(ddmg, ddeaf)
	var/obj/item/organ/ears/ears = getorgan(/obj/item/organ/ears)
	if(ears)
		ears.adjustEarDamage(ddmg, ddeaf)

/mob/proc/minimumDeafTicks()

/mob/living/carbon/minimumDeafTicks(value)
	var/obj/item/organ/ears/ears = getorgan(/obj/item/organ/ears)
	if(ears)
		ears.minimumDeafTicks(value)


/obj/item/organ/ears/cat
	name = "cat ears"
	icon = 'icons/obj/clothing/hats.dmi'
	icon_state = "kitty"
	damage_multiplier = 2

/obj/item/organ/ears/cat/Insert(mob/living/carbon/human/H, special = 0, drop_if_replaced = TRUE)
	..()
	if(istype(H))
		color = H.hair_color
		H.dna.species.mutant_bodyparts["mam_ears"] = "Cat"
		H.dna.features["mam_ears"] = "Cat"
		H.update_body()

/obj/item/organ/ears/cat/Remove(special = FALSE)
	if(!QDELETED(owner) && ishuman(owner) && (owner.dna.features["mam_ears"] == "Cat"))
		var/mob/living/carbon/human/H = owner
		color = H.hair_color
		H.dna.features["mam_ears"] = "None"
		H.dna.species.mutant_bodyparts["mam_ears"] = "None"
		H.update_body()
	return ..()

/obj/item/organ/ears/bronze
	name = "tin ears"
	desc = "Крепкие уши бронзового голема. "
	damage_multiplier = 0.1 //STRONK
	bang_protect = 1 //Fear me weaklings.

/obj/item/organ/ears/cybernetic
	name = "cybernetic ears"
	icon_state = "ears-c"
	desc = "Простой кибернетический орган, имитирующий работу ушей."
	damage_multiplier = 0.9
	organ_flags = ORGAN_SYNTHETIC

/obj/item/organ/ears/cybernetic/upgraded
	name = "upgraded cybernetic ears"
	icon_state = "ears-c-u"
	desc = "Усовершенствованное кибернетическое ухо, превосходящее по характеристикам органическое."
	damage_multiplier = 0.5

/obj/item/organ/ears/cybernetic/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	damage += 0.15 * severity

/obj/item/organ/ears/ipc
	name = "audio sensor array"
	icon_state = "ears-c"
	desc = "Калиброванная микрофонная решетка, предназначенная для шасси IPC."
	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EARS
	gender = PLURAL
	organ_flags = ORGAN_SYNTHETIC

/obj/item/organ/ears/ipc/emp_act(severity)
	. = ..()
	if(!owner || . & EMP_PROTECT_SELF)
		return
	to_chat(owner, "<span class='warning'>Alert: Auditory systems corrupted!</span>")
	switch(severity)
		if(1 to 50)
			owner.Jitter(15)
			owner.Dizzy(15)
			owner.DefaultCombatKnockdown(40)

		if(50 to INFINITY)
			owner.Jitter(30)
			owner.Dizzy(30)
			owner.DefaultCombatKnockdown(80)
			deaf = max(deaf, 30)

	// BLUEMOON ADD START - шанс на перманентный выход из строя
	if(prob(10)) //Chance of permanent effects
		organ_flags |= ORGAN_SYNTHETIC_EMP //Starts organ faliure - gonna need replace soon
		if(HAS_TRAIT(owner, TRAIT_ROBOTIC_ORGANISM))
			to_chat(owner, span_userdanger("Fatal failure detected in \the [src] - Seek for replace immediately."))
	// BLUEMOON ADD END
