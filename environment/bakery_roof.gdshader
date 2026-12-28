shader_type spatial;

uniform vec3 graphite : source_color = vec3(0.338, 0.391, 0.417);
varying vec3 local;
varying float slope;

void vertex() {
	local = VERTEX;
	slope = smoothstep(0.8, 0.94, NORMAL.y) * smoothstep(0.15, 0.25, abs(NORMAL.x));
}

void fragment() {
	// The imported standing seams are spaced at 560 mm in building coordinates.
	float sheet = local.z / 0.56;
	float detail = slope * (1.0 - smoothstep(0.20, 0.65, fwidth(sheet)));
	float edge = min(fract(sheet), 1.0 - fract(sheet));
	float fold = 1.0 - smoothstep(0.03, 0.14, edge);
	float tone = fract(floor(sheet) * 0.618) - 0.5;
	float runoff = smoothstep(5.8, 6.56, abs(local.x));
	ALBEDO = graphite * (1.0 + detail * (0.13 * tone - 0.27 * fold - 0.09 * runoff));
	ROUGHNESS = 0.42 + detail * (0.09 * tone + 0.10 * runoff);
	METALLIC = 0.28;
}
