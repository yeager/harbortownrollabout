shader_type spatial;
render_mode cull_disabled;

uniform float high_beam_energy = 0.0;

varying vec2 lens;

void vertex() {
	lens = vec2(abs(VERTEX.x) - (abs(VERTEX.x) < 0.574 ? 0.461 : 0.687), VERTEX.y - 0.6789);
}

void fragment() {
	vec2 grid = lens / vec2(0.0105, 0.024);
	float detail_fade = 1.0 - smoothstep(0.20, 0.55, max(fwidth(grid.x), fwidth(grid.y)));
	float flutes = (0.50 + 0.50 * cos(grid.x * TAU)) * detail_fade;
	float facets = (0.50 + 0.50 * cos(grid.y * TAU)) * detail_fade;
	float edge = smoothstep(0.061, 0.096, length(lens));
	float reflector = exp(-170.0 * dot(lens, lens));
	ALBEDO = vec3(0.66, 0.65, 0.59) * (0.68 + flutes * 0.21 + facets * 0.055 - edge * 0.29);
	METALLIC = 0.25 + 0.14 * flutes;
	ROUGHNESS = 0.31 - 0.16 * flutes;
	EMISSION = vec3(0.42, 0.37, 0.26) * (0.68 + 0.25 * reflector + 0.15 * flutes - 0.33 * edge) + vec3(1.0, 0.953, 0.89) * high_beam_energy;
}
