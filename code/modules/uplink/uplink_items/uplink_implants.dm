
/*
	Uplink Items:
	Unlike categories, uplink item entries are automatically sorted alphabetically on server init in a global list,
	When adding new entries to the file, please keep them sorted by category.
*/

// Implants

/datum/uplink_item/implants/adrenal
	name = "Adrenal Implant"
	desc = "Имплант, вводимый в тело и активируемый по желанию. Впрыскивает химический коктейль, \
			снимающий все обездвиживающие эффекты, ускоряющий бег и слегка лечащий."
	item = /obj/item/storage/box/syndie_kit/imp_adrenal
	cost = 8
	player_minimum = 25
	purchasable_from = ~UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/implants/antistun
	name = "CNS Rebooter Implant"
	desc = "Этот имплант поможет быстрее встать на ноги после оглушения. Поставляется с автохирургом."
	item = /obj/item/autosurgeon/syndicate/anti_stun
	cost = 12
	purchasable_from = UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE

/datum/uplink_item/implants/antistun
	name = "Anti-Drop Implant"
	desc = "Кибернетический мозговой имплант, позволяющий принудительно сжимать мышцы рук, предотвращая выпадение предметов. Дёрните ухом для переключения."
	item = /obj/item/autosurgeon/syndicate/anti_drop
	cost = 12
	purchasable_from = UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE

/datum/uplink_item/implants/deathrattle
	name = "Box of Deathrattle Implants"
	desc = "Набор имплантов (и многоразовый имплантер) для команды. Когда один из членов команды \
	умирает, все остальные носители получают ментальное сообщение с именем и местом смерти. \
	В отличие от большинства имплантов, совместимы с любыми существами — биологическими или механическими."
	item = /obj/item/storage/box/syndie_kit/imp_deathrattle
	cost = 4
	surplus = 0
	purchasable_from = UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/implants/freedom
	name = "Freedom Implant"
	desc = "Имплант, вводимый в тело и активируемый по желанию. Попытается освободить \
			пользователя от стандартных средств удержания, таких как наручники."
	item = /obj/item/storage/box/syndie_kit/imp_freedom
	cost = 5
	purchasable_from = ~UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/implants/warp
	name = "Warp Implant"
	desc = "Имплант, вводимый в тело и активируемый по желанию. Телепортирует туда, где вы были 10 секунд назад. Кулдаун 10 секунд."
	item = /obj/item/storage/box/syndie_kit/imp_warp
	cost = 6
	purchasable_from = ~(UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE_PACT_CREW)

/datum/uplink_item/implants/hijack
	name = "Hijack Implant"
	desc = "Имплант, позволяющий взламывать APC на станции, управлять ими и оборудованием в этих комнатах по своей воле."
	item = /obj/item/implanter/hijack
	cost = 14
	surplus = 0
	restricted = TRUE
	purchasable_from = ~UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/implants/radio
	name = "Internal Illegal Radio Implant"
	desc = "Имплант, позволяющий использовать внутреннее нелегальное радио. \
			Работает как обычная гарнитура, но можно отключить для использования внешней гарнитуры и избежания обнаружения."
	item = /obj/item/storage/box/syndie_kit/imp_radio
	cost = 4
	restricted = TRUE
	purchasable_from = ~UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/implants/microbomb
	name = "Microbomb Implant"
	desc = "Имплант, активируемый вручную или автоматически при смерти. \
			Чем больше имплантов внутри вас — тем сильнее взрыв. \
			Но ваше тело будет уничтожено навсегда."
	item = /obj/item/storage/box/syndie_kit/imp_microbomb
	cost = 2
	purchasable_from = UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE

/datum/uplink_item/implants/macrobomb
	name = "Macrobomb Implant"
	desc = "Имплант, активируемый вручную или автоматически при смерти. \
			При смерти вызывает массивный взрыв, уничтожающий всё поблизости."
	item = /obj/item/storage/box/syndie_kit/imp_macrobomb
	cost = 20
	purchasable_from = UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE
	restricted = TRUE

/datum/uplink_item/implants/reviver
	name = "Reviver Implant"
	desc = "Имплант попытается воскресить и подлатать вас, если потеряете сознание. Поставляется с автохирургом."
	item = /obj/item/autosurgeon/syndicate/inteq/reviver
	cost = 5
	purchasable_from = ~(UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW)
	//purchasable_from = UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE

/datum/uplink_item/implants/revitilzer
	name = "Revitalizing Cortex Implant"
	desc = "Устанавливаемый на торс кортекс оптимизирует процессы организма для поддержания тела в рабочем состоянии. Обеспечивает базовое восстановление. Поставляется с автохирургом."
	item = /obj/item/autosurgeon/syndicate/inteq/revitilzer
	cost = 8
	purchasable_from = ~(UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW)
	//purchasable_from = UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE

/datum/uplink_item/implants/stealthimplant
	name = "Stealth Implant"
	desc = "Уникальный имплант, делающий вас почти невидимым, пока вы не двигаетесь слишком активно. \
			При активации прячет вас в хамелеоновую коробку, которая обнаруживается только при столкновении."
	item = /obj/item/implanter/stealth
	cost = 8
	purchasable_from = ~UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/implants/storage
	name = "Storage Implant"
	desc = "Имплант, активируемый по желанию. Открывает маленький блюспейс-карман, \
			вмещающий два предмета стандартного размера."
	item = /obj/item/storage/box/syndie_kit/imp_storage
	cost = 8
	purchasable_from = ~UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/implants/thermals
	name = "Thermal Eyes"
	desc = "Кибернетические глаза с термозрением. В комплекте бесплатный автохирург."
	item = /obj/item/autosurgeon/syndicate/thermal_eyes
	cost = 8
	purchasable_from = UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE

/datum/uplink_item/implants/uplink
	name = "Uplink Implant"
	desc = "Имплант аплинка. Не имеет кредитов и должен быть пополнен физическими кредитами. \
			Необнаружим (кроме хирургии) — отлично подходит для побега из заключения."
	item = /obj/item/storage/box/syndie_kit/imp_uplink
	cost = 4
	surplus = 0
	purchasable_from = ~(UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW)
	restricted = TRUE

/datum/uplink_item/implants/xray
	name = "X-ray Vision Implant"
	desc = "Кибернетические глаза с рентгеновским зрением. В комплекте автохирург."
	item = /obj/item/autosurgeon/syndicate/xray_eyes
	cost = 15
	surplus = 0
	purchasable_from = UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE

/datum/uplink_item/implants/biomorphedheart
	name = "Biomorphed Heart"
	desc = "Экспериментальный орган, что используется некоторыми отрядами супер-солдат в различных 'чёрных операциях'. Даёт усиленную регенерацию, и защиту от сердечного приступа."
	item = /obj/item/autosurgeon/syndicate/inteq/biomorphedheart
	cost = 5
	purchasable_from = (UPLINK_TRAITORS | UPLINK_NUKE_OPS)

/datum/uplink_item/implants/biomorphedheart/syndie
	item = /obj/item/autosurgeon/syndicate/biomorphedheart
	purchasable_from = UPLINK_SYNDICATE

/datum/uplink_item/implants/biomorphedliver
	name = "Biomorphed Liver"
	desc = "Экспериментальный орган, что используется некоторыми отрядами супер-солдат в различных 'чёрных операциях'. Даёт усиленное восстановление от токсинов и уменьшает изнурение."
	item = /obj/item/autosurgeon/syndicate/inteq/biomorphedliver
	cost = 5
	purchasable_from = (UPLINK_TRAITORS | UPLINK_NUKE_OPS)

/datum/uplink_item/implants/biomorphedliver/syndie
	item = /obj/item/autosurgeon/syndicate/biomorphedliver
	purchasable_from = UPLINK_SYNDICATE

/datum/uplink_item/implants/biomorphedlungs
	name = "Biomorphed Lungs"
	desc = "Экспериментальный орган, что используется некоторыми отрядами супер-солдат в различных 'чёрных операциях'. Даёт усиленное восстановление от изнурения и частичную защиту от атмосферных угроз для дыхания."
	item = /obj/item/autosurgeon/syndicate/inteq/biomorphedlungs
	cost = 5
	purchasable_from = (UPLINK_TRAITORS | UPLINK_NUKE_OPS)

/datum/uplink_item/implants/biomorphedlungs/syndie
	item = /obj/item/autosurgeon/syndicate/biomorphedlungs
	purchasable_from = UPLINK_SYNDICATE

/datum/uplink_item/implants/mantis_blade
	name = "Gorlex Mantis Blade Implant"
	desc = "Имплантат с интегрированным лезвием, предназначенный для установки в руку человека. Стильный и смертоносный; Хотя если вас поймают с этим без надлежащего разрешения, это наверняка привлечет нежелательное внимание."
	item = /obj/item/autosurgeon/syndicate/inteq/mantis_blade
	cost = 8
	purchasable_from = (UPLINK_TRAITORS | UPLINK_NUKE_OPS)

/datum/uplink_item/implants/mantis_blade/syndie
	item = /obj/item/autosurgeon/syndicate/mantis_blade
	purchasable_from = UPLINK_SYNDICATE

/datum/uplink_item/implants/hand_canon
	name = "Gorlex hand canon"
	desc = "Компактный взрывной гранатомет, встроенный в руку. Никакого видимого ствола, пока он не развернут."
	cost = 6
	purchasable_from = (UPLINK_TRAITORS | UPLINK_NUKE_OPS)
	item = /obj/item/autosurgeon/syndicate/inteq/hand_canon

/datum/uplink_item/implants/hand_canon/syndie
	purchasable_from = UPLINK_SYNDICATE
	item = /obj/item/autosurgeon/syndicate/hand_canon

/datum/uplink_item/implants/monowire
	name = "Cybersun monowire"
	cost = 8
	desc = "Тонкая мономолекулярная нить, спрятанная в предплечье, предназначена для использования в качестве гарроты из колючей проволоки. При установке занимает оба кронштейна."
	purchasable_from = (UPLINK_TRAITORS | UPLINK_NUKE_OPS)
	item = /obj/item/autosurgeon/syndicate/inteq/monowire

/datum/uplink_item/implants/monowire/syndie
	item = /obj/item/autosurgeon/syndicate/monowire
	purchasable_from = UPLINK_SYNDICATE

/datum/uplink_item/implants/gorila_hands
	name = "D.P. gorilla hands"
	desc = "Усиленные миомерные приводы интегрированы в обе руки. Пассивно увеличивает урон от удара, позволяет открыть шлюзы нажатием клавиши Alt и стабилизирует ваши руки, чтобы полностью компенсировать отдачу оружия. При установке занимает оба кронштейна."
	cost = 12
	purchasable_from = (UPLINK_TRAITORS | UPLINK_NUKE_OPS)
	item = /obj/item/autosurgeon/syndicate/inteq/gorila_hands

/datum/uplink_item/implants/gorila_hands/purchase(mob/user, datum/component/uplink/U, atom/source)
	. = ..()
	U.blocked_uplink_items |= list(
		/datum/uplink_item/dangerous/maulergauntlets,
		/datum/uplink_item/bundles_tc/northstar_bundle,
	)

/datum/uplink_item/implants/gorila_hands/syndie
	purchasable_from = UPLINK_SYNDICATE
	item = /obj/item/autosurgeon/syndicate/gorila_hands

/datum/uplink_item/implants/blood_pump
	name = "Cybersun blood pump"
	cost = 8
	desc = "Аварийный насос крови, который вводит регенеративные соединения в кровоток при критических ранениях."
	purchasable_from = (UPLINK_TRAITORS | UPLINK_NUKE_OPS)
	item = /obj/item/autosurgeon/syndicate/inteq/blood_pump

/datum/uplink_item/implants/blood_pump/syndie
	purchasable_from = UPLINK_SYNDICATE
	item = /obj/item/autosurgeon/syndicate/blood_pump

/datum/uplink_item/implants/berserker
	name = "Militech Berserker Implant"
	desc = "Военный боевой имплант, который значительно улучшает рукопашный бой, временно отключая использование оружия дальнего боя."
	item = /obj/item/autosurgeon/syndicate/berserker
	cost = 10
	purchasable_from = UPLINK_SYNDICATE | UPLINK_NUKE_OPS | UPLINK_TRAITORS

/datum/uplink_item/implants/ballistic_processor
	name = "Ballistic Processor Implant"
	desc = "Баллистический процессор с нейронной связью, который позволяет пулям рикошетить от поверхностей и направляться к ближайшим целям."
	item = /obj/item/autosurgeon/syndicate/ballistic_processor
	cost = 2
	purchasable_from = UPLINK_SYNDICATE | UPLINK_NUKE_OPS | UPLINK_TRAITORS

/datum/uplink_item/implants/reinforced_skeleton
	name = "Reinforced Skeleton Implant"
	desc = "Эндоскелет из углеродного композита, который увеличивает количество травм, которые тело может выдержать, прежде чем рухнет."
	item = /obj/item/autosurgeon/syndicate/reinforced_skeleton
	cost = 2
	purchasable_from = UPLINK_SYNDICATE | UPLINK_NUKE_OPS | UPLINK_TRAITORS

/datum/uplink_item/implants/subdermal_armor
	name = "Subdermal Armor Implant"
	desc = "Композитные пластины, вплетенные под кожу, поглощают часть входящего урона в ближнем бою, от пуль и лазеров."
	item = /obj/item/autosurgeon/syndicate/subdermal_armor
	cost = 3
	purchasable_from = UPLINK_SYNDICATE | UPLINK_NUKE_OPS | UPLINK_TRAITORS

/datum/uplink_item/implants/reinforced_tendons
	name = "Reinforced Tendons Implant"
	desc = "Синтетические сухожилия для обеих ног, позволяющие совершить второй прыжок в воздухе."
	item = /obj/item/autosurgeon/syndicate/reinforced_tendons
	cost = 2
	purchasable_from = UPLINK_SYNDICATE | UPLINK_NUKE_OPS | UPLINK_TRAITORS

/datum/uplink_item/implants/fortified_ankles
	name = "Fortified Ankles Implant"
	desc = "Гидравлические поршни для обеих лодыжек обеспечивают мощный рывок вперед."
	item = /obj/item/autosurgeon/syndicate/fortified_ankles
	cost = 2
	purchasable_from = UPLINK_SYNDICATE | UPLINK_NUKE_OPS | UPLINK_TRAITORS

/datum/uplink_item/implants/lynx_paws
	name = "Lynx Paws Implant"
	desc = "Звукопоглощающие подушечки и искусственные нервы для обеих ног делают шаги абсолютно бесшумными."
	item = /obj/item/autosurgeon/syndicate/lynx_paws
	cost = 2
	purchasable_from = UPLINK_SYNDICATE | UPLINK_NUKE_OPS | UPLINK_TRAITORS

/datum/uplink_item/implants/militech_optics
	name = "Militech Optical Suite"
	desc = "Высокоточный оптический имплантат с защитой от вспышки и зумом, напоминающим снайперский прицел."
	item = /obj/item/autosurgeon/syndicate/militech_optics
	cost = 2
	purchasable_from = UPLINK_SYNDICATE | UPLINK_NUKE_OPS | UPLINK_TRAITORS
