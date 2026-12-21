/mob/living/carbon/wendigo/UnarmedAttack(atom/A, proximity)
	// Силовое вскрытие дверей, как у простого вендиго
	if(istype(A, /obj/machinery/door/airlock))
		var/obj/machinery/door/airlock/B = A
		try_open_airlock(B)
	else
		A.attack_hand(src)

/mob/living/carbon/wendigo/verb/wendigo_nom(mob/living/target in oview(1))
	set name = "Eat Mob"
	set category = "Vore"
	set desc = "Позволяет съесть кого-нибудь рядом."

	if(stat != CONSCIOUS)
		return
	if(!(target.vore_flags & DEVOURABLE))
		return
	return vore_attack(src, target, src)

/mob/living/carbon/wendigo/proc/try_open_airlock(obj/machinery/door/airlock/D)
	if(D.operating)
		return
	if(D.welded)
		to_chat(src, span_warning("The door is welded."))
	else if(D.locked)
		to_chat(src, span_warning("The door is bolted."))
	else if(D.allowed(src))
		if(D.density)
			D.open(TRUE)
		else
			D.close(TRUE)
		return TRUE
	else
		visible_message(span_danger("[src] forces the door!"))
		playsound(src.loc, "sparks", 100, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
		if(D.density)
			D.open(TRUE)
		else
			D.close(TRUE)
		return TRUE

/mob/living/carbon/wendigo/ObjBump(obj/O)
	if(istype(O, /obj/machinery/door/airlock))
		var/obj/machinery/door/airlock/L = O
		if(L.density) // must check density here, to avoid rapid bumping of an airlock that is in the process of opening, instantly forcing it closed
			return try_open_airlock(L)
	if(istype(O, /obj/machinery/door/firedoor))
		var/obj/machinery/door/firedoor/F = O
		if(F.density && !F.welded)
			F.open()
			return 1
	. = ..()

/mob/living/carbon/wendigo/canUseTopic(atom/movable/M, be_close=FALSE, no_dextery=FALSE, no_tk=FALSE, check_resting=FALSE, silent = FALSE)
	if(incapacitated() || lying)
		if(!silent)
			to_chat(src, "<span class='warning'>You can't do that right now!</span>")
		return FALSE
	if(be_close && !in_range(M, src))
		if(!silent)
			to_chat(src, "<span class='warning'>You are too far away!</span>")
		return FALSE
	return TRUE
