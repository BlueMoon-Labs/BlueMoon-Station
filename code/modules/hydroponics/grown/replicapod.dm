// A very special plant, deserving it's own file.

/obj/item/seeds/replicapod
	name = "pack of replica pod seeds"
	desc = "Из этих семян вырастают стручки, способные вырастить новое тело по образцу крови."
	icon_state = "seed-replicapod"
	species = "replicapod"
	plantname = "Replica Pod"
	product = /mob/living/carbon/human //verrry special -- Urist
	lifespan = 50
	endurance = 8
	maturation = 10
	production = 1
	yield = 1 //seeds if there isn't a dna inside
	potency = 30
	var/volume = 5
	var/ckey = null
	var/realName = null
	var/datum/weakref/mind_ref
	var/blood_gender = null
	var/blood_type = null
	var/list/features = null
	var/list/factions
	var/list/quirks = null
	var/contains_sample = FALSE
	var/harvesting = FALSE

/obj/item/seeds/replicapod/Initialize(mapload, nogenes = FALSE)
	. = ..()
	create_reagents(volume, INJECTABLE | DRAWABLE)
	var/static/list/loc_connections = list(
		COMSIG_ATOM_ORBIT_BEGIN = PROC_REF(on_orbit_change),
		COMSIG_ATOM_ORBIT_END = PROC_REF(on_orbit_change),
	)
	AddElement(/datum/element/connect_loc, loc_connections)

/obj/item/seeds/replicapod/proc/ready_for_harvest(obj/machinery/hydroponics/tray)
	return !QDELETED(src) && istype(tray) && !QDELETED(tray) && tray.myseed == src && loc == tray && tray.harvest && !tray.dead

/obj/item/seeds/replicapod/proc/on_orbit_change(obj/machinery/hydroponics/tray, atom/movable/orbiter)
	SIGNAL_HANDLER
	// Оба сигнала приходят до изменения списка наблюдателей.
	if(ready_for_harvest(tray) && isobserver(orbiter))
		addtimer(CALLBACK(src, PROC_REF(refresh_harvest), tray), 0, TIMER_UNIQUE)

/obj/item/seeds/replicapod/proc/refresh_harvest(obj/machinery/hydroponics/tray)
	if(ready_for_harvest(tray))
		tray.update_icon()

/obj/item/seeds/replicapod/proc/check_mind_orbiting(obj/machinery/hydroponics/tray)
	var/datum/mind/person = mind_ref?.resolve()
	if(!person || !istype(tray) || QDELETED(tray) || tray.myseed != src || loc != tray)
		return FALSE
	for(var/mob/dead/observer/ghost in tray.orbiters?.orbiters)
		if(ghost.mind == person && ghost.client && ghost.ckey == ckey(person.key) && ghost.can_reenter_corpse && !ghost.suiciding)
			return TRUE
	return FALSE

/obj/item/seeds/replicapod/harvest_icon_state(obj/machinery/hydroponics/tray)
	return check_mind_orbiting(tray) ? "replicapod-orbit" : ..()

/obj/item/seeds/replicapod/on_reagent_change(changetype)
	if(changetype != ADD_REAGENT)
		return
	for(var/datum/reagent/sample as anything in reagents.reagent_list)
		var/datum/weakref/sample_mind = sample.data?["mind"]
		if(!istype(sample_mind) || !sample_mind.resolve())
			continue
		if(!sample.data["cloneable"])
			visible_message(span_warning("[src] отвергает образец крови!"))
			continue
		mind_ref = sample_mind
		ckey = sample.data["ckey"]
		realName = sample.data["real_name"]
		blood_gender = sample.data["gender"]
		blood_type = sample.data["blood_type"]
		var/list/sample_features = sample.data["features"]
		var/list/sample_factions = sample.data["factions"]
		var/list/sample_quirks = sample.data["quirks"]
		features = sample_features?.Copy()
		factions = sample_factions?.Copy()
		quirks = sample_quirks?.Copy()
		contains_sample = TRUE
		visible_message(span_notice("В [src] ввели свежий образец крови."))
		refresh_harvest(loc)

/obj/item/seeds/replicapod/get_analyzer_text()
	. = ..()
	if(contains_sample)
		. += "\n Внутри есть образец крови."
	if(check_mind_orbiting(loc))
		. += "\n Душа готова вселиться в тело."

/obj/item/seeds/replicapod/harvest_userless()
	return harvest()

// Старая проба не даёт права забирать разум из его нового живого тела.
/obj/item/seeds/replicapod/proc/eligible_source(datum/mind/person, mob/living/source)
	if(QDELETED(src) || QDELETED(person) || mind_ref?.resolve() != person || person.current != source)
		return FALSE
	return !source || (!QDELETED(source) && source.mind == person && source.stat == DEAD && !source.suiciding && !source.hellbound)

/obj/item/seeds/replicapod/proc/eligible_candidate(datum/mind/person, mob/living/source)
	if(!CONFIG_GET(flag/revival_pod_plants) || !eligible_source(person, source))
		return
	var/player_key = ckey(person.key)
	if(!player_key || (ckey && ckey != player_key))
		return
	var/client/connection = GLOB.directory[player_key]
	var/mob/candidate = connection?.mob
	if(QDELETED(candidate) || candidate.client != connection || candidate.ckey != player_key || candidate.mind != person || candidate.stat != DEAD || candidate.suiciding)
		return
	if(isobserver(candidate))
		var/mob/dead/observer/ghost = candidate
		return ghost.can_reenter_corpse ? ghost : null
	// Проба, взятая после ухода игрока из тела, могла остаться без ключа.
	if(candidate == source && (!ckey || AmBloodsucker(source)))
		return candidate

/obj/item/seeds/replicapod/proc/create_pod_body(atom/position)
	var/mob/living/carbon/human/body = new(position)
	if(QDELETED(body) || body.mind || body.key || body.client)
		return
	var/datum/species/pod/form_type = /datum/species/pod
	var/list/body_features = features?.Copy() || body.dna.features.Copy()
	if(!body_features["mcolor"])
		body_features["mcolor"] = initial(form_type.default_color)
	body.gender = blood_gender || body.gender
	if(body.hardset_dna(null, null, realName || "Pod Person ([rand(1, 999)])", blood_type, form_type, body_features))
		return body
	if(!QDELETED(body) && !body.mind && !body.key && !body.client)
		qdel(body)

/obj/item/seeds/replicapod/proc/can_transfer_pod(obj/machinery/hydroponics/tray, atom/position, mob/living/carbon/human/body, datum/species/pod/form, datum/mind/person, mob/living/source, mob/candidate, list/sample_features)
	if(!ready_for_harvest(tray) || tray.loc != position || sample_features != features || QDELETED(candidate))
		return FALSE
	if(!istype(form) || !form.is_active_on(body) || body.loc != position || body.stat == DEAD || body.mind || body.key || body.client)
		return FALSE
	return eligible_candidate(person, source) == candidate

/obj/item/seeds/replicapod/proc/grow_pod(obj/machinery/hydroponics/tray, datum/mind/person, mob/living/source, mob/candidate)
	var/atom/position = tray.loc
	var/list/sample_features = features
	var/list/sample_factions = factions
	var/list/sample_quirks = quirks
	var/mob/living/carbon/human/body = create_pod_body(position)
	if(QDELETED(body))
		return FALSE
	var/datum/species/pod/form = body.dna?.species
	var/datum/callback/validate = CALLBACK(src, PROC_REF(can_transfer_pod), tray, position, body, form, person, source, candidate, sample_features)
	if(!validate.Invoke() || !person.try_transfer_from(source, body, force_key_move = TRUE, validate = validate, allow_detached = TRUE))
		if(!QDELETED(body) && !body.mind && !body.key && !body.client)
			qdel(body)
		return FALSE
	// После подтверждения переноса урожай получен. Эффекты не должны уйти другой личности или форме.
	if(!form.is_active_on(body) || QDELETED(person) || person.current != body || body.mind != person)
		return TRUE
	body.add_faction(sample_factions)
	for(var/quirk_type in sample_quirks)
		if(!ispath(quirk_type, /datum/quirk) || (quirk_type in form.blacklisted_quirks))
			continue
		new quirk_type(body)
		if(!form.is_active_on(body) || QDELETED(person) || person.current != body || body.mind != person)
			return TRUE
	body.set_cloned_appearance()
	return TRUE

/obj/item/seeds/replicapod/harvest(mob/user)
	var/obj/machinery/hydroponics/tray = loc
	var/list/result = list()
	if(harvesting || !ready_for_harvest(tray))
		return result
	harvesting = TRUE
	var/datum/mind/person = mind_ref?.resolve()
	var/mob/living/source = person?.current
	var/mob/candidate = eligible_candidate(person, source)
	var/collected = TRUE
	if(candidate)
		collected = grow_pod(tray, person, source, candidate)
	else
		var/seed_count = 1 + prob(getYield() * 20)
		var/atom/output_loc = (!QDELETED(user) && tray.Adjacent(user)) ? user.loc : tray.loc
		for(var/i in 1 to seed_count)
			if(!ready_for_harvest(tray))
				break
			var/obj/item/seeds/replicapod/packet = Copy()
			packet.forceMove(output_loc)
			result += packet
	if(collected && ready_for_harvest(tray))
		tray.update_tray(user)
	if(!QDELETED(src))
		harvesting = FALSE
	return result
