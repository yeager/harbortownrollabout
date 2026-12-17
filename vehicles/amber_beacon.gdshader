shader_type spatial;
uniform float angle = 0.0;
uniform float base_emission = 0.25;
uniform float strength = 0.0;
varying vec3 lens_normal;

void vertex() {
	lens_normal = NORMAL;
}

void fragment() {
	vec3 sweep = vec3(cos(angle), 0.0, sin(angle));
	float reflector = max(0.0, dot(normalize(lens_normal), sweep));
	ALBEDO = vec3(0.96, 0.23, 0.008);
	ROUGHNESS = 0.21;
	EMISSION = vec3(1.0, 0.31, 0.015) * strength * (base_emission + 4.0 * pow(reflector, 6.0));
}
