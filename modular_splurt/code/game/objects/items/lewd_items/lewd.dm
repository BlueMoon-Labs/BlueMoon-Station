/obj/item/key/latex
	name = "Latex Adjustment Override"
	desc = "Это странное устройство, которое гарантирует, что ваши «подарки» будут доставлены навсегда."
	icon = 'modular_splurt/icons/obj/lewd_items/lewd_items.dmi'
	icon_state = "lustwish_discount"

/obj/item/storage/box/shockcollar
	name = "Shock Collar & Signaler"
	icon = 'modular_sand/icons/obj/fleshlight.dmi'
	desc = "Компания Silver Love Co. не несет ответственности за то, что пользователи застряли на себе ошейником."
	illustration = null

// portal fleshlight box
/obj/item/storage/box/shockcollar/PopulateContents()
	new /obj/item/electropack/shockcollar(src)
	new /obj/item/assembly/signaler(src)
