shader_type spatial;

uniform float night : hint_range(0.0, 1.0);
uniform float roughness = 0.17;
uniform vec4 pane : source_color = vec4(0.35, 0.48, 0.54, 1.0);
uniform vec4 blind : source_color = vec4(0.61, 0.62, 0.56, 1.0);
varying float height;
varying flat float occupied;
varying flat float shade_height;

void vertex() {
	// Bay boundaries fall in the plaster between panes on both storeys.
	float x = abs(VERTEX.x);
	bool end_wall = x > 10.6;
	bool upper = VERTEX.y > 3.0;
	bool entrance = !upper && x < 1.0;
	bool wing = x > 7.0;
	float sill = upper ? (wing ? 3.368 : 3.658) : 1.268;
	height = entrance ? 0.6 : (VERTEX.y - sill) / 1.305;
	bool near_stairs = x > 3.5 && x < 5.0;
	bool far_wing = wing && x < 9.0;
	bool left = end_wall ? VERTEX.z < 0.0 : VERTEX.x < 0.0;
	bool lit = upper ? (near_stairs && left) : ((far_wing && !left) || near_stairs);
	occupied = entrance ? 0.36 : (lit ? 1.0 : 0.0);
	shade_height = entrance ? 1.2 : (left == upper ? 0.81 : 0.95);
}

void fragment() {
	float shade = smoothstep(shade_height - 0.01, shade_height + 0.01, height);
	vec3 sky = pane.rgb * (0.76 + 0.49 * height);
	ALBEDO = mix(sky, blind.rgb, shade);
	ROUGHNESS = roughness;
	EMISSION = vec3(1.0, 0.62, 0.28) * night * occupied * (0.50 + 0.25 * height) * (1.0 - 0.68 * shade);
}
