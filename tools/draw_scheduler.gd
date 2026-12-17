extends RefCounted
## Opt-in Linux counters for the thread executing the draw callbacks.
## PSI is host-wide. Unaccounted wall time is not necessarily GPU wait.
const COLUMNS := ["draw_running_ms", "draw_runnable_wait_ms", "draw_major_faults",
	"draw_read_bytes", "draw_write_bytes", "draw_host_io_some_ms"]
var start: PackedInt64Array
var latest := PackedStringArray()

static func _line(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	return "" if file == null else file.get_line()

static func _snapshot() -> PackedInt64Array:
	var sched := _line("/proc/thread-self/schedstat").split(" ", false)
	var stat := _line("/proc/thread-self/stat").rsplit(") ", true, 1)
	var pressure := _line("/proc/pressure/io").split("total=")
	var io := FileAccess.open("/proc/thread-self/io", FileAccess.READ)
	if sched.size() < 2 or stat.size() != 2 or pressure.size() != 2 or io == null:
		return []
	var fields := stat[1].split(" ",false)
	var read := -1
	var written := -1
	while not io.eof_reached():
		var line := io.get_line()
		if line.begins_with("read_bytes: "): read = line.get_slice(" ",1).to_int()
		if line.begins_with("write_bytes: "): written = line.get_slice(" ",1).to_int()
	if read < 0 or written < 0 or fields.size() < 10:
		return []
	return [int(sched[0]),int(sched[1]),int(fields[9]),read,written,int(pressure[1])]

func available() -> bool:
	return OS.has_feature("linux") and _snapshot().size() == COLUMNS.size()

func begin() -> void:
	start = _snapshot()

func finish() -> void:
	var end := _snapshot()
	latest = PackedStringArray()
	if start.is_empty() or end.is_empty():
		latest.resize(COLUMNS.size())
		return
	for i in COLUMNS.size():
		var delta := end[i] - start[i]
		var divisor := 1000000.0 if i < 2 else 1000.0 if i == 5 else 1.0
		latest.append("%.3f" % (delta / divisor) if delta >= 0 else "")
