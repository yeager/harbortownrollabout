extends RefCounted
## Compare glyph pixel regions independently of atlas placement; never alter a font.
static func region(image: Image, uv: Rect2) -> Dictionary:
	var rect := Rect2i(uv)
	assert(Rect2(rect) == uv,"Fractional atlas rectangles require a different sampling contract")
	assert(rect.has_area() and Rect2i(Vector2i.ZERO,image.get_size()).encloses(rect))
	var crop := image.get_region(rect)
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(crop.get_data())
	return {"size":[crop.get_width(),crop.get_height()],"format":crop.get_format(),"pixels_sha256":hash.finish().hex_encode()}

static func inspect(font: FontFile) -> Dictionary:
	var glyphs := {}
	var images := {}
	var unsupported := []
	for property in font.get_property_list():
		var name := str(property.name)
		var parts := name.split("/")
		if parts.size() != 7 or parts[0] != "cache" or parts[4] != "glyphs" or parts[6] != "uv_rect": continue
		var prefix := "/".join(parts.slice(0,4))+"/"
		var glyph := "/".join(parts.slice(0,6))
		var uv: Rect2 = font.get(name)
		var texture: int = font.get(glyph+"/texture_idx")
		var row := {"uv_rect":[uv.position.x,uv.position.y,uv.size.x,uv.size.y],"texture_idx":texture,
			"offset":var_to_bytes(font.get(glyph+"/offset")).hex_encode(),
			"size":var_to_bytes(font.get(glyph+"/size")).hex_encode()}
		if parts[3] == "0": row["advance"] = var_to_bytes(font.get(glyph+"/advance")).hex_encode()
		if uv.has_area() and texture >= 0:
			var image_key := prefix+"textures/"+str(texture)+"/image"
			if not images.has(image_key): images[image_key] = font.get(image_key)
			var image := images[image_key] as Image
			if image == null or Rect2(Rect2i(uv)) != uv or not Rect2i(Vector2i.ZERO,image.get_size()).encloses(Rect2i(uv)):
				unsupported.append(glyph)
			else: row["region"] = region(image,uv)
		else: row["empty"] = true
		glyphs[glyph] = row
	return {"glyphs":glyphs,"unsupported":unsupported,"atlas_images":images.size()}
