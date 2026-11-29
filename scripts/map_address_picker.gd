extends HBoxContainer

signal chosen(address: Dictionary)

var street := OptionButton.new()
var number := OptionButton.new()
var route_button := Button.new()
var streets := {}
var visible_addresses: Array = []

func configure(entries: Array[Dictionary]) -> void:
	for address in entries:
		var key: String = address.street
		if not streets.has(key):
			streets[key] = []
		streets[key].append(address)
	for key in streets:
		streets[key].sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.number < b.number)
	street.name = "AddressStreet"
	number.name = "AddressNumber"
	route_button.name = "AddressRoute"
	street.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	street.custom_minimum_size.y = 42
	number.custom_minimum_size = Vector2(74, 42)
	route_button.custom_minimum_size.y = 42
	street.get_popup().max_size = Vector2i(0, 265)
	number.get_popup().max_size = Vector2i(0, 265)
	add_child(street)
	add_child(number)
	add_child(route_button)
	street.item_selected.connect(_select_street)
	number.item_selected.connect(func(index: int): route_button.disabled = index <= 0)
	route_button.pressed.connect(func():
		if number.selected > 0:
			chosen.emit(visible_addresses[number.selected - 1])
	)

func refresh(active_address: Dictionary) -> void:
	var street_keys := streets.keys()
	street_keys.sort_custom(func(a: String, b: String) -> bool: return tr(a).naturalnocasecmp_to(tr(b)) < 0)
	street.clear()
	street.add_item(tr("Choose street"))
	var selected_street := 0
	for key in street_keys:
		street.add_item(tr(key))
		var index := street.item_count - 1
		street.set_item_metadata(index, key)
		if key == active_address.get("street"):
			selected_street = index
	street.select(selected_street)
	street.accessibility_name = tr("Choose street")
	number.accessibility_name = tr("House number")
	route_button.text = "Find address"
	_select_street(selected_street)
	for i in visible_addresses.size():
		if visible_addresses[i].number == active_address.get("number"):
			number.select(i + 1)
			route_button.disabled = false
			break

func _select_street(index: int) -> void:
	number.clear()
	number.add_item(tr("House number"))
	visible_addresses = [] if index == 0 else streets[street.get_item_metadata(index)]
	for address in visible_addresses:
		number.add_item(str(address.number))
	number.select(0)
	number.disabled = visible_addresses.is_empty()
	route_button.disabled = true
