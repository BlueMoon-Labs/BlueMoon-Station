//This item doesn't do much on its own, but is required by apps such as AtmoZphere.
/obj/item/computer_hardware/sensorpackage
	name = "sensor package"
	desc = "Интегрированный пакет датчиков, позволяющий компьютеру снимать показания из окружающей среды. Требуется для некоторых программ."
	icon_state = "servo"
	w_class = WEIGHT_CLASS_TINY
	device_type = MC_SENSORS
	expansion_hw = TRUE

/obj/item/computer_hardware/radio_card
	name = "integrated radio card"
	desc = "Интегрированный сигнальный узел для компьютеров для отправки исходящего частотного сигнала. Требуется для некоторых программ."
	icon_state = "cell_con_micro"
	w_class = WEIGHT_CLASS_TINY
	device_type = MC_SIGNALER
	expansion_hw = TRUE
	power_usage = 10
