/obj/item/clothing/mask/gas
	name = "Gas Mask"
	desc = "Закрывающая лицо маска, которую можно подключить к источнику воздуха. Хорошо скрывает личность, но не защищает от проникновения газа." //More accurate
	icon_state = "gas_alt"
	clothing_flags = BLOCK_GAS_SMOKE_EFFECT | ALLOWINTERNALS
	flags_inv = HIDEEYES|HIDEFACE|HIDEFACIALHAIR|HIDESNOUT
	w_class = WEIGHT_CLASS_NORMAL
	item_state = "gas_alt"
	armor_type = /datum/armor/bio100
	gas_transfer_coefficient = 0.01
	permeability_coefficient = 0.01
	flags_cover = MASKCOVERSEYES | MASKCOVERSMOUTH
	resistance_flags = NONE
	mutantrace_variation = STYLE_MUZZLE
	visor_flags_inv = HIDEFACE

/obj/item/clothing/mask/gas/atmos
	name = "Atmospheric Gas Mask"
	desc = "Улучшенный противогаз, используемый специалистами по атмосфере. Он пожаробезопасен!"
	icon_state = "gas_atmos"
	item_state = "gas_atmos"
	armor_type = /datum/armor/mask_atmos
	resistance_flags = FIRE_PROOF

/obj/item/clothing/mask/gas/atmos/captain
	name = "Captain's Gas Mask"
	desc = "НаноТрейзен сэкономила и просто перекрасила запасной противогаз атмосферного техника. Только никому не говорите."
	icon_state = "gas_cap"
	item_state = "gasmask_captain"
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/mask/gas/atmos/captain/corporate
	name = "\improper CentCom Gas Mask"
	desc = "Ох, золото и зеленый. Изысканный! Это должно помочь, когда вы сидите в офисе."
	icon_state = "gas_centcom"
	item_state = "gasmask_centcom"

/obj/item/clothing/mask/gas/glass
	name = "Glass Gas Mask"
	desc = "Закрывающая лицо маска, которую можно подключить к источнику воздуха. Впрочем, черты лица она не скрывает." //More accurate
	icon_state = "gas_clear"
	flags_inv = 0

/obj/item/clothing/mask/gas/glass/alt
	icon_state = "gas_alt2"
	item_state = "gas_alt2"

// **** Welding gas mask ****

/obj/item/clothing/mask/gas/welding
	name = "Welding Mask"
	desc = "Противогаз со встроенными сварочными очками и защитной маской. Похоже на череп, явно созданный ботаником."
	icon_state = "weldingmask"
	custom_materials = list(/datum/material/iron=4000, /datum/material/glass=2000)
	flash_protect = 2
	tint = 2
	armor_type = /datum/armor/mask_welding
	actions_types = list(/datum/action/item_action/toggle)
	flags_inv = HIDEEYES|HIDEFACE //BM Changes
	flags_cover = MASKCOVERSEYES
	visor_flags_inv = HIDEEYES
	visor_flags_cover = MASKCOVERSEYES
	resistance_flags = FIRE_PROOF
	can_toggle = TRUE

/obj/item/clothing/mask/gas/welding/attack_self(mob/user)
	weldingvisortoggle(user)

/obj/item/clothing/mask/gas/welding/up/Initialize(mapload)
	. = ..()
	visor_toggling()

// ********************************************************************

//Plague Dr suit can be found in clothing/suits/bio.dm
/obj/item/clothing/mask/gas/plaguedoctor
	name = "Plague Doctor Mask"
	desc = "Эта маска, модернизированная версия классической конструкции, не только отфильтровывает токсины, но и может быть подключена к системе подачи воздуха."
	icon_state = "plaguedoctor"
	item_state = "gas_mask"
	armor_type = /datum/armor/plaguedoctor

/obj/item/clothing/mask/gas/plaguedoctor/jason
	name = "Jason Mask"
	desc = "Маска небезызвестного маньяка."
	icon_state = "jason"

/obj/item/clothing/mask/gas/syndicate
	name = "Syndicate Mask"
	desc = "Плотно прилегающая тактическая маска с разъёмом для баллона. Нижнюю секцию можно сдвинуть, чтобы сделать глоток."
	icon_state = "syndicate"
	strip_delay = 60
	allows_food = TRUE
	item_state = "syndicate_gasmask"
	w_class = WEIGHT_CLASS_SMALL
	actions_types = list(/datum/action/item_action/adjust)
	visor_flags_cover = MASKCOVERSMOUTH

/obj/item/clothing/mask/gas/syndicate/attack_self(mob/user)
	. = ..()
	return adjustmask(user)

/obj/item/clothing/mask/gas/syndicate/adjustmask(mob/living/user)
	// Только надетая маска управляет баллоном, в том числе при регулировке через контекстное меню.
	var/worn = user && user.get_item_by_slot(ITEM_SLOT_MASK) == src
	if(user && !worn && user.incapacitated())
		return FALSE
	if(!mask_adjusted)
		// При закрытии возвращаем только те флаги, которые действительно были у этой маски.
		visor_flags = clothing_flags & (BLOCK_GAS_SMOKE_EFFECT|ALLOWINTERNALS)
		visor_flags_inv = flags_inv & (HIDEFACE|HIDEFACIALHAIR|HIDESNOUT)
	. = ..(worn ? user : null)
	if(!.)
		return
	if(initial(item_state))
		item_state = mask_adjusted ? "[initial(item_state)]_up" : initial(item_state)
	if(!mask_adjusted && current_skin)
		// При закрытии родитель сбрасывает спрайт на начальный.
		icon_state = unique_reskin[current_skin][RESKIN_ICON_STATE]
		if(worn)
			update_slot_icon()
			update_action_buttons()
	if(user && !worn)
		if(user.is_holding(src))
			user.update_inv_hands()
		update_action_buttons()

/obj/item/clothing/mask/gas/syndicate/reskin_obj(mob/user)
	. = ..()
	if(mask_adjusted)
		icon_state = "[icon_state]_up"
	update_action_buttons()
	if(ismob(loc))
		var/mob/owner = loc
		if(owner.is_holding(src))
			owner.update_inv_hands()

/obj/item/clothing/mask/gas/syndicate/blackcool_version
	name = "CFIS Gasmask"
	desc = "Тактический противогаз для сотрудников Службы внешней разведки Каткрина. Компактная маска имеет темное стекло и небольшие фильтры в передней части маски с вентиляцией дыхания."
	icon_state = "syndicate_blackcool"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/mask/gas/syndicate/yekitezh
	name = "M1062"
	desc = "Стандартный противогаз военного образца, он заменил предыдущую серию противогазов М55 в Екитежской армии."
	icon_state = "m1062"
	mutantrace_variation = STYLE_MUZZLE
/obj/item/clothing/mask/gas/syndicate/yekitezh_red
	name = "M1062-B"
	desc = "Стандартный военный противогаз Екитежской армии, за исключением этого, оптимизированного со светящимися красными линзами и черным покрытием для «тактических» задач."
	icon_state = "m1062b"
	mutantrace_variation = STYLE_MUZZLE

/obj/item/clothing/mask/gas/clown_hat
	name = "Clown Wig and Mask"
	desc = "Лицевой наряд настоящего шутника. Клоун будет неполным без парика и маски."
	clothing_flags = ALLOWINTERNALS
	icon_state = "clown"
	item_state = "clown_hat"
	dye_color = "clown"
	w_class = WEIGHT_CLASS_SMALL
	flags_cover = MASKCOVERSEYES
	resistance_flags = FLAMMABLE
	actions_types = list(/datum/action/item_action/adjust)
	dog_fashion = /datum/dog_fashion/head/clown
	var/static/list/clownmask_designs

/obj/item/clothing/mask/gas/clown_hat/Initialize(mapload)
	.=..()
	if(!clownmask_designs)
		clownmask_designs = list(
			"True Form" = image(icon = src.icon, icon_state = "clown"),
			"The Feminist" = image(icon = src.icon, icon_state = "sexyclown"),
			"The Jester" = image(icon = src.icon, icon_state = "chaos"),
			"The Madman" = image(icon = src.icon, icon_state = "joker"),
			"The Durak" = image(icon = src.icon, icon_state = "durak"),
			"The Rainbow Color" = image(icon = src.icon, icon_state = "rainbow")
			)

/obj/item/clothing/mask/gas/clown_hat/ui_action_click(mob/user)
	if(!istype(user) || user.incapacitated())
		return

	var/static/list/options = list("True Form" = "clown", "The Feminist" = "sexyclown", "The Madman" = "joker",
								"The Rainbow Color" = "rainbow", "The Durak" = "durak", "The Jester" = "chaos")

	var/choice = show_radial_menu(user,src, clownmask_designs, custom_check = FALSE, radius = 36, require_near = TRUE)

	if(src && choice && !user.incapacitated() && in_range(user,src))
		icon_state = options[choice]
		user.update_inv_wear_mask()
		for(var/X in actions)
			var/datum/action/A = X
			A.UpdateButtons()
		to_chat(user, "<span class='notice'>Your Clown Mask has now morphed into [choice], all praise the Honkmother!</span>")
		return TRUE

/obj/item/clothing/mask/gas/clown_hat_polychromic
	name = "polychromic clown wig and mask"
	desc = "Лицевой наряд настоящего шутника. Клоун будет неполным без парика и маски."
	clothing_flags = ALLOWINTERNALS
	icon_state = "clown"
	item_state = "clown_hat"
	dye_color = "clown"
	w_class = WEIGHT_CLASS_SMALL
	flags_cover = MASKCOVERSEYES
	resistance_flags = FLAMMABLE
	dog_fashion = /datum/dog_fashion/head/clown
	var/list/poly_colors = list("#FF8000", "#FFFFFF", "#FF0000", "#0000FF", "#FFFF00")

/obj/item/clothing/mask/gas/clown_hat_polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 5, names = list("Hair", "Frame", "Mouth", "Eyes", "Markings"))

/obj/item/clothing/mask/gas/clown_hat/sexy
	name = "sexy-clown wig and mask"
	desc = "Женственная клоунская маска для начинающих кроссдрессеров или артисток."
	icon_state = "sexyclown"
	item_state = "sexyclown"
	actions_types = list()

/obj/item/clothing/mask/gas/mime
	name = "mime mask"
	desc = "Традиционная маска мима с жутковатым выражением лица."
	clothing_flags = ALLOWINTERNALS
	icon_state = "mime"
	item_state = "mime"
	w_class = WEIGHT_CLASS_SMALL
	flags_cover = MASKCOVERSEYES
	resistance_flags = FLAMMABLE
	actions_types = list(/datum/action/item_action/adjust)
	var/static/list/mimemask_designs

/obj/item/clothing/mask/gas/mime/Initialize(mapload)
	.=..()
	if(!mimemask_designs)
		mimemask_designs = list(
			"Blanc" = image(icon = src.icon, icon_state = "mime"),
			"Excité" = image(icon = src.icon, icon_state = "sexymime"),
			"Triste" = image(icon = src.icon, icon_state = "sadmime"),
			"Effrayé" = image(icon = src.icon, icon_state = "scaredmime"),
			"Timid Woman" = image(icon = src.icon, icon_state = "timidwoman"),
			"Timid Man" = image(icon = src.icon, icon_state = "timidman")
			)

/obj/item/clothing/mask/gas/mime/ui_action_click(mob/user)
	if(!istype(user) || user.incapacitated())
		return

	var/static/list/options = list("Blanc" = "mime", "Triste" = "sadmime", "Effrayé" = "scaredmime", "Excité" ="sexymime",
	"Timid Woman" = "timidwoman", "Timid Man" = "timidman")

	var/choice = show_radial_menu(user,src, mimemask_designs, custom_check = FALSE, radius = 36, require_near = TRUE)

	if(src && choice && !user.incapacitated() && in_range(user,src))
		icon_state = options[choice]
		user.update_inv_wear_mask()
		for(var/X in actions)
			var/datum/action/A = X
			A.UpdateButtons()
		to_chat(user, "<span class='notice'>Your Mime Mask has now morphed into [choice]!</span>")
		return TRUE

/obj/item/clothing/mask/gas/mime/sexy
	name = "sexy mime mask"
	desc = "Традиционная маска женского мима."
	icon_state = "sexymime"
	item_state = "sexymime"
	actions_types = list()

/obj/item/clothing/mask/gas/timidcostume
	name = "timid woman mask"
	desc = "Большинство людей, которые их носят, на самом деле не такие уж робкие."
	clothing_flags = ALLOWINTERNALS
	icon_state = "timidwoman"
	item_state = "timidwoman"
	flags_cover = MASKCOVERSEYES
	resistance_flags = FLAMMABLE

/obj/item/clothing/mask/gas/timidcostume/man
	name = "timid man mask"
	icon_state = "timidman"
	item_state = "timidman"

/obj/item/clothing/mask/gas/monkeymask
	name = "monkey mask"
	desc = "Маска, используемая при игре в роли обезьяны."
	clothing_flags = ALLOWINTERNALS
	icon_state = "monkeymask"
	item_state = "monkeymask"
	flags_cover = MASKCOVERSEYES
	resistance_flags = FLAMMABLE

/obj/item/clothing/mask/gas/death_commando
	name = "Death Commando Mask"
	icon_state = "death_commando_mask"
	item_state = "death_commando_mask"

/obj/item/clothing/mask/gas/cyborg
	name = "cyborg visor"
	desc = "Бип-буп."
	icon_state = "death"
	resistance_flags = FLAMMABLE

/obj/item/clothing/mask/gas/owl_mask
	name = "owl mask"
	desc = "У-у-ух!"
	icon = 'icons/obj/clothing/masks/animal.dmi'
	icon_state = "owl"
	clothing_flags = ALLOWINTERNALS
	flags_cover = MASKCOVERSEYES
	resistance_flags = FLAMMABLE

/obj/item/clothing/mask/gas/carp
	name = "carp mask"
	desc = "Скрип, скрежет."
	icon_state = "carp_mask"

/obj/item/clothing/mask/gas/tiki_mask
	name = "tiki mask"
	desc = "Жуткая деревянная маска. Удивительно выразительно для плохо вырезанного куска дерева."
	icon_state = "tiki_eyebrow"
	item_state = "tiki_eyebrow"
	icon = 'icons/obj/clothing/masks/tiki.dmi'
	custom_materials = list(/datum/material/wood = MINERAL_MATERIAL_AMOUNT * 1.25)
	resistance_flags = FLAMMABLE
	max_integrity = 100
	actions_types = list(/datum/action/item_action/adjust)
	dog_fashion = null
	unique_reskin = list(
		"Original Tiki" = list(RESKIN_ICON_STATE = "tiki_eyebrow"),
		"Happy Tiki" = list(RESKIN_ICON_STATE = "tiki_happy"),
		"Confused Tiki" = list(RESKIN_ICON_STATE = "tiki_confused"),
		"Angry Tiki" = list(RESKIN_ICON_STATE = "tiki_angry"),
	)

/obj/item/clothing/mask/gas/tiki_mask/yalp_elor
	icon_state = "tiki_yalp"
	item_state = "tiki_yalp"
	unique_reskin = null

/obj/item/clothing/mask/gas/hunter
	name = "bounty hunting mask"
	desc = "Тактическая маска с индивидуальным оформлением и наклейками."
	icon_state = "hunter"
	item_state = "hunter"
	resistance_flags = FIRE_PROOF | ACID_PROOF
	flags_inv = HIDEFACIALHAIR|HIDEFACE|HIDEEYES|HIDEEARS|HIDEHAIR
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/mask/gas/driscoll
	name = "driscoll mask"
	desc = "Отлично подходит для угона поездов. Работает как обычный полнолицевой противогаз, но не скроет вашу личность."
	icon_state = "driscoll_mask"
	flags_inv = HIDEFACIALHAIR
	w_class = WEIGHT_CLASS_NORMAL
	item_state = "driscoll_mask"

/obj/item/clothing/mask/gas/syndicate/blackcool_version
	name = "CFIS Gasmask"
	desc = "Тактический противогаз для сотрудников Службы внешней разведки Каткрина. Компактная маска имеет темное стекло и небольшие фильтры в передней части маски с вентиляцией дыхания."
	icon_state = "syndicate_blackcool"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/mask/gas/syndicate/ranger_gasmask
	name = "Ranger Gasmask"
	desc = "Специализированный противогаз для специальных подразделений полиции. Это достаточно хорошее индивидуальное средство защиты органов дыхания, глаз и лица от токсичных веществ, радиоактивной пыли и продуктов горения."
	icon_state = "ranger_gasmask"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
