shader_type spatial;
render_mode blend_mix, cull_disabled, shadows_disabled;

uniform float straight_opacity = 0.18;

void fragment() {
	float incidence = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	float grazing = pow(1.0 - incidence, 3.0);
	ALBEDO = mix(vec3(0.16, 0.24, 0.27), vec3(0.32, 0.47, 0.53), grazing);
	ROUGHNESS = 0.17;
	SPECULAR = 0.50;
	ALPHA = mix(straight_opacity, 0.60, grazing);
}
