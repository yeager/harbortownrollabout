extends SceneTree
## Analytic capture summary controls: entry excluded, even/odd median, empty focus.
func _initialize() -> void:
	var capture=preload('res://scripts/performance_capture.gd').new()
	capture.rows=PackedStringArray(['entry','a','b'])
	capture.startup_frame_ms=1000
	capture.focused_frame_times=PackedFloat64Array([24,12])
	var summary:String=capture._capture_summary()
	assert(summary.contains('Median: 18.00 ms') and summary.contains('p95: 24.00 ms') and summary.contains('p99: 24.00 ms'))
	capture.rows.append('c');capture.focused_frame_times=PackedFloat64Array([40,12,24])
	assert(capture._capture_summary().contains('Median: 24.00 ms'))
	capture.rows=PackedStringArray(['entry']);capture.focused_frame_times=PackedFloat64Array()
	assert(not capture._capture_summary().contains('Median:'))
	for arg in OS.get_cmdline_user_args():
		if not arg.begins_with("--input-file="):continue
		var file:=FileAccess.open(arg.trim_prefix("--input-file="),FileAccess.READ)
		assert(file!=null)
		capture.rows=PackedStringArray();capture.focused_frame_times=PackedFloat64Array()
		var focus_column:=-1
		while not file.eof_reached():
			var line:=file.get_line()
			if line.is_empty() or line.begins_with("#"):continue
			var fields:=line.split(",")
			if fields[0]=="frame_ms":focus_column=fields.find("window_focused");continue
			assert(focus_column>=0 and fields[0].is_valid_float())
			capture.rows.append(line)
			if capture.rows.size()==1:capture.startup_frame_ms=fields[0].to_float()
			elif fields[focus_column]=="1":capture.focused_frame_times.append(fields[0].to_float())
		file.close()
		assert(capture.focused_frame_times.size()>0)
		print("REPLAY ",capture._capture_summary())
	capture.free()
	var probe := preload("res://scripts/performance_capture.gd").new()
	var names := probe.CSV_HEADER.split(",")
	for us in [900000, 750000, 49999, 50000, 100000, 100000]:
		var fields := PackedStringArray()
		fields.resize(names.size())
		fields.fill("0")
		if probe.rows.size() == 4:
			fields[names.find("game_update_ms")] = "17.500"
			fields[names.find("render_server_span_ms")] = "8.120"
			fields[names.find("pipelines_surface_total")] = "2"
			fields[names.find("pipelines_mesh_total")] = "1"
		probe.rows.append(",".join(fields))
		probe._record_interval(us, probe.rows.size() != 2)
		if probe.rows.size() <= 2:
			assert(probe._stall_summary().contains("no focused"))
	assert(probe.sampled_usec == 1049999)
	assert(probe._stall_summary().contains(">=50 ms 3 | >=100 ms 2 | Worst 100.000 ms at data row 5"))
	assert(probe._stall_summary().contains("Game update 17.500 ms | Draw span 8.120 ms | Pipeline counter increase 3"))
	probe.rows[3] = probe.rows[4].replace(",2,", ",9,")
	assert(probe._stall_summary().ends_with("unknown"))
	probe.interrupt_interval()
	probe.rows.append(probe.rows[-1])
	probe._record_interval(101000, true)
	assert(probe._stall_summary().contains("Worst 101.000 ms at data row 7"))
	assert(probe._stall_summary().ends_with("unknown"))
	assert(probe._slow_run_summary().contains("299.999 ms | Frames 4 | Data rows 3-6"))
	probe.free()
	var run := preload("res://scripts/performance_capture.gd").new()
	for us in [900000, 33333, 33334, 40000, 800000, 60000, 60000, 33333, 110000]:
		run.rows.append("sample")
		run._record_interval(us, us != 800000)
		if run.rows.size() == 1:
			assert(run._slow_run_summary().ends_with("no focused gameplay intervals"))
		if run.rows.size() == 2:
			assert(run._slow_run_summary().ends_with("none"))
		if run.rows.size() == 4:
			assert(run._slow_run_summary().contains("73.334 ms | Frames 2 | Data rows 3-4"))
	assert(run._slow_run_summary().contains("120.000 ms | Frames 2 | Data rows 6-7"))
	assert(run.focused_usec == 370000 and run.sampled_usec == 1170000)
	assert(run._budget_summary().contains("0.370 s of 1.170 s | Average 18.92 FPS"))
	assert(run._budget_summary().ends_with("5/7 intervals (81.98% of focused time) | Excess 136.667 ms"))
	run.free()
	var budget := preload("res://scripts/performance_capture.gd").new()
	for us in [600000, 900000, 33333, 33333, 33334]:
		budget.rows.append("sample")
		budget._record_interval(us, us != 900000)
		if budget.rows.size() <= 2:
			assert(budget._budget_summary().ends_with("no focused gameplay intervals"))
		if budget.rows.size() == 4:
			assert(budget._budget_summary().ends_with("0/2 intervals (0.00% of focused time) | Excess 0.000 ms"))
	assert(budget._budget_summary().ends_with("Average 30.00 FPS | Below 30 FPS 1/3 intervals (33.33% of focused time) | Excess 0.001 ms"))
	budget.free()
	print('PASS capture summary: even median18, odd median24, entry excluded and empty focused sample set')
	quit()
