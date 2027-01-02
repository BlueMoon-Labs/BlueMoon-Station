// Привязка уникального компонента к одному трейту. Трейт учитывает все источники на конкретном теле.
/datum/element/trait_component
	element_flags = ELEMENT_BESPOKE | ELEMENT_DETACH
	id_arg_index = 2
	var/required_trait
	var/component_type

/datum/element/trait_component/Attach(datum/target, trait, component)
	. = ..()
	if(. == ELEMENT_INCOMPATIBLE || !istext(trait) || !ispath(component, /datum/component))
		return ELEMENT_INCOMPATIBLE
	required_trait = trait
	component_type = component
	RegisterSignal(target, SIGNAL_TRAIT(required_trait), PROC_REF(on_change), override = TRUE)
	if(HAS_TRAIT(target, required_trait))
		target.LoadComponent(component_type)

/datum/element/trait_component/Detach(datum/target)
	UnregisterSignal(target, SIGNAL_TRAIT(required_trait))
	if(!QDELETED(target))
		qdel(target.GetExactComponent(component_type))
	return ..()

/datum/element/trait_component/proc/on_change(datum/target)
	SIGNAL_HANDLER
	if(QDELETED(target) || !signal_procs?[target]?[SIGNAL_TRAIT(required_trait)])
		return
	if(HAS_TRAIT(target, required_trait))
		target.LoadComponent(component_type)
	else
		qdel(target.GetExactComponent(component_type))
