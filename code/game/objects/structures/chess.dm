/obj/structure/chess
	anchored = FALSE
	density = FALSE
	icon = 'icons/obj/chess.dmi'
	icon_state = "singularity_s1"
	name = "Singularity"
	desc = "Вас только что разыграл гроссмейстер Синдиката шахмат! Сообщите об этом в ЦентКом."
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
	desc = "Шахматная фигура белой пешки. Вас обвинят в мошенничестве при казни больного Эн Пассана."
	icon_state = "white_pawn"

/obj/structure/chess/whiterook
	name = "\improper White Rook"
	desc = "Шахматная фигура с белой ладьей. Также известен как замок. Можно перемещать любое количество плиток по прямой. У него есть особый прием, называемый рокировкой."
	icon_state = "white_rook"

/obj/structure/chess/whiteknight
	name = "\improper White Knight"
	desc = "Шахматная фигура белого коня. Ха. Он может прыгать через другие фигуры, двигаясь по буквам L."
	icon_state = "white_knight"

/obj/structure/chess/whitebishop
	name = "\improper White Bishop"
	desc = "Шахматная фигура белого слона. Он может перемещать любое количество плиток по диагонали."
	icon_state = "white_bishop"

/obj/structure/chess/whitequeen
	name = "\improper White Queen"
	desc = "Шахматная фигура белого ферзя. Он может перемещать любое количество плиток по диагонали и прямым линиям."
	icon_state = "white_queen"

/obj/structure/chess/whiteking
	name = "\improper White King"
	desc = "Шахматная фигура белого короля. Он может перемещать любую плитку в одном направлении."
	icon_state = "white_king"

/obj/structure/chess/blackpawn
	name = "\improper Black Pawn"
	desc = "Шахматная фигура черной пешки. Вас обвинят в мошенничестве при казни больного Эн Пассана."
	icon_state = "black_pawn"

/obj/structure/chess/blackrook
	name = "\improper Black Rook"
	desc = "Шахматная фигура с черной ладьей. Также известен как замок. Можно перемещать любое количество плиток по прямой. У него есть особый прием, называемый рокировкой."
	icon_state = "black_rook"

/obj/structure/chess/blackknight
	name = "\improper Black Knight"
	desc = "Шахматная фигура черного коня. Он может прыгать через другие фигуры, двигаясь по буквам L."
	icon_state = "black_knight"

/obj/structure/chess/blackbishop
	name = "\improper Black Bishop"
	desc = "Шахматная фигура черного слона. Он может перемещать любое количество плиток по диагонали."
	icon_state = "black_bishop"

/obj/structure/chess/blackqueen
	name = "\improper Black Queen"
	desc = "Шахматная фигура чёрного ферзя. Он может перемещать любое количество плиток по диагонали и прямым линиям."
	icon_state = "black_queen"

/obj/structure/chess/blackking
	name = "\improper Black King"
	desc = "Шахматная фигура черного короля. Он может перемещать одну плитку в любом направлении."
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
	desc = "Белая шашка. Он сложен!"
	icon_state = "white_checker_king"

/obj/structure/chess/checker/blackman
	name = "\improper Black Checker Man"
	desc = "Черная шашка. Выглядит подозрительно, как сплющенная шахматная пешка."
	icon_state = "black_checker_man"

/obj/structure/chess/checker/blackking
	name = "\improper Black Checker King"
	desc = "Черная шашка. Он сложен!"
	icon_state = "black_checker_king"
