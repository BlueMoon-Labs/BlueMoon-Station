/obj/item/chastity_hypno/watch
	name = "Hypnotic Chastity Watch"
	icon = 'modular_splurt/icons/obj/silver_pocketwatch.dmi'
	icon_state = "pocketwatch"
	item_state = "pocketwatch"
	w_class = WEIGHT_CLASS_SMALL
	throw_speed = 3
	var/mob/living/carbon/subject = null
	var/closed = FALSE

/obj/item/chastity_hypno/watch/ui_status(mob/user)
	if(can_interact(user) && subject)
		if(!subject.IsSleeping())
			to_chat(user, "[subject] is awake and no longer under hypnosis!")
			subject = null
			return UI_CLOSE
		return ..()

	return UI_CLOSE

/obj/item/chastity_hypno/watch/attack(mob/living/carbon/human/H, mob/living/user)
	if(closed)
		return
	if(H.IsSleeping())
		to_chat(user, "You can't hypnotize [H] whilst they're asleep!")
		return

	user.visible_message("<span class='warning'>[user] begins to mesmerizingly wave [src] like a pendulum before [H]'s very eyes!</span>")

	if(!do_mob(user, H, 12 SECONDS))
		return
	if(!(user in view(1, loc)))
		return

	if(!CHECK_BITFIELD(H.client?.prefs.cit_toggles, HYPNO))
		to_chat(user, span_warning("[H] cannot be hypnotized — they have \"Lewd Hypno\" disabled in preferences."))
		to_chat(H, span_notice("You resist the watch — enable \"Lewd Hypno\" in game prefs to use this."))
		return

	var/response = tgui_alert(H, "Вы хотите погрузиться в гипнотический сон? Это позволит [user] давать вам гипнотические внушения.", "Гипноз", list("Да", "Нет"))

	if(response == "Да")
		H.visible_message("<span class='warning'>[H] falls into a deep slumber!</span>", "<span class ='danger'>Your eyelids gently shut as you fall into a deep slumber. All you can hear is [user]'s voice as you commit to following all of their suggestions</span>")

		// ignore_canstun: иначе TRAIT_SLEEPIMMUNE / блоки сна не дают статусу сна — ui_status сбрасывает subject и TGUI не открывается.
		H.SetSleeping(120 SECONDS, TRUE, TRUE)
		H.drowsyness = max(H.drowsyness, 40)
		if(!H.IsSleeping())
			to_chat(user, span_warning("[H] doesn't enter a hypnotic trance — they may be immune to sleep."))
			return
		subject = H
		ui_interact(user)
		return

	H.visible_message("<span class='warning'>[H]'s attention breaks, despite your attempts to hypnotize them! They clearly don't want this</span>", "<span class ='warning'>Your concentration breaks as you realise you have no interest in following [user]'s words!</span>")

/obj/item/chastity_hypno/watch/attack_self(mob/user)
	if(closed)
		return
	if(!subject)
		return

	. = ..()

/obj/item/chastity_hypno/watch/save()
	. = ..()
	if(!subject)
		return

	subject.visible_message("<span class='warning'>[subject] wakes up from their deep slumber!</span>", "<span class ='danger'>Your eyelids gently open as you see [usr]'s face staring back at you</span>")
	subject.SetSleeping(0)
	hypno(subject)
	subject = null

/obj/item/chastity_hypno/watch/AltClick(mob/user)
	if(icon_state == "pocketwatch")
		icon_state = "pocketwatch_closed"
		item_state = "pocketwatch_closed"
		desc = "Изысканные карманные часы с завораживающей серебряной гравировкой. Однако крышка закрыта и циферблата не видно..."
		closed = TRUE
		return

	icon_state = "pocketwatch"
	item_state = "pocketwatch"
	desc = "Изысканные карманные часы с очаровательной серебряной гравировкой и очаровательным циферблатом..."
	closed = FALSE
