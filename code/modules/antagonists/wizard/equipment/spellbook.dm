#define SPELL_CATEGORY_OFFENSIVE "Offensive"
#define SPELL_CATEGORY_DEFEND "Defensive"
#define SPELL_CATEGORY_ASSIST "Assistance"
#define SPELL_CATEGORY_MOBILITY "Mobility"
#define SPELL_CATEGORY_RITUAL "Rituals"
#define SPELLCATEGORY_CHALLENGES "Challenges"

/datum/spellbook_entry
	var/name = "Entry Name"

	var/spell_type = null
	var/desc = ""
	var/category = SPELL_CATEGORY_OFFENSIVE
	var/cost = 2
	var/refundable = 1
	var/surplus = -1 // -1 for infinite, not used by anything atm
	var/obj/effect/proc_holder/spell/S = null //Since spellbooks can be used by only one person anyway we can track the actual spell
	var/buy_word = "Learn"
	var/limit //used to prevent a spellbook_entry from being bought more than X times with one wizard spellbook
	var/list/no_coexistance_typecache //Used so you can't have specific spells together
	var/dynamic_requirement = 0 // How high the threat level needs to be for purchasing in dynamic.

/datum/spellbook_entry/New()
	..()
	no_coexistance_typecache = typecacheof(no_coexistance_typecache)

/datum/spellbook_entry/proc/IsAvailible() // For config prefs / gamemode restrictions - these are round applied
	if(istype(SSticker.mode,/datum/game_mode/dynamic))
		var/datum/game_mode/dynamic/mode = SSticker.mode
		if(dynamic_requirement > 0 && mode.threat_level < dynamic_requirement)
			return FALSE
	else if(istype(SSticker.mode,/datum/game_mode/extended) && dynamic_requirement)
		return FALSE
	return TRUE

/datum/spellbook_entry/proc/CanBuy(mob/living/carbon/human/user,obj/item/spellbook/book) // Specific circumstances
	if(book.uses<cost || limit == 0)
		return FALSE
	for(var/spell in user.mind.spell_list)
		if(is_type_in_typecache(spell, no_coexistance_typecache))
			return FALSE
	return TRUE

/datum/spellbook_entry/proc/Buy(mob/living/carbon/human/user,obj/item/spellbook/book) //return TRUE on success
	if(!S || QDELETED(S))
		S = new spell_type()
	//Check if we got the spell already
	for(var/obj/effect/proc_holder/spell/aspell in user.mind.spell_list)
		if(initial(S.name) == initial(aspell.name)) // Not using directly in case it was learned from one spellbook then upgraded in another
			if(aspell.spell_level >= aspell.level_max)
				to_chat(user,  "<span class='warning'>This spell cannot be improved further.</span>")
				return FALSE
			else
				aspell.name = initial(aspell.name)
				aspell.spell_level++
				aspell.charge_max = round(initial(aspell.charge_max) - aspell.spell_level * (initial(aspell.charge_max) - aspell.cooldown_min)/ aspell.level_max)
				if(aspell.charge_max < aspell.charge_counter)
					aspell.charge_counter = aspell.charge_max
				switch(aspell.spell_level)
					if(1)
						to_chat(user, "<span class='notice'>You have improved [aspell.name] into Efficient [aspell.name].</span>")
						aspell.name = "Efficient [aspell.name]"
					if(2)
						to_chat(user, "<span class='notice'>You have further improved [aspell.name] into Quickened [aspell.name].</span>")
						aspell.name = "Quickened [aspell.name]"
					if(3)
						to_chat(user, "<span class='notice'>You have further improved [aspell.name] into Free [aspell.name].</span>")
						aspell.name = "Free [aspell.name]"
					if(4)
						to_chat(user, "<span class='notice'>You have further improved [aspell.name] into Instant [aspell.name].</span>")
						aspell.name = "Instant [aspell.name]"
				if(aspell.spell_level >= aspell.level_max)
					to_chat(user, "<span class='notice'>This spell cannot be strengthened any further.</span>")
				if(!is_antag_training_atom(book))
					SSblackbox.record_feedback("nested tally", "wizard_spell_improved", 1, list("[name]", "[aspell.spell_level]"))
				return TRUE
	//No same spell found - just learn it
	if(!is_antag_training_atom(book))
		SSblackbox.record_feedback("tally", "wizard_spell_learned", 1, name)
	user.mind.AddSpell(S)
	to_chat(user, "<span class='notice'>You have learned [S.name].</span>")
	return TRUE

/datum/spellbook_entry/proc/CanRefund(mob/living/carbon/human/user,obj/item/spellbook/book)
	if(!refundable)
		return FALSE
	if(!S)
		S = new spell_type()
	for(var/obj/effect/proc_holder/spell/aspell in user.mind.spell_list)
		if(initial(S.name) == initial(aspell.name))
			return TRUE
	return FALSE

/datum/spellbook_entry/proc/Refund(mob/living/carbon/human/user,obj/item/spellbook/book) //return point value or -1 for failure
	var/area/wizard_station/A = GLOB.areas_by_type[/area/wizard_station]
	if(!is_antag_training_atom(book) && !(user in A.contents))
		to_chat(user, "<span class='warning'>You can only refund spells at the wizard lair</span>")
		return -1
	if(!S)
		S = new spell_type()
	var/spell_levels = 0
	for(var/obj/effect/proc_holder/spell/aspell in user.mind.spell_list)
		if(initial(S.name) == initial(aspell.name))
			spell_levels = aspell.spell_level
			user.mind.spell_list.Remove(aspell)
			qdel(S)
			return cost * (spell_levels+1)
	return -1
/datum/spellbook_entry/proc/GetInfo()
	if(!S)
		S = new spell_type()
	var/dat =""
	dat += "<b>[initial(S.name)]</b>"
	if(S.charge_type == "recharge")
		dat += " Cooldown:[S.charge_max/10]"
	dat += " Cost:[cost]<br>"
	dat += "<i>[S.desc][desc]</i><br>"
	dat += "[S.clothes_req & SPELL_WIZARD_GARB ? "Needs wizard garb" : "Can be cast without wizard garb"]<br>"
	return dat

/datum/spellbook_entry/fireball
	name = "Fireball"
	spell_type = /obj/effect/proc_holder/spell/aimed/fireball

/datum/spellbook_entry/spell_cards
	name = "Spell Cards"
	spell_type = /obj/effect/proc_holder/spell/aimed/spell_cards

/datum/spellbook_entry/rod_form
	name = "Rod Form"
	spell_type = /obj/effect/proc_holder/spell/targeted/rod_form

/datum/spellbook_entry/magicm
	name = "Magic Missile"
	spell_type = /obj/effect/proc_holder/spell/targeted/projectile/magic_missile
	category = SPELL_CATEGORY_DEFEND

/datum/spellbook_entry/alive_bones
	name = "Alive bones"
	spell_type = /obj/effect/proc_holder/spell/targeted/touch/alive_bones

/datum/spellbook_entry/disintegrate
	name = "Disintegrate"
	spell_type = /obj/effect/proc_holder/spell/targeted/touch/disintegrate

/datum/spellbook_entry/nuclearfist
	name = "Nuclear Fist"
	spell_type = /obj/effect/proc_holder/spell/targeted/touch/nuclear_fist

/datum/spellbook_entry/disabletech
	name = "Disable Tech"
	spell_type = /obj/effect/proc_holder/spell/targeted/emplosion/disable_tech
	category = SPELL_CATEGORY_DEFEND
	cost = 1

/datum/spellbook_entry/repulse
	name = "Repulse"
	spell_type = /obj/effect/proc_holder/spell/aoe_turf/repulse
	category = SPELL_CATEGORY_DEFEND

/datum/spellbook_entry/lightningPacket
	name = "Lightning bolt!  Lightning bolt!"
	spell_type = /obj/effect/proc_holder/spell/targeted/conjure_item/spellpacket
	category = SPELL_CATEGORY_DEFEND

/datum/spellbook_entry/timestop
	name = "Time Stop"
	spell_type = /obj/effect/proc_holder/spell/aoe_turf/timestop
	category = SPELL_CATEGORY_DEFEND

/datum/spellbook_entry/smoke
	name = "Smoke"
	spell_type = /obj/effect/proc_holder/spell/targeted/smoke
	category = SPELL_CATEGORY_DEFEND
	cost = 1

/datum/spellbook_entry/blind
	name = "Blind"
	spell_type = /obj/effect/proc_holder/spell/pointed/trigger/blind
	cost = 1

/datum/spellbook_entry/mindswap
	name = "Mindswap"
	spell_type = /obj/effect/proc_holder/spell/pointed/mind_transfer
	category = SPELL_CATEGORY_MOBILITY

/datum/spellbook_entry/forcewall
	name = "Force Wall"
	spell_type = /obj/effect/proc_holder/spell/targeted/forcewall
	category = SPELL_CATEGORY_DEFEND
	cost = 1

/datum/spellbook_entry/blink
	name = "Blink"
	spell_type = /obj/effect/proc_holder/spell/targeted/turf_teleport/blink
	category = SPELL_CATEGORY_MOBILITY

/datum/spellbook_entry/teleport
	name = "Teleport"
	spell_type = /obj/effect/proc_holder/spell/targeted/area_teleport/teleport
	category = SPELL_CATEGORY_MOBILITY

/datum/spellbook_entry/mutate
	name = "Mutate"
	spell_type = /obj/effect/proc_holder/spell/targeted/genetic/mutate

/datum/spellbook_entry/mantra
	name = "Inner Mantra"
	spell_type = /obj/effect/proc_holder/spell/self/mantra

/datum/spellbook_entry/jaunt
	name = "Ethereal Jaunt"
	spell_type = /obj/effect/proc_holder/spell/targeted/ethereal_jaunt
	category = SPELL_CATEGORY_MOBILITY

/datum/spellbook_entry/knock
	name = "Knock"
	spell_type = /obj/effect/proc_holder/spell/aoe_turf/knock
	category = SPELL_CATEGORY_MOBILITY
	cost = 1

/datum/spellbook_entry/fleshtostone
	name = "Flesh to Stone"
	spell_type = /obj/effect/proc_holder/spell/targeted/touch/flesh_to_stone

/datum/spellbook_entry/summonitem
	name = "Summon Item"
	spell_type = /obj/effect/proc_holder/spell/targeted/summonitem
	category = SPELL_CATEGORY_ASSIST
	cost = 1

/datum/spellbook_entry/lichdom
	name = "Bind Soul"
	spell_type = /obj/effect/proc_holder/spell/targeted/lichdom
	category = SPELL_CATEGORY_DEFEND

/datum/spellbook_entry/teslablast
	name = "Tesla Blast"
	spell_type = /obj/effect/proc_holder/spell/targeted/tesla

/datum/spellbook_entry/lightningbolt
	name = "Lightning Bolt"
	spell_type = /obj/effect/proc_holder/spell/aimed/lightningbolt
	cost = 3

/datum/spellbook_entry/lightningbolt/Buy(mob/living/carbon/human/user,obj/item/spellbook/book) //return TRUE on success
	. = ..()
	ADD_TRAIT(user, TRAIT_TESLA_SHOCKIMMUNE, "lightning_bolt_spell")

/datum/spellbook_entry/lightningbolt/Refund(mob/living/carbon/human/user, obj/item/spellbook/book)
	. = ..()
	REMOVE_TRAIT(user, TRAIT_TESLA_SHOCKIMMUNE, "lightning_bolt_spell")

/datum/spellbook_entry/infinite_guns
	name = "Lesser Summon Guns"
	spell_type = /obj/effect/proc_holder/spell/targeted/infinite_guns/gun
	cost = 3
	no_coexistance_typecache = /obj/effect/proc_holder/spell/targeted/infinite_guns/arcane_barrage

/datum/spellbook_entry/arcane_barrage
	name = "Arcane Barrage"
	spell_type = /obj/effect/proc_holder/spell/targeted/infinite_guns/arcane_barrage
	cost = 3
	no_coexistance_typecache = /obj/effect/proc_holder/spell/targeted/infinite_guns/gun

/datum/spellbook_entry/barnyard
	name = "Barnyard Curse"
	spell_type = /obj/effect/proc_holder/spell/pointed/barnyardcurse

/datum/spellbook_entry/cluwne
	name = "Cluwne Curse"
	spell_type = /obj/effect/proc_holder/spell/targeted/cluwnecurse

/datum/spellbook_entry/charge
	name = "Charge"
	spell_type = /obj/effect/proc_holder/spell/targeted/charge
	category = SPELL_CATEGORY_ASSIST
	cost = 1

/datum/spellbook_entry/shapeshift
	name = "Wild Shapeshift"
	spell_type = /obj/effect/proc_holder/spell/targeted/shapeshift
	category = SPELL_CATEGORY_ASSIST
	cost = 1

/datum/spellbook_entry/spacetime_dist
	name = "Spacetime Distortion"
	spell_type = /obj/effect/proc_holder/spell/spacetime_dist
	category = SPELL_CATEGORY_DEFEND
	cost = 1

/datum/spellbook_entry/the_traps
	name = "The Traps!"
	spell_type = /obj/effect/proc_holder/spell/aoe_turf/conjure/the_traps
	category = SPELL_CATEGORY_DEFEND
	cost = 1

/datum/spellbook_entry/summonsoap
	name = "Summon Soap"
	spell_type = /obj/effect/proc_holder/spell/targeted/conjure_item/soap
	category = SPELL_CATEGORY_DEFEND
	cost = 1


/datum/spellbook_entry/item
	name = "Buy Item"
	refundable = 0
	buy_word = "Summon"
	var/item_path= null

/datum/spellbook_entry/item/Buy(mob/living/carbon/human/user,obj/item/spellbook/book)
	new item_path(get_turf(user))
	if(!is_antag_training_atom(book))
		SSblackbox.record_feedback("tally", "wizard_spell_learned", 1, name)
	return TRUE

/datum/spellbook_entry/item/GetInfo()
	var/dat =""
	dat += "<b>[name]</b>"
	dat += " Cost:[cost]<br>"
	dat += "<i>[desc]</i><br>"
	if(surplus>=0)
		dat += "[surplus] left.<br>"
	return dat

/datum/spellbook_entry/item/timestop_katana
	name = "Temporal Katana"
	desc = "Катана с необычным балансом, укреплённая для парирования и наполненная временной аномалией. Успешный ответный удар сокрушителен для неподготовленного противника."
	item_path = /obj/item/katana/timestop

/datum/spellbook_entry/item/staffchange
	name = "Staff of Change"
	desc = "Артефакт, выпускающий сгустки переливчатой энергии, которые меняют саму форму цели."
	item_path = /obj/item/gun/magic/staff/change
	dynamic_requirement = 50

/datum/spellbook_entry/item/staffanimation
	name = "Staff of Animation"
	desc = "Магический посох, стреляющий потусторонней энергией и оживляющий неодушевлённые предметы. На машины эта магия не действует."
	item_path = /obj/item/gun/magic/staff/animate
	category = SPELL_CATEGORY_ASSIST

/datum/spellbook_entry/item/staffchaos
	name = "Staff of Chaos"
	desc = "Капризный инструмент, способный без всякой логики выпускать самые разные заклинания. Не рекомендуется применять его к тем, кто вам дорог."
	item_path = /obj/item/gun/magic/staff/chaos

/datum/spellbook_entry/item/staffnuclear
	name = "Staff of Nuclear Bomb"
	desc = "Федерация Космических Магов запатентовала Ядерные Бомбы ещё задолго до их появления среди так называемых технологий. И мы с лёгкостью это докажем!"
	item_path = /obj/item/gun/magic/wand/nuclear
	dynamic_requirement = 80
	cost = 5

/datum/spellbook_entry/item/staffnuclear/Buy(mob/living/carbon/human/user,obj/item/spellbook/book)
	. =..()
	if(.)
		priority_announce("Мы легализовали Ядерные Бомбы и сейчас мы покажем вам результат наших стараний.", title = "Космическая Федерация Магов", sound = 'sound/machines/nuclear_bomb_announcment.ogg', has_important_message = TRUE)
	return .

/datum/spellbook_entry/item/spellblade
	name = "Spellblade"
	desc = "Меч, выпускающий энергетические заряды, отрывающие цели конечности."
	item_path = /obj/item/gun/magic/staff/spellblade

/datum/spellbook_entry/item/staffdoor
	name = "Staff of Door Creation"
	desc = "Необычный посох, превращающий цельный металл в изящные двери. Поможет перемещаться, если другого транспорта нет. Не действует на стекло."
	item_path = /obj/item/gun/magic/staff/door
	cost = 1
	category = SPELL_CATEGORY_MOBILITY

/datum/spellbook_entry/item/staffhealing
	name = "Staff of Healing"
	desc = "Альтруистичный посох, исцеляющий увечных и поднимающий мёртвых."
	item_path = /obj/item/gun/magic/staff/healing
	cost = 1
	category = SPELL_CATEGORY_DEFEND

/datum/spellbook_entry/item/lockerstaff
	name = "Staff of the Locker"
	desc = "Посох, стреляющий шкафчиками. По пути он поглощает всех, в кого попадёт, оставляя за собой заваренный шкафчик с вашими жертвами."
	item_path = /obj/item/gun/magic/staff/locker
	category = SPELL_CATEGORY_DEFEND

/datum/spellbook_entry/item/scryingorb
	name = "Scrying Orb"
	desc = "Раскалённая сфера потрескивающей энергии. Позволяет покинуть тело при жизни и без труда шпионить за станцией. Покупка также навсегда дарует рентгеновское зрение."
	item_path = /obj/item/scrying
	category = SPELL_CATEGORY_DEFEND

/datum/spellbook_entry/item/soulstones
	name = "Six Soul Stone Shards and the spell Artificer"
	desc = "Осколки Камня Душ — древние инструменты для захвата и использования душ умирающих и мёртвых. Заклинание «Артификатор» позволяет создавать магические машины, которыми смогут управлять пойманные души."
	item_path = /obj/item/storage/belt/soulstone/full
	category = SPELL_CATEGORY_ASSIST

/datum/spellbook_entry/item/soulstones/Buy(mob/living/carbon/human/user,obj/item/spellbook/book)
	. =..()
	if(.)
		user.mind.AddSpell(new /obj/effect/proc_holder/spell/aoe_turf/conjure/construct(null))
	return .

/datum/spellbook_entry/item/necrostone
	name = "A Necromantic Stone"
	desc = "Некромантический камень способен воскресить троих умерших в виде скелетов-прислужников, подчиняющихся вашим приказам."
	item_path = /obj/item/necromantic_stone
	category = SPELL_CATEGORY_ASSIST

/datum/spellbook_entry/item/wands
	name = "Wand Assortment"
	desc = "Набор посохов для самых разных задач. Заряды ограничены, расходуйте их бережно. В комплекте удобный пояс."
	item_path = /obj/item/storage/belt/wands/full
	category = SPELL_CATEGORY_DEFEND
	dynamic_requirement = 60
	cost = 3

/datum/spellbook_entry/item/armor
	name = "Mastercrafted Armor Set"
	desc = "Артефактный доспех, позволяющий колдовать и лучше защищающий от атак и космического вакуума."
	item_path = /obj/item/clothing/suit/space/hardsuit/wizard
	category = SPELL_CATEGORY_DEFEND

/datum/spellbook_entry/item/mod
	name = "Magic MODsuit"
	desc = "Зачарованный MOD с щитом и возможностью колдовать. Привязывается к владельцу при призыве; чужой носитель будет стёрт из временной линии."
	item_path = /obj/item/mod/control/pre_equipped/mage
	category = SPELL_CATEGORY_DEFEND
	cost = 3

/datum/spellbook_entry/item/armor/Buy(mob/living/carbon/human/user,obj/item/spellbook/book)
	. = ..()
	if(.)
		new /obj/item/clothing/shoes/sandal/magic(get_turf(user)) //In case they've lost them.
		new /obj/item/clothing/gloves/color/purple(get_turf(user))//To complete the outfit

/datum/spellbook_entry/item/contract
	name = "Contract of Apprenticeship"
	desc = "Магический контракт, обязывающий ученика-волшебника служить вам. Используйте его, чтобы призвать ученика к себе."
	item_path = /obj/item/antag_spawner/contract
	category = SPELL_CATEGORY_ASSIST
	dynamic_requirement = 50

/datum/spellbook_entry/item/plasmafist
	name = "Plasma Fist"
	desc = "Запретное боевое искусство, основанное на бурлящей силе плазмы. Освойте древнюю мощь."
	item_path = /obj/item/book/granter/martial/plasma_fist
	cost = 2

/datum/spellbook_entry/item/guardian
	name = "Guardian Deck"
	desc = "Колода карт Таро, способная связать с вашим телом личного хранителя. Хранители бывают разных типов, но каждый из них будет перенаправлять на вас часть получаемого урона. \
	Не стоит покупать колоду, если у вас есть возможность меняться телами с другими."
	item_path = /obj/item/guardiancreator/choose/wizard
	category = SPELL_CATEGORY_ASSIST

/datum/spellbook_entry/item/guardian/Buy(mob/living/carbon/human/user,obj/item/spellbook/book)
	. = ..()
	if(.)
		new /obj/item/paper/guides/antag/guardian/wizard(get_turf(user))

/datum/spellbook_entry/item/bloodbottle
	name = "Bottle of Blood"
	desc = "Бутылка крови, наполненной магией. Если разбить её, запах привлечёт существ из других измерений. Будьте осторожны: призванные кровавой магией создания убивают без разбора, и вы сами можете стать жертвой."
	item_path = /obj/item/antag_spawner/slaughter_demon
	limit = 2
	category = SPELL_CATEGORY_ASSIST
	dynamic_requirement = 60

/datum/spellbook_entry/item/hugbottle
	name = "Bottle of Tickles"
	desc = "Бутылка магического веселья. Если разбить её, запах привлечёт очаровательных существ из других измерений. Они похожи на демонов резни, но не убивают жертв навсегда, а помещают их в межпространственное объятие, откуда те освободятся после смерти демона. Хаотично, но в целом безвредно. Хотя реакция экипажа может оказаться весьма разрушительной."
	item_path = /obj/item/antag_spawner/slaughter_demon/laughter
	cost = 1 //non-destructive; it's just a jape, sibling!
	limit = 3
	category = SPELL_CATEGORY_ASSIST
	dynamic_requirement = 40

/datum/spellbook_entry/item/mjolnir
	name = "Mjolnir"
	desc = "Могучий молот, одолженный у Тора, бога грома. Он потрескивает от едва сдерживаемой силы."
	item_path = /obj/item/mjollnir

/datum/spellbook_entry/item/singularity_hammer
	name = "Singularity Hammer"
	desc = "Молот, создающий в месте удара невероятно мощное гравитационное поле и притягивающий к точке удара всё вокруг."
	item_path = /obj/item/singularityhammer

/datum/spellbook_entry/item/battlemage
	name = "Battlemage Armour"
	desc = "Зачарованный доспех, защищённый мощным щитом. Щит полностью поглощает двадцать атак, после чего истощается."
	item_path = /obj/item/clothing/suit/space/hardsuit/shielded/wizard
	limit = 1
	cost = 3
	category = SPELL_CATEGORY_DEFEND

/datum/spellbook_entry/item/warpwhistle
	name = "Warp Whistle"
	desc = "Странный свисток, переносящий вас в безопасное место на станции. В начале каждого применения вы на некоторое время уязвимы."
	item_path = /obj/item/warpwhistle
	category = SPELL_CATEGORY_MOBILITY
	cost = 1

/datum/spellbook_entry/summon
	name = "Summon Stuff"
	category = SPELL_CATEGORY_RITUAL
	refundable = 0
	buy_word = "Cast"
	var/active = 0

/datum/spellbook_entry/summon/CanBuy(mob/living/carbon/human/user,obj/item/spellbook/book)
	return ..() && !active

/datum/spellbook_entry/summon/GetInfo()
	var/dat =""
	dat += "<b>[name]</b>"
	if(cost>0)
		dat += " Cost:[cost]<br>"
	else
		dat += " No Cost<br>"
	dat += "<i>[desc]</i><br>"
	if(active)
		dat += "<b>Already cast!</b><br>"
	return dat

/datum/spellbook_entry/summon/ghosts
	name = "Summon Ghosts"
	desc = "Напугайте экипаж, заставив его увидеть мертвецов. Учтите: призраки капризны и порой злопамятны, а некоторые будут досаждать вам своими весьма скромными способностями."
	dynamic_requirement = 60
	cost = 0

/datum/spellbook_entry/summon/ghosts/IsAvailible()
	if(!SSticker.mode)
		return FALSE
	else
		return ..()

/datum/spellbook_entry/summon/ghosts/Buy(mob/living/carbon/human/user, obj/item/spellbook/book)
	SSblackbox.record_feedback("tally", "wizard_spell_learned", 1, name)
	new /datum/round_event/wizard/ghost()
	active = TRUE
	to_chat(user, "<span class='notice'>You have cast summon ghosts!</span>")
	playsound(get_turf(user), 'sound/effects/ghost2.ogg', 50, 1)
	return TRUE

/datum/spellbook_entry/summon/guns
	name = "Summon Guns"
	desc = "Что может пойти не так, если вооружить команду безумцев, только и ждущих повода вас убить? Главное — не стойте на месте слишком долго!"
	dynamic_requirement = 60
	limit = 1

/datum/spellbook_entry/summon/guns/IsAvailible()
	if(!SSticker.mode) // In case spellbook is placed on map
		return FALSE
	return (!CONFIG_GET(flag/no_summon_guns) && ..())

/datum/spellbook_entry/summon/guns/Buy(mob/living/carbon/human/user,obj/item/spellbook/book)
	SSblackbox.record_feedback("tally", "wizard_spell_learned", 1, name)
	rightandwrong(SUMMON_GUNS, user, 25)
	active = 1
	playsound(get_turf(user), 'sound/magic/castsummon.ogg', 50, 1)
	to_chat(user, "<span class='notice'>You have cast summon guns!</span>")
	return TRUE

/datum/spellbook_entry/summon/magic
	name = "Summon Magic"
	desc = "Поделитесь с экипажем чудесами магии и заодно покажите, почему ей нельзя доверять."
	dynamic_requirement = 60
	limit = 1

/datum/spellbook_entry/summon/magic/IsAvailible()
	if(!SSticker.mode) // In case spellbook is placed on map
		return FALSE
	return (!CONFIG_GET(flag/no_summon_guns) && ..())

/datum/spellbook_entry/summon/magic/Buy(mob/living/carbon/human/user,obj/item/spellbook/book)
	SSblackbox.record_feedback("tally", "wizard_spell_learned", 1, name)
	rightandwrong(SUMMON_MAGIC, user, 25)
	active = 1
	playsound(get_turf(user), 'sound/magic/castsummon.ogg', 50, 1)
	to_chat(user, "<span class='notice'>You have cast summon magic!</span>")
	return TRUE

/datum/spellbook_entry/summon/events
	name = "Summon Events"
	desc = "Немного подтолкните закон Мёрфи и замените все события особыми магическими, которые запутают и озадачат всех. Повторное применение увеличивает частоту таких событий."
	dynamic_requirement = 60
	var/times = 0

/datum/spellbook_entry/summon/events/IsAvailible()
	if(!SSticker.mode) // In case spellbook is placed on map
		return FALSE
	return (!CONFIG_GET(flag/no_summon_events) && ..())

/datum/spellbook_entry/summon/events/Buy(mob/living/carbon/human/user,obj/item/spellbook/book)
	SSblackbox.record_feedback("tally", "wizard_spell_learned", 1, name)
	summonevents()
	times++
	playsound(get_turf(user), 'sound/magic/castsummon.ogg', 50, 1)
	to_chat(user, "<span class='notice'>You have cast summon events.</span>")
	return TRUE

/datum/spellbook_entry/summon/events/GetInfo()
	. = ..()
	if(times>0)
		. += "You cast it [times] times.<br>"
	return .

/datum/spellbook_entry/summon/curse_of_madness
	name = "Curse of Madness"
	desc = "Проклинает станцию, искажая разум всех находящихся внутри и оставляя длительные травмы. Внимание: заклинание может задеть и вас, если не отойти на безопасное расстояние."
	cost = 2

/datum/spellbook_entry/summon/curse_of_madness/Buy(mob/living/carbon/human/user, obj/item/spellbook/book)
	SSblackbox.record_feedback("tally", "wizard_spell_learned", 1, name)
	active = TRUE
	var/message = stripped_input(user, "Whisper a secret truth to drive your victims to madness.", "Whispers of Madness")
	if(!message)
		return FALSE
	curse_of_madness(user, message)
	to_chat(user, "<span class='notice'>You have cast the curse of insanity!</span>")
	playsound(user, 'sound/magic/mandswap.ogg', 50, 1)
	return TRUE

/datum/spellbook_entry/summon/curse_of_madness/IsAvailible()
	if(!SSticker.mode) // In case spellbook is placed on map
		return FALSE
	return (!CONFIG_GET(flag/no_summon_traumas) && ..())

/obj/item/spellbook
	name = "spell book"
	desc = "Потусторонний фолиант, сияющий силой."
	icon = 'icons/obj/library.dmi'
	icon_state ="book"
	throw_speed = 2
	throw_range = 5
	w_class = WEIGHT_CLASS_TINY
	var/uses = 10
	var/temp = null
	var/tab = null
	var/mob/living/carbon/human/owner
	var/list/datum/spellbook_entry/entries = list()
	var/list/categories = list()

/obj/item/spellbook/examine(mob/user)
	. = ..()
	if(owner)
		. += "There is a small signature on the front cover: \"[owner]\"."
	else
		. += "It appears to have no author."

/obj/item/spellbook/Initialize(mapload)
	. = ..()
	prepare_spells()

/obj/item/spellbook/proc/prepare_spells()
	var/entry_types = subtypesof(/datum/spellbook_entry) - /datum/spellbook_entry/item - /datum/spellbook_entry/summon
	for(var/T in entry_types)
		var/datum/spellbook_entry/E = new T
		if(E.IsAvailible())
			entries |= E
			categories |= E.category
		else
			qdel(E)
	tab = categories[1]

/obj/item/spellbook/attackby(obj/item/O, mob/user, params)
	if(istype(O, /obj/item/antag_spawner/contract))
		var/obj/item/antag_spawner/contract/contract = O
		if(contract.used)
			to_chat(user, "<span class='warning'>The contract has been used, you can't get your points back now!</span>")
		else
			to_chat(user, "<span class='notice'>You feed the contract back into the spellbook, refunding your points.</span>")
			uses++
			for(var/datum/spellbook_entry/item/contract/CT in entries)
				if(!isnull(CT.limit))
					CT.limit++
			qdel(O)
	else if(istype(O, /obj/item/antag_spawner/slaughter_demon))
		to_chat(user, "<span class='notice'>On second thought, maybe summoning a demon is a bad idea. You refund your points.</span>")
		uses++
		for(var/datum/spellbook_entry/item/bloodbottle/BB in entries)
			if(!isnull(BB.limit))
				BB.limit++
		qdel(O)

/obj/item/spellbook/proc/GetCategoryHeader(category)
	switch(category)
		if(SPELL_CATEGORY_OFFENSIVE)
			return "Заклинания и предметы для ослабления и уничтожения противника."
		if(SPELL_CATEGORY_DEFEND)
			return "Заклинания и предметы для защиты и ограничения атак противника."
		if(SPELL_CATEGORY_MOBILITY)
			return "Средства перемещения. Рекомендуется изучить хотя бы одно такое заклинание."
		if(SPELL_CATEGORY_ASSIST)
			return "Призыв помощников и усиление ваших предметов и способностей."
		if(SPELLCATEGORY_CHALLENGES)
			return "Федерация волшебников ограничивает магический арсенал с учётом риска. Вооружив станцию против себя, вы можете получить дополнительное очко."
		if(SPELL_CATEGORY_RITUAL)
			return "Могущественные ритуалы меняют саму ткань реальности — не всегда в вашу пользу."

/obj/item/spellbook/attack_self(mob/user)
	if(!owner)
		to_chat(user, "<span class='notice'>You bind the spellbook to yourself.</span>")
		owner = user
		return
	if(user != owner)
		to_chat(user, "<span class='warning'>The [name] does not recognize you as its owner and refuses to open!</span>")
		return
	ui_interact(user)

/obj/item/spellbook/ui_interact(mob/user, datum/tgui/ui)
	if(user == owner)
		open_simple_menu(user, ui, name)

/obj/item/spellbook/ui_status(mob/user, datum/ui_state/state)
	if(user != owner)
		return UI_CLOSE
	return ..()

/obj/item/spellbook/ui_data(mob/user)
	var/list/category_names = list(SPELL_CATEGORY_OFFENSIVE = "Нападение", SPELL_CATEGORY_DEFEND = "Защита", SPELL_CATEGORY_ASSIST = "Поддержка", SPELL_CATEGORY_MOBILITY = "Перемещение", SPELL_CATEGORY_RITUAL = "Ритуалы", SPELLCATEGORY_CHALLENGES = "Испытания")
	var/list/category_buttons = list()
	for(var/category in categories)
		category_buttons += list(tgui_menu_button(category_names[category] || category, "page", list("category" = category), selected = tab == category))
	var/list/rows = list(tgui_menu_row("Осталось очков", uses, category_buttons))
	if(user == owner && ishuman(user) && user.mind)
		for(var/datum/spellbook_entry/entry as anything in entries)
			if(entry.category != tab)
				continue
			var/description = html_decode(strip_html(replacetext(entry.GetInfo(), "<br>", "\n"), 0))
			rows += list(tgui_menu_row(entry.name, description, list(
				tgui_menu_button("Выбрать ([entry.cost] очк.)", "buy", list("ref" = REF(entry)), !entry.CanBuy(user, src)),
				tgui_menu_button("Вернуть", "refund", list("ref" = REF(entry)), !entry.CanRefund(user, src))
			)))
	return list("sections" = list(tgui_menu_section("Книга заклинаний", rows, "[GetCategoryHeader(tab)]\nПовторное изучение улучшает заклинание. Возврат доступен в логове волшебника. Предметы можно украсть; обычно вернуть их нельзя.")))

/obj/item/spellbook/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	var/mob/living/carbon/human/H = usr
	if(!ishuman(H))
		return TRUE
	if(H != owner || !H.mind || H.stat || H.restrained() || !H.canUseTopic(src))
		return

	if(H.mind.special_role == "apprentice")
		temp = "If you got caught sneaking a peek from your teacher's spellbook, you'd likely be expelled from the Wizard Academy. Better not."
		return

	var/datum/spellbook_entry/E = null
	if(loc == H || (in_range(src, H) && isturf(loc)))
		H.set_machine(src)
		if(action == "buy")
			E = locate(params["ref"]) in entries
			if(E && E.CanBuy(H,src))
				if(E.Buy(H,src))
					if(E.limit)
						E.limit--
					uses -= E.cost
		else if(action == "refund")
			E = locate(params["ref"]) in entries
			if(E && E.CanRefund(H, src))
				var/result = E.Refund(H,src)
				if(result > 0)
					if(!isnull(E.limit))
						E.limit += result
					uses += result
		else if(action == "page" && (params["category"] in categories))
			tab = params["category"]
	return TRUE

// Особый гримуар для магов ковена (командный динамик): шесть очков, без маг-ивентов,
// призыва демона/клоун-демона, посоха превращения и ядерного посоха.
/obj/item/spellbook/wizard_team_based
	name = "Гримуар ковена"
	desc = "Сжатая магическая книга магов ковена: шесть очков на заклинания. Маг-ивенты, призыв демона и клоун-демона, посох превращения и ядерный посох недоступны."
	uses = 6
	var/list/team_closed_entries = list(
		/datum/spellbook_entry/summon/events,
		/datum/spellbook_entry/item/bloodbottle,
		/datum/spellbook_entry/item/hugbottle,
		/datum/spellbook_entry/item/staffchange,
		/datum/spellbook_entry/item/staffnuclear,
		/datum/spellbook_entry/item/master_spark,
	)

/obj/item/spellbook/wizard_team_based/prepare_spells()
	var/entry_types = subtypesof(/datum/spellbook_entry) - /datum/spellbook_entry/item - /datum/spellbook_entry/summon
	for(var/T in entry_types)
		if(T in team_closed_entries)
			continue
		var/datum/spellbook_entry/E = new T
		if(E.IsAvailible())
			entries |= E
			categories |= E.category
		else
			qdel(E)
	tab = categories[1]

#undef SPELL_CATEGORY_OFFENSIVE
#undef SPELL_CATEGORY_DEFEND
#undef SPELL_CATEGORY_ASSIST
#undef SPELL_CATEGORY_MOBILITY
#undef SPELL_CATEGORY_RITUAL
#undef SPELLCATEGORY_CHALLENGES
