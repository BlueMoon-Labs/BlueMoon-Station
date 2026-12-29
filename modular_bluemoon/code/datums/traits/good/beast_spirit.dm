#define TRAIT_BEASTSPIRIT		"BeastSpirit"

//MOB

/mob/living/simple_animal/hostile/beastspirit
	name = "beast spirit"
	desc = "Feral, probably abnormal, animal."
	icon = 'modular_bluemoon/icons/mob/beast_spirit.dmi'
	icon_state = "male"
	icon_living = "male"
	icon_dead = "male-dead"
	gender = MALE
	mob_biotypes = MOB_BEAST
	stat_attack = UNCONSCIOUS
	speak_emote = list("growls", "roars")
	emote_hear = list("grumbles.","grawls.")
	emote_taunt = list("stares ferociously", "stomps")
	speak_chance = 0
	taunt_chance = 25
	speed = 0
	see_in_dark = 8
	attack_verb_continuous = "claws"
	maxHealth = 200
	health = 200
	obj_damage = 20
	armour_penetration = 0
	melee_damage_lower = 15
	melee_damage_upper = 20
	attack_sound = 'sound/weapons/bladeslice.ogg'
	faction = list("spirit")
	atmos_requirements = list("min_oxy" = 5, "max_oxy" = 0, "min_tox" = 0, "max_tox" = 1, "min_co2" = 0, "max_co2" = 5, "min_n2" = 0, "max_n2" = 0)
	unsuitable_atmos_damage = 10
	gold_core_spawnable = NO_SPAWN
	has_butt = TRUE
	pixel_w = -8
	var/based_icon = "male"
	var/pose = FALSE
	var/horny = FALSE
	var/eyecolor
	var/beast_type = ""

/mob/living/simple_animal/hostile/beastspirit/Initialize(mapload)
	. = ..()
	add_movespeed_modifier(/datum/movespeed_modifier/beastspirit_main)
	var/datum/action/innate/beastsex/change_sex = new(src)
	var/datum/action/innate/beastpose/change_pose = new(src)
	change_pose.Grant(src)
	change_sex.Grant(src)

/mob/living/simple_animal/hostile/beastspirit/update_icon()
	. = ..()
	icon_living = "[beast_type][horny ? "h_" : ""][based_icon][pose ? "-crouch" : ""]"
	icon_dead = "[beast_type][based_icon]-dead"
	if(stat != DEAD)
		icon_state = icon_living
	else
		icon_state = icon_dead

/datum/action/innate/beastchange
	name = "Change Appearance"
	desc = "Выберите облик своего внутреннего зверя."
	icon_icon = 'modular_bluemoon/icons/mob/actions/traits_actions.dmi'
	button_icon_state = "change"
	var/beastskin = ""
	var/beastsound = 'modular_bluemoon/sound/creatures/wolf.ogg'

/datum/action/innate/beastchange/Activate()
	. = ..()
	var/mob/body = owner
	var/datum/mind/person = body?.mind
	var/old_key = body?.key
	var/static/list/appearances = list("Default", "Black", "White", "Skull", "Aiko", "Werecat", "Panther", "Garfield", "Mouse")
	var/skin = tgui_input_list(owner, "Выберите внешность своего зверя.", "Изменение внешности", appearances)
	if(QDELETED(src) || QDELETED(body) || owner != body || body.mind != person || body.key != old_key || !(skin in appearances))
		return
	switch(skin)
		if("Default")
			beastskin = ""
			beastsound = 'modular_bluemoon/sound/creatures/wolf.ogg'
		if("Black")
			beastskin = "black_"
			beastsound = 'modular_bluemoon/sound/creatures/wolf.ogg'
		if("White")
			beastskin = "white_"
			beastsound = 'modular_bluemoon/sound/creatures/wolf.ogg'
		if("Skull")
			beastskin = "skull_"
			beastsound = 'modular_bluemoon/sound/creatures/wolf.ogg'
		if("Aiko")
			beastskin = "aiko_"
			beastsound = 'modular_bluemoon/sound/creatures/wolf.ogg'
		if("Werecat")
			beastskin = "werecat_"
			beastsound = 'modular_bluemoon/sound/creatures/cat.ogg'
		if("Panther")
			beastskin = "panther_"
			beastsound = 'modular_bluemoon/sound/creatures/cat.ogg'
		if("Garfield")
			beastskin = "garfield_"
			beastsound = 'modular_bluemoon/sound/creatures/cat.ogg'
		if("Mouse")
			beastskin = "mouse_"
			beastsound = 'sound/effects/mousesqueek.ogg'
	to_chat(body, span_notice("Новый облик вашего внутреннего зверя — [skin]."))

/datum/action/innate/beastsex
	name = "Toggle Aroused"
	desc = "Switch between horny and not horny."
	icon_icon = 'modular_bluemoon/icons/mob/actions/traits_actions.dmi'
	button_icon_state = "sex"

/datum/action/innate/beastsex/Activate()
	. = ..()
	var/mob/living/simple_animal/hostile/beastspirit/B = owner
	B.horny = !B.horny
	B.update_icon()

/datum/movespeed_modifier/beastspirit
	multiplicative_slowdown = -0.5
	priority = 500
	complex_calculation = TRUE
	absolute_max_tiles_per_second = 7

/datum/movespeed_modifier/beastspirit_main
	multiplicative_slowdown = 0.5
	priority = 500
	complex_calculation = TRUE
	absolute_max_tiles_per_second = 7

/datum/action/innate/beastpose
	name = "Toggle Pose"
	desc = "Switch between poses."
	icon_icon = 'modular_bluemoon/icons/mob/actions/traits_actions.dmi'
	button_icon_state = "pose"

/datum/action/innate/beastpose/Activate()
	. = ..()
	var/mob/living/simple_animal/hostile/beastspirit/B = owner
	B.pose = !B.pose
	if(B.pose)
		B.add_movespeed_modifier(/datum/movespeed_modifier/beastspirit)
	else
		B.remove_movespeed_modifier(/datum/movespeed_modifier/beastspirit)
	B.update_icon()

/datum/quirk/beastspirit
	name = "Звериный Дух"
	desc = "Ваша душа теперь находится под контролем вашего звериного покровителя. Не позволяйте гневу высвободить вашего внутреннего зверя. <b>Предупреждение: Это может создать некоторые проблемы с навыком 'Оборотень' из-за того же функционала.</b>"
	value = 2
	mob_trait = TRAIT_BEASTSPIRIT
	gain_text = span_notice("Вы приняли своего внутреннего зверя..")
	lose_text = span_notice("Вы больше не чувствуете внутреннего зверя.")
	medical_record_text = "У субъекта наблюдалась сильная психологическая нестабильность, которая включает в себя животное поведение и резкое увеличение в габаритах от психоактивности."
	var/obj/effect/proc_holder/spell/targeted/shapeshift/beast/ability
	var/datum/action/innate/beastchange/appearance_choice

/datum/quirk/beastspirit/post_add()
	if(QDELETED(quirk_holder) || !QDELETED(ability))
		return
	ability = new
	appearance_choice = new(ability)
	ability.appearance_ref = WEAKREF(appearance_choice)
	quirk_holder.AddSpell(ability)
	appearance_choice.Grant(quirk_holder)

/datum/quirk/beastspirit/on_transfer()
	if(QDELETED(ability) || QDELETED(appearance_choice))
		return
	var/mob/old_body = ability.action?.owner
	var/obj/shapeshift_holder/form = old_body ? (locate(/obj/shapeshift_holder) in old_body) : null
	if(form?.source == ability)
		// Прежнему облику оставляем только возможность вернуться.
		var/skin = appearance_choice.beastskin
		var/sound_file = appearance_choice.beastsound
		remove()
		post_add()
		appearance_choice.beastskin = skin
		appearance_choice.beastsound = sound_file
		return
	quirk_holder.AddSpell(ability)
	appearance_choice.Grant(quirk_holder)

/datum/quirk/beastspirit/remove()
	QDEL_NULL(appearance_choice)
	if(!QDELETED(ability))
		ability.revoke()
	ability = null

/obj/effect/proc_holder/spell/targeted/shapeshift/beast
	name = "Beast Form"
	desc = "Примите звериный облик или вернитесь в своё тело."
	invocation_type = "none"
	charge_max = 50
	cooldown_min = 50
	action_icon = 'modular_bluemoon/icons/mob/actions/traits_actions.dmi'
	action_icon_state = "beast"
	shapeshift_type = /mob/living/simple_animal/hostile/beastspirit
	die_with_shapeshifted_form = FALSE
	var/datum/weakref/appearance_ref

/obj/effect/proc_holder/spell/targeted/shapeshift/beast/cast(list/targets, mob/user = usr)
	var/mob/living/body = user
	if(!istype(body) || !granted_to(body) || !(body in targets))
		return FALSE
	if(!CHECK_MOBILITY(body, MOBILITY_USE))
		to_chat(body, span_warning("Вы не можете сменить облик, пока связаны!"))
		return FALSE
	var/obj/shapeshift_holder/form = locate() in body
	if(form ? form.source != src : !ishuman(body))
		return FALSE
	body.UseStaminaBuffer(50, TRUE)
	return ..()

/obj/effect/proc_holder/spell/targeted/shapeshift/beast/Shapeshift(mob/living/caster, datum/callback/validate)
	if(!ishuman(caster) || QDELETED(caster) || caster.mob_transforming || (locate(/obj/shapeshift_holder) in caster))
		return FALSE
	if(iszombie_infectious(caster))
		to_chat(caster, span_warning("Заражение мешает вам сменить облик!"))
		return FALSE
	var/mob/living/carbon/human/body = caster
	var/datum/action/innate/beastchange/choice = appearance_ref?.resolve()
	var/datum/callback/check = CALLBACK(src, PROC_REF(can_finish_shift), body, body.mind, body.key, body.dna?.species, choice, body.getorganslot(ORGAN_SLOT_PENIS), body.getorganslot(ORGAN_SLOT_BREASTS), body.getorganslot(ORGAN_SLOT_VAGINA))
	if(!check.Invoke())
		return FALSE
	body.visible_message(span_danger("[body] содрогается. Мышцы стремительно растут, а черты лица становятся звериными!"))
	body.shake_animation(2)
	body.Stun(3 SECONDS)
	playsound(body, choice?.beastsound || 'modular_bluemoon/sound/creatures/wolf.ogg', 50, FALSE)
	sleep(3 SECONDS)
	if(QDELETED(src) || !check.Invoke() || body.mob_transforming || body.restrained())
		return FALSE
	return ..(body, check)

/obj/effect/proc_holder/spell/targeted/shapeshift/beast/proc/can_finish_shift(mob/living/carbon/human/body, datum/mind/person, old_key, datum/species/form, datum/action/innate/beastchange/choice, obj/item/penis, obj/item/breasts, obj/item/vagina)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || QDELETED(body) || body.stat != CONSCIOUS || body.mind != person || body.key != old_key || QDELETED(form) || !form.is_active_on(body))
		return FALSE
	if(appearance_ref && (QDELETED(choice) || choice.owner != body || appearance_ref.resolve() != choice || !granted_to(body)))
		return FALSE
	return body.getorganslot(ORGAN_SLOT_PENIS) == penis && body.getorganslot(ORGAN_SLOT_BREASTS) == breasts && body.getorganslot(ORGAN_SLOT_VAGINA) == vagina

/obj/effect/proc_holder/spell/targeted/shapeshift/beast/on_shift(mob/living/caster, mob/living/shape)
	var/mob/living/carbon/human/body = caster
	var/mob/living/simple_animal/hostile/beastspirit/beast = shape
	var/datum/action/innate/beastchange/choice = appearance_ref?.resolve()
	beast.name = body.name
	beast.beast_type = choice?.beastskin || ""
	beast.gender = body.gender
	beast.eyecolor = "#[body.left_eye_color]"
	var/has_penis = !!body.getorganslot(ORGAN_SLOT_PENIS)
	var/has_vagina = !!body.getorganslot(ORGAN_SLOT_VAGINA)
	if(has_penis && body.getorganslot(ORGAN_SLOT_BREASTS))
		beast.based_icon = "futa"
		beast.has_breasts = TRUE
		beast.has_vagina = has_vagina
		beast.has_penis = TRUE
	else if(!has_penis && has_vagina)
		beast.based_icon = "female"
		beast.has_breasts = TRUE
		beast.has_vagina = TRUE
	else
		beast.based_icon = "male"
		beast.has_penis = TRUE
	beast.update_icon()
	var/icon/skin = new(beast.icon)
	skin.SwapColor("#ffffff", beast.eyecolor)
	beast.icon = skin

	// Сбрасываем только надетые вещи и содержимое рук после подтверждения переноса.
	var/dropped = FALSE
	var/list/equipment = body.get_equipped_items(include_pockets = TRUE) + body.held_items
	for(var/obj/item/item in equipment)
		if(QDELETED(body) || QDELETED(beast) || body.loc?.loc != beast)
			return
		if(!QDELETED(item) && item.loc == body && !istype(item, /obj/item/storage) && body.dropItemToGround(item, TRUE))
			dropped = TRUE
	if(dropped)
		playsound(beast, 'modular_bluemoon/sound/effects/transform.ogg', 50, TRUE)

/obj/effect/proc_holder/spell/targeted/shapeshift/beast/on_return(mob/living/caster, mob/living/shape)
	shape.visible_message(span_danger("[shape] уменьшается, звериные черты быстро исчезают."))
