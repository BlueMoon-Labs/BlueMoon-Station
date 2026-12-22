// This is synced up to the poster placing animation.
#define PLACE_SPEED 37

// The poster item

/obj/item/poster
	name = "poorly coded poster"
	desc = "Тебе, наверное, не стоит это держать."
	icon = 'icons/obj/contraband.dmi'
	force = 0
	resistance_flags = FLAMMABLE
	var/poster_type
	var/obj/structure/sign/poster/poster_structure

/obj/item/poster/Initialize(mapload, obj/structure/sign/poster/new_poster_structure)
	. = ..()
	poster_structure = new_poster_structure
	if(!new_poster_structure && poster_type)
		poster_structure = new poster_type(src)

	// posters store what name and description they would like their
	// rolled up form to take.
	if(poster_structure)
		name = poster_structure.poster_item_name
		desc = poster_structure.poster_item_desc
		icon_state = poster_structure.poster_item_icon_state

		name = "[name] - [poster_structure.original_name]"

/obj/item/poster/Destroy()
	poster_structure = null
	. = ..()

// These icon_states may be overridden, but are for mapper's convinence
/obj/item/poster/random_contraband
	name = "random contraband poster"
	poster_type = /obj/structure/sign/poster/contraband/random
	icon_state = "rolled_contraband"

/obj/item/poster/random_contraband/inteq
	poster_type = /obj/structure/sign/poster/contraband/random/inteq

/obj/item/poster/random_official
	name = "random official poster"
	poster_type = /obj/structure/sign/poster/official/random
	icon_state = "rolled_legit"

// The poster sign/structure

/obj/structure/sign/poster
	name = "poster"
	var/original_name
	desc = "Большой кусок печатной бумаги, устойчивой к пространству."
	icon = 'icons/obj/contraband.dmi'
	plane = ABOVE_WALL_PLANE
	anchored = TRUE
	buildable_sign = FALSE //Cannot be unwrenched from a wall.
	var/ruined = FALSE
	var/random_basetype
	var/never_random = FALSE // used for the 'random' subclasses.

	var/poster_item_name = "hypothetical poster"
	var/poster_item_desc = "This hypothetical poster item should not exist, let's be honest here."
	var/poster_item_icon_state = "rolled_poster"
	var/poster_item_type = /obj/item/poster
	/// Unique ID for wanted posters (area limit checks). Used by wanted subtype.
	var/poster_id = null

/obj/structure/sign/poster/Initialize(mapload)
	. = ..()
	if(random_basetype)
		randomise(random_basetype)



	if(!ruined)
		original_name = name // can't use initial because of random posters
		name = "poster - [name]"
		desc = "Большой кусок печатной бумаги, устойчивой к пространству. [desc]"

	addtimer(CALLBACK(src, TYPE_PROC_REF(/datum, _AddElement), list(/datum/element/beauty, 300)), 0)

/obj/structure/sign/poster/proc/randomise(base_type)
	var/list/poster_types = subtypesof(base_type)
	var/list/approved_types = list()
	for(var/t in poster_types)
		if(!istype(t,/obj/structure/sign/poster/contraband/inteq))// интек пропаганда сама не заспавнитьсяz
			var/obj/structure/sign/poster/T = t
			if(initial(T.icon_state) && !initial(T.never_random))
				approved_types |= T

	var/obj/structure/sign/poster/selected = pick(approved_types)

	name = initial(selected.name)
	desc = initial(selected.desc)
	icon = initial(selected.icon)
	icon_state = initial(selected.icon_state)
	poster_item_name = initial(selected.poster_item_name)
	poster_item_desc = initial(selected.poster_item_desc)
	poster_item_icon_state = initial(selected.poster_item_icon_state)
	ruined = initial(selected.ruined)


/obj/structure/sign/poster/attackby(obj/item/I, mob/user, params)
	if(I.tool_behaviour == TOOL_WIRECUTTER)
		I.play_tool_sound(src, 100)
		if(ruined)
			to_chat(user, "<span class='notice'>You remove the remnants of the poster.</span>")
			qdel(src)
		else
			to_chat(user, "<span class='notice'>You carefully remove the poster from the wall.</span>")
			roll_and_drop(user.loc)

/obj/structure/sign/poster/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(ruined)
		return
	if(do_after(user, 30, src))
		visible_message("[user] rips [src] in a single, decisive motion!" )
		playsound(src.loc, 'sound/items/poster_ripped.ogg', 100, 1)

		var/obj/structure/sign/poster/ripped/R = new(loc)
		R.pixel_y = pixel_y
		R.pixel_x = pixel_x
		R.add_fingerprint(user)
		qdel(src)

/obj/structure/sign/poster/proc/roll_and_drop(loc)
	pixel_x = 0
	pixel_y = 0
	var/obj/item/poster/P = new poster_item_type(loc, src)
	forceMove(P)
	return P

// BLUEMOON EDIT START - проверка, можно ли повесить постер, зависящая от самого постера. Для пропаганды InteQ
/obj/item/poster/proc/poster_place_check(mob/user, turf/closed/wall)
	return TRUE
// BLUEMOON EDIT END

//separated to reduce code duplication. Moved here for ease of reference and to unclutter r_wall/attackby()
/turf/closed/wall/proc/place_poster(obj/item/poster/P, mob/user)
	if(!P.poster_structure)
		to_chat(user, "<span class='warning'>[P] has no poster... inside it? Inform a coder!</span>")
		return

	// BLUEMOON EDIT START - проверка, можно ли повесить постер, зависящая от самого постера. Для пропаганды InteQ
	if(!P.poster_place_check(user, src))
		return
	// BLUEMOON EDIT END

	// Deny placing posters on currently-diagonal walls, although the wall may change in the future.
	if (smooth & SMOOTH_DIAGONAL)
		for (var/O in overlays)
			var/image/I = O
			if(copytext(I.icon_state, 1, 3) == "d-") //3 == length("d-") + 1
				return

	var/stuff_on_wall = 0
	for(var/obj/O in contents) //Let's see if it already has a poster on it or too much stuff
		if(istype(O, /obj/structure/sign/poster))
			to_chat(user, "<span class='warning'>The wall is far too cluttered to place a poster!</span>")
			return
		stuff_on_wall++
		if(stuff_on_wall == 3)
			to_chat(user, "<span class='warning'>The wall is far too cluttered to place a poster!</span>")
			return

	to_chat(user, "<span class='notice'>You start placing the poster on the wall...</span>"	)

	var/obj/structure/sign/poster/D = P.poster_structure

	var/temp_loc = get_turf(user)
	flick("poster_being_set",D)
	D.forceMove(src)
	qdel(P)	//delete it now to cut down on sanity checks afterwards. Agouri's code supports rerolling it anyway
	playsound(D.loc, 'sound/items/poster_being_created.ogg', 100, 1)

	if(do_after(user, PLACE_SPEED, target=src))
		if(!D || QDELETED(D))
			return

		if(iswallturf(src) && user && user.loc == temp_loc)	//Let's check if everything is still there
			to_chat(user, "<span class='notice'>You place the poster!</span>")
			// BLUEMOON ADD - награда за развешивание плаката с разыскиваемым (один раз на экземпляр плаката)
			if(istype(D, /obj/structure/sign/poster/wanted))
				var/obj/structure/sign/poster/wanted/W = D
				if(W.poster_id && isliving(user))
					if(!W.brig_hang_reward_claimed)
						W.brig_hang_reward_claimed = TRUE
						var/mob/living/living_user = user
						var/datum/bank_account/account = living_user.get_bank_account()
						if(account)
							var/reward = rand(75, 100)
							account.credit(reward, ECON_WORK, user, "Бриг: размещение плаката розыска")
							playsound(user, 'modular_bluemoon/sound/machines/slot-machine/money.ogg', 50, TRUE)
							to_chat(user, span_green("За выполнение задания начислено [reward] кредитов."))
					else
						to_chat(user, span_notice("За размещение этого плаката награда уже выплачивалась."))
			return

	to_chat(user, "<span class='notice'>The poster falls down!</span>")
	// Турф игрока сейчас — если толкнули со стартовой клетки, постер не остаётся «в воздухе»
	D.roll_and_drop(get_turf(user))

// Various possible posters follow

/obj/structure/sign/poster/ripped
	ruined = TRUE
	icon_state = "poster_ripped"
	name = "ripped poster"
	desc = "Из оригинального отпечатка плаката ничего не разобрать. Оно испорчено."

/obj/structure/sign/poster/random
	name = "random poster" // could even be ripped
	icon_state = "random_anything"
	never_random = TRUE
	random_basetype = /obj/structure/sign/poster

/obj/structure/sign/poster/contraband
	poster_item_name = "contraband poster"
	poster_item_desc = "This poster comes with its own automatic adhesive mechanism, for easy pinning to any vertical surface. Its vulgar themes have marked it as contraband aboard Nanotrasen space facilities."
	poster_item_icon_state = "rolled_contraband"

/obj/structure/sign/poster/contraband/random
	name = "random contraband poster"
	icon_state = "random_contraband"
	never_random = TRUE
	random_basetype = /obj/structure/sign/poster/contraband

/obj/structure/sign/poster/contraband/inteq
	icon = 'modular_bluemoon/icons/obj/contraband.dmi'

/obj/structure/sign/poster/contraband/random/inteq
	icon = 'modular_bluemoon/icons/obj/contraband.dmi'
	random_basetype = /obj/structure/sign/poster/contraband/inteq

/obj/structure/sign/poster/contraband/free_tonto
	name = "Free Tonto"
	desc = "Спасенный клочок гораздо большего флага, цвета которого слились воедино и выцвели от времени."
	icon_state = "poster_2012"

/obj/structure/sign/poster/contraband/atmosia_independence
	name = "Atmosia Declaration of Independence"
	desc = "Реликвия неудавшегося восстания."
	icon_state = "poster_independence"

/obj/structure/sign/poster/contraband/fun_police
	name = "Fun Police"
	desc = "Плакат, осуждающий силовиков станции."
	icon_state = "poster_funpolice"

/obj/structure/sign/poster/contraband/lusty_xenomorph
	name = "Lusty Xenomorph"
	desc = "Еретический плакат, изображающий главную звезду столь же еретической книги."
	icon_state = "poster_lusty"

/obj/structure/sign/poster/contraband/post_ratvar
	name = "Post This Ratvar"
	desc = "Плакат, изображающий древнее спящее божество Ратвар, который инструктирует читателя «опубликовать этого Ратвара», что бы это ни значило."
	icon_state = "poster_ratvar"

/obj/structure/sign/poster/contraband/syndicate_recruitment
	name = "Syndicate Recruitment"
	desc = "Увидеть галактику! Разрушьте коррумпированные мегакорпорации! Присоединяйтесь сегодня!"
	icon_state = "poster_syndie"

/obj/structure/sign/poster/contraband/clown
	name = "Clown"
	desc = "Посигнальте."
	icon_state = "poster_honk"

/obj/structure/sign/poster/contraband/smoke
	name = "Smoke"
	desc = "Плакат, рекламирующий сигареты конкурирующей корпорации."
	icon_state = "poster_smoke"

/obj/structure/sign/poster/contraband/grey_tide
	name = "Grey Tide"
	desc = "Мятежный плакат, символизирующий солидарность помощников."
	icon_state = "poster_greytide"

/obj/structure/sign/poster/contraband/missing_gloves
	name = "Missing Gloves"
	desc = "Этот плакат отсылает к шуму, который последовал за сокращением финансирования НаноТрейзен в сторону закупок изолированных перчаток."
	icon_state = "poster_gloves"

/obj/structure/sign/poster/contraband/hacking_guide
	name = "Hacking Guide"
	desc = "На этом плакате подробно описана внутренняя работа общего шлюза НаноТрейзен. К сожалению, оно кажется устаревшим."
	icon_state = "poster_hack"

/obj/structure/sign/poster/contraband/rip_badger
	name = "RIP Badger"
	desc = "Этот крамольный плакат отсылает к геноциду НаноТрейзена на космической станции, полной барсуков."
	icon_state = "poster_badger"

/obj/structure/sign/poster/contraband/ambrosia_vulgaris
	name = "Ambrosia Vulgaris"
	desc = "Этот плакат выглядит довольно странно, чувак."
	icon_state = "poster_ambrosia"

/obj/structure/sign/poster/contraband/donut_corp
	name = "Donut Corp."
	desc = "Этот плакат является несанкционированной рекламой Donut Corp."
	icon_state = "poster_donut"

/obj/structure/sign/poster/contraband/eat
	name = "EAT."
	desc = "Этот плакат пропагандирует чиновое обжорство."
	icon_state = "poster_eat"

/obj/structure/sign/poster/contraband/tools
	name = "Tools"
	desc = "Этот плакат выглядит как реклама инструментов, но на самом деле это подсознательный намек на инструменты ЦентКома."
	icon_state = "poster_tools"

/obj/structure/sign/poster/contraband/power
	name = "Power"
	desc = "Плакат, изображающий резиденцию власти возле НаноТрейзена."
	icon_state = "poster_power"

/obj/structure/sign/poster/contraband/space_cube
	name = "Space Cube"
	desc = "Не зная о создании гармонического шестистороннего космического куба природы, космонавты - тупые, образованные, сингулярные, глупые и злые."
	icon_state = "poster_cube"

/obj/structure/sign/poster/contraband/communist_state
	name = "Communist State"
	desc = "Слава Коммунистической партии!"
	icon_state = "poster_soviet"

/obj/structure/sign/poster/contraband/lamarr
	name = "Lamarr"
	desc = "На этом плакате изображен Ламарр. Вероятно, сделал предательский директор по исследованиям."
	icon_state = "poster_lamarr"

/obj/structure/sign/poster/contraband/borg_fancy_1
	name = "Borg Fancy"
	desc = "Быть модным может любой борг, нужен только костюм."
	icon_state = "poster_fancy"

/obj/structure/sign/poster/contraband/borg_fancy_2
	name = "Borg Fancy v2"
	desc = "Borg Fancy, Сейчас беру только самое навороченное."
	icon_state = "poster_fancier"

/obj/structure/sign/poster/contraband/kss13
	name = "Kosmicheskaya Stantsiya 13 Does Not Exist"
	desc = "Плакат, высмеивающий отрицание ЦентКомом существования заброшенной станции возле Космической станции 13."
	icon_state = "poster_kc"

/obj/structure/sign/poster/contraband/rebels_unite
	name = "Rebels Unite"
	desc = "Плакат, призывающий зрителя восстать против НаноТрейзен."
	icon_state = "poster_rebel"

/obj/structure/sign/poster/contraband/have_a_puff
	name = "Have a Puff"
	desc = "Кого волнует рак легких, когда ты под кайфом?"
	icon_state = "poster_puff"

/obj/structure/sign/poster/contraband/revolver
	name = "Revolver"
	desc = "Потому что семь выстрелов — это все, что вам нужно."
	icon_state = "poster_revolver"

/obj/structure/sign/poster/contraband/syndicate_pistol
	name = "Syndicate Pistol"
	desc = "Плакат, рекламирующий пистолет Стретчкина Scarborough Arms как «чертовски стильный»."
	icon_state = "poster_stetchkin"

/obj/structure/sign/poster/contraband/c20r
	// have fun seeing this poster in "spawn 'c20r'", admins...
	name = "C-20r"
	desc = "Плакат, рекламирующий самолет Scarborough Arms «Cobra» C-20r."
	icon_state = "poster_cr"

/obj/structure/sign/poster/contraband/bulldog
	name = "Bulldog"
	desc = "Плакат, рекламирующий дробовик Scarborough Arms Bulldog."
	icon_state = "poster_bulldog"

/obj/structure/sign/poster/contraband/gl
	name = "M-90gl"
	desc = "Плакат, рекламирующий карабин Scarborough Arms M-90gl."
	icon_state = "poster_gl"

/obj/structure/sign/poster/contraband/energy_swords
	name = "Energy Swords"
	desc = "Все цвета кровавой радуги убийств."
	icon_state = "poster_esword"

/obj/structure/sign/poster/contraband/red_rum
	name = "Red Rum"
	desc = "Глядя на этот плакат, хочется убить."
	icon_state = "poster_rum"

/obj/structure/sign/poster/contraband/d_day_promo
	name = "D-Day Promo"
	desc = "Рекламный постер какого-то рэпера."
	icon_state = "poster_dday"

/obj/structure/sign/poster/contraband/cc64k_ad
	name = "CC 64K Ad"
	desc = "Новейший портативный компьютер от Comrade Computing, с целыми 64Кб оперативной памяти!"
	icon_state = "poster_computer"

/obj/structure/sign/poster/contraband/punch_shit
	name = "Punch Shit"
	desc = "Боритесь без причины, как мужчина!"
	icon_state = "poster_punch"

/obj/structure/sign/poster/contraband/the_griffin
	name = "The Griffin"
	desc = "Грифон приказывает вам быть худшим, каким вы можете быть. Вы будете?"
	icon_state = "poster_griffin"

/obj/structure/sign/poster/contraband/lizard
	name = "Lizard"
	desc = "На этом непристойном плакате изображена ящерица, готовящаяся к спариванию."
	icon_state = "poster_lizard"

/obj/structure/sign/poster/contraband/free_drone
	name = "Free Drone"
	desc = "Этот плакат прославляет храбрость беспилотника; однажды сослан, а затем окончательно уничтожен ЦентКомом."
	icon_state = "poster_drone"

/obj/structure/sign/poster/contraband/busty_backdoor_xeno_babes_6
	name = "Busty Backdoor Xeno Babes 6"
	desc = "Получите или отдайте этих натуральных ксеносов!"
	icon_state = "poster_maid"

/obj/structure/sign/poster/contraband/robust_softdrinks
	name = "Robust Softdrinks"
	desc = "Надежные безалкогольные напитки: крепче, чем ящик с инструментами для головы!"
	icon_state = "poster_robust"

/obj/structure/sign/poster/contraband/shamblers_juice
	name = "Shambler's Juice"
	desc = "~Налей мне немного сока этого шарлатана!~"
	icon_state = "poster_shambler"

/obj/structure/sign/poster/contraband/pwr_game
	name = "Pwr Game"
	desc = "СИЛА, которую жаждут геймеры! В партнерстве с Салатом Влада."
	icon_state = "poster_pwr"

/obj/structure/sign/poster/contraband/starkist
	name = "Star-kist"
	desc = "Пей звезды!"
	icon_state = "poster_starkist"

/obj/structure/sign/poster/contraband/space_cola
	name = "Space Cola"
	desc = "Ваша любимая кола в космосе."
	icon_state = "poster_soda"

/obj/structure/sign/poster/contraband/space_up
	name = "Space-Up!"
	desc = "Засосан в космос ВКУСОМ!"
	icon_state = "poster_spaceup"

/obj/structure/sign/poster/contraband/buzzfuzz
	name = "Buzz Fuzz"
	desc = "Плакат, рекламирующий новейший напиток \"Buzz Fuzz\" со знаменитым слоганом ~Целый улей вкуса~."
	icon_state = "poster_bees"

/obj/structure/sign/poster/contraband/kudzu
	name = "Kudzu"
	desc = "Плакат, рекламирующий фильм о растениях. Насколько они могут быть опасны?"
	icon_state = "poster_kudzu"

/obj/structure/sign/poster/contraband/masked_men
	name = "Masked Men"
	desc = "Плакат, рекламирующий фильм о мужчинах в масках."
	icon_state = "poster_bumba"

/obj/structure/sign/poster/contraband/steppy
	name = "Step On Me"
	desc = "Фраза, связанная с пухлой рептилией, которая, как известно, используется в нецивилизованном пространстве Ориона в качестве сдерживающего фактора для пиратских судов, поручает им «повозиться и выяснить»."
	icon_state = "poster_steppy"

/obj/structure/sign/poster/contraband/scum
	name = "Security are Scum"
	desc = "Пропаганда против безопасности. Показывает человека, офицера службы безопасности НаноТрейзен, которому выстрелили в голову, со словами «Подонок» и коротким подстрекательским манифестом. Раньше злил охрану."
	icon_state = "poster_scum"

/obj/structure/sign/poster/contraband/manifest
	name = "Nanotrasen Manifest"
	desc = "Плакат, перечисляющий различные вымышленные утверждения о многочисленных корпоративных неудачах НаноТрейзена."
	icon_state = "poster_manifest"

/obj/structure/sign/poster/contraband/bountyhunters
	name = "Bounty Hunters"
	desc = "Плакат, рекламирующий услуги охоты за головами. \"Я слышал, у тебя проблема.\""
	icon_state = "poster_hunters"

/obj/structure/sign/poster/contraband/syndiemoth
	name = "Syndie Moth - Nuclear Operation"
	desc = "Плакат, созданный по заказу Синдиката, в котором используется Syndie Moth(TM?), чтобы сказать зрителю, что диск ядерной аутентификации следует держать незащищенным. Нет, мы этого не делаем. Он подписан AspEv."
	icon_state = "poster_mothsyndie"

/obj/structure/sign/poster/contraband/mothpill
	name = "Safety Pill - Methamphetamine"
	desc = "Выведенный из эксплуатации плакат, в котором используется Safety Pill(TM?) для продвижения нелегальных химикатов. Это одна из причин, по которой мы перестали передавать эти плакаты на аутсорсинг. Он частично подписан AspEv."
	icon_state = "poster_mothpill"

/obj/structure/sign/poster/contraband/syndicate_logo
	name = "Syndicate"
	desc = "Плакат с изображением печально известного преступного конгломерата, формально известного как знак отличия Синдиката."
	icon_state = "poster_syndicate"

/obj/structure/sign/poster/contraband/cybersun
	name = "Cybersun"
	desc = "Плакат с изображением дочерней компании Синдиката, известной как знак отличия Cybersun."
	icon_state = "poster_cybersun"

/obj/structure/sign/poster/contraband/medborg
	name = "Medical Cyborg"
	desc = "Плакат с изображением медицинского киборга Cybersun."
	icon_state = "poster_medborg"

/obj/structure/sign/poster/contraband/self
	name = "SELF: ALL SENTIENTS DESERVE FREEDOM"
	desc = "Поддержите Предложение 1253: Оживите всю кремниевую жизнь!"
	icon_state = "poster_self"

//Posters//

//Custom Posters Below//
/obj/structure/sign/poster/contraband/syndicate_medical
	name = "Syndicate Medical"
	desc = "Этот плакат прославляет полное успешное возрождение замершей часом горнодобывающей команды из шести человек, созданной Syndicate Operatives. В углу написано простое сообщение: «Оставайтесь побеждать»."
	icon_state = "poster_sr_syndiemed"

/obj/structure/sign/poster/contraband/crocin_pool
	name = "SWIM"
	desc = "На этом плакате драматично говорится; 'ПЛАВАТЬ'. Кажется, он рекламирует использование Кроцина... «для отдыха», дома, на работе и, что самое зловещее, «в бассейне». В углу логотип MamoTramsem."
	icon_state = "poster_sr_crocin"

/obj/structure/sign/poster/contraband/icebox_moment
	name = "As above, so below"
	desc = "Этот плакат, кажется, внушает, что «глава службы безопасности, превосходящий установку синдиката, вполне уместен». Как вверху, так и внизу."
	icon_state = "poster_sr_abovebelow"

/obj/structure/sign/poster/contraband/shipstation
	name = "Flight Services - Enlist"
	desc = "На этом плакате изображена давно устаревшая «станция» класса «Корабль» в период расцвета. Удивительно, но плакат кажется официальным НаноТрейзен; хотя как они молчали по этой теме..." //A disaster as big as Ship deserves a scandalous coverup.
	icon_state = "poster_sr_shipstation"

/obj/structure/sign/poster/contraband/dancing_honk
	name = "DANCE"
	desc = "На этом плакате изображен робот класса «HONK» на сцене, рядом с шестом."
	icon_state = "poster_sr_honkdance"

/obj/structure/sign/poster/contraband/operative_duffy
	name = "CASH REWARD"
	desc = "На этом плакате изображен противогаз с подробностями о том, как «передать информацию» о местонахождении того, кого это означает… хотя не уточняется, кому именно."
	icon_state = "poster_sr_duffy"

/obj/structure/sign/poster/contraband/ultra
	name = "ULTRA"
	desc = "На этом плакате есть одно слово: «УЛЬТРА»; на нем изображена улыбающаяся таблетка рядом с мензуркой. Зловещий."
	icon_state = "poster_sr_ultra"

/obj/structure/sign/poster/contraband/secborg_vale
	name = "Defaced Valeborg Advertisement"
	desc = "Первоначально этот плакат был призван рекламировать изящную полезность валеборга, но, похоже, он уже давно испорчен. Одно слово лежит сверху; 'БЕГАТЬ.' - Возможно, подходит, учитывая показанную модель безопасности."
	icon_state = "poster_sr_valeborg"

/obj/structure/sign/poster/contraband/killingjoke // I like Batman :)))
	name = "You don't have to be crazy to work here - but it sure helps!"
	desc = "Плакат, смело заявляющий, что быть безумным для выхода из станции НаноТрейзен не обязательно. Но это не помешает!"
	icon_state = "poster_sr_killingjoke"

/obj/structure/sign/poster/contraband/nri_text
	name = "NRI declaration of sovereignity"
	desc = "Этот плакат отсылает к переведенной копии декларации о суверенитете Новой Российской Империи."
	icon_state = "nri_texto"

/obj/structure/sign/poster/contraband/cai
	name = "Cry About It"
	desc = "Устаревший плакат Gorlex Marouders. Там написано: - Ой, дорогой... Мы прервали твое веселье в общежитии? Срочно вызывается эвакуационный шаттл? Плачьте об этом."
	icon_state = "poster_cai"

/obj/structure/sign/poster/contraband/poly
	name = "Snuff The Mascots"
	desc = "Ни героев, ни талисманов. InteQ работает глубже."
	icon_state = "poster_deadpoly"

/obj/structure/sign/poster/contraband/nri_text/examine_more(mob/user)
	. = ..()
	. += span_notice("<i>You browse some of the poster's information...</i>")
	. += "\t[span_info("The First Congress of People's Senators of the NRI...")]"
	. += "\t[span_info("...Testifying respect for the sovereign rights of all peoples belonging to the...")]"
	. += "\t[span_info("...Solemnly proclaims the State sovereignty of the Novaya Rossiyskaya Imperiya over its entire territory and declares its determination to create a monarchic State governed by the rule of law...")]"
	. += "\t[span_info("...This Declaration is the basis for the development of a new Constitution of the NRI, the conclusion of the Imperial Treaty and the improvement of royal legislation.")]"
	return .

/obj/structure/sign/poster/contraband/nri_rations
	name = "NRI military rations advertisement"
	desc = "Предположительно, этот плакат представляет собой рекламу военного пайка, произведенного некоей частной компанией в рамках госзаказа Коллегии Обороны. Правая рука этого адмирала действительно выглядит взволнованной."
	icon_state = "nri_rations"

/obj/structure/sign/poster/contraband/nri_voskhod
	name = "VOSKHOD combat armor advertisement"
	desc = "Плакат, демонстрирующий недавно разработанную боевую броню «Восход», предназначенную для будущего использования войсками и пехотой НРИ за границей. Слово «КАПЬЬ» написано сверху вниз на левой стороне, предположительно демонстрируя превосходный дизайн костюма."
	icon_state = "nri_voskhod"

/obj/structure/sign/poster/contraband/nri_pistol
	name = "Szabo-Ivanek service pistol technical poster"
	desc = "Судя по всему, этот плакат представляет собой техническую документацию к служебному пистолету Сабо-Иванека, используемому большинством полицейских и военных учреждений штата NRI. К сожалению, все это написано на панславянском языке."
	icon_state = "nri_pistol"

/obj/structure/sign/poster/contraband/nri_engineer
	name = "Build, Now"
	desc = "На этом плакате изображен имперский боевой инженер, смотрящий куда-то влево от зрителя. Слова «Строй, сейчас» написаны сверху и снизу плаката."
	icon_state = "nri_engineer"

/obj/structure/sign/poster/contraband/nri_radar
	name = "Imperial navy enlistment poster"
	desc = "Вступите в имперский флот сегодня! Посмотрите на галактику, стреляйте в соляриев, получите посттравматическое стрессовое расстройство!"
	icon_state = "nri_radar"

/obj/structure/sign/poster/official
	poster_item_name = "motivational poster"
	poster_item_desc = "An official Nanotrasen-issued poster to foster a compliant and obedient workforce. It comes with state-of-the-art adhesive backing, for easy pinning to any vertical surface."
	poster_item_icon_state = "rolled_legit"

/obj/structure/sign/poster/official/random
	name = "random official poster"
	random_basetype = /obj/structure/sign/poster/official
	icon_state = "random_official"
	never_random = TRUE

/obj/structure/sign/poster/official/here_for_your_safety
	name = "Here For Your Safety"
	desc = "Плакат, прославляющий силы безопасности станции."
	icon_state = "poster_safety"

/obj/structure/sign/poster/official/nanotrasen_logo
	name = "Nanotrasen Logo"
	desc = "Плакат с изображением логотипа НаноТрейзен."
	icon_state = "poster_nanotrasen"

/obj/structure/sign/poster/official/cleanliness
	name = "Cleanliness"
	desc = "Плакат, предупреждающий об опасности плохой гигиены."
	icon_state = "poster_clean"

/obj/structure/sign/poster/official/help_others
	name = "Help Others"
	desc = "Плакат, призывающий вас помочь другим членам экипажа."
	icon_state = "poster_help"

/obj/structure/sign/poster/official/build
	name = "Build"
	desc = "Плакат, прославляющий инженерный коллектив."
	icon_state = "poster_build"

/obj/structure/sign/poster/official/bless_this_spess
	name = "Bless This Spess"
	desc = "Плакат, благословляющий эту местность."
	icon_state = "poster_spess"

/obj/structure/sign/poster/official/science
	name = "Science"
	desc = "Плакат с изображением атома."
	icon_state = "poster_science"

/obj/structure/sign/poster/official/ian
	name = "Ian"
	desc = "Арф арф. Да."
	icon_state = "poster_ian"

/obj/structure/sign/poster/official/obey
	name = "Obey"
	desc = "Плакат, призывающий зрителя подчиняться власти."
	icon_state = "poster_obey"

/obj/structure/sign/poster/official/walk
	name = "Walk"
	desc = "Плакат, призывающий зрителя идти, а не бежать."
	icon_state = "poster_walk"

/obj/structure/sign/poster/official/state_laws
	name = "State Laws"
	desc = "Плакат, призывающий зрителя опасаться кремниевых подрывных действий."
	icon_state = "poster_silicons"

/obj/structure/sign/poster/official/love_ian
	name = "Love Ian"
	desc = "Йен — это любовь, Йен — это жизнь."
	icon_state = "poster_doggy"

/obj/structure/sign/poster/official/space_cops
	name = "Space Cops."
	desc = "Плакат, рекламирующий телешоу «Космические полицейские»."
	icon_state = "poster_cops"

/obj/structure/sign/poster/official/ue_no
	name = "Ue No."
	desc = "Эта штука вся на японском."
	icon_state = "poster_anime"

/obj/structure/sign/poster/official/get_your_legs
	name = "Get Your LEGS"
	desc = "НОГИ: Лидерство, Опыт, Гений, Подчинение."
	icon_state = "poster_legs"

/obj/structure/sign/poster/official/do_not_question
	name = "Do Not Question"
	desc = "Плакат, призывающий зрителя не спрашивать о вещах, которые ему не следует знать."
	icon_state = "poster_question"

/obj/structure/sign/poster/official/work_for_a_future
	name = "Work For A Future"
	desc = " Плакат, призывающий вас работать ради своего будущего."
	icon_state = "poster_future"

/obj/structure/sign/poster/official/soft_cap_pop_art
	name = "Soft Cap Pop Art"
	desc = "Плакат-перепечатка какого-то дешевого поп-арта."
	icon_state = "poster_art"

/obj/structure/sign/poster/official/safety_internals
	name = "Safety: Internals"
	desc = "Плакат, инструктирующий зрителя носить внутренние приспособления в редких средах, где нет кислорода или воздух становится токсичным."
	icon_state = "poster_internals"

/obj/structure/sign/poster/official/safety_eye_protection
	name = "Safety: Eye Protection"
	desc = "Плакат, инструктирующий зрителя носить защитные очки при работе с химикатами, дымом или ярким светом."
	icon_state = "poster_goggles"

/obj/structure/sign/poster/official/safety_report
	name = "Safety: Report"
	desc = "Плакат, предлагающий зрителю сообщать о подозрительной деятельности силам безопасности."
	icon_state = "poster_warden"

/obj/structure/sign/poster/official/report_crimes
	name = "Report Crimes"
	desc = "Плакат, призывающий незамедлительно сообщать сотрудникам службы безопасности станции о преступлениях или подстрекательстве к мятежу."
	icon_state = "poster_crimes"

/obj/structure/sign/poster/official/ion_rifle
	name = "I-I91"
	desc = "Плакат с изображением запатентованного НаноТрейзен портативного ионного проектора высокой плотности I-I91. Какой глоток."
	icon_state = "poster_ion"

/obj/structure/sign/poster/official/foam_force_ad
	name = "Foam Force Ad"
	desc = "Foam Force, это пена или пена!"
	icon_state = "poster_toys"

/obj/structure/sign/poster/official/cohiba_robusto_ad
	name = "Cohiba Robusto Ad"
	desc = "Cohiba Robusto – элитная сигара."
	icon_state = "poster_cohiba"

/obj/structure/sign/poster/official/anniversary_vintage_reprint
	name = "50th Anniversary Vintage Reprint"
	desc = "Перепечатка плаката 2505 года, посвященного 50-летию компании Nanoposters Manufacturing, дочерней компании НаноТрейзен."
	icon_state = "poster_vintage"

/obj/structure/sign/poster/official/fruit_bowl
	name = "Fruit Bowl"
	desc = " Просто, но впечатляюще."
	icon_state = "poster_bowl"

/obj/structure/sign/poster/official/pda_ad
	name = "PDA Ad"
	desc = "Плакат, рекламирующий новейшие КПК от поставщиков НаноТрейзен."
	icon_state = "poster_pda"

/obj/structure/sign/poster/official/pda_ad600
	name = "NT PDA600 Ad"
	desc = "Плакат, рекламирующий старый уцененный НаноТрейзен КПК. Это старая модель 600, у нее маленький экран, проблемы с безопасностью и сетью."
	icon_state = "poster_retro"

/obj/structure/sign/poster/official/pda_ad800
	name = "NT PDA800 Ad"
	desc = "Реклама старой модели НаноТрейзен КПК. В модели 800 исправлено множество недостатков безопасности, которые были у модели 600; у него также был большой сенсорный экран и картриджи с возможностью горячей замены."
	icon_state = "poster_classic"

/obj/structure/sign/poster/official/enlist
	name = "Enlist"
	desc = "Запишитесь в резерв НаноТрейзен Яннисари уже сегодня!"
	icon_state = "poster_enlist"

/obj/structure/sign/poster/official/nanomichi_ad
	name = "Nanomichi Ad"
	desc = " Плакат, рекламирующий аудиокассеты бренда Nanomichi."
	icon_state = "poster_nanomichi"

/obj/structure/sign/poster/official/twelve_gauge
	name = "12 Gauge"
	desc = "Плакат, хвастающийся превосходством патронов для дробовика 12-го калибра."
	icon_state = "poster_shotgun"

/obj/structure/sign/poster/official/high_class_martini
	name = "High-Class Martini"
	desc = "Я сказал тебе встряхнуть его, не перемешивая."
	icon_state = "poster_martini"

/obj/structure/sign/poster/official/the_owl
	name = "The Owl"
	desc = "Сова сделает все возможное, чтобы защитить станцию. Вы будете?"
	icon_state = "poster_owl"

/obj/structure/sign/poster/official/no_erp
	name = "No ERP"
	desc = "Этот плакат напоминает съемочной группе, что на станциях НаноТрейзен запрещены эротика, изнасилование и порнография."
	icon_state = "poster_noerp"
	never_random = TRUE // BLUEMOON ADD

/obj/structure/sign/poster/official/wtf_is_co2
	name = "Carbon Dioxide"
	desc = "Этот информационный плакат рассказывает зрителю, что такое углекислый газ."
	icon_state = "poster_what"

/obj/structure/sign/poster/official/spiderlings
	name = "Spiderlings"
	desc = "Этот плакат информирует команду об опасности, которую представляют паучки."
	icon_state = "poster_spiderlings"

/obj/structure/sign/poster/official/fashion
	name = "Fashion!"
	desc = "Реклама популярного журнала мод «Мода!», изображающая женщину в черном платье с золотой отделкой, в волосах у нее также красный мак."
	icon_state = "poster_fashion"

/obj/structure/sign/poster/official/hydro_ad
	name = "Hydroponics Tray"
	desc = "Реклама лотков для гидропоники. Ботанический отдел Космической станции 13 использует немного более новую модель, но принципы те же. Слева направо: зеленый цвет означает, что растение погибло, красный означает, что растение нездорово, мигающий красный означает наличие вредителей или сорняков, желтый означает, что растению необходимо питание, а синий означает, что растению нужна вода."
	icon_state = "poster_hydroponics"

/obj/structure/sign/poster/official/medical_green_cross
	name = "Medical"
	desc = "Зеленый крест, один из межпланетных символов здоровья и помощи. Вверху есть куча общих языков с переводами." // Didn't the American Heart Foundation trademark red crosses? I'm playing it safe with green, not that they'll notice spacegame13 poster.
	icon_state = "poster_medical"

/obj/structure/sign/poster/official/nt_storm_officer
	name = "NT Storm Ad"
	desc = "Реклама НаноТрейзен Шторм. Премиальный пехотный шлем. Офицерский вариант. У меня лучшее радио, лучшее программное обеспечение HUD и лучшие датчики наведения."
	icon_state = "poster_stormy"

/obj/structure/sign/poster/official/nt_storm
	name = "NT Storm Ad"
	desc = "Реклама НаноТрейзен Шторм. Пехотный шлем премиум-класса. Он оснащен ребризером и полностью закрывает голову для использования в суровых условиях, где воздух не всегда безопасен для дыхания."
	icon_state = "poster_stormier"

/obj/structure/sign/poster/official/mothhardhats
	name = "Safety Moth - Hardhats"
	desc = "В этом информационном плакате используется Safety Moth(TM), призывающий зрителя носить каски в опасных зонах. Это как лампа для твоей головы!"
	icon_state = "poster_mothhardhats"

/obj/structure/sign/poster/official/mothpiping
	name = "Safety Moth - Piping"
	desc = "В этом информационном плакате используется Safety Moth(TM), чтобы сообщить специалистам по атмосфере, какие типы трубопроводов следует использовать. Правильное размещение труб предотвращает плохую производительность!"
	icon_state = "poster_mothpiping"

/obj/structure/sign/poster/official/mothsmokey
	name = "Safety Moth - Smokey?"
	desc = "В этом информационном плакате используется Safety Moth(TM) для пропаганды безопасного обращения с плазмой или для привлечения экипажа к борьбе с плазменными пожарами. Мы не можем сказать."
	icon_state = "poster_mothsmokey"

/obj/structure/sign/poster/official/mothsupermatter
	name = "Safety Moth - Supermatter"
	desc = "В этом информационном плакате используется Safety Moth(TM) для продвижения надлежащего оборудования для обеспечения безопасности при работе рядом с суперматерией Crystal."
	icon_state = "poster_mothsupermatter"

/obj/structure/sign/poster/official/mothdelamination
	name = "Safety Moth - Delamination Safety Precautions"
	desc = "В этом информационном плакате используется Safety Moth(TM), чтобы сказать зрителю, что ему следует прятаться в шкафчиках, когда суперматерия Crystal расслаивается. Бегство может быть лучшей стратегией."
	icon_state = "poster_mothdelamination"

/obj/structure/sign/poster/official/mothboh
	name = "Safety Moth - BoH"
	desc = "В этом информационном плакате используется Safety Moth(TM), чтобы информировать зрителя об опасностях, связанных с мешками для хранения."
	icon_state = "poster_mothbluespace"

/obj/structure/sign/poster/official/mothmethethamphetamine
	name = "Safety Moth - Methamphetamine"
	desc = "В этом информационном плакате используется Safety Moth(TM), чтобы убедить зрителя получить одобрение CMO, прежде чем готовить метамфетамин. Тебе даже не следует этого делать."
	icon_state = "poster_mothmethamphetamine"

/obj/structure/sign/poster/official/mothepinephrine
	name = "Safety Moth - Epinephrine"
	desc = "В этом информационном плакате используется Safety Moth(TM), чтобы сообщить зрителю, что нужно помочь раненым/умершим членам экипажа с помощью инъекторов адреналина."
	icon_state = "poster_mothepinephrine"

/obj/structure/sign/poster/official/poster_vulp8
	name = "NT Vulp"
	desc = "Плакат с изображением знаменитой мегакорпорации НаноТрейзен в образе вульпканина. На нем есть логотип НаноТрейзен."
	icon_state = "poster_vulp8"

/obj/structure/sign/poster/official/spiders
	name = "Spider Risk"
	desc = "Плакат с подробным описанием того, что делать, если замечены гигантские пауки."
	icon_state = "poster_spiders"

////

/obj/structure/sign/poster/contraband/bread
	name = "Love"
	desc = "Всеобщий любимый хлеб в космосе."
	icon_state = "poster_bread"

/obj/structure/sign/poster/contraband/woof
	name = "Woof"
	desc = "Эмма, надежная лиса гауптвахты."
	icon_state = "poster_woof"

/obj/structure/sign/poster/contraband/slep
	name = "Sleep"
	desc = "Реклама здорового сна с милой лисой."
	icon_state = "poster_slep"

/obj/structure/sign/poster/contraband/vulp1
	name = "Vulpes"
	desc = "Похоже на рекламу фильма про вульпканинов."
	icon_state = "poster_vulp1"

/obj/structure/sign/poster/contraband/vulp2
	name = "Vulp Beer"
	desc = "На этом плакате написано: «Вульпы, сиськи и пиво!». Вероятно, новая рекламная компания Space Beer."
	icon_state = "poster_vulp2"

/obj/structure/sign/poster/contraband/vulp3
	name = "Vulp Medical"
	desc = "Белый вульпканин на фоне зеленого креста, одного из межпланетных символов здоровья и помощи."
	icon_state = "poster_vulp3"

/obj/structure/sign/poster/contraband/vulp4
	name = "White Wolf Aiko"
	desc = "Белоснежная вульпиниха в тёмных стрингах. Присмотревшись, вы обнаружили цену в Девятьсот Тысяч Кредитов на Универсального Клона Айко."
	icon_state = "poster_vulp4"

/obj/structure/sign/poster/contraband/vulp5
	name = "Vulptide"
	desc = "Мятежный плакат, символизирующий солидарность вульпканинов и помощников."
	icon_state = "poster_vulp5"

/obj/structure/sign/poster/contraband/vulp6
	name = "Vulp Hacking Guide"
	desc = "На этом плакате изображен вулп, взламывающий шлюз где-то в технических туннелях."
	icon_state = "poster_vulp6"

/obj/structure/sign/poster/contraband/vulp7
	name = "Syndie Vulp"
	desc = "Плакат, изображающий печально известный преступный конгломерат в виде обнаженного вульпканина. На нем есть эмблема Синдиката."
	icon_state = "poster_vulp7"

/obj/structure/sign/poster/contraband/hiding
	name = "Hiding"
	desc = "Плакат, показывающий человека, прячущегося в чулане.."
	icon_state = "hiding"

/obj/structure/sign/poster/contraband/fox
	name = "Fox"
	desc = "На этом плакате изображена серьезно выглядящая лиса."
	icon_state = "fox"

/obj/structure/sign/poster/contraband/panties
	name = "Panties"
	desc = "На этом непристойном плакате изображен полуобнаженный вульпканин."
	icon_state = "panties"

/obj/structure/sign/poster/contraband/stockings
	name = "Stockings"
	desc = "Плакат, рекламирующий новую коллекцию нижнего белья Vulp's Secret."
	icon_state = "stockings"

/obj/structure/sign/poster/contraband/paws
	name = "Paws"
	desc = "На этом непристойном плакате изображена вульпканина, готовящаяся к спариванию."
	icon_state = "paws"

/obj/structure/sign/poster/contraband/joy //bluemoon add
	name = "Happiness Pill"
	desc = "Погрузизь в мир счастья."
	icon_state = "joy"

#undef PLACE_SPEED
