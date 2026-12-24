/obj/item/clothing/mask/gas/orbital_hospitaller
	name = "Orbital Hospitaller's pulse mask"
	desc = "Полнолицевая маска бригмедика «Полярис». За тёмным стеклом визора пульсирует алая звезда. От золотой оправы поднимаются и гаснут крошечные искры."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	icon_state = "orbital_hospitaller_mask"
	item_state = "orbital_hospitaller_mask"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/mask/magickitsune
	name = "Magical Kitsune Mask"
	desc = "An oriental styled porcelain mask, this one is white and red. You can feel ancient power emitting from it!"
	icon_state = "magickitsunemask"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	clothing_flags = ALLOWINTERNALS
	w_class = WEIGHT_CLASS_TINY
	flags_cover = MASKCOVERSMOUTH
	flags_inv = HIDEFACE|HIDEFACIALHAIR
	visor_flags_inv = HIDEFACE|HIDEFACIALHAIR
	visor_flags_cover = MASKCOVERSMOUTH
	slot_flags = ITEM_SLOT_MASK

/obj/item/clothing/mask/magickitsune/equipped(mob/user, slot)
	. = ..()
	for(var/mob/living/M in get_hearers_in_view(4, user))
		if(!pickupsound)
			return
		if(!ishuman(user))
			return
		if(slot == ITEM_SLOT_MASK)
			if(!firstpickup)
				SEND_SOUND(M, sound('sound/magic/Smoke.ogg', volume = 50))
			else
				firstpickup = FALSE
				SEND_SOUND(M, sound('sound/magic/Smoke.ogg', volume = 50))
	return

/datum/component/fluff
	var/message_equip = "Kitsune magic appears!"
	var/message_drop = "Kitsune magic dissapears!"

/datum/component/fluff/Initialize(message_equip="Kitsune magic appears!", message_drop="Kitsune magic dissapears!", playsound_equip='sound/magic/ForceWall.ogg', playsound_drop='sound/magic/ForceWall.ogg')
	if(isitem(parent))
		RegisterSignal(parent, COMSIG_ITEM_EQUIPPED, PROC_REF(on_equip))
		RegisterSignal(parent, COMSIG_ITEM_DROPPED, PROC_REF(on_drop))
	else
		return COMPONENT_INCOMPATIBLE

/datum/component/fluff/proc/on_equip(datum/source, mob/equipper, slot)
	equipper.visible_message("<span class='warning'> [message_equip]</span>")

/datum/component/fluff/proc/on_drop(datum/source, mob/user)
	user.visible_message("<span class='warning'> [message_drop]</span>")

/obj/item/clothing/mask/paper/underhair
	name = "The paper mask"
	alternate_worn_layer = BACK_LAYER

/obj/item/clothing/mask/gas/syndicate/cool_version/mihana_mask
	name = "Andromeda Mask"
	desc = "A close-fitting tactical mask that can be connected to an air supply."
	icon_state = "mihana_mask"

/obj/item/clothing/mask/gas/syndicate/husky_mask
	name = "Husky tactical mask"
	desc = "A gas mask with an integrated visor that conceals the wearer’s face, designed in chilling colors befitting the birthplace of its creator."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	icon_state = "husky_mask"
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	actions_types = list(/datum/action/item_action/maskhalt)
	var/static/list/halt_sounds = list(
		'sound/voice/complionator/hulthusky.ogg',
		'sound/voice/complionator/hulthusky2.ogg',
		'sound/voice/complionator/hulthusky3.ogg',
		'sound/voice/complionator/hulthusky4.ogg',
	)

/obj/item/clothing/mask/gas/syndicate/husky_mask/ui_action_click(mob/user, action)
	if(istype(action, /datum/action/item_action/maskhalt))
		return use_hailer(user)
	return ..()

/obj/item/clothing/mask/gas/syndicate/husky_mask/verb/maskhalt()
	set category = "Object"
	set name = "HALT!"
	set src in usr
	use_hailer(usr)

/obj/item/clothing/mask/gas/syndicate/husky_mask/proc/use_hailer(mob/living/user)
	if(!isliving(user) || !user.client || loc != user || !can_use(user))
		return

	var/phrase = tgui_input_text(user, "Какую фразу вы хотите сказать через преобразователь в маске?", "Громкоговоритель", max_length = 512)
	phrase = reject_bad_text(phrase)
	if(!phrase || QDELETED(src) || loc != user || !user?.client || !can_use(user))
		return

	user.say(message = phrase, spans = list("big warning"))
	playsound(loc, pick(halt_sounds), 100, TRUE)

/obj/item/clothing/mask/gas/srt_mask
	name = "SRT Balaclava with Eye patch"
	desc = "Ordinary Balaclava with non-ordinary Eyepatch. It's is an optoelectronic device invented by Unknown Syndicate company. The Device appeared similar to a plastic eye patch, with text of the device name and serial number printed on the front, with a small camera lens positioned below. It can detect in body temperature, heart rate and sweat secretion to calculate a subject's physical and emotional state. "
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	icon_state = "srt_mask"
	item_state = "srt_mask"

/obj/item/clothing/mask/gas/syndicate/hahun_mask/eo95_mask
	name = "EO-95 mask"
	desc = "A mask with ariral design, emits  a strange purple particles around it, allow the user to breath more cleaner air, \
			that would be safer for it's owner because of anatomy of arirals."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	icon_state = "eo-95_mask"

/obj/item/clothing/mask/hair_module
	name = "Hair Module"
	desc = "Этот модуль крепится к голове СПУ. В дополнение к косметическим функциям, в этот модуль встроены датчики."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	icon_state = "hair_module_mask"
	item_state = "hair_module_mask"
	body_parts_covered = NONE
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/mask/hair_module/on_mob_death(mob/living/L, gibbed)
	. = ..()
	if(gibbed)
		qdel(src)

/obj/item/clothing/mask/hair_module/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CLOTHING_TRAIT)

/obj/item/clothing/mask/breath/gestapo
	name = "Truth Enforcer mask"
	desc = "Filter their thoughts"
	icon_state = "gestapo_mask"
	item_state = "gestapo_mask"
	icon = 'modular_bluemoon/icons/obj/clothing/masks.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/masks.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'

/obj/item/clothing/mask/gas/syndicate/cool_version/winter_mask
	name = "Ami's Winter Mask"
	desc = "If you look closely, the owner's name, Ami'Ira Vel'Ssaran, is written on the inside of the mask. On the outside, it's a regular white military-style mask."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	icon_state = "winter_mask"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = GLASSES_LAYER

/obj/item/clothing/mask/gas/sechailer/star_dust
	name = "\"Star dust\" rebriser mask"
	desc = "Сильно модифицированный внутри и лишь незначительно внешне противогаз, превращённый в маску с установленным фильтром и аккумулирующим кислород вместо пользователя мотором. Сверх того, имеет внутри встроенные системы оповещения и некоторой фильтрации изображения. Тактика как она есть."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	icon_state = "stardust-0"
	alternate_worn_layer = BACK_LAYER


/obj/item/clothing/mask/gas/sechailer/star_dust/equipped(mob/user, slot) //оверрайдим этот прок, дабы у нас вызывалась обнова иконки в момент одевания
	. = ..()
	update_icon()

/obj/item/clothing/mask/gas/sechailer/star_dust/update_icon_state()
	. = ..()
	icon_state = initial(icon_state)
	if(!istype(loc, /mob/living/carbon/human))
		return
	var/mob/living/carbon/human/wearer = loc
	var/obj/item/organ/genital/breasts/breast = wearer.getorganslot(ORGAN_SLOT_BREASTS)
	var/breast_size = clamp(round(breast?.size || 0), 0, 9)
	icon_state = "stardust-[breast_size][mask_adjusted ? "_up" : ""]"
	wearer.update_inv_wear_mask()
	wearer.update_body()

/obj/item/clothing/mask/gas/sechailer/star_dust/adjustmask(mob/living/user)
	. = ..()
	if(.)
		update_icon()

/obj/item/modkit/star_dust_kit
	name = "\"Star dust\" rebriser mask Kit"
	desc = "A modkit for making a Security Gas Mask into a \"Star dust\" rebriser mask."
	icon_state = "gas-mask_kit"
	product = /obj/item/clothing/mask/gas/sechailer/star_dust
	fromitem = list(/obj/item/clothing/mask/gas/sechailer)

/obj/item/clothing/mask/gas/krieg
	name = "Противогаз Крига"
	desc = "Поношенная экипировка гвардейца Корпуса Смерти \"КРИГ\"."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	icon_state = "krieg_mask"
	item_state = "krieg_mask"

/obj/item/clothing/mask/gas/half_mask_skull
    name = "Skull Gaiter"
    desc = "Gaiter made from high-quality materials. On the inside, there is a label: Harr."
    actions_types = list(/datum/action/item_action/adjust)
    icon_state = "half_mask_skull"
    item_state = "half_mask_skull"
    icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
    mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
    flags_inv = HIDEFACE|HIDEFACIALHAIR

/obj/item/clothing/mask/gas/half_mask_skull/attack_self(mob/user)
    adjustmask(user)

/obj/item/clothing/mask/gas/sechailer/melatonin
	name = "Dishonored \"Star Dust\" Combat Rebreather"
	desc = "Измененный и переделанный боевой ребризер ранней серии «Star Dust», некогда поставлявшийся ополчению Небулы и бойцам запаса Конкорда. Конструктивное отличие этой старой модели — дыхательные пазухи, расположенные по всему внешнему ободу корпуса, а не у основания, как на современных образцах. В отличие от фабричного оригинала, предназначенного для распыления аэрозольных медикаментов, этот прибор полностью заглушен. Его корпус запечатан глухими заглушками, намертво изолируя дыхательные пути пользователя от окружающей среды и превращая медицинское устройство в сугубо защитную маску."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	icon_state = "melatonin_gasmask"
	alternate_worn_layer = BACK_LAYER
	flags_inv = HIDEFACE|HIDESNOUT
	visor_flags_inv = HIDEFACE|HIDESNOUT
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/clothing/mask/gas/sechailer/melatonin)

/obj/item/modkit/melatonin_gasmask_kit
	name = "Dishonored \"Star Dust\" Combat Rebreather Kit"
	desc = "A modkit for making a Security Gas Mask into a Dishonored \"Star Dust\" Combat Rebreather."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "melatonin_modkit"
	product = /obj/item/clothing/mask/gas/sechailer/melatonin
	fromitem = list(/obj/item/clothing/mask/gas/sechailer)

/obj/item/clothing/mask/gas/sechailer/syndicate/cybersun
	name = "Cybersun half mask"
	desc = "Модная полу-маска в брендовых цветах компании Киберсан. Поговаривают, такие продают как сувенир на далеких научных станциях. "
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	icon_state = "cybersun"
	item_state = "cybersun"

/obj/item/clothing/mask/gas/syndicate/hahun_mask
	name = "MI13 infiltrator mask"
	desc = "High-quality mask made of expensive materials, has a filtration system, as well as improved scanning of the environment. There are three lenses that shimmer red."
	icon = 'modular_bluemoon/icons/obj/clothing/masks.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/masks.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'
	icon_state = "hahun_mask"
	item_state = "hahun_mask"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	actions_types = list(/datum/action/item_action/masktakedown, /datum/action/item_action/adjust)
	var/static/list/halt_sounds = list(
		'modular_bluemoon/sound/effects/hahun_halt.ogg',
		'modular_bluemoon/sound/effects/hahun_dontmove.ogg',
		'modular_bluemoon/sound/effects/hahun_hold.ogg',
		'modular_bluemoon/sound/effects/hahun_verdict.ogg'
	)

/obj/item/clothing/mask/gas/syndicate/hahun_mask/ui_action_click(mob/user, action)
	if(istype(action, /datum/action/item_action/masktakedown))
		return masktakedown()
	return ..()

/obj/item/clothing/mask/gas/syndicate/hahun_mask/verb/masktakedown()
	set category = "Object"
	set name = "TAKING DOWN!"
	set src in usr
	if(!isliving(usr))
		return
	if(!can_use(usr))
		return

	var/phrase = tgui_input_text(usr, "Какую фразу вы хотите сказать через преобразователь в маске?", "", trim_input = FALSE)
	phrase = reject_bad_text(phrase)
	if(!phrase)
		return

	usr.say(message = phrase, spans = list("big warning"))
	playsound(src.loc, pick(halt_sounds), 100, 0)

/datum/action/item_action/masktakedown
	name = "TAKING DOWN!"

/obj/item/clothing/mask/gas/syndicate/hahun_mask/eidovox
	name = "EIDOVOX Type-3"
	desc = "A sealed, seamless shell with no visible apertures. The visor is a solid, matte surface — almost alive — reacting to light and movement, concealing the operator’s gaze behind a mirror \
			of void. Lateral filtration conduits connect to a rear-mounted respiratory capsule, integrated directly into the cervical interface. The soft hum within isn’t the sound of filters — it’s the presence of active neural scanning. \
			On the left side, the Eidolon insignia is etched into pseudo-osseous polymer. Fine strands of bioluminescent tracer lines arc across the surface, responding to the wearer’s vitals."
	icon_state = "hahun_eidovox"
	item_state = "hahun_eidovox"

/////////////////////////////////////////////////////
/obj/item/clothing/mask/gas/syndicate/legion
	name = "Frank mask"
	desc = "A mad smile that haunts its victims in their nightmares."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask/legion.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask/legion.dmi'
	icon_state = "frank"
	item_state = null
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	unique_reskin = list(
		"Snout" = list(RESKIN_ICON_STATE = "frank_snout"),
		"Basic" = list(RESKIN_ICON_STATE = "frank")
	)

/obj/item/clothing/mask/gas/syndicate/legion/julie
	name = "Julie mask"
	icon_state = "julie"
	unique_reskin = list(
		"Snout" = list(RESKIN_ICON_STATE = "julie_snout"),
		"Basic" = list(RESKIN_ICON_STATE = "julie")
	)

/obj/item/clothing/mask/gas/syndicate/legion/joey
	name = "Joey mask"
	icon_state = "joey"
	unique_reskin = list(
		"Snout" = list(RESKIN_ICON_STATE = "joey_snout"),
		"Basic" = list(RESKIN_ICON_STATE = "joey")
	)

/obj/item/clothing/mask/gas/syndicate/legion/susie
	name = "Susie mask"
	icon_state = "susie"
	unique_reskin = list(
		"Snout" = list(RESKIN_ICON_STATE = "susie_snout"),
		"Basic" = list(RESKIN_ICON_STATE = "susie")
	)

/obj/item/clothing/mask/gas/syndicate/horror_mask
	name = "Зловещая маска"
	desc = "Серо-бледное лицо с потускневшими блондинистыми волосами. Чёрные прорези на месте глаз смотрят прямиком в душу."
	icon_state = "horror_mask"
	item_state = null
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	flags_inv = HIDEHAIR|HIDEFACIALHAIR

/obj/item/clothing/mask/gas/syndicate/pmc_skull_mask
	name = "Skull mask"
	desc = "No fear, no regrets, no mercy."
	icon_state = "pmc_skull_mask"
	item_state = null
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	clothing_flags = ALLOWINTERNALS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	flags_inv = HIDEHAIR|HIDEFACIALHAIR|HIDEFACE|HIDEEARS
	unique_reskin = list(
		"Blood" = list(RESKIN_ICON_STATE = "pmc_skull_mask_blood"),
		"Basic" = list(RESKIN_ICON_STATE = "pmc_skull_mask")
	)

/obj/item/clothing/mask/gas/syndicate/wypmc_gasmask
	name = "Arctic PMC gasmask"
	desc = "A specialized gas mask for special police units. It is a fairly good individual means of protection for the respiratory system, eyes, and face from toxic substances, radioactive dust, and combustion products."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/masks.dmi'
	icon_state = "wypmcgasmask"
	item_state = "wypmcgasmask"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/datum/action/item_action/polychromic/circuit
	name = "Цвет полос"
	desc = "Изменить цвет полос и огоньков на костюме и капюшоне."
	check_flags = AB_CHECK_RESTRAINED|AB_CHECK_STUN|AB_CHECK_CONSCIOUS
	var/selected_color = COLOR_RED

/datum/action/item_action/polychromic/circuit/visor
	name = "Цвет визора"
	desc = "Изменить цвет визора и световых вставок маски."

/datum/action/item_action/polychromic/circuit/proc/choose_color(mob/user)
	var/obj/item/clothing/garment = target
	if(!user?.client || owner != user || !istype(garment) || garment.loc != user)
		return FALSE
	var/choice = tgui_input_color(user, "Чтобы вернуть исходную палитру, выберите [COLOR_RED].", name, selected_color)
	if(!choice || QDELETED(src) || QDELETED(garment) || choice == selected_color)
		return FALSE
	if(!user?.client || owner != user || target != garment || garment.loc != user || !IsAvailable())
		return FALSE
	selected_color = choice
	return TRUE

/datum/action/item_action/polychromic/circuit/proc/build_tint_matrix()
	return build_circuit_tint(selected_color)

/proc/build_circuit_tint(selected_color, preserve_alpha = FALSE)
	if(selected_color == COLOR_RED)
		return null
	var/list/channels = ReadRGB(selected_color)
	// У чёрного и белого оставляем запас яркости для движения блика.
	var/const/shading_margin = 0.125
	var/offset = (255 - max(channels) - min(channels)) * shading_margin
	var/red = (channels[1] + offset) / 255
	var/green = (channels[2] + offset) / 255
	var/blue = (channels[3] + offset) / 255
	// У полупрозрачного следа светоцикла собственная альфа, перекрашиваем его целиком.
	if(preserve_alpha)
		return list(
			red, green, blue, 0,
			1 - red, 1 - green, 1 - blue, 0,
			0, 0, 0, 0,
			0, 0, 0, 1,
			0, 0, 0, 0,
		)
	// На втором слое G задаёт белый блик, а разность R и G задаёт насыщенность.
	// При R - G до 1 корпус и дым остаются нетронутыми, от 6 перекраска полная.
	// Учитываем исходную альфу, так как прозрачный фон маски содержит розовый RGB.
	var/const/contrast = 64
	return list(
		red, green, blue, contrast,
		1 - red, 1 - green, 1 - blue, -contrast,
		0, 0, 0, 0,
		0, 0, 0, contrast,
		0, 0, 0, -contrast - 0.5,
	)

// Берём уже обрезанный спрайт и кладём цвет под повреждения, кровь и аксессуары.
/mutable_appearance/proc/add_circuit_tint(list/tint)
	var/mutable_appearance/accent = mutable_appearance(icon, icon_state, color = tint)
	if(length(overlays))
		overlays = list(accent) + overlays
	else
		overlays += accent

/obj/item/clothing/mask/gas/syndicate/officer
	name = "Officer Syndicate Mask"
	desc = "Тактическая маска офицеров Синдиката. Под чёрной оправой пульсирует красный свет визора. Маска плотно прилегает к лицу и подключается к баллону. Нижнюю секцию можно сдвинуть, чтобы сделать глоток, не снимая маску."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/mask.dmi'
	icon_state = "syndicate_officer"
	item_state = null
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/mask.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	always_reskinnable = TRUE
	unique_reskin = list(
		"Officer" = list(RESKIN_ICON_STATE = "syndicate_officer"),
		"Heavy" = list(RESKIN_ICON_STATE = "syndicate_officer_heavy"),
		"Agent" = list(RESKIN_ICON_STATE = "syndicate_officer_agent"),
		"Cyber Circle" = list(RESKIN_ICON_STATE = "syndicate_officer_cyber_circle"),
		"Cyber Triangle" = list(RESKIN_ICON_STATE = "syndicate_officer_cyber_triangle")
	)
	actions_types = list(/datum/action/item_action/adjust, /datum/action/item_action/polychromic/circuit/visor)
	var/glow_enabled = TRUE
	var/list/visor_tint

/obj/item/clothing/mask/gas/syndicate/officer/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_OVERLAYS)

/obj/item/clothing/mask/gas/syndicate/officer/examine(mob/user)
	. = ..()
	. += span_notice("Ctrl-клик по маске в инвентаре, чтобы [glow_enabled ? "выключить" : "включить"] подсветку и анимацию.")

/obj/item/clothing/mask/gas/syndicate/officer/CtrlClick(mob/user)
	if(isturf(loc))
		return ..()
	if(!isliving(user) || !user.canUseTopic(src, BE_CLOSE, NO_DEXTERY, NO_TK, check_resting = FALSE))
		return
	var/atom/movable/holder = get_atom_on_turf(src, /mob)
	if(holder != user && (ismob(holder) || !user.CanReach(src)))
		return
	glow_enabled = !glow_enabled
	update_circuit()
	to_chat(user, span_notice("Вы [glow_enabled ? "включаете" : "выключаете"] подсветку маски."))
	return TRUE

/obj/item/clothing/mask/gas/syndicate/officer/ui_action_click(mob/user, action)
	var/datum/action/item_action/polychromic/circuit/visor/picker = action
	if(!istype(picker))
		return ..()
	if(!picker.choose_color(user))
		return
	visor_tint = picker.build_tint_matrix()
	update_circuit()

/obj/item/clothing/mask/gas/syndicate/officer/proc/update_circuit(refresh_slot = TRUE)
	icon_state = current_skin ? unique_reskin[current_skin][RESKIN_ICON_STATE] : initial(icon_state)
	if(!glow_enabled)
		icon_state = "[icon_state]_off"
	// Родитель при открытии маски добавляет _up в конец имени.
	if(mask_adjusted)
		icon_state = "[icon_state]_up"
	update_icon(UPDATE_OVERLAYS)
	update_action_buttons()
	var/mob/holder = astype(loc, /mob)
	if(holder?.is_holding(src))
		holder.update_inv_hands()
	else if(refresh_slot)
		update_slot_icon()

/obj/item/clothing/mask/gas/syndicate/officer/update_overlays()
	. = ..()
	if(visor_tint)
		. += mutable_appearance(icon, icon_state, color = visor_tint)
	if(!glow_enabled)
		return
	var/glow_state = visor_glow_state(icon_state)
	if(icon_exists(icon, glow_state))
		. += emissive_appearance(icon, glow_state, offset_spokesman = src)

/obj/item/clothing/mask/gas/syndicate/officer/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state, style_flags = NONE, use_mob_overlay_icon = TRUE, alpha_mask)
	. = ..()
	var/mutable_appearance/worn = .
	if(!worn?.icon_state)
		return
	if(visor_tint)
		worn.add_circuit_tint(visor_tint)
	if(glow_enabled)
		return with_worn_glow(worn, worn.icon, visor_glow_state(worn.icon_state), default_layer)

/obj/item/clothing/mask/gas/syndicate/officer/proc/visor_glow_state(used_state)
	// У обоих положений общий цикл блика. В паузах кадры свечения прозрачны.
	return "[replacetext(used_state, "_up", "")]_emissive"

/obj/item/clothing/mask/gas/syndicate/officer/adjustmask(mob/living/user)
	. = ..()
	if(!.)
		return
	// При закрытии родитель восстанавливает исходное состояние выбранного скина.
	if(!glow_enabled && !mask_adjusted)
		update_circuit()
	else
		update_icon(UPDATE_OVERLAYS)

/obj/item/clothing/mask/gas/syndicate/officer/reskin_obj(mob/user)
	. = ..()
	update_circuit(refresh_slot = FALSE)

// На лице плоскость обновляет блокер маски, в руках пересобираем вложенный блик.
/obj/item/clothing/mask/gas/syndicate/officer/onTransitZ(old_z, new_z)
	. = ..()
	if(!SSmapping.max_plane_offset || !new_z || !ismob(loc) || !glow_enabled)
		return
	if(old_z && GET_Z_PLANE_OFFSET(old_z) == GET_Z_PLANE_OFFSET(new_z))
		return
	var/mob/holder = loc
	if(holder.is_holding(src))
		holder.update_inv_hands()
