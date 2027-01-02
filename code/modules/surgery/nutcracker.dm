/obj/item/nutcracker
	name = "nutcracker"
	desc = "It seems quite oversized. You could probably even crush a watermelon with it."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "nutcracker"
	force = 10
	flags_1 = CONDUCT_1
	w_class = WEIGHT_CLASS_NORMAL
	attack_verb = list("smashed", "beaten", "crushed")

//It's a bit of a clusterfuck, but if someone wants, it can be easily repurposed to work on other limbs too.
/obj/item/nutcracker/attack(mob/living/carbon/M, mob/living/carbon/user)
	. = ..()
	var/target_zone = BODY_ZONE_HEAD
	if(!istype(M) || QDELETED(M) || QDELETED(user) || !get_turf(M) || M == user || user.zone_selected != target_zone)
		return
	var/obj/item/bodypart/target_limb = M.get_bodypart(target_zone)
	if(!target_limb)
		to_chat(user, "<span class='notice'>[M] has no [parse_zone(target_zone)]!</span>")
		return
	if(!get_location_accessible(M, target_zone))
		to_chat(user, "<span class='notice'>Expose [M]\s head before trying to crush it!</span>")
		return

	M.visible_message("<span class='warning'>[user] is trying to crush [M]\s head with \the [src]!</span>")

	var/crush_time = max(0, 400 - target_limb.brute_dam*2)
	if(!do_mob(user, M, crush_time) || !surgery_access_valid(user, M, src, target_zone) || QDELETED(target_limb) || M.get_bodypart(target_zone) != target_limb)
		return
	if(!get_location_accessible(M, target_zone, target_limb))
		to_chat(user, span_notice("Сначала обнажите голову [M]!"))
		return
	M.visible_message(span_warning("Голова [M] с треском раскалывается под давлением [src]!"))
	M.gib_head()

/obj/item/nutcracker/suicide_act(mob/living/carbon/user)
	var/obj/item/bodypart/target_limb = user.get_bodypart("head")
	if(target_limb) //I mean like... for example lings can be still alive without heads.
		user.visible_message("<span class='suicide'>[user] is crushing [user.ru_ego()] own head with \the [src]! It looks like [user.p_theyre()] trying to commit suicide!</span>")
		if(do_after(user, 3 SECONDS) && !QDELETED(user) && !QDELETED(target_limb) && user.get_bodypart(BODY_ZONE_HEAD) == target_limb)
			user.gib_head()
	else
		return
	return (BRUTELOSS)
