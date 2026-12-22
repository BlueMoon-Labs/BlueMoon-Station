
////////// Phazon

// Savannah-Ivanov

/obj/item/mecha_parts/chassis/savannah_ivanov
	icon = 'modular_splurt/icons/mecha/mech_construct.dmi'
	name = "\improper Savannah-Ivanov chassis"
	construct_type = /datum/component/construction/unordered/mecha_chassis/savannah_ivanov

/obj/item/mecha_parts/part/savannah_ivanov_torso
	icon = 'modular_splurt/icons/mecha/mech_construct.dmi'
	name="\improper Savannah-Ivanov torso"
	desc="Часть туловища Саванны-Иванова. Не хватает огромного куска пространства..."
	icon_state = "savannah_ivanov_harness"

/obj/item/mecha_parts/part/savannah_ivanov_head
	icon = 'modular_splurt/icons/mecha/mech_construct.dmi'
	name="\improper Savannah-Ivanov head"
	desc="Голова Саванны-Иванова. Его датчики были настроены для обеспечения плавного приземления."
	icon_state = "savannah_ivanov_head"

/obj/item/mecha_parts/part/savannah_ivanov_left_arm
	icon = 'modular_splurt/icons/mecha/mech_construct.dmi'
	name="\improper Savannah-Ivanov left arm"
	desc="Левая рука Саванны-Иванова. Скрытая конструкция ракеты на запястьях."
	icon_state = "savannah_ivanov_l_arm"

/obj/item/mecha_parts/part/savannah_ivanov_right_arm
	icon = 'modular_splurt/icons/mecha/mech_construct.dmi'
	name="\improper Savannah-Ivanov right arm"
	desc="Левая рука Саванны-Иванова. Скрытая конструкция ракеты на запястьях."
	icon_state = "savannah_ivanov_r_arm"

/obj/item/mecha_parts/part/savannah_ivanov_left_leg
	icon = 'modular_splurt/icons/mecha/mech_construct.dmi'
	name="\improper Savannah-Ivanov left leg"
	desc="Левая нога Саванны-Иванова. При производстве они были рассчитаны на перевозку более двух пассажиров, поэтому была добавлена ​​функция прыжка, чтобы не тратить зря потенциал."
	icon_state = "savannah_ivanov_l_leg"

/obj/item/mecha_parts/part/savannah_ivanov_right_leg
	icon = 'modular_splurt/icons/mecha/mech_construct.dmi'
	name="\improper Savannah-Ivanov right leg"
	desc="Левая нога Саванны-Иванова. При производстве они были рассчитаны на перевозку более двух пассажиров, поэтому была добавлена ​​функция прыжка, чтобы не тратить зря потенциал."
	icon_state = "savannah_ivanov_r_leg"

/obj/item/mecha_parts/part/savannah_ivanov_armor
	icon = 'modular_splurt/icons/mecha/mech_construct.dmi'
	name="Savannah-Ivanov armor"
	desc="Бронеплиты Саванны-Иванова. Они имеют уникальную форму и усилены, чтобы выдерживать нагрузки двух пилотов, грандиозных прыжков и ракет."
	icon_state = "savannah_ivanov_armor"

///////// Circuitboards

/obj/item/circuitboard/mecha/savannah_ivanov/peripherals
	name = "Savannah Peripherals Control module (Exosuit Board)"
	icon_state = "mcontroller"

/obj/item/circuitboard/mecha/savannah_ivanov/targeting
	name = "Ivanov Weapon Control and Targeting module (Exosuit Board)"
	icon_state = "mcontroller"

/obj/item/circuitboard/mecha/savannah_ivanov/main
	name = "Savannah-Ivanov Combination Control Lock module (Exosuit Board)"
	icon_state = "mainboard"
