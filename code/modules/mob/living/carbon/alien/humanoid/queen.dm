/mob/living/carbon/alien/humanoid/royal
	//Common stuffs for Praetorian and Queen
	icon = 'icons/Xeno/castes/queen.dmi'
	var/rouny = FALSE // 1% пасхалка для королевы: спрайт Queen rouny
	status_flags = 0
	unique_name = 0
	pixel_x = -16
	maptext_height = 64
	maptext_width = 64
	bubble_icon = "alienroyal"
	mob_size = MOB_SIZE_LARGE
	layer = LARGE_MOB_LAYER //above most mobs, but below speechbubbles
	pressure_resistance = 200 //Because big, stompy xenos should not be blown around like paper.
	butcher_results = list(/obj/item/reagent_containers/food/snacks/meat/slab/xeno = 20, /obj/item/stack/sheet/animalhide/xeno = 3)
	can_ventcrawl = FALSE

	// Skyrat balance - xenomorph queen from Skyrat-SS13/Skyrat13
	meleeKnockdownPower = 125
	meleeSlashHumanPower = 50
	meleeSlashSAPower = 60

	var/alt_inhands_file = 'icons/Xeno/castes/queen.dmi'

	typing_indicator_state = /obj/effect/overlay/typing_indicator/additional/alien_royal

/mob/living/carbon/alien/humanoid/royal/can_inject(mob/user, error_msg, target_zone, penetrate_thick = FALSE, bypass_immunity = FALSE)
	return FALSE

/mob/living/carbon/alien/humanoid/royal/queen
	name = "alien queen"
	caste = "q"
	maxHealth = 400
	health = 400
	icon_state = "Queen Walking"
	var/eggsac = TRUE
	var/datum/action/maid/maidify_action
	var/obj/effect/proc_holder/alien/royal/queen/promote/promote

/datum/movespeed_modifier/alien_queen_speed
	multiplicative_slowdown = 2

/mob/living/carbon/alien/humanoid/royal/queen/Initialize(mapload)
	if(prob(1))
		rouny = TRUE
	//there should only be one queen
	register_training_atom()
	for(var/mob/living/carbon/alien/humanoid/royal/queen/Q in GLOB.carbon_list)
		if(Q == src || Q.training_origin != training_origin)
			continue
		if(Q.stat == DEAD)
			continue
		if(Q.client)
			name = "alien princess ([rand(1, 999)])"	//if this is too cutesy feel free to change it/remove it.
			break

	real_name = src.name

	AddSpell(new /obj/effect/proc_holder/spell/aoe_turf/repulse/xeno(src))
	promote = new(null)
	AddAbility(promote)
	if(caste != "qmaid")
		maidify_action = new()
		maidify_action.Grant(src)
	. = ..()
	add_movespeed_modifier(/datum/movespeed_modifier/alien_queen_speed)
	return

/mob/living/carbon/alien/humanoid/royal/queen/Destroy()
	RemoveAbility(promote)
	QDEL_NULL(promote)
	QDEL_NULL(maidify_action)
	return ..()

/mob/living/carbon/alien/humanoid/royal/queen/create_internal_organs()
	internal_organs += new /obj/item/organ/alien/plasmavessel/large/queen
	internal_organs += new /obj/item/organ/alien/resinspinner
	internal_organs += new /obj/item/organ/alien/acid
	internal_organs += new /obj/item/organ/alien/neurotoxin
	if(eggsac)
		internal_organs += new /obj/item/organ/alien/eggsac
	..()

//Queen verbs
/obj/effect/proc_holder/alien/lay_egg
	name = "Lay Egg"
	desc = "Lay an egg to produce huggers to impregnate prey with. Costs 75 Plasma."
	plasma_cost = 75
	check_turf = TRUE
	action_icon_state = "alien_egg"

/obj/effect/proc_holder/alien/lay_egg/fire(mob/living/carbon/user)
	if(locate(/obj/structure/alien/egg) in get_turf(user))
		to_chat(user, "<span class='alertalien'>There's already an egg here.</span>")
		return FALSE

	var/turf/site = user.loc
	if(!istype(site) || !check_vent_block(user) || !cost_check(check_turf, user) || user.loc != site || (locate(/obj/structure/alien/egg) in site) || !antag_training_brood_room(user, 2))
		return FALSE

	if(!pay_cost(user))
		return FALSE
	user.visible_message(span_alertalien("[user] откладывает яйцо!"))
	var/obj/structure/alien/egg/egg = new(site)
	antag_training_claim_brood(user, list(egg, egg.child))
	return TRUE

//Button to let queen choose her praetorian.
/obj/effect/proc_holder/alien/royal/queen/promote
	name = "Create Royal Parasite"
	desc = "Produce a royal parasite to grant one of your children the honor of being your Praetorian. Costs 500 Plasma."
	plasma_cost = 500 //Plasma cost used on promotion, not spawning the parasite.

	action_icon_state = "alien_queen_promote"



/obj/effect/proc_holder/alien/royal/queen/promote/fire(mob/living/carbon/alien/user)
	var/obj/item/queenpromote/prom
	if(get_alien_type(/mob/living/carbon/alien/humanoid/royal/praetorian, user))
		to_chat(user, "<span class='noticealien'>You already have a Praetorian!</span>")
		return FALSE
	else
		for(prom in user)
			to_chat(user, "<span class='noticealien'>You discard [prom].</span>")
			qdel(prom)
			return FALSE

		prom = new (user.loc)
		if(!user.put_in_active_hand(prom, 1))
			to_chat(user, "<span class='warning'>You must empty your hands before preparing the parasite.</span>")
			return FALSE
		else //Just in case telling the player only once is not enough!
			to_chat(user, "<span class='noticealien'>Use the royal parasite on one of your children to promote her to Praetorian!</span>")
	return FALSE

/obj/item/queenpromote
	name = "\improper royal parasite"
	desc = "Inject this into one of your grown children to promote her to a Praetorian!"
	icon_state = "alien_medal"
	item_flags = ABSTRACT | DROPDEL
	icon = 'icons/mob/alien.dmi'

/obj/item/queenpromote/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, ABSTRACT_ITEM_TRAIT)

/obj/item/queenpromote/proc/can_promote(mob/living/carbon/alien/humanoid/target, mob/living/carbon/alien/humanoid/user, datum/mind/queen_mind, datum/body_store/plasma/payment)
	return !QDELETED(src) && !QDELETED(user) && !QDELETED(target) && loc == user && user.mind == queen_mind && user.stat == CONSCIOUS \
		&& user.training_origin == target.training_origin && user.Adjacent(target) && payment.connected_to(user) && user.plasma_storage() == payment \
		&& !get_alien_type(/mob/living/carbon/alien/humanoid/royal/praetorian, user)

/obj/item/queenpromote/attack(mob/living/M, mob/living/carbon/alien/humanoid/user)
	if(!istype(user) || !isalienadult(M) || isalienroyal(M) || M == user)
		to_chat(user, span_noticealien("Повысить можно только взрослого члена улья, не принадлежащего к королевской касте."))
		return
	if(get_alien_type(/mob/living/carbon/alien/humanoid/royal/praetorian, user))
		to_chat(user, span_noticealien("В улье уже есть преторианец!"))
		return
	if(M.stat != CONSCIOUS || !M.mind || !M.key)
		to_chat(user, span_warning("Для повышения член улья должен быть в сознании и отзываться на ваш зов."))
		return
	var/datum/mind/queen_mind = user.mind
	var/datum/body_store/plasma/payment = user.plasma_storage()
	var/obj/effect/proc_holder/alien/royal/queen/promote/power = /obj/effect/proc_holder/alien/royal/queen/promote
	var/cost = initial(power.plasma_cost)
	if(!payment || !payment.reserve(user, cost))
		to_chat(user, span_noticealien("Для повышения нужно [cost] ед. плазмы."))
		return
	var/mob/living/carbon/alien/humanoid/target = M
	var/datum/callback/check = CALLBACK(src, PROC_REF(can_promote), target, user, queen_mind, payment)
	var/mob/living/carbon/alien/promoted
	if(check.Invoke())
		promoted = target.alien_evolve(/mob/living/carbon/alien/humanoid/royal/praetorian, check, FALSE)
	if(!QDELETED(payment))
		payment.settle(cost, !!promoted)
	if(!promoted)
		return
	to_chat(promoted, span_noticealien("Королева возвела вас в ранг преторианца!"))
	qdel(src)

/obj/item/queenpromote/attack_self(mob/user)
	to_chat(user, "<span class='noticealien'>You discard [src].</span>")
	qdel(src)
