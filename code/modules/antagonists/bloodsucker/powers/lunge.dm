

/datum/action/cooldown/bloodsucker/lunge
	name = "Predatory Lunge"
	desc = "Приготовьтесь схватить свою жертву."
	button_icon_state = "power_lunge"
	bloodcost = 20
	cooldown_time = 70
	bloodsucker_can_buy = TRUE
	warn_constant_cost = TRUE
	amToggle = TRUE
	var/leap_skill_mod = 5

/datum/action/cooldown/bloodsucker/lunge/Destroy()
	. = ..()
	UnregisterSignal(owner, COMSIG_CARBON_TACKLED)

/datum/action/cooldown/bloodsucker/lunge/ActivatePower()
	var/mob/living/carbon/user = owner
	var/datum/antagonist/bloodsucker/B = user.mind.has_antag_datum(ANTAG_DATUM_BLOODSUCKER)
	var/datum/component/tackler/T = user.LoadComponent(/datum/component/tackler)
	T.stamina_cost = 50
	T.base_knockdown = 3 SECONDS
	T.range = 4
	T.speed = 0.8
	T.skill_mod = 5 //Monstrous tackling
	T.max_roll = INFINITY
	T.min_distance = 2
	active = TRUE
	user.toggle_throw_mode()
	RegisterSignal(user, COMSIG_CARBON_TACKLED, PROC_REF(DelayedDeactivatePower))
	var/activation_revision = owner_revision
	while(activation_revision == owner_revision && !QDELETED(B) && ContinueActive(user))
		B.AddBloodVolume(-0.1)
		sleep(5)

//Without this, the leap component would get removed too early, causing the normal crash into effects.
/datum/action/cooldown/bloodsucker/lunge/proc/DelayedDeactivatePower(mob/living/source)
	SIGNAL_HANDLER
	if(source == owner && active)
		addtimer(CALLBACK(src, PROC_REF(finish_lunge), owner_revision), 1 SECONDS, TIMER_UNIQUE)

/datum/action/cooldown/bloodsucker/lunge/proc/finish_lunge(activation_revision)
	if(activation_revision == owner_revision && active && !QDELETED(owner))
		DeactivatePower()

/datum/action/cooldown/bloodsucker/lunge/DeactivatePower(mob/living/user = owner)
	. = ..()
	// Отложенное выключение после рывка приходит и к силе, уже снятой с роли.
	if(!user)
		return
	qdel(user.GetComponent(/datum/component/tackler))
	UnregisterSignal(user, COMSIG_CARBON_TACKLED)
