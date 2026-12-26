/obj/item/microfusion_phase_emitter
	name = "basic microfusion phase emitter"
	desc = "Фазовый излучатель первого поколения, ядро микрофузионной винтовки и источник её лазерного луча."
	icon = 'modular_bluemoon/code/modules/microfusion/icons/microfusion_gun_attachments.dmi'
	icon_state = "phase_emitter"
	base_icon_state = "phase_emitter"
	w_class = WEIGHT_CLASS_NORMAL
	var/max_heat = 2000
	var/current_heat = 0
	var/throttle_percentage = 80
	var/heat_dissipation = 30
	var/cooling_system = FALSE
	var/cooling_system_rate = 30
	var/integrity = 100
	var/damaged = FALSE
	var/hacked = FALSE
	var/fire_delay = 0
	var/obj/item/gun/microfusion/parent_gun

/obj/item/microfusion_phase_emitter/Destroy()
	parent_gun = null
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/microfusion_phase_emitter/process(seconds_per_tick)
	var/dissipation = heat_dissipation
	if(isspaceturf(get_turf(src)))
		dissipation += 30
	if(parent_gun)
		dissipation += parent_gun.heat_dissipation_bonus
		if(cooling_system && parent_gun.cell?.use(cooling_system_rate))
			dissipation += cooling_system_rate
	else
		dissipation += 10

	current_heat = max(0, current_heat - dissipation * seconds_per_tick * 0.5)
	if(current_heat > max_heat)
		integrity = max(0, integrity - current_heat / 2000 * seconds_per_tick)
		if(!integrity)
			damaged = TRUE
			name = "damaged [name]"
			playsound(src, 'modular_bluemoon/code/modules/microfusion/sound/overheat.ogg', 70, FALSE)
			say("ERROR: Integrity failure!")
			if(parent_gun)
				parent_gun.chambered = null
	update_heat_display()
	if(damaged || current_heat <= 0)
		return PROCESS_KILL

/obj/item/microfusion_phase_emitter/proc/add_heat(heat)
	current_heat += heat
	START_PROCESSING(SSobj, src)
	update_heat_display()

/obj/item/microfusion_phase_emitter/proc/update_heat_display()
	fire_delay = round(max(0, (100 - integrity) / 10) + max(0, (current_heat - max_heat) / 100), 1)
	update_appearance()
	parent_gun?.update_appearance()

/obj/item/microfusion_phase_emitter/proc/firing_error()
	if(damaged)
		return "phase emitter damaged!"
	if(get_heat_percent() >= throttle_percentage)
		return "thermal throttle active!"

/obj/item/microfusion_phase_emitter/proc/get_heat_percent()
	return round(current_heat / max_heat * 100)

/obj/item/microfusion_phase_emitter/proc/get_heat_icon_state()
	if(damaged)
		return "damaged"
	var/heat_percent = get_heat_percent()
	if(heat_percent >= 70)
		return "critical"
	if(heat_percent >= 40)
		return "hot"
	return "normal"

/obj/item/microfusion_phase_emitter/update_icon_state()
	. = ..()
	var/heat_state = get_heat_icon_state()
	icon_state = heat_state == "normal" ? base_icon_state : "[base_icon_state]_[heat_state]"

/obj/item/microfusion_phase_emitter/examine(mob/user)
	. = ..()
	if(damaged)
		. += span_warning("It is damaged beyond repair.")
		return
	. += span_notice("Heat: [get_heat_percent()]% (rated for [max_heat] C). Integrity: [round(integrity, 0.1)]%.")
	. += span_notice("Thermal throttle: [throttle_percentage]%. Passive cooling: [heat_dissipation] C/s.")
	if(!hacked)
		. += span_notice("A multitool can unlock the thermal throttle control.")

/obj/item/microfusion_phase_emitter/multitool_act(mob/living/user, obj/item/tool)
	if(hacked)
		balloon_alert(user, "already unlocked!")
		return TOOL_ACT_TOOLTYPE_SUCCESS
	if(tool.use_tool(src, user, 5 SECONDS))
		hacked = TRUE
		balloon_alert(user, "thermal throttle unlocked")
	return TOOL_ACT_TOOLTYPE_SUCCESS

/obj/item/microfusion_phase_emitter/enhanced
	name = "enhanced microfusion phase emitter"
	desc = "Фазовый излучатель второго поколения с лучшей теплоемкостью и охлаждением."
	max_heat = 2500
	throttle_percentage = 85
	heat_dissipation = 40
	cooling_system_rate = 40
	integrity = 120
	color = "#ffffcc"

/obj/item/microfusion_phase_emitter/advanced
	name = "advanced microfusion phase emitter"
	desc = "Фазовый излучатель третьего поколения, изготовленный из прочных материалов для повышения теплоёмкости и улучшения охлаждения."
	max_heat = 3000
	throttle_percentage = 90
	heat_dissipation = 50
	cooling_system_rate = 50
	integrity = 150
	color = "#99ffcc"

/obj/item/microfusion_phase_emitter/bluespace
	name = "bluespace microfusion phase emitter"
	desc = "Фазовый излучатель четвертого поколения, использующий блюспейс-среду для хранения и рассеивания тепла."
	max_heat = 3500
	throttle_percentage = 95
	heat_dissipation = 60
	cooling_system_rate = 60
	integrity = 200
	color = "#66ccff"

/obj/item/microfusion_phase_emitter/nanocarbon
	name = "nanocarbon microfusion phase emitter"
	desc = "Экспериментальный фазовый излучатель с наноуглеродной системой аккумулирования тепла."
	max_heat = 15000
	throttle_percentage = 95
	heat_dissipation = 130
	cooling_system_rate = 60
	integrity = 500
	color = "#6966ff"
