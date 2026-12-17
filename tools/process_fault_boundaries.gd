extends RefCounted
## Linux-owned-process counters. No disk activity inside timed frames is added.
func read()->Dictionary:
	# Reopen every time. stdio seek within a buffer can otherwise reuse an old
	# /proc snapshot without consulting the kernel again.
	var unix_before:=Time.get_unix_time_from_system()
	var stream:=FileAccess.open("/proc/self/stat",FileAccess.READ)
	assert(stream!=null,"Linux /proc/self/stat is required for this diagnostic")
	var line:=stream.get_line()
	stream.close()
	var end:=line.rfind(") ")
	assert(end>=0)
	var fields:=line.substr(end+2).split(" ",false)
	assert(fields.size()>19)
	return {"unix_before":unix_before,"minor":int(fields[7]),"major":int(fields[9]),"pid":int(line.get_slice(" ",0)),"unix":Time.get_unix_time_from_system()}
