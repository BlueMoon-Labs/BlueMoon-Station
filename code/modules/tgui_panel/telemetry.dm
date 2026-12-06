/*!
 * Copyright (c) 2020 Aleksej Komarov
 * SPDX-License-Identifier: MIT
 */

/**
 * Maximum number of connection records allowed to analyze.
 * Should match the value set in the browser.
 */
#define TGUI_TELEMETRY_MAX_CONNECTIONS 5

/**
 * Maximum time allocated for sending a telemetry packet.
 */
#define TGUI_TELEMETRY_RESPONSE_WINDOW 30 SECONDS

/// Time of telemetry request
/datum/tgui_panel/var/telemetry_requested_at
/// Time of telemetry analysis completion
/datum/tgui_panel/var/telemetry_analyzed_at
/// List of previous client connections
/datum/tgui_panel/var/list/telemetry_connections

/**
 * private
 *
 * Requests some telemetry from the client.
 */
/datum/tgui_panel/proc/request_telemetry()
	telemetry_requested_at = world.time
	telemetry_analyzed_at = null
	window.send_message("telemetry/request", list(
		"limits" = list(
			"connections" = TGUI_TELEMETRY_MAX_CONNECTIONS,
		),
	))

/**
 * private
 *
 * Analyzes a telemetry packet.
 *
 * Is currently only useful for detecting ban evasion attempts.
 */
/datum/tgui_panel/proc/analyze_telemetry(payload)
	if(isnull(telemetry_requested_at) || !isnull(telemetry_analyzed_at))
		return
	telemetry_analyzed_at = world.time
	if(world.time > telemetry_requested_at + TGUI_TELEMETRY_RESPONSE_WINDOW)
		message_admins("[key_name(client)] sent telemetry outside of the allocated time window.")
		return
	telemetry_connections = tgui_telemetry_connections(payload)
	var/len = length(telemetry_connections)
	if(len == 0)
		return
	var/list/found
	for(var/i in 1 to len)
		if(QDELETED(client))
			// He got cleaned up before we were done
			return
		var/list/row = telemetry_connections[i]
		// Check for a malformed history object
		if (!row || row.len < 3 || (!row["ckey"] || !row["address"] || !row["computer_id"]))
			return
		if (world.IsBanned(row["ckey"], row["address"], row["computer_id"], real_bans_only = TRUE))
			found = row
			break
		CHECK_TICK
	// This fucker has a history of playing on a banned account.
	// BLUEMOON EDIT START: Telemetry
	if(found)
		if(!client?.holder?.check_for_rights(R_PERMISSIONS))
			var/msg = "[key_name(client)] has a banned account in connection history! https://iphub.info/?ip=[client.address] (Actual: [client.ckey], [client.address], [client.computer_id] ) (Matched: [found["ckey"]], [found["address"]], [found["computer_id"]])"
			suspect_message_to_admin_chat(msg)
			log_admin_private(msg)
			log_suspicious_login(msg, access_log_mirror = FALSE)
	// BLUEMOON EDIT END: Telemetry

/// Validate the entire untrusted history before calling world.IsBanned.
/proc/tgui_telemetry_connections(payload)
	if(!islist(payload) || !islist(payload["connections"]))
		return
	var/list/connections = payload["connections"]
	if(length(connections) > TGUI_TELEMETRY_MAX_CONNECTIONS)
		return
	for(var/list/row as anything in connections)
		if(!islist(row))
			return
		for(var/field in list("ckey", "address", "computer_id"))
			if(!istext(row[field]) || !length(row[field]) || length(row[field]) > 256)
				return
	return connections
