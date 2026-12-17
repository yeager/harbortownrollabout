extends Node3D
## Inactive infrastructure: keep an authored pose root; populate children on first show.
## Factories receive this instance explicitly, so duplicated roots do not target the original.
@export_storage var factory:Callable
@export_storage var realized:=false
func configure(populate:Callable) ->void:
	assert(not realized and get_child_count()==0 and populate.is_valid())
	hide()
	factory=populate
func materialize() ->void:
	if realized:return
	assert(factory.is_valid())
	realized=true # Guard reentrant visibility notifications while children are added.
	factory.call(self)
func _notification(what:int) ->void:
	if what==NOTIFICATION_VISIBILITY_CHANGED and visible and factory.is_valid():
		materialize()
