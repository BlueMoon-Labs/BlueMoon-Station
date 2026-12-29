/obj/item/organ/heart/gland/ventcrawling
	true_name = "pliant cartilage enabler"
	cooldown_low = 1800
	cooldown_high = 2400
	uses = 1
	icon_state = "vent"
	mind_control_uses = 4
	mind_control_duration = 1800

/obj/item/organ/heart/gland/ventcrawling/activate()
	if(!ownerCheck())
		return
	to_chat(owner, span_notice("Вы чувствуете необычайную гибкость."))
	owner.AddComponent(/datum/component/sourced_effect/ventcrawling, src, VENTCRAWLER_ALWAYS)
