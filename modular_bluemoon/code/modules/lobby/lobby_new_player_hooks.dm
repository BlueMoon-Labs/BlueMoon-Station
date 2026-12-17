/datum/hud/new_player

/datum/hud/new_player/proc/populate_buttons(mob/dead/new_player/owner)

/mob/dead/new_player/create_mob_hud()
	return

/mob/dead/new_player/proc/new_player_panel()
	return

/mob/dead/new_player/close_spawn_windows()
	bm_hide_lobby()
	return ..()

/mob/dead/new_player/Logout()
	bm_assets_sent = FALSE
	bm_lobby_visible = FALSE
	bm_lobby_ready = FALSE
	bm_lobby_music_path = ""
	bm_lobby_music_rsc = null
	bm_lobby_music_rsc_path = ""
	bm_lobby_track_name = ""
	SStitle_bm?.update_player_counts_all()
	return ..()

/client/proc/bm_push_lobby_music()
	var/mob/dead/new_player/player = mob
	if(!istype(player))
		return
	if(SStitle_bm?.is_lobby_overloaded())
		if(player.bm_is_lobby_viewer())
			SStitle_bm.queue_lobby_music(src)
		return
	if(!player.bm_is_lobby_viewer())
		return
	if(!(prefs?.toggles & SOUND_LOBBY))
		return
	var/music_path = player.bm_lobby_music_path
	var/track_name = player.bm_lobby_track_name
	if(!music_path)
		music_path = SSticker?.login_music
		if(music_path)
			// Сохраняем чтобы _lobby_tick не повторял доставку
			player.bm_lobby_music_path = music_path
	if(!music_path || !fexists(music_path))
		return
	if(!track_name)
		track_name = music_path
		var/last_slash = findlasttext(track_name, "/")
		if(last_slash)
			track_name = copytext(track_name, last_slash + 1)
		var/dot_pos = findlasttext(track_name, ".")
		if(dot_pos > 1)
			track_name = copytext(track_name, 1, dot_pos)
		track_name = replacetext(replacetext(track_name, "_", " "), "-", " ")
		// Сохраняем имя трека для повторных вызовов
		player.bm_lobby_track_name = track_name

	var/artist = ""
	var/cover_file = ""
	var/list/meta = SStitle_bm?.get_title_music_metadata(music_path)
	if(islist(meta))
		if(istext(meta["title"]) && meta["title"])
			track_name = meta["title"]
		if(istext(meta["artist"]))
			artist = meta["artist"]
		var/cover_name = meta["cover"]
		if(istext(cover_name) && cover_name && !findtext(cover_name, "/") && !findtext(cover_name, "\\") && !findtext(cover_name, ".."))
			var/lower_cover = lowertext(cover_name)
			var/cover_ext = ""
			if(copytext(lower_cover, length(lower_cover) - 3) == ".jpg")
				cover_ext = ".jpg"
			else if(copytext(lower_cover, length(lower_cover) - 4) == ".jpeg")
				cover_ext = ".jpeg"
			else if(copytext(lower_cover, length(lower_cover) - 3) == ".png")
				cover_ext = ".png"
			if(cover_ext)
				var/cover_path = "[BM_TITLE_MUSIC_COVERS][cover_name]"
				if(fexists(cover_path))
					var/cover_rsc = fcopy_rsc(cover_path)
					if(cover_rsc)
						if(bm_lobby_music_cover_rsc == cover_rsc && bm_lobby_music_cover_file)
							cover_file = bm_lobby_music_cover_file
						else
							bm_lobby_music_cover_seq++
							cover_file = "bm_album_cover_[bm_lobby_music_cover_seq][cover_ext]"
							src << browse(cover_rsc, "file=[cover_file];display=0")
							bm_lobby_music_cover_rsc = cover_rsc
							bm_lobby_music_cover_file = cover_file

	if(player.bm_lobby_music_rsc_path != music_path || !player.bm_lobby_music_rsc)
		player.bm_lobby_music_rsc = fcopy_rsc(music_path)
		player.bm_lobby_music_rsc_path = music_path
	if(player.bm_lobby_music_rsc && bm_lobby_music_sent_rsc != player.bm_lobby_music_rsc)
		src << browse(player.bm_lobby_music_rsc, "file=bm_lobby_music.ogg;display=0")
		bm_lobby_music_sent_rsc = player.bm_lobby_music_rsc
	src << output("bm_lobby_music.ogg", "bm_lobby_browser:bm_load_audio")
	if(track_name)
		src << output(track_name, "bm_lobby_browser:bm_set_audio_track")
	src << output(artist, "bm_lobby_browser:bm_set_audio_artist")
	src << output(cover_file, "bm_lobby_browser:bm_set_audio_cover")

/client/playtitlemusic(vol = 85)
	if(!istype(mob, /mob/dead/new_player))
		return ..()
