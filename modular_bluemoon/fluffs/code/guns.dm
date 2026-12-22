/*
/////////////////////////	ИНФОРМАЦИЯ: /////////////////////////

При добавлении рескина на оружие (или любого предмета, что влияет на геймплей) впишите DONATE_ITEM_TOOLTIP_PARENT(путь) сразу после определения предмета
Пример:

/obj/item/gun/ballistic/automatic/pistol/enforcer/my_reskin
	name = "My personal enforcer"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/my_reskin)

Если предмет из категории HIGHRISK, например мультифазка или антикварка,
	вместо DONATE_ITEM_TOOLTIP_PARENT используйте DONATE_ITEM_TOOLTIP_PARENT_HIGHRISK
*/
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// Обнулять TARGET.VAR обязательно ДО ветки на SOURCE.VAR: у донора деталь может
// отсутствовать (enforcer/nomag -> bwal2572), и тогда старое "qdel без обнуления"
// оставляло у нового ствола ссылку на уже удалённый магазин. Дальше attack_self
// делал ему forceMove ("doMove qdel-нутого /obj/item/ammo_box/magazine/e45") и клал
// мертвеца в руки игроку - раунд 9827: 3 рантайма и hard delete магазина.
#define TRANSFER_ATOM_VAR(SOURCE, TARGET, VAR) \
	qdel(TARGET.VAR); \
	TARGET.VAR = null; \
	if(SOURCE.VAR) { \
		TARGET.VAR = SOURCE.VAR; \
		SOURCE.VAR = null; \
		TARGET.VAR.forceMove(TARGET); \
		TARGET.VAR.update_appearance(); \
	}

/obj/item/modkit
	name = "modkit"
	desc = "Модкит для превращения чего-либо во что-то."
	icon = 'modular_splurt/icons/obj/clothing/reinforcekits.dmi'
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "sec_armor_kit"
	var/product //what it makes
	var/list/fromitem = list() //what it needs

/obj/item/modkit/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	if(!proximity_flag)
		return
	if(istype(target, product))
		to_chat(user,span_warning("[target] is already modified!"))
		return
	if(target.type in fromitem) //makes sure target is the right thing
		var/loc_to_spawn = target.loc || get_turf(target)
		var/atom/movable/result = new product //spawns the product
		user.visible_message(span_warning("[user] modifies [target]!"),span_warning("You modify the [target]!"))
		gun_to_gun_replace(target, result)
		on_item_replace(target, result)
		qdel(target) //Gets rid of the baton
		qdel(src) //gets rid of the kit
		if(ismob(loc_to_spawn))
			var/mob/M = loc_to_spawn
			M.put_in_hands(result)
		else
			result.forceMove(loc_to_spawn)
	else
		to_chat(user, span_warning("You can't modify [target] with this kit!"))

// may be useful for gun/stunbaton/etc modkits
/obj/item/modkit/proc/on_item_replace(obj/old_item, obj/modified_item)
	return

// Прок для корректной замены деталей у оружия, не перезаписывайте его
/obj/item/modkit/proc/gun_to_gun_replace(obj/item/gun/target, obj/item/gun/result)
	SHOULD_CALL_PARENT(TRUE)
	if(!istype(target) || !istype(result))
		return

	//Ствол без пина не стреляет вообще, поэтому свой пин отдаём только на замену:
	//у донора без пина новый ствол оставляет заводской.
	if(target.pin)
		TRANSFER_ATOM_VAR(target, result, pin)
	if(result.pin)
		result.pin.gun = result
	if(istype(target, /obj/item/gun/ballistic) && istype(result, /obj/item/gun/ballistic))
		var/obj/item/gun/ballistic/target_b = target
		var/obj/item/gun/ballistic/result_b = result

		TRANSFER_ATOM_VAR(target_b, result_b, chambered)
		TRANSFER_ATOM_VAR(target_b, result_b, magazine)
		if(result_b.can_bayonet)
			TRANSFER_ATOM_VAR(target_b, result_b, bayonet)
		if(result_b.can_flashlight)
			TRANSFER_ATOM_VAR(target_b, result_b, gun_light)

	result.update_appearance()

#undef TRANSFER_ATOM_VAR
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

/obj/item/modkit/orbital_crossbow
	name = "Orbital Crossbow ModKit"
	desc = "Набор для оформления MCR-01, MCR-01 Disabler или Vanguard MCR-01 Lance в виде большого энергетического арбалета с белым крестом госпитальеров."
	icon = 'modular_bluemoon/icons/obj/guns/gunkit.dmi'
	icon_state = "kitsuitcase"
	fromitem = list(/obj/item/gun/microfusion/mcr01, /obj/item/gun/microfusion/mcr01/disabler, /obj/item/gun/microfusion/mcr01/advanced/vanguard_sniper)

// Меняем только внешний вид, чтобы сохранить тип МКР и установленные модули.
/obj/item/modkit/orbital_crossbow/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	if(!proximity_flag || QDELETED(target))
		return
	if(!(target.type in fromitem))
		to_chat(user, span_warning("Набор подходит только для MCR-01, MCR-01 Disabler и Vanguard MCR-01 Lance."))
		return
	var/obj/item/gun/microfusion/mcr01/rifle = target
	if(rifle.icon_state == "orbital_crossbow")
		to_chat(user, span_warning("Арбалет уже оформлен в стиле госпитальеров."))
		return
	rifle.icon_state = "orbital_crossbow"
	rifle.item_state = rifle.icon_state
	rifle.update_appearance()
	to_chat(user, span_notice("Теперь [rifle] выглядит как энергетический арбалет госпитальеров."))
	qdel(src)

/obj/item/modkit/Kovac_Kit
	name = "Kovac Gun Kit"
	desc = "Модкомплект для превращения Enforcer Gun в пистолет Kovac."
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/steyr
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcerred, /obj/item/gun/ballistic/automatic/pistol/enforcergold)

/obj/item/gun/ballistic/automatic/pistol/enforcer/steyr
	name = "\improper Steyr MWS"
	desc = "Старинный полуавтоматический пистолет, сильно модифицированный оборонной производственной компанией MWS. Благодаря улучшенному боекомплекту и усиленным деталям он прекрасно подходит для решения различных охранных задач. Вы также можете заметить семейный знак Ковача, нарисованный на его рукоятке."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "steyr_m1912"
	can_suppress = TRUE
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/steyr_shoot.ogg'
	pin = /obj/item/firing_pin/alert_level/blue
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/steyr)

/obj/item/modkit/auto9_kit
	name = "Auto 9 Kit"
	desc = "Модкомплект для превращения пистолета WT-550 в пистолет Auto 9."
	product = /obj/item/gun/ballistic/automatic/wt550/auto9
	fromitem = list(/obj/item/gun/ballistic/automatic/wt550)

/obj/item/gun/ballistic/automatic/wt550/auto9
	name = "\improper Auto 9"
	desc = "Приходите спокойно, иначе будут проблемы."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = "auto9"
	item_state = "auto9"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/auto9_shoot.ogg'
	can_suppress = FALSE
	can_bayonet = FALSE
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/wt550/auto9)

/obj/item/gun/ballistic/automatic/wt550/auto9/update_icon_state()
	if(magazine)
		icon_state = "auto9"
	else
		icon_state = "auto9-e"

/obj/item/modkit/at41_kit
	name = "AT-41 Kit"
	desc = "Модкомплект для превращения пушки WT-550 в пушку AT-41."
	product = /obj/item/gun/ballistic/automatic/wt550/at41
	fromitem = list(/obj/item/gun/ballistic/automatic/wt550)

/obj/item/gun/ballistic/automatic/wt550/at41
	name = "\improper AT-41"
	desc = "Старый кусок металла, который работает по принципу - и палка стреляет раз в год"
	icon = 'modular_bluemoon/fluffs/icons/obj/at41.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = "at41"
	item_state = "at41"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/at41_fire.ogg'
	can_suppress = FALSE
	can_bayonet = TRUE
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/wt550/at41)

/obj/item/gun/ballistic/automatic/wt550/at41/update_icon_state()
	icon_state = "at41[magazine ? "-[CEILING(get_ammo(0)/7, 1)*4]" : ""][chambered ? "" : "-e"]"

/obj/item/modkit/wtadler
	name = "WT-550 Adler Kit"
	desc = "Модкомплект для превращения пушки WT-550 в пушку WT-550 Adler."
	product = /obj/item/gun/ballistic/automatic/wt550/wtadler
	fromitem = list(/obj/item/gun/ballistic/automatic/wt550)

/obj/item/gun/ballistic/automatic/wt550/wtadler
	name = "\improper Adler assault rifle"
	desc = "Автомат производства ВПК Адлер. Изготовлено для использования военизированными службами безопасности правоохранительных органов."
	icon = 'modular_bluemoon/fluffs/icons/obj/wtadler.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = "wtadler"
	item_state = "wtadler"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/adlershot.ogg'
	can_suppress = FALSE
	can_bayonet = TRUE
	knife_x_offset = 25
	knife_y_offset = 7
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/wt550/wtadler)

/obj/item/gun/ballistic/automatic/wt550/wtadler/update_icon_state()
	icon_state = "wtadler[magazine ? "-[CEILING(get_ammo(0)/7, 1)*4]" : ""][chambered ? "" : "-e"]"

/obj/item/modkit/a46
	name = "A46 Kit"
	desc = "Модкомплект для превращения пушки WT-550 в пушку A46."
	product = /obj/item/gun/ballistic/automatic/wt550/a46
	fromitem = list(/obj/item/gun/ballistic/automatic/wt550)

/obj/item/gun/ballistic/automatic/wt550/a46
	name = "\improper A46-Cord"
	desc = "Сбалансированная и простая в использовании автоматическая винтовка, сделанная на базе АЕК-971 и хоть придумана она была давно, но не получила такую популярность как её аналог AK-12."
	icon = 'modular_bluemoon/fluffs/icons/obj/a46.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = "a46"
	item_state = "a46"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/a46shot1.ogg'
	pickup_sound = "modular_bluemoon/fluffs/sound/weapon/a46grab.ogg"
	can_suppress = FALSE
	can_bayonet = TRUE
	knife_x_offset = 42
	knife_y_offset = 12
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/wt550/a46)

/obj/item/gun/ballistic/automatic/wt550/a46/update_icon_state()
	icon_state = "a46[magazine ? "-[CEILING(get_ammo(0)/7, 1)*4]" : ""][chambered ? "" : "-e"]"

/obj/item/modkit/ots18
	name = "OTs-18 Kit"
	desc = "Модкомплект для переделки пушки ВТ-550 в пушку ОЦ-18 Гроза."
	product = /obj/item/gun/ballistic/automatic/wt550/ots18
	fromitem = list(/obj/item/gun/ballistic/automatic/wt550)

/obj/item/gun/ballistic/automatic/wt550/ots18
	name = "\improper OTs-18 Groza"
	desc = "Компактный штурмовой стрелково-гранатометный комплекс, сделанный на базе калашникова и переделанный под калибр 4.6x30."
	icon = 'modular_bluemoon/fluffs/icons/obj/groza.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = "groza"
	item_state = "groza"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/groza-shot1.ogg'
	pickup_sound = "modular_bluemoon/fluffs/sound/weapon/groza-grab.ogg"
	can_suppress = FALSE
	can_bayonet = TRUE
	knife_x_offset = 40
	knife_y_offset = 17
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/wt550/ots18)

/obj/item/gun/ballistic/automatic/wt550/ots18/update_icon_state()
	icon_state = "groza[magazine ? "-[CEILING(get_ammo(0)/7, 1)*4]" : ""][chambered ? "" : "-e"]"

/obj/item/modkit/rs9
	name = "RS9 Kit"
	desc = "Модкомплект для превращения пистолета WT-550 в пистолет RS9."
	product = /obj/item/gun/ballistic/automatic/wt550/rs9
	fromitem = list(/obj/item/gun/ballistic/automatic/wt550)

/obj/item/gun/ballistic/automatic/wt550/rs9
	name = "\improper RS9"
	desc = "RS9 — штурмовая винтовка, предназначенная для ведения боя на узких улицах. Он имеет байонетное крепление и относительно легкий. В данной модели используется калибр 4,6х30 мм."
	icon = 'modular_bluemoon/fluffs/icons/obj/acrador_guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = "rs9"
	item_state = "rs9"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/rs9shot.ogg'
	can_suppress = FALSE
	can_bayonet = TRUE
	knife_x_offset = 40
	knife_y_offset = 10
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/wt550/rs9)

/obj/item/gun/ballistic/automatic/wt550/rs9/update_icon_state()
	icon_state = "rs9[magazine ? "-[CEILING(get_ammo(0)/7, 1)*4]" : ""][chambered ? "" : "-e"]"

/obj/item/modkit/m240_kit
	name = "M240 Kit"
	desc = "Модкит для превращения огнемета в М240."
	product = /obj/item/flamethrower/full/tank/m240
	fromitem = list(/obj/item/flamethrower, /obj/item/flamethrower/full, /obj/item/flamethrower/full/tank)

/obj/item/flamethrower/full/tank/m240
	name = "M240 Flamethrower"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "m240"
	item_state = "m240"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	create_with_tank = TRUE
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/flamethrower.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/flamethrower/full/tank/m240)

/obj/item/modkit/old_kit
	name = "H&K Luftkuss Kit"
	desc = "Модкит для превращения гибридного электрошокера в H&K Luftkuss."
	product = /obj/item/gun/energy/e_gun/advtaser/luftkuss
	fromitem = list(/obj/item/gun/energy/e_gun/advtaser)

/obj/item/gun/energy/e_gun/advtaser/luftkuss
	name = "H&K Luftkuss"
	desc = "Модернизированный гибридный электрошокер с несколькими полосками производства оружейной компании SolFed H&K."
	icon_state = "old"
	item_state = "taser"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	ammo_type = list(/obj/item/ammo_casing/energy/disabler/luftkuss, /obj/item/ammo_casing/energy/electrode/security/luftkuss = FALSE)
	ammo_x_offset = 0
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/energy/e_gun/advtaser/luftkuss)

/obj/item/ammo_casing/energy/disabler/luftkuss
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/luftkuss_disabler.ogg'

/obj/item/ammo_casing/energy/electrode/security/luftkuss
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/luftkuss_taser.ogg'

////////////

/obj/item/modkit/dominator_kit
	name = "Dominator Kit"
	desc = "Модкит для превращения гибридного электрошокера в Доминатора."
	product = /obj/item/gun/energy/e_gun/advtaser/dominator
	fromitem = list(/obj/item/gun/energy/e_gun/advtaser)

/obj/item/gun/energy/e_gun/advtaser/dominator
	name = "\improper Dominator"
	icon_state = "dominator"
	item_state = "taser"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	ammo_x_offset = 0
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/energy/e_gun/advtaser/dominator)

/////////////////

/obj/item/modkit/nue_kit
	name = "Araki Nue Kit"
	desc = "Модкит для превращения Инфорсера в Араки Нуэ."
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/nue
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcerred, /obj/item/gun/ballistic/automatic/pistol/enforcergold)

/obj/item/gun/ballistic/automatic/pistol/enforcer/nue
	name = "\improper Araki Arms Nue"
	desc = "Элегантный, надежный и смертоносный полуавтоматический пистолет двойного действия, стреляющий боеприпасами калибра .45 и подходящий для любой руки. Рукоять украшена эргономичной резиной оранжевого цвета с намордником Вульпканина. Это выглядит знакомо."
	icon = 'modular_bluemoon/fluffs/icons/obj/32x36.dmi'
	icon_state = "nue"
	can_suppress = FALSE
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/nue_shoot.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/nue)

//////////////////////////////////////////////////////////////////////////////////////////////////////////////

/obj/item/modkit/malorian_kit
	name = "Malorian Kit"
	desc = "Модкомплект для превращения Инфорсера в Малорианца Араки."
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/malorian
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcerred, /obj/item/gun/ballistic/automatic/pistol/enforcergold)

/obj/item/modkit/malorian_mag_kit
	name = "Malorian Mag Kit"
	desc = "Модкомплект для превращения журнала Enforcer в малорианский журнал."
	product = /obj/item/ammo_box/magazine/e45/malorian
	fromitem = list(/obj/item/ammo_box/magazine/e45, /obj/item/ammo_box/magazine/e45/taser, /obj/item/ammo_box/magazine/e45/lethal, /obj/item/ammo_box/magazine/e45/stun, /obj/item/ammo_box/magazine/e45/hydra)

/obj/item/gun/ballistic/automatic/pistol/enforcer/malorian
	name = "\improper Araki Arms 2563"
	desc = "Единственный в своем роде, уникальный тяжелый пистолет, созданный специально для Вульпбоя Сиро Араки. Изящный, сексуальный, бунтарский. Оснащен интеллектуальной связью, совместим с различными типами боеприпасов, высочайшего качества и невероятной ценности для коллекционера. "
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "arakiarms"
	can_suppress = FALSE
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/nue_shoot.ogg'
	mag_type = /obj/item/ammo_box/magazine/e45/malorian
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/malorian)

/obj/item/ammo_box/magazine/e45/malorian
	name = "Araki Arms magazine"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	//icon_state = "mag"
	desc = "Журнал Araki Arms. Может быть загружен патронами .45."

/obj/item/storage/box/malorian_mag
	name = "Araki Arms magazine box"

/obj/item/storage/box/malorian_mag/PopulateContents()
	new /obj/item/modkit/malorian_mag_kit(src)
	new /obj/item/modkit/malorian_mag_kit(src)
	new /obj/item/modkit/malorian_mag_kit(src)
	new /obj/item/modkit/malorian_mag_kit(src)
	new /obj/item/modkit/malorian_mag_kit(src)
	new /obj/item/modkit/malorian_mag_kit(src)
	new /obj/item/modkit/malorian_mag_kit(src)

/////////////////////////////////////////////////////////////////////////////////////

/obj/item/gun/ballistic/revolver/r45l/rt46
	name = "\improper RT-46 The Tempest"
	desc = "«Буря» принадлежит музею как эталон советского дизайна. Красиво ли смотреть? Нет. Удобен в использовании? Нет. Безопасно? Нет. Но эффективно? Чертовски эффективно."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "rt46"
	item_state = "rt46"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/revolver/r45l/rt46)

/obj/item/modkit/rt46
	name = "RT-46 The Tempest Kit"
	desc = "Модкит для превращения револьвера в РТ-46."
	product = /obj/item/gun/ballistic/revolver/r45l/rt46
	fromitem = list (/obj/item/gun/ballistic/revolver/r45l)

//////////////////// AM4 уже есть в лодауте донатеров. Это лишь его рескин.

/obj/item/gun/ballistic/automatic/AM4B/pchelik
	name = "GFYS"
	desc = "На донк-софт оружии видна гравировка: 'Coopie'. Предназначено для нетравмирующего выкидывания существ из бара и самозащиты от приставал."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "coopie"
	item_state = "arifle-wielded"
	body_state = ""
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/AM4B/pchelik)

/////////////////////////////////////////////////////////////////////////////////////

/obj/item/modkit/stunblade_kit
	name = "Stunblade Kit"
	desc = "Модкомплект для превращения электрошокера в электрошокер."
	product = /obj/item/melee/baton/stunblade
	fromitem = list(/obj/item/melee/baton, /obj/item/melee/baton/loaded)

/obj/item/melee/baton/stunblade
	name = "folding stunblade"
	desc = "Электрошоковый клинок, состоящий из нескольких сегментов, складывается друг в друга, как подзорная труба, поэтому он может полностью поместиться внутри рукоятки. Эта полезность в сочетании с плотным металлом делает его идеальным для защитных маневров."
	item_state = "stunblade"
	icon_state = "stunblade"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	turn_on_sound = 'modular_bluemoon/fluffs/sound/weapon/stunblade.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/baton/stunblade)

/obj/item/melee/baton/stunblade/update_icon_state()
	. = ..()
	item_state = "[initial(item_state)][turned_on ? "_active" : ""]"

/obj/item/melee/baton/stunblade/get_worn_belt_overlay(icon_file)
	return mutable_appearance(icon_file, "-[initial(icon_state)]")

/////////////////////////////////////////////////////////////////////////////////////

/obj/item/modkit/razorsong_kit
	name = "Razorsong MK-III Kit"
	desc = "Модкомплект для превращения электрошокера в Razorsong MK-III."
	product = /obj/item/melee/baton/razorsong
	fromitem = list(/obj/item/melee/baton, /obj/item/melee/baton/loaded)

/obj/item/melee/baton/razorsong
	name = "Razorsong MK-III"
	desc = "Телескопическая катана из вибрирующей стали. Механизм очень простой, но довольно прочный. В производстве было выпущено около 100 экземпляров, поскольку ограниченный материал не позволял изготовить многие из этих видов холодного оружия. Но данный экземпляр — Razorsong MK-III, более самодельная модифицированная версия, предназначенная для работы в Службе безопасности для несмертельного боя на ближней дистанции."
	item_state = "razorsong"
	icon_state = "razorsong"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	turn_on_sound = 'modular_bluemoon/fluffs/sound/weapon/razorsong.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/baton/razorsong)

/obj/item/melee/baton/razorsong/update_icon_state()
	. = ..()
	item_state = "[initial(item_state)][turned_on ? "_active" : ""]"

/////////////////////////////////////////////////////////////////////////////////////

/obj/item/modkit/stunadler_kit
	name = "Adler stunsword Kit"
	desc = "Модкомплект для превращения электрошокера в электрошокер Адлера."
	product = /obj/item/melee/baton/stunadler
	fromitem = list(/obj/item/melee/baton, /obj/item/melee/baton/loaded)

/obj/item/melee/baton/stunadler
	name = "Adler Stunsword"
	desc = "Боевой электрошоковый меч производства ВПК Адлер. Он был создан для быстрой нейтрализации мирного населения и использования войсками миротворцев в деструктивных целях."
	item_state = "stunadler"
	icon_state = "stunadler"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	turn_on_sound = "sparks"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/baton/stunadler)

/obj/item/melee/baton/stunadler/update_icon_state()
	. = ..()
	item_state = "[initial(item_state)][turned_on ? "_active" : ""]"

/////////////////////////////////////////////////////////////////////////////////////

/obj/item/modkit/tonfa_kit
	name = "Ton-Fa Kit"
	desc = "Модкит для превращения электрошокера в тон-Фа."
	product = /obj/item/melee/baton/tonfa
	fromitem = list(/obj/item/melee/baton, /obj/item/melee/baton/loaded)

/obj/item/melee/baton/tonfa
	name = "Stun Ton-Fa"
	desc = "Нелетальная дубинка для подавления живой силы. Разработан во время беспорядков, когда было подтверждено существование рифтеров."
	item_state = "tonfa"
	icon_state = "tonfa"
	icon = 'modular_bluemoon/fluffs/icons/obj/acrador_guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	turn_on_sound = 'modular_bluemoon/fluffs/sound/weapon/tonfa.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/baton/tonfa)

/obj/item/melee/baton/tonfa/update_icon_state()
	. = ..()
	item_state = "[initial(item_state)][turned_on ? "_active" : ""]"

/obj/item/melee/baton/tonfa/get_worn_belt_overlay(icon_file)
	return mutable_appearance(icon_file, "-[initial(icon_state)]")

////////////////////////////////////////////////////////////////////////////////////////

/obj/item/modkit/ntcane_kit
	name = "Harness Armor Kit"
	desc = "Модкомплект для превращения необычной трости в старую роскошную трость."
	product = /obj/item/melee/baton/stunntcane
	fromitem = list(/obj/item/melee/classic_baton/ntcane)

/obj/item/melee/baton/stunntcane
	name = "Old Luxury Cane"
	desc = "На вид потрепанная временем трость которая украшена золотом с не раз отреставрированным деревом и на ручке еле поблескивал алмаз. Такие имеют на некоторых станция Представители НТ как показатель статуса, этот же видимо скорее как память раз уж не заменялся владельцем видимо годами."
	item_state = "cane_nt"
	icon_state = "cane_nt"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	turn_on_sound = 'modular_bluemoon/fluffs/sound/weapon/stunblade.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/baton/stunntcane)

/obj/item/melee/baton/stunntcane/update_icon_state()
	. = ..()
	item_state = "[initial(item_state)][turned_on ? "_active" : ""]"

/obj/item/melee/baton/stunntcane/get_worn_belt_overlay(icon_file)
	return mutable_appearance(icon_file, initial(icon_state))

////////////////////////////////////////////////////////////////////////////////////////

/obj/item/modkit/pf940_kit
	name = "PF940 Kit"
	desc = "Модкит для превращения Enforcer в PF940."
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/pf940
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcerred, /obj/item/gun/ballistic/automatic/pistol/enforcergold)

/obj/item/modkit/pf940_kit_g22
	name = "PF940 G22 Kit"
	desc = "Модкит для превращения G22 в PF940."
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/pf940
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcerred, /obj/item/gun/ballistic/automatic/pistol/enforcergold)

/obj/item/gun/ballistic/automatic/pistol/enforcer/pf940
	name = "\improper PF940"
	desc = "Сильно модифицированный пистолет Glock 21 с некоторыми эргономичными деталями и калибром, преобразованным в .45, что позволяет легко найти патроны на станциях Эдем. Твоя команда распалась, остался только ты. Ты-Тебе просто придется это понять."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "pf940"
	can_suppress = FALSE
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/pf940_shoot.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/pf940)

/obj/item/gun/ballistic/automatic/pistol/g22/pf940
	name = "\improper PF940"
	desc = "Сильно модифицированный пистолет Glock 21 с некоторыми эргономичными деталями и калибром, преобразованным в .45, что позволяет легко найти патроны на станциях Эдем. Твоя команда распалась, остался только ты. Ты-Тебе просто придется это понять."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "pf940"
	can_suppress = FALSE
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/pf940_shoot.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/g22/pf940)

/obj/item/modkit/ks22_kit
	name = "KS-22 Shotgun Kit"
	desc = "Модкомплект для превращения дробовика в КС-22."
	product = /obj/item/gun/ballistic/shotgun/riot/ks_22
	fromitem = list(/obj/item/gun/ballistic/shotgun, /obj/item/gun/ballistic/shotgun/riot, /obj/item/gun/ballistic/shotgun/riot/syndicate)

/obj/item/gun/ballistic/shotgun/riot/ks_22
	name = "\improper KS-22"
	desc = "Карабин Специальный-22М - ружьё с нарезным стволом. Многофункциональное полицейское оружие, предназначенное для пресечения массовых беспорядков, избирательного силового, психического и химического воздействия на правонарушителей."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	//chosen_icon = 'icons/mob/clothing/back.dmi'
	icon_state = "KS-23M"
	fire_sound = 'modular_bluemoon/fluffs/sound/shoot.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/shotgun/riot/ks_22)

/obj/item/gun/ballistic/shotgun/riot/ks_22/update_icon_state()
	. = ..()
	icon_state = "KS-23M[chambered ? "" : "-e"]"

/obj/item/modkit/mossberg_kit
	name = "Mossberg-590A Shotgun Kit"
	desc = "Модкомплект для превращения дробовика в Моссберг-590А."
	product = /obj/item/gun/ballistic/shotgun/riot/mossberg
	fromitem = list(/obj/item/gun/ballistic/shotgun, /obj/item/gun/ballistic/shotgun/riot, /obj/item/gun/ballistic/shotgun/riot/syndicate)

/obj/item/gun/ballistic/shotgun/riot/mossberg
	name = "\improper Mossberg-590A"
	desc = "Карабин Моссберг-590А - ружьё с нарезным стволом. Имеет умную РГБ подсветку, дабы каждый враг понимал, какая участь его сейчас настигнет."
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = "mossberg_n"
	item_state = "mossberg_n"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/pf940_shoot.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/shotgun/riot/mossberg)

/obj/item/gun/ballistic/shotgun/riot/mossberg/update_icon_state()
	var/state = "mossberg_l"
	if(chambered)
		if(istype(chambered, /obj/item/ammo_casing/shotgun/rubbershot) || istype(chambered, /obj/item/ammo_casing/shotgun/beanbag))
			state = "mossberg_n"
		else if(istype(chambered, /obj/item/ammo_casing/shotgun/incendiary))
			state = "mossberg_i"
	icon_state = state
	item_state = state

/obj/item/modkit/g36_kit
	name = "G36 Kit"
	desc = "Модкит для превращения АК-12 в G36."
	product = /obj/item/gun/ballistic/automatic/ak12/g36
	fromitem = list(/obj/item/gun/ballistic/automatic/ak12, /obj/item/gun/ballistic/automatic/ak12/r)

/obj/item/gun/ballistic/automatic/ak12/g36
	name = "\improper G-36"
	desc = "Heckler & Koch Gewehr 36, G36 - семейство стрелкового оружия, разработанное в начале 1990-х немецкой компанией Heckler & Koch, под внутрифирменным обозначением HK 50, для замены хорошо известной автоматической винтовки HK G3."
	icon_state = "G36"
	item_state = "G36"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	mag_type = /obj/item/ammo_box/magazine/ak12/r
	//chosen_icon = 'icons/mob/clothing/back.dmi'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/ak12/g36)

/obj/item/modkit/legax
	name = "Legax Gravpulser Kit"
	desc = "Модифицирует стандартную лазерную винтовку в эксперментальный гравпульсер."
	product = /obj/item/gun/energy/taser/legax
	fromitem = list(/obj/item/gun/energy/laser)

/////////////////////////////////////////////////////////////////////////////////////////////////////////////

/obj/item/modkit/cmg_kit
	name = "Combat MG Kit"
	desc = "Модкит для превращения боевого ножа в боевой пулемет."
	product = /obj/item/kitchen/knife/combat/cmg
	fromitem = list(/obj/item/kitchen/knife/combat)

/obj/item/kitchen/knife/combat/cmg
	name = "Combat MG"
	desc = "Это прямой меч с лезвием из сплава железа и пластали. Его рукоятка покрыта тканью для лучшего захвата и является своего рода полевой модификацией, под ней выгравирована эмблема Рохая. Он не кажется сбалансированным или достаточно острым, но, по крайней мере, может выглядеть стильно."
	item_state = "cmg"
	icon_state = "cmg"
	icon = 'modular_bluemoon/fluffs/icons/obj/cmg.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/back.dmi'

/obj/item/modkit/rs14_kit
	name = "RS14 Kit"
	desc = "Модкит для превращения Rsha12 в RS14."
	product = /obj/item/gun/ballistic/shotgun/automatic/rsh12/rs14
	fromitem = list(/obj/item/gun/ballistic/shotgun/automatic/rsh12)

/obj/item/gun/ballistic/shotgun/automatic/rsh12/rs14
	name = "RS14"
	desc = "Дробовой револьвер. Раньше это было охотничье оружие, но с тех пор оно было принято на вооружение армией Рохай из-за простоты использования, эффективности и дешевизны. В этой модели используется 12 калибр."
	item_state = "rs14"
	icon_state = "rs14"
	icon = 'modular_bluemoon/fluffs/icons/obj/acrador_guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/rs14shot.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/shotgun/automatic/rsh12/rs14)

/obj/item/modkit/rshield_kit
	name = "Telescopic riot shield Kit"
	desc = "Модкит для превращения телескопического щита в телескопический щит Акрадора."
	product = /obj/item/shield/riot/tele/rshield
	fromitem = list(/obj/item/shield/riot/tele)

/obj/item/shield/riot/tele/rshield
	name = "Telescopic riot shield"
	desc = "Щит, используемый для подавления гражданских беспорядков в городах Ирелии. Он прост в использовании и может быть сложен в более компактную форму для переноски."
	icon_state = "rshield0"
	base_icon_state = "rshield"
	icon = 'modular_bluemoon/fluffs/icons/obj/acrador_guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'

/obj/item/modkit/anstrum_kit
	name = "SP 488 Anstrum Kit"
	desc = "Модкит для превращения Enforcer в SP 488 Anstrum."
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/anstrum
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcerred, /obj/item/gun/ballistic/automatic/pistol/enforcergold)

/obj/item/gun/ballistic/automatic/pistol/enforcer/anstrum
	name = "\improper SP 488 Anstrum"
	desc = "Серия полуавтоматических пистолетов, разработанных и изготовленных специально для подразделений правоохранительных органов Рохая и в качестве личного оружия старших офицеров армии. Конструкция старая, но надежная, сочетающая компактность с достаточной боевой мощью для повседневных задач."
	icon = 'modular_bluemoon/fluffs/icons/obj/acrador_guns.dmi'
	icon_state = "anstrum"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/anstrumshot.ogg'
	pin = /obj/item/firing_pin/alert_level/blue
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/anstrum)

////////////////////////////////////////////////////////////////////////////////////////

/obj/item/gun/energy/e_gun/hos/dreadmk3
	name = "\improper Законодатель MK3"
	desc = "Стандартное оружие судей из Мега-Города Солнечной Федерации. Пистолет комплектуется несколькими типами боеприпасов, иногда набор снарядов отличается от стандартного в зависимости от миссии судьи. Оснащён биометрическим датчиком ладони — оружие может применять только судья, а при несанкционированном использовании в рукояти срабатывает взрывное устройство. Этот же пистолет на радость недругов что преступают Закон, со сломанной биометрией ради стандартизации электронных бойков."
	icon = 'modular_bluemoon/fluffs/icons/obj/dreadmk3.dmi'
	icon_state = "dreadmk3"
	item_state = "dreadmk3"
	ammo_type = list(/obj/item/ammo_casing/energy/disabler/dreadmk3, /obj/item/ammo_casing/energy/laser/hos/dreadmk3, /obj/item/ammo_casing/energy/ion/hos/dreadmk3, /obj/item/ammo_casing/energy/electrode/hos/dreadmk3)
	ammo_x_offset = 2
	charge_sections = 3
	flight_x_offset = 21
	flight_y_offset = 14
DONATE_ITEM_TOOLTIP_PARENT_HIGHRISK(/obj/item/gun/energy/e_gun/hos/dreadmk3)

/obj/item/ammo_casing/energy/disabler/dreadmk3

/obj/item/ammo_casing/energy/laser/hos/dreadmk3
	fire_sound = 'sound/weapons/lasgun.ogg'

/obj/item/ammo_casing/energy/ion/hos/dreadmk3

/obj/item/ammo_casing/energy/electrode/hos/dreadmk3

/obj/item/modkit/dreadmk3_kit
	name = "Законодатель MK3 Kit"
	desc = "Модкомплект для превращения многофазного энергетического пистолета в «Законодатель MK3»."
	icon = 'icons/obj/device.dmi'
	icon_state = "modkit"
	product = /obj/item/gun/energy/e_gun/hos/dreadmk3/talking
	fromitem = list(/obj/item/gun/energy/e_gun/hos)
DONATE_ITEM_TOOLTIP_PARENT_HIGHRISK(/obj/item/modkit/dreadmk3_kit)

////////////////////////////////////////////////////////////////////////////////////////
/obj/item/gun/energy/e_gun/institute
	name = "\improper Карабин Института"
	desc = "Институтский лазер — это оружейная система, разработанная Институтом после его изоляции с началом Великой войны. Все синты служащие в качестве солдат, рабочих или охотников, а также человеческие учёные организации, получают пистолет или винтовку собственного дизайна организации, сконструированные Высшими системами и массово производимые на заводе, расположенном в их штаб-квартире. На данный момент такая модель считается устаревшей, Механизмы батареи на ядерной энергии заменены на внутренние, однако она всё еще достойно работает и по сей день."
	icon_state = "institute"
	ammo_type = list(/obj/item/ammo_casing/energy/disabler/institute, /obj/item/ammo_casing/energy/laser/institute)
	ammo_x_offset = 1
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/energy/e_gun/institute)

/obj/item/ammo_casing/energy/disabler/institute
	fire_sound = 'sound/weapons/laserinstitute.ogg'

/obj/item/ammo_casing/energy/laser/institute
	fire_sound = 'sound/weapons/laserinstitute.ogg'

/obj/item/modkit/institute_kit
	name = "Карабин Института Kit"
	desc = "Модкомплект для превращения энергетического пистолета в «Карабин Института»."
	icon = 'icons/obj/device.dmi'
	icon_state = "modkit"
	product = /obj/item/gun/energy/e_gun/institute
	fromitem = list(/obj/item/gun/energy/e_gun)

////////////////////////////////////////////////////////////////////////////////////////

/obj/item/gun/energy/laser/carbine/aer9
	name = "\improper Лазер AER9"
	desc = "В AER9 не использовались передовые довоенные технологии, что значительно повысило её надежность. Эта модель представляет собой обычный твердотельный импульсный лазер, активная среда которого (кристалл), заключена в титановый корпус, что позволяет выдерживать годы воздействия окружающей среды без потери технических характеристик. На данный момент такая модель считается устаревшей, Механизмы батареи на ядерной энергии заменены на внутренние, однако она всё еще достойно работает и по сей день."
	ammo_type = list(/obj/item/ammo_casing/energy/laser/aer9)
	icon_state = "lasernew_alt"
	item_state = "laser_old-wielded"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/energy/laser/carbine/aer9)

/obj/item/ammo_casing/energy/laser/aer9
	fire_sound = 'sound/weapons/aer9_riflelaser.ogg'

/obj/item/modkit/aer9
	name = "Лазер AER9 Kit"
	desc = "Модкомплект для превращения лазерного карабина в «Лазер AER9»."
	icon = 'icons/obj/device.dmi'
	icon_state = "modkit"
	product = /obj/item/gun/energy/laser/carbine/aer9
	fromitem = list(/obj/item/gun/energy/laser/carbine/nopin, /obj/item/gun/energy/laser/carbine)
////////////////////////////////////////////////////////////////////////////////////////
/obj/item/storage/box/old_world_kit
	name = "Old Wolrd Blues Kit"
	desc = "Военный ящик, содержащий полный комплект снаряжения Старого Света."
	icon_state = "ammobox"

/obj/item/storage/box/old_world_kit/PopulateContents()
	new /obj/item/modkit/aer9(src)
	new /obj/item/modkit/institute_kit(src)
	new /obj/item/modkit/t51armor_kit(src)
////////////////////////////////////////////////////////////////////////////////////////

/obj/item/crowbar/large/heavy/hammercrowbar
	name = "Heavy pocket hammer"
	desc = "Мощный молоток, предназначенный для любых условий работы. Чрезвычайно прочный и надежный. Изготовлен из высококачественного черного металла, с прорезиненной силиконовой ручкой."
	item_state = "hammercrowbar"
	icon_state = "hammercrowbar"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	hitsound = "modular_bluemoon/fluffs/sound/weapon/stab_hammer.ogg"

/obj/item/modkit/hammercrowbar_kit
	name = "Heavy pocket hammer Kit"
	desc = "Модкомплект для превращения тяжелого лома в тяжелый карманный молоток."
	product = /obj/item/crowbar/large/heavy/hammercrowbar
	fromitem = list(/obj/item/crowbar/large/heavy)

////////////////////////////////////////////////////////////////////////////////////////

/obj/item/modkit/p320_kit
	name = "Magnetic Pistol p320 Kit"
	desc = "Модкит для превращения Enforcer в Магнитный Пистолет p320."
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/p320
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcerred, /obj/item/gun/ballistic/automatic/pistol/enforcergold)

/obj/item/gun/ballistic/automatic/pistol/enforcer/p320
	name = "\improper P320"
	desc = "P320 — модульный полуавтоматический пистолет. Данная версия пистолета была собрана под .45 калибр."
	icon = 'modular_bluemoon/fluffs/icons/obj/P320.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = "p320"
	item_state = "p320"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/archivo.ogg'
	unique_reskin = list(
		"Black" = list(
			"icon_state" = "p320b",
			"item_state" = "p320b",
			"name" = "Black P320"
		),
		"Millie" = list(
			"icon_state" = "mil",
			"item_state" = "mil",
			"name" = "Millie P320"
		)
	)
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/p320)

/obj/item/modkit/M9tempest_kit
	name = "M-9 Tempest Kit"
	desc = "Модкит для превращения гибридного электрошокера в M-9 Tempest."
	product = /obj/item/gun/energy/e_gun/advtaser/M9tempest
	fromitem = list(/obj/item/gun/energy/e_gun/advtaser)

/obj/item/gun/energy/e_gun/advtaser/M9tempest
	name = "\improper M-9 Tempest"
	icon_state = "M9tempest"
	item_state = "M9tempest"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	ammo_x_offset = 0
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/energy/e_gun/advtaser/M9tempest)

////////////////////////////////////////////////////////////////////////////////////////

/obj/item/modkit/dedication_kit
	name = "Magnetic Pistol Dedication Kit"
	desc = "Модкомплект для превращения Enforcer в магнитный пистолет Decision."
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/dedication
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcerred, /obj/item/gun/ballistic/automatic/pistol/enforcergold)

/obj/item/gun/ballistic/automatic/pistol/enforcer/dedication
	name = "\improper Magnetic Pistol Dedication"
	desc = "Магнитный пистолет, используемый во всех подразделениях вооруженных миротворцев Адлера. Он серийно выпускается Адлерским ВПК и уже вышел на рынок космической торговли. Оно включает в себя ряд преимуществ, например, встроенный в рукоятку идентификатор, который передает остаток боеприпасов на интерфейс шлема или очков, что позволяет лучше контролировать оружие, а также встроенный прицел, который, однако, эффективен только на близких дистанциях. Обычно у него есть значок, соответствующий его воинскому званию, но на этом, похоже, нет никаких опознавательных знаков. Чаще всего потому, что владелец принадлежит к иностранным вооруженным формированиям Адлера, не подконтрольным генеральному управлению корпоративных чиновников. Например, его прикрепляют к высокопоставленному офицеру."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = "dedication"
	item_state = "dedication"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/adlershot.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/dedication)

////////////////////////////////////////////////////////////////////////////////////////

/obj/item/modkit/cleaver_kit
	name = "Light Officer's Cleaver Kit"
	desc = "Модкомплект для превращения Инфорсера в Тесак легкого офицера."
	product = /obj/item/melee/sabre/cleaver
	fromitem = list(/obj/item/melee/sabre)

/obj/item/melee/sabre/cleaver
	name = "\improper Light Officer's Cleaver"
	desc = "Клинок изготовлен из наносплавов, заточен высокоточным лазером, рукоять с обмоткой из специальной синтетической кожи и, конечно же, гравировка на клинке, соответствующая персональному идентификационному коду. Это оружие состава корпоративных чиновников и высокопоставленных военных Адлера, чтобы его заслужить, каждый офицер должен пройти долгий путь в иерархии или заслужить высокое доверие со стороны высших чинов Адлера. Таких мечей выпущено всего 10 000 штук."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = "cleaver"
	item_state = "cleaver"

/obj/item/melee/sabre/cleaver/get_belt_overlay()
	if(istype(loc, /obj/item/storage/belt/scabbard))
		return mutable_appearance('icons/obj/clothing/belt_overlays.dmi', "cleaver")
	return ..()

////////////////////////////////////////////////////////////////////////////////////////

/obj/item/gun/energy/e_gun/hos/Anabel
	name = "\improper Anabel"
	desc = "Это дорогая современная версия старинного лазерного пистолета. Это ружье имеет несколько уникальных режимов огня, но не имеет возможности перезарядки с течением времени в обмен на встроенную усовершенствованную ЭМИ-защиту огнестрельного оружия. <span class='boldnotice'>Щелкните правой кнопкой мыши в боевом режиме или воспользуйтесь меню действий, чтобы произвести выстрел электрошокером с перезарядкой.</span>"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "Anabel"
	ammo_x_offset = 0
DONATE_ITEM_TOOLTIP_PARENT_HIGHRISK(/obj/item/gun/energy/e_gun/hos/Anabel)

/obj/item/ammo_casing/energy/laser/lightliz
	projectile_type = /obj/item/projectile/beam/laser/heavylaser
	e_cost = 300
	select_name = "kill"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/Anabel_shot.ogg'

/obj/item/modkit/Anabel_kit
	name = "Anabel Kit"
	desc = "Модкомплект для превращения миниатюрного энергетического пистолета в Анабель."
	product = /obj/item/gun/energy/e_gun/hos/Anabel
	fromitem = list(/obj/item/gun/energy/e_gun/mini)

////////////////////////////////////////////////////////////////////////////////////////

/obj/item/gun/ballistic/revolver/detective/rsh_future
	name = "RSH-Future"
	desc = "Необычный револьвер, явно сделанный на заказ, RuSH to the Future! Легкий корпус изготовлен из материалов, которые не только облегчают обращение, но и поглощают звук выстрела, обеспечивая дальнейшее использование 38-го калибра."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "rsh_future"
	item_state = "rsh_future"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/rshfuture_shot.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/revolver/detective/rsh_future)

/obj/item/modkit/rsh_future
	name = "Special .38 Mars Kit"
	desc = "Модкит для превращения .38 Mars Special в RSH-Future."
	icon = 'modular_bluemoon/icons/obj/guns/gunkit.dmi'
	icon_state = "kitsuitcase"
	product = /obj/item/gun/ballistic/revolver/detective/rsh_future
	fromitem = list (/obj/item/gun/ballistic/revolver/detective)

///////////////////////////////////////////////

/obj/item/gun/ballistic/automatic/wt550/stg56
	name = "\improper StG-56"
	desc = "Воссоздан по старым чертежам с использованием новейших материалов и щепотки технологий. Эта винтовка еще хорошо прослужит всю свою жизнь."
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = "stg56"
	item_state = "stg56"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/stg56_shoot.ogg'
	can_bayonet = FALSE
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/wt550/stg56)

/obj/item/gun/ballistic/automatic/wt550/stg56/update_icon_state()
	icon_state = "stg56[magazine ? "" : "-e"]"

/obj/item/modkit/stg56
	name = "\improper StG-56 Kit"
	desc = "Модкомплект для превращения WT-550 в Sturmgewehr-56."
	product = /obj/item/gun/ballistic/automatic/wt550/stg56
	fromitem = list(/obj/item/gun/ballistic/automatic/wt550)

///////////////////////////////////////////////

/obj/item/modkit/nebular_kit
	name = "Nebular Gun Kit"
	desc = "Модкомплект для превращения Enforcer Gun в Nebular .75 (M. P-45)."
	icon_state = "enforcer_kit"
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/nebular
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcerred, /obj/item/gun/ballistic/automatic/pistol/enforcergold)

/obj/item/gun/ballistic/automatic/pistol/enforcer/nebular
	name = "\improper Nebular .75 (M. P-45)"
	desc = "Оригинальный пистолет - это главный символ флота-государства \"Небулы\" - настоящая ручная ракетная установка под управляемые реактивные снаряды в скромном корпусе пистолета. Штатно, оснащается отличными мозгами - системой связи с оператором, корректировщиком огня, системой автонаведения, системой управления снарядами и шедевральной системой защиты от неавторизованого использования.\nЭтот же вариант - не только электронный кастрат не имеющий обязательных модулей, но ещё и конструктивно ближе к бревну, чем к оригиналу. Он - хоть и качественно, но все же сильно переделанный образец оружия, в обычный пистолет .45 калибра. На месте стандартно устанавливающейся электроники зияет дыра, а сбоку на стволе красуется унижительная надпись \"в ПАКТ\"."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "nebular-9"
	unique_reskin = null
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	item_state = "nebular-9"
	can_flashlight = FALSE
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/Nebular-shot.ogg'
	load_sound = 'modular_bluemoon/fluffs/sound/weapon/Nebular-magazine-in.ogg'
	load_empty_sound = 'modular_bluemoon/fluffs/sound/weapon/Nebular-magazine-in.ogg'
	eject_sound = 'modular_bluemoon/fluffs/sound/weapon/Nebular-magazine-out.ogg'
	eject_empty_sound = 'modular_bluemoon/fluffs/sound/weapon/Nebular-magazine-out.ogg'
	lock_back_sound = 'modular_bluemoon/fluffs/sound/weapon/Nebular-rack.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/nebular)

/obj/item/gun/ballistic/automatic/pistol/enforcer/nebular/get_worn_belt_overlay(icon_file)
	return null

/obj/item/gun/ballistic/automatic/pistol/enforcer/nebular/update_overlays()
	. = ..()
	. += "Nebular-9-ammo-base"

	if(!magazine || !magazine.max_ammo)
		. += "Nebular-9-ammo-0"
		return
	var/total = magazine.stored_ammo.len + (chambered && chambered.BB ? 1 : 0)
	var/fill_level = round(total / magazine.max_ammo * 7)
	. += "Nebular-9-ammo-[fill_level]"

/obj/item/modkit/p226_syndicate
	name = "P226 'Syndicate' Kit"
	desc = "Модкомплект для превращения Enforcer Gun в P226 «Syndicate»."
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/p226_syndicate
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcerred, /obj/item/gun/ballistic/automatic/pistol/enforcergold)

/obj/item/gun/ballistic/automatic/pistol/enforcer/p226_syndicate
	name = "\improper P226 'Syndicate'"
	desc = "Наградной пистолет модели P226 красного цвета. На верхней части рукоятки присутствует выбитый символ Триглава Синдиката с черной 'S' на кроваво-красном фоне. Кожух ствола переливается кроваво-медным отблеском на свете. Бок рукоятки украшен золотистыми буквами 'ЗА ОТЛИЧНУЮ СЛУЖБУ'."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "p_226_syndicate"
	item_state = "p_226_syndicate"
	unique_reskin = null
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/p226_syndicate)

/obj/item/gun/ballistic/automatic/pistol/enforcer/p226_syndicate/get_worn_belt_overlay(icon_file)
	return null

/obj/item/modkit/nebular_t_kit
	name = "Nebular-T Kit"
	desc = "Модкит для превращения гибридного электрошокера в Nebular-T."
	icon_state = "taser_kit"
	product = /obj/item/gun/energy/e_gun/advtaser/nebular_t
	fromitem = list(/obj/item/gun/energy/e_gun/advtaser)

/obj/item/gun/energy/e_gun/advtaser/nebular_t
	name = "\improper Nebular-T"
	desc = "Нелетальная версия и далёкий сородич обычного Небулара-9, использующийся в специальных и диверсионных операциях, благодаря своей исключительной мощности способен повалить человека на пол за одно попадание даже через толстую броню с расстояния до ста метров, все из за использования заряженных пучков энергии. В случае поставляемого на ПАКТ варианта - он значительно ослаблен, взамен имеет куда больше зарядов, что позволяет его относительно эффективно использовать в СБ, полностью исключая травмы от применения, что выгодно отличает его от штатной модели."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = "nebular-t"
	item_state = "Nebular-9"
	can_flashlight = FALSE
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/energy/e_gun/advtaser/nebular_t)

/obj/item/gun/energy/e_gun/advtaser/nebular_t/get_worn_belt_overlay(icon_file)
	return null

/obj/item/gun/energy/e_gun/advtaser/nebular_t/update_icon_state()
	if(!cell || !cell.maxcharge)
		icon_state = "nebular-t-e"
		return

	var/charge_percent = cell.charge / cell.maxcharge
	if(charge_percent <= 0.1)
		icon_state = "nebular-t-e"
	else
		icon_state = initial(icon_state)

/obj/item/gun/energy/e_gun/advtaser/nebular_t/update_overlays()
	. = ..()
	. += "nebular-t-base"

	if(!cell || !cell.maxcharge)
		. += "nebular-t-0"
		return

	var/charge_percent = cell.charge / cell.maxcharge
	if(charge_percent>0.3 && charge_percent<=0.6)
		. += "nebular-t-2"
	else if(charge_percent>0.1 && charge_percent<=0.3)
		. += "nebular-t-1"
	else if(charge_percent<=0.1)
		. += "nebular-t-0"

/obj/item/modkit/supernova_kit
	name = "Supernova Kit"
	desc = "Модкит для превращения боевого дробовика в Supernova."
	icon_state = "combat-shotgun_kit"
	product = /obj/item/gun/ballistic/shotgun/automatic/combat/supernova
	fromitem = list(/obj/item/gun/ballistic/shotgun/automatic/combat)

/obj/item/gun/ballistic/shotgun/automatic/combat/supernova
	name = "\improper Supernova"
	desc = "Помповый дробовик специального назначения, используемый на общих основаниях силами правопорядка некоторых технически-развитых миров и самими обитателями Небулы. Благодаря номенклатуре боеприпасов, способен исполнять почти любую задачу - от подавления беспорядков до использования в некоторых около-военных операциях и охранения объектов. Распространён слабо, ввиду того что его исполнение не выдерживает никакой критики в плане сохранения боевых характеристик вне близких к стерильным условий, так как используется в основном в космическом пространстве. Данная версия - ещё и кастрат, с уменьшенным магазином и урезанной скорострельностью, для предотвращения \"перегибов\" на местах"
	unique_reskin = list()
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "supernova"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/back.dmi'
	item_state = "supernova"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/shotgun/automatic/combat/supernova)

/obj/item/gun/ballistic/shotgun/automatic/combat/supernova/update_icon_state()
	var/ammo = magazine ? magazine.ammo_count() : 0
	var/folded = stock ? "" : "-folded"
	if(ammo <= 0)
		icon_state = "supernova-e[folded]"
	else
		icon_state = "supernova[folded]"

/obj/item/gun/ballistic/shotgun/automatic/combat/supernova/update_overlays()
	. = ..()
	// Патрон в патроннике
	if(chambered && chambered.BB)
		. += "supernova-loaded"
	else
		. += "supernova-not-loaded"
	// Индикатор боезапаса: подложка + уровень (0..5)
	var/ammo = magazine ? magazine.ammo_count() : 0
	. += "supernova-base"
	if(ammo<6)
		. += "supernova-[ammo]"

/obj/item/modkit/pulsar_knife_kit
	name = "Kasari ritual knife Kit"
	desc = "Модкит для превращения боевого ножа в ритуальный нож касари."
	icon_state = "kasari-knife_kit"
	product = /obj/item/kitchen/knife/combat/pulsar
	fromitem = list(/obj/item/kitchen/knife/combat)

/obj/item/kitchen/knife/combat/pulsar
	name = "Kasari ritual knife"
	desc = "Общее название для ритуальных клинков расы Касари, использующихся в некоторых \"особых\" случаях, в первую очередь в поединках и казнях. По понятным причинам выполнен всего в паре-сотне образцов, уникальных для каждого из кораблей-колоний. Удивительно, что его вовсе занесло на станцию"
	item_state = "pulsar"
	icon_state = "pulsar"
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'

/obj/item/modkit/casull_kit
	name = "Casull Gun Kit"
	desc = "Модкомплект для превращения Enforcer Gun в Casull."
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/casull
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcerred, /obj/item/gun/ballistic/automatic/pistol/enforcergold)

/obj/item/gun/ballistic/automatic/pistol/enforcer/casull
	name = "\improper Casull"
	desc = "Касулл - полуавтоматический пистолет из серебра с деревянной рукоятью, затвор сделан из золота, также на нём выгравирована надпись \"454 Casull\". С противоположной стороны выгравирована надпись \"Hellsing ARMS .454 Casull Auto\". Длина - 39 см, масса незаряженного пистолета - 6кг, заряжается пулями .454 Casull, давших пистолету его имя."
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "casul"
	unique_reskin = null
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	item_state = "casul"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/casull)

/obj/item/gun/ballistic/automatic/pistol/enforcer/casull/update_icon_state()
	icon_state = "[initial(icon_state)][chambered ? "" : "-e"][suppressed ? "-suppressed" : ""][magazine && istype(magazine, /obj/item/ammo_box/magazine/e45/e45_extended) ? "-expended" : ""]"

///////////////////////////////////////////////

/obj/item/modkit/bwal_special_kit
	name = "B-Wal-Special kit"
	desc = "Модкит для превращения B-Wal-2572 в B-Wal-Special."
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/bwal_special
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcerred, /obj/item/gun/ballistic/automatic/pistol/enforcergold, /obj/item/gun/ballistic/automatic/pistol/enforcer/bwal2572)

/obj/item/gun/ballistic/automatic/pistol/enforcer/bwal_special
	name = "\improper B-Wal-Special"
	desc = "Уникальный образец усовершенствованного пистолета, используемого регулярной армией Каткрина. Судя по внешнему виду, он принадлежит человеку высокого ранга."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "bwal_spec"
	fire_sound = 'modular_bluemoon/fluffs/code/modules/catcrin/sounds/weapons/bwalshot.ogg'
	unique_reskin = null
	obj_flags = NONE
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/bwal_special)

/obj/item/modkit/captain_rifle_kit
	name = "Antique Laser Rifle kit"
	desc = "Модкомплект для превращения старинной лазерной пушки в старинную лазерную винтовку."
	product = /obj/item/gun/energy/laser/captain/rifle
	fromitem = list(/obj/item/gun/energy/laser/captain)

/obj/item/gun/energy/laser/captain/rifle
	name = "Antique Laser Rifle"
	desc = "Уникальный капитанский лазер, изготовленный на заказ. Он изготовлен из сплава титана и золота с никелевым покрытием. Рукоятка изготовлена ​​из твердого углеродного волокна, обработанного слоем кевлара. Верхний слой рукоятки покрыт черным деревом Trixan, что делает ее еще более премиальной. Это кажется невероятно дорогим."
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "captain_rifle"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	item_state = "captain_rifle"
	fire_sound = 'modular_bluemoon/fluffs/code/modules/catcrin/sounds/weapons/Karabiner-M13/LaserOni.ogg'
	unique_reskin = null
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/back.dmi'
	alternate_worn_layer = SUIT_STORE_LAYER
DONATE_ITEM_TOOLTIP_PARENT_HIGHRISK(/obj/item/gun/energy/laser/captain/rifle)

/obj/item/gun/energy/laser/captain/rifle/amogus
	name = "Fancy Laser Rifle"
	desc = "Дорогой на вид лазер, изготовленный на заказ. На ощупь: дорогие полимеры в сочетании с деревом, покрытые лаком на рукоятке."
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "captain_rifle_s"

/obj/item/gun/energy/laser/captain/rifle/amogus/update_overlays()
	. = ..()
	if(!automatic_charge_overlays)
		return
	var/ratio = get_charge_ratio()
	var/state = "captain_rifle"
	if(ratio == 0)
		state += "_empty"
	else
		state += "_charge[ratio]"
	. += mutable_appearance(icon, state)

/obj/item/modkit/fancy_rifle_kit
	name = "Fancy Laser Rifle kit"
	desc = "Модкомплект для превращения старинного лазерного пистолета в модную лазерную винтовку."
	product = /obj/item/gun/energy/laser/captain/rifle/amogus
	fromitem = list(/obj/item/gun/energy/laser/captain)

///////////////////////////////////////////////

/obj/item/modkit/mpl21
	name = "MPL-21 Kit"
	desc = "Комплект модификаций для превращения тилиевого лазкарбина в модальный персональный лазер."
	icon = 'modular_bluemoon/icons/obj/guns/gunkit.dmi'
	icon_state = "kitsuitcase"
	product = /obj/item/gun/ballistic/automatic/laser/lasgun/mpl_21
	fromitem = list(/obj/item/gun/ballistic/automatic/laser/lasgun)

/obj/item/modkit/mpl21/on_item_replace(obj/old_item, obj/item/gun/ballistic/automatic/laser/lasgun/mpl_21/modified_item)
	if(!istype(modified_item))
		return
	if(modified_item.replace_mag_to_custom())
		modified_item.update_icon()

/obj/item/gun/ballistic/automatic/laser/lasgun/mpl_21
	name = "MPL-21"
	desc = "Модульный персональный лазер — эргономичная система прямого нагрева с плоскими коробчатыми магазинами, снаряжёнными предварительно заряженными энергетическими патронами."
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "mpl_21"
	item_state = "mpl_21"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/mpl21_shot.ogg'
	base_pixel_x = -8
	var/const/custom_mag_type = /obj/item/ammo_box/magazine/recharge/lasgun/mpl_21
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/laser/lasgun/mpl_21)

/obj/item/gun/ballistic/automatic/laser/lasgun/mpl_21/Initialize(mapload)
	. = ..()
	if(replace_mag_to_custom())
		update_icon()

/obj/item/gun/ballistic/automatic/laser/lasgun/mpl_21/update_icon_state()
	icon_state = initial(icon_state)
	item_state = initial(item_state)
	if(chambered || magazine)
		item_state += "-mag"
		if(!chambered)
			item_state += "-empty"

/obj/item/gun/ballistic/automatic/laser/lasgun/mpl_21/update_overlays()
	. = ..()
	if(magazine)
		. += "[initial(icon_state)]-mag"
	if(chambered)
		. += "[initial(icon_state)]-charge"

/obj/item/gun/ballistic/automatic/laser/lasgun/mpl_21/insert_mag(obj/item/ammo_box/magazine/AM, mob/user)
	. = ..()
	replace_mag_to_custom()

/obj/item/gun/ballistic/automatic/laser/lasgun/mpl_21/proc/replace_mag_to_custom()
	if(magazine && !(istype(magazine, custom_mag_type)))
		var/obj/item/ammo_box/magazine/oldmag = magazine
		magazine = new custom_mag_type(src)
		QDEL_LIST(magazine.stored_ammo)
		magazine.stored_ammo = oldmag.stored_ammo
		for(var/atom/movable/A in oldmag.stored_ammo)
			A.forceMove(magazine)
		oldmag.stored_ammo = list()
		qdel(oldmag)
		magazine.update_icon()
		return TRUE

/obj/item/ammo_box/magazine/recharge/lasgun/mpl_21
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "mpl_21_mag"

/obj/item/ammo_box/magazine/recharge/lasgun/mpl_21/update_icon_state()
	icon_state = initial(icon_state)
	if(!stored_ammo.len)
		icon_state += "-empty"

///////////////////////////////////////////////

/obj/item/modkit/lcr29
	name = "LCR-29 Kit"
	desc = "Модкомплект для превращения лазерной пушки в боевую лазерную винтовку."
	icon = 'modular_bluemoon/icons/obj/guns/gunkit.dmi'
	icon_state = "kitsuitcase"
	product = /obj/item/gun/energy/laser/lcr_29
	fromitem = list(/obj/item/gun/energy/laser)

/obj/item/gun/energy/laser/lcr_29
	name = "LCR-29"
	desc = "Лазерная боевая винтовка с несъемным аккумулятором и одним убойным режимом, зарядка которой возможна только от внешнего источника через зарядный порт."
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "lcr_29"
	item_state = null
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	ammo_type = list(/obj/item/ammo_casing/energy/lasergun/lcr_29)
	base_pixel_x = -8
	charge_sections = 2
	shaded_charge = TRUE
	modifystate = FALSE
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/energy/laser/lcr_29)

/obj/item/ammo_casing/energy/lasergun/lcr_29
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/lcr29_shot.ogg'

///////////////////////////////////////////////

/obj/item/modkit/m3predator
	name = "M-3 Predator Kit"
	desc = "Модкит для превращения гибридного электрошокера в М-3 Хищник."
	icon = 'modular_bluemoon/icons/obj/guns/gunkit.dmi'
	icon_state = "kitsuitcase"
	product = /obj/item/gun/energy/e_gun/advtaser/m3_predator
	fromitem = list(/obj/item/gun/energy/e_gun/advtaser)

/obj/item/gun/energy/e_gun/advtaser/m3_predator
	name = "M-3 Predator"
	desc = "Надежный, точный и простой в обращении. \"Predator\" продается компанией Elanus Risk Control Services как эффективное и относительно недорогое оружие из другой галактики. Хотя военные его приобретают редко из-за его ограниченной эффективности против кинетических барьеров."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "m3_predator"
	item_state = null
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	charge_sections = 2
	shaded_charge = TRUE
	modifystate = FALSE
	ammo_type = list(/obj/item/ammo_casing/energy/disabler/m3_predator, /obj/item/ammo_casing/energy/electrode/security/m3_predator = FALSE)
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/energy/e_gun/advtaser/m3_predator)

/obj/item/ammo_casing/energy/disabler/m3_predator
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/m3_predator_disabler.ogg'

/obj/item/ammo_casing/energy/electrode/security/m3_predator
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/m3_predator_taser.ogg'

///////////////////////////////////////////////

/obj/item/gun/ballistic/automatic/pistol/g22/anomalist
	name = "\improper Gelriter-22 M-1"
	desc = "Прототип пистолета-пулемета армии Каткрина. Выглядит как будто только что с завода, ни одной царапины. Несмотря на свои габариты, он легкий благодаря корпусу из эпоксидной смолы в сочетании с металлическими элементами. Оснащен дополнительными рукоятками и голографическими прицелами. Справа изображение: рука тянется из тьмы к свету."
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/back.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/SAR_Shot.ogg'
	pickup_sound = 'modular_bluemoon/fluffs/sound/weapon/SAR_draw.ogg'
	alternate_worn_layer = SUIT_STORE_LAYER
	icon_state = "SAR-Bolt"
	item_state = "SAR-Bolt"
	load_sound = 'modular_bluemoon/fluffs/sound/weapon/SAR_reload.ogg'
	load_empty_sound = 'modular_bluemoon/fluffs/sound/weapon/SAR_reload.ogg'
	lock_back_sound = 'modular_bluemoon/fluffs/sound/weapon/SAR_Bolt.ogg'
	eject_sound = 'modular_bluemoon/fluffs/sound/weapon/SAR_unload.ogg'
	eject_empty_sound = 'modular_bluemoon/fluffs/sound/weapon/SAR_unload.ogg'
	unlock_sound = 'modular_bluemoon/fluffs/sound/weapon/SAR_Bolt_unlock.ogg'
	flight_x_offset = 32
	flight_y_offset = 14
DONATE_ITEM_TOOLTIP_PARENT_HIGHRISK(/obj/item/gun/ballistic/automatic/pistol/g22/anomalist)

/obj/item/gun/ballistic/automatic/pistol/g22/anomalist/update_icon_state()
	icon_state = "[initial(icon_state)][chambered ? "" : "-a"]"

/obj/item/gun/ballistic/automatic/pistol/g22/anomalist/update_overlays()
	. = ..()
	if(magazine)
		. += "SAR-Mag"

/obj/item/modkit/Gelriter_22
	name = "Gelriter-22 kit"
	desc = "Модкит для превращения G-22 M.1 в Gelriter-22 M-1."
	product = /obj/item/gun/ballistic/automatic/pistol/g22/anomalist
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/g22)

#define CZ75_COMMON \
	desc = "Модель, наиболее часто используемая при скрытных убийствах, изготовлена из легкого сплава. Из-за частого использования рукоятка поцарапана, а под спусковым крючком видна буква «S»."; \
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'; \
	icon_state = "cz_75"; \
	item_state = "cz_75"; \
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'; \
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'; \
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/cz_75_shoot.ogg'; \
	base_pixel_y = -4

#define CZ75_PROCS(path) \
	##path/get_gunlight_overlay() { \
		if(!gun_light) \
			return; \
		var/mutable_appearance/flashlight_overlay = mutable_appearance(icon, "[initial(icon_state)]-flashlight[gun_light.on ? "-on" : ""]"); \
		if(!chambered) \
			flashlight_overlay.pixel_x++; \
		return flashlight_overlay; \
	} \
\
	##path/update_icon_state() { \
		icon_state = "[current_skin ? unique_reskin[current_skin]["icon_state"] : initial(icon_state)][chambered ? "" : "-e"][suppressed ? "-suppressed" : ""][magazine && istype(magazine, /obj/item/ammo_box/magazine/e45/e45_drum) ? "-drum" : ""]"; \
	}

/obj/item/modkit/cz_75
	name = "CZ-75 kit"
	desc = "Модкит для создания Mk. 58 Enforcer в пистолет CZ-75."
	icon = 'modular_bluemoon/icons/obj/guns/gunkit.dmi'
	icon_state = "kitsuitcase"
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/cz_75
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcergold, /obj/item/gun/ballistic/automatic/pistol/enforcerred)

/obj/item/modkit/cz_75/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	if(istype(target, /obj/item/gun/ballistic/automatic/pistol/enforcerred))
		product = /obj/item/gun/ballistic/automatic/pistol/enforcerred/cz_75_auto
	else
		product = /obj/item/gun/ballistic/automatic/pistol/enforcer/cz_75
	return ..()

/obj/item/gun/ballistic/automatic/pistol/enforcer/cz_75
	CZ75_COMMON
	name = "\improper CZ-75"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/cz_75)
CZ75_PROCS(/obj/item/gun/ballistic/automatic/pistol/enforcer/cz_75)

/obj/item/gun/ballistic/automatic/pistol/enforcerred/cz_75_auto
	CZ75_COMMON
	name = "\improper CZ-75 Auto"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcerred/cz_75_auto)
CZ75_PROCS(/obj/item/gun/ballistic/automatic/pistol/enforcerred/cz_75_auto)

#undef CZ75_COMMON
#undef CZ75_PROCS

/obj/item/modkit/quasar_kit
	name = "Quasar Kit"
	desc = "Модкомплект для превращения усовершенствованной энергетической пушки в Квазар."
	product = /obj/item/gun/energy/e_gun/nuclear/quasar
	icon_state = "advanced-energy-gun_kit"
	fromitem = list(/obj/item/gun/energy/e_gun/nuclear)

/obj/item/gun/energy/e_gun/nuclear/quasar
	name = "\improper Quasar"
	desc = "Продвинутая лазерная установка с микрореакторной батареей внутри. Удивительно надёжна в роли лазерной указки, и куда менее применима в бою из за низкого урона. Тем не менее, пользуется спросом ввиду простоты применения и буквально бесплатной эксплуатации, не требующей каких либо вложений."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	icon_state = "quasar"
	item_state = "quasar"
	can_flashlight = FALSE
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/energy/e_gun/nuclear/quasar)

/obj/item/gun/energy/e_gun/nuclear/quasar/update_overlays()
	..()
	. = list()
	if(!cell || cell.charge <= 0 || !cell.maxcharge)
		. += "quasar-0"
		return
	var/ratio = CEILING((cell.charge / cell.maxcharge) * 8, 1)
	if(istype(ammo_type[current_firemode_index], /obj/item/ammo_casing/energy/laser))
		. += "quasar-lethal-mode-base"
	else
		. += "quasar-non-lethal-mode-base"
	if(ratio < 8)
		. += "quasar-[ratio]"

/obj/item/modkit/comet_kit
	name = "Comet Kit"
	desc = "Модкит для превращения WT-550 PDW в Comet."
	icon_state = "sec-pdw_kit"
	product = /obj/item/gun/ballistic/automatic/wt550/comet
	fromitem = list(/obj/item/gun/ballistic/automatic/wt550)

/obj/item/gun/ballistic/automatic/wt550/comet
	name = "\improper Comet"
	desc = "Следствие желания поиграть в тактикульность во всей своей красе - один из тех образцов оружия, что способны одним своим видом внушить веру в собственную исключительность. Данный образец очевидно же, заметно изменён - на фоне превосходного исполнения невооружённым взглядом видна работа гаражного мастера, что сменил боеприпас, которым питается оружие - все ради совместимости с патронами ПАКТа."
	unique_reskin = list()
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "comet"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/back.dmi'
	item_state = "comet"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/wt550/comet)

/obj/item/gun/ballistic/automatic/wt550/comet/update_icon_state()
	if(!magazine || magazine.ammo_count() <= 0)
		icon_state = "comet-e"
	else
		icon_state = "comet"

/obj/item/gun/ballistic/automatic/wt550/comet/update_overlays()
	. = ..()
	. += "comet-base"
	if(!magazine || !magazine.max_ammo)
		. += "comet-0"
		return
	var/total = magazine.stored_ammo.len + (chambered && chambered.BB ? 1 : 0)
	var/fill_level = round(total / magazine.max_ammo * 8)
	if(fill_level < 8)  // при полном (8/8) — только base, без доп. оверлея
		. += "comet-[fill_level]"

/obj/item/modkit/neutron_kit
	name = "Neutron Kit"
	desc = "Модкит для превращения рентгеновской лазерной пушки в Нейтрон."
	icon_state = "xray-gun_kit"
	product = /obj/item/gun/energy/xray/neutron
	fromitem = list(/obj/item/gun/energy/xray)

/obj/item/gun/energy/xray/neutron
	name = "\improper Neutron"
	desc = "Ученый внутри вас не может нарадоваться, это оружие - настоящее изнасилование идеи о мирном применении рентгеновского излучения. Концентрированные пучки испускаемые этой бандурой способны выжигать даже металл, единственное что омрачает - ограничение конструкции, не дающее возможности использовать этого кастрата что бы аннигилировать надоедливого клоуна за один выстрел до состояния бесформенной массы."
	unique_reskin = list()
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "neutron"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/back.dmi'
	item_state = "neutron"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/energy/xray/neutron)

/obj/item/gun/energy/xray/neutron/update_icon_state()
	if(!cell || cell.charge <= 0)
		icon_state = "neutron-e"
	else
		icon_state = "neutron"

/obj/item/gun/energy/xray/neutron/update_overlays()
	. = ..()                         // обязательно — must_call_parent
	. += "neutron-base"
	if(!cell || cell.charge <= 0 || !cell.maxcharge)
		. += "neutron-0"
		return
	var/charge_percent = cell.charge / cell.maxcharge
	if(charge_percent < 0.6 && charge_percent>= 0.3)
		. += "neutron-2"
	else if(charge_percent<0.3 && charge_percent>=0.1)
		. += "neutron-1"
	else if(charge_percent<0.1)
		. += "neutron-0"

/obj/item/modkit/spectral_kit
	name = "Spectral Kit"
	desc = "Модкит для превращения температурной пушки в Spectral."
	icon_state = "thermal-gun_kit"
	product = /obj/item/gun/energy/temperature/spectral
	fromitem = list(/obj/item/gun/energy/temperature,/obj/item/gun/energy/temperature/security) // на всякий и второй тип добавлю

/obj/item/gun/energy/temperature/spectral
	name = "\improper Spectral"
	desc = "Незаурядный образец касарийского военпрома, предназначенный же правда по большей части на экспорт в силы правопорядка. Сам по себе почти безвреден, что бы им убить надо постараться."
	unique_reskin = list()
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "spectral"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	item_state = "spectral"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/energy/temperature/spectral)

/obj/item/gun/energy/temperature/spectral/update_overlays()
	. = ..()                         // обязательно — must_call_parent
	if(istype(ammo_type[current_firemode_index], /obj/item/ammo_casing/energy/temp/hot))
		. += "spectral-heat-base"
		. += "spectral-heat-mode"
	else
		. += "spectral-freeze-base"
		. += "spectral-freeze-mode"
	if(!cell || cell.charge <= 0 || !cell.maxcharge)
		. += "spectral-0"
		return
	var/charge_percent = cell.charge / cell.maxcharge
	if(charge_percent < 0.6 && charge_percent>= 0.3)
		. += "spectral-2"
	else if(charge_percent<0.3 && charge_percent>=0.1)
		. += "spectral-1"
	else if(charge_percent<0.1)
		. += "spectral-0"
/obj/item/modkit/pulsar_kit
	name = "Pulsar Kit"
	desc = "Модкомплект для превращения дробовика Riot в Pulsar."
	icon_state = "riot-shotgun_kit"
	product = /obj/item/gun/ballistic/shotgun/riot/pulsar
	fromitem = list(/obj/item/gun/ballistic/shotgun/riot)

/obj/item/gun/ballistic/shotgun/riot/pulsar
	name = "\improper Pulsar"
	desc = "Разработка сумрачного касарийского гения, тактический дробовик общего пользования, предназначенный для более опытных стрелков не только из-за специфического хвата, но и из-за тяжести в перезарядке, и из-за большого требования к физической силе."
	unique_reskin = list()
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "pulsar"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/back.dmi'
	item_state = "pulsar-shot"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/shotgun/riot/pulsar)

/obj/item/gun/ballistic/shotgun/riot/pulsar/update_icon_state()
	if(sawn_off)
		icon_state = "pulsar-sawn"
	else
		icon_state = "pulsar"

/obj/item/gun/ballistic/shotgun/riot/pulsar/update_overlays()
	. = ..()
	. += "pulsar-base"
	if(chambered && chambered.BB)
		. += "pulsar-loaded"
	else
		. += "pulsar-not-loaded"
	if(!magazine || !magazine.max_ammo)
		. += "pulsar-0"
		return
	var/fill_level = round(magazine.stored_ammo.len / magazine.max_ammo * 6)
	if(fill_level < 6)
		. += "pulsar-[fill_level]"

///////////////////////////////////////////////
/obj/item/modkit/warder_9r
	name = "9R Warder kit"
	desc = "Модкомплект для превращения WT-550 PDW в Warder 9R."
	icon = 'modular_bluemoon/icons/obj/guns/gunkit.dmi'
	icon_state = "kitsuitcase"
	product = /obj/item/gun/ballistic/automatic/wt550/warder_9r
	fromitem = list(/obj/item/gun/ballistic/automatic/wt550, /obj/item/gun/ballistic/automatic/wt550/standart)

/obj/item/gun/ballistic/automatic/wt550/warder_9r
	name = "\improper 9R Warder"
	desc = "Пистолет 9R Warder был разработан как усовершенствованная версия гражданского пистолета-пулемета HK MP5K. Он стреляет пулями 4,6х30 мм и имеет крепления для штыка и глушителя. Он может похвастаться хорошей точностью на средних и близких дистанциях. Его часто используют наемники на определенных участках границы. Модель была перекрашена под стиль владельца."
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "warder_9r"
	item_state = "warder_9r"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/warder_r9_shoot.ogg'
	base_pixel_x = -10
	unique_reskin = list(
		RESKIN_EMPTY,
		"Alt" = list(
			RESKIN_ICON_STATE = "warder_9r-alt"
		)
	)
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/wt550/warder_9r)

/obj/item/gun/ballistic/automatic/wt550/warder_9r/update_icon_state()
	icon_state = current_skin ? unique_reskin[current_skin]["icon_state"] : initial(icon_state)

/obj/item/gun/ballistic/automatic/wt550/warder_9r/get_bayonet_overlay()
	if(!bayonet)
		return
	return mutable_appearance(icon, "[initial(icon_state)]-bayonet", pixel_x = 3)

/obj/item/gun/ballistic/automatic/wt550/warder_9r/update_overlays()
	. = ..()
	var/base_state = initial(icon_state)
	if(magazine)
		. += "[base_state]-mag"
	if(suppressed)
		. += mutable_appearance(icon, "[base_state]-suppressor", pixel_x = 11)

/obj/item/modkit/vp78tactic
	name = "VP78 Tactic ModKit"
	desc = "Модкит для создания тактической версии пистолета Enforcer."
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcerred)

/obj/item/modkit/vp78tactic/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	if(istype(target, /obj/item/gun/ballistic/automatic/pistol/enforcerred))
		product = /obj/item/gun/ballistic/automatic/pistol/enforcerred/vp78tactic
	else
		product = /obj/item/gun/ballistic/automatic/pistol/enforcer/vp78tactic
	. = ..()

/obj/item/gun/ballistic/automatic/pistol/enforcer/vp78tactic
	name = "VP78 Tactic (.45)"
	desc = "Массивный, модифицированный, грозный полуавтоматический пистолет под патроны с плоской головкой калибра 0,45 дюйма. Обычно используется силами ЧВК. Это оружие также проходит ограниченные полевые испытания в рамках программы пистолетов следующего поколения SolFed. На слайде выгравирован логотип, напоминающий вам, кто на самом деле главный."
	icon = 'modular_bluemoon/fluffs/icons/obj/vptactic.dmi'
	icon_state = "vptactic"
	flight_x_offset = 19
	unique_reskin = null
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/vptactic_shot.ogg'
	load_sound = 'modular_bluemoon/fluffs/sound/weapon/vptactic_reload.ogg'
	load_empty_sound = 'modular_bluemoon/fluffs/sound/weapon/vptactic_reload.ogg'
	eject_sound = 'modular_bluemoon/fluffs/sound/weapon/vptactic_unload.ogg'
	eject_empty_sound = 'modular_bluemoon/fluffs/sound/weapon/vptactic_unload.ogg'
	hole = null
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/vp78tactic)

/obj/item/gun/ballistic/automatic/pistol/enforcer/vp78tactic/CtrlShiftClick(mob/living/carbon/human/user as mob)
	return

/obj/item/gun/ballistic/automatic/pistol/enforcerred/vp78tactic
	name = "VP78 Tactic (.45)"
	desc = "Массивный, модифицированный, грозный полностью автоматический пистолет под патроны с плоской головкой калибра 0,45 дюйма. Обычно используется силами ЧВК. Это оружие также проходит ограниченные полевые испытания в рамках программы пистолетов следующего поколения SolFed. На слайде выгравирован логотип, напоминающий вам, кто на самом деле главный."
	icon = 'modular_bluemoon/fluffs/icons/obj/vptactic.dmi'
	icon_state = "vptactic"
	flight_x_offset = 19
	unique_reskin = null
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/vptactic_shot.ogg'
	load_sound = 'modular_bluemoon/fluffs/sound/weapon/vptactic_reload.ogg'
	load_empty_sound = 'modular_bluemoon/fluffs/sound/weapon/vptactic_reload.ogg'
	eject_sound = 'modular_bluemoon/fluffs/sound/weapon/vptactic_unload.ogg'
	eject_empty_sound = 'modular_bluemoon/fluffs/sound/weapon/vptactic_unload.ogg'
	hole = null
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcerred/vp78tactic)

// No sex allowed
/obj/item/gun/ballistic/automatic/pistol/enforcerred/vp78tactic/CtrlShiftClick(mob/living/carbon/human/user as mob)
	return

/obj/item/modkit/largrizzly_kit
	name = "Lar Grizzly Kit"
	desc = "Модкит для превращения Enforcer в Lar Grizzly Mark V."
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/largrizzly
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcer/nomag)

/obj/item/gun/ballistic/automatic/pistol/enforcer/largrizzly
	name = "Lar Grizzly Mark V"
	desc = "Этот коллекционный тяжелый самозарядный пистолет восхищает безупречным контрастом глубокого чернения титанового затвора и благородных латунных вставок на рамке и рукояти. Латунь здесь служит идеальным противовесом, смещающим баланс оружия вниз для эффективного гашения отдачи. Родной патронник под дефицитные магнум-калибры профессионально пересобран ювелирно подогнанным конверсионным китом (кастомный вкладной ствол и усиленная возвратная пружина) под классический патрон .45 ACP, что обеспечивает идеальную контролируемость темповой стрельбы при сохранении огромного останавливающего действия пули."
	icon = 'modular_bluemoon/fluffs/icons/obj/gun.dmi'
	icon_state = "largrizzly"
	flight_x_offset = 19
	unique_reskin = null
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/largrizzly_shot.ogg'
	load_sound = 'modular_bluemoon/fluffs/sound/weapon/largrizzly_reload.ogg'
	load_empty_sound = 'modular_bluemoon/fluffs/sound/weapon/largrizzly_empty_reload.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/largrizzly)

/obj/item/gun/ballistic/automatic/pistol/enforcer/largrizzly/update_icon_state()
	var/suffix = ""
	var/is_empty = FALSE
	if(magazine)
		if(istype(magazine, /obj/item/ammo_box/magazine/e45/e45_drum))
			suffix = " drum"
		else if(istype(magazine, /obj/item/ammo_box/magazine/e45/e45_extended))
			suffix = " extended"
		if(magazine.ammo_count() <= 0 && !chambered)
			is_empty = TRUE
	else
		is_empty = TRUE
	icon_state = "largrizzly[suffix][is_empty ? (suffix ? " empty" : "e") : ""]"

/obj/item/modkit/winchester1887_kit
	name = "Winchester 1887 Kit"
	desc = "Модкомплект для превращения дробовика Riot в Winchester Model 1887."
	product = /obj/item/gun/ballistic/shotgun/riot/winchester1887
	fromitem = list(/obj/item/gun/ballistic/shotgun/riot)

/obj/item/gun/ballistic/shotgun/riot/winchester1887
	name = "Winchester Model 1887"
	desc = "Этот исторический предшественник помповых дробовиков демонстрирует поразительный симбиоз эпох. Старинный механизм со скобой Генри усилен скрытыми стальными вставками в узлах запирания, что позволяет механике безболезненно выдерживать колоссальное давление современных порохов."
	icon = 'modular_bluemoon/fluffs/icons/obj/big_guns.dmi'
	icon_state = "riotshotgun"
	item_state = "1887"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/big_guns_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/64x64_guns_righthand.dmi'
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	unique_reskin = null
	sawn_item_state = "1887 short"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/winchester1887_shot.ogg'
	load_sound = 'modular_bluemoon/fluffs/sound/weapon/winchester1887_load.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/shotgun/riot/winchester1887)

/obj/item/gun/ballistic/shotgun/riot/winchester1887/update_icon_state()
	icon_state = "[initial(icon_state)][sawn_off ? " short" : ""]"

/obj/item/modkit/winchester1897_kit
	name = "Winchester 1897 Kit"
	desc = "Модкомплект для превращения боевого дробовика в Винчестер модели 1897 года."
	product = /obj/item/gun/ballistic/shotgun/automatic/combat/winchester1897
	fromitem = list(/obj/item/gun/ballistic/shotgun/automatic/combat)

/obj/item/gun/ballistic/shotgun/automatic/combat/winchester1897
	name = "Winchester Model 1897"
	desc = "Легендарный помповый дробовик 12-го калибра, чей аутентичный ореховый приклад и перфорированный стальной кожух термоизоляции дошли до нас без единого изъяна. Настоящий восторг вызывает его ударно-спусковой механизм с функцией «Slam Fire»: из-за конструктивного отсутствия разобщителя стрелку достаточно просто зажать спусковой крючок и непрерывно работать цевьем - выстрел происходит автоматически в момент запирания затвора. Это превращает ружье в сокрушительное штурмовое оружие, выдающее плотный шквал картечи со скоростью автомата."
	icon = 'modular_bluemoon/fluffs/icons/obj/big_guns.dmi'
	icon_state = "cshotgun"
	item_state = "1897"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/big_guns_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/64x64_guns_righthand.dmi'
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	unique_reskin = null
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/winchester1897_shot.ogg'
	load_sound = 'modular_bluemoon/fluffs/sound/weapon/winchester1897_load.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/shotgun/automatic/combat/winchester1897)

/obj/item/modkit/m1903_kit
	name = "M1903 Kit"
	desc = "Модкомплект для превращения охотничьего ружья в М1903."
	product = /obj/item/gun/ballistic/shotgun/huntingrifle/m1903
	fromitem = list(/obj/item/gun/ballistic/shotgun/boltaction, /obj/item/gun/ballistic/shotgun/huntingrifle)

/obj/item/modkit/m1903_kit/on_item_replace(obj/item/gun/ballistic/old_item, obj/item/gun/ballistic/modified_item)
	if(!istype(old_item) || !istype(modified_item))
		return
	if(!istype(modified_item.magazine, initial(modified_item.mag_type)))
		qdel(modified_item.magazine)
		modified_item.magazine = new modified_item.mag_type(modified_item)
	if(modified_item.chambered && !istype(modified_item.chambered, modified_item.magazine.ammo_type))
		qdel(modified_item.chambered)
		modified_item.chambered = null
	modified_item.update_appearance()

/obj/item/gun/ballistic/shotgun/huntingrifle/m1903
	name = "PGM Hécate II"
	desc = "Потрепанная, сильно модифицированная противотанковая винтовка, рассказывающая мрачную историю выживания в пустоши. Первоначально спроектированное как зверь большого калибра, это оружие было радикально изменено, чтобы оно могло продолжать стрелять: его патронник был переоборудован для приема обычных патронов .308, а магазин приварен непосредственно к ствольной коробке, что заставляет вас кропотливо перезаряжать его по одному патрону за раз. Что еще хуже, оптика дальнего действия полностью разрушена, превращая эту некогда точную снайперскую винтовку в тяжелый и жестокий инструмент для боя на средней дистанции."
	icon = 'modular_bluemoon/fluffs/icons/obj/big_guns.dmi'
	icon_state = "308"
	item_state = "1903"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/guns_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/guns_righthand.dmi'
	can_bayonet = FALSE
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/m1903_shot.ogg'
	pumpsound = 'modular_bluemoon/fluffs/sound/weapon/m1903_load.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/shotgun/huntingrifle/m1903)

/obj/item/modkit/scorpion_evo_kit
	name = "Scorpion EVO Kit"
	desc = "Модкит для превращения WT-550 в CZ Scorpion EVO."
	product = /obj/item/gun/ballistic/automatic/wt550/scorpion_evo
	fromitem = list(/obj/item/gun/ballistic/automatic/wt550, /obj/item/gun/ballistic/automatic/wt550/standart)

/obj/item/gun/ballistic/automatic/wt550/scorpion_evo
	name = "CZ Scorpion EVO"
	desc = "Компактный пистолет-пулемет, выполненный из архаичного конструкционного стеклопластика начала XXI века. Минимальное содержание металлов в конструкции, что делает систему практически невидимой для современных магнитных и частотных сканеров безопасности. Имеет серьезный дефект автоматики, из-за которого темп стрельбы критически упал."
	icon = 'modular_bluemoon/fluffs/icons/obj/big_guns.dmi'
	icon_state = "scorpionevo"
	item_state = "scorpion evo"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/guns_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/guns_righthand.dmi'
	can_bayonet = FALSE
	burst_size = 1
	fire_delay = 5
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/scorpion_evo_shot.ogg'
	load_sound = 'modular_bluemoon/fluffs/sound/weapon/scorpion_evo_load.ogg'
	load_empty_sound = 'modular_bluemoon/fluffs/sound/weapon/scorpion_evo_empty.ogg'
	eject_sound = 'modular_bluemoon/fluffs/sound/weapon/scorpion_evo_mag_remove.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/wt550/scorpion_evo)

/obj/item/gun/ballistic/automatic/wt550/scorpion_evo/update_icon_state()
	icon_state = "[initial(icon_state)][magazine ? "" : " empty"]"

/obj/item/modkit/stuncutlass_kit
	name = "Stun Cutlass Kit"
	desc = "Модкомплект для превращения электрошоковой дубинки в электрошоковую абордажную саблю."
	product = /obj/item/melee/baton/stuncutlass
	fromitem = list(/obj/item/melee/baton, /obj/item/melee/baton/loaded)

/obj/item/melee/baton/stuncutlass
	name = "Stun Cutlass"
	desc = "Старая абордажная сабля с сильно затупленным клинком, полностью утратившим режущие свойства и способный наносить лишь дробящие удары за счет своей массы. Имеет грубую модификацию в электрошоковую дубинку. Вдоль обуха и плоскости лезвия кустарно проложены токопроводящие шины, а в массивную чашку гарды врезан высоковольтный преобразователь с компактным слотом для батарейки."
	icon = 'modular_bluemoon/fluffs/icons/obj/swords.dmi'
	icon_state = "comsword"
	item_state = "baton"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/security_lefthand.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/security_righthand.dmi'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/baton/stuncutlass)

////////////////////////////////////////////////////////////////////////////////////////

/obj/item/storage/box/kumikoshouko_case
	name = "Old case"
	desc = "Кейс для оружия военного образца, выданный одному коллекционеру. Гравировка на крышке гласит: «Одна коробка, чтобы править всеми». Содержит полный набор комплектов для модификации личного оружия."
	icon_state = "ammobox"

/obj/item/storage/box/kumikoshouko_case/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_combined_w_class = 21

/obj/item/storage/box/kumikoshouko_case/PopulateContents()
	new /obj/item/modkit/largrizzly_kit(src)
	new /obj/item/modkit/winchester1887_kit(src)
	new /obj/item/modkit/winchester1897_kit(src)
	new /obj/item/modkit/m1903_kit(src)
	new /obj/item/modkit/scorpion_evo_kit(src)
	new /obj/item/modkit/stuncutlass_kit(src)
	new /obj/item/modkit/trenchknife_kit(src)
	new /obj/item/modkit/bowie_kit(src)
	new /obj/item/clothing/suit/donator/bm/kumiko_ncr_duster(src)
	new	/obj/item/modkit/kumiko_ncr_riot(src)
	new	/obj/item/modkit/kumiko_ncr_bulletproof(src)
	new	/obj/item/modkit/kumiko_ncr_armor_vest(src)
	new	/obj/item/clothing/head/donator/bm/kumiko_ncr_helmet(src)
	new	/obj/item/modkit/kumiko_ncr_riot_helmet(src)
	new	/obj/item/modkit/kumiko_ncr_bulletproof_helmet(src)
	new /obj/item/modkit/snub(src)
	new /obj/item/modkit/anathema(src)
	new /obj/item/modkit/irae(src)
	new /obj/item/modkit/apostle(src)

////////////////////////////////////////////////////////////////////////////////////////


/obj/item/modkit/ice_axe_kit
	name = "Ice Axe Kit"
	desc = "Модкомплект для превращения электрошокера в ледоруб."
	product = /obj/item/melee/baton/ice_axe
	fromitem = list(/obj/item/melee/baton, /obj/item/melee/baton/loaded)

/obj/item/modkit/ice_axe_kit/on_item_replace(obj/item/melee/baton/old_item, obj/item/melee/baton/ice_axe/modified_item)
	if(!istype(old_item) || !istype(modified_item))
		return
	if(old_item.cell)
		modified_item.cell = old_item.cell
		old_item.cell = null
		modified_item.cell.forceMove(modified_item)
	modified_item.update_appearance()

/obj/item/melee/baton/ice_axe
	name = "Stun Ice Axe"
	desc = "Античный ледоруб с массивным лезвием, полностью утратившим режущие свойства и из-за своего веса способным наносить только сокрушительные удары. Его грубо модифицировали в электрошоковую дубинку. Токопроводящие шины беспорядочно проложены вдоль позвоночника и плоской части лезвия, а в массивную защитную чашку встроен высоковольтный преобразователь с компактным аккумуляторным отсеком. Гравировка «Харр» на ручке тусклая, но видна."
	item_state = "ice_axe"
	icon_state = "ice_axe"
	icon = 'modular_bluemoon/fluffs/icons/obj/melee.dmi'
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/melee/baton/ice_axe)

/obj/item/melee/baton/ice_axe/update_icon_state()
	. = ..()
	item_state = "[initial(item_state)][turned_on ? "_active" : ""]"

/obj/item/melee/baton/ice_axe/get_worn_belt_overlay(icon_file)
	return mutable_appearance(icon_file, "-[initial(icon_state)]")

/obj/item/melee/baton/ice_axe/get_belt_overlay()
	if(istype(loc, /obj/item/storage/belt/sabre))
		return mutable_appearance('icons/obj/clothing/belt_overlays.dmi', "ice_axe")
	return ..()

////////////////////////////////////////////////////////////////////////////////////////

/obj/item/gun/ballistic/revolver/doublebarrel/melatonin
	name = "Nebula Workshop's 'Original Guilt'"
	desc = "Модернизированное двуствольное ружье, собранное на заказ из прочных полимеров. Оружие оснащено компактным тактическим прицелом-точкой, облегченным спусковым механизмом, системой автоматического взведения курков и умным электронным предохранителем. Несмотря на кастомную сборку, по строгим технологическим меркам Небульского Конкорда эта модель считается сильно устаревшей. Под блоком стволов красуется аккуратная каллиграфическая гравировка: «Nobody's evil»."
	unique_reskin = list()
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "DB"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	sawn_desc = "Модернизированное двуствольное ружье, собранное на заказ из прочных полимеров. Оружие оснащено компактным тактическим прицелом-точкой, облегченным спусковым механизмом, системой автоматического взведения курков и умным электронным предохранителем. Несмотря на кастомную сборку, по строгим технологическим меркам Небульского Конкорда эта модель считается сильно устаревшей. Под блоком стволов красуется аккуратная каллиграфическая гравировка: «Nobody's evil»."
	item_state = "DB"
	obj_flags = NONE
	sawn_item_state = "DB-SO"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/revolver/doublebarrel/melatonin)

/obj/item/gun/ballistic/revolver/doublebarrel/melatonin/sawoff(mob/user)
	. = ..()
	if(.)
		name = "Sawn-Off Nebula Workshop's 'Original Guilt'"

/obj/item/gun/ballistic/revolver/doublebarrel/melatonin/update_icon_state()
	if(sawn_off)
		icon_state = "DB-SO"
	else
		icon_state = "DB"

/obj/item/modkit/melatonin_shotgun_kit
	name = "Nebula Workshop's 'Original Guilt' Kit"
	desc = "Модкит для превращения двуствольного ружья в «Оригинальную вину» Nebula Workshop."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "melatonin_modkit"
	product = /obj/item/gun/ballistic/revolver/doublebarrel/melatonin
	fromitem = list(/obj/item/gun/ballistic/revolver/doublebarrel)

/obj/item/gun/ballistic/automatic/pistol/enforcer/melatonin
	name = "Malorian Arms 'The Parade'"
	desc = "Эксклюзивный пистолет, выпущенный компанией Malorian Arms на базе единичной модели 3516 крайне ограниченным тиражом в Великобритании. Оружие переделано под облегченный калибр .45 ACP и штатно оснащено массивным утяжеленным и удлиненным стволом, а также подствольным отсеком под тактический фонарь или лазерный целеуказатель. Сложная автоматика делает его далеко не самым надежным пистолетом в галактике, но его хищный силуэт определенно заслуживает внимания. На замененной кастомной рукоятке отчетливо видны глубокие потертости и царапины, напоминающие следы от волчьих когтей."
	unique_reskin = list()
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "melatonin_werewolf"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	item_state = "melatonin_werewolf"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/parade/the_parade_firing_sound.ogg'
	load_sound = 'modular_bluemoon/fluffs/sound/weapon/parade/the_parade_mag_in.ogg'
	load_empty_sound = 'modular_bluemoon/fluffs/sound/weapon/parade/the_parade_mag_in.ogg'
	eject_sound = 'modular_bluemoon/fluffs/sound/weapon/parade/the_parade_mag_out.ogg'
	eject_empty_sound = 'modular_bluemoon/fluffs/sound/weapon/parade/the_parade_mag_out.ogg'
	lock_back_sound = 'modular_bluemoon/fluffs/sound/weapon/parade/the_parade_rack.ogg'
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/automatic/pistol/enforcer/melatonin)

/obj/item/gun/ballistic/automatic/pistol/enforcer/melatonin/update_icon_state()
	. = ..()
	icon_state = "[initial(icon_state)][chambered ? "" : "-e"][suppressed ? "-suppressed" : "" ][magazine && istype(magazine, /obj/item/ammo_box/magazine/e45/e45_extended) ? "-expended" : ""][magazine && istype(magazine, /obj/item/ammo_box/magazine/e45/e45_drum) ? "-drum" : ""]"

/obj/item/modkit/melatonin_enforcer_kit
	name = "Malorian Arms 'The Parade' Kit"
	desc = "Модкомплект для превращения Enforcer в Malorian Arms «The Parade»."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "melatonin_modkit"
	product = /obj/item/gun/ballistic/automatic/pistol/enforcer/melatonin
	fromitem = list(/obj/item/gun/ballistic/automatic/pistol/enforcer/nomag, /obj/item/gun/ballistic/automatic/pistol/enforcer, /obj/item/gun/ballistic/automatic/pistol/enforcerred, /obj/item/gun/ballistic/automatic/pistol/enforcergold)

/obj/item/gun/ballistic/shotgun/shorty/melatonin
	name = "'Hair of the Dog' Lever-Action Shotgun"
	desc = "Классическое, но модифицированное ружье на базе Winchester Model 1894. Его рычажный механизм был полностью переработан под калибр 12 Gauge. Из-за кастомного патронника трубчатый магазин сильно потерял в емкости, а отдача стала настолько сильной, что лишь Сильвер знает как с ним обращаться. Ствол увенчан тяжелым перфорированным дульным тормозом, а поверх матового ресивера установлена современная тактическая планка для прицелов. Деревянное цевье и приклад покрыты рваными царапинами от когтей ее владелицы."
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "hair_of_the_dog_loaded"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	item_state = "hair_of_the_dog_loaded"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/Hair-of-the-dog-firing.ogg'
	load_sound = 'modular_bluemoon/fluffs/sound/weapon/Hair-of-the-dog-loading.ogg'
	load_empty_sound = 'modular_bluemoon/fluffs/sound/weapon/Hair-of-the-dog-loading.ogg'
	pumpsound = "modular_bluemoon/fluffs/sound/weapon/Hair-of-the-dog-lever-action.ogg"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/shotgun/shorty/melatonin)

/obj/item/gun/ballistic/shotgun/shorty/melatonin/update_icon_state()
	if(chambered && chambered.BB)
		icon_state = "hair_of_the_dog_loaded"
	else
		icon_state = "hair_of_the_dog_not_loaded"

/obj/item/modkit/melatonin_shotgun_hair_of_dog_kit
	name = "'Hair of the Dog' Lever-Action Shotgun Kit"
	desc = "Комплект модификаций для превращения суперкороткого ружья в рычажное ружье «Собачья шерсть»."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "melatonin_modkit"
	product = /obj/item/gun/ballistic/shotgun/shorty/melatonin
	fromitem = list(/obj/item/gun/ballistic/shotgun/shorty)

/obj/item/gun/ballistic/shotgun/shorty/black_hole
	name = "\"Black hole\" type one-hand short platform, modification \"P\""
	desc = "Один из немногих коммерчески распространяемых оружий за авторством малоизвестной компании \"Nebula Workshop\". Чёрная дыра - жемчужина среди малогабаритных оружий, отличающаяся от одноклассников лёгкой кастомизацией - не только внутренностей, таких как встроенный баллистический калькулятор и подстраивающийся под него голоприцел с автопоправками на окружение, но и из за запатентованной технологии изменяемого ствола, что в зависимости от условий может работать с почти всеми распространёнными в галактике калибрами, и даже исполнять роль ручного однозарядного гранатомёта. Смена происходит на боковой панели через интерфейс, который у конкретно этого блэкхола намертво закрыт металлической пломбой с выдавленной буквой \"P\""
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "blackhole-loaded"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	item_state = "blackhole-loaded"
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/shotgun/shorty/black_hole)

/obj/item/gun/ballistic/shotgun/shorty/black_hole/update_icon_state()
	if(chambered && chambered.BB)
		icon_state = "blackhole-loaded"
	else
		icon_state = "blackhole-not-loaded"

/obj/item/gun/ballistic/shotgun/shorty/black_hole/update_overlays()
	. = ..()
	. += "blackhole-0"
	if(!magazine || !magazine.max_ammo)
		return
	var/total = magazine.stored_ammo.len
	var/fill_level = clamp(round(total / magazine.max_ammo * 2), 0, 2)
	. += "blackhole-[fill_level]"

/obj/item/modkit/black_hole_kit
	name = "\"Black hole\" type one-hand short platform, modification \"P\" Kit"
	desc = "Модкит для превращения суперкороткого дробовика в одноручную короткую платформу типа \"Black Hole\", модификация \"P\"."
	icon_state = "supershort-shotgun_kit"
	product = /obj/item/gun/ballistic/shotgun/shorty/black_hole
	fromitem = list(/obj/item/gun/ballistic/shotgun/shorty)

/obj/item/gun/ballistic/revolver/Apostle/old
	name = "Old revolver"
	desc = "Довольно старый револьвер"
	icon_state = "old"

/obj/item/gun/ballistic/revolver/Dies_Irae/old
	name = "Old riffle loaded revolver"
	desc = "Старый, но мощный револьвер"
	icon_state = "old dies"

/obj/item/gun/ballistic/revolver/anathema/old
	name = "Cowboy revolver"
	desc = "Старая и почти древняя реликвия прошлого, довольно сложная."
	icon_state = "old anathema"

/obj/item/gun/ballistic/revolver/Apostle/snub/old
	name = "Old snub revolver"
	desc = "Старый и маленький"
	icon_state = "old snub"

/obj/item/gun/ballistic/revolver/Apostle/melatonin_requiem
	name = "Requiem Arms \'Crying Lightning\'"
	desc = "Крупнокалиберный на вид револьвер из крайне ограниченной серии производства Requiem Arms. Обладает массивным серебристым корпусом с удлинённым стволом и рукояткой, украшенной изящной гравировкой в виде расправленных крыльев. Несмотря на внушительные габариты, рассчитан под патрон .41 калибра. Вес револьвера заметно превышает ожидания от подобного боеприпаса, а его конструкция отличается излишней громоздкостью и непростым обслуживанием. Выстрел сопровождается оглушительным грохотом. Тем не менее, добротная отделка, необычный силуэт и редкость выпуска делают Crying Lightning весьма примечательным экземпляром."
	icon = 'modular_bluemoon/fluffs/icons/obj/48x32.dmi'
	icon_state = "requiem-melatonin"
	item_state = "requiem-melatonin"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	fire_sound = "modular_bluemoon/fluffs/sound/weapon/crying_lightning_shoot.ogg"
	load_sound = "modular_bluemoon/fluffs/sound/weapon/crying_lightning_reload_one.ogg"
	load_empty_sound = "modular_bluemoon/fluffs/sound/weapon/crying_lightning_reload_one.ogg"
	unique_reskin = list()
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/ballistic/revolver/Apostle/melatonin_requiem)

/obj/item/gun/ballistic/revolver/Apostle/melatonin_requiem/insert_mag(obj/item/ammo_box/magazine/AM, mob/user)
	load_sound = pick('modular_bluemoon/fluffs/sound/weapon/crying_lightning_reload_one.ogg', 'modular_bluemoon/fluffs/sound/weapon/crying_lightning_reload_two.ogg')
	load_empty_sound = load_sound
	return ..()

/obj/item/modkit/melatonin_requiem_kit
	name = "Requiem Arms \'Crying Lightning\' Kit"
	desc = "Модкит для превращения Апостола в Requiem Arms \'Crying Lightning\'."
	icon = 'modular_bluemoon/fluffs/icons/obj/storage.dmi'
	icon_state = "melatonin_modkit"
	product = /obj/item/gun/ballistic/revolver/Apostle/melatonin_requiem
	fromitem = list(/obj/item/gun/ballistic/revolver/Apostle)

/obj/item/modkit/dh_18
	name = "DH-18 Modkit"
	desc = "Набор для переделки гибридного тазера в DH-18."
	icon_state = "taser_kit"
	product = /obj/item/gun/energy/e_gun/advtaser/dh_18
	fromitem = list(/obj/item/gun/energy/e_gun/advtaser)

/obj/item/gun/energy/e_gun/advtaser/dh_18
	name = "DH-18"
	desc = "Модифицированный гибридный тазер со встроенным интеллектом. Не любит, когда её трогают, но с удовольствием наблюдает за последствиями выстрелов."
	icon = 'modular_bluemoon/fluffs/icons/obj/guns.dmi'
	icon_state = "dh_18"
	item_state = "dh_18"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/guns_right.dmi'
	modifystate = FALSE
	shaded_charge = TRUE
	charge_sections = 3
	right_click_overridden = TRUE
	COOLDOWN_DECLARE(voice_cooldown)
DONATE_ITEM_TOOLTIP_PARENT(/obj/item/gun/energy/e_gun/advtaser/dh_18)

/obj/item/gun/energy/e_gun/advtaser/dh_18/equipped(mob/living/user, slot, initial = FALSE)
	. = ..()
	if(slot == ITEM_SLOT_HANDS && isliving(user))
		RegisterSignal(user, COMSIG_LIVING_PREDEATH, PROC_REF(on_holder_death), override = TRUE)
		if(!initial)
			speak_up("pickup")
	else
		UnregisterSignal(user, COMSIG_LIVING_PREDEATH)

/obj/item/gun/energy/e_gun/advtaser/dh_18/dropped(mob/user, silent = FALSE)
	if(user)
		UnregisterSignal(user, COMSIG_LIVING_PREDEATH)
	return ..()

/obj/item/gun/energy/e_gun/advtaser/dh_18/Moved(atom/OldLoc, Dir, Forced = FALSE)
	if(OldLoc != loc && isliving(OldLoc))
		UnregisterSignal(OldLoc, COMSIG_LIVING_PREDEATH)
	return ..()

/obj/item/gun/energy/e_gun/advtaser/dh_18/moveToNullspace()
	var/atom/old_loc = loc
	. = ..()
	if(old_loc != loc && isliving(old_loc))
		UnregisterSignal(old_loc, COMSIG_LIVING_PREDEATH)

/obj/item/gun/energy/e_gun/advtaser/dh_18/Destroy()
	if(isliving(loc))
		UnregisterSignal(loc, COMSIG_LIVING_PREDEATH)
	return ..()

/obj/item/gun/energy/e_gun/advtaser/dh_18/proc/on_holder_death(mob/living/source)
	SIGNAL_HANDLER
	if(loc == source && source.is_holding(src))
		speak_up("death")

/obj/item/gun/energy/e_gun/advtaser/dh_18/do_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0, stam_cost = 0)
	. = ..()
	if(. && !QDELETED(src))
		speak_up(has_usable_charge() ? "fire" : "empty")

/obj/item/gun/energy/e_gun/advtaser/dh_18/emp_act(severity)
	var/had_charge = has_usable_charge()
	. = ..()
	if(had_charge && !QDELETED(src) && !has_usable_charge())
		speak_up("empty")

/obj/item/gun/energy/e_gun/advtaser/dh_18/proc/has_usable_charge()
	if(QDELETED(cell))
		return FALSE
	for(var/obj/item/ammo_casing/energy/shot as anything in ammo_type)
		if(cell.charge >= shot.e_cost)
			return TRUE
	return FALSE

/obj/item/gun/energy/e_gun/advtaser/dh_18/proc/speak_up(event)
	if(!COOLDOWN_FINISHED(src, voice_cooldown) || !prob(40))
		return

	var/static/list/voice_lines = list(
		"fire" = list(
			"Мне нравится, как ты дёргаешься.",
			"Дёргаешься, как парализованный гусь.",
		),
		"death" = list(
			"Не-е-еет, только не смерть в нищете.",
			"Умереть вот так... Серьёзно?",
		),
		"empty" = list(
			"Пиу-пиу, ой, зарядка кончилась.",
			"Время подзарядки.",
		),
		"pickup" = list(
			"Опять работать, да-ну-ууу...",
			"Выстрели в кого-то, ну пожа-а-алуйста",
		),
	)
	COOLDOWN_START(src, voice_cooldown, 2 SECONDS)
	say(pick(voice_lines[event]))
	Shake(2, 2, 1 SECONDS)
