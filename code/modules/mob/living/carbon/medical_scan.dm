// Каталог мест подготавливается до чтения частей. Пустое место и установленная часть дают одну строку.
/mob/living/carbon/read_medical_scan(mob/living/patient, datum/medical_scan/scan)
	. = ..()
	if(QDELETED(src) || QDELETED(scan) || !(scan.mode & (MEDICAL_SCAN_HEALTH | MEDICAL_SCAN_WOUNDS)))
		return
	read_scan_limb_slots(scan)
	if(!(scan.mode & MEDICAL_SCAN_HEALTH))
		return
	read_scan_blood(scan)
	if(native_organ_layout && (!dna?.species || !scan.readers[dna.species]))
		for(var/slot in native_organ_layout)
			scan.check_organ(src, slot, native_organ_layout[slot])

/datum/medical_scan/proc/check_organ(mob/living/carbon/body, slot, obj/item/organ/organ_type)
	if(!organ_type || slot == ORGAN_SLOT_APPENDIX || slot == ORGAN_SLOT_TAIL || body.getorganslot(slot))
		return
	add_missing(initial(organ_type.ru_name) || initial(organ_type.name), organ_type, body.anatomy_location(slot))

/mob/living/carbon/human/read_medical_scan(mob/living/patient, datum/medical_scan/scan)
	. = ..()
	if(QDELETED(src) || QDELETED(scan))
		return
	if(scan.mode == MEDICAL_SCAN_MONITOR)
		scan.data["zoneDamage"] = list()
		scan.data["bloodVolume"] = blood_volume
		if(maxHealth > 0 && !HAS_TRAIT(src, TRAIT_NOBREATH))
			scan.data["oxygenRatio"] = getOxyLoss() / maxHealth
		if(maxHealth > 0 && !HAS_TRAIT(src, TRAIT_TOXIMMUNE))
			scan.data["toxinRatio"] = getToxLoss() / maxHealth
		return
	if(!(scan.mode & MEDICAL_SCAN_HEALTH))
		return
	if(scan.advanced && has_genes() && dna.stability <= 90)
		scan.add_diagnosis(span_info("Генетическая стабильность: [round(dna.stability, 0.001)]%."))
	if(is_bleeding())
		scan.add_diagnosis(span_danger("Обнаружено кровотечение."))
	for(var/feature_id in applied_innate_features)
		var/datum/innate_feature/feature = GLOB.innate_features[feature_id]
		feature?.read_medical_scan(src, scan)

/mob/living/carbon/proc/read_scan_blood(datum/medical_scan/scan)
	if(!dna || blood_ratio <= 0)
		return
	var/blood_typepath = get_blood_id()
	if(!blood_typepath)
		return
	var/blood_type = dna.blood_type
	if(!(blood_typepath in GLOB.blood_reagent_types))
		var/datum/reagent/reagent = GLOB.chemical_reagents_list[blood_typepath]
		if(reagent)
			blood_type = reagent.name
	var/volume = scan_blood_volume()
	var/normal = BLOOD_VOLUME_NORMAL * blood_ratio
	scan.data["blood"] = list(
		"type" = blood_type,
		"percent" = round(volume / normal * 100, 0.1),
		"volume" = round(volume, 0.001),
		"incoming" = round(integrating_blood, 0.001),
		"incomingPercent" = round(integrating_blood / normal * 100, 0.1),
		"low" = volume + integrating_blood <= BLOOD_VOLUME_SAFE * blood_ratio,
		"critical" = volume + integrating_blood <= BLOOD_VOLUME_OKAY * blood_ratio,
	)

/mob/living/carbon/proc/read_scan_limb_slots(datum/medical_scan/scan)
	var/list/missing = get_missing_limbs()
	var/list/counts = list()
	var/list/positions = list()
	for(var/id in limb_slots)
		var/datum/limb_slot/place = limb_slots[id]
		counts[place.zone]++
	for(var/id in limb_slots)
		var/datum/limb_slot/place = limb_slots[id]
		var/obj/item/bodypart/part = limbs_by_id[id]
		var/title = capitalize(place.scan_name || part?.ru_name || initial(place.part_type.ru_name) || ru_parse_zone(place.zone))
		if(counts[place.zone] > 1)
			positions[place.zone]++
			title += " №[positions[place.zone]]"
		scan.limb_names[id] = title
		if(!(scan.mode & MEDICAL_SCAN_HEALTH) || !(id in missing))
			continue
		var/list/entry = list("name" = title, "missing" = TRUE, "missingText" = place.missing_text, "wounds" = list(), "embeds" = list())
		if(place.hand_index)
			entry["missingIcon"] = "handshake-slash"
		else if(place.support)
			entry["missingIcon"] = "crutch"
		scan.limb_rows[id] = entry

/obj/item/bodypart/proc/on_medical_scan(mob/living/carbon/body, datum/medical_scan/scan)
	SIGNAL_HANDLER
	if(owner == body && (scan.mode & (MEDICAL_SCAN_HEALTH | MEDICAL_SCAN_WOUNDS | MEDICAL_SCAN_MONITOR)))
		scan.offer(src, PROC_REF(read_medical_scan))

/obj/item/bodypart/proc/read_medical_scan(mob/living/carbon/body, datum/medical_scan/scan)
	SHOULD_NOT_SLEEP(TRUE)
	if(owner != body || body.limbs_by_id?[limb_slot_id] != src)
		return
	if(scan.mode == MEDICAL_SCAN_MONITOR)
		// У настенного силуэта одна лампа на зону. Показываем наибольшую долю урона среди одноимённых частей.
		var/list/zones = scan.data["zoneDamage"]
		if(zones && max_damage > 0)
			zones[body_zone] = max(zones[body_zone] || 0, (brute_dam + burn_dam) / max_damage)
		return
	if(scan.mode & MEDICAL_SCAN_WOUNDS)
		var/msg = ""
		for(var/datum/wound/wound as anything in wounds)
			msg += "[span_alert(wound.get_scanner_description(scan.viewer))]<br><br>"
		if(length(msg))
			scan.limb_rows[limb_slot_id] = msg
		return
	if(!brute_dam && !burn_dam && !length(wounds) && !length(embedded_objects))
		return
	var/list/injuries = list()
	var/list/embeds = list()
	for(var/datum/wound/wound as anything in wounds)
		injuries += list(list("name" = wound.ru_name, "icon" = wound.scanner_icon, "severity" = wound.severity_text(), "treatment" = strip_html_tags(wound.treat_text), "details" = strip_html_tags(replacetext(wound.get_scanner_description(scan.viewer), "<br>", "\n"))))
	for(var/obj/item/embedded as anything in embedded_objects)
		embeds += embedded.name
	scan.limb_rows[limb_slot_id] = list("name" = scan.limb_names[limb_slot_id], "missing" = FALSE, "brute" = round(brute_dam, 0.001), "burn" = round(burn_dam, 0.001), "wounds" = injuries, "embeds" = embeds)

/datum/species/proc/on_medical_scan(mob/living/carbon/body, datum/medical_scan/scan)
	SIGNAL_HANDLER
	if(is_active_on(body) && (scan.mode & MEDICAL_SCAN_HEALTH))
		scan.offer(src, PROC_REF(read_medical_scan))

/datum/species/zombie/on_medical_scan(mob/living/carbon/body, datum/medical_scan/scan)
	. = ..()
	if(is_active_on(body))
		. |= COMPONENT_SCAN_UNSTABLE

/datum/species/proc/read_medical_scan(mob/living/carbon/body, datum/medical_scan/scan)
	SHOULD_NOT_SLEEP(TRUE)
	if(!is_active_on(body))
		return
	if(ishuman(body))
		var/mob/living/carbon/human/human = body
		scan.data["species"] = human.dna.custom_species || name
		scan.data["similarSpecies"] = name
		scan.data["speciesColor"] = human.spec_trait_examine_color()
	var/datum/species/prototype = GLOB.species_datums[id]
	var/compare = scan.advanced && prototype?.type == type
	var/list/slots = organ_slots()
	var/modified = compare && (mutanthands != prototype.mutanthands || length(slots) != length(prototype.organ_slots()))
	for(var/slot in slots)
		var/datum/organ_slot/place = slots[slot]
		var/organ_type = resolve_organ_type(slot)
		if(organ_type)
			scan.check_organ(body, slot, organ_type)
		if(compare && !modified)
			var/datum/organ_slot/original = prototype.resolve_organ_socket(slot)
			if(!original || place.socket.item_type != original.socket.item_type || place.socket.type != original.socket.type || place.limb_id != original.limb_id || place.zone != original.zone)
				modified = TRUE
	if(scan.advanced && ishuman(body))
		if(body.dna.check_mutation(HULK) || flying_species != initial(flying_species))
			scan.add_diagnosis(span_info("У субъекта имеются мутации."))
		else if(modified)
			scan.add_diagnosis(span_info("У субъекта имеются [scan.data["robotic"] ? "неоригинальные внутренние детали" : "неродные внутренние органы"]."))
	var/datum/organ_socket/consciousness/carrier_socket = resolve_consciousness_socket()
	if(carrier_socket && !body.get_consciousness_component())
		scan.add_missing(body.get_brain_name(include_missing = TRUE), carrier_socket.item_type)
