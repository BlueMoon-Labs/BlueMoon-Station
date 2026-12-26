/*
	Probably the most snowflakey part for this mobs
	If someone can make this mob in any better way, you're completely free to do so (please do I beg you).
*/

// Гениталии переключаются вербом switch_gender ниже, как у простого вендиго
// (/mob/living/simple_animal/wendigo): базовые procs для carbon игнорируют
// vars has_* и смотрят органы, поэтому здесь возвращаем именно vars.
// Дефолтные значения vars заданы на типе в defines_init.dm.
/mob/living/carbon/wendigo/has_penis(nintendo)
	return has_penis

/mob/living/carbon/wendigo/has_strapon(nintendo)
	return FALSE

/mob/living/carbon/wendigo/has_anus(nintendo)
	return TRUE

/mob/living/carbon/wendigo/has_balls(nintendo)
	return has_balls

/mob/living/carbon/wendigo/has_vagina()
	return has_vagina

/mob/living/carbon/wendigo/has_belly(nintendo)
	return TRUE

/mob/living/carbon/wendigo/has_breasts(nintendo)
	return has_breasts

/mob/living/carbon/wendigo/has_butt(nintendo)
	return has_butt

// Порт switch_gender простого вендиго: те же варианты, плюс has_breasts,
// чтобы выбор Male/Female соответствовал фактическим гениталиям.
// fake_*_size не трогаем: это отдельный RP-кэш из examine/metabolization.
/mob/living/carbon/wendigo/verb/switch_gender()
	set name = "Switch Gender"
	set desc = "Позволяет вам установить свой пол."
	set category = "Wendigo"

	if(stat != CONSCIOUS)
		to_chat(usr, span_warning("You cannot toggle your gender while unconcious!"))
		return

	var/choice = tgui_alert(usr, "Select Gender.", "Gender", list("Both", "Male", "Female", "None"))

	switch(choice)
		if("Both")
			has_penis = TRUE
			has_balls = TRUE
			has_vagina = TRUE
			has_breasts = TRUE
			gender = PLURAL
		if("Male")
			has_penis = TRUE
			has_balls = TRUE
			has_vagina = FALSE
			has_breasts = FALSE
			gender = MALE
		if("Female")
			has_penis = FALSE
			has_balls = FALSE
			has_vagina = TRUE
			has_breasts = TRUE
			gender = FEMALE
		if("None")
			has_penis = FALSE
			has_balls = FALSE
			has_vagina = FALSE
			has_breasts = FALSE
			gender = NEUTER
