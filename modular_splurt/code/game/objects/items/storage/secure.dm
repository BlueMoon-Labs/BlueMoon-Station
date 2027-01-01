/obj/item/storage/secure/briefcase/hos/hos_e45_pack
	name = "\improper \'Enforcer\' gun kit"
	desc = "Кейс для хранения пистолета Enforcer. Пули для всех! !"


/obj/item/storage/secure/briefcase/hos/hos_e45_pack/PopulateContents()
	new /obj/item/gun/ballistic/automatic/pistol/enforcerred(src)
	new /obj/item/ammo_box/magazine/e45/e45_extended/lethal(src)
	new /obj/item/ammo_box/magazine/e45/e45_extended/lethal(src)
	new /obj/item/ammo_box/magazine/e45/e45_extended(src)
	new /obj/item/ammo_box/magazine/e45/e45_extended(src)
	new /obj/item/ammo_box/magazine/e45/e45_extended(src)
	new /obj/item/ammo_box/magazine/e45/e45_extended/taser(src)
	new /obj/item/ammo_box/magazine/e45/e45_extended/taser(src)
	new /obj/item/ammo_box/magazine/e45/e45_extended/taser(src)

// Sec Officer Boxes

/obj/item/storage/secure/briefcase/cop/advtaser_box
	name = "\improper Hybrid taser gun box"
	desc = "Кейс для хранения высокотехнологичного энергетического оружия."

/obj/item/storage/secure/briefcase/cop/advtaser_box/PopulateContents()
	new /obj/item/gun/energy/e_gun/advtaser(src)

/obj/item/storage/secure/briefcase/cop/e45_box
	name = "\improper Enforcer handgun box"
	desc = "Кейс для хранения Mk. 58 Инфорсер. Мир через силу!"

/obj/item/storage/secure/briefcase/cop/e45_box/PopulateContents()
	new /obj/item/gun/ballistic/automatic/pistol/enforcer/nomag(src)
	new /obj/item/ammo_box/magazine/e45/taser(src)
	new /obj/item/ammo_box/magazine/e45/taser(src)
	new /obj/item/ammo_box/magazine/e45/taser(src)

/obj/item/storage/secure/briefcase/cop/r41_box
	name = "\improper Revolver handgun box"
	desc = "Кейс для хранения револьвера .41. Миротворец!"

/obj/item/storage/secure/briefcase/cop/r41_box/PopulateContents()
	new /obj/item/gun/ballistic/revolver/Apostle(src)
	new /obj/item/ammo_box/cal41(src)
	new /obj/item/ammo_box/cal41(src)
	new /obj/item/ammo_box/cal41(src)
	new /obj/item/ammo_box/cal41(src)

//Blueshield melee options

/obj/item/storage/secure/briefcase/bsbaton/stunbaton
	name = "\improper Stun Baton box"
	desc = "Кейс для хранения высокотехнологичной электрошоковой дубинки. Возьмите эту банку."

/obj/item/storage/secure/briefcase/bsbaton/stunbaton/PopulateContents()
	new  /obj/item/melee/baton(src)
	new /obj/item/storage/belt/security/full(src)

/obj/item/storage/secure/briefcase/bsbaton/stunsword
	name = "\improper Stun Sword box"
	desc = "Кейс для хранения высокотехнологичного оглушающего меча. Ниндзя будут бояться вас."

/obj/item/storage/secure/briefcase/bsbaton/stunsword/PopulateContents()
	new /obj/item/storage/belt/sabre/secbelt(src)
	new /obj/item/stock_parts/cell/high/plus(src)

/obj/item/storage/secure/briefcase/bsbaton/tele
	name = "\improper APS Baton Box"
	desc = "Кейс для хранения телескопической дубинки. Ткни их палкой!"

/obj/item/storage/secure/briefcase/bsbaton/tele/PopulateContents()
	new /obj/item/melee/classic_baton/telescopic(src)
	new /obj/item/storage/belt/security(src)

/obj/item/storage/secure/briefcase/permits
	name = "\improper \'Weapon\' permits case"
	desc = "Чемодан для хранения разрешений на оружие. Держите это в безопасности!"


/obj/item/storage/secure/briefcase/permits/PopulateContents()
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)
	new /obj/item/clothing/accessory/permit(src)

/obj/item/storage/secure/briefcase/hop_permits
	name = "\improper \'Misc\' permits case"
	desc = "Чемодан для хранения некоторых разрешений."

/obj/item/storage/secure/briefcase/hop_permits/PopulateContents()
	new /obj/item/storage/box/service_permits(src)
	new /obj/item/storage/box/service_permits(src)
	new /obj/item/storage/box/deviants(src)
	new /obj/item/storage/box/deviants(src)
