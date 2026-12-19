/mob/living/carbon/human/proc/vv_edit_hair_paint()
	if(!check_rights(R_VAREDIT))
		return
	var/mob/user = usr
	var/choice = tgui_alert(user, "Что раскрасить?", "Редактор внешности", list("Волосы", "Бороду"))
	if(choice && check_rights_for(user?.client, R_VAREDIT))
		open_hair_paint_editor(user, facial = choice == "Бороду")

/mob/living/carbon/human/proc/open_hair_paint_editor(mob/user, facial = FALSE, obj/item/dyespray/spray)
	if(QDELETED(src) || !user?.client || !dna?.species)
		return
	var/datum/hair_paint_editor/in_round/editor = new(src, user, facial, spray)
	if(editor.prepare(user))
		editor.ui_interact(user)
	else
		qdel(editor)
		to_chat(user, span_warning("Редактор недоступен. Проверьте, что причёска видна и персонаж доступен."))

/datum/hair_paint_editor/in_round
	var/datum/weakref/target_ref
	var/datum/weakref/actor_ref
	var/datum/weakref/client_ref
	var/datum/weakref/spray_ref

/datum/hair_paint_editor/in_round/New(mob/living/carbon/human/target, mob/user, facial, obj/item/dyespray/spray)
	..(facial)
	target_ref = WEAKREF(target)
	actor_ref = WEAKREF(user)
	client_ref = WEAKREF(user.client)
	spray_ref = WEAKREF(spray)
	character_state = current_character_state()

/datum/hair_paint_editor/in_round/ui_status(mob/user, datum/ui_state/state)
	var/mob/living/carbon/human/target = target_ref.resolve()
	if(..() == UI_CLOSE || !target || user != actor_ref.resolve() || !user?.client || user.client != client_ref.resolve())
		return UI_CLOSE
	if(!spray_ref)
		return check_rights_for(user.client, R_VAREDIT) ? UI_INTERACTIVE : UI_CLOSE
	var/obj/item/dyespray/spray = spray_ref.resolve()
	if(!spray?.can_change_color || !hair_paint_allowed(user.client) || appearance_paint_banned(resolve_mob_ban_ckey(target)))
		return UI_CLOSE
	return user.IsAdvancedToolUser() && spray.can_dye_target(user, target) ? UI_INTERACTIVE : UI_CLOSE

/datum/hair_paint_editor/in_round/current_character_state()
	var/mob/living/carbon/human/target = target_ref.resolve()
	var/obj/item/bodypart/head/head = target?.get_bodypart(BODY_ZONE_HEAD)
	if(!head || !target.dna?.species || head.is_robotic_limb(FALSE) || HAS_TRAIT(target, TRAIT_HUSK) || HAS_TRAIT(target, TRAIT_HUMAN_NO_RENDER))
		return null
	if(!facial && HAS_TRAIT(target, TRAIT_BALD))
		return null
	var/obj/item/clothing/hat = target.head
	var/obj/item/clothing/mask/mask = target.wear_mask
	return json_encode(list(
		"dna" = REF(target.dna),
		"species" = REF(target.dna.species),
		"head" = REF(head),
		"brain" = facial ? null : REF(target.getorganslot(ORGAN_SLOT_BRAIN)),
		"style" = facial ? target.facial_hair_style : target.hair_style,
		"color" = facial ? target.facial_hair_color : target.hair_color,
		"gradient" = facial ? null : target.grad_style,
		"gradient_color" = facial ? null : target.grad_color,
		"species_color" = target.dna.species.hair_color,
		"mutant_color" = target.dna.features["mcolor"],
		"hat_flags" = target.head?.flags_inv,
		"hat_suffix" = istype(hat) ? (facial ? hat.dynamic_fhair_suffix : hat.dynamic_hair_suffix) : null,
		"mask_flags" = mask?.flags_inv,
		"mask_suffix" = facial ? mask?.dynamic_fhair_suffix : mask?.dynamic_hair_suffix,
		"paint" = REF(target.dna.features[facial ? "facial_hair_paint" : "hair_paint"]),
	))

/datum/hair_paint_editor/in_round/proc/prepare(mob/user)
	if(ui_status(user) != UI_INTERACTIVE || !character_unchanged())
		return FALSE
	try
		return prepare_preview(target_ref.resolve()) && ui_status(user) == UI_INTERACTIVE && character_unchanged()
	catch(var/exception/error)
		if(is_icon_alloc_failure(error))
			note_icon_alloc_failure("предпросмотр раскраски волос", error)
		else
			stack_trace("Ошибка предпросмотра раскраски волос: [error]")
		return FALSE

/datum/hair_paint_editor/in_round/save_paint(list/paint, mob/user)
	if(ui_status(user) != UI_INTERACTIVE || !character_unchanged())
		return FALSE
	var/mob/living/carbon/human/target = target_ref.resolve()
	var/obj/item/dyespray/spray = spray_ref?.resolve()
	if(spray)
		to_chat(user, span_notice("Вы начинаете наносить краску..."))
		if(!do_after(user, 3 SECONDS, target) || ui_status(user) != UI_INTERACTIVE || !character_unchanged())
			return FALSE
	var/key = facial ? "facial_hair_paint" : "hair_paint"
	if(paint)
		target.dna.features[key] = paint
	else
		target.dna.features -= key
	target.update_hair_paint_identity(facial)
	target.update_hair()
	if(spray)
		log_combat(user, target, "painted [facial ? "beard" : "hair"] of", spray)
		playsound(spray, spray.dye_sound, 5, TRUE, 5)
	else
		log_admin("[key_name(user)] edited [facial ? "beard" : "hair"] paint of [key_name(target)] via VV.")
		message_admins("[key_name_admin(user)] edited [facial ? "beard" : "hair"] paint of [key_name_admin(target)] via VV.")
	return TRUE
