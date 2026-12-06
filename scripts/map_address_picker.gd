extends HFlowContainer

signal chosen(address: Dictionary)

var search := LineEdit.new()
var street := OptionButton.new()
var number := OptionButton.new()
var route_button := Button.new()
var streets := {}
var visible_addresses: Array = []
var confirmed_address: Dictionary = {}
var fuzzy_search: Object

func configure(entries: Array[Dictionary]) -> void:
	if ClassDB.class_exists(&"FuzzySearch"):
		fuzzy_search = ClassDB.instantiate(&"FuzzySearch")
		fuzzy_search.set("max_misses", 2)
	for address in entries:
		var key: String = address.street
		if not streets.has(key):
			streets[key] = []
		streets[key].append(address)
	for key in streets:
		streets[key].sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.number < b.number)
	search.name = "AddressSearch"
	search.custom_minimum_size = Vector2(155, 42)
	search.clear_button_enabled = true
	search.text_changed.connect(func(_query: String): _fill_streets({}))
	add_child(search)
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

func set_large_text(enabled: bool) -> void:
	for control in [search, street, number, route_button, street.get_popup(), number.get_popup()]:
		if enabled:
			control.add_theme_font_size_override("font_size", 20)
		else:
			control.remove_theme_font_size_override("font_size")
	_fit_search_field()

func _fit_search_field() -> void:
	var font := search.get_theme_font("font")
	var font_size := search.get_theme_font_size("font_size")
	var width := font.get_string_size(search.placeholder_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	search.custom_minimum_size.x = maxf(155.0, ceilf(width) + 24.0)

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready() and is_visible_in_tree():
		refresh(confirmed_address)

func refresh(active_address: Dictionary) -> void:
	confirmed_address = active_address
	search.text = ""
	search.placeholder_text = tr("Search streets")
	search.accessibility_name = search.placeholder_text
	_fit_search_field()
	_fill_streets(active_address)

func _fill_streets(active_address: Dictionary) -> void:
	var query := _search_key(search.text.strip_edges())
	var compact_query := _compact_address_key(query)
	var street_keys := streets.keys()
	street_keys.sort_custom(func(a: String, b: String) -> bool: return tr(a).naturalnocasecmp_to(tr(b)) < 0)
	street.clear()
	street.add_item(tr("Choose street"))
	var selected_street := 0
	var selected_number = active_address.get("number")
	for key in street_keys:
		var caption := tr(key)
		var matching_number := 0
		if not query.is_empty() and not _search_key(caption).contains(query):
			for address in streets[key]:
				var full_caption := tr("{number} {street}").format({"number": address.number, "street": caption})
				if _compact_address_key(_search_key(full_caption)) == compact_query:
					matching_number = address.number
					break
			if matching_number == 0:
				continue
		street.add_item(caption)
		var index := street.item_count - 1
		street.set_item_metadata(index, key)
		if matching_number > 0:
			selected_street = index
			selected_number = matching_number
		elif key == active_address.get("street"):
			selected_street = index
	if street.item_count == 1 and query.length() >= 4 and not _contains_digit(query):
		var suggestions := _similar_streets(query, street_keys)
		for key in suggestions:
			street.add_item(tr(key))
			street.set_item_metadata(street.item_count - 1, key)
		if suggestions.size() == 1:
			selected_street = 1
			selected_number = null
	street.select(selected_street)
	street.accessibility_name = tr("Choose street")
	number.accessibility_name = tr("House number")
	route_button.text = "Find address"
	_select_street(selected_street)
	for i in visible_addresses.size():
		if visible_addresses[i].number == selected_number:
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


func _search_key(value: String) -> String:
	var key := value.to_lower()
	for group in ["aàáâãäå", "cç", "eèéêë", "iìíîï", "nñ", "oòóôõöø", "uùúûü", "yýÿ"]:
		for character in group.substr(1):
			key = key.replace(character, group[0])
	return key


func _compact_address_key(value: String) -> String:
	return value.replace(" ", "").replace(",", "")


func _contains_digit(value: String) -> bool:
	for character in value:
		if character >= "0" and character <= "9":
			return true
	return false


func _similar_streets(query: String, street_keys: Array) -> Array:
	var candidates := []
	var scores := {}
	for key in street_keys:
		var caption := _search_key(tr(key))
		if not _one_typo(query, caption):
			continue
		candidates.append(key)
		if fuzzy_search:
			var match_result: Object = fuzzy_search.call("search", query, caption)
			scores[key] = int(match_result.get("score")) if match_result else 0
	if fuzzy_search:
		candidates.sort_custom(func(a: String, b: String) -> bool:
			if scores[a] == scores[b]:
				return tr(a).naturalnocasecmp_to(tr(b)) < 0
			return scores[a] > scores[b]
		)
	return candidates


func _one_typo(query: String, caption: String) -> bool:
	if abs(query.length() - caption.length()) > 1:
		return false
	var index := 0
	var shared := mini(query.length(), caption.length())
	while index < shared and query[index] == caption[index]:
		index += 1
	if index == shared:
		return true
	if query.length() < caption.length():
		return query.substr(index) == caption.substr(index + 1)
	if query.length() > caption.length():
		return query.substr(index + 1) == caption.substr(index)
	if query.substr(index + 1) == caption.substr(index + 1):
		return true
	return index + 1 < shared and query[index] == caption[index + 1] \
		and query[index + 1] == caption[index] and query.substr(index + 2) == caption.substr(index + 2)
