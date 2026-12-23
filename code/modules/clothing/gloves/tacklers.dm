/obj/item/clothing/gloves/tackler
	name = "gripper gloves"
	desc = "Специальные перчатки, которые манипулируют кровеносными сосудами на руках владельца, давая ему возможность ударяться головой о стены."
	icon_state = "tackle"
	item_state = "tackle"
	transfer_prints = FALSE //боевые перчи не оставляют пальчиков
	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	heat_protection = HANDS
	max_heat_protection_temperature = COAT_MAX_TEMP_PROTECT
	resistance_flags = NONE
	//custom_premium_price = PRICE_EXPENSIVE
	/// For storing our tackler datum so we can remove it after
	var/datum/component/tackler
	/// See: [/datum/component/tackler/var/stamina_cost]
	var/tackle_stam_cost = 25
	/// See: [/datum/component/tackler/var/base_knockdown]
	var/base_knockdown = 1 SECONDS
	/// See: [/datum/component/tackler/var/range]
	var/tackle_range = 4
	/// See: [/datum/component/tackler/var/min_distance]
	var/min_distance = 0
	/// See: [/datum/component/tackler/var/speed]
	var/tackle_speed = 1
	/// See: [/datum/component/tackler/var/skill_mod]
	var/skill_mod = 1

/obj/item/clothing/gloves/tackler/Destroy()
	clear_tackler_component(TRUE)
	return ..()

/obj/item/clothing/gloves/tackler/proc/set_tackler_component(datum/component/new_tackler)
	if(tackler == new_tackler)
		return
	if(tackler)
		UnregisterSignal(tackler, COMSIG_PARENT_QDELETING)
	tackler = new_tackler
	if(tackler)
		RegisterSignal(tackler, COMSIG_PARENT_QDELETING, PROC_REF(on_tackler_qdeleting))

/obj/item/clothing/gloves/tackler/proc/clear_tackler_component(release_component = FALSE) // Bluemoon EDIT
	var/datum/component/tackler/old_tackler = tackler
	set_tackler_component(null)
	if(release_component && !QDELETED(old_tackler))
		old_tackler.release_tackle_equipment(src)

/obj/item/clothing/gloves/tackler/proc/on_tackler_qdeleting(datum/source)
	SIGNAL_HANDLER
	if(source == tackler)
		tackler = null

/// Use the existing component when the wearer can already tackle, without resetting its cooldown.
/obj/item/clothing/gloves/tackler/proc/grant_tackler_component(mob/living/carbon/human/wearer, obj/item/source) // Bluemoon ADD
	var/datum/component/tackler/granted = wearer.LoadComponent(/datum/component/tackler, tackle_stam_cost, base_knockdown, tackle_range, tackle_speed, skill_mod, min_distance)
	if(granted)
		granted.tackle_equipment = source
	return granted

/obj/item/clothing/gloves/tackler/equipped(mob/user, slot)
	. = ..()
	if(!ishuman(user))
		return
	switch(slot) // I didn't like how it looked
		if(ITEM_SLOT_GLOVES)
			var/mob/living/carbon/human/H = user
			set_tackler_component(grant_tackler_component(H, src)) // Bluemoon EDIT
		else
			clear_tackler_component(TRUE) // Only wearing it!

/obj/item/clothing/gloves/tackler/dropped(mob/user)
	. = ..()
	clear_tackler_component(TRUE)

/obj/item/clothing/gloves/tackler/dolphin
	name = "dolphin gloves"
	desc = "Гладкие аэродинамические перчатки с захватами, которые менее эффективны при выполнении тейкдаунов, но более эффективны, позволяя пользователю перемещаться по коридорам и вызывать несчастные случаи."
	icon_state = "tackledolphin"
	item_state = "tackledolphin"

	tackle_stam_cost = 15
	base_knockdown = 0.5 SECONDS
	tackle_range = 5
	tackle_speed = 2
	min_distance = 2
	skill_mod = -2

/obj/item/clothing/gloves/tackler/combat
	name = "Gorilla Gloves"
	desc = "Боевые перчатки высшего качества, сильно усиленные для преимущества при силовых захватах, хотя их использование требует больше сил, чем обычные перчатки-захваты. В придачу ещё и огнеупорные!"
	icon_state = "combat"
	item_state = "blackgloves"

	tackle_stam_cost = 35
	base_knockdown = 1.5 SECONDS
	tackle_range = 5
	skill_mod = 3

	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	heat_protection = HANDS
	max_heat_protection_temperature = GLOVES_MAX_TEMP_PROTECT
	resistance_flags = NONE
	strip_mod = 1.2 // because apparently black gloves had this

/obj/item/clothing/gloves/tackler/combat/goliath
	name = "goliath gloves"
	desc = "Простейшие перчатки для силовых захватов. Шкура голиафа помогает хватать противников и не боится огня."
	icon = 'icons/obj/mining.dmi'
	icon_state = "goligloves"
	item_state = "goligloves"

	tackle_stam_cost = 25
	base_knockdown = 1 SECONDS
	tackle_range = 5
	tackle_speed = 2
	min_distance = 2
	skill_mod = 1

/obj/item/clothing/gloves/tackler/combat/insulated
	name = "Guerrilla Gloves"
	desc = "Боевые перчатки превосходного качества, подходят для выполнения захватов, а также поглощают удары электрическим током."
	siemens_coefficient = 0
	permeability_coefficient = 0.05
	strip_mod = 1.5 // and combat gloves had this??

/obj/item/clothing/gloves/tackler/combat/insulated/infiltrator
	name = "Insidious Guerrilla Gloves"
	desc = "Специализированные боевые перчатки для переноски людей. С помощью наночипов передают владельцу знания о тактических похищениях и силовых захватах."
	icon_state = "infiltrator"
	item_state = "infiltrator"
	siemens_coefficient = 0
	permeability_coefficient = 0.05
	resistance_flags = FIRE_PROOF | ACID_PROOF
	var/carrytrait = TRAIT_QUICKER_CARRY

/obj/item/clothing/gloves/tackler/combat/insulated/infiltrator/equipped(mob/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_GLOVES)
		ADD_TRAIT(user, carrytrait, GLOVE_TRAIT)

/obj/item/clothing/gloves/tackler/combat/insulated/infiltrator/dropped(mob/user)
	. = ..()
	REMOVE_TRAIT(user, carrytrait, GLOVE_TRAIT)

/obj/item/clothing/gloves/tackler/rocket
	name = "rocket gloves"
	desc = "Максимум высокого риска и высокой награды, идеально подходящий для тех случаев, когда вам нужно остановить преступника на расстоянии пятидесяти футов или умереть, пытаясь это сделать. Запрещен в большинстве лиг по футболу и регби Spinward."
	icon_state = "tacklerocket"
	item_state = "tacklerocket"

	tackle_stam_cost = 50
	base_knockdown = 2 SECONDS
	tackle_range = 10
	min_distance = 7
	tackle_speed = 6
	skill_mod = 7

/obj/item/clothing/gloves/tackler/offbrand
	name = "improvised gripper gloves"
	desc = "Обтрёпанные перчатки без пальцев, обмотанные липкой лентой. Остерегайтесь их владельцев: у них явно нет ни стыда, ни того, что можно потерять."
	icon_state = "fingerless"
	item_state = "fingerless"

	tackle_stam_cost = 30
	base_knockdown = 1.75 SECONDS
	min_distance = 2
	skill_mod = -1

/obj/item/clothing/gloves/tackler/football
	name = "football gloves"
	desc = "Перчатки для игроков в американский футбол! Учат проводить силовые захваты как профессионалы."
	icon_state = "tackle_gloves"
	item_state = "tackle_gloves"
