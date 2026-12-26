/**
 * # Self Component
 *
 * Return the current shell.
 */
/obj/item/circuit_component/self
	display_name = "Self"
	desc = "Компонент, возвращающий текущую оболочку."

	/// The shell this component is attached to.
	var/datum/port/output/output

/obj/item/circuit_component/self/Initialize(mapload)
	. = ..()
	output = add_output_port("Self", PORT_TYPE_ATOM)

/obj/item/circuit_component/self/register_shell(atom/movable/shell)
	output.set_output(shell)

/obj/item/circuit_component/self/unregister_shell(atom/movable/shell)
	output.set_output(null)
