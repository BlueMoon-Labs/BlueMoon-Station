///////////////////////////////////////
///////////HALLOWEEN CONTENT///////////
///////////////////////////////////////


//spooky recipes

/datum/crafting_recipe/food/sugarcookie/spookyskull
	time = 15
	name = "Sugar cookie"
	reqs = list(
		/datum/reagent/consumable/sugar = 5,
		/obj/item/reagent_containers/food/snacks/pastrybase = 1
	)
	result = /obj/item/reagent_containers/food/snacks/sugarcookie/spookyskull
	subcategory = CAT_PASTRY

/datum/crafting_recipe/food/sugarcookie/spookycoffin
	time = 15
	name = "Sugar cookie"
	reqs = list(
		/datum/reagent/consumable/sugar = 5,
		/datum/reagent/consumable/coffee = 5,
		/obj/item/reagent_containers/food/snacks/pastrybase = 1
	)
	result = /obj/item/reagent_containers/food/snacks/sugarcookie/spookycoffin
	subcategory = CAT_PASTRY


//////////////////////////////
//Spookoween trapped closets//
//////////////////////////////

#define SPOOKY_SKELETON 1
#define ANGRY_FAITHLESS 2
#define SCARY_BATS 		3
#define INSANE_CLOWN	4
#define HOWLING_GHOST	5
#define EVILL_HUNTER    6
#define SPOOKY_SKELETON_DELETE_DELAY (9 SECONDS)

//Spookoween variables
/obj/structure/closet
	armor_type = /datum/armor/closet
	var/trapped = 0
	var/mob/trapped_mob

/obj/structure/closet/Initialize(mapload)
	. = ..()
	if(mapload && !is_hilbert_hotel_area(get_area(src)) && prob(1))
		set_spooky_trap()

/obj/structure/closet/dump_contents(var/override = TRUE)
	// Привезённый в отель шкаф тоже не должен выпускать случайного моба.
	if(trapped && is_hilbert_hotel_area(get_area(src)))
		trapped = 0
		var/mob/removed_trapped_mob = trapped_mob
		set_trapped_mob(null)
		if(removed_trapped_mob)
			qdel(removed_trapped_mob)
	..()
	trigger_spooky_trap()

/obj/structure/closet/proc/set_trapped_mob(mob/new_trapped_mob)
	if(trapped_mob == new_trapped_mob)
		return
	if(trapped_mob)
		UnregisterSignal(trapped_mob, COMSIG_PARENT_QDELETING)
	trapped_mob = new_trapped_mob
	if(trapped_mob)
		RegisterSignal(trapped_mob, COMSIG_PARENT_QDELETING, PROC_REF(on_trapped_mob_qdeleting))

/obj/structure/closet/proc/on_trapped_mob_qdeleting(mob/source)
	SIGNAL_HANDLER
	if(source == trapped_mob)
		set_trapped_mob(null)

/obj/structure/closet/proc/set_spooky_trap()
	if(is_hilbert_hotel_area(get_area(src)))
		return
	if(prob(5))
		trapped = INSANE_CLOWN
		return
	if(prob(8))
		trapped = EVILL_HUNTER
		return
	if(prob(10))
		trapped = ANGRY_FAITHLESS
		return
	if(prob(15))
		trapped = SCARY_BATS
		return
	if(prob(20))
		trapped = HOWLING_GHOST
		return
	else
		var/mob/living/carbon/human/H = new(loc)
		H.makeSkeleton()
		H.health = 1e5
		insert(H)
		set_trapped_mob(H)
		trapped = SPOOKY_SKELETON
		return

/obj/structure/closet/proc/trigger_spooky_trap()
	if(!trapped)
		return

	else if(trapped == SPOOKY_SKELETON)
		visible_message("<span class='userdanger'><font size='5'>БУУ!</font></span>")
		playsound(loc, 'sound/spookoween/girlscream.ogg', 500, 1)
		trapped = 0
		var/mob/doomed_mob = trapped_mob
		set_trapped_mob(null)
		QDEL_IN(doomed_mob, SPOOKY_SKELETON_DELETE_DELAY)

	else if(trapped == HOWLING_GHOST)
		visible_message("<span class='userdanger'><font size='5'>[pick("OooOOooooOOOoOoOOooooOOOOO", "БуУууУуУУУУ", "БУУ!", "УуУУуУ	уУ")]</font></span>")
		playsound(loc, 'sound/spookoween/ghosty_wind.ogg', 500, 1)
		new /mob/living/simple_animal/hostile/construct/shade/howling_ghost(loc)
		trapped = 0

	else if(trapped == SCARY_BATS)
		visible_message("<span class='userdanger'><font size='5'>Береги прическу!</font></span>")
		playsound(loc, 'sound/spookoween/bats.ogg', 500, 1)
		var/number = rand(1,3)
		for(var/i=0,i < number,i++)
			new /mob/living/simple_animal/hostile/retaliate/bat(loc)
		trapped = 0

	else if(trapped == ANGRY_FAITHLESS)
		visible_message("<span class='userdanger'>Комод с треском открывается!</span>")
		visible_message("<span class='userdanger'><font size='5'>ОНО ИСТОЧАЕТ ЧИСТЕЙШЕЕ ЗЛО! ЛУЧШЕ УНОСИ НОГИ!!!</font></span>")
		playsound(loc, 'sound/hallucinations/wail.ogg', 500, 1)
		var/mob/living/simple_animal/hostile/faithless/F = new(loc)
		trapped = 0
		QDEL_IN(F, 120)

	else if(trapped == INSANE_CLOWN)
		visible_message("<span class='userdanger'><font size='5'>...</font></span>")
		playsound(loc, 'sound/spookoween/scary_clown_appear.ogg', 500, 1)
		spawn_atom_to_turf(/mob/living/simple_animal/hostile/retaliate/clown/insane, loc, 1, FALSE)
		trapped = 0
	else if(trapped == EVILL_HUNTER)
		visible_message("<span class='userdanger'>Комод с треском открывается!</span>")
		visible_message("<span class='userdanger'><font size='5'>ЭТО СУЩЕСТВО ВООРУЖЕНО КОПЬЁМ! БЕГИТЕ!!!</font></span>")
		playsound(loc, 'sound/hallucinations/wail.ogg', 50, 1)
		var/mob/living/simple_animal/hostile/slugcat_hunter/H = new(loc)
		trapped = 0
		QDEL_IN(H, 120)

//don't spawn in crates
/obj/structure/closet/crate/trigger_spooky_trap()
	return

/obj/structure/closet/crate/set_spooky_trap()
	return


////////////////////
//Spookoween Ghost//
////////////////////

/mob/living/simple_animal/hostile/construct/shade/howling_ghost
	name = "ghost"
	real_name = "ghost"
	icon = 'icons/mob/mob.dmi'
	maxHealth = 120
	health = 120
	speak_emote = list("howls")
	emote_hear = list("wails","screeches")
	density = FALSE
	move_resist = MOVE_FORCE_OVERPOWERING
	incorporeal_move = 1
	layer = 4
	var/timer = 0

/mob/living/simple_animal/hostile/construct/shade/howling_ghost/Initialize(mapload)
	. = ..()
	icon_state = pick("ghost","ghostian","ghostian2","ghostking","ghost1","ghost2")
	icon_living = icon_state
	timer = rand(1,15)

/mob/living/simple_animal/hostile/construct/shade/howling_ghost/Life()
	..()
	timer--
	if(prob(20))
		roam()
	if(timer == 0)
		spooky_ghosty()
		timer = rand(1,15)

/mob/living/simple_animal/hostile/construct/shade/howling_ghost/proc/EtherealMove(direction)
	forceMove(get_step(src, direction))
	setDir(direction)

/mob/living/simple_animal/hostile/construct/shade/howling_ghost/proc/roam()
	if(prob(80))
		var/direction = pick(NORTH,SOUTH,EAST,WEST,NORTHEAST,NORTHWEST,SOUTHEAST,SOUTHWEST)
		EtherealMove(direction)

/mob/living/simple_animal/hostile/construct/shade/howling_ghost/proc/spooky_ghosty()
	if(prob(20)) //haunt
		playsound(loc, pick('sound/spookoween/ghosty_wind.ogg','sound/spookoween/ghost_whisper.ogg','sound/spookoween/chain_rattling.ogg'), 500, 1)
	if(prob(10)) //flickers
		var/obj/machinery/light/L = locate(/obj/machinery/light) in view(5, src)
		if(L)
			L.flicker()
	if(prob(5)) //poltergeist
		var/obj/item/I = locate(/obj/item) in view(3, src)
		if(I)
			var/direction = pick(NORTH,SOUTH,EAST,WEST,NORTHEAST,NORTHWEST,SOUTHEAST,SOUTHWEST)
			step(I,direction)
		return

///////////////////////////
//Spookoween Insane Clown//
///////////////////////////

/mob/living/simple_animal/hostile/retaliate/clown/insane
	name = "insane clown"
	desc = "Некоторым клоунам не удается быть принятыми, и они сходят с ума. Это один из них."
	icon_state = "scary_clown"
	icon_living = "scary_clown"
	icon_dead = "scary_clown"
	icon_gib = "scary_clown"
	speak = list("...", ". . .")
	maxHealth = 120
	health = 120
	emote_see = list("silently stares")
	unsuitable_atmos_damage = 0
	var/timer

/mob/living/simple_animal/hostile/retaliate/clown/insane/Initialize(mapload)
	. = ..()
	timer = rand(5,15)

/mob/living/simple_animal/hostile/retaliate/clown/insane/Retaliate()
	return

/mob/living/simple_animal/hostile/retaliate/clown/insane/ex_act()
	return

/mob/living/simple_animal/hostile/retaliate/clown/insane/wave_ex_act(power, datum/wave_explosion/explosion, dir)
	return power

///Смех и растворение над трупом закреплённой жертвы. Отдельный прок, потому что
///к моменту отложенного вызова src.target мог быть сброшен LoseTarget() при
///очистке BB_AI_CURRENT_TARGET (труп не проходит retaliate CanAttack).
/mob/living/simple_animal/hostile/retaliate/clown/insane/proc/dissolve_over_dead_victim(mob/living/victim)
	if(QDELETED(victim) || victim.stat != DEAD)
		return
	target = victim
	playsound(victim.loc, 'sound/spookoween/insane_low_laugh.ogg', 500, 1)
	qdel(src)

/mob/living/simple_animal/hostile/retaliate/clown/insane/proc/stalk()
	var/mob/living/M = target
	if(!M)
		return
	if(M.stat == DEAD)
		dissolve_over_dead_victim(M)
		return
	if(timer == 0)
		timer = rand(5,15)
		playsound(M.loc, pick('sound/spookoween/scary_horn.ogg','sound/spookoween/scary_horn2.ogg', 'sound/spookoween/scary_horn3.ogg'), 500, 1)
		spawn(12)
			forceMove(M.loc)

///Клоун никогда не бьёт: его "атака" - телепорт-сталкинг сабтри insane_clown_stalk
/mob/living/simple_animal/hostile/retaliate/clown/insane/AttackingTarget()
	return

/mob/living/simple_animal/hostile/retaliate/clown/insane/adjustHealth()
	. = ..()
	if(prob(5))
		playsound(loc, 'sound/spookoween/insane_low_laugh.ogg', 500, 1)

/mob/living/simple_animal/hostile/retaliate/clown/insane/attackby(obj/item/O, mob/user)
	if(istype(O, /obj/item/nullrod))
		if(prob(5))
			visible_message("[src] finally found the peace it deserves. <i>You hear honks echoing off into the distance.</i>")
			playsound(loc, 'sound/spookoween/insane_low_laugh.ogg', 500, 1)
			qdel(src)
		else
			visible_message("<span class='danger'>[src] seems to be resisting the effect!</span>")
	else
		..()

/mob/living/simple_animal/hostile/retaliate/clown/insane/handle_temperature_damage()
	return

// ===== Адаптер-профиль =====
// Сценарный телепорт-сталкер (curseblob-паттерн): целей сам не ищет, пока не
// ударят (Retaliate() пуст, обиды копит только RetaliateAgainst - гейт закрывает
// базовая retaliate-стратегия), НИКОГДА не ходит и не бьёт - его "движение" =
// телепорт из легаси stalk(). Профиль закрепляет жертву в BB_AI_STALK_VICTIM
// (закрепление переживает потерю LOS и смерть жертвы: труп клоун обязан
// "оплакать" смехом и раствориться) и гоняет stalk() делегатом с легаси-каденсом
// NPC-пула; растворение над трупом уходит на таймер - qdel пауна из
// собственного perform рвёт цикл контроллера.

///Клоун не ходит: перемещение - только телепорт из легаси stalk()
/mob/living/simple_animal/hostile/retaliate/clown/insane/can_ai_controller_move()
	return FALSE

///Профиль безумного клоуна: retaliate-гейт целей + сабтри-делегат сталкинга
/datum/ai_controller/hostile_adapter/insane_clown
	can_idle = FALSE //жертва может уйти за окно интересности - сталкинг не спит
	planning_subtrees = list(
		/datum/ai_planning_subtree/find_hostile_targets,
		/datum/ai_planning_subtree/insane_clown_stalk,
	)
	idle_behavior = /datum/idle_behavior/idle_random_walk/hostile_ambience

///Закрепление жертвы + делегат легаси-цикла сталкинга
/datum/ai_planning_subtree/insane_clown_stalk

/datum/ai_planning_subtree/insane_clown_stalk/SelectBehaviors(datum/ai_controller/controller, delta_time)
	. = ..()
	var/mob/living/simple_animal/hostile/retaliate/clown/insane/stalker = controller.pawn
	if(!istype(stalker))
		return
	//свежий обидчик (машина обид retaliate) перебивает закрепление, как легаси
	//GiveTarget из RetaliateAgainst; смерть жертвы закрепление НЕ снимает
	var/atom/current_target = controller.blackboard[BB_AI_CURRENT_TARGET]
	if(isliving(current_target) && current_target != controller.blackboard[BB_AI_STALK_VICTIM])
		controller.set_blackboard_key(BB_AI_STALK_VICTIM, current_target)
	var/mob/living/victim = controller.blackboard[BB_AI_STALK_VICTIM]
	if(QDELETED(victim))
		return
	controller.queue_behavior(/datum/ai_behavior/insane_clown_stalk)
	return SUBTREE_RETURN_FINISH_PLANNING

///Шаг сталкинга: тикает легаси-таймер и гоняет легаси stalk() (хонк-телепорт,
///смех над трупом). Контроллерное движение не используется вовсе.
/datum/ai_behavior/insane_clown_stalk
	behavior_flags = AI_BEHAVIOR_CAN_PLAN_DURING_EXECUTION

///Каденс легаси-цикла: декремент таймера жил в FindTarget раз в тик NPC-пула
/datum/ai_behavior/insane_clown_stalk/get_cooldown(datum/ai_controller/cooldown_for)
	return SSnpcpool.wait

/datum/ai_behavior/insane_clown_stalk/perform(delta_time, datum/ai_controller/controller)
	var/mob/living/simple_animal/hostile/retaliate/clown/insane/stalker = controller.pawn
	if(!istype(stalker))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED
	var/mob/living/victim = controller.blackboard[BB_AI_STALK_VICTIM]
	if(QDELETED(victim))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED
	stalker.target = victim //легаси stalk() читает src.target
	stalker.timer-- //легаси-каденс: декремент жил в FindTarget
	if(victim.stat == DEAD)
		//смех и растворение легаси-проком, но отложенно: qdel пауна из
		//perform небезопасен (curseblob-паттерн). Жертву передаём явно: target
		//к этому моменту мог быть сброшен при очистке BB_AI_CURRENT_TARGET.
		addtimer(CALLBACK(stalker, TYPE_PROC_REF(/mob/living/simple_animal/hostile/retaliate/clown/insane, dissolve_over_dead_victim), victim), 0)
		return AI_BEHAVIOR_DELAY
	stalker.stalk()
	return AI_BEHAVIOR_DELAY

/////////////////////////
// Spooky Uplink Items //
/////////////////////////

/datum/uplink_item/stealthy_weapons/crossbow/candy
	name = "Candy Corn Crossbow"
	desc = "Стандартный миниатюрный энергетический арбалет, в котором проектор твёрдого света превращает арбалетные болты в конфеты в форме кукурузных зёрен. Счастливого Хэллоуина!"
	category = "Holiday"
	item = /obj/item/gun/energy/kinetic_accelerator/crossbow/halloween
	surplus = 0
	purchasable_from = ~UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/device_tools/emag/hack_o_lantern
	name = "Hack-o'-Lantern"
	desc = "Эмаг, созданный к Хэллоуину. Свеча в комплект не входит."
	category = "Holiday"
	item = /obj/item/card/emag/halloween
	surplus = 0
	purchasable_from = ~UPLINK_SYNDICATE_PACT_CREW

/////////////////////////
// Ball map Items      //
/////////////////////////


/obj/item/wisp_lantern/pumpkin
	name = "Pumpkin lantern"
	desc = "Этот фонарь не даёт света, но в нём живёт дружелюбный Жак-о'-Латерн."
	icon_state = "lantern-on"
	var/obj/effect/wisp/pumpkin/wisp2

//Hoooo boy that's some wild code there.
/obj/item/wisp_lantern/pumpkin/Initialize(mapload)
	. = ..()
	qdel(wisp)
	wisp2 = new(src)
	wisp = wisp2

/obj/effect/wisp/pumpkin
	name = "Friendly pumpkin"
	desc = "С удовольствием вас напугает."
	icon = 'icons/obj/clothing/hats.dmi'
	icon_state = "hardhat1_pumpkin_j"
	light_range = 5
	light_color = "#EE9933"
	layer = 0

//Damnit LazyBones
/mob/living/simple_animal/lazy_bones
	name = "Lazy Bones"
	desc = "Просто отказывается вставать с кровати!"
	icon = 'icons/mob/simple_human.dmi'
	icon_state = "skeleton"
	icon_living = "skeleton"
	icon_dead = "skeleton"
	gender = NEUTER
	mob_biotypes = MOB_UNDEAD
	turns_per_move = 5
	speak_emote = list("rattles")
	emote_see = list("rattles")
	maxHealth = 40
	health = 40
	speed = 0
	harm_intent_damage = 0
	melee_damage_lower = 0
	melee_damage_upper = 0
	minbodytemp = 0
	maxbodytemp = 1500
	faction = list("skeleton")
	see_in_dark = 8
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
	deathmessage = "collapses into a pile of bones!"
	del_on_death = 1
	loot = list(/obj/effect/decal/remains/human)

	stop_automated_movement = 1
