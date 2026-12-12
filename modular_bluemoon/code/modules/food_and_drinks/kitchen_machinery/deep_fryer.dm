// Bluemoon ADD: Vox provenance travels with detached parts instead of relying on their sprites.
/obj/item/bodypart
	var/vox_origin = FALSE

/obj/item/organ
	var/vox_origin = FALSE

/obj/machinery/deepfryer/proc/is_vox_fry_ingredient(obj/item/ingredient) // Bluemoon ADD
	if(istype(ingredient, /obj/item/bodypart))
		var/obj/item/bodypart/part = ingredient
		return !part.owner && (part.vox_origin || part.species_id == SPECIES_VOX)
	if(istype(ingredient, /obj/item/organ))
		var/obj/item/organ/organ = ingredient
		return !organ.owner && organ.vox_origin
	return FALSE

/obj/machinery/deepfryer/proc/serve_fried_vox(obj/item/ingredient, mob/user) // Bluemoon ADD
	if(QDELETED(ingredient))
		return
	var/obj/item/reagent_containers/food/snacks/fried_vox/bucket = new(drop_location())
	ingredient.transfer_fingerprints_to(bucket)
	qdel(ingredient)
	reagents.remove_reagent(/datum/reagent/consumable/cooking_oil, oil_use)
	playsound(src, 'sound/machines/ding.ogg', 50, TRUE)
	to_chat(user, span_notice("Готово: [bucket]."))
	if(Adjacent(user) && !issilicon(user))
		user.put_in_hands(bucket)
