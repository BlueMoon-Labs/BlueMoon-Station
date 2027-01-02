/**
 * A holder for simple behaviour that can be attached to many different types
 *
 * Only one element of each type is instanced during game init.
 * Otherwise acts basically like a lightweight component.
 */
/datum/element
	/// Option flags for element behaviour
	var/element_flags = NONE
	/**
	  * The index of the first attach argument to consider for duplicate elements
	  *
	  * Is only used when flags contains [ELEMENT_BESPOKE]
	  *
	  * This is infinity so you must explicitly set this
	  */
	var/id_arg_index = INFINITY

/// Подписки элемента лежат по ключу-цели, а целей у одного элемента бывают десятки тысяч: обычный список с атомами-ключами на таком размере тормозит каждую новую цель, alist - нет.
/datum/element/New()
	. = ..()
	signal_procs = alist()

/// Activates the functionality defined by the element on the given target datum
/datum/element/proc/Attach(datum/target)
	SHOULD_CALL_PARENT(TRUE)
	if(type == /datum/element)
		return ELEMENT_INCOMPATIBLE
	SEND_SIGNAL(target, COMSIG_ELEMENT_ATTACH, src)
	if(element_flags & ELEMENT_DETACH)
		RegisterSignal(target, COMSIG_PARENT_QDELETING, PROC_REF(OnTargetDelete), override = TRUE)

/datum/element/proc/OnTargetDelete(datum/source, force)
	SIGNAL_HANDLER
	Detach(source)

/// Deactivates the functionality defines by the element on the given datum
/datum/element/proc/Detach(datum/source, ...)
	SIGNAL_HANDLER
	SHOULD_CALL_PARENT(TRUE)
	SEND_SIGNAL(source, COMSIG_ELEMENT_DETACH, src)
	UnregisterSignal(source, COMSIG_PARENT_QDELETING)

/datum/element/Destroy(force)
	if(!force)
		return QDEL_HINT_LETMELIVE
	SSdcs.elements_by_type -= type
	return ..()

// Число одинаковых выдач хранится отдельно для каждой цели. Источник не входит в ключ SSdcs.
/datum/element/stackable
	element_flags = ELEMENT_DETACH
	var/list/attached_atoms

/datum/element/stackable/Attach(datum/target)
	. = ..()
	if(. == ELEMENT_INCOMPATIBLE || QDELETED(target))
		UnregisterSignal(target, COMSIG_PARENT_QDELETING)
		return
	LAZYINITLIST(attached_atoms)
	attached_atoms[target]++

/datum/element/stackable/Detach(datum/target)
	if(LAZYACCESS(attached_atoms, target))
		attached_atoms[target]--
		if(QDELETED(target) || !attached_atoms[target])
			LAZYREMOVE(attached_atoms, target)
	. = ..()
	// Родитель отписывает элемент целиком, оставшимся выдачам нужна очистка при удалении цели.
	if(!QDELETED(target) && LAZYACCESS(attached_atoms, target))
		RegisterSignal(target, COMSIG_PARENT_QDELETING, PROC_REF(OnTargetDelete), override = TRUE)

//DATUM PROCS

/// Finds the singleton for the element type given and attaches it to src
/datum/proc/_AddElement(list/arguments)
	var/datum/element/ele = SSdcs.GetElement(arguments)
	arguments[1] = src
	if(ele.Attach(arglist(arguments)) == ELEMENT_INCOMPATIBLE)
		CRASH("Incompatible [arguments[1]] assigned to a [type]! args: [json_encode(args)]")
	return ele

/**
 * Finds the singleton for the element type given and detaches it from src
 * You only need additional arguments beyond the type if you're using [ELEMENT_BESPOKE]
 */
/datum/proc/_RemoveElement(list/arguments)
	if(!islist(arguments))
		arguments = args.Copy()
	var/datum/element/ele = SSdcs.GetElement(arguments)
	ele.Detach(src)
