extends RefCounted
## Linux diagnostic only. Observed quiet is not proof of GPU/JIT completion.
const QUIET_SECONDS := 3.0
const MAX_SECONDS := 45.0
const SAMPLE_SECONDS := .25
const MAX_SAMPLE_GAP := 1.0
var previous: Dictionary = {}
var last_change := 0.0
var observations: Array[Dictionary] = []
var first: Dictionary = {}
var latest: Dictionary = {}

func settle(tree: SceneTree, window: Window, size: Vector2i) -> Dictionary:
	assert(observations.is_empty())
	var begin := Time.get_ticks_usec()
	var next_sample := 0.0
	var frames := 0
	while true:
		await tree.process_frame
		await RenderingServer.frame_post_draw
		frames += 1
		assert(window.has_focus() and window.size == size)
		var elapsed := (Time.get_ticks_usec() - begin) / 1000000.0
		if elapsed < next_sample: continue
		var observation := update(read(), elapsed)
		next_sample = elapsed + SAMPLE_SECONDS
		if observation.ready or elapsed > MAX_SECONDS: return report(frames, elapsed)
	return {}

func read() -> Dictionary:
	var result := {"valid":true,"process":preload("res://tools/process_fault_boundaries.gd").new().read(),"threads":{}}
	var ids := DirAccess.get_directories_at("/proc/self/task")
	if ids.is_empty(): result.valid=false
	for id in ids:
		var stream := FileAccess.open("/proc/self/task/"+id+"/stat",FileAccess.READ)
		if stream==null:
			result.valid=false # A disappearing task must not count as a quiet sample.
			continue
		var line := stream.get_line()
		stream.close()
		var end := line.rfind(") ")
		if end<0:
			result.valid=false
			continue
		var fields := line.substr(end+2).split(" ",false)
		if fields.size()<20:
			result.valid=false
			continue
		result.threads[id]={"name":line.substr(line.find("(")+1,end-line.find("(")-1),
			"start":int(fields[19]),"major":int(fields[9]),"cpu":int(fields[11])+int(fields[12])}
	return result

func shader_worker(label:String) -> bool:
	# Observed Mesa worker comm names. Other drivers may expose no matching names.
	var suffix := label.get_slice(":",1)
	return suffix.begins_with("sh_opt") or (suffix.begins_with("sh") and suffix.trim_prefix("sh").is_valid_int())

func update(snapshot:Dictionary, seconds:float) -> Dictionary:
	assert(seconds>=0 and (observations.is_empty() or seconds>=observations.back().seconds))
	var reasons:Array[String]=[]
	if not observations.is_empty() and seconds-observations.back().seconds>MAX_SAMPLE_GAP:reasons.append("observation gap exceeded limit")
	if not snapshot.valid:reasons.append("incomplete thread snapshot")
	if previous.is_empty():reasons.append("initial observation")
	else:
		if not previous.valid:reasons.append("first complete snapshot after incomplete read")
		if snapshot.process.major!=previous.process.major:reasons.append("process major faults changed")
		if snapshot.threads.keys().size()!=previous.threads.keys().size():reasons.append("thread population changed")
		for id in snapshot.threads:
			var current:Dictionary=snapshot.threads[id]
			if not previous.threads.has(id) or previous.threads[id].start!=current.start:
				reasons.append("thread identity changed: "+id)
				continue
			var prior:Dictionary=previous.threads[id]
			if current.major!=prior.major:reasons.append("thread major faults changed: "+id)
			if current.name!=prior.name:reasons.append("thread name changed: "+id)
			if shader_worker(current.name) and current.cpu!=prior.cpu:reasons.append("shader worker CPU changed: "+id)
	if not reasons.is_empty():last_change=seconds
	var workers:Dictionary={}
	for id in snapshot.threads:
		var item:Dictionary=snapshot.threads[id]
		if shader_worker(item.name):workers[id]=item
	var row:Dictionary={"seconds":seconds,"major":snapshot.process.major,"thread_count":snapshot.threads.size(),
		"shader_workers":workers.duplicate(true),"reset_reasons":reasons,"quiet_seconds":seconds-last_change,
		"ready":snapshot.valid and seconds-last_change>=QUIET_SECONDS}
	observations.append(row)
	if first.is_empty():first=snapshot.duplicate(true)
	latest=snapshot.duplicate(true)
	previous=snapshot.duplicate(true)
	return row

func report(frames:int,seconds:float) -> Dictionary:
	return {"scope":"Observed Linux major-fault and named shader-worker quiet only; not proof of GPU/JIT completion",
		"quiet_required_seconds":QUIET_SECONDS,"maximum_seconds":MAX_SECONDS,"sample_seconds":SAMPLE_SECONDS,"maximum_sample_gap_seconds":MAX_SAMPLE_GAP,
		"extra_frames":frames,"elapsed_seconds":seconds,"first":first,"last":latest,"observations":observations,
		"accepted":not observations.is_empty() and observations.back().ready and seconds<=MAX_SECONDS,
		"timed_out":seconds>MAX_SECONDS}
