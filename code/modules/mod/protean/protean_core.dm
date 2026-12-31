/obj/item/mod/core/protean
	name = "MOD protean core"
	icon_state = "mod-core-ethereal"
	desc = "If you see this, go scream at a coder and tell them how you managed to do this."

	var/mob/living/carbon/human/linked_protean

/obj/item/mod/core/protean/Destroy(force)
	set_linked_protean(null)
	return ..()

/obj/item/mod/core/protean/proc/set_linked_protean(mob/living/carbon/human/human)
	if(linked_protean == human)
		return
	if(linked_protean)
		UnregisterSignal(linked_protean, COMSIG_PARENT_QDELETING)
	linked_protean = human
	var/obj/item/mod/control/pre_equipped/protean/suit = astype(mod, /obj/item/mod/control/pre_equipped/protean)
	suit?.integrated_pda?.update_id_imprint(human?.real_name, human?.mind?.assigned_role)
	if(human)
		RegisterSignal(human, COMSIG_PARENT_QDELETING, PROC_REF(on_protean_deleted))

/obj/item/mod/core/protean/proc/on_protean_deleted()
	SIGNAL_HANDLER
	set_linked_protean(null)
	if(QDELETED(mod))
		return
	var/obj/item/mod/control/pre_equipped/protean/suit = mod
	if(istype(suit))
		suit.retract_parts()
		suit.set_distress_signal(FALSE)
		return
	mod.finish_activation(FALSE)

/obj/item/mod/core/protean/charge_source()
	if(QDELETED(linked_protean))
		return
	return linked_protean.getorganslot(ORGAN_SLOT_STOMACH)

/obj/item/mod/core/protean/charge_amount()
	var/obj/item/organ/stomach/protean/stomach = charge_source()
	if(QDELETED(linked_protean) || linked_protean.stat == DEAD)
		return null
	var/obj/item/organ/brain/protean/brain = linked_protean.getorganslot(ORGAN_SLOT_BRAIN)
	if(!istype(stomach))
		return null
	if(!istype(brain) || brain.dead)
		return null
	return stomach.metal / PROTEAN_CHARGE_METAL_PER_UNIT

/obj/item/mod/core/protean/max_charge_amount()
	var/obj/item/organ/stomach/protean/stomach = charge_source()
	// Индикатор делит на ёмкость даже при снятом рефактории.
	var/capacity = istype(stomach) && stomach.metal_max > 0 ? stomach.metal_max : PROTEAN_METAL_MAX
	return capacity / PROTEAN_CHARGE_METAL_PER_UNIT

/obj/item/mod/core/protean/add_charge(amount)
	var/obj/item/organ/stomach/protean/stomach = charge_source()
	if(!istype(stomach) || amount <= 0)
		return 0
	var/old_metal = stomach.metal
	stomach.metal = min(stomach.metal_max, stomach.metal + amount * PROTEAN_CHARGE_METAL_PER_UNIT)
	return (stomach.metal - old_metal) / PROTEAN_CHARGE_METAL_PER_UNIT

/obj/item/mod/core/protean/subtract_charge(amount)
	var/obj/item/organ/stomach/protean/stomach = charge_source()
	if(!istype(stomach) || amount <= 0)
		return FALSE
	stomach.metal = max(0, stomach.metal - amount * PROTEAN_CHARGE_METAL_PER_UNIT)
	return TRUE

/obj/item/mod/core/protean/check_charge(amount)
	var/obj/item/organ/stomach/protean/stomach = charge_source()
	if(QDELETED(linked_protean) || linked_protean.stat == DEAD)
		return FALSE
	var/obj/item/organ/brain/protean/brain = linked_protean.getorganslot(ORGAN_SLOT_BRAIN)
	if(!istype(stomach) || stomach.metal <= PROTEAN_STOMACH_FALTERING)
		return FALSE
	if(!istype(brain) || brain.dead)
		return FALSE
	return stomach.metal >= amount * PROTEAN_CHARGE_METAL_PER_UNIT

