/////////////////////
///Surgery Designs///
/////////////////////

/datum/design/surgery
	name = "Surgery Design"
	desc = "что"
	id = "surgery_parent"
	research_icon = 'icons/obj/surgery.dmi'
	research_icon_state = "surgery_any"
	var/surgery

/datum/design/surgery/experimental_dissection
	name = "Advanced Dissection"
	desc = "Хирургическая процедура, которая анализирует биологию трупа и автоматически добавляет новые результаты в базу данных исследований."
	id = "surgery_adv_dissection"
	surgery = /datum/surgery/advanced/experimental_dissection/adv
	research_icon_state = "surgery_chest"

/datum/design/surgery/experimental_dissection/exp
	name = "Experimental Dissection"
	id = "surgery_exp_dissection"
	surgery = /datum/surgery/advanced/experimental_dissection/exp

/datum/design/surgery/experimental_dissection/ext
	name = "Extraterrestrial Dissection"
	id = "surgery_ext_dissection"
	surgery = /datum/surgery/advanced/experimental_dissection/alien

/datum/design/surgery/lobotomy
	name = "Lobotomy"
	desc = "Инвазивная хирургическая процедура, которая гарантирует удаление почти всех травм головного мозга, но взамен может вызвать еще одну необратимую травму."
	id = "surgery_lobotomy"
	surgery = /datum/surgery/advanced/lobotomy
	research_icon_state = "surgery_head"

/datum/design/surgery/pacify
	name = "Pacification"
	desc = "Хирургическая процедура, которая навсегда подавляет центр агрессии головного мозга, из-за чего пациент не желает причинять прямой вред."
	id = "surgery_pacify"
	surgery = /datum/surgery/advanced/pacify
	research_icon_state = "surgery_head"

/datum/design/surgery/viral_bonding
	name = "Viral Bonding"
	desc = "Хирургическая процедура, которая вызывает симбиотические отношения между вирусом и его хозяином. Пациенту необходимо ввести спейсациллин, вирусную пищу и формальдегид."
	id = "surgery_viral_bond"
	surgery = /datum/surgery/advanced/viral_bonding
	research_icon_state = "surgery_chest"

/datum/design/surgery/healing
	name = "Tend Wounds"
	desc = "Модернизированная версия оригинальной операции."
	id = "surgery_healing_base" //holder because travis cries otherwise. Not used in techweb unlocks.
	research_icon_state = "surgery_chest"

/datum/design/surgery/healing/brute_upgrade
	name = "Tend Wounds (Brute) Upgrade I"
	surgery = /datum/surgery/healing/brute/upgraded
	id = "surgery_heal_brute_upgrade"

/datum/design/surgery/healing/brute_upgrade_2
	name = "Tend Wounds (Brute) Upgrade II"
	surgery = /datum/surgery/healing/brute/upgraded/femto
	id = "surgery_heal_brute_upgrade_femto"

/datum/design/surgery/healing/burn_upgrade
	name = "Tend Wounds (Burn) Upgrade I"
	surgery = /datum/surgery/healing/burn/upgraded
	id = "surgery_heal_burn_upgrade"

/datum/design/surgery/healing/burn_upgrade_2
	name = "Tend Wounds (Burn) Upgrade II"
	surgery = /datum/surgery/healing/brute/upgraded/femto
	id = "surgery_heal_burn_upgrade_femto"

/datum/design/surgery/healing/combo
	name = "Tend Wounds (Mixture)"
	desc = "Хирургическая процедура, позволяющая залечить как синяки, так и ожоги. Эффективность восстановления не так высока, как при отдельных операциях, но выполняется быстрее."
	surgery = /datum/surgery/healing/combo
	id = "surgery_heal_combo"

/datum/design/surgery/healing/combo_upgrade
	name = "Tend Wounds (Mixture) Upgrade I"
	surgery = /datum/surgery/healing/combo/upgraded
	id = "surgery_heal_combo_upgrade"

/datum/design/surgery/healing/combo_upgrade_2
	name = "Tend Wounds (Mixture) Upgrade II"
	desc = "Хирургическая процедура, которая заживляет синяки и ожоги быстрее, чем их отдельные аналоги. Это более эффективно, чем обе отдельные операции."
	surgery = /datum/surgery/healing/combo/upgraded/femto
	id = "surgery_heal_combo_upgrade_femto"

/datum/design/surgery/healing/robot_upgrade
	name = "Repair Robotic Limbs Upgrade"
	surgery = /datum/surgery/robot_healing/upgraded
	id = "surgery_heal_robo_upgrade"

/datum/design/surgery/healing/robot_upgrade_2
	name = "Repair Robotic Limbs Upgrade II"
	surgery = /datum/surgery/robot_healing/upgraded/femto
	id = "surgery_heal_robo_upgrade_femto"

/datum/design/surgery/surgery_toxinhealing
	name = "Body Rejuvenation"
	desc = "Хирургическая процедура, которая помогает справиться с дефицитом кислорода и лечить токсические повреждения. Действует как на трупах, так и на живых, без химикатов."
	id = "surgery_toxinhealing"
	surgery = /datum/surgery/advanced/toxichealing
	research_icon_state = "surgery_chest"

/datum/design/surgery/revival
	name = "Revival"
	desc = "Экспериментальная хирургическая процедура, которая включает реконструкцию и реактивацию мозга пациента даже спустя долгое время после смерти. Тело все еще должно быть способно поддерживать жизнь."
	id = "surgery_revival"
	surgery = /datum/surgery/advanced/revival
	research_icon_state = "surgery_head"

/datum/design/surgery/brainwashing
	name = "Brainwashing"
	desc = "Хирургическая процедура, которая непосредственно вживляет директиву в мозг пациента, что делает ее абсолютным приоритетом. Его можно очистить с помощью имплантата ментального щита."
	id = "surgery_brainwashing"
	surgery = /datum/surgery/advanced/brainwashing
	research_icon_state = "surgery_head"

/datum/design/surgery/robo_brainwashing
	name = "Reprogramming"
	desc = "Хирургическая процедура, которая жестко запрограммирует директиву в логических подпрограммах пациента, что делает ее абсолютным приоритетом. Его можно очистить с помощью имплантата ментального щита."
	id = "surgery_robot_brainwashing"
	surgery = /datum/surgery/advanced/robot_brainwashing
	research_icon_state = "surgery_head"

/datum/design/surgery/nerve_splicing
	name = "Nerve Splicing"
	desc = "Хирургическая процедура, при которой нервы пациента сращиваются, что делает их более устойчивыми к оглушению."
	id = "surgery_nerve_splice"
	surgery = /datum/surgery/advanced/bioware/nerve_splicing
	research_icon_state = "surgery_chest"

/datum/design/surgery/nerve_grounding
	name = "Nerve Grounding"
	desc = "Хирургическая процедура, при которой нервы пациента действуют как заземляющие стержни, защищая их от поражения электрическим током."
	id = "surgery_nerve_ground"
	surgery = /datum/surgery/advanced/bioware/nerve_grounding
	research_icon_state = "surgery_chest"

/datum/design/surgery/vein_threading
	name = "Vein Threading"
	desc = "Хирургическая процедура, которая значительно снижает количество крови, теряемой в случае травмы."
	id = "surgery_vein_thread"
	surgery = /datum/surgery/advanced/bioware/vein_threading
	research_icon_state = "surgery_chest"

/datum/design/surgery/muscled_veins
	name = "Vein Muscle Membrane"
	desc = "Хирургическая процедура, при которой к кровеносным сосудам добавляется мышечная оболочка, позволяющая им перекачивать кровь без сердца."
	id = "surgery_muscled_veins"
	surgery = /datum/surgery/advanced/bioware/muscled_veins
	research_icon_state = "surgery_chest"

/datum/design/surgery/ligament_hook
	name = "Ligament Hook"
	desc = "Хирургическая процедура, которая изменяет форму соединений между туловищем и конечностями, благодаря чему конечности можно прикрепить вручную в случае разрыва. \
	Однако это ослабляет соединение, и их также легче отсоединить."
	id = "surgery_ligament_hook"
	surgery = /datum/surgery/advanced/bioware/ligament_hook
	research_icon_state = "surgery_chest"

/datum/design/surgery/ligament_reinforcement
	name = "Ligament Reinforcement"
	desc = "Хирургическая процедура, которая добавляет защитную ткань и костную клетку вокруг соединений между туловищем и конечностями, предотвращая расчленение. \
	Однако нервные связи в результате легче прерываются, что позволяет легче вывести из строя конечности при повреждении."
	id = "surgery_ligament_reinforcement"
	surgery = /datum/surgery/advanced/bioware/ligament_reinforcement
	research_icon_state = "surgery_chest"

/datum/design/surgery/necrotic_revival
	name = "Necrotic Revival"
	desc = "Экспериментальная хирургическая процедура, стимулирующая рост опухоли Ромерола внутри мозга пациента. Требуется зомби-порошок или резадон."
	id = "surgery_zombie"
	surgery = /datum/surgery/advanced/necrotic_revival
	research_icon_state = "surgery_head"
