extends SceneTree
const Warmup := preload("res://tools/render_warmup.gd")
func _initialize() -> void:
	var reader=Warmup.new()
	var real:Dictionary=reader.read()
	assert(real.valid and real.threads.has(str(OS.get_process_id())))
	var main:Dictionary=real.threads[str(OS.get_process_id())]
	assert(main.start>0 and main.major>=0 and main.cpu>=0)
	assert(not reader.update(real,0).ready)
	# Main/render worker CPU is allowed to keep rendering; no false idle gate.
	real.threads[str(OS.get_process_id())].cpu+=100
	for moment in [0.75,1.5,2.25]:reader.update(real,moment)
	assert(reader.update(real,3).ready)
	# A real worker allocates and touches pages, proving fresh task counters are read.
	var thread:=Thread.new()
	var semaphore:=Semaphore.new()
	var arrived:=Semaphore.new()
	var worker:=func():
		var pages:=PackedByteArray()
		pages.resize(8*1024*1024)
		for index in range(0,pages.size(),4096):pages[index]=1
		arrived.post()
		semaphore.wait()
	thread.start(worker)
	arrived.wait()
	var active:Dictionary=reader.read()
	assert(active.valid and active.threads.size()>real.threads.size())
	assert(not reader.update(active,3.1).ready)
	semaphore.post()
	thread.wait_to_finish()
	assert(not reader.update(reader.read(),3.2).ready)
	# Deliberate fault and shader tick changes must restart the full quiet window.
	var synthetic={"valid":true,"process":{"major":10},"threads":{"22":{"name":"mesa:sh_opt0","start":50,"major":2,"cpu":100}}}
	var gate=Warmup.new()
	gate.update(synthetic,0)
	for moment in [0.75,1.5,2.25]:gate.update(synthetic,moment)
	assert(gate.update(synthetic,3).ready)
	synthetic.threads["22"].cpu+=1
	assert(not gate.update(synthetic,3.1).ready)
	for moment in [3.85,4.6,5.35]:gate.update(synthetic,moment)
	assert(not gate.update(synthetic,6).ready)
	assert(gate.update(synthetic,6.11).ready)
	synthetic.process.major+=1
	assert(not gate.update(synthetic,7).ready)
	synthetic.threads["22"].major+=1
	assert(not gate.update(synthetic,10).ready)
	synthetic.threads["22"].start+=1 # Same numeric TID reused by another thread.
	assert(not gate.update(synthetic,13).ready)
	synthetic.valid=false
	assert(not gate.update(synthetic,16).ready)
	synthetic.valid=true
	assert(not gate.update(synthetic,18).ready)
	assert(not gate.update(synthetic,19).ready)
	for moment in [19.75,20.5,21.25]:gate.update(synthetic,moment)
	assert(gate.update(synthetic,22).ready)
	assert(not gate.update(synthetic,24).ready) # Long unobserved gaps are never quiet proof.
	assert(not gate.report(100,46).accepted and gate.report(100,46).timed_out)
	assert(gate.shader_worker("mesa:sh12") and not gate.shader_worker("mesa:gdrv0"))
	print("RENDER_WARMUP_OK: live PID/task ownership, real task creation/exit, major/shader/reuse/incomplete reset gates")
	quit()
