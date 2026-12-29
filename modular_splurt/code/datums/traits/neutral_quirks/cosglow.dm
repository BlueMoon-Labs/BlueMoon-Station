/datum/quirk/cosglow
	name = "Косметическая подсветка"
	desc = "Ваше тело слегка светится! Что бы это не значило - излучение от радиации или люминисцентных грибов вдоль кожного покрова.."
	value = 0
	mob_trait = TRAIT_COSGLOW
	flavor_quirk = TRUE
	gain_text = span_notice("Вы ощущаете приток света вокруг себя!")
	lose_text = span_notice("Вы осознаете, что косплеить космическое ЦРУ совсем не для вас!")
	var/datum/action/body_glow/cosmetic/glow

/datum/quirk/cosglow/add()
	glow = new(src)
	glow.Grant(quirk_holder)

/datum/quirk/cosglow/on_transfer()
	if(!QDELETED(glow))
		glow.Grant(quirk_holder)

/datum/quirk/cosglow/remove()
	QDEL_NULL(glow)

// Каждое действие владеет своим фильтром. Настройки переезжают вместе с источником.
/datum/action/body_glow
	name = "Modify Glow"
	desc = "Настроить цвет свечения."
	icon_icon = 'icons/effects/effects.dmi'
	button_icon_state = "blank"
	var/glow_color
	var/glow_range = 0
	var/glow_intensity = 48
	var/min_range = 0
	var/selection_id = 0

/datum/action/body_glow/Grant(mob/grant_to)
	. = ..()
	if(!QDELETED(src) && owner == grant_to && !QDELETED(owner))
		refresh_glow()

/datum/action/body_glow/Remove(mob/remove_from)
	if(owner && owner == remove_from)
		selection_id++
		owner.remove_filter("glow-[REF(src)]")
	return ..()

/datum/action/body_glow/proc/refresh_glow()
	if(QDELETED(owner))
		return
	var/filter_id = "glow-[REF(src)]"
	if(!glow_color || !glow_range || !glow_intensity)
		owner.remove_filter(filter_id)
		return
	owner.add_filter(filter_id, 1, list("type" = "outline", "color" = glow_color + num2hex(glow_intensity, 2), "size" = glow_range))

/datum/action/body_glow/proc/can_configure(mob/body, client/player, selection)
	return !QDELETED(src) && !QDELETED(target) && !QDELETED(body) && owner == body && player && body.client == player && selection == selection_id && IsAvailable(TRUE)

/datum/action/body_glow/Trigger(trigger_flags)
	if(!..() || QDELETED(src) || !owner?.client)
		return FALSE
	var/mob/body = owner
	var/client/player = body.client
	var/selection = ++selection_id
	var/new_color = tgui_input_color(body, "Выберите цвет свечения.", "Цвет свечения", glow_color)
	if(!new_color || !can_configure(body, player, selection))
		return FALSE
	var/prompt = min_range ? "Укажите радиус свечения от [min_range] до 4." : "Укажите радиус свечения от 0 до 4. Ноль отключает свечение."
	var/new_range = tgui_input_number(body, prompt, "Радиус свечения", glow_range, 4, min_range)
	if(!isnum(new_range) || !can_configure(body, player, selection))
		return FALSE
	var/new_intensity = choose_intensity(body)
	if(!isnum(new_intensity) || !can_configure(body, player, selection))
		return FALSE
	glow_color = new_color
	glow_range = clamp(new_range, min_range, 4)
	glow_intensity = clamp(round(new_intensity), 0, 255)
	refresh_glow()
	return TRUE

/datum/action/body_glow/proc/choose_intensity(mob/body)
	return glow_intensity

/datum/action/body_glow/cosmetic/choose_intensity(mob/body)
	return tgui_input_number(body, "Укажите яркость свечения от 0 до 255. Ноль отключает свечение.", "Яркость свечения", glow_intensity, 255, 0)
