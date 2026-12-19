
/obj/item/forge_component
	name = "rare component"
	desc = "Необычная заготовка, представляющая ценность для кузнеца."
	icon = 'icons/obj/stack_objects.dmi'
	icon_state = "sheet-plasteel"
	w_class = WEIGHT_CLASS_SMALL
	var/forge_lore = ""

/obj/item/forge_component/examine(mob/user)
	. = ..()
	. += span_notice("Специалист по производству найдёт этому применение.")

/obj/item/forge_component/colossus_crystal
	name = "dormant blue crystal"
	desc = "Кристалл, вырезанный из тела Колосса. Внутри всё ещё бьётся холодный свет."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "colossus_crystal"
	forge_lore = "Кристалл Колосса"

/obj/item/forge_component/blob_core
	name = "blob core fragment"
	desc = "Пульсирующий кусок ядра блоба. Если его правильно обработать, он может стать источником лечебных спор."
	icon = 'icons/mob/blob.dmi'
	icon_state = "blob_core"
	color = "#78d66b"
	forge_lore = "Ядро блоба"

/obj/item/forge_component/dragon_scale
	name = "space dragon scale"
	desc = "Тяжёлая чешуйка, которая всё ещё хранит тепло. Из неё можно сделать модуль для MOD-сьюта."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "dragon_scale"
	forge_lore = "Чешуя дракона"

/obj/item/forge_component/sm_shard
	name = "supermatter shard"
	desc = "Кусочек кристалла суперматерии. Опасно горячий даже через перчатки."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "sm_shard"
	forge_lore = "Осколок СМ"

/obj/item/forge_component/vine_spore
	name = "sentient spores"
	desc = "Споры, собранные из уничтоженного бутона разросшейся лозы. Слышно, как они шепчут."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "vine_spore"
	forge_lore = "Споры лозы"

/obj/item/forge_component/broken_knife
	name = "broken NKVD finka"
	desc = "Обломок клинка с ивента СБЭУ Комара. Металл помнит чужие руки."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "broken_knife"
	forge_lore = "Финка НКВД"

/obj/item/forge_component/anomaly_fragment
	name = "anomaly component"
	desc = "Кусок оболочки аномалии, изменяющей окружение. Пространство рядом с ним слегка плывёт."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "anomaly_fragment"
	forge_lore = "Компонент аномалии"

/mob/living/simple_animal/hostile/space_dragon
	var/forge_scales_dropped = FALSE

/mob/living/simple_animal/hostile/megafauna/colossus
	var/forge_crystal_dropped = FALSE

/mob/living/simple_animal/hostile/megafauna/colossus/death(gibbed, list/force_grant)
	if(!gibbed && !forge_crystal_dropped && !(flags_1 & ADMIN_SPAWNED_1))
		forge_crystal_dropped = TRUE
		var/turf/drop_turf = drop_location()
		if(drop_turf)
			new /obj/item/forge_component/colossus_crystal(drop_turf)
	return ..()

/mob/living/simple_animal/hostile/megafauna/dragon
	var/forge_dragon_scale_dropped = FALSE

/mob/living/simple_animal/hostile/megafauna/dragon/death(gibbed, list/force_grant)
	if(!gibbed && !forge_dragon_scale_dropped && !(flags_1 & ADMIN_SPAWNED_1))
		forge_dragon_scale_dropped = TRUE
		var/turf/drop_turf = drop_location()
		if(drop_turf)
			new /obj/item/forge_component/dragon_scale(drop_turf)
	return ..()

/obj/machinery/power/supermatter_crystal
	var/forge_shard_dropped = FALSE

/obj/structure/alien/resin/flower_bud/Destroy()
	var/turf/drop_turf = get_turf(src)
	if(drop_turf && prob(35))
		new /obj/item/forge_component/vine_spore(drop_turf)
	return ..()

/obj/effect/anomaly/dimensional/anomalyNeutralize(neutralized_via_signal = TRUE)
	var/turf/drop_turf = get_turf(src)
	. = ..()
	if(drop_turf)
		new /obj/item/forge_component/anomaly_fragment(drop_turf)

/obj/item/forge_component/broken_pickaxe_head
	name = "cracked pickaxe head"
	desc = "Обломок старой кирки, найденный в породе. Ещё может послужить материалом для реликтового инструмента."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "broken_pickaxe_head"
	forge_lore = "Расколотая головка кирки"

/obj/item/forge_component/broken_shovel_blade
	name = "cracked shovel blade"
	desc = "Погнутый и треснувший штык старой лопаты. Кузнец может восстановить из него рабочий инструмент."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "broken_shovel_blade"
	forge_lore = "Расколотое полотно лопаты"

/obj/item/forge_component/broken_harpoon_tip
	name = "broken harpoon tip"
	desc = "Зазубренный морской наконечник, выловленный вместе с рыбой. Пахнет солью и сталью."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "broken_harpoon_tip"
	forge_lore = "Обломанный наконечник гарпуна"

/obj/item/forge_component/lava_plate
	name = "melted lava demon plate"
	desc = "Кусок брони, переживший прямое попадание лавы. Внутри ещё гудит жар."
	icon = 'modular_bluemoon/icons/obj/smith/forge_trophies.dmi'
	icon_state = "lava_plate"
	forge_lore = "Оплавленная пластина"

/mob/living/simple_animal/hostile/megafauna/bubblegum
	var/forge_lava_plate_dropped = FALSE

/mob/living/simple_animal/hostile/megafauna/bubblegum/death(gibbed, list/force_grant)
	if(!gibbed && !forge_lava_plate_dropped && !(flags_1 & ADMIN_SPAWNED_1))
		forge_lava_plate_dropped = TRUE
		var/turf/drop_turf = drop_location()
		if(drop_turf)
			new /obj/item/forge_component/lava_plate(drop_turf)
	return ..()
