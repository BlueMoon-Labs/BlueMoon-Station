/obj/item/integrated_electronics/analyzer
	name = "circuit analyzer"
	desc = "Этот инструмент может сканировать сборку и генерировать код, необходимый для ее воссоздания на печатном принтере."
	icon = 'icons/obj/assemblies/electronic_tools.dmi'
	icon_state = "analyzer"
	flags_1 = CONDUCT_1
	w_class = WEIGHT_CLASS_SMALL

/obj/item/integrated_electronics/analyzer/afterattack(var/atom/A, var/mob/living/user)
	. = ..()
	if(istype(A, /obj/item/mod/module/circuit))
		var/obj/item/mod/module/circuit/module = A
		A = module.assembly
	if(istype(A, /obj/item/electronic_assembly))
		// html_encode обязателен: JSON уезжает в браузерный попап как есть, и любой символ
		// < > & из подписи компонента или текстпада браузер съедал как разметку - скопированная
		// схема была уже битой, а принтер отвечал "Invalid program format". Так же сделано в
		// assembly_tgui.dm, где этот же JSON отдают на копирование.
		var/saved = "[A.name] analyzed! On circuit printers with cloning enabled, you may use the code below to clone the circuit:<br><br><code style='word-break:break-all;white-space:pre-wrap'>[html_encode(SScircuit.save_electronic_assembly(A))]</code>"
		if(saved)
			to_chat(user, "<span class='notice'>You scan [A].</span>")
			var/datum/browser/popup = new(user, "circuit_scan", "Circuit Scan", 500, 600)
			popup.set_content(saved)
			popup.open()
		else
			to_chat(user, "<span class='warning'>[A] is not complete enough to be encoded!</span>")
