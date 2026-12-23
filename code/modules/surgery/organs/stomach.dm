/obj/item/organ/stomach
	name = "stomach"
	ru_name = "желудок"
	ru_name_capital = "Желудок"
	icon_state = "stomach"
	w_class = WEIGHT_CLASS_NORMAL
	zone = BODY_ZONE_CHEST
	slot = ORGAN_SLOT_STOMACH
	attack_verb = list("gored", "squished", "slapped", "digested")
	desc = "Онака га сюит имасу."
	var/disgust_metabolism = 1
	var/operated = FALSE	//whether we can still have our damages fixed through surgery

	healing_factor = STANDARD_ORGAN_HEALING
	decay_factor = STANDARD_ORGAN_DECAY

	low_threshold_passed = "<span class='info'>Your stomach flashes with pain before subsiding. Food doesn't seem like a good idea right now.</span>"
	high_threshold_passed = "<span class='warning'>Your stomach flares up with constant pain- you can hardly stomach the idea of food right now!</span>"
	high_threshold_cleared = "<span class='info'>The pain in your stomach dies down for now, but food still seems unappealing.</span>"
	low_threshold_cleared = "<span class='info'>The last bouts of pain in your stomach have died out.</span>"

/obj/item/organ/stomach/on_life()
	. = ..()
	if(!owner)
		return
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		if(.)
			H.dna.species.handle_digestion(H)
			H.dna.species.handle_thirst(H)
		handle_disgust(H)

	if(!damage)
		return
	var/datum/reagent/consumable/nutriment/Nutri = locate(/datum/reagent/consumable/nutriment) in owner.reagents.reagent_list
	if(!Nutri)
		return
	var/prob_divisor = damage > high_threshold ? 10 : 40
	if(prob((damage/prob_divisor) * (Nutri.volume**2)))
		owner.vomit(damage)
		to_chat(owner, "<span class='warning'>Your stomach reels in pain as you're incapable of holding down all that food!</span>")

/obj/item/organ/stomach/proc/handle_disgust(mob/living/carbon/human/H)
	if(H.disgust)
		var/pukeprob = 5 + 0.05 * H.disgust
		if(H.disgust >= DISGUST_LEVEL_GROSS)
			if(prob(10))
				H.stuttering += 1
				H.confused += 2
			if(prob(10) && !H.stat)
				to_chat(H, "<span class='warning'>You feel kind of iffy...</span>")
			H.jitteriness = max(H.jitteriness - 3, 0)
		if(H.disgust >= DISGUST_LEVEL_VERYGROSS)
			if(prob(pukeprob)) //iT hAndLeS mOrE ThaN PukInG
				H.confused += 2.5
				H.stuttering += 1
				H.vomit(10, 0, 1, 0, 1, 0)
				H.disgust -= (DISGUST_LEVEL_VERYGROSS/5)
			H.Dizzy(5)
		if(H.disgust >= DISGUST_LEVEL_DISGUSTED)
			if(prob(25))
				H.blur_eyes(3) //We need to add more shit down here

		H.adjust_disgust(-0.5 * disgust_metabolism)
	switch(H.disgust)
		if(0 to DISGUST_LEVEL_GROSS)
			H.clear_alert("disgust")
			H.clear_mood_event_if_set("disgust")
		if(DISGUST_LEVEL_GROSS to DISGUST_LEVEL_VERYGROSS)
			H.throw_alert("disgust", /atom/movable/screen/alert/gross)
			SEND_SIGNAL(H, COMSIG_ADD_MOOD_EVENT, "disgust", /datum/mood_event/gross)
		if(DISGUST_LEVEL_VERYGROSS to DISGUST_LEVEL_DISGUSTED)
			H.throw_alert("disgust", /atom/movable/screen/alert/verygross)
			SEND_SIGNAL(H, COMSIG_ADD_MOOD_EVENT, "disgust", /datum/mood_event/verygross)
		if(DISGUST_LEVEL_DISGUSTED to INFINITY)
			H.throw_alert("disgust", /atom/movable/screen/alert/disgusted)
			SEND_SIGNAL(H, COMSIG_ADD_MOOD_EVENT, "disgust", /datum/mood_event/disgusted)

/obj/item/organ/stomach/Remove(special = FALSE)
	var/mob/living/carbon/human/H = owner
	if(H && istype(H))
		H.clear_alert("disgust")
		SEND_SIGNAL(H, COMSIG_CLEAR_MOOD_EVENT, "disgust")
	..()

/obj/item/organ/stomach/slime
	name = "macrolysosome" //an original cell has multiple lysosomes, but in this case a slimeperson only really has one... a big one? probably give it "macro" in the name.
	icon_state = "stomach-s"
	desc = "Органелла человека-слизня, напоминающая желудок. Расщепляет, то есть переваривает, макромолекулы. Или еду и напитки."

/obj/item/organ/stomach/fly
	name = "insectoid stomach"
	icon_state = "stomach-x" //xenomorph liver? It's just a black liver so it fits.
	desc = "Мутантный желудок, приспособленный к уникальному рациону мухочеловека."

/obj/item/organ/stomach/plasmaman
	name = "digestive crystal"
	icon_state = "stomach-p"
	desc = "Странный кристалл, отвечающий за метаболизм невидимой энергетической силы, питающей плазмамены."

/obj/item/organ/stomach/cybernetic
	name = "basic cybernetic stomach"
	icon_state = "stomach-c"
	desc = "Базовое устройство, имитирующее функции человеческого желудка."
	organ_flags = ORGAN_SYNTHETIC
	maxHealth = STANDARD_ORGAN_THRESHOLD * 0.5
	var/emp_vulnerability = 1 //The value the severity of emps are divided by to determine the likelihood of permanent damage.

/obj/item/organ/stomach/cybernetic/tier2
	name = "cybernetic stomach"
	icon_state = "stomach-c-u"
	desc = "Электронное устройство, имитирующее функции желудка человека. С отвратительной едой справляется немного лучше."
	maxHealth = 1.5 * STANDARD_ORGAN_THRESHOLD
	disgust_metabolism = 2
	emp_vulnerability = 2

/obj/item/organ/stomach/cybernetic/tier3
	name = "upgraded cybernetic stomach"
	icon_state = "stomach-c-u2"
	desc = "Усовершенствованная версия кибернетического желудка, созданная для дальнейшего улучшения органических желудков. Отлично справляется с отвратительной едой."
	maxHealth = 2 * STANDARD_ORGAN_THRESHOLD
	disgust_metabolism = 3
	emp_vulnerability = 3

/obj/item/organ/stomach/cybernetic/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	// У базовой модели риск малого взрыва растёт с силой ЭМИ: 50% при severity 100.
	try_basic_cybernetic_detonation(severity * 0.5)
	if(!COOLDOWN_FINISHED(src, severe_cooldown)) //So we cant just spam emp to kill people.
		owner.vomit(stun = FALSE)
		COOLDOWN_START(src, severe_cooldown, 10 SECONDS)
	if(prob(severity/emp_vulnerability))	//Chance of permanent effects
		organ_flags |= ORGAN_SYNTHETIC_EMP //Starts organ faliure - gonna need replacing soon.

#define SYNTH_LOW_BATTERY_PERCENT 20
#define SYNTH_SHUTDOWN_RANGE 3

/obj/item/organ/stomach/ipc
	name = "ipc cell"
	icon_state = "stomach-ipc"
	organ_flags = ORGAN_SYNTHETIC // BLUEMOON ADD - органы синтетиков не должны гнить и должны быть подвержены ЭМИ
	var/battery_depleted = FALSE
	var/low_battery_warned = FALSE

/obj/item/organ/stomach/ipc/Insert(mob/living/carbon/M, special = 0, drop_if_replaced = TRUE)
	. = ..()
	if(owner)
		RegisterSignal(owner, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, PROC_REF(charge))
		update_battery_state()

/obj/item/organ/stomach/ipc/Remove(mob/living/carbon/M, special = 0)
	UnregisterSignal(owner, COMSIG_PROCESS_BORGCHARGER_OCCUPANT)
	low_battery_warned = FALSE
	if(battery_depleted && owner && owner.stat != DEAD)
		battery_depleted = FALSE
		set_owner_unconscious(FALSE, FALSE)
	. = ..()

/obj/item/organ/stomach/ipc/proc/update_battery_state()
	if(!owner || owner.stat == DEAD)
		return
	var/mob/living/carbon/human/human = astype(owner, /mob/living/carbon/human)
	if(owner.nutrition > 0)
		if(battery_depleted)
			if(human && !human.synth_battery)
				return
			battery_depleted = FALSE
			set_owner_unconscious(FALSE)
		if(!human?.synth_battery)
			return
		var/charge_percent = human.synth_battery.percent()
		if(charge_percent > SYNTH_LOW_BATTERY_PERCENT)
			low_battery_warned = FALSE
		else if(!low_battery_warned && owner.client)
			low_battery_warned = TRUE
			to_chat(owner, span_warning("Низкий заряд батареи ([CEILING(charge_percent, 1)]%). Подключитесь к зарядной станции."))
			SEND_SOUND(owner, sound('sound/machines/synth_battery_low.ogg', volume = 40))
		return
	if(!battery_depleted)
		battery_depleted = TRUE
		var/battery_missing = human && !human.synth_battery
		low_battery_warned = !battery_missing
		owner.visible_message(
			span_warning(battery_missing ? "[owner] отключается без питания." : "[owner] отключается из-за разрядки батареи."),
			span_danger(battery_missing ? "Батарея извлечена! Системы отключаются." : "Батарея разряжена! Системы отключаются."),
			vision_distance = SYNTH_SHUTDOWN_RANGE,
		)
		playsound(owner, 'sound/machines/synth_battery_empty.ogg', 25, FALSE, extrarange = SYNTH_SHUTDOWN_RANGE - SOUND_RANGE, ignore_walls = FALSE, local_only = TRUE)
	set_owner_unconscious(TRUE)

#undef SYNTH_LOW_BATTERY_PERCENT
#undef SYNTH_SHUTDOWN_RANGE

/obj/item/organ/stomach/ipc/proc/set_owner_unconscious(depleted, notify = TRUE)
	if(depleted)
		owner.SetUnconscious(5 SECONDS, TRUE, TRUE)
	else
		owner.SetUnconscious(0, TRUE, TRUE)
		if(notify)
			to_chat(owner, span_notice("Батарея заряжена. Вы приходите в себя."))

/obj/item/organ/stomach/ipc/proc/charge(datum/source, amount, repairs)
	SIGNAL_HANDLER
	if(owner)
		owner.adjust_nutrition(amount / 10, NUTRITION_LEVEL_WELL_FED)
		update_battery_state()

/obj/item/organ/stomach/ipc/biogenerator
	name = "biogenerator"
	desc = "Биогенератор, перерабатывающий пищу в энергию для синтетика."
	icon_state = "stomach-ipc"
	organ_flags = ORGAN_SYNTHETIC
	/// Множитель энергии, извлекаемой из пищи: биогенератор эффективнее обычного метаболизма.
	var/charge_multiplier = 1.25

/obj/item/organ/stomach/ipc/on_life(seconds, times_fired)
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(ishuman(H) && H.synth_battery?.self_recharge)
		H.sync_synth_nutrition()
	update_battery_state()
	if(!.)
		return
	if(HAS_TRAIT(owner, TRAIT_ROBOTIC_ORGANISM) && owner.nutrition >= NUTRITION_LEVEL_FED)
		owner.satiety += 5	//We don't need to cap the value as it's already automatically capped during nutrition level handling. Also effectively only +4 as you lose 1 per life tick. 300 seconds of sufficient charge to reach full satiety.

/obj/item/organ/stomach/ipc/emp_act(severity)
	. = ..()
	if(!owner || . & EMP_PROTECT_SELF)
		return
	switch(severity)
		if(1 to 50)
			owner.adjust_nutrition(-50)
			to_chat(owner, span_warning("Тревога: обнаружена малая утечка энергии!"))
		if(50 to INFINITY)
			owner.adjust_nutrition(-100)
			to_chat(owner, span_warning("Тревога: обнаружена серьёзная утечка энергии!"))

/obj/item/organ/stomach/ethereal
	name = "biological battery"
	icon_state = "stomach-p" //Welp. At least it's more unique in functionaliy.
	desc = "Кристаллоподобный орган, хранящий электрический заряд эфирных существ."
	var/crystal_charge = ETHEREAL_CHARGE_FULL

/obj/item/organ/stomach/ethereal/on_life()
	..()
	adjust_charge(-ETHEREAL_CHARGE_FACTOR)

/obj/item/organ/stomach/ethereal/Insert(mob/living/carbon/M, special = 0, drop_if_replaced = TRUE)
	..()
	RegisterSignal(owner, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, PROC_REF(charge))
	RegisterSignal(owner, COMSIG_LIVING_ELECTROCUTE_ACT, PROC_REF(on_electrocute))

/obj/item/organ/stomach/ethereal/Remove(mob/living/carbon/M, special = 0)
	UnregisterSignal(owner, COMSIG_PROCESS_BORGCHARGER_OCCUPANT)
	UnregisterSignal(owner, COMSIG_LIVING_ELECTROCUTE_ACT)
	..()

/obj/item/organ/stomach/ethereal/proc/charge(datum/source, amount, repairs)
	adjust_charge(amount / 70)

/obj/item/organ/stomach/ethereal/proc/on_electrocute(datum/source, shock_damage, siemens_coeff = 1, flags = NONE)
	if(flags & SHOCK_ILLUSION)
		return
	adjust_charge(shock_damage * siemens_coeff * 2)
	to_chat(owner, "<span class='notice'>You absorb some of the shock into your body!</span>")

/obj/item/organ/stomach/ethereal/proc/adjust_charge(amount)
	crystal_charge = clamp(crystal_charge + amount, ETHEREAL_CHARGE_NONE, ETHEREAL_CHARGE_DANGEROUS)
