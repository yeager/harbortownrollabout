shader_type spatial;

uniform vec4 zinc : source_color = vec4(0.65, 0.69, 0.69, 1.0);
uniform vec3 half_extent = vec3(12.0, 3.8, 6.5);
varying vec3 local_position;
varying vec3 corrugation_tangent;
varying float side_wall;
varying float vertical_wall;

float panel_seed(float value) {
	return fract(sin(value * 79.43) * 43758.5453);
}

void vertex() {
	local_position = VERTEX;
	side_wall = abs(NORMAL.x);
	vertical_wall = 1.0 - abs(NORMAL.y);
	vec3 across = mix(vec3(1.0, 0.0, 0.0), vec3(0.0, 0.0, 1.0), side_wall);
	corrugation_tangent = normalize((MODELVIEW_MATRIX * vec4(across, 0.0)).xyz);
}

void fragment() {
	float across = mix(local_position.x + half_extent.x, local_position.z + half_extent.z, side_wall);
	float height = local_position.y + half_extent.y;
	float profile = across / 0.24;
	float detail = (1.0 - smoothstep(0.06, 0.35, fwidth(profile))) * vertical_wall;
	float panel = floor(profile + 0.001);
	float lap = (1.0 - smoothstep(0.025, 0.10, abs(fract(across / 1.20 + 0.5) - 0.5))) * detail;
	float streak = smoothstep(0.71, 0.97, panel_seed(panel + 0.5))
		* exp(-height * 0.43) * (0.55 + 0.45 * sin(profile * TAU + 0.6)) * detail;
	float splash = (1.0 - smoothstep(0.4, 1.55, height)) * vertical_wall;
	ALBEDO = zinc.rgb * (1.0 - 0.11 * lap - 0.20 * streak - 0.16 * splash);
	ROUGHNESS = 0.47 + 0.19 * splash + 0.11 * streak;
	METALLIC = 0.26;
	NORMAL = normalize(NORMAL - corrugation_tangent * (sin(profile * TAU) * 0.23 * detail));
}
