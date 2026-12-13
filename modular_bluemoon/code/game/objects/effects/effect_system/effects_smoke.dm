/obj/effect/particle_effect/smoke/aphrodisiac
	color = "#FFADFF"
	alpha = 100
	lifetime = 3
	opaque = FALSE

/obj/effect/particle_effect/smoke/aphrodisiac/smoke_mob(mob/living/carbon/C)
	. = ..()
	if(!.)
		return
	var/reagent_amount = C.reagents.get_reagent_amount(/datum/reagent/drug/aphrodisiac)
	if(reagent_amount < 10)
		C.reagents.add_reagent(/datum/reagent/drug/aphrodisiac, 10 - reagent_amount)

/datum/effect_system/smoke_spread/aphrodisiac
	effect_type = /obj/effect/particle_effect/smoke/aphrodisiac

GLOBAL_LIST_EMPTY(samosbor_smoke)

/obj/effect/particle_effect/smoke/chem/samosbor
	name = "purple fog"
	desc = "Густой фиолетовый туман, пахнущий сырым мясом."
	color = "#9933CC"
	/// Шанс заражения при каждом незащищённом вдохе.
	var/infection_chance = 10

/obj/effect/particle_effect/smoke/chem/samosbor/Initialize(mapload)
	. = ..()
	GLOB.samosbor_smoke += src

/obj/effect/particle_effect/smoke/chem/samosbor/Destroy()
	GLOB.samosbor_smoke -= src
	return ..()

/obj/effect/particle_effect/smoke/chem/samosbor/can_spread_to(turf/target)
	return !is_samosbor_excluded_area(target.loc)

/obj/effect/particle_effect/smoke/chem/samosbor/smoke_mob(mob/living/carbon/victim)
	if(!istype(victim) || HAS_TRAIT(victim, TRAIT_NOBREATH))
		return FALSE
	. = ..()
	if(!.)
		return FALSE
	if(victim.get_smell_sensitivity() > 0 && (victim.last_smell_text != "raw meat" || victim.last_smell_time + 10 SECONDS <= world.time))
		to_chat(victim, span_warning("Вы чувствуете запах сырого мяса."))
		victim.last_smell_text = "raw meat"
		victim.last_smell_time = world.time
	var/datum/reagent/samosbor/mist = reagents.has_reagent(/datum/reagent/samosbor)
	if(mist && ishuman(victim) && prob(infection_chance))
		mist.infect_mob(victim)

/datum/effect_system/smoke_spread/chem/samosbor
	effect_type = /obj/effect/particle_effect/smoke/chem/samosbor
