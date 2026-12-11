extends RefCounted
## A short light-horn gesture, independent of the normal dipped beams.
var age := -1.0
var cooldown := 0.0

func request(wait := 1.2) -> bool:
	if cooldown>0.0: return false
	age=0.0
	cooldown=wait
	return true

func advance(delta: float) -> void:
	cooldown=maxf(0.0,cooldown-delta)
	if age>=0.0:
		age+=delta
		if age>=.65: age=-1.0

func lit(steady := false) -> bool:
	return age>=0.0 and (age<.50 if steady else age<.18 or (age>=.32 and age<.50))

func reset() -> void:
	age=-1.0
	cooldown=0.0
