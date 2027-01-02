/obj/item/organ/heart/gland/slime
	true_name = "gastric animation galvanizer"
	cooldown_low = 600
	cooldown_high = 1200
	uses = -1
	icon_state = "slime"
	mind_control_uses = 1
	mind_control_duration = 2400

/obj/item/organ/heart/gland/slime/Insert(mob/living/carbon/M, special = 0, drop_if_replaced = TRUE)
	. = ..()
	if(!.)
		return
	M.grant_factions(src, "slime")
	if(owner == M && !QDELETED(M))
		M.grant_language(/datum/language/slime, source = REF(src))

/obj/item/organ/heart/gland/slime/Remove(special = FALSE)
	if(!QDELETED(owner))
		owner.remove_language(/datum/language/slime, source = REF(src))
	return ..()

/obj/item/organ/heart/gland/slime/activate()
	var/mob/living/carbon/body = owner
	to_chat(body, span_warning("Вас тошнит!"))
	body.vomit(20)
	if(owner != body || !ownerCheck())
		return

	var/mob/living/simple_animal/slime/Slime = new(get_turf(owner), "grey")
	Slime.add_friend(owner)
	Slime.set_slime_leader(owner)
