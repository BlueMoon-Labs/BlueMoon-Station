/obj/item/book/granter/spell/smoke/crocin
	spell = /obj/effect/proc_holder/spell/targeted/smoke
	spellname = "crocin smoke"
	icon_state ="booksmoke"
	desc = "Эта книга переполнена непристойными произведениями искусства."
	remarks = list("Crocin Bomb! Heh...", "Crocin bomb would do just fine too...", "Wait, there's a machine that does the same thing in chemistry?", "This book smells awful...", "Why all these horny jokes? Just tell me how to cast it...", "Wind will ruin the whole spell, good thing we're in space... Right?", "So this is how the kinkmate does it...")
	spell = /obj/effect/proc_holder/spell/targeted/smoke/crocin

/obj/item/book/granter/spell/smoke/crocin/onlearned(mob/user)
	if(oneuse)
		used = TRUE

/obj/effect/proc_holder/spell/targeted/smoke/crocin //Chaplain smoke book
	name = "Crocin Smoke"
	desc = "Эта способность создает небольшое облако кроцинового дыма в вашем месте."
	action_icon_state = "crocin_smoke"
	charge_max = 36 SECONDS
	smoke_type = /datum/effect_system/smoke_spread/aphrodisiac
	smoke_amt = 1
