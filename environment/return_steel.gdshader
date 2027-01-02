shader_type spatial;

uniform sampler2D brushing : repeat_enable, filter_linear_mipmap;
// RG holds the tangent normal, B roughness and A metallic.
uniform sampler2D machining : repeat_enable, filter_linear_mipmap;

varying vec4 sheet;

void vertex() {
	// Follow the bend, offsetting successive grain bands along the sheet.
	float across = VERTEX.y - VERTEX.z;
	sheet.xy = vec2(VERTEX.x * 1.28 + across * 1.7, across * 6.0);
	// The lowest vertices of the folded hood and flap take the most wear.
	float fold = step(.101, VERTEX.z) * (1.0 - smoothstep(.008, .030, VERTEX.y));
	float flap = step(.039, VERTEX.z) * step(VERTEX.z, .070) * step(abs(VERTEX.x), .285);
	float polish = max(fold * step(.0, VERTEX.y), flap * .6 * (1.0 - smoothstep(-.086, .022, VERTEX.y)));
	sheet.zw = vec2(.36 + .10 * polish, .47 - .17 * polish);
}

void fragment() {
	float grain = texture(brushing, sheet.xy).r;
	vec4 finish = texture(machining, UV * 4.0);
	ALBEDO = vec3(.56, .60, .62) * (sheet.z + .80 * grain);
	ROUGHNESS = sheet.w * finish.b;
	METALLIC = .48 * finish.a;
	NORMAL_MAP = vec3(finish.rg, 1.0);
	NORMAL_MAP_DEPTH = .38;
}
