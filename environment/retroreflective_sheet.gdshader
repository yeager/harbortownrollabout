shader_type spatial;

uniform vec4 tint : source_color = vec4(1.0);
uniform bool vertex_tint = true;

void fragment() {
	ALBEDO = tint.rgb * (vertex_tint ? COLOR.rgb : vec3(1.0));
	ROUGHNESS = 0.62;
}

void light() {
	float facing = max(dot(NORMAL, LIGHT), 0.0);
	float reflected = 0.0;
	if (!LIGHT_IS_DIRECTIONAL) {
		reflected = 0.55 * pow(max(dot(LIGHT, VIEW), 0.0), 32.0);
	}
	DIFFUSE_LIGHT += facing * (1.0 / PI + reflected) * ATTENUATION * LIGHT_COLOR;
}
