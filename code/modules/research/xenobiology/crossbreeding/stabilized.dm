/*
Stabilized extracts:
	Provides a passive buff to the holder.
*/

//To add: Create an effect in crossbreeding/_status_effects.dm with the name "/datum/status_effect/stabilized/[color]"
//Status effect will automatically be applied while held, and lost on drop.

/obj/item/slimecross/stabilized
	name = "stabilized extract"
	desc = "Он кажется инертным, но все, к чему он прикасается, мягко светится..."
	effect = "stabilized"
	icon_state = "stabilized"
	var/datum/status_effect/linked_effect
	/// Слабая ссылка на того, кому экстракт выдал эффект. Жёсткая держала тело до
	/// конца раунда: у поля нет ни Destroy, ни dropped, ни единого чтения.
	var/datum/weakref/owner_ref

/obj/item/slimecross/stabilized/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj,src)

/obj/item/slimecross/stabilized/Destroy()
	STOP_PROCESSING(SSobj,src)
	owner_ref = null
	//qdel без обнуления оставлял в поле удалённый эффект
	QDEL_NULL(linked_effect)
	return ..()

/// Контейнер, внутри которого стабилизированный экстракт считается носимым.
/// Работают только рюкзаки (включая сумки и вещмешки) и модсуит-хранилище:
/// коробки, био-мешки и прочая тара эффект не дают.
/obj/item/slimecross/stabilized/proc/is_valid_holder_container(atom/container)
	return istype(container, /obj/item/storage/backpack) || istype(container, /obj/item/mod/module/storage)

/obj/item/slimecross/stabilized/process()
	var/mob/living/carbon/human/H = astype(get_held_mob(), /mob/living/carbon/human)
	if(!H)
		return
	var/effectpath = /datum/status_effect/stabilized
	var/static/list/effects = subtypesof(/datum/status_effect/stabilized)
	for(var/X in effects)
		var/datum/status_effect/stabilized/S = X
		if(initial(S.colour) == colour)
			effectpath = S
			break
	if(!H.has_status_effect(effectpath))
		var/datum/status_effect/stabilized/S = H.apply_status_effect(effectpath)
		owner_ref = WEAKREF(H)
		S.linked_extract = src
		STOP_PROCESSING(SSobj,src)

/// Returns the mob that is currently holding us if we are in their inventory or inside an allowed container.
/// Returns null if it's in an invalid location, so that we can check explicitly for null later.
/obj/item/slimecross/stabilized/proc/get_held_mob()
	if(isnull(loc))
		return null
	if(isliving(loc))
		return loc
	// Snowflake check for modsuit backpacks, which should be valid but are 3 rather than 2 steps from the owner
	if(istype(loc, /obj/item/mod/module/storage))
		var/obj/item/mod/module/storage/mod_backpack = loc
		var/mob/living/modsuit_wearer = mod_backpack.mod?.wearer
		return modsuit_wearer ? modsuit_wearer : null
	if(!is_valid_holder_container(loc))
		return null
	var/atom/nested_loc = loc.loc
	if(isliving(nested_loc))
		return nested_loc
	return null

//Colors and subtypes:
/obj/item/slimecross/stabilized/grey
	colour = "grey"

/obj/item/slimecross/stabilized/orange
	colour = "orange"

/obj/item/slimecross/stabilized/purple
	colour = "purple"

/obj/item/slimecross/stabilized/blue
	colour = "blue"

/obj/item/slimecross/stabilized/metal
	colour = "metal"

/obj/item/slimecross/stabilized/yellow
	colour = "yellow"

/obj/item/slimecross/stabilized/darkpurple
	colour = "dark purple"

/obj/item/slimecross/stabilized/darkblue
	colour = "dark blue"

/obj/item/slimecross/stabilized/silver
	colour = "silver"

/obj/item/slimecross/stabilized/bluespace
	colour = "bluespace"

/obj/item/slimecross/stabilized/sepia
	colour = "sepia"

/obj/item/slimecross/stabilized/cerulean
	colour = "cerulean"

/obj/item/slimecross/stabilized/pyrite
	colour = "pyrite"

/obj/item/slimecross/stabilized/red
	colour = "red"

/obj/item/slimecross/stabilized/green
	colour = "green"

/obj/item/slimecross/stabilized/pink
	colour = "pink"

/obj/item/slimecross/stabilized/gold
	colour = "gold"
	var/mob_type
	var/datum/mind/saved_mind
	var/mob_name = "Familiar"

/obj/item/slimecross/stabilized/gold/proc/generate_mobtype()
	var/static/list/mob_spawn_pets = list()
	if(mob_spawn_pets.len <= 0)
		for(var/T in typesof(/mob/living/simple_animal))
			var/mob/living/simple_animal/SA = T
			switch(initial(SA.gold_core_spawnable))
				if(FRIENDLY_SPAWN)
					mob_spawn_pets += T
	mob_type = pick(mob_spawn_pets)

/obj/item/slimecross/stabilized/gold/Initialize(mapload)
	. = ..()
	generate_mobtype()

/obj/item/slimecross/stabilized/gold/attack_self(mob/user)
	var/choice = tgui_input_list(user, "Что вы хотите изменить?", "Настройка фамильяра", list("Familiar Location", "Familiar Species", "Familiar Sentience", "Familiar Name"), localize = TRUE)
	if(!user.canUseTopic(src, BE_CLOSE))
		return
	if(isliving(user))
		var/mob/living/L = user
		if(L.has_status_effect(/datum/status_effect/stabilized/gold))
			L.remove_status_effect(/datum/status_effect/stabilized/gold)
	if(choice == "Familiar Location")
		to_chat(user, "<span class='notice'>You prod [src], and it shudders slightly.</span>")
		START_PROCESSING(SSobj, src)
	if(choice == "Familiar Species")
		to_chat(user, "<span class='notice'>You squeeze [src], and a shape seems to shift around inside.</span>")
		generate_mobtype()
		START_PROCESSING(SSobj, src)
	if(choice == "Familiar Sentience")
		to_chat(user, "<span class='notice'>You poke [src], and it lets out a glowing pulse.</span>")
		saved_mind = null
		START_PROCESSING(SSobj, src)
	if(choice == "Familiar Name")
		var/newname = reject_bad_name(stripped_input(user, "Would you like to change the name of [mob_name]", "Name change", mob_name, MAX_NAME_LEN), TRUE)
		if(newname)
			mob_name = newname
		to_chat(user, "<span class='notice'>You speak softly into [src], and it shakes slightly in response.</span>")
		START_PROCESSING(SSobj, src)

/obj/item/slimecross/stabilized/oil
	colour = "oil"

/obj/item/slimecross/stabilized/black
	colour = "black"

/obj/item/slimecross/stabilized/lightpink
	colour = "light pink"

/obj/item/slimecross/stabilized/adamantine
	colour = "adamantine"

/obj/item/slimecross/stabilized/rainbow
	desc = "Автоматически применяет вставленный регенеративный экстракт, когда носитель впадает в критическое состояние. Мёртвого не оживит, но заряд сохранится до возвращения в крит. После срабатывания можно зарядить снова."
	colour = "rainbow"
	var/obj/item/slimecross/regenerative/regencore

/obj/item/slimecross/stabilized/rainbow/process()
	// Пустой экстракт не должен занимать единственный радужный эффект носителя.
	if(QDELETED(regencore))
		return PROCESS_KILL
	var/mob/living/carbon/human/holder = get_held_mob()
	if(!istype(holder) || holder.has_status_effect(/datum/status_effect/stabilized/rainbow))
		return
	linked_effect = holder.apply_status_effect(/datum/status_effect/stabilized/rainbow, src)
	if(linked_effect)
		return PROCESS_KILL

/obj/item/slimecross/stabilized/rainbow/examine(mob/user)
	. = ..()
	if(regencore)
		. += span_notice("Заряжен. Внутри [regencore].")
	else
		. += span_warning("Пуст. Вставьте регенеративный экстракт.")

/obj/item/slimecross/stabilized/rainbow/update_overlays()
	. = ..()
	if(regencore)
		. += mutable_appearance(icon, "regenerative", color = COLOR_VIBRANT_LIME)

/obj/item/slimecross/stabilized/rainbow/attackby(obj/item/O, mob/user)
	if(!istype(O, /obj/item/slimecross/regenerative))
		return ..()
	if(regencore)
		to_chat(user, span_warning("[src] уже заряжен."))
		return STOP_ATTACK_PROC_CHAIN
	if(user.transferItemToLoc(O, src) && O.loc == src)
		regencore = O
		START_PROCESSING(SSobj, src)
		update_appearance(UPDATE_OVERLAYS)
		to_chat(user, span_notice("Вы вставляете [O] в [src]. Экстракт готов к применению."))
	return STOP_ATTACK_PROC_CHAIN

/obj/item/slimecross/stabilized/rainbow/Exited(atom/movable/gone, atom/new_loc)
	. = ..()
	if(gone != regencore)
		return
	regencore = null
	QDEL_NULL(linked_effect)
	if(!QDELETED(src))
		update_appearance(UPDATE_OVERLAYS)
