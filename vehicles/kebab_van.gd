extends Node3D
## Localized delivery livery for the parked Sprintera.

# Keep the colored livery panels at every distance. Only lettering,
# emblems and small fittings have a shorter visibility range.
const DETAIL_END := 116.0
const DETAIL_MARGIN := 6.0
const MODEL := preload("res://vehicles/sprintera_kebab.glb")
const EMBLEM := preload("res://vehicles/kebab_emblem.svg")
const TITLE := "The Kebab Factory"
const SLOGAN := "Eat more kebab"

var titles: Array[Label3D] = []
var slogans: Array[Label3D] = []

func build() -> void:
	name = "KebabVan"
	var model := MODEL.instantiate() as Node3D
	add_child(model)
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var key := String(part.name).get_slice("_", 0)
		if key in ["Cab seat slider rail", "Dashboard air vent", "Head restraint stay",
				"Rear door hinge knuckle", "Rear door hinge mounting leaf", "Rear door hinge pin",
				"Cab inner door release", "Cab door pocket lip", "Cab padded door armrest"]:
			_limit_detail(part)
	for side in [-1,1]:
		var decal := Sprite3D.new()
		decal.name = "Kebab emblem"
		decal.texture = EMBLEM
		decal.pixel_size = .00278
		decal.shaded = true
		decal.position = Vector3(side*1.078,1.76,-.955+side*.915)
		decal.rotation.y = side*PI*.5
		_limit_detail(decal)
		add_child(decal)
		titles.append(_make_lettering(side,1.866,73,Color("#ffe1a0")))
		slogans.append(_make_lettering(side,1.613,61,Color("#fff6e3")))
	_translate_livery()

func _make_lettering(side: int, height: float, point_size: int, color: Color) -> Label3D:
	var letters := Label3D.new()
	letters.position = Vector3(side*1.080,height,-.955-side*.28)
	letters.rotation.y = side*PI*.5
	letters.double_sided = false
	letters.shaded = true
	letters.font_size = point_size
	letters.outline_size = 0
	letters.modulate = color
	_limit_detail(letters)
	add_child(letters)
	return letters

func _limit_detail(part: GeometryInstance3D) -> void:
	part.visibility_range_end = DETAIL_END
	part.visibility_range_end_margin = DETAIL_MARGIN

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_translate_livery()

func _translate_livery() -> void:
	for title in titles:
		_fit(title,tr(TITLE),.00305)
	for slogan in slogans:
		_fit(slogan,tr(SLOGAN),.00275)

func _fit(letters: Label3D, text: String, preferred_scale: float) -> void:
	letters.text = text
	var width := ThemeDB.fallback_font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,letters.font_size).x
	letters.pixel_size = minf(preferred_scale,1.86/maxf(1.0,width))
