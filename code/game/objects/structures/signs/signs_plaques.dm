//plaques and memorials

/obj/structure/sign/plaques
	name = "plaque"
	desc = "Мемориальная доска, посвященная событию."
	icon_state = "atmosplaque"

/obj/structure/sign/plaques/atmos
	name = "\improper FEA Atmospherics Division plaque"
	desc = "Эта мемориальная доска посвящена падению подразделения Atmos FEA. За всех обугленных, головокружительных и хрупких людей, погибших от его рук."

/obj/structure/sign/plaques/thunderdome
	name = "Thunderdome Plaque"
	desc = "Эта мемориальная доска увековечивает память павших в славных боях.  За всех обгоревших, ошеломленных и избитых людей, погибших от его рук."

/obj/structure/sign/plaques/golden
	name = "The Most Robust Men Award for Robustness"
	desc = "Быть Робастным – это не действие или образ жизни, а психическое состояние. Только те, у кого сила Воли достаточно сильна, чтобы действовать во время кризиса, спасая друга от врага, являются по-настоящему надежными. Оставайтесь стойкими, друзья мои."
	icon_state = "goldenplaque"

/obj/structure/sign/plaques/golden/captain
	name = "The Most Robust Captain Award for Robustness"

/obj/structure/sign/plaques/kiddie
	name = "\improper AI developers plaque"
	desc = "Рядом с чрезвычайно длинным списком имен и должностей находится рисунок маленького ребенка. Ребенок кажется глупым. Под изображением кто-то нацарапал слово \"PACKETS\"."
	icon_state = "kiddieplaque"

/obj/structure/sign/plaques/kiddie/badger
	name = "\improper Remembrance Plaque"
	desc = "Мемориальная доска в память о павших: пусть они упокоятся с миром, навсегда спящие среди звезд. Кто-то нарисовал внизу изображение плачущего барсука."

/obj/structure/sign/plaques/kiddie/library
	name = "Library Rules Sign"
	desc = "Длинный список правил, которым следует следовать в библиотеке, превозносящий достоинство постоянной тишины и угрожающий тем, кто осмелится съесть горячую еду внутри."

/obj/structure/sign/plaques/kiddie/perfect_man
	name = "\improper 'Perfect Man' sign"
	desc = "Путеводитель по выставке, объясняющий, как недавние разработки в области имплантации разумного щита и технологий клонирования Корпорации НаноТрейзен привели к развитию и фактическому бессмертию «идеального человека», лояльного сотрудника НаноТрейзен."

/obj/structure/sign/plaques/kiddie/perfect_drone
	name = "\improper 'Perfect Drone' sign"
	desc = "Руководство по дозатору снарядов для дронов, подробно описывающее конструктивное и разрушительное применение современных ремонтных дронов, а также разработку нетленных слуг-киборгов завтрашнего дня, доступное уже сегодня."

/obj/structure/sign/plaques/deempisi
	name = "Mr. Deempisi portrait"
	desc = "Под картиной табличка гласит: «Хотя мясорубка, возможно, и не пощадила вас, не бойтесь. Ни одна часть тебя не пропала даром... Ты был восхитителен»."
	icon_state = "monkey_painting"
	custom_materials = list(/datum/material/wood = 2000) //The same as /obj/structure/sign/picture_frame
