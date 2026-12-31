/obj/item/borg/upgrade/expand
	var/ExpandSize = 200

/obj/item/borg/upgrade/expand/attack_self(mob/user)
	if(src && !user.incapacitated() && in_range(user,src))
		ExpandSize = tgui_input_number(user, "Выберите размер при увеличении (101–250).", "Размер при увеличении", null)
		if(src && ExpandSize && !user.incapacitated() && in_range(user,src))
			sanitize_integer(ExpandSize, 101, 250, 200) //sanitize_integer won't work!
			if(!(101 <= ExpandSize && ExpandSize <= 250) || !isnum(ExpandSize) || ExpandSize == null || ExpandSize <= 0)
				ExpandSize = 200
			if(ExpandSize <= 0)
				ExpandSize = 200
			to_chat(user, "<span class='notice'>Expand set to [ExpandSize] %.</span>")
			return ExpandSize

/obj/item/borg/upgrade/shrink
	var/ShrinkSize = 50

/obj/item/borg/upgrade/shrink/attack_self(mob/user)
	if(src && !user.incapacitated() && in_range(user,src))
		ShrinkSize = tgui_input_number(user, "Выберите размер при уменьшении (50–99).", "Размер при уменьшении", null)
		if(src && ShrinkSize && !user.incapacitated() && in_range(user,src))
			sanitize_integer(ShrinkSize, 50, 99, 50) //sanitize_integer won't work!
			if(!(50 <= ShrinkSize && ShrinkSize <= 99) || !isnum(ShrinkSize) || ShrinkSize == null || ShrinkSize <= 0)
				ShrinkSize = 50
			if(ShrinkSize <= 0)
				ShrinkSize = 50
			to_chat(user, "<span class='notice'>Shrink set to [ShrinkSize] %.</span>")
			return ShrinkSize
