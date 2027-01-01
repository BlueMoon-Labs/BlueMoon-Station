#define SYNDIMATIC_PAGE_SIZE 12
#define SYNDIMATIC_FEED_BATCH_SIZE 6
#define SYNDIMATIC_COMMENT_PAGE_SIZE 20
#define SYNDIMATIC_FOLLOW_STRIP_SIZE 8

/datum/mind/proc/set_syndimatic_character(datum/preferences/prefs, account_key, mob/living/carbon/human/character)
	if(!prefs.path || !account_key)
		return
	syndimatic_character_id = prefs.syndimatic_character_id
	if(!syndimatic_character_id)
		// Старые резервные копии могут не успеть получить поле при штатном пересохранении.
		syndimatic_character_id = rustg_hash_string(RUSTG_HASH_SHA256, "syndimatic/[prefs.path]/[prefs.default_slot]")
	syndimatic_profile_id = rustg_hash_string(RUSTG_HASH_SHA256, "[account_key]/[syndimatic_character_id]")
	syndimatic_owner_ckey = account_key
	syndimatic_owner_account = syndimatic_account_id(account_key)
	syndimatic_character_name = character.real_name
	syndimatic_shared_post_limit = null
	syndimatic_first_portrait = null
	syndimatic_owner_link = SSpersistence.get_syndimatic_owner_link(syndimatic_character_id, account_key, syndimatic_owner_account)
	if(syndimatic_owner_link)
		syndimatic_profile_id = syndimatic_owner_link["profile"]
		syndimatic_owner_account = SSpersistence.get_syndimatic_profile_account(syndimatic_profile_id)
		var/list/shared_profile = SSpersistence.get_syndimatic_profile(syndimatic_profile_id)
		syndimatic_character_name = shared_profile["name"]
		syndimatic_shared_post_limit = SSpersistence.get_shared_syndimatic_post_limit(syndimatic_owner_account)
	SSpersistence.claim_syndimatic_warnings(syndimatic_profile_id, syndimatic_owner_account)
	set_syndimatic_notifications(prefs.syndimatic_notifications)
	for(var/portrait in character.dna.headshot_links)
		syndimatic_first_portrait = html_decode(sanitize_headshot_link(html_decode(portrait)))
		if(syndimatic_first_portrait)
			break

/datum/mind/proc/has_syndimatic_access()
	if(!syndimatic_profile_id || SSpersistence.syndimatic_profiles_deleting[syndimatic_profile_id])
		return FALSE
	return !syndimatic_owner_link || SSpersistence.syndimatic_profile_owners[syndimatic_character_id] == syndimatic_owner_link

/datum/mind/proc/set_syndimatic_notifications(enabled)
	syndimatic_notifications = enabled
	refresh_syndimatic_subscriber()

/datum/mind/proc/refresh_syndimatic_subscriber()
	if(syndimatic_notifications || SSpersistence.syndimatic_follows[syndimatic_owner_account])
		SSpersistence.syndimatic_subscribers |= WEAKREF(src)
	else
		SSpersistence.syndimatic_subscribers.Remove(weak_reference)

/datum/computer_file/program/syndimatic
	filename = "Syndimatic"
	filedesc = "Syndimatic"
	program_icon = "images"
	category = PROGRAM_CATEGORY_CREW
	extended_desc = "Общая лента фотографий с профилями, подписками, отметками «Нравится» и комментариями."
	usage_flags = PROGRAM_PDA
	size = 2
	tgui_id = "NtosSyndimatic"

	var/datum/weakref/viewer_ref
	var/datum/weakref/viewer_ui_ref
	var/viewer_profile_id
	var/profile_id
	var/post_id
	var/list/post_media
	var/gallery_page = 1
	var/comment_page = 0
	var/comment_serial = 0
	var/draft_kind
	var/draft_id
	var/datum/picture/draft_photo
	var/editing_profile = FALSE
	var/viewing_blocks = FALSE
	var/browse_view = "feed"
	var/feed_limit = SYNDIMATIC_FEED_BATCH_SIZE
	var/comment_sort = "oldest"
	var/list/feed_sent_ids
	var/viewer_account_id
	var/showing_follow_list = FALSE
	var/list/cached_follows
	var/cached_follow_post_version = -1
	var/list/follow_authors
	var/list/follow_posts
	var/administration_mode = FALSE
	var/hide_nsfw = FALSE
	var/list/filtered_feed
	var/filtered_feed_version = -1

/datum/computer_file/program/syndimatic/Destroy()
	close_syndimatic_window()
	return ..()

/datum/computer_file/program/syndimatic/kill_program(forced = FALSE)
	close_syndimatic_window()
	return ..()

/datum/computer_file/program/syndimatic/ui_interact(mob/user, datum/tgui/ui)
	if(!can_view_syndimatic(user))
		return
	var/datum/tgui/current_ui = viewer_ui_ref?.resolve()
	var/datum/mind/actor = get_syndimatic_actor(user)
	if(current_ui?.user == user && viewer_profile_id == actor?.syndimatic_profile_id)
		if(!current_ui.initialized || SStgui.try_update_ui(user, src, current_ui))
			return
	if(current_ui)
		close_syndimatic_window()
	open_syndimatic_ui(user)

/datum/computer_file/program/syndimatic/ui_status(mob/user, datum/ui_state/state)
	if(!user?.client || viewer_ref?.resolve() != user || computer?.active_program != src || !computer.enabled)
		return UI_CLOSE
	if(administration_mode && !check_rights_for(user.client, R_ADMIN))
		return UI_CLOSE
	var/datum/mind/actor = get_syndimatic_actor(user)
	if(viewer_profile_id != actor?.syndimatic_profile_id)
		return UI_CLOSE
	return ..()

/datum/computer_file/program/syndimatic/ui_close(mob/user, datum/tgui/ui)
	if(viewer_ui_ref?.resolve() == ui)
		clear_syndimatic_session()
	return ..()

/datum/computer_file/program/syndimatic/Topic(href, href_list)
	. = ..()
	if(. || QDELETED(src))
		return
	var/destination = href_list["syndimatic_open"]
	if(destination != "feed" && destination != "post")
		return
	var/mob/user = usr
	var/datum/mind/actor = get_syndimatic_actor(user)
	var/obj/item/modular_computer/device = computer
	var/obj/item/modular_computer/pda/pda = device
	if(!actor || !is_syndimatic_device() || QDELETED(device) || pda?.toff || !user.contains_atom(device))
		return
	var/datum/ui_state/state = ui_state(user)
	if(state.can_use_topic(device, user) != UI_INTERACTIVE || !(src in device.get_all_files()))
		return
	var/id = href_list["post"]
	if(destination == "post" && (!id || !SSpersistence.get_visible_syndimatic_post(id)))
		to_chat(user, span_warning("Публикация Syndimatic больше недоступна."))
		return
	if(!device.enabled && !device.turn_on(user, FALSE))
		return
	if(!device.use_power() || (!device.screen_on && !issilicon(user)))
		return
	if(device.active_program != src && !device.switch_program(src, user))
		return
	var/datum/tgui/main_ui = SStgui.get_open_ui(user, device)
	main_ui?.close()

	var/datum/tgui/current_ui = viewer_ui_ref?.resolve()
	if(viewer_ui_ref && (!current_ui || current_ui.user != user || viewer_profile_id != actor.syndimatic_profile_id))
		close_syndimatic_window()
		current_ui = null
	reset_syndimatic_navigation()
	browse_view = "feed"
	showing_follow_list = FALSE
	if(destination == "post")
		set_syndimatic_post(id)
	if(!current_ui)
		open_syndimatic_ui(user)
	else if(current_ui.initialized)
		current_ui.send_update()
	else
		current_ui.update_on_ready = TRUE

/datum/computer_file/program/syndimatic/proc/can_view_syndimatic(mob/user)
	if(!user?.client || !is_syndimatic_device() || !computer.enabled || computer.active_program != src)
		return FALSE
	if(IsAdminGhost(user))
		return TRUE
	if(!isliving(user))
		return FALSE
	var/datum/ui_state/state = ui_state(user)
	return state.can_use_topic(computer, user) == UI_INTERACTIVE

/datum/computer_file/program/syndimatic/proc/is_syndimatic_device()
	return istype(computer, /obj/item/modular_computer/pda) || istype(computer, /obj/item/modular_computer/synth_internal)

/datum/computer_file/program/syndimatic/proc/get_syndimatic_actor(mob/user)
	var/datum/mind/actor = user?.mind
	if(actor?.syndimatic_owner_ckey && user.client?.ckey == actor.syndimatic_owner_ckey && actor.has_syndimatic_access())
		return actor
	return null

/datum/computer_file/program/syndimatic/proc/open_syndimatic_ui(mob/user)
	viewer_ref = WEAKREF(user)
	var/datum/mind/actor = get_syndimatic_actor(user)
	viewer_profile_id = actor?.syndimatic_profile_id
	viewer_account_id = actor?.syndimatic_owner_account
	var/list/profile = SSpersistence.get_syndimatic_profile(viewer_profile_id)
	if(actor && syndimatic_profile_name_reserved(actor.syndimatic_character_name))
		to_chat(user, span_warning("Это имя зарезервировано для профиля администрации Syndimatic."))
	if(profile && !actor.syndimatic_owner_link && (profile["name"] != actor.syndimatic_character_name || profile["account"] != viewer_account_id))
		var/list/updated_profile = profile.Copy()
		if(!syndimatic_profile_name_reserved(actor.syndimatic_character_name))
			updated_profile["name"] = actor.syndimatic_character_name
		updated_profile["account"] = viewer_account_id
		if(SSpersistence.save_syndimatic_profile(viewer_profile_id, updated_profile))
			SSpersistence.notify_syndimatic_viewers(src, profile_id = viewer_profile_id)
	var/datum/tgui/ui = new(user, src, tgui_id, filedesc)
	viewer_ui_ref = WEAKREF(ui)
	RegisterSignal(user, COMSIG_MOB_CLIENT_LOGOUT, PROC_REF(on_syndimatic_logout))
	RegisterSignal(ui, COMSIG_PARENT_QDELETING, PROC_REF(on_syndimatic_ui_deleted))
	SSpersistence.syndimatic_viewers |= WEAKREF(src)
	ui.set_autoupdate(FALSE)
	if(ui.open())
		ui.send_asset(get_asset_datum(/datum/asset/simple/headers))
	else
		qdel(ui)

/datum/computer_file/program/syndimatic/proc/on_syndimatic_logout()
	SIGNAL_HANDLER
	close_syndimatic_window()

/datum/computer_file/program/syndimatic/proc/on_syndimatic_ui_deleted()
	SIGNAL_HANDLER
	clear_syndimatic_session()

/datum/computer_file/program/syndimatic/proc/close_syndimatic_window()
	if(!viewer_ui_ref)
		return
	var/datum/tgui/ui = viewer_ui_ref.resolve()
	clear_syndimatic_session()
	ui?.close()

/datum/computer_file/program/syndimatic/proc/clear_syndimatic_session()
	var/mob/viewer = viewer_ref?.resolve()
	if(viewer)
		UnregisterSignal(viewer, COMSIG_MOB_CLIENT_LOGOUT)
	var/datum/tgui/ui = viewer_ui_ref?.resolve()
	if(ui)
		UnregisterSignal(ui, COMSIG_PARENT_QDELETING)
	SSpersistence.syndimatic_viewers -= WEAKREF(src)
	viewer_ref = null
	viewer_ui_ref = null
	viewer_profile_id = null
	viewer_account_id = null
	profile_id = null
	post_id = null
	post_media = null
	gallery_page = 1
	comment_page = 0
	comment_serial = 0
	comment_sort = "oldest"
	editing_profile = FALSE
	viewing_blocks = FALSE
	browse_view = "feed"
	feed_limit = SYNDIMATIC_FEED_BATCH_SIZE
	feed_sent_ids = null
	showing_follow_list = FALSE
	cached_follows = null
	cached_follow_post_version = -1
	follow_authors = null
	follow_posts = null
	administration_mode = FALSE
	hide_nsfw = FALSE
	filtered_feed = null
	filtered_feed_version = -1
	clear_syndimatic_draft()

/datum/computer_file/program/syndimatic/proc/clear_syndimatic_draft()
	draft_kind = null
	draft_id = null
	QDEL_NULL(draft_photo)

/datum/computer_file/program/syndimatic/proc/reset_syndimatic_navigation()
	clear_syndimatic_draft()
	profile_id = null
	post_id = null
	post_media = null
	comment_page = 0
	gallery_page = 1
	editing_profile = FALSE
	viewing_blocks = FALSE

/datum/computer_file/program/syndimatic/proc/set_syndimatic_post(id)
	post_id = id
	post_media = SSpersistence.get_syndimatic_media(id)
	comment_page = 1

/datum/computer_file/program/syndimatic/proc/shows_syndimatic_change(changed_post_id, changed_profile_id)
	if(changed_profile_id)
		// Имена авторов используются также в ленте и комментариях.
		return TRUE
	if(draft_photo || editing_profile)
		return FALSE
	if(!changed_post_id)
		return TRUE
	if(post_id)
		return post_id == changed_post_id
	var/list/post = SSpersistence.syndimatic_posts[changed_post_id]
	if(browse_view == "subscriptions" && !profile_id && !viewing_blocks)
		var/list/follows = viewer_account_id ? SSpersistence.syndimatic_follows[viewer_account_id] : null
		var/author = post?["author"]
		return author && !!follows?[author]
	return !profile_id || profile_id == post?["author"]

/datum/computer_file/program/syndimatic/ui_static_data(mob/user)
	return list(
		"captionLimit" = PHOTO_CAPTION_LIMIT,
		"descriptionLimit" = PHOTO_DESCRIPTION_LIMIT,
		"reasonLimit" = SYNDIMATIC_REASON_LIMIT,
	)

/datum/computer_file/program/syndimatic/ui_data(mob/user)
	var/list/data = get_header_data()
	var/datum/mind/actor = get_syndimatic_actor(user)
	var/has_admin_access = check_rights_for(user?.client, R_ADMIN)
	var/is_admin = administration_mode && has_admin_access
	add_syndimatic_profile_status(data, actor)
	data["isAdmin"] = is_admin
	data["hasAdminAccess"] = !!has_admin_access
	data["profileWarnings"] = null
	data["profilePublishBlockKey"] = null
	data["profileCommentBlockKey"] = null
	data["canSetNotifications"] = !!actor && !administration_mode
	data["notifications"] = !administration_mode && !!actor?.syndimatic_notifications
	data["view"] = browse_view
	data["hideNsfw"] = hide_nsfw
	if(viewing_blocks && is_admin)
		var/list/rows = list()
		for(var/id in SSpersistence.syndimatic_blocks)
			var/list/profile = SSpersistence.get_syndimatic_profile(id)
			if(profile)
				rows += list(list("id" = id, "name" = profile["name"]))
		data["view"] = "blocks"
		data["blocks"] = rows
		return data
	if(draft_photo)
		data["view"] = draft_kind
		data["draftId"] = draft_id
		data["media"] = draft_photo.photo_ui_media()
		return data
	if(post_id)
		var/list/post = SSpersistence.get_visible_syndimatic_post(post_id)
		if(post)
			data["view"] = "post"
			data["post"] = syndimatic_post_summary(post_id, post, include_avatar = TRUE)
			data["ownPost"] = !administration_mode && viewer_profile_id == post["author"]
			data["commentsDisabled"] = !!post["comments_disabled"]
			data["media"] = post_media
			var/list/likes = post["likes"]
			data["liked"] = !administration_mode && viewer_profile_id && !!likes[viewer_profile_id]
			data["commentsOpen"] = comment_page > 0
			if(comment_page)
				var/list/comments = post["comments"]
				if(comment_sort == "popular" && length(comments) > 1)
					comments = SSpersistence.get_syndimatic_ranked_comments(post_id, comments)
				var/pages = max(1, CEILING(length(comments) / SYNDIMATIC_COMMENT_PAGE_SIZE, 1))
				comment_page = clamp(comment_page, 1, pages)
				var/start = (comment_page - 1) * SYNDIMATIC_COMMENT_PAGE_SIZE + 1
				var/list/rows = list()
				for(var/index = start to min(start + SYNDIMATIC_COMMENT_PAGE_SIZE - 1, length(comments)))
					var/list/comment = comments[comment_sort == "oldest" ? length(comments) - index + 1 : index]
					var/list/author_profile = SSpersistence.get_syndimatic_profile(comment["author"])
					var/list/comment_likes = comment["likes"]
					var/list/comment_dislikes = comment["dislikes"]
					var/vote = (!administration_mode && viewer_profile_id) ? (comment_likes?[viewer_profile_id] ? 1 : (comment_dislikes?[viewer_profile_id] ? -1 : 0)) : 0
					rows += list(list(
						"id" = comment["id"],
						"authorId" = comment["author"],
						"author" = author_profile?["name"] || comment["name"],
						"avatar" = author_profile?["avatar"],
						"text" = comment["text"],
						"likes" = length(comment_likes),
						"dislikes" = length(comment_dislikes),
						"vote" = vote,
						"ownComment" = (is_admin ? SYNDIMATIC_ADMIN_PROFILE_ID : viewer_profile_id) == comment["author"],
					))
				data["comments"] = rows
				data["commentSerial"] = comment_serial
				data["commentSort"] = comment_sort
				data["page"] = comment_page
				data["pages"] = pages
			return data
		post_id = null
		post_media = null
		comment_page = 0
	if(profile_id)
		var/list/profile = SSpersistence.get_syndimatic_profile(profile_id)
		if(profile)
			data["view"] = "profile"
			data["profile"] = list("name" = profile["name"], "description" = profile["description"], "avatar" = profile["avatar"])
			var/is_administration_profile = profile_id == SYNDIMATIC_ADMIN_PROFILE_ID
			var/owns_profile = !administration_mode && profile_id == viewer_profile_id
			var/account
			if(!is_administration_profile)
				account = owns_profile ? viewer_account_id : SSpersistence.get_syndimatic_profile_account(profile_id)
			var/can_view_moderation = !is_administration_profile && (owns_profile || is_admin || (account && account == viewer_account_id))
			data["administrationProfile"] = is_administration_profile
			data["ownProfile"] = owns_profile || (is_admin && is_administration_profile)
			if(can_view_moderation)
				data["profileWarnings"] = SSpersistence.syndimatic_warning_rows(profile_id, account, is_admin)
			data["followerCount"] = SSpersistence.syndimatic_follower_counts[profile_id] || 0
			if(actor && owns_profile)
				var/datum/preferences/prefs = user.client?.prefs
				var/maximum = actor.syndimatic_shared_post_limit || syndimatic_post_limit(actor.syndimatic_owner_ckey)
				data["photoLimit"] = actor.syndimatic_shared_post_limit || syndimatic_effective_post_limit(maximum, prefs?.syndimatic_photo_limit)
				data["photoLimitOptions"] = syndimatic_post_limit_options(maximum)
				data["canSetPhotoLimit"] = !actor.syndimatic_owner_link && maximum > SYNDIMATIC_ACCOUNT_LIMIT && !!prefs?.path && !prefs.player_save_blocked
			data["editingProfile"] = editing_profile
			var/list/profile_blocks = SSpersistence.syndimatic_blocks[profile_id]
			data["profileId"] = profile_id
			data["profilePublishBlocked"] = !!profile_blocks?["publish"]
			data["profileCommentBlocked"] = can_view_moderation && !!profile_blocks?["comment"]
			data["profilePublishBlockReason"] = can_view_moderation ? syndimatic_block_field(profile_blocks, "publish", "reason") : null
			data["profileCommentBlockReason"] = can_view_moderation ? syndimatic_block_field(profile_blocks, "comment", "reason") : null
			if(is_admin)
				data["profilePublishBlockKey"] = syndimatic_block_field(profile_blocks, "publish", "moderator_key")
				data["profileCommentBlockKey"] = syndimatic_block_field(profile_blocks, "comment", "moderator_key")
			if(editing_profile || profile_blocks?["publish"])
				return data
		else
			profile_id = null

	if(data["view"] == "feed")
		data += syndimatic_feed_data(full = TRUE)
		return data

	var/list/posts = SSpersistence.syndimatic_posts
	var/list/ids = profile_id ? SSpersistence.syndimatic_posts_by_author[profile_id] : get_syndimatic_feed()
	if(data["view"] == "subscriptions")
		data["followNotifications"] = !!user.client?.prefs?.syndimatic_follow_notifications
		refresh_syndimatic_follows(data["followedProfiles"])
		data["followStrip"] = syndimatic_follow_rows(1, SYNDIMATIC_FOLLOW_STRIP_SIZE)
		data["followListOpen"] = showing_follow_list
		if(showing_follow_list)
			var/pages = max(1, CEILING(length(follow_authors) / SYNDIMATIC_PAGE_SIZE, 1))
			gallery_page = clamp(gallery_page, 1, pages)
			var/start = (gallery_page - 1) * SYNDIMATIC_PAGE_SIZE + 1
			data["followList"] = syndimatic_follow_rows(start, start + SYNDIMATIC_PAGE_SIZE - 1)
			data["page"] = gallery_page
			data["pages"] = pages
			return data
		ids = follow_posts

	if(hide_nsfw && length(ids) && (profile_id || data["view"] == "subscriptions"))
		ids = ids & get_syndimatic_feed()

	var/pages = max(1, CEILING(length(ids) / SYNDIMATIC_PAGE_SIZE, 1))
	gallery_page = clamp(gallery_page, 1, pages)
	var/start = (gallery_page - 1) * SYNDIMATIC_PAGE_SIZE + 1
	var/list/gallery = list()
	for(var/index = start to min(start + SYNDIMATIC_PAGE_SIZE - 1, length(ids)))
		var/id = ids[index]
		var/list/summary = syndimatic_post_summary(id, posts[id], include_avatar = !profile_id)
		summary += SSpersistence.get_syndimatic_thumbnail(id)
		gallery += list(summary)
	data["posts"] = gallery
	data["page"] = gallery_page
	data["pages"] = pages
	return data

/datum/computer_file/program/syndimatic/proc/add_syndimatic_profile_status(list/data, datum/mind/actor)
	var/list/blocks = (!administration_mode && viewer_profile_id) ? SSpersistence.syndimatic_blocks[viewer_profile_id] : null
	var/can_write = !administration_mode && !!actor && SSticker.HasRoundStarted() && !syndimatic_profile_name_reserved(actor.syndimatic_character_name)
	data["canWrite"] = can_write
	data["canComment"] = administration_mode || can_write
	data["publishBlocked"] = !!blocks?["publish"]
	data["commentBlocked"] = !!blocks?["comment"]
	data["publishBlockReason"] = syndimatic_block_field(blocks, "publish", "reason")
	data["commentBlockReason"] = syndimatic_block_field(blocks, "comment", "reason")
	data["myProfile"] = administration_mode || !!SSpersistence.get_syndimatic_profile(viewer_profile_id)
	data["viewerProfileId"] = administration_mode ? null : viewer_profile_id
	data["followedProfiles"] = (!administration_mode && viewer_account_id) ? SSpersistence.syndimatic_follows[viewer_account_id] : null

/datum/computer_file/program/syndimatic/proc/refresh_syndimatic_follows(list/follows)
	var/post_version = SSpersistence.syndimatic_post_index_version
	if(cached_follows == follows && cached_follow_post_version == post_version)
		return
	cached_follows = follows
	cached_follow_post_version = post_version
	follow_posts = list()
	follow_authors = list()
	var/list/authors_by_latest = list()
	var/list/authors_without_posts = list()
	// Собираем только посты авторов из подписок, исключая скрытые модерацией публикации.
	for(var/id in follows)
		var/list/blocks = SSpersistence.syndimatic_blocks[id]
		var/list/author_posts = SSpersistence.syndimatic_posts_by_author[id]
		if(length(author_posts) && !blocks?["publish"])
			authors_by_latest[author_posts[1]] = id
			follow_posts += author_posts
		else
			authors_without_posts += id
	sortTim(authors_by_latest, GLOBAL_PROC_REF(cmp_text_dsc))
	for(var/latest in authors_by_latest)
		follow_authors += authors_by_latest[latest]
	follow_authors += authors_without_posts
	sortTim(follow_posts, GLOBAL_PROC_REF(cmp_text_dsc))

/datum/computer_file/program/syndimatic/proc/syndimatic_follow_rows(start, end)
	. = list()
	for(var/index = start to min(end, length(follow_authors)))
		var/id = follow_authors[index]
		var/list/profile = SSpersistence.get_syndimatic_profile(id)
		. += list(list(
			"id" = id,
			"name" = profile?["name"] || "Профиль недоступен",
			"avatar" = profile?["avatar"],
			"available" = !!profile,
		))

/datum/computer_file/program/syndimatic/proc/get_syndimatic_feed()
	if(!hide_nsfw)
		return SSpersistence.syndimatic_feed
	if(filtered_feed_version != SSpersistence.syndimatic_post_index_version)
		filtered_feed = list()
		for(var/id in SSpersistence.syndimatic_feed)
			var/list/post = SSpersistence.syndimatic_posts[id]
			if(!post["nsfw"])
				filtered_feed[id] = TRUE
		filtered_feed_version = SSpersistence.syndimatic_post_index_version
	return filtered_feed

/datum/computer_file/program/syndimatic/proc/syndimatic_feed_data(full = FALSE, changed_profile_id)
	var/list/feed = get_syndimatic_feed()
	var/feed_size = min(feed_limit, length(feed))
	var/list/ids = list()
	var/list/sent_ids = list()
	var/list/data = list("feedIds" = ids, "feedLimit" = feed_limit, "feedHasMore" = feed_size < length(feed))
	for(var/index in 1 to feed_size)
		var/id = feed[index]
		var/list/post = SSpersistence.syndimatic_posts[id]
		ids += id
		sent_ids[id] = TRUE
		if(full || !feed_sent_ids?[id] || changed_profile_id == post["author"])
			data["feedPost:[id]"] = syndimatic_feed_post(id, post)
	for(var/id in feed_sent_ids)
		if(!sent_ids[id])
			data["feedPost:[id]"] = null
			data["feedPhoto:[id]"] = null
	feed_sent_ids = sent_ids
	return data

/datum/computer_file/program/syndimatic/proc/syndimatic_feed_post(id, list/post)
	var/list/summary = syndimatic_post_summary(id, post, include_avatar = TRUE)
	var/list/likes = post["likes"]
	summary["liked"] = !administration_mode && viewer_profile_id && !!likes[viewer_profile_id]
	return summary

/datum/computer_file/program/syndimatic/proc/update_syndimatic_view(changed_post_id, changed_profile_id)
	var/datum/tgui/ui = viewer_ui_ref?.resolve()
	if(!ui)
		return
	if(!ui.initialized)
		ui.update_on_ready = TRUE
		return
	if(!is_viewing_syndimatic_feed() || !feed_sent_ids)
		push_update()
		return
	if(changed_post_id && !changed_profile_id)
		if(feed_sent_ids[changed_post_id])
			var/list/post = SSpersistence.get_visible_syndimatic_post(changed_post_id)
			if(post)
				ui.send_update(list("feedPost:[changed_post_id]" = syndimatic_feed_post(changed_post_id, post)))
		return
	var/list/data = syndimatic_feed_data(changed_profile_id = changed_profile_id)
	if(changed_post_id && feed_sent_ids[changed_post_id])
		var/list/post = SSpersistence.get_visible_syndimatic_post(changed_post_id)
		if(post)
			data["feedPost:[changed_post_id]"] = syndimatic_feed_post(changed_post_id, post)
	add_syndimatic_profile_status(data, get_syndimatic_actor(ui.user))
	ui.send_update(data)

/datum/computer_file/program/syndimatic/proc/syndimatic_post_summary(id, list/post, include_avatar = FALSE)
	var/list/profile = SSpersistence.get_syndimatic_profile(post["author"])
	. = list(
		"id" = id,
		"authorId" = post["author"],
		"author" = profile?["name"] || post["name"],
		"caption" = post["caption"],
		"nsfw" = !!post["nsfw"],
		"likes" = length(post["likes"]),
		"comments" = length(post["comments"]),
	)
	if(include_avatar)
		.["avatar"] = profile?["avatar"]

/datum/computer_file/program/syndimatic/proc/is_viewing_syndimatic_feed()
	return browse_view == "feed" && !viewing_blocks && !profile_id && !post_id && !draft_photo

/datum/computer_file/program/syndimatic/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	var/mob/user = ui?.user
	if(viewer_ui_ref?.resolve() != ui || !can_view_syndimatic(user))
		return FALSE
	. = ..()
	if(.)
		return
	var/datum/mind/actor = get_syndimatic_actor(user)
	if(viewer_profile_id != actor?.syndimatic_profile_id)
		return FALSE
	var/is_admin = administration_mode && check_rights_for(user.client, R_ADMIN)
	if(administration_mode)
		var/static/list/admin_actions = list(
			"toggle_administration", "toggle_nsfw", "feed", "gallery", "profile", "blocks", "feed_more", "feed_photo",
			"open_post", "back", "page", "show_comments", "sort_comments", "comment",
			"delete_post", "delete_comment", "set_block", "give_warning", "remove_warning",
		)
		if(!is_admin || !(action in admin_actions))
			return FALSE
	var/can_write = actor && SSticker.HasRoundStarted() && !syndimatic_profile_name_reserved(actor.syndimatic_character_name)
	var/is_feed = is_viewing_syndimatic_feed()
	var/target_id = post_id
	if(action == "like" && is_feed && istext(params["id"]))
		target_id = params["id"]
	var/list/post = target_id ? SSpersistence.get_visible_syndimatic_post(target_id) : null
	switch(action)
		if("toggle_nsfw")
			hide_nsfw = !hide_nsfw
			gallery_page = 1
			feed_limit = SYNDIMATIC_FEED_BATCH_SIZE
		if("toggle_administration")
			if(!check_rights_for(user.client, R_ADMIN))
				return FALSE
			administration_mode = !administration_mode
			reset_syndimatic_navigation()
			browse_view = "feed"
			showing_follow_list = FALSE
			comment_serial++
			profile_id = administration_mode ? SYNDIMATIC_ADMIN_PROFILE_ID : (SSpersistence.get_syndimatic_profile(viewer_profile_id) ? viewer_profile_id : null)
		if("feed", "gallery", "subscriptions", "profile", "blocks")
			if(action == "blocks" && !is_admin)
				return FALSE
			var/id
			if(action == "profile")
				id = params["id"] || (is_admin ? SYNDIMATIC_ADMIN_PROFILE_ID : viewer_profile_id)
				if(!istext(id) || !SSpersistence.get_syndimatic_profile(id))
					return FALSE
			reset_syndimatic_navigation()
			viewing_blocks = action == "blocks"
			if(action == "feed" || action == "gallery" || action == "subscriptions")
				browse_view = action
				showing_follow_list = FALSE
			profile_id = id
		if("toggle_follow_list")
			if(browse_view != "subscriptions" || post_id || profile_id || draft_photo || viewing_blocks)
				return FALSE
			showing_follow_list = !showing_follow_list
			gallery_page = 1
		if("set_follow")
			var/id = params["id"]
			var/following = params["following"]
			if(!actor || !viewer_account_id || !SSticker.HasRoundStarted() || !istext(id) || length(id) != 64 || !isnum(following) || (following != TRUE && following != FALSE))
				return FALSE
			var/list/follows = SSpersistence.syndimatic_follows[viewer_account_id]
			if(!!follows?[id] == following || (following && (id == viewer_profile_id || !SSpersistence.get_syndimatic_profile(id))))
				return FALSE
			if(!SSpersistence.set_syndimatic_follow(viewer_account_id, id, following))
				to_chat(user, span_warning("Не удалось сохранить подписку в Syndimatic."))
				return FALSE
			actor.refresh_syndimatic_subscriber()
			SSpersistence.notify_syndimatic_viewers(src, profile_id = id, follow_account_id = viewer_account_id)
		if("toggle_follow_notifications")
			if(!actor || !viewer_account_id)
				return FALSE
			var/datum/preferences/prefs = user.client.prefs
			if(!prefs?.path || prefs.player_save_blocked)
				to_chat(user, span_warning("Не удалось сохранить настройку уведомлений о подписках."))
				return FALSE
			prefs.syndimatic_follow_notifications = !prefs.syndimatic_follow_notifications
			prefs.save_pref_var("syndimatic_follow_notifications")
			SSpersistence.notify_syndimatic_viewers(src, follow_account_id = viewer_account_id)
		if("cycle_follow_notification")
			var/id = params["id"]
			if(!actor || !viewer_account_id || !istext(id) || length(id) != 64)
				return FALSE
			var/list/follows = SSpersistence.syndimatic_follows[viewer_account_id]
			if(!follows?[id])
				return FALSE
			if(!SSpersistence.cycle_syndimatic_follow_notification(viewer_account_id, id))
				to_chat(user, span_warning("Не удалось сохранить настройку уведомлений для подписки."))
				return FALSE
			SSpersistence.notify_syndimatic_viewers(src, follow_account_id = viewer_account_id)
		if("feed_more")
			var/feed_size = length(get_syndimatic_feed())
			var/known_limit = params["limit"]
			if(!is_feed || !isnum(known_limit) || known_limit > feed_limit)
				return FALSE
			if(known_limit == feed_limit && feed_limit < feed_size)
				feed_limit = min(feed_limit + SYNDIMATIC_FEED_BATCH_SIZE, feed_size)
				ui.send_update(syndimatic_feed_data())
			else
				// Если ответ потерялся, восстанавливаем снимок ленты для отставшего клиента.
				ui.send_update(syndimatic_feed_data(full = known_limit != feed_limit))
			return FALSE
		if("feed_photo")
			var/id = params["id"]
			var/list/feed = get_syndimatic_feed()
			if(!is_feed || !istext(id) || !feed.Find(id, 1, min(feed_limit, length(feed)) + 1))
				return FALSE
			// Передаём полноразмерный снимок отдельно от обновлений счётчиков.
			var/list/media = SSpersistence.get_syndimatic_media(id)
			ui.send_update(list("feedPhoto:[id]" = media || list("image" = null)))
			return FALSE
		if("open_post")
			var/id = params["id"]
			if(draft_photo || editing_profile || !istext(id) || !SSpersistence.get_visible_syndimatic_post(id))
				return FALSE
			set_syndimatic_post(id)
		if("back")
			clear_syndimatic_draft()
			editing_profile = FALSE
			post_id = null
			post_media = null
			comment_page = 0
		if("page")
			var/page = params["page"]
			if(!isnum(page))
				return FALSE
			if(post)
				if(!comment_page)
					return FALSE
				comment_page = round(page)
			else
				gallery_page = round(page)
		if("show_comments")
			if(!post || params["id"] != post_id)
				return FALSE
			comment_page = comment_page ? 0 : 1
		if("sort_comments")
			var/order = params["order"]
			if(!post || !comment_page || params["id"] != post_id || !(order in list("oldest", "newest", "popular")) || order == comment_sort)
				return FALSE
			comment_sort = order
			comment_page = 1
		if("pick_post")
			var/list/blocks = viewer_profile_id ? SSpersistence.syndimatic_blocks[viewer_profile_id] : null
			if(blocks?["publish"])
				return FALSE
			return can_write && open_syndimatic_picker(user, "compose")
		if("pick_avatar", "pick_avatar_url")
			if(!actor || !SSticker.HasRoundStarted() || profile_id != viewer_profile_id || post_id || draft_photo || editing_profile || !SSpersistence.get_syndimatic_profile(profile_id))
				return FALSE
			if(action == "pick_avatar")
				return open_syndimatic_picker(user, "avatar")
			var/url = tgui_input_text(user, "Введите прямую ссылку HTTP или HTTPS на фото профиля.", "Фото по URL")
			if(!url || QDELETED(src) || viewer_ui_ref?.resolve() != ui || !can_view_syndimatic(user) || get_syndimatic_actor(user) != actor || profile_id != actor.syndimatic_profile_id || post_id || draft_photo || editing_profile)
				return FALSE
			url = sanitize_headshot_link(trim(url))
			if(!url)
				to_chat(user, span_warning("Нужна прямая ссылка на файл JPG, PNG, GIF, WEBM или MP4."))
				return FALSE
			var/datum/picture/photo = new
			photo.picture_url = url
			set_syndimatic_draft("avatar", photo)
		if("edit_profile")
			if(!actor || profile_id != viewer_profile_id || post_id || !SSpersistence.get_syndimatic_profile(profile_id))
				return FALSE
			editing_profile = TRUE
		if("publish", "save_avatar", "save_profile", "like", "comment")
			return (is_admin || can_write) && change_syndimatic_data(action, params, user, actor, post, target_id)
		if("vote_comment")
			return can_write && vote_on_syndimatic_comment(params, user, post, actor)
		if("set_block", "give_warning", "remove_warning")
			return is_admin && moderate_syndimatic_profile(action, params, user)
		if("delete_post", "delete_comment", "set_comments")
			return moderate_syndimatic_post(action, params, user, post, is_admin)
		if("set_photo_limit")
			if(!actor || actor.syndimatic_owner_link || profile_id != viewer_profile_id || post_id || draft_photo || editing_profile)
				return FALSE
			var/maximum = syndimatic_post_limit(actor.syndimatic_owner_ckey)
			var/limit = params["limit"]
			if(maximum == SYNDIMATIC_ACCOUNT_LIMIT || !isnum(limit) || !(limit in syndimatic_post_limit_options(maximum)))
				return FALSE
			var/datum/preferences/prefs = user.client?.prefs
			if(!prefs?.path || prefs.player_save_blocked || prefs.syndimatic_photo_limit == limit)
				return FALSE
			prefs.syndimatic_photo_limit = limit
			prefs.save_pref_var("syndimatic_photo_limit")
		if("notifications")
			var/enabled = params["enabled"]
			var/permanent = params["permanent"]
			if(!actor || !isnum(enabled) || (enabled != TRUE && enabled != FALSE) || !isnum(permanent) || (permanent != TRUE && permanent != FALSE))
				return FALSE
			var/datum/preferences/prefs = user.client.prefs
			if(permanent)
				if(!prefs?.path || prefs.player_save_blocked)
					to_chat(user, span_warning("Не удалось сохранить настройку уведомлений."))
					return FALSE
				prefs.syndimatic_notifications = enabled
				prefs.save_pref_var("syndimatic_notifications")
			actor.set_syndimatic_notifications(enabled)
		else
			return FALSE
	return TRUE

/datum/computer_file/program/syndimatic/proc/open_syndimatic_picker(mob/user, kind)
	var/datum/computer_file/program/pda_camera/camera = locate() in computer.get_all_files()
	if(!camera)
		to_chat(user, span_warning("На ПДА нет приложения камеры."))
		return FALSE
	var/datum/ui_state/camera_state = camera.ui_state(user)
	if(camera_state.can_use_topic(computer, user) != UI_INTERACTIVE || !computer.switch_program(camera, user))
		return FALSE
	camera.open_camera_ui(user, syndimatic = src, syndimatic_kind = kind)
	return TRUE

/datum/computer_file/program/syndimatic/proc/open_syndimatic_photo(mob/user, kind, datum/picture/photo)
	var/datum/mind/actor = get_syndimatic_actor(user)
	if(!actor || !computer?.enabled)
		return FALSE
	var/datum/ui_state/state = ui_state(user)
	if(state.can_use_topic(computer, user) != UI_INTERACTIVE)
		return FALSE
	if(photo && !SSticker.HasRoundStarted())
		return FALSE
	if(photo && kind == "compose")
		if(syndimatic_profile_name_reserved(actor.syndimatic_character_name))
			to_chat(user, span_warning("Это имя зарезервировано для профиля администрации Syndimatic."))
			return FALSE
		var/list/blocks = SSpersistence.syndimatic_blocks[actor.syndimatic_profile_id]
		if(blocks?["publish"])
			to_chat(user, span_warning("Публикация в Syndimatic заблокирована."))
			return FALSE
	var/photo_url = photo?.picture_url ? sanitize_headshot_link(html_decode(photo.picture_url)) : null
	if(photo && !photo.picture_image && !photo_url)
		to_chat(user, span_warning("Не удалось открыть снимок для Syndimatic."))
		return FALSE
	// При переключении камера удаляет выбранный облачный снимок.
	var/datum/picture/selected
	if(photo)
		selected = new(image = photo.picture_image ? icon(photo.picture_image) : null)
		selected.picture_url = photo_url
	if(!computer.switch_program(src, user))
		qdel(selected)
		return FALSE
	profile_id = kind == "avatar" ? actor.syndimatic_profile_id : null
	if(selected)
		set_syndimatic_draft(kind, selected)
	open_syndimatic_ui(user)
	return TRUE

/datum/computer_file/program/syndimatic/proc/set_syndimatic_draft(kind, datum/picture/photo)
	clear_syndimatic_draft()
	draft_photo = photo
	draft_id = rustg_generate_uuid_v4()
	draft_kind = kind

/datum/computer_file/program/syndimatic/proc/change_syndimatic_data(action, list/params, mob/user, datum/mind/actor, list/post, target_id)
	var/actor_id = administration_mode ? SYNDIMATIC_ADMIN_PROFILE_ID : actor.syndimatic_profile_id
	var/list/blocks = SSpersistence.syndimatic_blocks[actor_id]
	var/changed_post
	var/changed_profile
	var/saved = FALSE
	switch(action)
		if("publish")
			if(blocks?["publish"])
				to_chat(user, span_warning("Публикация в Syndimatic заблокирована."))
				return FALSE
			if(!draft_photo || draft_kind != "compose" || params["id"] != draft_id || !istext(params["caption"]))
				return FALSE
			var/nsfw = params["nsfw"]
			if(!isnum(nsfw) || (nsfw != TRUE && nsfw != FALSE))
				return FALSE
			var/photo_hash = syndimatic_photo_hash(draft_photo)
			if(!photo_hash)
				to_chat(user, span_warning("Не удалось прочитать снимок."))
				return FALSE
			if(SSpersistence.syndimatic_feed_photos[photo_hash])
				to_chat(user, span_warning("Этот снимок уже опубликован в ленте Syndimatic."))
				return FALSE
			var/id = SSpersistence.publish_syndimatic_post(actor, draft_photo, trim(params["caption"], PHOTO_CAPTION_LIMIT + 1), photo_hash, user.client?.prefs?.syndimatic_photo_limit, nsfw = nsfw)
			// Пока очищалась квота, игрок мог закрыть окно или открыть другой черновик.
			if(QDELETED(src) || draft_id != params["id"])
				if(id)
					SSpersistence.notify_syndimatic_viewers()
				return FALSE
			if(id)
				post_id = id
				post_media = draft_photo.photo_ui_media()
				comment_page = 1
				clear_syndimatic_draft()
				saved = TRUE
		if("save_avatar", "save_profile")
			var/list/profile = SSpersistence.get_syndimatic_profile(actor_id)
			if(profile_id != actor_id || !profile)
				return FALSE
			profile = profile.Copy()
			if(action == "save_avatar")
				if(!draft_photo || draft_kind != "avatar" || params["id"] != draft_id)
					return FALSE
				var/thumbnail = pda_photo_thumbnail(draft_photo.picture_image)
				profile["avatar"] = thumbnail ? list("image" = thumbnail) : draft_photo.photo_ui_media()
			else
				if(!editing_profile || !istext(params["description"]))
					return FALSE
				profile["description"] = trim(params["description"], PHOTO_DESCRIPTION_LIMIT + 1)
			if(SSpersistence.save_syndimatic_profile(actor_id, profile))
				clear_syndimatic_draft()
				editing_profile = FALSE
				changed_profile = actor_id
				saved = TRUE
		if("like", "comment")
			if(!post || params["id"] != target_id || SSpersistence.get_visible_syndimatic_post(target_id) != post)
				return FALSE
			var/list/updated_post = post.Copy()
			var/datum/mind/new_activity = administration_mode ? null : actor
			if(action == "like")
				var/liked = params["liked"]
				if(!isnum(liked) || (liked != TRUE && liked != FALSE))
					return FALSE
				var/list/likes = post["likes"]
				if(!!likes[actor_id] == liked)
					return !is_viewing_syndimatic_feed()
				likes = likes.Copy()
				if(liked)
					likes[actor_id] = TRUE
				else
					likes -= actor_id
					new_activity = null
				updated_post["likes"] = likes
			else
				if(blocks?["comment"] || post["comments_disabled"])
					to_chat(user, span_warning("Оставить комментарий к этой публикации сейчас нельзя."))
					return FALSE
				var/draft_serial = params["commentSerial"]
				if(!comment_page || !istext(params["text"]) || !isnum(draft_serial) || draft_serial != comment_serial)
					return FALSE
				var/message = trim(params["text"], PHOTO_CAPTION_LIMIT + 1)
				if(!length(message))
					return FALSE
				var/list/comments = post["comments"]
				comments = comments.Copy()
				comments.Insert(1, list(list(
					"id" = rustg_generate_uuid_v7(),
					"author" = actor_id,
					"name" = administration_mode ? SYNDIMATIC_ADMIN_PROFILE_NAME : actor.syndimatic_character_name,
					"account" = administration_mode ? syndimatic_account_id(user.client.ckey) : actor.syndimatic_owner_account,
					"text" = message,
				)))
				updated_post["comments"] = comments
			var/creates_profile = new_activity && !SSpersistence.get_syndimatic_profile(actor_id)
			saved = SSpersistence.save_syndimatic_post(target_id, updated_post, new_activity)
			if(saved && creates_profile)
				changed_profile = actor_id
			if(saved && action == "comment")
				if(administration_mode)
					log_admin_private("[key_name(user)] оставил комментарий от профиля администрации Syndimatic к публикации [target_id].")
				if(comment_sort == "oldest")
					comment_page = CEILING(length(updated_post["comments"]) / SYNDIMATIC_COMMENT_PAGE_SIZE, 1)
				else if(comment_sort == "newest")
					comment_page = 1
				comment_serial++
			changed_post = target_id
	if(!saved)
		to_chat(user, span_warning("Не удалось сохранить изменения в Syndimatic."))
		return FALSE
	SSpersistence.notify_syndimatic_viewers(src, changed_post, changed_profile)
	if(changed_post && is_viewing_syndimatic_feed())
		update_syndimatic_view(changed_post, changed_profile)
		return FALSE
	return TRUE

/datum/computer_file/program/syndimatic/proc/syndimatic_comment_index(list/comments, comment_id)
	if(istext(comment_id))
		for(var/index in 1 to length(comments))
			var/list/comment = comments[index]
			if(comment["id"] == comment_id)
				return index
	return 0

/datum/computer_file/program/syndimatic/proc/vote_on_syndimatic_comment(list/params, mob/user, list/post, datum/mind/actor)
	var/vote = params["vote"]
	if(!post || post_id != params["id"] || !comment_page || !isnum(vote) || (vote != -1 && vote != 0 && vote != 1))
		return FALSE
	var/list/comments = post["comments"]
	var/index = syndimatic_comment_index(comments, params["comment"])
	if(!index)
		return FALSE
	var/list/comment = comments[index]
	if(comment["author"] == viewer_profile_id)
		return FALSE

	var/list/likes = comment["likes"]
	var/list/dislikes = comment["dislikes"]
	var/previous_vote = likes?[viewer_profile_id] ? 1 : (dislikes?[viewer_profile_id] ? -1 : 0)
	if(previous_vote == vote)
		return TRUE

	var/list/updated_comment = comment.Copy()
	if(previous_vote == 1 || vote == 1)
		likes = likes?.Copy() || list()
		if(vote == 1)
			likes[viewer_profile_id] = TRUE
		else
			likes -= viewer_profile_id
		updated_comment["likes"] = likes
	if(previous_vote == -1 || vote == -1)
		dislikes = dislikes?.Copy() || list()
		if(vote == -1)
			dislikes[viewer_profile_id] = TRUE
		else
			dislikes -= viewer_profile_id
		updated_comment["dislikes"] = dislikes

	var/list/updated = post.Copy()
	var/list/updated_comments = comments.Copy()
	updated_comments[index] = updated_comment
	updated["comments"] = updated_comments
	var/datum/mind/new_activity = vote == 1 ? actor : null
	var/creates_profile = new_activity && !SSpersistence.get_syndimatic_profile(viewer_profile_id)
	if(!SSpersistence.save_syndimatic_post(post_id, updated, new_activity))
		to_chat(user, span_warning("Не удалось сохранить оценку комментария."))
		return FALSE
	SSpersistence.notify_syndimatic_viewers(src, post_id, creates_profile ? viewer_profile_id : null)
	return TRUE

/datum/computer_file/program/syndimatic/proc/moderate_syndimatic_profile(action, list/params, mob/user)
	if(!profile_id || profile_id == SYNDIMATIC_ADMIN_PROFILE_ID || post_id || profile_id != params["id"])
		return FALSE
	var/list/profile = SSpersistence.get_syndimatic_profile(profile_id)
	if(!profile)
		return FALSE
	var/reason = syndimatic_moderation_reason(params["reason"])
	var/moderator_key = user.client.key
	var/saved = FALSE
	if(action == "set_block")
		var/kind = params["kind"]
		var/blocked = params["blocked"]
		if((kind != "publish" && kind != "comment") || !isnum(blocked) || (blocked != TRUE && blocked != FALSE) || (blocked && isnull(reason)))
			return FALSE
		var/list/blocks = SSpersistence.syndimatic_blocks[profile_id]
		if(!!blocks?[kind] == blocked)
			return FALSE
		saved = SSpersistence.set_syndimatic_block(profile_id, kind, blocked, reason, moderator_key)
		if(saved)
			log_admin_private("[key_name(user)] изменил блокировку Syndimatic ([kind], [blocked]) для [profile["name"]] ([profile_id]). Причина: [json_encode(reason)].")
	else if(action == "remove_warning")
		var/warning_id = params["warning"]
		if(!istext(warning_id))
			return FALSE
		saved = SSpersistence.remove_syndimatic_warning(profile_id, warning_id, moderator_key)
		if(saved)
			log_admin_private("[key_name(user)] удалил предупреждение Syndimatic [warning_id] для [profile["name"]] ([profile_id]).")
	else
		if(!length_char(reason))
			return FALSE
		var/scope = SSpersistence.syndimatic_warning_scope(profile_id)
		saved = !!SSpersistence.issue_syndimatic_warning(scope, reason, moderator_key)
		if(saved)
			log_admin_private("[key_name(user)] выдал предупреждение Syndimatic для [profile["name"]] ([profile_id]). Причина: [json_encode(reason)].")
	if(!saved)
		to_chat(user, span_warning("Не удалось сохранить изменения в Syndimatic."))
		return FALSE
	SSpersistence.notify_syndimatic_viewers(src, profile_id = profile_id)
	return TRUE

/datum/computer_file/program/syndimatic/proc/moderate_syndimatic_post(action, list/params, mob/user, list/post, is_admin)
	if(!post || post_id != params["id"])
		return FALSE
	var/own_post = !administration_mode && viewer_profile_id == post["author"]
	if(!own_post && !is_admin)
		return FALSE
	if(action == "set_comments")
		var/disabled = params["disabled"]
		if(!own_post || !isnum(disabled) || (disabled != TRUE && disabled != FALSE))
			return FALSE
		var/list/updated = post.Copy()
		updated["comments_disabled"] = disabled
		if(!SSpersistence.save_syndimatic_post(post_id, updated))
			to_chat(user, span_warning("Не удалось сохранить изменения в Syndimatic."))
			return FALSE
		SSpersistence.notify_syndimatic_viewers(src, post_id)
		return TRUE
	var/list/comments = post["comments"]
	var/index = 0
	var/list/removed = post
	if(action == "delete_comment")
		if(!is_admin || !comment_page)
			return FALSE
		index = syndimatic_comment_index(comments, params["comment"])
		if(!index)
			return FALSE
		removed = comments[index]
	var/author = removed["author"]
	var/reason = is_admin ? syndimatic_moderation_reason(params["reason"]) : null
	if(is_admin && isnull(reason))
		return FALSE
	var/warning_scope
	var/warning_id
	if(length_char(reason))
		warning_scope = SSpersistence.syndimatic_warning_scope(author, removed["account"])
		if(warning_scope)
			warning_id = SSpersistence.issue_syndimatic_warning(warning_scope, reason, user.client.key)
		if(!warning_id)
			to_chat(user, span_warning("Не удалось сохранить предупреждение в Syndimatic. Удаление отменено."))
			return FALSE
	var/saved
	if(index)
		var/list/updated = post.Copy()
		var/list/remaining_comments = comments.Copy()
		remaining_comments.Cut(index, index + 1)
		updated["comments"] = remaining_comments
		saved = SSpersistence.save_syndimatic_post(post_id, updated)
	else
		saved = SSpersistence.delete_syndimatic_post(post_id)
	if(!saved)
		if(warning_id && !SSpersistence.revoke_syndimatic_warning(warning_scope, warning_id))
			log_admin_private("Syndimatic: не удалось отменить предупреждение [warning_id] для [author] после ошибки удаления.")
			to_chat(user, span_warning("Не удалось удалить запись и отменить предупреждение в Syndimatic."))
		else
			to_chat(user, span_warning("Не удалось удалить запись в Syndimatic."))
		return FALSE
	if(is_admin)
		var/target = index ? "комментарий [removed["id"]] к публикации [post_id]" : "публикацию [post_id]"
		log_admin_private("[key_name(user)] удалил [target] в Syndimatic, автор [author]. Причина: [json_encode(reason)].")
	SSpersistence.notify_syndimatic_viewers(src, index ? post_id : null, warning_id ? author : null)
	return TRUE

/proc/syndimatic_moderation_reason(value)
	if(istext(value) && length_char(value) <= SYNDIMATIC_REASON_LIMIT)
		return trim(strip_control_chars(value))
	return null

#undef SYNDIMATIC_PAGE_SIZE
#undef SYNDIMATIC_FEED_BATCH_SIZE
#undef SYNDIMATIC_COMMENT_PAGE_SIZE
#undef SYNDIMATIC_FOLLOW_STRIP_SIZE
