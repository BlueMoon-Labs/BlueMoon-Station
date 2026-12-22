/obj/item/clothing/head/soft
	name = "cargo cap"
	desc = "Это бейсболка безвкусного желтого цвета."
	icon_state = "cargosoft"
	item_state = "helmet"
	var/soft_type = "cargo"

	dog_fashion = /datum/dog_fashion/head/cargo_tech

	var/flipped = 0

/obj/item/clothing/head/soft/dropped(mob/user)
	icon_state = "[soft_type]soft"
	flipped = FALSE
	return ..()

/obj/item/clothing/head/soft/verb/flipcap()
	set category = "Object"
	set name = "Flip cap"

	flip(usr)


/obj/item/clothing/head/soft/AltClick(mob/user)
	. = ..()
	if(!user.canUseTopic(src, BE_CLOSE, ismonkey(user)))
		return
	flip(user)
	return TRUE


/obj/item/clothing/head/soft/proc/flip(mob/user)
	if(!user.incapacitated())
		src.flipped = !src.flipped
		if(src.flipped)
			icon_state = "[soft_type]soft_flipped"
			to_chat(user, "<span class='notice'>You flip the hat backwards.</span>")
		else
			icon_state = "[soft_type]soft"
			to_chat(user, "<span class='notice'>You flip the hat back in normal position.</span>")
		usr.update_inv_head()	//so our mob-overlays update

/obj/item/clothing/head/soft/examine(mob/user)
	. = ..()
	. += "<span class='notice'>Alt-click the cap to flip it [flipped ? "forwards" : "backwards"].</span>"

/obj/item/clothing/head/soft/red
	name = "red cap"
	desc = "Это бейсболка безвкусного красного цвета."
	icon_state = "redsoft"
	soft_type = "red"
	dog_fashion = null

/obj/item/clothing/head/soft/blue
	name = "blue cap"
	desc = "Это бейсболка безвкусного синего цвета."
	icon_state = "bluesoft"
	soft_type = "blue"
	dog_fashion = null

/obj/item/clothing/head/soft/green
	name = "green cap"
	desc = "Это бейсболка безвкусного зеленого цвета."
	icon_state = "greensoft"
	soft_type = "green"
	dog_fashion = null

/obj/item/clothing/head/soft/yellow
	name = "yellow cap"
	desc = "Это бейсболка безвкусного желтого цвета."
	icon_state = "yellowsoft"
	soft_type = "yellow"
	dog_fashion = null

/obj/item/clothing/head/soft/grey
	name = "grey cap"
	desc = "Это бейсболка стильного серого цвета."
	icon_state = "greysoft"
	soft_type = "grey"
	dog_fashion = null

/obj/item/clothing/head/soft/orange
	name = "orange cap"
	desc = "Это бейсболка безвкусного оранжевого цвета."
	icon_state = "orangesoft"
	soft_type = "orange"
	dog_fashion = null

/obj/item/clothing/head/soft/mime
	name = "white cap"
	desc = "Это бейсболка безвкусного белого цвета."
	icon_state = "mimesoft"
	soft_type = "mime"
	dog_fashion = null

/obj/item/clothing/head/soft/purple
	name = "purple cap"
	desc = "Это бейсболка безвкусного фиолетового цвета."
	icon_state = "purplesoft"
	soft_type = "purple"
	dog_fashion = null

/obj/item/clothing/head/soft/black
	name = "black cap"
	desc = "Это бейсболка безвкусного черного цвета."
	icon_state = "blacksoft"
	soft_type = "black"
	dog_fashion = null

/obj/item/clothing/head/soft/rainbow
	name = "rainbow cap"
	desc = "Это бейсболка ярких цветов радуги."
	icon_state = "rainbowsoft"
	soft_type = "rainbow"
	dog_fashion = null

/obj/item/clothing/head/soft/sec
	name = "Security Cap"
	desc = "Это прочная бейсболка стильного красного цвета."
	icon_state = "secsoft"
	soft_type = "sec"
	armor_type = /datum/armor/soft_head_sec
	strip_delay = 60
	dog_fashion = null

/obj/item/clothing/head/soft/emt
	name = "EMT cap"
	desc = "Это бейсболка темно-бирюзового цвета со светоотражающим крестом сверху."
	icon_state = "emtsoft"
	soft_type = "emt"
	dog_fashion = null

/obj/item/clothing/head/soft/baseball
	name = "baseball cap"
	desc = "Это прочная бейсболка, она принадлежит команде синдиката высшей лиги."
	icon_state = "baseballsoft"
	soft_type = "baseball"
	item_state = "baseballsoft"
	flags_inv = HIDEEYES|HIDEFACE
	armor_type = /datum/armor/baseball_and_inteq_baseball
	strip_delay = 90 //You dont take a Major Leage cap
	dog_fashion = null
