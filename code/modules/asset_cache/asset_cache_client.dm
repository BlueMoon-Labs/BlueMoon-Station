
/// Process asset cache client topic calls for `"asset_cache_confirm_arrival=[INT]"`
/client/proc/asset_cache_confirm_arrival(job_id)
	var/asset_cache_job = round(text2num(job_id))
		//because we skip the limiter, we have to make sure this is a valid arrival and not somebody tricking us into letting them append to a list without limit.
	if (asset_cache_job > 0 && asset_cache_job <= last_asset_job && !(completed_asset_jobs["[asset_cache_job]"]))
		completed_asset_jobs["[asset_cache_job]"] = TRUE
		last_completed_asset_job = max(last_completed_asset_job, asset_cache_job)
	else
		return asset_cache_job || TRUE


/// Whether the browser has supplied its saved asset inventory for this connection.
/client/var/asset_cache_preload_received = FALSE

/// Process the single asset inventory reported by validate_assets.html on login.
/client/proc/asset_cache_preload_data(data)
	if(asset_cache_preload_received)
		return
	var/list/preloaded_assets = asset_cache_parse_preload(data)
	if(!islist(preloaded_assets))
		return
	asset_cache_preload_received = TRUE
	sent_assets |= preloaded_assets

/proc/asset_cache_parse_preload(data)
	// The validator submits all cached names and their MD5s in one browser Topic.
	var/list/preloaded_assets = tgui_decode_payload(data, ASSET_CACHE_PRELOAD_MAX_LENGTH)
	if(!islist(preloaded_assets))
		return null
	var/list/accepted = list()
	var/static/regex/md5_pattern = regex("^\[0-9a-f]{32}$", "i")
	var/static/list/resend_extensions = list("js", "jsm", "htm", "html")
	for(var/name in preloaded_assets)
		if(!istext(name) || !length(name) || length(name) > 255)
			continue
		var/hash = preloaded_assets[name]
		if(!istext(hash) || length(hash) != 32 || !md5_pattern.Find(hash))
			continue
		var/extension = lowertext(copytext(name, findlasttext(name, ".") + 1))
		if(extension in resend_extensions)
			continue
		accepted[name] = hash
	return accepted


/// Serialize only a bounded inventory that the next connection can read in full.
/proc/asset_cache_inventory_json(list/assets)
	var/list/inventory = list()
	var/encoded_length = 2 // JSON braces.
	for(var/name in assets)
		var/hash = assets[name]
		if(!istext(name) || !istext(hash))
			continue
		var/entry_length = length(json_encode(name)) + length(json_encode(hash)) + 1 + (length(inventory) ? 1 : 0)
		if(encoded_length + entry_length > ASSET_CACHE_PRELOAD_MAX_LENGTH)
			continue
		inventory[name] = hash
		encoded_length += entry_length
	return length(inventory) ? json_encode(inventory) : "{}"

/// Updates the client side stored json file used to keep track of what assets the client has between restarts/reconnects.
/client/proc/asset_cache_update_json()
	if (world.time - connection_time < 10 SECONDS) //don't override the existing data file on a new connection
		return

	src << browse(asset_cache_inventory_json(sent_assets), "file=asset_data.json&display=0")

/// Blocks until all currently sending browse and browse_rsc assets have been sent.
/// Due to byond limitations, this proc will sleep for 1 client round trip even if the client has no pending asset sends.
/// This proc will return an untrue value if it had to return before confirming the send, such as timeout or the client going away.
/client/proc/browse_queue_flush(timeout = 50)
	var/job = ++last_asset_job
	var/t = 0
	var/timeout_time = timeout
	src << browse({"<script>window.location.href="?asset_cache_confirm_arrival=[job]"</script>"}, "window=asset_cache_browser&file=asset_cache_send_verify.htm")

	while(!completed_asset_jobs["[job]"] && t < timeout_time) // Reception is handled in Topic()
		stoplag(1) // Lock up the caller until this is received.
		t++
	if (t < timeout_time)
		return TRUE
