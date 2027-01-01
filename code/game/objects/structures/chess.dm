/obj/structure/chess
	anchored = FALSE
	density = FALSE
	icon = 'icons/obj/chess.dmi'
	icon_state = "singularity_s1"
	name = "Singularity"
	desc = "Вас только что разыграл шахматный гроссмейстер Синдиката! Сообщите об этом в ЦентКом."
	max_integrity = 100

/obj/structure/chess/wrench_act(mob/user, obj/item/tool)
	to_chat(user, "<span class='notice'>You take apart the chess piece.</span>")
	var/obj/item/stack/sheet/metal/M = new (drop_location(), 2)
	M.add_fingerprint(user)
	tool.play_tool_sound(src)
	qdel(src)
	return TRUE

/obj/structure/chess/whitepawn
	name = "\improper White Pawn"
	desc = "Белая пешка. Выполните эффектное взятие на проходе и выслушайте обвинения в жульничестве."
	icon_state = "white_pawn"

/obj/structure/chess/whiterook
	name = "\improper White Rook"
	desc = "Белая ладья, также известная как тура. Ходит на любое количество клеток по прямой. Участвует в особом ходе — рокировке."
	icon_state = "white_rook"

/obj/structure/chess/whiteknight
	name = "\improper White Knight"
	desc = "Белый конь. Ха. Может перепрыгивать через другие фигуры, двигаясь буквой Г."
	icon_state = "white_knight"

/obj/structure/chess/whitebishop
	name = "\improper White Bishop"
	desc = "Белый слон. Ходит на любое количество клеток по диагонали."
	icon_state = "white_bishop"

/obj/structure/chess/whitequeen
	name = "\improper White Queen"
	desc = "Белый ферзь. Ходит на любое количество клеток по прямой или диагонали."
	icon_state = "white_queen"

/obj/structure/chess/whiteking
	name = "\improper White King"
	desc = "Белый король. Ходит на одну клетку в любом направлении."
	icon_state = "white_king"

/obj/structure/chess/blackpawn
	name = "\improper Black Pawn"
	desc = "Чёрная пешка. Выполните эффектное взятие на проходе и выслушайте обвинения в жульничестве."
	icon_state = "black_pawn"

/obj/structure/chess/blackrook
	name = "\improper Black Rook"
	desc = "Чёрная ладья, также известная как тура. Ходит на любое количество клеток по прямой. Участвует в особом ходе — рокировке."
	icon_state = "black_rook"

/obj/structure/chess/blackknight
	name = "\improper Black Knight"
	desc = "Чёрный конь. Может перепрыгивать через другие фигуры, двигаясь буквой Г."
	icon_state = "black_knight"

/obj/structure/chess/blackbishop
	name = "\improper Black Bishop"
	desc = "Чёрный слон. Ходит на любое количество клеток по диагонали."
	icon_state = "black_bishop"

/obj/structure/chess/blackqueen
	name = "\improper Black Queen"
	desc = "Чёрный ферзь. Ходит на любое количество клеток по прямой или диагонали."
	icon_state = "black_queen"

/obj/structure/chess/blackking
	name = "\improper Black King"
	desc = "Чёрный король. Ходит на одну клетку в любом направлении."
	icon_state = "black_king"

/obj/structure/chess/checker
	icon_state = "white_checker_man"
	name = "\improper Probably a White Checker"
	desc = "Это странно. Пожалуйста, сообщите администрации, как Вам удалось получить родительскую шашку. Спасибо!"

/obj/structure/chess/checker/whiteman
	name = "\improper White Checker Man"
	desc = "Белая шашка. Выглядит подозрительно, как сплющенная шахматная пешка."
	icon_state = "white_checker_man"

/obj/structure/chess/checker/whiteking
	name = "\improper White Checker King"
	desc = "Белая шашка. Сложена в стопку — дамка!"
	icon_state = "white_checker_king"

/obj/structure/chess/checker/blackman
	name = "\improper Black Checker Man"
	desc = "Черная шашка. Выглядит подозрительно, как сплющенная шахматная пешка."
	icon_state = "black_checker_man"

/obj/structure/chess/checker/blackking
	name = "\improper Black Checker King"
	desc = "Чёрная шашка. Сложена в стопку — дамка!"
	icon_state = "black_checker_king"
