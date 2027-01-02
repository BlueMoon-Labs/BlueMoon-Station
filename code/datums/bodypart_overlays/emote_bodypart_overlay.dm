// BLUEMOON PORT START - оверлеи эмоутов на теле (порт из tgstation)
// Минимальный порт иерархии /datum/bodypart_overlay/simple -> emote из tgstation
// (simple_bodypart_overlay.dm и emote_bodypart_overlay.dm) под фреймворк
// bodypart_overlay этой кодовой базы. Смещения для «необычных» лиц
// (worn_feature_offset/feature_offsets) не портились: спрайт привязывается к голове
// без сдвига, как и базовые оверлеи.

/// Простой оверлей, которому достаточно иконки и icon_state, а красится он через draw_color.
/// Иконку по умолчанию нет: каждый обязательный подтип задаёт её сам.
/datum/bodypart_overlay/simple
	/// Иконка оверлея
	var/icon
	/// Состояние иконки оверлея
	var/icon_state
	/// Цвет, применяемый к оверлею (по умолчанию отсутствует)
	var/draw_color

/datum/bodypart_overlay/simple/get_image(obj/item/bodypart/limb, layer_index, layer_real)
	var/iconstate_to_use = icon_state + (layer_index ? "_[layer_index]" : "")
	return mutable_appearance(icon, "[iconstate_to_use]", layer = layer_real)

/datum/bodypart_overlay/simple/color_image(image/overlay, obj/item/bodypart/limb, layer_index)
	overlay.color = draw_color

/datum/bodypart_overlay/simple/icon_render_key(obj/item/bodypart/limb)
	. = ..()
	. += icon_state

/// База визуальных эмоут-оверлеев на теле (пока только румянец): спрайты берутся из emote_visuals.dmi.
/datum/bodypart_overlay/simple/emote
	icon = 'icons/mob/human/emote_visuals.dmi'
	layers = list("" = BODY_ADJ_LAYER)
	blocks_emissive = EMISSIVE_BLOCK_NONE
	/// Конечность, к которой сейчас прикреплён оверлей
	var/datum/weakref/attached_bodypart

/datum/bodypart_overlay/simple/emote/added_to_limb(obj/item/bodypart/limb)
	attached_bodypart = WEAKREF(limb)

/datum/bodypart_overlay/simple/emote/removed_from_limb(obj/item/bodypart/limb)
	attached_bodypart = null

/// Снимает оверлей с конечности и перерисовывает голову владельца
/datum/bodypart_overlay/simple/emote/Destroy()
	var/obj/item/bodypart/attached_limb = attached_bodypart?.resolve()
	if(attached_limb && !QDELETED(attached_limb))
		attached_limb.remove_bodypart_overlay(src)
		var/mob/living/carbon/carbon_owner = attached_limb.owner
		if(ishuman(carbon_owner) && !QDELETED(carbon_owner))
			var/mob/living/carbon/human/human_owner = carbon_owner
			human_owner.update_body_parts_head_only()
	attached_bodypart = null
	return ..()

/// Румянец на щеках: показывается, когда владелец пьян.
/datum/bodypart_overlay/simple/emote/blush
	icon_state = "blush"
	draw_color = COLOR_BLUSH_PINK

/// Подкрашивает румянец под цвет крови владельца (ящеры краснеют зелёным и т.п.)
/datum/bodypart_overlay/simple/emote/blush/color_image(image/overlay, obj/item/bodypart/limb, layer_index)
	var/mob/living/carbon/carbon_owner = limb?.owner
	var/base_color = carbon_owner?.dna?.species?.resolve_blood_color(carbon_owner.dna)
	if(!base_color)
		return ..()
	var/list/blood_hsl = rgb2num(base_color, COLORSPACE_HSL)
	// Берём цвет крови и делаем его заметно светлее и чуть менее насыщенным
	blood_hsl[2] = max(0, blood_hsl[2] - 20)
	blood_hsl[3] = min(100, blood_hsl[3] + 30)
	overlay.color = rgb(blood_hsl[1], blood_hsl[2], blood_hsl[3], space = COLORSPACE_HSL)
	overlay.alpha = 200

/// Создаёт эмоут-оверлей и прикреплжает его к голове человека.
/// Визуал снимается простым удалением возвращённого оверлея.
/// Возвращает null, если голова у моба не найдена.
/mob/living/carbon/human/proc/give_emote_overlay(datum/bodypart_overlay/simple/emote/overlay_typepath)
	var/obj/item/bodypart/head_limb = get_bodypart(BODY_ZONE_HEAD)
	if(!head_limb)
		return
	var/datum/bodypart_overlay/simple/emote/new_overlay = new overlay_typepath()
	head_limb.add_bodypart_overlay(new_overlay)
	update_body_parts_head_only()
	return new_overlay
// BLUEMOON PORT END
