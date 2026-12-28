shader_type spatial;

uniform vec3 copper : source_color = vec3(.34, .55, .50);
uniform vec3 patina : source_color = vec3(.51, .69, .58);
varying vec2 sheet;

void vertex() {
	// Each roof slope spans eight sheets on either side of the centre seam.
	sheet.x = VERTEX.z / .86;
	sheet.y = max(NORMAL.y, 0.0) * abs(VERTEX.x) / 6.85;
}

void fragment() {
	float panel = fract(floor(sheet.x) * .618);
	float weathering = .33 * panel + .23 * sheet.y;
	float fold = max(0.0, 1.0 - 11.0 * abs(fract(sheet.x + .5) - .5));
	ALBEDO = mix(copper, patina, weathering) * (1.0 - .24 * fold);
	ROUGHNESS = .47 + .26 * weathering;
	METALLIC = .40 - .36 * weathering;
}
