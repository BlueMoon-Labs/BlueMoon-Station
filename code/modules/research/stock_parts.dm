/*Power cells are in code\modules\power\cell.dm

If you create T5+ please take a pass at gene_modder.dm [L40]. Max_values MUST fit with the clamp to not confuse the user or cause possible exploits.*/
/obj/item/storage/part_replacer
	name = "rapid part exchange device"
	desc = "Механический инструмент для хранения, сортировки и применения стандартизированных деталей."
	icon_state = "RPED"
	item_state = "RPED"
	lefthand_file = 'icons/mob/inhands/misc/devices_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/devices_righthand.dmi'
	w_class = WEIGHT_CLASS_HUGE
	component_type = /datum/component/storage/concrete/rped
	var/works_from_distance = FALSE
	var/pshoom_or_beepboopblorpzingshadashwoosh = 'sound/items/rped.ogg'
	var/alt_sound = null
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE	//cutting down on exploits

/obj/item/storage/part_replacer/pre_attack(atom/target, mob/living/user, params)
	// Сборка должна обработать RPED до перехвата клика хранилищем для сбора предметов.
	if(user.Adjacent(target) && (istype(target, /obj/vehicle/sealed/mecha) || istype(target, /obj/item/bodypart/chest/robot) || istype(target, /obj/item/bodypart/head/robot) || (istype(target, /obj/item/mecha_parts/chassis) && target.GetComponent(/datum/component/construction/mecha))))
		target.attackby(src, user, params)
		return TRUE
	var/obj/machinery/T = target
	if(!istype(T) || !T.component_parts)
		return ..()
	if(user.Adjacent(T)) // no TK upgrading.
		if(works_from_distance)
			user.Beam(T, icon_state = "rped_upgrade", time = 5)
		T.exchange_parts(user, src)
		return TRUE
	return ..()

/obj/item/storage/part_replacer/afterattack(obj/machinery/T, mob/living/user, adjacent, params)
	if(adjacent || !istype(T) || !T.component_parts)
		return ..()
	if(works_from_distance)
		user.Beam(T, icon_state = "rped_upgrade", time = 5)
		T.exchange_parts(user, src)
		return
	return ..()

/obj/item/storage/part_replacer/proc/play_rped_sound()
	//Plays the sound for RPED exhanging or installing parts.
	if(alt_sound && prob(1))
		playsound(src, alt_sound, 40, 1)
	else
		playsound(src, pshoom_or_beepboopblorpzingshadashwoosh, 40, 1)

// Выбираем лучшие детали тем же способом, что и при улучшении машин.
/obj/item/storage/part_replacer/proc/get_sorted_parts()
	var/list/parts = contents.Copy()
	sortTim(parts, GLOBAL_PROC_REF(cmp_rped_sort))
	return parts

// Устанавливаем только недостающие детали через обычные проверки сборки цели.
/obj/item/storage/part_replacer/proc/install_parts(atom/target, mob/living/user, list/needed_parts)
	if(!user.Adjacent(target) || SEND_SIGNAL(src, COMSIG_IS_STORAGE_LOCKED, user, TRUE))
		return FALSE
	var/list/parts = get_sorted_parts()
	var/installed = FALSE
	for(var/part_type in needed_parts)
		var/remaining = needed_parts[part_type]
		for(var/obj/item/part as anything in parts)
			if(!remaining)
				break
			if(QDELETED(part) || part.loc != src || !istype(part, part_type))
				continue
			if(target.attackby(part, user))
				remaining--
				installed = TRUE
	if(installed)
		play_rped_sound()
	else
		to_chat(user, span_warning("В [src] нет подходящих деталей для установки в [target]."))
	return installed

/obj/item/storage/part_replacer/mini
	name = "mini rapid part exchange device"
	desc = "Гражданская версия механического инструмента для хранения, сортировки и применения стандартизированных деталей."
	icon_state = "mini_RPED"
	w_class = WEIGHT_CLASS_NORMAL
	component_type = /datum/component/storage/concrete/rped/mini

/obj/item/storage/part_replacer/bluespace
	name = "bluespace rapid part exchange device"
	desc = "Версия RPED, позволяющая улучшать и сканировать машинерию дистанционно, и с высокой ёмкостью хранилища деталей."
	icon_state = "BS_RPED"
	item_state = "BS_RPED"
	w_class = WEIGHT_CLASS_NORMAL
	works_from_distance = TRUE
	pshoom_or_beepboopblorpzingshadashwoosh = 'sound/items/pshoom.ogg'
	alt_sound = 'sound/items/pshoom_2.ogg'
	component_type = /datum/component/storage/concrete/bluespace/rped

/obj/item/storage/part_replacer/bluespace/tier1

/obj/item/storage/part_replacer/bluespace/tier1/PopulateContents()
	for(var/i in 1 to 25)
		new /obj/item/stock_parts/capacitor(src)
		new /obj/item/stock_parts/scanning_module(src)
		new /obj/item/stock_parts/manipulator(src)
		new /obj/item/stock_parts/micro_laser(src)
		new /obj/item/stock_parts/matter_bin(src)
		new /obj/item/stock_parts/cell/high(src)
		new /obj/item/reagent_containers/glass/beaker/large(src)

/obj/item/storage/part_replacer/bluespace/tier2

/obj/item/storage/part_replacer/bluespace/tier2/PopulateContents()
	for(var/i in 1 to 25)
		new /obj/item/stock_parts/capacitor/adv(src)
		new /obj/item/stock_parts/scanning_module/adv(src)
		new /obj/item/stock_parts/manipulator/nano(src)
		new /obj/item/stock_parts/micro_laser/high(src)
		new /obj/item/stock_parts/matter_bin/adv(src)
		new /obj/item/stock_parts/cell/super(src)
		new /obj/item/reagent_containers/glass/beaker/large(src)

/obj/item/storage/part_replacer/bluespace/tier3

/obj/item/storage/part_replacer/bluespace/tier3/PopulateContents()
	for(var/i in 1 to 25)
		new /obj/item/stock_parts/capacitor/super(src)
		new /obj/item/stock_parts/scanning_module/phasic(src)
		new /obj/item/stock_parts/manipulator/pico(src)
		new /obj/item/stock_parts/micro_laser/ultra(src)
		new /obj/item/stock_parts/matter_bin/super(src)
		new /obj/item/stock_parts/cell/hyper(src)
		new /obj/item/reagent_containers/glass/beaker/large(src)

/obj/item/storage/part_replacer/bluespace/tier4

/obj/item/storage/part_replacer/bluespace/tier4/PopulateContents()
	for(var/i in 1 to 25)
		new /obj/item/stock_parts/capacitor/quadratic(src)
		new /obj/item/stock_parts/scanning_module/triphasic(src)
		new /obj/item/stock_parts/manipulator/femto(src)
		new /obj/item/stock_parts/micro_laser/quadultra(src)
		new /obj/item/stock_parts/matter_bin/bluespace(src)
		new /obj/item/stock_parts/cell/bluespace(src)
		new /obj/item/reagent_containers/glass/beaker/bluespace(src)

/obj/item/storage/part_replacer/bluespace/tier5

/obj/item/storage/part_replacer/bluespace/tier5/PopulateContents()
	for(var/i in 1 to 25)
		new /obj/item/stock_parts/capacitor/giga(src)
		new /obj/item/stock_parts/scanning_module/unilatera_triphasic(src)
		new /obj/item/stock_parts/manipulator/atto(src)
		new /obj/item/stock_parts/micro_laser/super_quadultra(src)
		new /obj/item/stock_parts/matter_bin/darkmatter(src)
		new /obj/item/stock_parts/cell/vortex(src)
		new /obj/item/reagent_containers/glass/beaker/ultimate(src)

/obj/item/storage/part_replacer/bluespace/tier6

/obj/item/storage/part_replacer/bluespace/tier6/PopulateContents()
	for(var/i in 1 to 25)
		new /obj/item/stock_parts/capacitor/geis(src)
		new /obj/item/stock_parts/scanning_module/ocular(src)
		new /obj/item/stock_parts/manipulator/zepto(src)
		new /obj/item/stock_parts/micro_laser/ansible(src)
		new /obj/item/stock_parts/matter_bin/replicantmatter(src)
		new /obj/item/stock_parts/cell/vortex(src)
		new /obj/item/reagent_containers/glass/beaker/ultimate(src)

/obj/item/storage/part_replacer/cargo //used in a cargo crate

/obj/item/storage/part_replacer/cargo/PopulateContents()
	for(var/i in 1 to 25)
		new /obj/item/stock_parts/capacitor(src)
		new /obj/item/stock_parts/scanning_module(src)
		new /obj/item/stock_parts/manipulator(src)
		new /obj/item/stock_parts/micro_laser(src)
		new /obj/item/stock_parts/matter_bin(src)

/obj/item/storage/part_replacer/cyborg
	icon_state = "borgrped"

/obj/item/storage/part_replacer/bluespace/cyborg
	desc = "Версия RPED, которая позволяет заменять детали и сканировать на расстоянии, а также обеспечивает большую емкость деталей. Определенно не просто БСРПЕД, окрашенный в оранжевый цвет."
	icon_state = "borg_BS_RPED"

/proc/cmp_rped_sort(obj/item/A, obj/item/B)
	return B.get_part_rating() - A.get_part_rating()

/obj/item/stock_parts
	name = "stock part"
	desc = "Что?"
	icon = 'icons/obj/stock_parts.dmi'
	w_class = WEIGHT_CLASS_SMALL
	var/rating = 1
	rad_flags = RAD_NO_CONTAMINATE

/obj/item/stock_parts/Initialize(mapload)
	. = ..()
	pixel_x = rand(-5, 5)
	pixel_y = rand(-5, 5)

/obj/item/stock_parts/get_part_rating()
	return rating

//Rating 1

/obj/item/stock_parts/capacitor
	name = "capacitor"
	desc = "Основной конденсатор, используемый в конструкции различных устройств."
	icon_state = "capacitor"
	custom_materials = list(/datum/material/iron=50, /datum/material/glass=50)

/obj/item/stock_parts/scanning_module
	name = "scanning module"
	desc = "Компактный модуль сканирования с высоким разрешением, используемый в конструкции некоторых устройств."
	icon_state = "scan_module"
	custom_materials = list(/datum/material/iron=50, /datum/material/glass=20)

/obj/item/stock_parts/manipulator
	name = "micro-manipulator"
	desc = "Крошечный манипулятор, используемый при изготовлении некоторых устройств."
	icon_state = "micro_mani"
	custom_materials = list(/datum/material/iron=30)

/obj/item/stock_parts/micro_laser
	name = "micro-laser"
	desc = "Крошечный лазер, используемый в некоторых устройствах."
	icon_state = "micro_laser"
	custom_materials = list(/datum/material/iron=10, /datum/material/glass=20)

/obj/item/stock_parts/matter_bin
	name = "matter bin"
	desc = "Контейнер, предназначенный для хранения сжатого вещества, ожидающего восстановления."
	icon_state = "matter_bin"
	custom_materials = list(/datum/material/iron=80)

//Rating 2

/obj/item/stock_parts/capacitor/adv
	name = "advanced capacitor"
	desc = "Усовершенствованный конденсатор, используемый в конструкции различных устройств."
	icon_state = "adv_capacitor"
	rating = 2
	custom_materials = list(/datum/material/iron=50, /datum/material/glass=50)

/obj/item/stock_parts/scanning_module/adv
	name = "advanced scanning module"
	desc = "Компактный модуль сканирования с высоким разрешением, используемый в конструкции некоторых устройств."
	icon_state = "adv_scan_module"
	rating = 2
	custom_materials = list(/datum/material/iron=50, /datum/material/glass=20)

/obj/item/stock_parts/manipulator/nano
	name = "nano-manipulator"
	desc = "Крошечный манипулятор, используемый при изготовлении некоторых устройств."
	icon_state = "nano_mani"
	rating = 2
	custom_materials = list(/datum/material/iron=30)

/obj/item/stock_parts/micro_laser/high
	name = "high-power micro-laser"
	desc = "Крошечный лазер, используемый в некоторых устройствах."
	icon_state = "high_micro_laser"
	rating = 2
	custom_materials = list(/datum/material/iron=10, /datum/material/glass=20)

/obj/item/stock_parts/matter_bin/adv
	name = "advanced matter bin"
	desc = "Контейнер, предназначенный для хранения сжатого вещества, ожидающего восстановления."
	icon_state = "advanced_matter_bin"
	rating = 2
	custom_materials = list(/datum/material/iron=80)

//Rating 3

/obj/item/stock_parts/capacitor/super
	name = "super capacitor"
	desc = "Конденсатор сверхвысокой емкости, используемый в конструкции различных устройств."
	icon_state = "super_capacitor"
	rating = 3
	custom_materials = list(/datum/material/iron=50, /datum/material/glass=50)

/obj/item/stock_parts/scanning_module/phasic
	name = "phasic scanning module"
	desc = "Компактный модуль фазового сканирования высокого разрешения, используемый в конструкции некоторых устройств."
	icon_state = "super_scan_module"
	rating = 3
	custom_materials = list(/datum/material/iron=50, /datum/material/glass=20)

/obj/item/stock_parts/manipulator/pico
	name = "pico-manipulator"
	desc = "Крошечный манипулятор, используемый при изготовлении некоторых устройств."
	icon_state = "pico_mani"
	rating = 3
	custom_materials = list(/datum/material/iron=30)

/obj/item/stock_parts/micro_laser/ultra
	name = "ultra-high-power micro-laser"
	icon_state = "ultra_high_micro_laser"
	desc = "Крошечный лазер, используемый в некоторых устройствах."
	rating = 3
	custom_materials = list(/datum/material/iron=10, /datum/material/glass=20)

/obj/item/stock_parts/matter_bin/super
	name = "super matter bin"
	desc = "Контейнер, предназначенный для хранения сжатого вещества, ожидающего восстановления."
	icon_state = "super_matter_bin"
	rating = 3
	custom_materials = list(/datum/material/iron=80)

//Rating 4

/obj/item/stock_parts/capacitor/quadratic
	name = "quadratic capacitor"
	desc = "Емкостный конденсатор, используемый в конструкции различных устройств."
	icon_state = "quadratic_capacitor"
	rating = 4
	custom_materials = list(/datum/material/iron=50, /datum/material/glass=50)

/obj/item/stock_parts/scanning_module/triphasic
	name = "triphasic scanning module"
	desc = "Компактный модуль трехфазного сканирования сверхвысокого разрешения, используемый в конструкции некоторых устройств."
	icon_state = "triphasic_scan_module"
	rating = 4
	custom_materials = list(/datum/material/iron=50, /datum/material/glass=20)

/obj/item/stock_parts/manipulator/femto
	name = "femto-manipulator"
	desc = "Крошечный манипулятор, используемый при изготовлении некоторых устройств."
	icon_state = "femto_mani"
	rating = 4
	custom_materials = list(/datum/material/iron=30)

/obj/item/stock_parts/micro_laser/quadultra
	name = "quad-ultra micro-laser"
	icon_state = "quadultra_micro_laser"
	desc = "Крошечный лазер, используемый в некоторых устройствах."
	rating = 4
	custom_materials = list(/datum/material/iron=10, /datum/material/glass=20)

/obj/item/stock_parts/matter_bin/bluespace
	name = "bluespace matter bin"
	desc = "Контейнер, предназначенный для хранения сжатого вещества, ожидающего восстановления."
	icon_state = "bluespace_matter_bin"
	rating = 4
	custom_materials = list(/datum/material/iron=80)

// Subspace stock parts

/obj/item/stock_parts/subspace/ansible
	name = "subspace ansible"
	icon_state = "subspace_ansible"
	desc = "Компактный модуль, способный воспринимать внепространственную активность."
	custom_materials = list(/datum/material/iron=30, /datum/material/glass=10)

/obj/item/stock_parts/subspace/filter
	name = "hyperwave filter"
	icon_state = "hyperwave_filter"
	desc = "Крошечное устройство, способное фильтровать и преобразовывать сверхинтенсивные радиоволны."
	custom_materials = list(/datum/material/iron=30, /datum/material/glass=10)

/obj/item/stock_parts/subspace/amplifier
	name = "subspace amplifier"
	icon_state = "subspace_amplifier"
	desc = "Компактная микромашина, способная усиливать слабые подпространственные передачи."
	custom_materials = list(/datum/material/iron=30, /datum/material/glass=10)

/obj/item/stock_parts/subspace/treatment
	name = "subspace treatment disk"
	icon_state = "treatment_disk"
	desc = "Компактная микромашина, способная растягивать сверхсжатые радиоволны."
	custom_materials = list(/datum/material/iron=30, /datum/material/glass=10)

/obj/item/stock_parts/subspace/analyzer
	name = "subspace wavelength analyzer"
	icon_state = "wavelength_analyzer"
	desc = "Сложный анализатор, способный анализировать загадочные длины волн подпространства."
	custom_materials = list(/datum/material/iron=30, /datum/material/glass=10)

/obj/item/stock_parts/subspace/crystal
	name = "ansible crystal"
	icon_state = "ansible_crystal"
	desc = "Кристалл из чистого стекла, используемый для передачи лазерных пакетов данных в подпространство."
	custom_materials = list(/datum/material/glass=50)

/obj/item/stock_parts/subspace/transmitter
	name = "subspace transmitter"
	icon_state = "subspace_transmitter"
	desc = "Большой предмет оборудования, используемый для открытия окна в подпространственное измерение."
	custom_materials = list(/datum/material/iron=50)

/obj/item/research//Makes testing much less of a pain -Sieve
	name = "research"
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "capacitor"
	desc = "Отладочный предмет для исследования."
