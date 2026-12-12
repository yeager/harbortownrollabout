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
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	# Full translated addresses can be much wider than the search prompt.
	for key: String in streets:
		for address: Dictionary in streets[key]:
			var caption := tr("{number} {street}").format({"number": address.number, "street": tr(key)})
			width = maxf(width, font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	var padding := search.get_theme_stylebox("normal").get_minimum_size().x
	var clear_width := search.get_theme_icon("clear").get_width()
	search.custom_minimum_size.x = maxf(155.0, ceilf(width + padding + clear_width + 4.0))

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
	var query := _search_key(search.text)
	var compact_query := _compact_address_key(query)
	var street_keys := streets.keys()
	street_keys.sort_custom(func(a: String, b: String) -> bool: return tr(a).naturalnocasecmp_to(tr(b)) < 0)
	street.clear()
	street.add_item("")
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
	if street.item_count == 1 and _contains_digit(query):
		var suggestion := _similar_address(compact_query, street_keys)
		if not suggestion.is_empty():
			street.add_item(tr(suggestion.street))
			street.set_item_metadata(1, suggestion.street)
			selected_street = 1
			selected_number = suggestion.number
	if street.item_count == 1 and query.length() >= 4 and not _contains_digit(query):
		var suggestions := _similar_streets(query, street_keys)
		for key in suggestions:
			street.add_item(tr(key))
			street.set_item_metadata(street.item_count - 1, key)
		if suggestions.size() == 1:
			selected_street = 1
			selected_number = null
	var no_matches := not query.is_empty() and street.item_count == 1
	var street_prompt := tr("No addresses found") if no_matches else tr("Choose street")
	street.set_item_text(0, street_prompt)
	street.disabled = no_matches
	street.select(selected_street)
	street.accessibility_name = street_prompt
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
	var key := ""
	# Treat a separate combining accent the same as an accent in a single letter.
	for character in value.to_lower():
		var code := character.unicode_at(0)
		if code in [0x09, 0x0a, 0x0d, 0x00a0, 0x2007, 0x202f]:
			key += " "
		elif code < 0x0300 or code > 0x036f:
			key += character
	for group in ["aàáâãäå", "cç", "eèéêë", "iìíîï", "nñ", "oòóôõöø", "uùúûü", "yýÿ"]:
		for character in group.substr(1):
			key = key.replace(character, group[0])
	return " ".join(key.split(" ", false))


func _compact_address_key(value: String) -> String:
	return value.replace(" ", "").replace(",", "")


func _contains_digit(value: String) -> bool:
	for character in value:
		if character >= "0" and character <= "9":
			return true
	return false


func _similar_address(query: String, street_keys: Array) -> Dictionary:
	var suggestion := {}
	for key in street_keys:
		var caption := _compact_address_key(_search_key(tr(key)))
		for address in streets[key]:
			var house_number := str(address.number)
			var typed_street := ""
			if query.begins_with(house_number):
				typed_street = query.trim_prefix(house_number)
			elif query.ends_with(house_number):
				typed_street = query.trim_suffix(house_number)
			if typed_street.length() < 4 or _contains_digit(typed_street) or not _one_typo(typed_street, caption):
				continue
			if not suggestion.is_empty():
				return {}
			suggestion = address
	return suggestion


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
