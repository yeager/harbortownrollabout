shader_type spatial;

// Ring widths and raised seam counts follow tools/build_school.py.
uniform float base_roughness = 0.69;
uniform float base_metallic = 0.12;

varying vec3 sheet;
varying float exposure;

void vertex() {
	float x = abs(VERTEX.x);
	float y = VERTEX.y;
	bool canopy = y < 4.0;
	bool wing = x > 7.1 || (x > 6.9 && y < 6.0);
	bool tower = !wing && x > 3.5 && x < 6.44 && y >= 6.99;
	bool link = !wing && !tower && x > 6.3;
	float center = wing ? 9.0 : (tower ? 5.0 : (link ? 6.7 : 0.0));
	float count = wing ? 7.0 : (tower ? 5.0 : (link ? 0.0 : 12.0));
	float offset = VERTEX.x - sign(VERTEX.x) * center;
	// Interpolate half-width before division to follow the tapered roof hips.
	sheet = canopy ? vec3(VERTEX.x, 0.56, 0.5) : vec3(offset * count * 0.5, abs(offset), count * 0.5);
	exposure = clamp(0.35 + NORMAL.y * 0.38 + NORMAL.z * 0.09, 0.0, 1.0);
}

void fragment() {
	float panel = sheet.x / max(sheet.y, 0.02) + sheet.z + 0.5;
	float footprint = max(fwidth(panel), 0.001);
	float visible = 1.0 - smoothstep(0.15, 0.6, footprint);
	float edge = min(fract(panel), 1.0 - fract(panel));
	float fold = visible * (1.0 - smoothstep(0.012, 0.035 + footprint, edge));
	float aging = exposure + visible * (fract(floor(panel) * 0.618) - 0.5) * 0.46;
	aging = clamp(aging, 0.0, 1.0);
	ALBEDO = mix(vec3(0.095, 0.275, 0.255), vec3(0.245, 0.54, 0.415), aging) * (1.0 - 0.24 * fold);
	ROUGHNESS = base_roughness - 0.17 + 0.28 * aging;
	METALLIC = base_metallic * mix(1.75, 0.30, aging);
}
