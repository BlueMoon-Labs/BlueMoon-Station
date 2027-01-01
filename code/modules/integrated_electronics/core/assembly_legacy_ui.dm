/obj/item/electronic_assembly/proc/ie_legacy_ui_interact(mob/user, obj/item/integrated_circuit/circuit_pins)
	if(QDELETED(src) || !user?.client || !check_interactivity(user))
		return

	var/total_part_size = return_total_size()
	var/total_complexity = return_total_complexity()
	var/datum/browser/popup = new(user, "scannernew", name, 800, 630)
	popup.add_stylesheet("scannernew", 'html/browser/assembly_ui.css')

	var/html = "<html><head>[UTF8HEADER]<title>[html_encode(name)]</title></head>\
		<body><table><thead><tr> \
		<a href='?src=[REF(src)]'>Обновить</a>  |  <a href='?src=[REF(src)];rename=1'>Переименовать</a>  |  <a href='?src=[REF(src)];ie_ui_mode=tgui'>Интерфейс TGUI</a><br> \
		[total_part_size]/[max_components] ([round((total_part_size / max(max_components, 1)) * 100, 0.1)]%) места занято в корпусе.<br> \
		[total_complexity]/[max_complexity] ([round((total_complexity / max(max_complexity, 1)) * 100, 0.1)]%) максимальной сложности.<br>"
	if(battery)
		html += "[round(battery.charge, 0.1)]/[battery.maxcharge] ([round(battery.percent(), 0.1)]%) заряда батареи. <a href='?src=[REF(src)];remove_cell=1'>Извлечь</a>"
	else
		html += span_danger("Батарея не установлена!")
	html += "</tr></thead>"

	if(!(circuit_pins in assembly_components))
		circuit_pins = length(assembly_components) ? assembly_components[1] : null

	html += "<tr><td width=200px><div class=scrollleft>Компоненты:<br><nobr>"

	var/builtin_components = ""
	var/removables = ""
	var/component_index = 0

	for(var/obj/item/integrated_circuit/circuit as anything in assembly_components)
		component_index++
		if(!circuit.removable)
			if(circuit == circuit_pins)
				builtin_components += "[html_encode(circuit.displayed_name)]<br>"
			else
				builtin_components += "<a href='?src=[REF(src)];component=[REF(circuit)]'>[html_encode(circuit.displayed_name)]</a><br>"
		else
			removables += "<a href='?src=[REF(src)];component=[REF(circuit)];change_pos=1' style='text-decoration:none;'>[component_index].</a> | "
			if(circuit == circuit_pins)
				removables += "[html_encode(circuit.displayed_name)]<br>"
			else
				removables += "<a href='?src=[REF(src)];component=[REF(circuit)]'>[html_encode(circuit.displayed_name)]</a><br>"

	if(builtin_components)
		html += "<hr> Встроенные:<br> [builtin_components] <hr> Съёмные: <br>"

	html += removables

	html += "</nobr></div></td><td valign='top'><div class=scrollright>"

	if(circuit_pins)
		html += "<div valign='middle'>[html_encode(circuit_pins.displayed_name)]<br>"

		html += "<a href='?src=[REF(src)];component=[REF(circuit_pins)]'>Обновить</a> | \
		<a href='?src=[REF(src)];component=[REF(circuit_pins)];rename_component=1'>Переименовать</a> | \
		<a href='?src=[REF(src)];component=[REF(circuit_pins)];scan=1'>Сканировать ссылку</a> | \
		<a href='?src=[REF(src)];component=[REF(circuit_pins)];interact=1'>Взаимодействовать</a>"
		if(circuit_pins.removable)
			html += " | <a href='?src=[REF(src)];component=[REF(circuit_pins)];remove=1'>Извлечь</a>"
		html += "</div><br>"

		var/table_edge_width = "30%"
		var/table_middle_width = "40%"

		html += "<table border='1' style='undefined;table-layout: fixed; position: absolute; left: 210; right: 2;'><colgroup>\
			<col style='width: [table_edge_width]'>\
			<col style='width: [table_middle_width]'>\
			<col style='width: [table_edge_width]'>\
			</colgroup>"

		var/row_height = max(circuit_pins.inputs.len, circuit_pins.outputs.len, 1)

		for(var/i = 1 to row_height)
			html += "<tr>"
			for(var/j = 1 to 3)
				var/datum/integrated_io/io = null
				var/words = ""
				var/height = 1
				switch(j)
					if(1)
						io = circuit_pins.get_pin_ref(IC_INPUT, i)
						if(io)
							words += "<b><a href='?src=[REF(circuit_pins)];act=wire;pin=[REF(io)]'>[io.display_pin_type()] [html_encode(io.name)]</a> \
							<a href='?src=[REF(circuit_pins)];act=data;pin=[REF(io)]'>[io.ie_legacy_display_data()]</a></b><br>"
							if(io.linked.len)
								words += "<ul>"
								for(var/datum/integrated_io/linked as anything in io.linked)
									words += "<li><a href='?src=[REF(circuit_pins)];act=unwire;pin=[REF(io)];link=[REF(linked)]'>[html_encode("[linked]")]</a> \
									@ <a href='?src=[REF(linked.holder)]'>[html_encode(linked.holder.displayed_name)]</a></li>"
								words += "</ul>"

							if(circuit_pins.outputs.len > circuit_pins.inputs.len)
								height = 1
					if(2)
						if(i == 1)
							words += "[html_encode(circuit_pins.displayed_name)]<br>[circuit_pins.name != circuit_pins.displayed_name ? "([html_encode(circuit_pins.name)])":""]<hr>[circuit_pins.desc]"
							height = row_height
						else
							continue
					if(3)
						io = circuit_pins.get_pin_ref(IC_OUTPUT, i)
						if(io)
							words += "<b><a href='?src=[REF(circuit_pins)];act=wire;pin=[REF(io)]'>[io.display_pin_type()] [html_encode(io.name)]</a> \
							<a href='?src=[REF(circuit_pins)];act=data;pin=[REF(io)]'>[io.ie_legacy_display_data()]</a></b><br>"
							if(io.linked.len)
								words += "<ul>"
								for(var/datum/integrated_io/linked as anything in io.linked)
									words += "<li><a href='?src=[REF(circuit_pins)];act=unwire;pin=[REF(io)];link=[REF(linked)]'>[html_encode("[linked]")]</a> \
									@ <a href='?src=[REF(linked.holder)]'>[html_encode(linked.holder.displayed_name)]</a></li>"
								words += "</ul>"

							if(circuit_pins.inputs.len > circuit_pins.outputs.len)
								height = 1
				html += "<td align='center' rowspan='[height]'>[words]</td>"
			html += "</tr>"

		for(var/datum/integrated_io/io as anything in circuit_pins.activators)
			var/words = ""

			words += "<b><a href='?src=[REF(circuit_pins)];act=wire;pin=[REF(io)]'>[html_encode("[io]")]</a> \
				<a href='?src=[REF(circuit_pins)];act=data;pin=[REF(io)]'>[io.data?"\<ИМПУЛЬСНЫЙ ВЫХОД\>":"\<ИМПУЛЬСНЫЙ ВХОД\>"]</a></b><br>"
			if(io.linked.len)
				words += "<ul>"
				for(var/datum/integrated_io/linked as anything in io.linked)
					words += "<li><a href='?src=[REF(circuit_pins)];act=unwire;pin=[REF(io)];link=[REF(linked)]'>[html_encode("[linked]")]</a> \
					@ <a href='?src=[REF(linked.holder)]'>[html_encode(linked.holder.displayed_name)]</a></li>"
				words += "</ul>"

			html += "<tr><td colspan='3' align='center'>[words]</td></tr>"

		html += "<tr>\
			<br><font color='FFFFFF' class=lowtext>Сложность: [circuit_pins.complexity]\
			<br>Задержка активации: [circuit_pins.cooldown_per_use / (1 SECONDS)] сек."
		if(circuit_pins.ext_cooldown)
			html += "<br>Задержка внешнего воздействия: [circuit_pins.ext_cooldown / (1 SECONDS)] сек."
		if(circuit_pins.power_draw_idle)
			html += "<br>Потребление: [circuit_pins.power_draw_idle] Вт (ожидание)"
		if(circuit_pins.power_draw_per_use)
			html += "<br>Потребление: [circuit_pins.power_draw_per_use] Вт (активация)"
		html += "<br>[circuit_pins.extended_desc]</font></tr></table></div>"

	html += "</div></td></tr></table></body></html>"

	popup.set_content(html)
	popup.open()

/obj/item/integrated_circuit/proc/ie_legacy_ui_interact_chip(mob/user)
	if(QDELETED(src) || !user?.client || !check_interactivity(user))
		return

	var/table_edge_width = "30%"
	var/table_middle_width = "40%"

	var/datum/browser/popup = new(user, "scannernew", name, 800, 630)
	popup.add_stylesheet("scannernew", 'html/browser/assembly_ui.css')

	var/html = "<html><head>[UTF8HEADER]<title>[html_encode(displayed_name)]</title></head><body> \
		<div align='center'> \
		<table border='1' style='undefined;table-layout: fixed; width: 80%'>"

	html += "<a href='?src=[REF(src)]'>Обновить</a>  |  \
		<a href='?src=[REF(src)];rename=1'>Переименовать</a>  |  \
		<a href='?src=[REF(src)];scan=1'>Сканировать ссылку</a>  |  \
		<a href='?src=[REF(src)];ie_ui_mode=tgui'>Интерфейс TGUI</a>"

	html += "<br><colgroup> \
		<col style='width: [table_edge_width]'> \
		<col style='width: [table_middle_width]'> \
		<col style='width: [table_edge_width]'> \
		</colgroup>"

	var/row_height = max(inputs.len, outputs.len, 1)

	for(var/i = 1 to row_height)
		html += "<tr>"
		for(var/j = 1 to 3)
			var/datum/integrated_io/io = null
			var/words = ""
			var/height = 1
			switch(j)
				if(1)
					io = get_pin_ref(IC_INPUT, i)
					if(io)
						words += "<b><a href='?src=[REF(src)];act=wire;pin=[REF(io)]'>[io.display_pin_type()] [html_encode(io.name)]</a> \
							<a href='?src=[REF(src)];act=data;pin=[REF(io)]'>[io.ie_legacy_display_data()]</a></b><br>"
						if(io.linked.len)
							words += "<ul>"
							for(var/datum/integrated_io/linked as anything in io.linked)
								words += "<li><a href='?src=[REF(src)];act=unwire;pin=[REF(io)];link=[REF(linked)]'>[html_encode("[linked]")]</a> \
									@ <a href='?src=[REF(linked.holder)]'>[html_encode(linked.holder.displayed_name)]</a></li>"
							words += "</ul>"

						if(outputs.len > inputs.len)
							height = 1
				if(2)
					if(i == 1)
						words += "[html_encode(displayed_name)]<br>[name != displayed_name ? "([html_encode(name)])":""]<hr>[desc]"
						height = row_height
					else
						continue
				if(3)
					io = get_pin_ref(IC_OUTPUT, i)
					if(io)
						words += "<b><a href='?src=[REF(src)];act=wire;pin=[REF(io)]'>[io.display_pin_type()] [html_encode(io.name)]</a> \
							<a href='?src=[REF(src)];act=data;pin=[REF(io)]'>[io.ie_legacy_display_data()]</a></b><br>"
						if(io.linked.len)
							words += "<ul>"
							for(var/datum/integrated_io/linked as anything in io.linked)
								words += "<li><a href='?src=[REF(src)];act=unwire;pin=[REF(io)];link=[REF(linked)]'>[html_encode("[linked]")]</a> \
									@ <a href='?src=[REF(linked.holder)]'>[html_encode(linked.holder.displayed_name)]</a></li>"
							words += "</ul>"

						if(inputs.len > outputs.len)
							height = 1
			html += "<td align='center' rowspan='[height]'>[words]</td>"
		html += "</tr>"

	for(var/datum/integrated_io/io as anything in activators)
		var/words = ""

		words += "<b><a href='?src=[REF(src)];act=wire;pin=[REF(io)]'>[html_encode("[io]")]</a> \
			<a href='?src=[REF(src)];act=data;pin=[REF(io)]'>[io.data?"\<ИМПУЛЬСНЫЙ ВЫХОД\>":"\<ИМПУЛЬСНЫЙ ВХОД\>"]</a></b><br>"

		if(io.linked.len)
			words += "<ul>"
			for(var/datum/integrated_io/linked as anything in io.linked)
				words += "<li><a href='?src=[REF(src)];act=unwire;pin=[REF(io)];link=[REF(linked)]'>[html_encode("[linked]")]</a> \
					@ <a href='?src=[REF(linked.holder)]'>[html_encode(linked.holder.displayed_name)]</a></li>"
			words += "</ul>"

		html += "<tr><td colspan='3' align='center'>[words]</td></tr>"

	html += "</table></div> \
		<br>Сложность: [complexity] \
		<br>Задержка активации: [cooldown_per_use / (1 SECONDS)] сек."

	if(ext_cooldown)
		html += "<br>Задержка внешнего воздействия: [ext_cooldown / (1 SECONDS)] сек."
	if(power_draw_idle)
		html += "<br>Потребление: [power_draw_idle] Вт (ожидание)"
	if(power_draw_per_use)
		html += "<br>Потребление: [power_draw_per_use] Вт (активация)"

	html += "<br>[extended_desc]</body></html>"

	popup.set_content(html)
	popup.open()

/datum/integrated_io/proc/ie_legacy_display_data(input = data)
	if(islist(input))
		var/list/entries = input
		var/list/formatted_entries = list()
		for(var/entry in entries)
			formatted_entries += ie_legacy_display_data(entry)
		if(length(entries))
			return "list\[[length(entries)]\](<br>[jointext(formatted_entries, ",<br>")]<br>)"
		return "list\[0\]()"
	if(istype(src, /datum/integrated_io/color) && !isnull(input))
		return "(<font color='[sanitize_hexcolor(input, 6, TRUE)]'>[html_encode(input)]</font>)"
	// Разделители списка добавляются отдельно, чтобы текст значений не становился HTML.
	return html_encode(display_data(input))
