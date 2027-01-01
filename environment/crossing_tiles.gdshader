shader_type spatial;

uniform float wet = 0.0;
uniform float snow_cover = 0.0;

void fragment() {
	// Six by two 350 mm slabs. Fade the five rows of caps before they alias.
	vec2 tile = UV * vec2(6.0, 2.0);
	float pixel = max(length(fwidth(tile)), 0.0001);
	vec2 edge = abs(fract(tile) - 0.5);
	float joint = (1.0 - smoothstep(0.003, 0.009 + pixel, 0.5 - max(edge.x, edge.y))) * 0.012 / (0.012 + pixel);
	vec2 offset = fract(tile * 5.0) - 0.5;
	float radius = length(offset);
	float detail = 1.0 - smoothstep(0.022, 0.108, pixel);
	float cap = 1.0 - smoothstep(0.10, 0.26, radius);
	float slope = smoothstep(0.04, 0.15, radius) * (1.0 - smoothstep(0.15, 0.26, radius));
	vec2 gradient = vec2(offset.x, -offset.y) * slope * detail * (1.0 - snow_cover) * 2.65;
	NORMAL_MAP = vec3(gradient, sqrt(max(0.0, 1.0 - dot(gradient, gradient)))) * 0.5 + 0.5;
	float shade = fract(dot(floor(tile), vec2(0.618, 0.382)));
	float stone = 0.75 + 0.06 * shade - 0.53 * joint + detail * (0.13 * cap - 0.18 * slope);
	vec3 dry = vec3(1.0, 0.985, 0.94) * stone;
	ALBEDO = mix(dry * (1.0 - 0.32 * wet), vec3(0.73, 0.81, 0.85), snow_cover);
	ROUGHNESS = mix(0.80 - 0.4 * wet, 0.93, snow_cover);
}
