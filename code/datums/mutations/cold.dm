/datum/mutation/human/geladikinesis
	name = "Geladikinesis"
	desc = "Позволяет носителю превращать влагу и силы холода в снег."
	quality = POSITIVE
	text_gain_indication = "<span class='notice'>Your hand feels cold.</span>"
	instability = 10
	difficulty = 10
	synchronizer_coeff = 1
	power = /obj/effect/proc_holder/spell/targeted/conjure_item/snow

/obj/effect/proc_holder/spell/targeted/conjure_item/snow
	name = "Create Snow"
	desc = "Концентрирует криокинетические силы для создания снега, полезного для снежного строительства."
	item_type = /obj/item/stack/sheet/mineral/snow
	charge_max = 50
	action_icon_state = "snow"
	delete_old = FALSE


/datum/mutation/human/cryokinesis
	name = "Cryokinesis"
	desc = "Черпает отрицательную энергию из ледяной пустоты, чтобы по желанию носителя замораживать температуру вокруг."
	quality = POSITIVE //upsides and downsides
	mutator_security_level = CRYOKINESIS_PRINT_CODE
	text_gain_indication = "<span class='notice'>Your hand feels cold.</span>"
	instability = 20
	difficulty = 12
	synchronizer_coeff = 1
	power = /obj/effect/proc_holder/spell/aimed/cryo

/obj/effect/proc_holder/spell/aimed/cryo
	name = "Cryobeam"
	desc = "Эта способность стреляет по цели замороженной стрелой."
	charge_max = 150
	cooldown_min = 150
	clothes_req = FALSE
	range = 3
	projectile_type = /obj/item/projectile/temp/cryo
	base_icon_state = "icebeam"
	action_icon_state = "icebeam"
	active_msg = "You focus your cryokinesis!"
	deactive_msg = "You relax."
	active = FALSE

