/obj/item/organ/heart/gland/spiderman
	true_name = "araneae cloister accelerator"
	cooldown_low = 450
	cooldown_high = 900
	uses = -1
	icon_state = "spider"
	mind_control_uses = 2
	mind_control_duration = 2400

/obj/item/organ/heart/gland/spiderman/activate()
	var/mob/living/carbon/body = owner
	body.grant_factions(src, "spiders")
	if(owner != body || !ownerCheck())
		return
	to_chat(body, span_warning("Под кожей что-то ползает."))
	var/obj/structure/spider/spiderling/S = new(owner.drop_location())
	S.directive = "Protect your nest inside [owner.real_name]."
