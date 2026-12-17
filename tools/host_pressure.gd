extends RefCounted
## Linux host contention snapshots for diagnostics, outside measured intervals.
## Procfs reports zero length, so consume these streams line by line.

static func snapshot() -> Dictionary:
	var result := {}
	if not OS.has_feature("linux"):
		return result
	for category: String in ["cpu", "memory", "io"]:
		var source := FileAccess.open("/proc/pressure/"+category,FileAccess.READ)
		if source == null:
			continue
		var lines := PackedStringArray()
		while not source.eof_reached():
			var line := source.get_line().strip_edges()
			if not line.is_empty(): lines.append(line)
		result[category] = lines
	return result

static func report(stage: String) -> Dictionary:
	var result := snapshot()
	for category: String in result:
		print("Host pressure | ",stage," | ",category," | "," | ".join(result[category]))
	return result
