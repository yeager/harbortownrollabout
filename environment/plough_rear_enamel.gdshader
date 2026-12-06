shader_type spatial;

uniform vec4 enamel : source_color;
uniform vec4 road_residue : source_color = vec4(0.54, 0.48, 0.40, 1.0);
varying vec2 plate_point;

float grain(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

float variation(vec2 point) {
	vec2 cell = floor(point);
	vec2 blend = smoothstep(vec2(0.0), vec2(1.0), fract(point));
	return mix(mix(grain(cell), grain(cell + vec2(1.0, 0.0)), blend.x),
		mix(grain(cell + vec2(0.0, 1.0)), grain(cell + vec2(1.0)), blend.x), blend.y);
}

void vertex() {
	plate_point = VERTEX.xy;
}

void fragment() {
	vec2 sweep = vec2(plate_point.x, plate_point.y - plate_point.x * 0.07);
	float mottling = variation(sweep * vec2(12.0, 17.0));
	float speckles = variation(sweep * vec2(162.0, 183.0));
	float deposit_height = 0.39 + 0.105 * variation(sweep * vec2(3.0, 6.0));
	float near_edge = 1.0 - smoothstep(0.18, deposit_height, plate_point.y);
	float residue = near_edge * (0.25 + 0.31 * mottling + 0.19 * speckles);
	vec3 orange = enamel.rgb * mix(0.89, 1.025, speckles);
	ALBEDO = mix(orange, road_residue.rgb, residue);
	METALLIC = mix(0.32, 0.04, residue);
	ROUGHNESS = mix(0.33, 0.85, residue);
}
