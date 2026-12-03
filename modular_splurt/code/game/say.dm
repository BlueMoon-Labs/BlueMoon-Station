/atom/movable/bark(list/hearers, distance, volume, pitch, queue_time, atom/movable/source = src)
	if(!CONFIG_GET(flag/enable_global_barks))
		return
	return ..(hearers, distance, volume, pitch, queue_time, source)
