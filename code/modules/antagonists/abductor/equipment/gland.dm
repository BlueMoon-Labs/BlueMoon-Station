/obj/item/organ/heart/gland
	name = "fleshy mass"
	desc = "Вызывающий тошноту комок перекрученной плоти и металла."
	icon = 'icons/obj/abductor.dmi'
	icon_state = "gland"
	status = ORGAN_ROBOTIC
	beating = TRUE
	organ_flags = ORGAN_NO_SPOIL
	no_pump = TRUE
	var/true_name = "baseline placebo referencer"
	var/cooldown_low = 300
	var/cooldown_high = 300
	var/next_activation = 0
	var/uses // -1 For infinite
	var/human_only = FALSE
	var/active = FALSE

	var/mind_control_uses = 1
	var/mind_control_duration = 1800
	var/active_mind_control = FALSE
	var/datum/organ_task/control_expiry

/obj/item/organ/heart/gland/Initialize(mapload)
	. = ..()
	icon_state = pick(list("health", "spider", "slime", "emp", "species", "egg", "vent", "mindshock", "viral"))

/obj/item/organ/heart/gland/examine(mob/user)
	. = ..()
	if((user.mind && HAS_TRAIT(user.mind, TRAIT_ABDUCTOR_SCIENTIST_TRAINING)) || isobserver(user))
		. += "<span class='notice'>It is \a [true_name].</span>"

/obj/item/organ/heart/gland/proc/ownerCheck()
	if(QDELETED(owner) || owner.getorganslot(slot) != src)
		return FALSE
	if(ishuman(owner))
		return TRUE
	if(!human_only && iscarbon(owner))
		return TRUE
	return FALSE

/obj/item/organ/heart/gland/proc/Start()
	active = 1
	next_activation = world.time + rand(cooldown_low,cooldown_high)

/obj/item/organ/heart/gland/proc/update_gland_hud()
	if(!owner)
		return
	var/image/holder = owner.hud_list[GLAND_HUD]
	var/icon/I = icon(owner.icon, owner.icon_state, owner.dir)
	holder.pixel_y = I.Height() - world.icon_size
	if(active_mind_control)
		holder.icon_state = "hudgland_active"
	else if(mind_control_uses)
		holder.icon_state = "hudgland_ready"
	else
		holder.icon_state = "hudgland_spent"

/obj/item/organ/heart/gland/proc/show_order(mob/living/recipient, command)
	to_chat(recipient, span_userdanger("Вы внезапно чувствуете непреодолимое желание выполнить приказ..."))
	to_chat(recipient, span_mind_control(command))
	var/atom/movable/screen/alert/mind_control/mind_alert = recipient.throw_alert("mind_control_[REF(src)]", /atom/movable/screen/alert/mind_control)
	if(mind_alert)
		mind_alert.command = command

/obj/item/organ/heart/gland/proc/forget_order(mob/living/recipient)
	if(QDELETED(recipient) || !recipient.alerts["mind_control_[REF(src)]"])
		return
	to_chat(recipient, span_userdanger("Вы больше не чувствуете принуждения и полностью забываете предыдущий приказ."))
	recipient.clear_alert("mind_control_[REF(src)]")

/obj/item/organ/heart/gland/proc/mind_control(command, mob/living/user)
	if(!ownerCheck() || !mind_control_uses || active_mind_control)
		return FALSE
	mind_control_uses--
	show_order(owner, command)
	active_mind_control = TRUE
	antag_training_admin_log(owner, "[key_name(user)] sent an abductor mind control message to [key_name(owner)]: [command]", "[key_name(user)] sent an abductor mind control message to [key_name(owner)]: [command]")
	update_gland_hud()
	control_expiry = while_installed(CALLBACK(src, PROC_REF(clear_mind_control)), mind_control_duration)
	return TRUE

/obj/item/organ/heart/gland/proc/clear_mind_control()
	QDEL_NULL(control_expiry)
	if(!active_mind_control)
		return FALSE
	forget_order(owner)
	active_mind_control = FALSE
	if(ownerCheck())
		update_gland_hud()
	return TRUE

/obj/item/organ/heart/gland/Remove(special = FALSE)
	active = 0
	if(initial(uses) == 1)
		uses = initial(uses)
	if(!QDELETED(owner))
		var/datum/atom_hud/abductor/hud = GLOB.huds[DATA_HUD_ABDUCTOR]
		hud.remove_from_hud(owner)
	clear_mind_control()
	return ..()

/obj/item/organ/heart/gland/Insert(mob/living/carbon/M, special = 0, drop_if_replaced = TRUE)
	. = ..()
	if(!. || QDELETED(src) || owner != M || QDELETED(M))
		return FALSE
	if(special != 2 && uses) // Special 2 means abductor surgery
		Start()
	var/datum/atom_hud/abductor/hud = GLOB.huds[DATA_HUD_ABDUCTOR]
	hud.add_to_hud(owner)
	update_gland_hud()

/obj/item/organ/heart/gland/on_life()
	. = ..()
	if(!beating)
		// alien glands are immune to stopping.
		beating = TRUE
	if(!active)
		return
	if(!ownerCheck())
		active = 0
		return
	if(next_activation <= world.time)
		var/mob/living/carbon/host = owner
		activate()
		if(QDELETED(src) || owner != host || !ownerCheck())
			return
		uses--
		next_activation  = world.time + rand(cooldown_low,cooldown_high)
	if(!uses)
		active = 0

/obj/item/organ/heart/gland/proc/activate()
	return
