shader_type spatial;

varying vec3 shoe_position;

void vertex() {
	shoe_position = VERTEX;
}

void fragment() {
	vec2 sole = shoe_position.xz;
	// Chevron blocks echo the impressions left by the shoes in snow.
	float course = (sole.y - 0.41 * abs(sole.x)) / 0.022;
	float row = abs(fract(course) - 0.5);
	float footprint = max(fwidth(course), 0.001);
	float groove = smoothstep(0.35 - footprint * 0.5, 0.42 + footprint * 0.5, row);
	float center_cut = 1.0 - smoothstep(0.002, 0.004 + fwidth(sole.x), abs(sole.x));
	float waist = 1.0 - smoothstep(0.015, 0.030, abs(sole.y + 0.006));
	float channels = max(max(groove, center_cut), waist);
	float tread = 1.0 - channels * (1.0 - smoothstep(0.36, 0.80, footprint));
	float bottom = 1.0 - smoothstep(-0.053, -0.049, shoe_position.y);
	vec3 rubber = vec3(0.054, 0.046, 0.040);
	vec3 contact = vec3(0.119, 0.100, 0.083);
	ALBEDO = mix(rubber, mix(rubber * 0.56, contact, tread), bottom);
	ROUGHNESS = mix(0.94, 0.79, tread * bottom);
}
