/obj/item/integrated_circuit/time
	name = "time circuit"
	desc = "Теперь вы можете построить свои собственные часы!"
	complexity = 1
	inputs = list()
	outputs = list()
	category_text = "Time"

/obj/item/integrated_circuit/time/delay
	name = "two-sec delay circuit"
	desc = "При этом импульсный сигнал отправляется после задержки, что имеет решающее значение для обеспечения правильного потока управления в сложной машине.  \
	Эта схема настроена на отправку импульса с задержкой в ​​две секунды."
	icon_state = "delay-20"
	var/delay = 20
	activators = list("incoming"= IC_PINTYPE_PULSE_IN,"outgoing" = IC_PINTYPE_PULSE_OUT)
	spawn_flags = IC_SPAWN_DEFAULT|IC_SPAWN_RESEARCH
	power_draw_per_use = 2

/obj/item/integrated_circuit/time/delay/do_work()
	addtimer(CALLBACK(src, PROC_REF(activate_pin), 2), delay)

/obj/item/integrated_circuit/time/delay/five_sec
	name = "five-sec delay circuit"
	desc = "При этом импульсный сигнал отправляется после задержки, что имеет решающее значение для обеспечения правильного потока управления в сложной машине.  \
	Эта схема настроена на отправку импульса с задержкой в ​​пять секунд."
	icon_state = "delay-50"
	delay = 50
	spawn_flags = IC_SPAWN_DEFAULT|IC_SPAWN_RESEARCH

/obj/item/integrated_circuit/time/delay/one_sec
	name = "one-sec delay circuit"
	desc = "При этом импульсный сигнал отправляется после задержки, что имеет решающее значение для обеспечения правильного потока управления в сложной машине.  \
	Эта схема настроена на отправку импульса с задержкой в ​​одну секунду."
	icon_state = "delay-10"
	delay = 10
	spawn_flags = IC_SPAWN_DEFAULT|IC_SPAWN_RESEARCH

/obj/item/integrated_circuit/time/delay/half_sec
	name = "half-sec delay circuit"
	desc = "При этом импульсный сигнал отправляется после задержки, что имеет решающее значение для обеспечения правильного потока управления в сложной машине.  \
	Эта схема настроена на отправку импульса с задержкой в ​​полсекунды."
	icon_state = "delay-5"
	delay = 5
	spawn_flags = IC_SPAWN_DEFAULT|IC_SPAWN_RESEARCH

/obj/item/integrated_circuit/time/delay/tenth_sec
	name = "tenth-sec delay circuit"
	desc = "При этом импульсный сигнал отправляется после задержки, что имеет решающее значение для обеспечения правильного потока управления в сложной машине.  \
	Эта схема настроена на отправку импульса после задержки в 1/10 секунды."
	icon_state = "delay-1"
	delay = 1
	spawn_flags = IC_SPAWN_DEFAULT|IC_SPAWN_RESEARCH

/obj/item/integrated_circuit/time/delay/custom
	name = "custom delay circuit"
	desc = "При этом импульсный сигнал отправляется после задержки, определяемой десятыми долями секунды, что имеет решающее значение для обеспечения надлежащего управления потоком \
	в сложной машине. Задержку этой схемы можно настроить в пределах от 1/10 секунды до одного часа. \
	Задержка обновляется при получении импульса."
	extended_desc = "The delay is defined in tenths of a second. For instance, 4 will be a delay of 0.4 seconds, or 15 for 1.5 seconds."
	icon_state = "delay"
	inputs = list("delay time" = IC_PINTYPE_NUMBER)
	spawn_flags = IC_SPAWN_RESEARCH

/obj/item/integrated_circuit/time/delay/custom/do_work()
	var/delay_input = get_pin_data(IC_INPUT, 1)
	if(delay_input && isnum(delay_input) )
		var/new_delay = clamp(delay_input ,1 ,36000) //An hour.
		delay = new_delay

	..()

/obj/item/integrated_circuit/time/ticker
	name = "ticker circuit"
	desc = "Эта схема посылает автоматический импульс каждые четыре секунды."
	icon_state = "tick-m"
	complexity = 4
	var/delay = 4 SECONDS
	var/next_fire = 0
	var/is_running = FALSE
	inputs = list("enable ticking" = IC_PINTYPE_BOOLEAN)
	activators = list("outgoing pulse" = IC_PINTYPE_PULSE_OUT)
	spawn_flags = IC_SPAWN_RESEARCH
	power_draw_per_use = 4

/obj/item/integrated_circuit/time/ticker/Destroy()
	if(is_running)
		STOP_PROCESSING(SSfastprocess, src)
	return ..()

/obj/item/integrated_circuit/time/ticker/on_data_written()
	var/do_tick = get_pin_data(IC_INPUT, 1)
	if(do_tick && !is_running)
		is_running = TRUE
		tick()
	else if(!do_tick && is_running)
		is_running = FALSE


/obj/item/integrated_circuit/time/ticker/proc/tick()
	if(is_running)
		addtimer(CALLBACK(src, PROC_REF(tick)), delay)
		if(world.time > next_fire)
			next_fire = world.time + delay
			activate_pin(1)


/obj/item/integrated_circuit/time/ticker/custom
	name = "custom ticker"
	desc = "Эта усовершенствованная схема отправляет автоматический импульс через каждый заданный интервал, определенный в десятых долях секунды."
	extended_desc ="This advanced circuit sends an automatic pulse every given interval, defined in tenths of a second. \
	For example, setting the time pin to 4 will send a pulse every 0.4 seconds, or 15 for every 1.5 seconds."
	icon_state = "tick-f"
	complexity = 8
	delay = 2 SECONDS
	inputs = list("enable ticking" = IC_PINTYPE_BOOLEAN,"delay time" = IC_PINTYPE_NUMBER)
	spawn_flags = IC_SPAWN_RESEARCH
	power_draw_per_use = 8

/obj/item/integrated_circuit/time/ticker/custom/on_data_written()
	var/delay_input = get_pin_data(IC_INPUT, 2)
	if(delay_input && isnum(delay_input) )
		var/new_delay = clamp(delay_input ,1 ,1 HOURS)
		delay = new_delay
	..()

/obj/item/integrated_circuit/time/ticker/fast
	name = "fast ticker"
	desc = "Эта усовершенствованная схема автоматически посылает импульс каждые две секунды."
	icon_state = "tick-f"
	complexity = 6
	delay = 2 SECONDS
	spawn_flags = IC_SPAWN_RESEARCH
	power_draw_per_use = 8

/obj/item/integrated_circuit/time/ticker/slow
	name = "slow ticker"
	desc = "Эта простая схема отправляет автоматический импульс каждые шесть секунд."
	icon_state = "tick-s"
	complexity = 2
	delay = 6 SECONDS
	spawn_flags = IC_SPAWN_DEFAULT|IC_SPAWN_RESEARCH
	power_draw_per_use = 2

/obj/item/integrated_circuit/time/clock
	name = "integrated clock (NT Common Time)"
	desc = "Сообщает вам, сколько сейчас времени по общепринятому времени НаноТрейзен."				//round time
	icon_state = "clock"
	inputs = list()
	outputs = list(
		"time" = IC_PINTYPE_STRING,
		"hours" = IC_PINTYPE_NUMBER,
		"minutes" = IC_PINTYPE_NUMBER,
		"seconds" = IC_PINTYPE_NUMBER,
		"absolute decisecond elapsed time" = IC_PINTYPE_NUMBER
		)
	activators = list("get time" = IC_PINTYPE_PULSE_IN, "on time got" = IC_PINTYPE_PULSE_OUT)
	spawn_flags = IC_SPAWN_DEFAULT|IC_SPAWN_RESEARCH
	power_draw_per_use = 2

/obj/item/integrated_circuit/time/clock/proc/get_time()
	return world.time

/obj/item/integrated_circuit/time/clock/do_work()
	var/current_time = get_time()
	set_pin_data(IC_OUTPUT, 1, time2text(current_time, "hh:mm:ss") )
	set_pin_data(IC_OUTPUT, 2, text2num(time2text(current_time, "hh") ) )
	set_pin_data(IC_OUTPUT, 3, text2num(time2text(current_time, "mm") ) )
	set_pin_data(IC_OUTPUT, 4, text2num(time2text(current_time, "ss") ) )
	set_pin_data(IC_OUTPUT, 5, current_time)
	push_data()
	activate_pin(2)

/obj/item/integrated_circuit/time/clock/station
	name = "integrated clock (Station Time)"
	desc = "Сообщает вам время в терминах и с поправкой на вашу местную станцию или планету."

/obj/item/integrated_circuit/time/clock/station/get_time()
	return STATION_TIME(FALSE, world.time)

/obj/item/integrated_circuit/time/clock/bluespace
	name = "integrated clock (Bluespace Absolute Time)"
	desc = "Сообщает вам, какое время в блюспейсе «Абсолютное время», независимо от местного замедления времени или других явлений."

/obj/item/integrated_circuit/time/clock/bluespace/get_time()
	return REALTIMEOFDAY
