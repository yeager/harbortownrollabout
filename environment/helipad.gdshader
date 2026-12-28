shader_type spatial;

uniform vec3 asphalt : source_color = vec3(0.21, 0.275, 0.286);
uniform vec3 frost : source_color = vec3(0.86, 0.90, 0.92);
uniform vec3 ivory : source_color = vec3(1.0, 0.98, 0.90);
uniform vec3 crimson : source_color = vec3(0.81, 0.14, 0.125);
uniform vec3 amber : source_color = vec3(1.0, 0.83, 0.27);
uniform float wet = 0.0;
uniform float snow_cover = 0.0;
varying vec3 local;
varying float top;

void vertex() {
	local = VERTEX;
	top = max(NORMAL.y, 0.0);
}

float ink(float distance_to_edge, float aa) {
	return 1.0 - smoothstep(-aa, aa, distance_to_edge);
}

void fragment() {
	vec2 p = abs(local.xz);
	float aa = max(0.001, 0.5 * length(fwidth(local.xz)));
	vec2 cell = floor(local.xz * 16.0);
	float grain = fract(52.982 * fract(dot(cell, vec2(0.06711, 0.00584)))) - 0.5;
	grain *= 1.0 - smoothstep(0.012, 0.065, aa);
	float snow = top * smoothstep(0.12, 0.92, snow_cover * 0.45 + grain * 0.28) * smoothstep(0.0, 0.22, snow_cover);
	vec3 deck = asphalt * (1.0 + grain * 0.20) * (1.0 - wet * 0.42);
	deck = mix(deck, frost, snow);
	float circle = ink(abs(length(p) - 7.68) - 0.16, aa) * top;
	float cross_mask = ink(max(max(p.x, p.y) - 5.4, min(p.x, p.y) - 1.8), aa) * top;
	float bars = max(abs(p.x - 0.915) - 0.235, p.y - 1.55);
	float bridge = max(p.x - 0.915, p.y - 0.22);
	float letter = ink(min(bars, bridge), aa);
	vec3 enamel = mix(ivory, crimson, letter);
	enamel = mix(enamel, amber, circle);
	float paint = max(circle, cross_mask);
	ALBEDO = mix(deck, enamel * (1.0 - wet * 0.16), paint);
	ROUGHNESS = mix(mix(mix(0.92, 0.23, wet), 0.94, snow), mix(0.78, 0.48, wet), paint);
}
