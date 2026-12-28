shader_type spatial;

uniform float radius = 0.23;
uniform float variation = 0.0;
varying vec3 wood;
varying float cap;
varying float tone;

void vertex() {
	wood = VERTEX;
	cap = abs(NORMAL.y);
	tone = 0.5 + 0.5 * sin(variation);
}

void fragment() {
	vec2 p = wood.xz;
	float angle = UV.x * TAU;
	float along = wood.y + variation;
	float phase = angle * 31.0 + variation + 1.65 * sin(along * 5.0 + angle * 3.0);
	float detail = 1.0 - smoothstep(0.55, 2.8, fwidth(phase));
	float fissure = smoothstep(0.3, 0.96, cos(phase));
	float fleck = sin(13.0 * angle + 2.5 * along) * sin(7.0 * angle - along * 8.0);
	vec3 bark = mix(vec3(0.145, 0.105, 0.075), vec3(0.33, 0.255, 0.19), tone);
	ALBEDO = bark * (0.95 + detail * (0.11 + 0.48 * fleck - 0.36 * fissure));
	ROUGHNESS = 0.87 + detail * 0.09 * fissure;

	if (cap > 0.5) {
		angle = atan(p.y, p.x + 0.00001);
		// Keep the outer bark ring concentric while moving the pith off axis.
		float edge = length(p) / radius + 0.017 * sin(11.0 * angle + variation);
		vec2 offset = p + 0.019 * vec2(cos(variation), sin(variation));
		float r = length(offset);
		float grain = r * (245.0 + 65.0 * tone) + 0.85 * sin(angle * 3.0 + r * 21.0);
		float rings = smoothstep(0.23, 0.88, cos(grain)) * (1.0 - smoothstep(0.45, 2.6, fwidth(grain)));
		vec3 cut = mix(vec3(0.63, 0.39, 0.20), vec3(0.88, 0.67, 0.43), smoothstep(0.03, 0.19, r));
		float aa = max(fwidth(edge), 0.005);
		ALBEDO = mix(cut * (0.88 + 0.14 * tone - 0.26 * rings), ALBEDO, smoothstep(0.92-aa, 0.92+aa, edge));
		ROUGHNESS = 0.82;
	}
}
