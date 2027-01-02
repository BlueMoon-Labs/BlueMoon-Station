/datum/martial_art
	var/name = "Martial Art"
	var/streak = ""
	var/max_streak_length = 6
	var/id = "" //ID, used by mind/has_martialartcode\game\objects\items\granters.dm:345:error: user.mind.has_martialart: undefined proccode\game\objects\items\granters.dm:345:error: user.mind.has_martialart: undefined proccode\game\objects\items\granters.dm:345:error: user.mind.has_martialart: undefined proccode\game\objects\items\granters.dm:345:error: user.mind.has_martialart: undefined proccode\game\objects\items\granters.dm:345:error: user.mind.has_martialart: undefined proc
	var/current_target
	var/datum/martial_art/base // The permanent style. This will be null unless the martial art is temporary
	var/block_chance = 0 //Chance to block melee attacks using items while on throw mode.
	var/restraining = 0 //used in cqc's disarm_act to check if the disarmed is being restrained and so whether they should be put in a chokehold or not
	var/help_verb
	var/pacifism_check = TRUE //are the martial arts combos/attacks unable to be used by pacifist.
	var/allow_temp_override = TRUE //if this martial art can be overridden by temporary martial arts
	/// Can we be used to unarmed parry?
	var/can_martial_parry = FALSE
	/// Set this variable to something not null, this'll be the preferred unarmed parry in most cases if [can_martial_parry] is TRUE. YOU MUST RUN [get_block_parry_data(this)] INSTEAD OF DIRECTLY ACCESSING!
	var/datum/block_parry_data/block_parry_data
	var/pugilist = FALSE
	var/datum/weakref/holder //owner of the martial art
	var/display_combos = FALSE //shows combo meter if true
	var/combo_timer = 6 SECONDS
	var/resist_grab_chance = 30 // шанс на резист агрограбу
	var/timerid

/datum/martial_art/proc/disarm_act(mob/living/carbon/human/A, mob/living/carbon/human/D)
	return FALSE

/datum/martial_art/proc/harm_act(mob/living/carbon/human/A, mob/living/carbon/human/D)
	return FALSE

/datum/martial_art/proc/grab_act(mob/living/carbon/human/A, mob/living/carbon/human/D)
	return FALSE

/datum/martial_art/proc/can_use(mob/living/carbon/human/owner_human)
	return TRUE

/datum/martial_art/proc/add_to_streak(element,mob/living/carbon/human/D)
	if(D != current_target)
		reset_streak(D)
	streak = streak+element
	if(length(streak) > max_streak_length)
		streak = copytext(streak, 1 + length(streak[1]))
	if(display_combos)
		timerid = addtimer(CALLBACK(src, PROC_REF(reset_streak), null, FALSE), combo_timer, TIMER_UNIQUE | TIMER_STOPPABLE)
		var/mob/living/holder_living = holder.resolve()
		holder_living?.hud_used?.combo_display.update_icon_state(streak, combo_timer - 2 SECONDS)
	return

/datum/martial_art/proc/reset_streak(mob/living/carbon/human/new_target)
	if(timerid)
		deltimer(timerid)
		timerid = null
	current_target = new_target
	streak = ""
	var/mob/living/holder_living = holder?.resolve()
	holder_living?.hud_used?.combo_display?.update_icon_state(streak)

/datum/martial_art/proc/damage_roll(mob/living/carbon/human/A, mob/living/carbon/human/D)
	//Here we roll for our damage to be added into the damage var in the various attack procs. This is changed depending on whether we are in combat mode, lying down, or if our target is in combat mode.
	var/damage = rand(A.dna.species.punchdamagelow, A.dna.species.punchdamagehigh)
	if(!CHECK_MOBILITY(A, MOBILITY_STAND))
		damage *= 0.7
	return damage

/datum/martial_art/proc/teach(mob/living/carbon/human/owner_human, make_temporary = FALSE)
	if(!istype(owner_human) || !owner_human.mind)
		return FALSE
	var/datum/mind/student = owner_human.mind
	var/datum/martial_art/previous = student.martial_art || student.default_martial_art
	if(make_temporary && !previous.allow_temp_override)
		return FALSE
	if(previous != src)
		base = make_temporary ? (previous.base || previous) : null
	previous.detach_from_body(owner_human)
	student.martial_art = src
	// Общий стиль по умолчанию не принадлежит ни одному конкретному телу.
	if(src == student.default_martial_art)
		return TRUE
	if(help_verb)
		add_verb(owner_human, help_verb)
	holder = WEAKREF(owner_human)
	if(pugilist)
		ADD_TRAIT(owner_human, TRAIT_PUGILIST, MARTIAL_ARTIST_TRAIT)
	return TRUE

// Знание остаётся у разума, а эффекты и незавершённые комбинации принадлежат прежнему телу.
/datum/martial_art/proc/detach_from_body(mob/living/carbon/human/body)
	if(!holder || holder.resolve() != body)
		return
	reset_streak(null)
	holder = null
	if(!QDELETED(body))
		on_remove(body)
		if(pugilist)
			REMOVE_TRAIT(body, TRAIT_PUGILIST, MARTIAL_ARTIST_TRAIT)

/datum/martial_art/proc/remove(mob/living/carbon/human/owner_human)
	if(!istype(owner_human) || !owner_human.mind || owner_human.mind.martial_art != src)
		return
	var/datum/martial_art/restore = base || owner_human.mind.default_martial_art
	base = null
	restore.teach(owner_human, FALSE)

/datum/martial_art/proc/on_remove(mob/living/carbon/human/owner_human)
	if(help_verb)
		remove_verb(owner_human, help_verb)
	return

///Gets called when a projectile hits the owner. Returning anything other than BULLET_ACT_HIT will stop the projectile from hitting the mob.
/datum/martial_art/proc/on_projectile_hit(mob/living/carbon/human/A, obj/item/projectile/P, def_zone)
	return BULLET_ACT_HIT

/// Боевой стиль владельца кнопки-приёма, если он ещё на месте.
/// Кнопки приёмов принадлежат самому стилю и переживают его: стиль могли снять,
/// подменить или вовсе удалить (харддел обнуляет mind.martial_art), а кнопка
/// оставалась висеть на HUD и падала в "Cannot read null.streak" (раунд 10151).
/datum/action/proc/owner_martial_art()
	var/mob/living/carbon/human/human_owner = owner
	if(!istype(human_owner))
		return null
	return human_owner.mind?.martial_art
