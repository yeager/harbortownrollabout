shader_type spatial;

uniform float radius = 0.23;
uniform float variation = 0.0;
uniform sampler2D grain_map : repeat_enable, filter_linear_mipmap;
varying vec3 wood;
varying float cap;
varying float tone;
varying vec2 pith;
varying vec2 check_axis;

void vertex() {
	wood = VERTEX;
	cap = abs(NORMAL.y);
	pith = vec2(cos(variation), sin(variation));
	tone = 0.5 + 0.5 * pith.y;
	float angle = variation * 1.73 + NORMAL.y * 0.83;
	check_axis = vec2(cos(angle), sin(angle));
}

void fragment() {
	vec2 p = wood.xz;
	// One periodic sample per pixel. Each log starts at a different patch.
	vec2 side_uv = vec2(UV.x, wood.y * 0.32);
	vec2 face_uv = p * vec2(1.7, 0.85) + step(0.0, wood.y) * vec2(0.37, 0.41);
	vec3 grain = texture(grain_map, mix(side_uv, face_uv, cap) + variation * vec2(0.13, 0.27)).rgb;
	vec3 bark = mix(vec3(0.14, 0.078, 0.048), vec3(0.29, 0.195, 0.13), tone);
	ALBEDO = mix(bark * (0.25 + 1.45 * grain.r), vec3(0.58, 0.34, 0.16), grain.b);
	ROUGHNESS = 0.96 - 0.16 * grain.r;
	if (cap > 0.5) {
		float edge = length(p) / radius + 0.12 * (grain.r - 0.5);
		vec2 offset = p + 0.019 * pith;
		float r = length(offset);
		float phase = r * (340.0 + 92.0 * tone) + 3.8 * grain.g + sin(r * 53.0 + variation);
		float rings = smoothstep(0.48, 0.97, cos(phase)) * (1.0 - smoothstep(0.65, 3.0, fwidth(phase)));
		vec3 cut = mix(vec3(0.59, 0.33, 0.16), vec3(0.85, 0.64, 0.40), smoothstep(0.04, 0.17, r));
		// Drying checks taper toward the pith. Filter the slit at driving distance.
		float along = dot(offset, check_axis) / radius;
		float across = dot(offset, vec2(-check_axis.y, check_axis.x));
		float width = 0.0028 * smoothstep(0.14 + 0.55 * tone, 1.0, along);
		float pixel = max(fwidth(across), 0.0001);
		float gap = abs(across + (grain.g - 0.5) * 0.009);
		float split = clamp((width - gap) / pixel + 0.5, 0.0, 1.0) * min(1.0, 2.0 * width / pixel);
		cut *= 1.0 - 0.72 * split;
		float aa = max(fwidth(edge), 0.005);
		ALBEDO = mix(cut * (0.78 + 0.16 * tone + 0.23 * grain.r - 0.16 * rings), ALBEDO, smoothstep(0.92-aa, 0.92+aa, edge));
		ROUGHNESS = 0.77 + 0.12 * grain.r;
	}
}
