/obj/item/implant/krav_maga
	name = "krav maga implant"
	desc = "Научит вас искусству крав-мага в 5 коротких обучающих видеороликах, которые транслируются прямо вам в глаза."
	icon = 'icons/obj/wizard.dmi'
	icon_state ="scroll2"
	activated = 1
	var/datum/martial_art/krav_maga/style = new

/obj/item/implant/krav_maga/get_data()
	var/dat = {"<b>Implant Specifications:</b><BR>
				<b>Name:</b> Krav Maga Implant<BR>
				<b>Life:</b> 4 hours after death of host<BR>
				<b>Implant Details:</b> <BR>
				<b>Function:</b> Teaches even the clumsiest host the arts of Krav Maga."}
	return dat

/obj/item/implant/krav_maga/activate()
	. = ..()
	var/mob/living/carbon/human/H = imp_in
	if(!ishuman(H))
		return
	if(!H.mind)
		return
	if(H.mind.has_martialart(MARTIALART_KRAVMAGA))
		style.remove(H)
	else
		style.teach(H,1)

/obj/item/implanter/krav_maga
	name = "Implanter (krav maga)"
	imp_type = /obj/item/implant/krav_maga

/obj/item/implantcase/krav_maga
	name = "implant case - 'Krav Maga'"
	desc = "Стеклянный ящик с имплантатом, который может научить пользователя искусству крав-мага."
	imp_type = /obj/item/implant/krav_maga

