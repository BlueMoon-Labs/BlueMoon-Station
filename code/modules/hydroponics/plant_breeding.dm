// Cross-pollination, cuttings and mutation controls adapted from /tg/station (NovaSector and Bubberstation).
/obj/machinery/hydroponics/proc/pollinate()
	being_pollinated = FALSE
	if(!myseed || dead || plant_health <= 0 || !isturf(loc))
		return
	// Обходим только восемь соседних клеток, не создавая полный список объектов через oview().
	for(var/direction in GLOB.alldirs)
		var/turf/neighbor_turf = get_step(src, direction)
		if(!neighbor_turf)
			continue
		for(var/obj/machinery/hydroponics/neighbor as anything in neighbor_turf)
			var/obj/item/seeds/recipient = neighbor.myseed
			if(!recipient || neighbor.dead || neighbor.plant_health <= 0 || !Adjacent(neighbor))
				continue
			being_pollinated = TRUE
			if(myseed.potency >= 0)
				recipient.set_potency(round(recipient.potency + (myseed.potency - recipient.potency) * 0.1))
			if(myseed.instability >= 0 && !recipient.get_gene(/datum/plant_gene/trait/safe_instability))
				recipient.set_instability(round(recipient.instability + (myseed.instability - recipient.instability) * 0.1))
			if(myseed.yield >= 0)
				recipient.set_yield(round((recipient.yield + myseed.yield) * 0.5))
			if(recipient.instability >= 20 && prob(70))
				recipient.accept_pollen(myseed)

/obj/machinery/hydroponics/proc/lock_mutation(obj/item/gun/energy/floragun/flowergun, mob/user)
	var/obj/item/seeds/plant = myseed
	if(!plant || dead)
		balloon_alert(user, "нет живого растения!")
		return
	if(!length(plant.mutatelist) || plant.get_gene(/datum/plant_gene/trait/never_mutate))
		balloon_alert(user, "нет доступных мутаций!")
		return
	if(plant.endurance <= 20)
		balloon_alert(user, "не хватает выносливости!")
		return
	var/obj/item/stock_parts/cell/cell = flowergun.cell
	if(!cell || cell.charge < cell.maxcharge)
		balloon_alert(user, "нужен полный заряд!")
		return
	var/list/choices = list()
	for(var/obj/item/seeds/mutation as anything in plant.mutatelist)
		choices[initial(mutation.plantname)] = mutation
	var/choice = tgui_input_list(user, "Выберите мутацию для фиксации.", "Фиксация мутации", sort_list(choices))
	if(!choice || QDELETED(src) || QDELETED(plant) || QDELETED(flowergun) || QDELETED(cell))
		return
	var/mutation = choices[choice]
	if(myseed != plant || dead || plant.endurance <= 20 || !(mutation in plant.mutatelist) || plant.get_gene(/datum/plant_gene/trait/never_mutate))
		return
	if(flowergun.cell != cell || cell.charge < cell.maxcharge || flowergun.loc != user || !user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		return
	if(!cell.use(cell.charge))
		return
	plant.locked_mutation = mutation
	plant.set_endurance(round(plant.endurance / 2))
	adjustHealth(0)
	flowergun.update_icon()
	to_chat(user, span_notice("Вы фиксируете мутацию [plant.plantname]: [choice]."))

/obj/item/plant_graft
	name = "plant cutting"
	desc = "Черенок можно посадить в пустой лоток или привить другому растению."
	icon = 'icons/obj/hydroponics/plant_breeding.dmi'
	icon_state = "graft_plant"
	w_class = WEIGHT_CLASS_SMALL
	var/obj/item/seeds/plant_dna

/obj/item/plant_graft/Initialize(mapload, obj/item/seeds/donor)
	. = ..()
	if(!donor)
		return
	plant_dna = donor.Copy()
	plant_dna.forceMove(src)
	name = "черенок: [donor.plantname]"

/obj/item/plant_graft/Destroy()
	QDEL_NULL(plant_dna)
	return ..()

/obj/item/plant_graft/examine(mob/user)
	. = ..()
	var/datum/plant_gene/trait/gene = plant_dna?.graft_gene
	if(gene)
		. += span_notice("Передаёт признак: [initial(gene.name)].")

/obj/machinery/hydroponics/secondary_attackby_hint(obj/item/held_item, mob/living/user)
	if(istype(held_item, /obj/item/cultivator) && harvest && myseed && !myseed.graft_taken)
		return "Срезать черенок"
	return ..()

/obj/machinery/hydroponics/altattackby(obj/item/tool, mob/user, params)
	if(!istype(tool, /obj/item/cultivator))
		return ..()
	if(!harvest || !myseed || dead || myseed.graft_taken)
		balloon_alert(user, "нет подходящего черенка!")
		return TRUE
	myseed.graft_taken = TRUE
	var/obj/item/plant_graft/cutting = new(drop_location(), myseed)
	user.put_in_hands(cutting)
	balloon_alert(user, "черенок срезан")
	return TRUE

/obj/machinery/hydroponics/proc/use_graft(obj/item/plant_graft/cutting, mob/user)
	var/obj/item/seeds/donor = cutting.plant_dna
	if(!donor || dead && myseed)
		return TRUE
	if(!myseed)
		cutting.plant_dna = null
		myseed = donor
		donor.forceMove(src)
		dead = FALSE
		harvest = FALSE
		being_pollinated = FALSE
		age = 1
		lastproduce = 0
		plant_health = donor.endurance
		lastcycle = world.time
		TRAY_NAME_UPDATE
		desc = donor.product ? initial(donor.product.desc) : initial(desc)
		balloon_alert(user, "черенок посажен")
	else
		if(donor.graft_gene && !myseed.is_gene_forbidden(donor.graft_gene))
			var/trait_type = donor.graft_gene
			var/datum/plant_gene/trait/gene = new trait_type
			if(gene.can_add(myseed))
				myseed.genes += gene
				gene.apply_vars(myseed)
				to_chat(user, span_notice("Прививка передаёт [myseed.plantname] признак [gene.get_name()]."))
			else
				qdel(gene)
		myseed.set_lifespan(max(myseed.lifespan, round((myseed.lifespan + 2 * donor.lifespan) / 3)))
		myseed.set_endurance(max(myseed.endurance, round((myseed.endurance + 2 * donor.endurance) / 3)))
		myseed.set_production(min(myseed.production, round((myseed.production + 2 * donor.production) / 3)))
		myseed.set_weed_rate(min(myseed.weed_rate, round((myseed.weed_rate + 2 * donor.weed_rate) / 3)))
		myseed.set_weed_chance(min(myseed.weed_chance, round((myseed.weed_chance + 2 * donor.weed_chance) / 3)))
		myseed.set_yield(max(myseed.yield, round((myseed.yield + 2 * donor.yield) / 3)))
		balloon_alert(user, "черенок привит")
	qdel(cutting)
	machine_wake()
	update_icon()
	return TRUE
