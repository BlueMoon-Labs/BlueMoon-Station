#define HAL_LINES_FILE "hallucination.json"

GLOBAL_LIST_INIT(hallucination_list, list(
	/datum/hallucination/chat = 100,
	/datum/hallucination/message = 60,
	/datum/hallucination/sounds = 50,
	/datum/hallucination/battle = 20,
	/datum/hallucination/dangerflash = 15,
	/datum/hallucination/hudscrew = 12,
	/datum/hallucination/fake_alert = 12,
	/datum/hallucination/weird_sounds = 8,
	/datum/hallucination/stationmessage = 7,
	/datum/hallucination/fake_flood = 7,
	/datum/hallucination/stray_bullet = 7,
	/datum/hallucination/bolts = 7,
	/datum/hallucination/items_other = 7,
	/datum/hallucination/husks = 7,
	/datum/hallucination/items = 4,
	/datum/hallucination/fire = 3,
	/datum/hallucination/self_delusion = 2,
	/datum/hallucination/naked = 2,
	/datum/hallucination/delusion = 2,
	/datum/hallucination/delusion/custom = 0,
	/datum/hallucination/shock = 1,
	/datum/hallucination/death = 1,
	/datum/hallucination/oh_yeah = 1,
	/datum/hallucination/sleeping_carp = 1,
	/datum/hallucination/your_mother = 1
	))


/mob/living/carbon/proc/handle_hallucinations()
	if(!hallucination)
		return

	hallucination = max(hallucination-1, 0)

	if(!client) // Смотреть некому - статус тает как обычно, но датум даже не создаём
		return

	if(world.time < next_hallucination)
		return

	var/halpick = pickweight(GLOB.hallucination_list)
	new halpick(src, FALSE)

	next_hallucination = world.time + rand(100, 600)

// Эффекты перекрывают друг друга по времени применения. Снятие возвращает предыдущий активный эффект.
/mob/living/carbon/proc/set_screwyhud(hud_type, datum/source)
	if(QDELETED(src))
		return
	var/datum/component/sourced_effect/health_display/display = GetComponent(/datum/component/sourced_effect/health_display)
	if(!source)
		if(display)
			display.original = hud_type
		else if(hal_screwyhud != hud_type)
			hal_screwyhud = hud_type
			update_health_hud()
		return
	if(hud_type == SCREWYHUD_NONE)
		display?.revoke(source)
	else if(!QDELETED(source))
		if(display)
			display.grant(source, hud_type)
		else
			AddComponent(/datum/component/sourced_effect/health_display, source, hud_type)

/datum/component/sourced_effect/health_display
	var/original

/datum/component/sourced_effect/health_display/Initialize(datum/source, value)
	if(!iscarbon(parent))
		return COMPONENT_INCOMPATIBLE
	var/mob/living/carbon/body = parent
	original = body.hal_screwyhud
	return ..()

/datum/component/sourced_effect/health_display/accepts_value(value)
	return value == SCREWYHUD_HEALTHY || value == SCREWYHUD_CRIT || value == SCREWYHUD_DEAD

/datum/component/sourced_effect/health_display/grant(datum/source, value)
	var/mob/living/carbon/body = parent
	if(grants[source] == value && body.hal_screwyhud == value && grants[length(grants)] == source)
		return
	if(source in grants)
		grants -= source
		grants[source] = value
	else
		..()
	show_effect(value)

/datum/component/sourced_effect/health_display/withdraw(old_value)
	show_effect(grants[grants[length(grants)]])

/datum/component/sourced_effect/health_display/UnregisterFromParent()
	show_effect(original)
	return ..()

/datum/component/sourced_effect/health_display/proc/show_effect(value)
	var/mob/living/carbon/body = parent
	if(!QDELETED(body) && body.hal_screwyhud != value)
		body.hal_screwyhud = value
		body.update_health_hud()

/datum/hallucination
	var/natural = TRUE
	var/mob/living/carbon/target
	var/feedback_details //extra info for investigate
	/// Клиент, которому реально ушли картинки галлюцинации. Читать target.client в Destroy()
	/// нельзя: если игрок разлогинился, ушёл в крио или сменил тело, картинка останется
	/// висеть в images ПРЕЖНЕГО клиента навсегда. Тот же приём уже применён у
	/// /obj/effect/hallucination/simple.
	var/client/owner_client
	/// Who's our next highest abstract parent type?
	var/abstract_hallucination_parent = /datum/hallucination

/datum/hallucination/New(mob/living/carbon/C, forced = TRUE)
	set waitfor = FALSE
	target = C
	natural = !forced
	// Галлюцинация живёт целиком внутри клиента цели: звук идёт через playsound_local, картинки
	// через client.images, текст через to_chat. Мобу без клиента показывать нечего, а стоит она
	// датума, работы в New() подтипа и строки в investigate-логе - в раунде 10137 событие
	// массовой галлюцинации так отработало сотню раз подряд по обезьянам. Оборвать конструктор
	// подтипа из родителя нечем, поэтому помечаем датум на удаление, а подтипы сразу после ..()
	// сверяются с QDELETED(src) и выходят.
	// QDELETED проверяем первым: удаляемый моб ещё несёт ссылку на клиента, пока тот не переехал,
	// и без этого галлюцинация цеплялась бы за труп в очереди на удаление.
	if(QDELETED(C) || !C?.client)
		target = null
		qdel(src)
		return
	RegisterSignal(C, COMSIG_MOB_CLIENT_LOGOUT, PROC_REF(on_target_logout))

/// Игрок закрыл игру посреди галлюцинации: его удалённый клиент не держится здесь до её конца (иначе BYOND искал бы его обходом мира).
/// При смене тела клиент жив и остаётся в owner_client, чтобы Destroy() снял с него картинки, но выйти он может уже из нового тела.
/datum/hallucination/proc/on_target_logout(mob/source)
	SIGNAL_HANDLER
	if(!owner_client)
		return
	if(owner_client in GLOB.clients)
		RegisterSignal(owner_client, COMSIG_PARENT_QDELETING, PROC_REF(on_owner_client_deleted), override = TRUE)
	else
		owner_client = null

/datum/hallucination/proc/on_owner_client_deleted(client/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, COMSIG_PARENT_QDELETING)
	if(owner_client == source)
		owner_client = null

/datum/hallucination/proc/wake_and_restore()
	target.set_screwyhud(SCREWYHUD_NONE, src)
	target.SetSleeping(0)

/datum/hallucination/Destroy()
	// Логируем только то, что кто-то мог увидеть. У отменённых в New() (цель без клиента) target
	// уже снят: писать по ним в investigate нечего, а стоит каждая такая запись открытия файла.
	if(target)
		target.investigate_log("was afflicted with a hallucination of type [type] by [natural?"hallucination status":"an external source"]. [feedback_details]", INVESTIGATE_HALLUCINATIONS)
	target = null
	owner_client = null
	return ..()

//Returns a random turf in a ring around the target mob, useful for sound hallucinations
/datum/hallucination/proc/random_far_turf()
	var/turf/target_T = get_turf(target)
	if(!target_T)
		return
	var/x_based = prob(50)
	var/first_offset = pick(-8,-7,-6,-5,5,6,7,8)
	var/second_offset = rand(-8,8)
	var/x_off
	var/y_off
	if(x_based)
		x_off = first_offset
		y_off = second_offset
	else
		y_off = first_offset
		x_off = second_offset
	var/turf/T = locate(target_T.x + x_off, target_T.y + y_off, target_T.z)
	return T

/datum/hallucination/proc/random_non_sec_crewmember()
	var/list/possible_fakes = list()
	for(var/V in GLOB.data_core.locked)
		var/datum/data/record/R = V
		var/datum/mind/possible_fake = R.fields["mindref"]
		if(!possible_fake)
			continue

		var/datum/job/assigned_job = SSjob.GetJob(possible_fake.assigned_role)
		if(assigned_job?.departments & DEPARTMENT_BITFLAG_SECURITY)
			continue

		var/mob/living/carbon/human/fake_body = possible_fake.current
		if(!istype(fake_body) || fake_body == target || fake_body.stat == DEAD)
			continue
		if(get_dist(fake_body, target) < 8)
			continue

		possible_fakes += fake_body

	return length(possible_fakes) ? pick(possible_fakes) : null

/datum/hallucination/proc/generate_fake_heretic_text(length = 25)
	. = ""
	for(var/i in 1 to length)
		. += pick("!", "$", "^", "@", "&", "#", "*", "(", ")", "?")

/datum/hallucination/proc/fake_priority_announce(text, title = "", sound, type, sender_override, has_important_message = TRUE)
	if(!text)
		return

	to_chat(target, build_priority_announcement(text, title, type, sender_override, has_important_message))
	if(sound)
		SEND_SOUND(target, sound)

/obj/effect/hallucination
	invisibility = INVISIBILITY_OBSERVER
	anchored = TRUE
	var/mob/living/carbon/target = null

/obj/effect/hallucination/simple
	var/image_icon = 'icons/mob/alien.dmi'
	var/image_state = "alienh_pounce"
	var/px = 0
	var/py = 0
	var/col_mod = null
	var/image/current_image = null
	var/image_layer = MOB_LAYER
	var/active = TRUE //qdelery
	/// BLUEMOON FIX: cached client that received current_image. Reading target.client live
	/// in Destroy/Show is unsafe: if target logged out / cryo'd / body-transferred, the
	/// image stays orphaned in the *previous* client.images forever.
	var/client/owner_client

/obj/effect/hallucination/singularity_pull()
	return

/obj/effect/hallucination/singularity_act()
	return

/obj/effect/hallucination/simple/Initialize(mapload, var/mob/living/carbon/T)
	. = ..()
	if(!T)
		stack_trace("A hallucination was created with no target")
		return INITIALIZE_HINT_QDEL
	target = T
	current_image = GetImage()
	if(target.client)
		owner_client = target.client
		owner_client.images |= current_image
	RegisterSignal(target, COMSIG_MOB_CLIENT_LOGOUT, PROC_REF(on_target_logout))

/// То же, что у /datum/hallucination: удалённый клиент не держится до конца галлюцинации.
/obj/effect/hallucination/simple/proc/on_target_logout(mob/source)
	SIGNAL_HANDLER
	if(!owner_client)
		return
	if(owner_client in GLOB.clients)
		RegisterSignal(owner_client, COMSIG_PARENT_QDELETING, PROC_REF(on_owner_client_deleted), override = TRUE)
	else
		owner_client = null

/obj/effect/hallucination/simple/proc/on_owner_client_deleted(client/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, COMSIG_PARENT_QDELETING)
	if(owner_client == source)
		owner_client = null

/obj/effect/hallucination/simple/proc/GetImage()
	var/image/I = image(image_icon,src,image_state,image_layer,dir=src.dir)
	I.pixel_x = px
	I.pixel_y = py
	if(col_mod)
		I.color = col_mod
	return I

/obj/effect/hallucination/simple/proc/Show(update=1)
	if(active)
		// Remove the existing image from whichever client originally received it.
		if(owner_client)
			owner_client.images.Remove(current_image)
		if(update)
			current_image = GetImage()
		// Re-attach to target's live client, refreshing the cache.
		if(target?.client)
			owner_client = target.client
			owner_client.images |= current_image
		else
			owner_client = null

/obj/effect/hallucination/simple/update_icon(updates, new_state,new_icon,new_px=0,new_py=0)
	image_state = new_state
	if(new_icon)
		image_icon = new_icon
	else
		image_icon = initial(image_icon)
	px = new_px
	py = new_py
	Show()

/obj/effect/hallucination/simple/Moved(atom/OldLoc, Dir)
	. = ..()
	Show()

/obj/effect/hallucination/simple/Destroy()
	// BLUEMOON FIX: use cached owner_client (set at Initialize / refreshed in Show) so we
	// clean up the previous client.images even if target.client is now null or different.
	if(owner_client)
		owner_client.images.Remove(current_image)
		owner_client = null
	current_image = null
	active = FALSE
	target = null
	return ..()

#define FAKE_FLOOD_EXPAND_TIME 20
#define FAKE_FLOOD_MAX_RADIUS 10

/datum/hallucination/fake_flood
	//Plasma starts flooding from the nearby vent
	var/turf/center
	var/list/flood_images = list()
	var/list/turf/flood_turfs = list()
	var/image_icon = 'icons/effects/atmospherics.dmi'
	var/image_state = "plasma"
	var/radius = 0
	var/next_expand = 0

/datum/hallucination/fake_flood/New(mob/living/carbon/C, forced = TRUE)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	for(var/obj/machinery/atmospherics/components/unary/vent_pump/U in orange(7,target))
		if(!U.welded)
			center = get_turf(U)
			break
	if(!center)
		qdel(src)
		return
	feedback_details += "Vent Coords: [center.x],[center.y],[center.z]"
	flood_images += image(image_icon,center,image_state,MOB_LAYER)
	flood_turfs += center
	if(target.client)
		owner_client = target.client
		owner_client.images |= flood_images
	next_expand = world.time + FAKE_FLOOD_EXPAND_TIME
	START_PROCESSING(SSobj, src)

/datum/hallucination/fake_flood/process()
	if(next_expand <= world.time)
		radius++
		if(radius > FAKE_FLOOD_MAX_RADIUS)
			qdel(src)
			return
		Expand()
		if((get_turf(target) in flood_turfs) && !target.internal)
			new /datum/hallucination/fake_alert(target, TRUE, "too_much_tox")
		next_expand = world.time + FAKE_FLOOD_EXPAND_TIME

/datum/hallucination/fake_flood/proc/Expand()
	for(var/turf/FT in flood_turfs)
		for(var/dir in GLOB.cardinals)
			var/turf/T = get_step(FT, dir)
			if((T in flood_turfs) || !FT.CanAtmosPass(T))
				continue
			flood_images += image(image_icon,T,image_state,MOB_LAYER)
			flood_turfs += T
	// BLUEMOON FIX: prefer cached owner_client; only update if target's live client changed.
	if(owner_client)
		owner_client.images |= flood_images
	else if(target?.client)
		owner_client = target.client
		owner_client.images |= flood_images

/datum/hallucination/fake_flood/Destroy()
	STOP_PROCESSING(SSobj, src)
	qdel(flood_turfs)
	flood_turfs = list()
	// BLUEMOON FIX: use cached owner_client so the previous client.images is cleaned up
	// even if target.client became null/different. fake_flood can hold 100+ images at once.
	if(owner_client)
		owner_client.images.Remove(flood_images)
		owner_client = null
	qdel(flood_images)
	flood_images = list()
	return ..()

/obj/effect/hallucination/simple/xeno
	image_icon = 'icons/Xeno/castes/hunter.dmi'
	image_state = "Hunter Walking"

/obj/effect/hallucination/simple/xeno/Initialize(mapload, mob/living/carbon/T)
	. = ..()
	name = "alien hunter ([rand(1, 1000)])"

/obj/effect/hallucination/simple/xeno/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	update_icon(ALL, "Hunter Running")
	if(hit_atom == target && target.stat != DEAD)
		target.DefaultCombatKnockdown(100)
		target.visible_message("<span class='danger'>[target] flails around wildly.</span>","<span class ='userdanger'>[name] pounces on you!</span>")

/datum/hallucination/xeno_attack
	//Xeno crawls from nearby vent,jumps at you, and goes back in
	var/obj/machinery/atmospherics/components/unary/vent_pump/pump = null
	var/obj/effect/hallucination/simple/xeno/xeno = null

/datum/hallucination/xeno_attack/New(mob/living/carbon/C, forced = TRUE)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	for(var/obj/machinery/atmospherics/components/unary/vent_pump/U in orange(7,target))
		if(!U.welded)
			pump = U
			break
	if(pump)
		feedback_details += "Vent Coords: [pump.x],[pump.y],[pump.z]"
		xeno = new(pump.loc,target)
		sleep(10)
		xeno.update_icon(ALL, "alienh_leap",'icons/mob/xenoleap.dmi',-32,-32)
		xeno.throw_at(target,7,1, null, FALSE, TRUE)
		sleep(10)
		xeno.update_icon(ALL, "alienh_leap",'icons/mob/xenoleap.dmi',-32,-32)
		xeno.throw_at(pump,7,1, null, FALSE, TRUE)
		sleep(10)
		var/xeno_name = xeno.name
		to_chat(target, "<span class='notice'>[xeno_name] begins climbing into the ventilation system...</span>")
		sleep(30)
		qdel(xeno)
		to_chat(target, "<span class='notice'>[xeno_name] scrambles into the ventilation ducts!</span>")
	qdel(src)

/obj/effect/hallucination/simple/clown
	image_icon = 'icons/mob/animal.dmi'
	image_state = "clown"

/obj/effect/hallucination/simple/clown/Initialize(mapload, mob/living/carbon/T, duration)
	..(loc, T)
	name = pick(GLOB.clown_names)
	QDEL_IN(src,duration)

/obj/effect/hallucination/simple/clown/scary
	image_state = "scary_clown"

/obj/effect/hallucination/simple/bubblegum
	name = "Bubblegum"
	image_icon = 'icons/mob/lavaland/96x96megafauna.dmi'
	image_state = "bubblegum"
	px = -32

/datum/hallucination/oh_yeah
	var/obj/effect/hallucination/simple/bubblegum/bubblegum
	var/image/fakebroken
	var/image/fakerune

/datum/hallucination/oh_yeah/New(mob/living/carbon/C, forced = TRUE)
	set waitfor = FALSE
	. = ..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	var/turf/closed/wall/wall
	for(var/turf/closed/wall/W in range(7,target))
		wall = W
		break
	if(!wall)
		return INITIALIZE_HINT_QDEL
	feedback_details += "Source: [wall.x],[wall.y],[wall.z]"

	fakebroken = image('icons/turf/floors.dmi', wall, "plating", layer = TURF_LAYER)
	var/turf/landing = get_turf(target)
	var/turf/landing_image_turf = get_step(landing, SOUTHWEST) //the icon is 3x3
	fakerune = image('icons/effects/96x96.dmi', landing_image_turf, "landing", layer = ABOVE_OPEN_TURF_LAYER)
	fakebroken.override = TRUE
	if(target.client)
		owner_client = target.client
		owner_client.images |= fakebroken
		owner_client.images |= fakerune
	target.playsound_local(wall,'sound/effects/meteorimpact.ogg', 150, 1)
	bubblegum = new(wall, target)
	addtimer(CALLBACK(src, PROC_REF(bubble_attack), landing), 10)

/datum/hallucination/oh_yeah/proc/bubble_attack(turf/landing)
	var/charged = FALSE //only get hit once
	while(get_turf(bubblegum) != landing && target && target.stat != DEAD)
		bubblegum.forceMove(get_step_towards(bubblegum, landing))
		bubblegum.setDir(get_dir(bubblegum, landing))
		target.playsound_local(get_turf(bubblegum), 'sound/effects/meteorimpact.ogg', 150, 1)
		shake_camera(target, 2, 1)
		if(bubblegum.Adjacent(target) && !charged)
			charged = TRUE
			target.DefaultCombatKnockdown(80)
			target.adjustStaminaLoss(40)
			step_away(target, bubblegum)
			shake_camera(target, 4, 3)
			target.visible_message("<span class='warning'>[target] jumps backwards, falling on the ground!</span>","<span class='userdanger'>[bubblegum] slams into you!</span>")
		sleep(2)
	sleep(30)
	qdel(src)

/datum/hallucination/oh_yeah/Destroy()
	if(owner_client)
		owner_client.images.Remove(fakebroken)
		owner_client.images.Remove(fakerune)
	QDEL_NULL(fakebroken)
	QDEL_NULL(fakerune)
	QDEL_NULL(bubblegum)
	return ..()

/datum/hallucination/battle

/datum/hallucination/battle/New(mob/living/carbon/C, forced = TRUE, battle_type)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	var/turf/source = random_far_turf()
	if(!battle_type)
		battle_type = pick("laser","disabler","esword","gun","stunprod","harmbaton","bomb")
	feedback_details += "Type: [battle_type]"
	switch(battle_type)
		if("laser")
			var/hits = 0
			for(var/i in 1 to rand(5, 10))
				target.playsound_local(source, 'sound/weapons/laser.ogg', 25, 1)
				if(prob(50))
					addtimer(CALLBACK(target, TYPE_PROC_REF(/mob, playsound_local), source, 'sound/weapons/sear.ogg', 25, 1), rand(5,10))
					hits++
				else
					addtimer(CALLBACK(target, TYPE_PROC_REF(/mob, playsound_local), source, 'sound/weapons/effects/searwall.ogg', 25, 1), rand(5,10))
				sleep(rand(CLICK_CD_RANGE, CLICK_CD_RANGE + 6))
				if(hits >= 4 && prob(70))
					target.playsound_local(source, get_sfx("bodyfall"), 25, 1)
					break
		if("disabler")
			var/hits = 0
			for(var/i in 1 to rand(5, 10))
				target.playsound_local(source, 'sound/weapons/taser2.ogg', 25, 1)
				if(prob(50))
					addtimer(CALLBACK(target, TYPE_PROC_REF(/mob, playsound_local), source, 'sound/weapons/tap.ogg', 25, 1), rand(5,10))
					hits++
				else
					addtimer(CALLBACK(target, TYPE_PROC_REF(/mob, playsound_local), source, 'sound/weapons/effects/searwall.ogg', 25, 1), rand(5,10))
				sleep(rand(CLICK_CD_RANGE, CLICK_CD_RANGE + 6))
				if(hits >= 3 && prob(70))
					target.playsound_local(source, get_sfx("bodyfall"), 25, 1)
					break
		if("esword")
			target.playsound_local(source, 'sound/weapons/saberon.ogg',15, 1)
			for(var/i in 1 to rand(4, 8))
				target.playsound_local(source, 'sound/weapons/blade1.ogg', 50, 1)
				if(i == 4)
					target.playsound_local(source, get_sfx("bodyfall"), 25, 1)
				sleep(rand(CLICK_CD_MELEE, CLICK_CD_MELEE + 6))
			target.playsound_local(source, 'sound/weapons/saberoff.ogg', 15, 1)
		if("gun")
			var/hits = 0
			for(var/i in 1 to rand(3, 6))
				target.playsound_local(source, get_sfx("gunshot"), 25)
				if(prob(60))
					addtimer(CALLBACK(target, TYPE_PROC_REF(/mob, playsound_local), source, 'sound/weapons/pierce.ogg', 25, 1), rand(5,10))
					hits++
				else
					addtimer(CALLBACK(target, TYPE_PROC_REF(/mob, playsound_local), source, "ricochet", 25, 1), rand(5,10))
				sleep(rand(CLICK_CD_RANGE, CLICK_CD_RANGE + 6))
				if(hits >= 2 && prob(80))
					target.playsound_local(source, get_sfx("bodyfall"), 25, 1)
					break
		if("stunprod") //Stunprod + cablecuff
			target.playsound_local(source, 'sound/weapons/egloves.ogg', 40, 1)
			target.playsound_local(source, get_sfx("bodyfall"), 25, 1)
			sleep(20)
			target.playsound_local(source, 'sound/weapons/cablecuff.ogg', 15, 1)
		if("harmbaton") //zap n slap
			target.playsound_local(source, 'sound/weapons/egloves.ogg', 40, 1)
			target.playsound_local(source, get_sfx("bodyfall"), 25, 1)
			sleep(20)
			for(var/i in 1 to rand(5, 12))
				target.playsound_local(source, "swing_hit", 50, 1)
				sleep(rand(CLICK_CD_MELEE, CLICK_CD_MELEE + 4))
		if("bomb") // Tick Tock
			for(var/i in 1 to rand(3, 11))
				target.playsound_local(source, 'sound/items/timer.ogg', 25, 0)
				sleep(15)
	qdel(src)

/datum/hallucination/items_other

/datum/hallucination/items_other/New(mob/living/carbon/C, forced = TRUE, item_type)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	var/item
	if(!item_type)
		item = pick(list("esword","taser","ebow","baton","dual_esword","clockspear","ttv","flash","armblade"))
	else
		item = item_type
	feedback_details += "Item: [item]"
	var/side
	var/image_file
	var/image/A = null
	var/list/mob_pool = list()

	for(var/mob/living/carbon/human/M in view(7,target))
		if(M != target)
			mob_pool += M
	if(!mob_pool.len)
		return

	var/mob/living/carbon/human/H = pick(mob_pool)
	feedback_details += " Mob: [H.real_name]"

	var/free_hand = H.get_empty_held_index_for_side(side = "left")
	if(free_hand)
		side = "left"
	else
		free_hand = H.get_empty_held_index_for_side(side = "right")
		if(free_hand)
			side = "right"

	if(side)
		switch(item)
			if("esword")
				if(side == "right")
					image_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
				else
					image_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
				target.playsound_local(H, 'sound/weapons/saberon.ogg',35,1)
				A = image(image_file,H,"swordred", layer=ABOVE_MOB_LAYER)
			if("dual_esword")
				if(side == "right")
					image_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
				else
					image_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
				target.playsound_local(H, 'sound/weapons/saberon.ogg',35,1)
				A = image(image_file,H,"dualsaberred1", layer=ABOVE_MOB_LAYER)
			if("taser")
				if(side == "right")
					image_file = 'icons/mob/inhands/weapons/guns_righthand.dmi'
				else
					image_file = 'icons/mob/inhands/weapons/guns_lefthand.dmi'
				A = image(image_file,H,"advtaserstun4", layer=ABOVE_MOB_LAYER)
			if("ebow")
				if(side == "right")
					image_file = 'icons/mob/inhands/weapons/guns_righthand.dmi'
				else
					image_file = 'icons/mob/inhands/weapons/guns_lefthand.dmi'
				A = image(image_file,H,"crossbow", layer=ABOVE_MOB_LAYER)
			if("baton")
				if(side == "right")
					image_file = 'icons/mob/inhands/equipment/security_righthand.dmi'
				else
					image_file = 'icons/mob/inhands/equipment/security_lefthand.dmi'
				target.playsound_local(H, "sparks",75,1,-1)
				A = image(image_file,H,"baton", layer=ABOVE_MOB_LAYER)
			if("clockspear")
				if(side == "right")
					image_file = 'icons/mob/inhands/antag/clockwork_righthand.dmi'
				else
					image_file = 'icons/mob/inhands/antag/clockwork_lefthand.dmi'
				A = image(image_file,H,"ratvarian_spear", layer=ABOVE_MOB_LAYER)
			if("ttv")
				if(side == "right")
					image_file = 'icons/mob/inhands/weapons/bombs_righthand.dmi'
				else
					image_file = 'icons/mob/inhands/weapons/bombs_lefthand.dmi'
				A = image(image_file,H,"ttv", layer=ABOVE_MOB_LAYER)
			if("flash")
				if(side == "right")
					image_file = 'icons/mob/inhands/equipment/security_righthand.dmi'
				else
					image_file = 'icons/mob/inhands/equipment/security_lefthand.dmi'
				A = image(image_file,H,"flashtool", layer=ABOVE_MOB_LAYER)
			if("armblade")
				if(side == "right")
					image_file = 'icons/mob/inhands/antag/changeling_righthand.dmi'
				else
					image_file = 'icons/mob/inhands/antag/changeling_lefthand.dmi'
				target.playsound_local(H, 'sound/effects/blobattack.ogg',30,1)
				A = image(image_file,H,"arm_blade", layer=ABOVE_MOB_LAYER)
		if(target.client)
			target.client.images |= A
			sleep(rand(150,250))
			if(item == "esword" || item == "dual_esword")
				target.playsound_local(H, 'sound/weapons/saberoff.ogg',35,1)
			if(item == "armblade")
				target.playsound_local(H, 'sound/effects/blobattack.ogg',30,1)
			target.client.images.Remove(A)
	qdel(src)

/datum/hallucination/delusion
	var/list/image/delusions = list()

/// Used for making custom delusions.
/datum/hallucination/delusion/custom

/datum/hallucination/delusion/New(mob/living/carbon/C, forced, force_kind = null , duration = 300,skip_nearby = TRUE, custom_icon = null, custom_icon_file = null, custom_name = null)
	set waitfor = FALSE
	. = ..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	var/image/A = null
	var/kind = force_kind ? force_kind : pick("nothing","monkey","corgi","carp","skeleton","demon","zombie")
	feedback_details += "Type: [kind]"
	var/list/nearby
	if(skip_nearby)
		nearby = get_hearers_in_view(7, target)
	for(var/mob/living/carbon/human/H in GLOB.alive_mob_list)
		if(H == target)
			continue
		if(skip_nearby && (H in nearby))
			continue
		switch(kind)
			if("nothing")
				A = image('icons/effects/effects.dmi',H,"nothing")
				A.name = "..."
			if("monkey")//Monkey
				A = image('icons/mob/monkey.dmi',H,"monkey1")
				A.name = "Monkey ([rand(1,999)])"
			if("carp")//Carp
				A = image('icons/mob/animal.dmi',H,"carp")
				A.name = "Space Carp"
			if("corgi")//Corgi
				A = image('icons/mob/pets.dmi',H,"corgi")
				A.name = "Corgi"
			if("skeleton")//Skeletons
				A = image('icons/mob/human.dmi',H,"skeleton")
				A.name = "Skeleton"
			if("zombie")//Zombies
				A = image('icons/mob/human.dmi',H,"zombie")
				A.name = "Zombie"
			if("demon")//Demon
				A = image('icons/mob/mob.dmi',H,"daemon")
				A.name = "Demon"
			if("custom")
				A = image(custom_icon_file, H, custom_icon)
				A.name = custom_name
		A.override = 1
		delusions += A
	// Картинки свежие: `|=` по одной сверял каждую со всеми картинками клиента, и так на каждого человека станции.
	if(target.client)
		owner_client = target.client
		owner_client.images += delusions
	if(duration)
		QDEL_IN(src, duration)

/datum/hallucination/delusion/Destroy()
	if(owner_client)
		owner_client.images -= delusions
	delusions = null
	return ..()

/datum/hallucination/self_delusion
	var/image/delusion

/datum/hallucination/self_delusion/New(mob/living/carbon/C, forced, force_kind = null , duration = 300, custom_icon = null, custom_icon_file = null, wabbajack = TRUE) //set wabbajack to false if you want to use another fake source
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	var/image/A = null
	var/kind = force_kind ? force_kind : pick("monkey","corgi","carp","skeleton","demon","zombie","robot")
	feedback_details += "Type: [kind]"
	switch(kind)
		if("monkey")//Monkey
			A = image('icons/mob/monkey.dmi',target,"monkey1")
		if("carp")//Carp
			A = image('icons/mob/animal.dmi',target,"carp")
		if("corgi")//Corgi
			A = image('icons/mob/pets.dmi',target,"corgi")
		if("skeleton")//Skeletons
			A = image('icons/mob/human.dmi',target,"skeleton")
		if("zombie")//Zombies
			A = image('icons/mob/human.dmi',target,"zombie")
		if("demon")//Demon
			A = image('icons/mob/mob.dmi',target,"daemon")
		if("robot")//Cyborg
			A = image('icons/mob/robots.dmi',target,"robot")
			target.playsound_local(target,'sound/voice/liveagain.ogg', 75, 1)
		if("custom")
			A = image(custom_icon_file, target, custom_icon)
	A.override = 1
	if(target.client)
		if(wabbajack)
			to_chat(target, "<span class='italics'>...wabbajack...wabbajack...</span>")
			target.playsound_local(target,'sound/magic/staff_change.ogg', 50, 1)
		delusion = A
		owner_client = target.client
		owner_client.images |= A
	QDEL_IN(src, duration)

/datum/hallucination/self_delusion/Destroy()
	if(owner_client)
		owner_client.images.Remove(delusion)
	delusion = null
	return ..()

/datum/hallucination/bolts
	var/list/locks = list()

/datum/hallucination/bolts/New(mob/living/carbon/C, forced, door_number)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	if(!door_number)
		door_number = rand(0,4) //if 0 bolts all visible doors
	var/count = 0
	feedback_details += "Door amount: [door_number]"
	for(var/obj/machinery/door/airlock/A in range(7, target))
		if(count>door_number && door_number>0)
			break
		if(!A.density)
			continue
		count++
		var/obj/effect/hallucination/fake_door_lock/lock = new(get_turf(A))
		lock.target = target
		lock.airlock = A
		locks += lock
		lock.lock()
		sleep(rand(4,12))
	sleep(100)
	for(var/obj/effect/hallucination/fake_door_lock/lock in locks)
		locks -= lock
		lock.unlock()
		sleep(rand(4,12))
	qdel(src)

/obj/effect/hallucination/fake_door_lock
	layer = CLOSED_DOOR_LAYER + 1 //for Bump priority
	var/image/bolt_light
	var/obj/machinery/door/airlock/airlock

/obj/effect/hallucination/fake_door_lock/proc/lock()
	bolt_light = image(airlock.overlays_file, get_turf(airlock), "lights_bolts",layer=airlock.layer+0.1)
	if(target.client)
		target.client.images |= bolt_light
		target.playsound_local(get_turf(airlock), 'sound/machines/boltsdown.ogg',30,0,3)

/obj/effect/hallucination/fake_door_lock/proc/unlock()
	if(target.client)
		target.client.images.Remove(bolt_light)
		target.playsound_local(get_turf(airlock), 'sound/machines/boltsup.ogg',30,0,3)
	qdel(src)

/obj/effect/hallucination/fake_door_lock/CanAllowThrough(atom/movable/mover, turf/_target)
	. = ..()
	if(mover == target && airlock.density)
		return FALSE

/datum/hallucination/chat

/datum/hallucination/chat/New(mob/living/carbon/C, forced = TRUE, force_radio, specific_message)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	var/target_name = target.first_name()
	var/speak_messages = list("[pick_list_replacements(HAL_LINES_FILE, "suspicion")]",\
		"[pick_list_replacements(HAL_LINES_FILE, "conversation")]",\
		"[pick_list_replacements(HAL_LINES_FILE, "greetings")][target.first_name()]!",\
		"[pick_list_replacements(HAL_LINES_FILE, "getout")]",\
		"[pick_list_replacements(HAL_LINES_FILE, "weird")]",\
		"[pick_list_replacements(HAL_LINES_FILE, "didyouhearthat")]",\
		"[pick_list_replacements(HAL_LINES_FILE, "doubt")]",\
		"[pick_list_replacements(HAL_LINES_FILE, "aggressive")]",\
		"[pick_list_replacements(HAL_LINES_FILE, "help")]!!",\
		"[pick_list_replacements(HAL_LINES_FILE, "escape")]",\
		"Я заражён, [pick_list_replacements(HAL_LINES_FILE, "infection_advice")]!")

	var/radio_messages = list("[pick_list_replacements(HAL_LINES_FILE, "people")] [pick_list_replacements(HAL_LINES_FILE, "accusations")]!",\
		"Помогите!",\
		"[pick_list_replacements(HAL_LINES_FILE, "threat")] в [pick_list_replacements(HAL_LINES_FILE, "location")][prob(50)?"!":"!!"]",\
		"[pick("Где [target.first_name()]?", "Аррестуйте [target.first_name()]!")]",\
		"[pick("По","Кто-нибудь, по","От")]зовите шаттл!",\
		"[pick_list_replacements(HAL_LINES_FILE, "prikols")]",\
		"У [pick_list_replacements(HAL_LINES_FILE, "jobs")] [pick_list_replacements(HAL_LINES_FILE, "tator-items")]!!!",\
		"ИИ [pick("сбойный", "уничтожен")]!!")

	var/datum/language/understood_language = target.get_random_understood_language()
	var/mob/living/carbon/person = hallucination_pick_talker(target, view(target))
	if(person && !force_radio) //Basic talk
		var/chosen = specific_message
		if(!chosen)
			chosen = capitalize(pick(speak_messages))
		chosen = replacetext(chosen, "%TARGETNAME%", target_name)
		var/message = target.hear_fake_speech(person, understood_language, chosen)
		feedback_details += "Type: Talk, Source: [person.real_name], Message: [message]"
	else // Radio talk
		var/chosen = specific_message
		if(!chosen)
			chosen = capitalize(pick(radio_messages))
		chosen = replacetext(chosen, "%TARGETNAME%", target_name)
		var/list/humans = hallucination_radio_talkers(target)
		if(!length(humans))
			qdel(src)
			return
		person = pick(humans)
		var/message = target.hear_fake_speech(person, understood_language, chosen, FREQ_COMMON)
		feedback_details += "Type: Radio, Source: [person.real_name], Message: [message]"
	qdel(src)

/// Голос, которого нет ни на лице, ни на карте, выдал бы замаскированного, хотя тот молчит.
/proc/hallucination_voice_gives_away(mob/living/carbon/person)
	if(!ishuman(person))
		return FALSE
	var/mob/living/carbon/human/human_person = person
	var/voice = human_person.GetVoice()
	if(voice == "Unknown" || voice == human_person.get_id_name(""))
		return FALSE
	return human_person.name_override || voice != human_person.get_face_name("")

/// Ближайший из candidates, кто может говорить и чей голос не выдаёт маскировку; null - говорить рядом некому.
/proc/hallucination_pick_talker(mob/living/target, list/candidates)
	for(var/mob/living/carbon/candidate in candidates)
		if(candidate == target || candidate.stat != CONSCIOUS || hallucination_voice_gives_away(candidate))
			continue
		if(!. || get_dist(target, candidate) < get_dist(target, .))
			. = candidate

/// Кто на станции может сказать target что-то по рации.
/proc/hallucination_radio_talkers(mob/living/target)
	. = list()
	for(var/mob/living/carbon/human/human_mob in GLOB.alive_mob_list)
		var/turf/human_turf = get_turf(human_mob)
		if(human_mob != target && human_turf && is_station_level(human_turf.z) && hallucination_radio_voice_ok(human_mob))
			. += human_mob

/// Голос по рации, который ничего не выдаёт о молчащем: гарнитура есть, голос виден по лицу или карте, карта своя и с его настоящей должностью.
/proc/hallucination_radio_voice_ok(mob/living/carbon/human/person)
	if(person.stat != CONSCIOUS || hallucination_voice_gives_away(person))
		return FALSE
	// Как say() с ";": правое ухо говорит, только когда левое пусто.
	var/obj/item/radio/headset/headset = person.ears || person.ears_extra
	if(!istype(headset) || !headset.on)
		return FALSE
	var/obj/item/card/id/card = person.wear_id?.GetID()
	if(!card)
		card = person.wear_neck?.GetID()
	if(!card)
		card = person.belt?.GetID()
	if(!card)
		return !istype(person.wear_id, /obj/item/modular_computer/pda)
	return card.registered_name == person.real_name && card.assignment == person.mind?.assigned_role

/datum/hallucination/message

/datum/hallucination/message/New(mob/living/carbon/C, forced = TRUE)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	var/list/mobpool = list()
	var/mob/living/carbon/human/other
	var/close_other = FALSE
	for(var/mob/living/carbon/human/H in oview(target, 7))
		if(get_dist(H, target) <= 1)
			other = H
			close_other = TRUE
			break
		mobpool += H
	if(!other && mobpool.len)
		other = pick(mobpool)

	var/list/message_pool = list()
	if(other)
		if(close_other) //increase the odds
			for(var/i in 1 to 5)
				message_pool.Add(span_warning("Что-то укололо меня!"))
		var/obj/item/storage/equipped_backpack = other.get_item_by_slot(ITEM_SLOT_BACK)
		if(istype(equipped_backpack))
			for(var/i in 1 to 5) //increase the odds
				message_pool.Add("<span class='notice'>[other] кладёт [pick(\
					"револьвер .357 калибра","energy sword","cryptographic sequencer","power sink","мини энергетический арбалет",\
					"гибридный тазер","электрошоковая дубинка","flash","шприцевой пистолет","циркулярная пила","tank transfer valve",\
					"ritual dagger","spellbook",\
					"импульсный карабин","запасная ID-карта капитана","ручной телепортер","hypospray","Антикварный лазерный пистолет","X-01 MultiPhase Energy Gun","station's blueprints"\
					)] в [equipped_backpack].</span>")

		message_pool.Add("<B>[other]</B> [pick("чихает","кашляет")].")

	message_pool.Add(span_notice("Что-то ползает по трубам...") , \
		span_notice("[pick("Рука", "Нога", "Спина", "Голова")] чешется.") ,\
		span_warning("Ощущаю [pick("жар","холод","сухость","сырость","головокружение","слабость")].") ,
		span_warning("В животе что-то грохочет.") ,
		span_warning("Голова болит.") ,
		span_warning("Голова гудит.") ,
		"<B>[target]</B> чихает.")
	if(prob(10))
		message_pool.Add(span_warning("Позади меня.") ,\
			span_warning("Кто-то тихо смеётся.") ,
			span_warning("Что-то движется.") ,
			span_warning("Что-то шумит на потолке.") ,
			span_warning("Что-то движется ко мне."))
	if(prob(10))
		message_pool.Add("[pick_list_replacements(HAL_LINES_FILE, "advice")]")
	var/chosen = pick(message_pool)
	feedback_details += "Message: [chosen]"
	to_chat(target, chosen)
	qdel(src)

/datum/hallucination/sounds

/datum/hallucination/sounds/New(mob/living/carbon/C, forced = TRUE, sound_type)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	var/turf/source = random_far_turf()
	if(!sound_type)
		sound_type = pick("airlock","airlock pry","console","flash","explosion","far explosion","mech","glass","alarm","beepsky","mech","wall decon","door hack","seth")
	feedback_details += "Type: [sound_type]"
	//Strange audio
	switch(sound_type)
		if("airlock")
			target.playsound_local(source,'sound/machines/airlock.ogg', 30, 1)
		if("airlock pry")
			target.playsound_local(source,'sound/machines/airlock_alien_prying.ogg', 100, 1)
			sleep(50)
			target.playsound_local(source, 'sound/machines/airlockforced.ogg', 30, 1)
		if("console")
			target.playsound_local(source,'sound/machines/terminal_prompt.ogg', 25, 1)
		if("explosion")
			if(prob(50))
				target.playsound_local(source,'sound/effects/explosion1.ogg', 50, 1)
			else
				target.playsound_local(source, 'sound/effects/explosion2.ogg', 50, 1)
		if("flash")
			target.playsound_local(source, 'sound/weapons/flash.ogg', 50, 1)
		if("far explosion")
			target.playsound_local(source, 'sound/effects/explosionfar.ogg', 50, 1)
		if("glass")
			target.playsound_local(source, pick('sound/effects/glassbr1.ogg','sound/effects/glassbr2.ogg','sound/effects/glassbr3.ogg'), 50, 1)
		if("alarm")
			target.playsound_local(source, 'sound/machines/alarm.ogg', 100, 0)
		if("beepsky")
			target.playsound_local(source, 'sound/voice/beepsky/freeze.ogg', 35, 0)
		if("mech")
			var/mech_dir = pick(GLOB.cardinals)
			for(var/i in 1 to rand(4,9))
				if(prob(75))
					target.playsound_local(source, 'sound/mecha/mechstep.ogg', 40, 1)
					source = get_step(source, mech_dir)
				else
					target.playsound_local(source, 'sound/mecha/mechturn.ogg', 40, 1)
					mech_dir = pick(GLOB.cardinals)
				sleep(10)
		//Deconstructing a wall
		if("wall decon")
			target.playsound_local(source, 'sound/items/welder.ogg', 50, 1)
			sleep(105)
			target.playsound_local(source, 'sound/items/welder2.ogg', 50, 1)
			sleep(15)
			target.playsound_local(source, 'sound/items/ratchet.ogg', 50, 1)
		//Hacking a door
		if("door hack")
			target.playsound_local(source, 'sound/items/screwdriver.ogg', 50, 1)
			sleep(rand(40,80))
			target.playsound_local(source, 'sound/machines/airlockforced.ogg', 30, 1)
		//funny announcement man
		if("seth")
			target.playsound_local(source,'sound/misc/seth.ogg', 50, 1)
	qdel(src)

/datum/hallucination/weird_sounds

/datum/hallucination/weird_sounds/New(mob/living/carbon/C, forced = TRUE, sound_type)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	var/turf/source = random_far_turf()
	if(!sound_type)
		sound_type = pick("phone","hallelujah","highlander","laughter","hyperspace","game over","creepy","tesla")
	feedback_details += "Type: [sound_type]"
	//Strange audio
	switch(sound_type)
		if("phone")
			target.playsound_local(source, 'sound/weapons/ring.ogg', 15)
			sleep(25)
			target.playsound_local(source, 'sound/weapons/ring.ogg', 15)
			sleep(25)
			target.playsound_local(source, 'sound/weapons/ring.ogg', 15)
			sleep(25)
			target.playsound_local(source, 'sound/weapons/ring.ogg', 15)
		if("hyperspace")
			target.playsound_local(null, 'sound/effects/hyperspace_begin.ogg', 50)
		if("hallelujah")
			target.playsound_local(source, 'sound/effects/pray_chaplain.ogg', 50)
		if("highlander")
			target.playsound_local(null, 'sound/misc/highlander.ogg', 50)
		if("game over")
			target.playsound_local(source, 'sound/misc/compiler-failure.ogg', 50)
		if("laughter")
			if(prob(50))
				target.playsound_local(source, 'sound/voice/human/womanlaugh.ogg', 50, 1)
			else
				target.playsound_local(source, pick('sound/voice/human/manlaugh1.ogg', 'sound/voice/human/manlaugh2.ogg'), 50, 1)
		if("creepy")
		//These sounds are (mostly) taken from Hidden: Source
			target.playsound_local(source, pick(CREEPY_SOUNDS), 50, 1)
		if("tesla") //Tesla loose!
			target.playsound_local(source, 'sound/magic/lightningbolt.ogg', 35, 1)
			sleep(30)
			target.playsound_local(source, 'sound/magic/lightningbolt.ogg', 65, 1)
			sleep(30)
			target.playsound_local(source, 'sound/magic/lightningbolt.ogg', 100, 1)

	qdel(src)

/datum/hallucination/stationmessage
	/// Текст и звук фантомного вознесения берутся из данных пути (ascension.dm)
	var/heretic_path_id

/datum/hallucination/stationmessage/New(mob/living/carbon/C, forced = TRUE, message, heretic_target = null, heretic_path = null)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	if(!message)
		message = pick("ratvar","shuttle dock","blob alert","malf ai","heretic","cult summon","meteors","supermatter")
	feedback_details += "Type: [message]"
	switch(message)
		if("blob alert")
			to_chat(target, "<h1 class='alert'>BНИМАНИЕ БИОУГРОЗА</h1>")
			to_chat(target, "<br><br><span class='alert'>Подтверждена вспышка биологической опасности пятого уровня на борту [station_name()]. Весь персонал должен сдерживать вспышку.</span><br><br>")
			SEND_SOUND(target, SSstation.announcer.event_sounds[ANNOUNCER_OUTBREAK5])
		if("ratvar")
			target.playsound_local(target, 'sound/machines/clockcult/ark_deathrattle.ogg', 50, FALSE, pressure_affected = FALSE)
			target.playsound_local(target, 'sound/effects/clockcult_gateway_disrupted.ogg', 50, FALSE, pressure_affected = FALSE)
			sleep(27)
			target.playsound_local(target, 'sound/effects/explosion_distant.ogg', 50, FALSE, pressure_affected = FALSE)
		if("shuttle dock")
			to_chat(target, "<h1 class='alert'>Priority Announcement</h1>")
			to_chat(target, "<br><br><span class='alert'>Эвакуационный Шаттл пристыковался к станции. У вас есть 3 минуты для посадки.</span><br><br>")
			SEND_SOUND(target, SSstation.announcer.event_sounds[ANNOUNCER_SHUTTLEDOCK])
		if("malf ai") //AI is doomsdaying!
			to_chat(target, "<h1 class='alert'>ВНИМАНИЕ: АНОМАЛИЯ</h1>")
			to_chat(target, "<br><br><span class='alert'>Все станционные системы подверглись воздействию вредоносного ПО. Немедленно отключите искусственный интеллект станции, во избежание её уничтожения.</span><br><br>")
			SEND_SOUND(target, SSstation.announcer.event_sounds[ANNOUNCER_AIMALF])
		if("heretic")
			var/mob/living/carbon/totally_real_heretic
			if(heretic_target)
				totally_real_heretic = heretic_target
			else
				totally_real_heretic = random_non_sec_crewmember()
			if(!totally_real_heretic)
				return

			heretic_path_id = heretic_path || heretic_ascension_random_path_id()
			var/list/fake_ascension = heretic_ascension_announcement(heretic_path_id, totally_real_heretic)
			if(!fake_ascension)
				return
			var/garbled_title = generate_fake_heretic_text()
			fake_priority_announce(
				text = "[garbled_title] [fake_ascension["text"]] [generate_fake_heretic_text()]",
				title = garbled_title,
				sound = fake_ascension["sound"],
			)
		if("cult summon")
			var/mob/living/carbon/human/totally_real_cult_leader = random_non_sec_crewmember()
			if(!totally_real_cult_leader)
				return

			var/area/fake_summon_area
			var/area/hallucinator_area = get_area(target)
			var/list/possible_areas = GLOB.the_station_areas.Copy()
			if(hallucinator_area)
				possible_areas -= hallucinator_area.type
			if(length(possible_areas))
				fake_summon_area = GLOB.areas_by_type[pick(possible_areas)]
			var/fake_area_name = fake_summon_area ? fake_summon_area.name : "неизвестном секторе"

			fake_priority_announce(
				text = "Зафиксирован ритуал призыва Нар'Си в [fake_area_name]. Главный участник: [totally_real_cult_leader.real_name]. Прервите ритуал любой ценой!",
				title = "[command_name()], Отдел Высших Измерений",
				sound = 'sound/music/antag/bloodcult/bloodcult_scribe.ogg',
			)
		if("meteors") //Meteors inbound!
			to_chat(target, "<h1 class='alert'>BНИМАНИЕ: МЕТЕОРЫ</h1>")
			to_chat(target, "<br><br><span class='alert'>[generateMeteorString(rand(60, 90),FALSE,pick(GLOB.cardinals))]</span><br><br>")
			SEND_SOUND(target, SSstation.announcer.event_sounds[ANNOUNCER_METEORS])
		if("supermatter")
			SEND_SOUND(target, 'sound/magic/charge.ogg')
			to_chat(target, "<span class='boldannounce'>Вы чувствуете, как реальность на мгновение искажается...</span>")

/datum/hallucination/hudscrew

/datum/hallucination/hudscrew/New(mob/living/carbon/C, forced = TRUE, screwyhud_type)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	//Screwy HUD
	var/chosen_screwyhud = screwyhud_type
	if(!chosen_screwyhud)
		chosen_screwyhud = pick(SCREWYHUD_CRIT,SCREWYHUD_DEAD,SCREWYHUD_HEALTHY)
	target.set_screwyhud(chosen_screwyhud, src)
	feedback_details += "Type: [target.hal_screwyhud]"
	sleep(rand(100,250))
	qdel(src)

/datum/hallucination/fake_alert

/datum/hallucination/fake_alert/New(mob/living/carbon/C, forced = TRUE, specific, duration = 150)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	var/alert_type = pick("not_enough_oxy","not_enough_tox","not_enough_co2","too_much_oxy","too_much_co2","too_much_tox","newlaw","nutrition","charge","gravity","fire","locked","hacked","temphot","tempcold","pressure")
	if(specific)
		alert_type = specific
	feedback_details += "Type: [alert_type]"
	switch(alert_type)
		if("not_enough_oxy")
			target.throw_alert(alert_type, /atom/movable/screen/alert/not_enough_oxy, override = TRUE)
		if("not_enough_tox")
			target.throw_alert(alert_type, /atom/movable/screen/alert/not_enough_tox, override = TRUE)
		if("not_enough_co2")
			target.throw_alert(alert_type, /atom/movable/screen/alert/not_enough_co2, override = TRUE)
		if("too_much_oxy")
			target.throw_alert(alert_type, /atom/movable/screen/alert/too_much_oxy, override = TRUE)
		if("too_much_co2")
			target.throw_alert(alert_type, /atom/movable/screen/alert/too_much_co2, override = TRUE)
		if("too_much_tox")
			target.throw_alert(alert_type, /atom/movable/screen/alert/too_much_tox, override = TRUE)
/*		if("nutrition")
			if(prob(50))
				target.throw_alert(alert_type, /atom/movable/screen/alert/fat, override = TRUE)
			else
				target.throw_alert(alert_type, /atom/movable/screen/alert/starving, override = TRUE)
*/
		if("gravity")
			target.throw_alert(alert_type, /atom/movable/screen/alert/weightless, override = TRUE)
		if("fire")
			target.throw_alert(alert_type, /atom/movable/screen/alert/fire, override = TRUE)
		if("temphot")
			alert_type = "temp"
			target.throw_alert(alert_type, /atom/movable/screen/alert/hot, 3, override = TRUE)
		if("tempcold")
			alert_type = "temp"
			target.throw_alert(alert_type, /atom/movable/screen/alert/cold, 3, override = TRUE)
		if("pressure")
			if(prob(50))
				target.throw_alert(alert_type, /atom/movable/screen/alert/highpressure, 2, override = TRUE)
			else
				target.throw_alert(alert_type, /atom/movable/screen/alert/lowpressure, 2, override = TRUE)
		//BEEP BOOP I AM A ROBOT
		if("newlaw")
			target.throw_alert(alert_type, /atom/movable/screen/alert/newlaw, override = TRUE)
		if("locked")
			target.throw_alert(alert_type, /atom/movable/screen/alert/locked, override = TRUE)
		if("hacked")
			target.throw_alert(alert_type, /atom/movable/screen/alert/hacked, override = TRUE)
		if("charge")
			target.throw_alert(alert_type, /atom/movable/screen/alert/emptycell, override = TRUE)
	sleep(duration)
	target.clear_alert(alert_type, clear_override = TRUE)
	qdel(src)

/datum/hallucination/items

/datum/hallucination/items/New(mob/living/carbon/C, forced = TRUE)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	//Strange items
	if(!target.halitem)
		target.halitem = new
		var/obj/item/l_hand = target.get_item_for_held_index(1)
		var/obj/item/r_hand = target.get_item_for_held_index(2)
		var/l = ui_hand_position(target.get_held_index_of_item(l_hand))
		var/r = ui_hand_position(target.get_held_index_of_item(r_hand))
		var/list/slots_free = list(l,r)
		if(l_hand)
			slots_free -= l
		if(r_hand)
			slots_free -= r
		if(ishuman(target))
			var/mob/living/carbon/human/H = target
			if(!H.belt)
				slots_free += ui_belt
			if(!H.l_store)
				slots_free += ui_storage1
			if(!H.r_store)
				slots_free += ui_storage2
		if(slots_free.len)
			target.halitem.screen_loc = pick(slots_free)
			target.halitem.layer = ABOVE_HUD_LAYER
			target.halitem.plane = ABOVE_HUD_PLANE
			switch(rand(1,6))
				if(1) //revolver
					target.halitem.icon = 'icons/obj/guns/projectile.dmi'
					target.halitem.icon_state = "revolver"
					target.halitem.name = "Revolver"
				if(2) //c4
					target.halitem.icon = 'icons/obj/grenade.dmi'
					target.halitem.icon_state = "plastic-explosive0"
					target.halitem.name = "C4"
					if(prob(25))
						target.halitem.icon_state = "plasticx40"
				if(3) //sword
					target.halitem.icon = 'icons/obj/items_and_weapons.dmi'
					target.halitem.icon_state = "sword0"
					target.halitem.name = "Energy Sword"
				if(4) //stun baton
					target.halitem.icon = 'icons/obj/items_and_weapons.dmi'
					target.halitem.icon_state = "stunbaton"
					target.halitem.name = "Stun Baton"
				if(5) //emag
					target.halitem.icon = 'icons/obj/card.dmi'
					target.halitem.icon_state = "emag"
					target.halitem.name = "Cryptographic Sequencer"
				if(6) //flashbang
					target.halitem.icon = 'icons/obj/grenade.dmi'
					target.halitem.icon_state = "flashbang1"
					target.halitem.name = "Flashbang"
			feedback_details += "Type: [target.halitem.name]"
			if(target.client)
				target.client.screen += target.halitem
			//не QDEL_IN: голый /obj не умеет снимать себя с client.screen и не
			//обнуляет halitem, из-за чего удалённый предмет вечно висел в screen
			//и в варе (а новые items-галлюцинации переставали срабатывать)
			addtimer(CALLBACK(target, TYPE_PROC_REF(/mob/living/carbon, clear_hallucination_item)), rand(150, 350))
		else
			//без свободного слота предмет некуда показать - не оставляем его
			//вечно висеть в варе (блокировал бы все будущие items-галлюцинации)
			QDEL_NULL(target.halitem)
	qdel(src)

///подчистить фантомный предмет items-галлюцинации: экран, вар, сам объект
/mob/living/carbon/proc/clear_hallucination_item()
	if(!halitem)
		return
	if(client)
		client.screen -= halitem
	QDEL_NULL(halitem)

/datum/hallucination/dangerflash

/datum/hallucination/dangerflash/New(mob/living/carbon/C, forced = TRUE, danger_type)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	//Flashes of danger
	if(!target.halimage)
		var/list/possible_points = list()
		for(var/turf/open/floor/F in view(target,world.view))
			possible_points += F
		if(possible_points.len)
			var/turf/open/floor/danger_point = pick(possible_points)
			if(!danger_type)
				danger_type = pick("lava","chasm","anomaly")
			switch(danger_type)
				if("lava")
					new /obj/effect/hallucination/danger/lava(danger_point, target)
				if("chasm")
					new /obj/effect/hallucination/danger/chasm(danger_point, target)
				if("anomaly")
					new /obj/effect/hallucination/danger/anomaly(danger_point, target)
	qdel(src)

/obj/effect/hallucination/danger
	layer = TURF_LAYER
	plane = FLOOR_PLANE
	var/image/image

/obj/effect/hallucination/danger/proc/show_icon()
	return

/obj/effect/hallucination/danger/proc/clear_icon()
	if(image && target.client)
		target.client.images -= image

/obj/effect/hallucination/danger/Initialize(mapload, _target)
	. = ..()
	target = _target
	show_icon()
	QDEL_IN(src, rand(200, 450))

/obj/effect/hallucination/danger/Destroy()
	clear_icon()
	. = ..()

/obj/effect/hallucination/danger/lava
	name = "lava"

/obj/effect/hallucination/danger/lava/show_icon()
	image = image('icons/turf/floors/lava.dmi',src,"smooth",layer)
	image.plane = plane
	if(target.client)
		target.client.images += image

/obj/effect/hallucination/danger/lava/Crossed(atom/movable/AM)
	. = ..()
	if(AM == target)
		target.adjustStaminaLoss(20)
		new /datum/hallucination/fire(target)

/obj/effect/hallucination/danger/chasm
	name = "chasm"

/obj/effect/hallucination/danger/chasm/show_icon()
	image = image('icons/turf/floors/Chasms.dmi',src,"smooth",TURF_LAYER)
	if(target.client)
		target.client.images += image

/obj/effect/hallucination/danger/chasm/Crossed(atom/movable/AM)
	if(AM == target)
		if(istype(target, /obj/effect/dummy/phased_mob))
			return
		to_chat(target, "<span class='userdanger'>You fall into the chasm!</span>")
		target.DefaultCombatKnockdown(40)
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(to_chat), target, "<span class='notice'>It's surprisingly shallow.</span>"), 15)
		QDEL_IN(src, 30)

/obj/effect/hallucination/danger/anomaly
	name = "flux wave anomaly"

/obj/effect/hallucination/danger/anomaly/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/effect/hallucination/danger/anomaly/process()
	if(prob(70))
		step(src,pick(GLOB.alldirs))

/obj/effect/hallucination/danger/anomaly/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/effect/hallucination/danger/anomaly/show_icon()
	image = image('icons/effects/effects.dmi',src,"electricity2",OBJ_LAYER+0.01)
	if(target.client)
		target.client.images += image

/obj/effect/hallucination/danger/anomaly/Crossed(atom/movable/AM)
	if(AM == target)
		new /datum/hallucination/shock(target)

/// Предсмертное сообщение target в том виде, в каком deadchat_broadcast() показывает его мёртвому в теле.
/proc/hallucination_deathrattle(mob/living/target)
	return span_deadsay("<b>[target.mind?.name || target.real_name]</b>[span_linkify(" has died at <b>[get_area_name(target)]</b>.")]")

/// Реплика speaker в deadchat, собранная как в say_dead().
/proc/hallucination_deadchat_say(mob/speaker, message)
	var/name = speaker.mind?.name || speaker.real_name
	var/alt_name = ""
	var/mob/dead/observer/ghost = speaker
	if(isobserver(speaker) && ghost.deadchat_name)
		name = ghost.deadchat_name
	else if(name != speaker.real_name)
		alt_name = " (died as [speaker.real_name])"
	var/spanned = speaker.say_quote(speaker.say_emphasis(message))
	var/source = "<span class='game'><span class='prefix'>DEAD:</span> <span class='name'>[name]</span>[alt_name]"
	return span_deadsay("[source][span_linkify(" <span class='message'>[emoji_parse(spanned)]</span></span>")]")

/datum/hallucination/death

/datum/hallucination/death/New(mob/living/carbon/C, forced = TRUE)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	target.set_screwyhud(SCREWYHUD_DEAD, src)
	target.Knockdown(300)
	target.silent += 10
	if(!(target.client?.prefs.toggles & DISABLE_DEATHRATTLE))
		to_chat(target, hallucination_deathrattle(target))
	if(prob(50))
		var/mob/fakemob
		var/list/dead_people = list()
		var/list/ignoring = target.client?.prefs.ignoring
		for(var/mob/dead/observer/G in GLOB.player_list)
			if(!G.client?.holder?.fakekey && ignoring && (G.key in ignoring))
				continue
			dead_people += G
		if(LAZYLEN(dead_people))
			fakemob = pick(dead_people)
		else
			fakemob = target //ever been so lonely you had to haunt yourself?
		if(fakemob)
			sleep(rand(20, 50))
			to_chat(target, hallucination_deadchat_say(fakemob, pick("rip","why did i just drop dead?","hey [target.first_name()]","git gud","you too?","is the AI rogue?",\
			 "i[prob(50)?" fucking":""] hate [pick("blood cult", "clock cult", "revenants", "this round","this","myself","admins","you")]")), avoid_highlighting = fakemob == target)
	sleep(rand(70,90))
	if(QDELETED(src) || QDELETED(target))
		qdel(src)
		return
	target.set_screwyhud(SCREWYHUD_NONE, src)
	target.SetKnockdown(0)
	target.silent = FALSE
	qdel(src)

/datum/hallucination/fire
	var/active = TRUE
	var/stage = 0
	var/image/fire_overlay

/datum/hallucination/fire/New(mob/living/carbon/C, forced = TRUE)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	target.fire_stacks = max(target.fire_stacks, 0.1) //Placebo flammability
	fire_overlay = image('icons/mob/OnFire.dmi', target, "Standing", ABOVE_MOB_LAYER)
	// Между добавлением и снятием картинки лежат десятки секунд снов: читать
	// target.client на снятии нельзя, иначе разлогинившийся/сменивший тело игрок
	// уносит картинку в свой client.images навсегда.
	if(target.client)
		owner_client = target.client
		owner_client.images += fire_overlay
	to_chat(target, "<span class='userdanger'>Вы горите!</span>")
	target.throw_alert("fire", /atom/movable/screen/alert/fire, override = TRUE)
	sleep(20)
	for(var/i in 1 to 3)
		if(target.fire_stacks <= 0)
			clear_fire()
			return
		stage++
		update_temp()
		sleep(30)
	for(var/i in 1 to rand(5, 10))
		if(target.fire_stacks <= 0)
			clear_fire()
			return
		target.adjustStaminaLoss(15)
		sleep(20)
	clear_fire()

/datum/hallucination/fire/proc/update_temp()
	if(stage <= 0)
		target.clear_alert("temp", clear_override = TRUE)
	else
		target.clear_alert("temp", clear_override = TRUE)
		target.throw_alert("temp", /atom/movable/screen/alert/hot, stage, override = TRUE)

/datum/hallucination/fire/proc/clear_fire()
	if(!active)
		return
	active = FALSE
	target.clear_alert("fire", clear_override = TRUE)
	if(owner_client)
		owner_client.images -= fire_overlay
	QDEL_NULL(fire_overlay)
	while(stage > 0)
		stage--
		update_temp()
		sleep(30)
	qdel(src)

/datum/hallucination/fire/Destroy()
	// Снос датума мимо clear_fire() (qdel от админа, удаление цели) тоже обязан
	// снять картинку с того клиента, которому её реально выдали.
	if(owner_client && fire_overlay)
		owner_client.images -= fire_overlay
	QDEL_NULL(fire_overlay)
	return ..()

/datum/hallucination/shock
	var/image/shock_image
	var/image/electrocution_skeleton_anim

/datum/hallucination/shock/New(mob/living/carbon/C, forced = TRUE)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	shock_image = image(target, target, dir = target.dir)
	shock_image.appearance_flags |= KEEP_APART
	shock_image.color = rgb(0,0,0)
	shock_image.override = TRUE
	electrocution_skeleton_anim = image('icons/mob/human.dmi', target, icon_state = "electrocuted_base", layer=ABOVE_MOB_LAYER)
	electrocution_skeleton_anim.appearance_flags |= RESET_COLOR|KEEP_APART
	to_chat(target, "<span class='userdanger'>You feel a powerful shock course through your body!</span>")
	// Картинки снимает отложенный колбек через 4 секунды - к тому моменту target.client
	// может быть уже чужим (логаут, крио, смена тела), поэтому запоминаем клиент.
	if(target.client)
		owner_client = target.client
		owner_client.images |= shock_image
		owner_client.images |= electrocution_skeleton_anim
	addtimer(CALLBACK(src, PROC_REF(reset_shock_animation)), 40)
	target.playsound_local(get_turf(src), "sparks", 100, 1)
	target.staminaloss += 50
	target.Stun(40)
	target.jitteriness += 1000
	target.do_jitter_animation(target.jitteriness)
	addtimer(CALLBACK(src, PROC_REF(shock_drop)), 20)

/datum/hallucination/shock/proc/reset_shock_animation()
	if(owner_client)
		owner_client.images.Remove(shock_image)
		owner_client.images.Remove(electrocution_skeleton_anim)

/datum/hallucination/shock/Destroy()
	if(owner_client && shock_image)
		owner_client.images.Remove(shock_image)
	if(owner_client && electrocution_skeleton_anim)
		owner_client.images.Remove(electrocution_skeleton_anim)
	QDEL_NULL(shock_image)
	QDEL_NULL(electrocution_skeleton_anim)
	return ..()

/datum/hallucination/shock/proc/shock_drop()
	target.jitteriness = max(target.jitteriness - 990, 10) //Still jittery, but vastly less
	target.DefaultCombatKnockdown(60)

/datum/hallucination/husks
	/// Своя ссылка на выданную картинку - target.halbody к моменту снятия может смениться.
	var/image/husk_image

/datum/hallucination/husks/New(mob/living/carbon/C, forced = TRUE)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	if(!target.halbody)
		var/list/possible_points = list()
		for(var/turf/open/floor/F in target.fov_view(world.view))
			possible_points += F
		if(possible_points.len)
			var/turf/open/floor/husk_point = pick(possible_points)
			switch(rand(1,4))
				if(1)
					var/image/body = image('icons/mob/human.dmi',husk_point,"husk",TURF_LAYER)
					var/matrix/M = matrix()
					M.Turn(90)
					body.transform = M
					target.halbody = body
				if(2,3)
					target.halbody = image('icons/mob/human.dmi',husk_point,"husk",TURF_LAYER)
				if(4)
					target.halbody = image('icons/mob/alien.dmi',husk_point,"alienother",TURF_LAYER)

			// Держим свою ссылку на картинку: за время сна цель может уйти в крио или
			// сменить тело, и тогда ни target, ни target.client уже не те, кому её выдали.
			husk_image = target.halbody
			if(target.client)
				owner_client = target.client
				owner_client.images += husk_image
			sleep(rand(30,50)) //Only seen for a brief moment.
	qdel(src)

/datum/hallucination/husks/Destroy()
	if(owner_client && husk_image)
		owner_client.images -= husk_image
	// halbody на цели - это флаг "один труп за раз"; снимаем только свою картинку.
	if(target && target.halbody == husk_image)
		target.halbody = null
	QDEL_NULL(husk_image)
	return ..()

//hallucination projectile code in code/modules/projectiles/projectile/special.dm
/datum/hallucination/stray_bullet

/datum/hallucination/stray_bullet/New(mob/living/carbon/C, forced = TRUE)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	var/list/turf/startlocs = list()
	for(var/turf/open/T in target.fov_view(world.view+1)-view(world.view,target))
		startlocs += T
	if(!startlocs.len)
		qdel(src)
		return
	var/turf/start = pick(startlocs)
	var/proj_type = pick(subtypesof(/obj/item/projectile/hallucination))
	feedback_details += "Type: [proj_type]"
	var/obj/item/projectile/hallucination/H = new proj_type(start)
	target.playsound_local(start, H.hal_fire_sound, 60, 1)
	H.hal_target = target
	H.preparePixelProjectile(target, start)
	H.fire()
	qdel(src)

/datum/hallucination/sleeping_carp

/datum/hallucination/sleeping_carp/New(mob/living/carbon/C, forced = TRUE)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	var/list/mobsyup
	for (var/mob/living/carbon/A in orange(C,1))
		if (get_dist(C,A) < 2)
			LAZYADD(mobsyup,A)
	if (!LAZYLEN(mobsyup))
		qdel(src)
		return
	var/mob/living/carbon/G = pick(mobsyup)
	if (prob(50))
		C.visible_message("<span class='warning'>[C] falls to the ground screaming and clutching [C.ru_ego()] wrist!</span>", \
						  "<span class='userdanger'>[G] grabs your wrist and violently wrenches it to the side!</span>")
		C.emote("scream")
		C.dropItemToGround(C.get_active_held_item())
		C.DefaultCombatKnockdown(60)
	else
		to_chat(C,"<span class='userdanger'>[G] violently grabs you!</span>")
	qdel(src)

/datum/hallucination/naked
	var/image/image

/datum/hallucination/naked/New(mob/living/carbon/C, forced = TRUE)
	set waitfor = FALSE
	..()
	if(QDELETED(src)) // Родитель отменил галлюцинацию: показывать её некому
		return
	if (C.client && C.client.prefs)
		var/datum/preferences/prefs = C.client.prefs
		var/mob/living/carbon/human/dummy/M = generate_or_wait_for_human_dummy(DUMMY_HUMAN_SLOT_HALLUCINATION)
		prefs.copy_to(M)
		CHECK_TICK
		image = image(M,C)
		unset_busy_human_dummy(DUMMY_HUMAN_SLOT_HALLUCINATION)
		image.override = TRUE
		// generate_or_wait_for_human_dummy() спит, так что клиент мог уйти уже после проверки
		// выше: без гарда тут падал рантайм, и QDEL_IN ниже не взводился - датум жил вечно.
		owner_client = C.client
		if(owner_client)
			owner_client.images |= image
		QDEL_IN(src, 20 SECONDS)

/datum/hallucination/naked/Destroy()
	if(owner_client)
		owner_client.images.Remove(image)
	image = null
	return ..()

/// Helper to give the passed mob the ability to select a hallucination from the list of all hallucination subtypes.
/proc/select_hallucination_type(mob/user, message = "Select a hallucination subtype", title = "Choose Hallucination")
	var/static/list/hallucinations
	if(!hallucinations)
		hallucinations = typesof(/datum/hallucination)
		for(var/datum/hallucination/hallucination_type as anything in hallucinations)
			if(initial(hallucination_type.abstract_hallucination_parent) == hallucination_type)
				hallucinations -= hallucination_type

	var/chosen = tgui_input_list(user, message, title, hallucinations)
	if(!chosen || !ispath(chosen, /datum/hallucination))
		return null

	return chosen

/// Helper to give the passed mob the ability to create a delusion hallucination (even a custom one).
/// Returns a list of arguments - pass these to _cause_hallucination to cause the desired hallucination
/proc/create_delusion(mob/user)
	var/static/list/delusions
	if(!delusions)
		delusions = typesof(/datum/hallucination/delusion)
		for(var/datum/hallucination/delusion_type as anything in delusions)
			if(initial(delusion_type.abstract_hallucination_parent) == delusion_type)
				delusions -= delusion_type

	var/chosen = tgui_input_list(user, "Select a delusion type. Custom will allow for custom icon entry.", "Select Delusion", delusions)
	if(!chosen || !ispath(chosen, /datum/hallucination/delusion))
		return

	var/list/delusion_args = list()
	var/static/list/options = list("Yes", "No")
	var/duration = tgui_input_number(user, "How long should it last in seconds?", "Delusion: Duration", max_value = INFINITY, min_value = 1, default = 30)
	var/affects_us = (tgui_alert(user, "Should they see themselves as the delusion?", "Delusion: Affects us", options) == "Yes")
	var/affects_others = (tgui_alert(user, "Should they see everyone else delusion?", "Delusion: Affects others", options) == "Yes")
	var/skip_nearby = (tgui_alert(user, "Should the delusion only affect people outside of their view?", "Delusion: Skip in view", options) == "Yes")
	var/play_wabbajack = (tgui_alert(user, "Play the wabbajack sound when it happens?", "Delusion: Wabbajack sound", options) == "Yes")

	delusion_args = list(
		chosen,
		"forced delusion",
		duration = duration * 1 SECONDS,
		affects_us = affects_us,
		affects_others = affects_others,
		skip_nearby = skip_nearby,
		play_wabbajack = play_wabbajack,
	)

	if(ispath(chosen, /datum/hallucination/delusion/custom))
		var/custom_icon_file = input(user, "Pick file for custom delusion:", "Custom Delusion: File") as null|file
		if(!custom_icon_file)
			return

		var/custom_icon_state = tgui_input_text(user, "What icon state do you wanna use from the file?", "Custom Delusion: Icon State")
		if(!custom_icon_state)
			return

		var/custom_name = tgui_input_text(user, "What name should it show up as? (Can be empty)", "Custom Delusion: Name")

		delusion_args += list(
			custom_icon_file = custom_icon_file,
			custom_icon_state = custom_icon_state,
			custom_name = custom_name,
		)

	return delusion_args
