 //Suits for the pink and grey skeletons! //EVA version no longer used in favor of the Jumpsuit version


/obj/item/clothing/suit/space/eva/plasmaman
	name = "EVA plasma envirosuit"
	desc = "Специальный костюм для сдерживания плазмы, предназначенный для ношения в космосе и поверх другой одежды. Как и его меньший аналог, он может автоматически тушить владельца в кризисной ситуации и содержит в два раза больше зарядов."
	allowed = list(/obj/item/gun, /obj/item/ammo_casing, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/melee/transforming/energy/sword, /obj/item/restraints/handcuffs, /obj/item/tank)
	armor_type = /datum/armor/spacesuit_plasmaman
	resistance_flags = FIRE_PROOF
	icon_state = "plasmaman_suit"
	item_state = "plasmaman_suit"
	var/next_extinguish = 0
	var/extinguish_cooldown = 100
	var/extinguishes_left = 10

/obj/item/clothing/suit/space/eva/plasmaman/examine(mob/user)
	. = ..()
	. += "<span class='notice'>There [extinguishes_left == 1 ? "is" : "are"] [extinguishes_left] extinguisher charge\s left in this suit.</span>"


/obj/item/clothing/suit/space/eva/plasmaman/proc/Extinguish(mob/living/carbon/human/H)
	if(!istype(H))
		return

	if(H.fire_stacks)
		if(extinguishes_left)
			if(next_extinguish > world.time)
				return
			next_extinguish = world.time + extinguish_cooldown
			extinguishes_left--
			H.visible_message("<span class='warning'>[H]'s suit automatically extinguishes [H.ru_na()]!</span>","<span class='warning'>Your suit automatically extinguishes you.</span>")
			H.ExtinguishMob()
			new /obj/effect/particle_effect/water(get_turf(H))


//I just want the light feature of the hardsuit helmet
/obj/item/clothing/head/helmet/space/plasmaman
	name = "plasma envirosuit helmet"
	desc = "Специальный сдерживающий шлем, позволяющий плазменным формам жизни безопасно существовать в насыщенной кислородом среде. Его можно носить в космосе, и его можно носить в тандеме с другим снаряжением для выхода в открытый космос."
	icon_state = "plasmaman-helm"
	item_state = "plasmaman-helm"
	strip_delay = 80
	flash_protect = 2
	tint = 2
	armor_type = /datum/armor/spacesuit_plasmaman
	resistance_flags = FIRE_PROOF
	var/brightness_on = 4 //luminosity when the light is on
	var/helmet_on = FALSE
	var/smile = FALSE
	var/smile_color = "#FF0000"
	var/light_overlay = "envirohelm-light"
	var/visor_icon = "envisor"
	var/smile_state = "envirohelm_smile"
	var/head_layer = "envirohelm_smile"
	var/obj/item/clothing/head/attached_hat
	actions_types = list(/datum/action/item_action/toggle_helmet_light, /datum/action/item_action/toggle_welding_screen/plasmaman)
	visor_vars_to_toggle = VISOR_FLASHPROTECT | VISOR_TINT
	flags_inv = HIDEEYES|HIDEFACE|HIDEFACIALHAIR
	flags_cover = HEADCOVERSMOUTH|HEADCOVERSEYES
	visor_flags_inv = HIDEEYES|HIDEFACE|HIDEFACIALHAIR
	mutantrace_variation = NONE
	clothing_flags = PLASMAMAN_HELMET_EXEMPT

/obj/item/clothing/head/helmet/space/plasmaman/examine()
	. = ..()
	if(attached_hat)
		. += span_notice("There's [attached_hat.name] placed on the helmet. Click on the helmet with another headwear to remove it.")
	else
		. += span_notice("There's nothing placed on the helmet.")

/obj/item/clothing/head/helmet/space/plasmaman/Initialize(mapload)
	. = ..()
	visor_toggling()
	update_icon()

/obj/item/clothing/head/helmet/space/plasmaman/ComponentInitialize()
	. = ..()
	RegisterSignal(src, COMSIG_COMPONENT_CLEAN_ACT, PROC_REF(wipe_that_smile_off_your_face))
	AddElement(/datum/element/update_icon_updates_onmob)

/obj/item/clothing/head/helmet/space/plasmaman/AltClick(mob/user)
	. = ..()
	if(user.canUseTopic(src, BE_CLOSE))
		toggle_welding_screen(user)
		return TRUE

/obj/item/clothing/head/helmet/space/plasmaman/proc/toggle_welding_screen(mob/living/user)
	if(weldingvisortoggle(user))
		if(helmet_on)
			to_chat(user, "<span class='notice'>Your helmet's torch can't pass through your welding visor!</span>")
			helmet_on = FALSE
			set_light(0)
		playsound(src, 'sound/mecha/mechmove03.ogg', 50, TRUE) //Visors don't just come from nothing
		update_icon()

/obj/item/clothing/head/helmet/space/plasmaman/update_overlays()
	. = ..()
	if(!up)
		. += visor_icon
	if(helmet_on)
		. += light_overlay
	if(smile)
		var/mutable_appearance/M = mutable_appearance(icon, smile_state)
		M.color = smile_color
		. += M
	if(attached_hat)
		. += attached_hat.build_worn_icon(default_layer = HEAD_LAYER, default_icon_file = icon, override_state = attached_hat.icon_state)

/obj/item/clothing/head/helmet/space/plasmaman/attackby(obj/item/C, mob/living/user)
	. = ..()
	if(istype(C, /obj/item/toy/crayon))
		if(!smile)
			var/obj/item/toy/crayon/CR = C
			to_chat(user, "<span class='notice'>You start drawing a smiley face on the helmet's visor..</span>")
			if(do_after(user, 25, target = src))
				smile = TRUE
				smile_color = CR.paint_color
				to_chat(user, "You draw a smiley on the helmet visor.")
				update_icon()
		else
			to_chat(user, "<span class='warning'>Seems like someone already drew something on this helmet's visor!</span>")
	if(istype(C, /obj/item/clothing/head))
		var/obj/item/clothing/hitting_clothing = C
		if(hitting_clothing.clothing_flags & PLASMAMAN_HELMET_EXEMPT)
			to_chat(user, span_notice("You cannot place [hitting_clothing.name] on helmet!"))
			return
		if(attached_hat)
			user.dropItemToGround(attached_hat)
			to_chat(user, span_notice("You removed [attached_hat.name] from helmet!"))
			attached_hat = null
			update_appearance()
			return
		attached_hat = hitting_clothing
		to_chat(user, span_notice("You placed [hitting_clothing.name] on helmet!"))
		hitting_clothing.forceMove(src)
		update_appearance()

///gets called when receiving the CLEAN_ACT signal from something, i.e soap or a shower. exists to remove any smiley faces drawn on the helmet.
/obj/item/clothing/head/helmet/space/plasmaman/proc/wipe_that_smile_off_your_face()
	if(smile)
		smile = FALSE
		update_icon()

/obj/item/clothing/head/helmet/space/plasmaman/attack_self(mob/user)
	if(!light_overlay)
		return
	if(!up)
		to_chat(user, "<span class='notice'>Your helmet's torch can't pass through your welding visor!</span>")
		return
	helmet_on = !helmet_on

	if(helmet_on)
		set_light(brightness_on, 0.8, "#FFCC66")
	else
		set_light(0)

	update_icon()

/obj/item/clothing/head/helmet/space/plasmaman/visor_toggling() //handles all the actual toggling of flags
	up = !up
	clothing_flags ^= visor_flags
	flags_inv ^= visor_flags_inv
	if(visor_vars_to_toggle & VISOR_FLASHPROTECT)
		flash_protect ^= initial(flash_protect)
	if(visor_vars_to_toggle & VISOR_TINT)
		tint ^= initial(tint)

/obj/item/clothing/head/helmet/space/plasmaman/worn_overlays(isinhands, icon_file, used_state, style_flags = NONE)
	. = ..()
	if(!isinhands)
		if(smile)
			var/mutable_appearance/M = mutable_appearance(icon_file, smile_state)
			M.color = smile_color
			. += M
		if(attached_hat)
			. += attached_hat.build_worn_icon(default_layer = HEAD_LAYER, default_icon_file = icon_file, override_state = attached_hat.icon_state)
			//transform *= 0.9
			//pixel_x += 10
			//pixel_y -= 10
		if(!up)
			. += mutable_appearance(icon_file, visor_icon)
		if(helmet_on)
			. += mutable_appearance(icon_file, light_overlay)

/obj/item/clothing/head/helmet/space/plasmaman/security
	name = "security plasma envirosuit helmet"
	desc = "Шлем, сдерживающий плазмамен, предназначенный для сотрудников службы безопасности и защищающий их от вспышки и горения заживо, а также других нежелательных лиц."
	icon_state = "security_envirohelm"
	item_state = "security_envirohelm"
	armor_type = /datum/armor/armored_headgear

/obj/item/clothing/head/helmet/space/plasmaman/security/warden
	name = "warden's plasma envirosuit helmet"
	desc = "Шлем, сдерживающий плазмамен, предназначенный для надзирателей, с добавлением пары белых полос, чтобы отличать их от других сотрудников службы безопасности."
	icon_state = "warden_envirohelm"
	item_state = "warden_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/security/hos
	name = "head of security's plasma envirosuit helmet"
	desc = "Сдерживающий плазмамен шлем, предназначенный для глав службы безопасности, управляющих черным с красными полосами, чтобы отличать их от других сотрудников службы безопасности."
	icon_state = "hos_envirohelm"
	item_state = "hos_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/prisoner
	name = "prisoner's plasma envirosuit helmet"
	desc = "Шлем сдерживания плазмамен для заключенных."

/obj/item/clothing/head/helmet/space/plasmaman/medical
	name = "medical's plasma envirosuit helmet"
	desc = "Энвриошлем, предназначенный для врачей-плазмаменов, имеющий две полосы по длине, обозначающие это."
	icon_state = "doctor_envirohelm"
	item_state = "doctor_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/cmo
	name = "chief medical officer's plasma envirosuit helmet"
	desc = "Сине-белый энвриошлем, предназначенный для главного врача."
	icon_state = "cmo_envirohelm"
	item_state = "cmo_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/genetics
	name = "geneticist's plasma envirosuit helmet"
	desc = "Плазмамен энвирошлем, предназначенный для генетиков."
	icon_state = "geneticist_envirohelm"
	item_state = "geneticist_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/viro
	name = "virology plasma envirosuit helmet"
	desc = "Шлем, который носят самые безопасные люди на станции, те, кто полностью невосприимчив к созданным ими чудовищам."
	icon_state = "virologist_envirohelm"
	item_state = "virologist_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/chemist
	name = "chemistry plasma envirosuit helmet"
	desc = "Защитный костюм плазмамен, предназначенный для химиков, по лицу идут две оранжевые полосы."
	icon_state = "chemist_envirohelm"
	item_state = "chemist_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/science
	name = "science plasma envirosuit helmet"
	desc = "Плазмамен энвирошлем, предназначенный для ученых."
	icon_state = "scientist_envirohelm"
	item_state = "scientist_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/rd
	name = "research director's plasma envirosuit helmet"
	desc = "Более прочный плазмамен-энвирошлем, предназначенный для руководителей исследований."
	icon_state = "rd_envirohelm"
	item_state = "rd_envirohelm"
	armor_type = /datum/armor/spacesuit_rd

/obj/item/clothing/head/helmet/space/plasmaman/robotics
	name = "robotics plasma envirosuit helmet"
	desc = "Плазмамен энвирошлем, предназначенный для робототехников."
	icon_state = "roboticist_envirohelm"
	item_state = "roboticist_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/engineering
	name = "engineering plasma envirosuit helmet"
	desc = "Космический шлем, специально разработанный для инженерных плазмаменов, в котором обычные фиолетовые полосы заменены инженерно-оранжевыми."
	icon_state = "engineer_envirohelm"
	item_state = "engineer_envirohelm"
	armor_type = /datum/armor/spacesuit_engineering

/obj/item/clothing/head/helmet/space/plasmaman/engineering/ce
	name = "chief engineer's plasma envirosuit helmet"
	desc = "Космический шлем, специально разработанный для главного инженера, белого цвета с золотыми полосами, предназначенный для повышенной видимости."
	icon_state = "ce_envirohelm"
	item_state = "ce_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/atmospherics
	name = "atmospherics plasma envirosuit helmet"
	desc = "Космический шлем, специально разработанный для техников атмосферы плазмамены, в котором обычные фиолетовые полосы заменены инженерно-синими."
	icon_state = "atmos_envirohelm"
	item_state = "atmos_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/cargo
	name = "cargo plasma envirosuit helmet"
	desc = "Плазмамен окружающий шлем, предназначенный для грузовых техников и интендантов."
	icon_state = "cargo_envirohelm"
	item_state = "cargo_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/bitrunner
	name = "bitrunner's plasma envirosuit helmet"
	desc = "Энвирошлем с расширенными фильтрами синего света для работы с плазмаменами."
	icon_state = "bitrunner_envirohelm"
	item_state = "bitrunner_envirohelm"
	light_overlay = "bitrunner_envirohelm-light"

/obj/item/clothing/head/helmet/space/plasmaman/mining
	name = "mining plasma envirosuit helmet"
	desc = "Шлем цвета хаки, выдаваемый шахтерам плазмамены, работающим в стране лавы."
	icon_state = "explorer_envirohelm"
	item_state = "explorer_envirohelm"
	visor_icon = "explorer_envisor"

/obj/item/clothing/head/helmet/space/plasmaman/chaplain
	name = "chaplain's plasma envirosuit helmet"
	desc = "Энвирошлем, специально созданный только для самых набожных из плазмаменов."
	icon_state = "chap_envirohelm"
	item_state = "chap_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/white
	name = "white plasma envirosuit helmet"
	desc = "Обычный белый шлем окружающей среды."
	icon_state = "white_envirohelm"
	item_state = "white_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/hop
	name = "head of personell's plasma envirosuit helmet"
	desc = "Прекрасно скроенный лазурный шлем, предназначенный для руководителя персонала."
	icon_state = "hop_envirohelm"
	item_state = "hop_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/captain
	name = "captain's plasma envirosuit helmet"
	desc = "Тем не менее, сине-золотой энвирошлем, предназначенный для капитана станции. Изготовлены из превосходных материалов для защиты от опасностей на станции и многого другого."
	icon_state = "captain_envirohelm"
	item_state = "captain_envirohelm"
	armor_type = /datum/armor/spacesuit_captain

/obj/item/clothing/head/helmet/space/plasmaman/curator
	name = "curator's plasma envirosuit helmet"
	desc = "Небольшая модификация традиционного шлема пустотного скафандра, этот шлем стал первым решением Нано-Трасена *логистических проблем*, возникающих при использовании плазмаменов. Несмотря на свои ограничения, эти шлемы до сих пор используются как историками, так и плазмаменами старого образца."
	icon_state = "prototype_envirohelm"
	item_state = "prototype_envirohelm"
	light_overlay = null
	actions_types = list(/datum/action/item_action/toggle_welding_screen/plasmaman)
	smile_state = "prototype_smile"
	visor_icon = "prototype_envisor"

/obj/item/clothing/head/helmet/space/plasmaman/botany
	name = "botany plasma envirosuit helmet"
	desc = "Зелено-синий экологический шлем, обозначающий, что его владелец — ботаник. Хотя он и не был специально разработан для этого, он защитил бы от незначительных травм, связанных с планетой."
	icon_state = "botany_envirohelm"
	item_state = "botany_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/janitor
	name = "janitor's plasma envirosuit helmet"
	desc = "Серый шлем с парой фиолетовых полос, обозначающих, что его владелец — дворник."
	icon_state = "janitor_envirohelm"
	item_state = "janitor_envirohelm"

/obj/item/clothing/head/helmet/space/plasmaman/mime
	name = "mime envirosuit helmet"
	desc = "Макияж прорисован, чудом не скалывается. Это не очень красочно."
	icon_state = "mime_envirohelm"
	item_state = "mime_envirohelm"
	light_overlay = "mime_envirohelm-light"
	visor_icon = "mime_envisor"

/obj/item/clothing/head/helmet/space/plasmaman/clown
	name = "clown envirosuit helmet"
	desc = "Макияж прорисован, чудом не скалывается. <i>'ГОНК!'</i>"
	icon_state = "clown_envirohelm"
	item_state = "clown_envirohelm"
	light_overlay = "clown_envirohelm-light"
	item_state = "clown_envirohelm"
	visor_icon = "clown_envisor"
	smile_state = "clown_smile"
